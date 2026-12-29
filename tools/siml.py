"""Read a rotation written in the simulator's SIML text into the JSON shape its exports have.

Only what the rotations of paladin, druid, priest and shaman use. Rows the addon cannot play anyway (walking, waiting,
swapping items, other targets) are left out here already.
"""
import json
import re

TOKEN = re.compile(r'\s*(\$\{[^}]*\}|\$[A-Za-z_]\w*|[0-9]+(?:\.[0-9]+)?(?:ms|s|m|%)?|[A-Za-z_]\w*|"[^"]*"|==|!=|>=|<=|[><+\-*/(),.=\[\]])')
COMPARE = {"==": "OpEq", "!=": "OpNe", ">=": "OpGe", "<=": "OpLe", ">": "OpGt", "<": "OpLt"}
MATH = {"+": "OpAdd", "-": "OpSub", "*": "OpMul", "/": "OpDiv"}
PLAIN = {
    "current_energy": "currentEnergy", "current_rage": "currentRage", "current_mana": "currentMana",
    "current_mana_percent": "currentManaPercent", "current_combo_points": "currentComboPoints",
    "current_health_percent": "currentHealthPercent", "current_time": "currentTime", "remaining_time": "remainingTime",
    "remaining_time_percent": "remainingTimePercent", "number_targets": "numberTargets", "unit_distance": "unitDistance",
    "input_delay": "inputDelay", "gcd_time_to_ready": "gcdTimeToReady", "gcd_is_ready": "gcdIsReady",
    "time_until_target_dies": "remainingTime", "max_mana": "maxMana", "target_is_bleed_immune": "targetIsMobType",
}
SPELL = {
    "is_ready": "spellIsReady", "is_known": "spellIsKnown", "can_cast": "spellCanCast", "time_to_ready": "spellTimeToReady",
    "full_cooldown": "spellFullCooldown", "current_cost": "spellCurrentCost", "cast_time": "spellCastTime",
    "gcd_hasted_duration": "spellGcdHastedDuration", "in_range": "spellInRange", "is_casting": "spellIsCasting",
    "travel_time": "spellTravelTime", "channeled_ticks": "spellChanneledTicks",
}
AURA = {
    "is_active": "auraIsActive", "is_inactive": "auraIsInactive", "is_known": "auraIsKnown",
    "remaining_time": "auraRemainingTime", "num_stacks": "auraNumStacks", "should_refresh": "auraShouldRefresh",
}
DOT = {"is_active": "dotIsActive", "remaining_time": "dotRemainingTime", "is_active_on_all_targets": "dotIsActiveOnAllTargets"}
AUTO = {"main_hand_auto": "MainHandAuto", "off_hand_auto": "OffHandAuto", "ranged_auto": "RangedAuto", "any_auto": "MeleeAuto",
        "main_hand": "MainHand", "off_hand": "OffHand", "ranged": "Ranged"}
# seconds a totem stands, until the game has shown the real number once
TOTEMS = {
    "earth": {"strength_of_earth_totem": 120, "stoneskin_totem": 120, "tremor_totem": 120},
    "fire": {"searing_totem": 55, "magma_totem": 20, "fire_nova_totem": 5, "flametongue_totem": 120},
    "water": {"mana_spring_totem": 60, "mana_tide_totem": 12, "healing_stream_totem": 60},
    "air": {"windfury_totem": 120, "grace_of_air_totem": 120, "tranquil_air_totem": 120},
}


def norm(name):
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


