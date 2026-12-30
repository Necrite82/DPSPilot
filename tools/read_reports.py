"""Unpack the counted fights players sent in and show where they left the suggestion.

python tools/read_reports.py answers.csv [more files]

Any text that holds the lines works: the CSV export of the feedback form, or answers pasted into a text file.
"""
import base64
import csv
import json
import re
import sys
import zlib
from collections import Counter, defaultdict
from pathlib import Path

PACKED = re.compile(r"DPSP1:([A-Za-z0-9+/=]+)")
PLAIN = "DPSP0:"


def unpack(body):
    """The client's packing is deflate; which wrapper it uses is tried rather than assumed."""
    raw = base64.b64decode(body)
    for wrapper in (15, -15, 31):
        try:
            return json.loads(zlib.decompress(raw, wrapper))
        except (zlib.error, ValueError):
            continue
    raise ValueError("cannot unpack this line")


def found(text):
    for match in PACKED.finditer(text):
        try:
            yield unpack(match[1])
        except ValueError as problem:
            print(f"skipped: {problem}", file=sys.stderr)
    at = text.find(PLAIN)
    while at >= 0:
        try:
            yield json.JSONDecoder().raw_decode(text, at + len(PLAIN))[0]
        except ValueError:
            print("skipped: a plain line that is cut off", file=sys.stderr)
        at = text.find(PLAIN, at + 1)


def read(path):
    path = Path(path)
    if path.suffix.lower() == ".csv":
        with path.open(encoding="utf-8-sig", newline="") as file:
            for row in csv.reader(file):
                for cell in row:
                    yield from found(cell)
    else:
        yield from found(path.read_text(encoding="utf-8-sig"))


def newest(reports):
    """Somebody who sends twice without marking it as sent sends the same fights again: the later one counts."""
    kept = {}
    for report in reports:
        key = report.get("id"), report.get("since")
        if key not in kept or report.get("till", 0) > kept[key].get("till", 0):
            kept[key] = report
    return list(kept.values())


def gather(reports):
    groups = defaultdict(lambda: {"players": set(), "fights": 0, "seconds": 0, "casts": 0, "followed": 0, "hints": 0,
                                  "said": Counter(), "cast": Counter(), "swaps": Counter(), "others": Counter(), "names": {}})
    for report in reports:
        for rotation, numbers in report.get("sets", {}).items():
            group = groups[report.get("class", "?"), rotation]
            group["players"].add(report.get("id"))
            for key in ("fights", "seconds", "casts", "followed", "hints"):
                group[key] += numbers.get(key, 0)
            for key in ("said", "cast", "swaps", "others"):
                group[key].update(numbers.get(key) or {})
            group["names"].update(report.get("names") or {})
    return groups


def show(groups):
    for (player, rotation), group in sorted(groups.items()):
        name = lambda spell: group["names"].get(str(spell), str(spell)) if str(spell) != "0" else "nothing"
        casts = max(1, group["casts"])
        print(f"{player}  {rotation}: {len(group['players'])} players, {group['fights']} fights, {group['seconds'] // 60} min, "
              f"as suggested {100 * group['followed'] // casts} %, hints used {100 * group['hints'] // casts} %")
        for pair, count in group["swaps"].most_common(8):
            wanted, done = pair.split(">")
            print(f"    {count:5d}  suggested {name(wanted)}, cast {name(done)}")
        rare = [(spell, said) for spell, said in group["said"].most_common() if said >= 10 and group["cast"][spell] * 5 < said]
        for spell, said in rare[:5]:
            print(f"    suggested {said} times, cast {group['cast'][spell]}: {name(spell)}")
        for spell, count in group["others"].most_common(5):
            print(f"    {count:5d}  cast outside the list: {name(spell)}")


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    reports = newest(report for path in sys.argv[1:] for report in read(path))
    print(f"{len(reports)} reports")
    show(gather(reports))


if __name__ == "__main__":
    main()