class Reader:
    def __init__(self, names, player):
        self.tables = [names["classes"][player][k] for k in ("spell", "aura", "target_aura") if k in names["classes"][player]]
        self.tables += [names["shared"][k] for k in ("spell", "aura", "target_aura") if k in names["shared"]]
        self.missing = set()

    def spell(self, name):
        if name.startswith(("item.", "other.")):
            return {"itemId": 0}
        for table in self.tables:
            if name in table:
                found = table[name]
                out = {"spellId": found["spellId"]}
                if found.get("tag"):
                    out["tag"] = found["tag"]
                return out
        self.missing.add(name)
        return {"itemId": 0}

    # --- expressions ---
    def parse(self, text):
        self.tokens = TOKEN.findall(text)
        if "".join(self.tokens).replace(" ", "") != text.replace(" ", ""):
            raise ValueError("cannot read: " + text)
        self.at = 0
        node = self.either()
        if self.at != len(self.tokens):
            raise ValueError("left over in: " + text)
        return node

    def peek(self):
        return self.tokens[self.at] if self.at < len(self.tokens) else None

    def take(self, want=None):
        token = self.peek()
        if want is not None and token != want:
            raise ValueError("expected %s, got %s" % (want, token))
        self.at += 1
        return token

    def either(self):
        parts = [self.both()]
        while self.peek() == "or":
            self.take()
            parts.append(self.both())
        return parts[0] if len(parts) == 1 else {"or": {"vals": parts}}

    def both(self):
        parts = [self.negation()]
        while self.peek() == "and":
            self.take()
            parts.append(self.negation())
        return parts[0] if len(parts) == 1 else {"and": {"vals": parts}}

    def negation(self):
        if self.peek() == "not":
            self.take()
            return {"not": {"val": self.negation()}}
        left = self.sum()
        if self.peek() in COMPARE:
            op = COMPARE[self.take()]
            return {"cmp": {"op": op, "lhs": left, "rhs": self.sum()}}
        return left

    def sum(self):
        left = self.product()
        while self.peek() in ("+", "-"):
            op = MATH[self.take()]
            left = {"math": {"op": op, "lhs": left, "rhs": self.product()}}
        return left

    def product(self):
        left = self.single()
        while self.peek() in ("*", "/"):
            op = MATH[self.take()]
            left = {"math": {"op": op, "lhs": left, "rhs": self.single()}}
        return left

    def single(self):
        token = self.take()
        if token == "(":
            node = self.either()
            self.take(")")
            return node
        if token == "-":
            inner = self.single()
            if "const" in inner:
                return {"const": {"val": "-" + inner["const"]["val"]}}
            return {"math": {"op": "OpSub", "lhs": {"const": {"val": "0"}}, "rhs": inner}}
        if token[0].isdigit():
            return {"const": {"val": token}}
        if token.startswith("$"):
            return {"variableRef": {"name": norm(token)}}
        if token in ("true", "false"):
            return {"const": {"val": token}}
        return self.chain(token)

    def arguments(self):
        """Raw arguments of a call: a list of words, and the named ones."""
        self.take("(")
        plain, named, words, depth = [], {}, [], 0
        while True:
            token = self.take()
            if token == ")" and depth == 0:
                break
            if token == "," and depth == 0:
                self.argument(words, plain, named)
                words = []
                continue
            depth += token == "("
            depth -= token == ")"
            words.append(token)
        self.argument(words, plain, named)
        return plain, named

    @staticmethod
    def argument(words, plain, named):
        if not words:
            return
        if len(words) >= 3 and words[1] == "=":
            named[words[0]] = "".join(words[2:])
        else:
            plain.append("".join(words).strip('"'))

    def chain(self, first):
        parts = []
        name = first
        while True:
            call = self.arguments() if self.peek() == "(" else None
            parts.append((name, call))
            if self.peek() != ".":
                break
            self.take()
            name = self.take()
        unit = None
        if parts[0][0] in ("target", "next_target", "self") and parts[0][1] is None:
            unit = parts.pop(0)[0]
        head, call = parts[0]
        tail = parts[1] if len(parts) > 1 else (None, None)
        if call is None and head in PLAIN:
            return {PLAIN[head]: {}}
        if head == "current_health":
            return {"const": {"val": "99999"}}
        if head == "spell":
            kind = SPELL.get(tail[0])
            if not kind:
                return {"unsupported": {}}
            return {kind: {"spellId": self.spell(call[0][0])}}
        if head == "aura":
            kind = AURA.get(tail[0])
            if not kind:
                return {"unsupported": {}}
            node = {"auraId": self.spell(call[0][0])}
            if unit in ("target", "next_target"):
                node["sourceUnit"] = {"type": "CurrentTarget"}
            if tail[1] and "max_overlap" in tail[1][1]:
                node["maxOverlap"] = {"const": {"val": tail[1][1]["max_overlap"]}}
            return {kind: node}
        if head == "dot":
            kind = DOT.get(tail[0])
            return {kind: {"spellId": self.spell(call[0][0])}} if kind else {"unsupported": {}}
        if head in ("talent_is_known", "talent_rank"):
            return {"talentIsKnown" if head == "talent_is_known" else "talentRank": {"talentId": self.spell(call[0][0])}}
        if head in ("auto_time_to_next", "auto_time_since_last", "auto_swing_time"):
            kind = {"auto_time_to_next": "autoTimeToNext", "auto_time_since_last": "autoTimeSinceLast", "auto_swing_time": "autoSwingTime"}[head]
            return {kind: {"autoType": AUTO.get(call[0][0], "MainHandAuto")}}
        if head == "sequence":
            return {"sequenceIsComplete": {"sequenceName": call[0][0]}}
        if head == "totem_remaining_time":
            spells = [dict(self.spell(name), seconds=seconds) for name, seconds in TOTEMS[call[0][0]].items() if self.known(name)]
            return {"totemRemainingTime": {"totemType": call[0][0].capitalize(), "spells": spells}}
        if head == "target_is_mob_type":
            return {"targetIsMobType": {}}
        if head in ("active_item_swap_set", "selected_conjured"):
            return {"const": {"val": "false"}}
        return {"unsupported": {}}

    def known(self, name):
        return any(name in table for table in self.tables)

    # --- rows ---
    def cast(self, text):
        match = re.match(r"(?:cast|channel)\s+(\S+)(?:\s+on\s+(\S+))?$", text.split(" until ")[0].strip())
        if not match or match.group(2) == "next_target":
            return None
        return {"castSpell": {"spellId": self.spell(match.group(1))}}

    def row(self, text):
        text = text.strip()
        body, condition = split_if(text)
        action = None
        if body.startswith(("cast ", "channel ")):
            action = self.cast(body)
        elif body == "autocast_other_cooldowns":
            action = {"autocastOtherCooldowns": {}}
        elif body.startswith("group "):
            action = {"groupReference": {"groupName": re.match(r'group\s+"([^"]*)"', body).group(1)}}
        elif body.startswith("multidot("):
            spell = self.spell(re.match(r"multidot\(\s*([\w.]+)", body).group(1))
            action = {"castSpell": {"spellId": spell}}
            missing = {"not": {"val": {"dotIsActive": {"spellId": spell}}}}
            node = self.parse(condition) if condition else None
            action["condition"] = {"and": {"vals": [missing, node]}} if node else missing
            return {"action": action}
        elif body.startswith("strict_sequence("):
            steps = [self.cast(step.strip()) for step in split_top(body[len("strict_sequence("):-1])]
            action = {"strictSequence": {"actions": [step for step in steps if step]}}
        elif body.startswith("sequence "):
            match = re.match(r'sequence\s+"([^"]*)"\s*\[(.*)\]$', body)
            steps = [self.cast(step.strip()) for step in split_top(match.group(2)) if step.strip().startswith("cast ")]
            action = {"sequence": {"name": match.group(1), "actions": [step for step in steps if step]}}
        elif body.startswith("reset_sequence("):
            action = {"resetSequence": {"sequenceName": re.search(r'"([^"]*)"', body).group(1)}}
        if not action:
            return None
        if condition:
            action["condition"] = self.parse(condition)
        return {"action": action}


def split_top(text):
    parts, depth, word = [], 0, ""
    for char in text:
        depth += char in "(["
        depth -= char in ")]"
        if char == "," and depth == 0:
            parts.append(word)
            word = ""
        else:
            word += char
    return parts + [word] if word.strip() else parts


def split_if(text):
    depth, quote = 0, False
    for index, char in enumerate(text):
        if char == '"':
            quote = not quote
        elif not quote:
            depth += char in "(["
            depth -= char in ")]"
            if depth == 0 and text.startswith(" if ", index):
                return text[:index].strip(), text[index + 4:].strip()
    return text, None


def statements(lines):
    """(section, text) pairs: a statement is a line and the deeper lines that follow it."""
    section, base, current, depth = None, None, None, 0
    for raw in lines:
        line = raw.split("//")[0].rstrip()
        if not line.strip():
            continue
        indent = len(line) - len(line.lstrip())
        text = line.strip()
        header = indent == 0 and re.match(r'^([a-z_]+)(?:\s+"([^"]*)")?:\s*(.*)$', text)
        if header:
            if current:
                yield current
            current = None
            section = (header.group(1), header.group(2))
            base = None
            continue
        if indent == 0:
            if current:
                yield current
            section, base = None, None
            current, depth = [None, text], 0
            continue
        if section is not None and base is None:
            base = indent
        if section is not None and indent <= base:
            if current:
                yield current
            current, depth = [section, text], indent
        elif current:
            current[1] += " " + text
    if current:
        yield current


def read(path, names, player):
    reader = Reader(names, player)
    out = {"priorityList": [], "groups": [], "valueVariables": []}
    groups = {}
    for section, text in statements(open(path, encoding="utf8").read().splitlines()):
        variable = re.match(r"var\s+(\$\{[^}]*\}|\$\w+)\s*=\s*(.*)$", text)
        if variable and section in (None, ("apl", None)):
            out["valueVariables"].append({"name": norm(variable.group(1)), "value": reader.parse(variable.group(2))})
        elif section and section[0] in ("priority", "group") and not text.startswith("#"):
            row = reader.row(text)
            if row:
                if section[0] == "priority":
                    out["priorityList"].append(row)
                else:
                    groups.setdefault(section[1], []).append(row)
    out["groups"] = [{"name": name, "actions": actions} for name, actions in groups.items()]
    if reader.missing:
        raise ValueError("%s: no number for %s" % (path, ", ".join(sorted(reader.missing))))
    return out


if __name__ == "__main__":
    import sys
    checkout, player, path = sys.argv[1:4]
    names = json.load(open(checkout + "/sim/siml/names.json", encoding="utf8"))
    print(json.dumps(read(checkout + "/" + path, names, player), indent=1)[:4000])
