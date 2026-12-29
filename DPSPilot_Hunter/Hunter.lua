-- Hunter rotations after the priority lists of WoWSims Forever (MIT, see LICENSE-WoWSims.txt):
-- ui/specs/hunter/dps/apls: default and normal_weave for the weave, clean_weave for the weave with two weapons,
-- melee for the pure melee build, turret for shooting from a spot.
local DP = DPSPilot
if not DP then return end
local Ready, Known = DP.Ready, DP.Known

local KICK_SPEED, HAWK_TIME = 3, 18
local german = GetLocale() == "deDE"
local hawks = {}
local lastSwing, lastShot, lastKick = 0, 0, 0

local words = german and {
    IN = "REIN", OUT = "RAUS", SHOOT = "SCHUSS", HIT = "SCHLAG", STING = "RAUS: STICH",
    auto = "Automatisch", weave = "Melee-Weave", melee = "Nahkampf", turret = "Fernkampf",
} or {
    IN = "IN", OUT = "OUT", SHOOT = "SHOOT", HIT = "HIT", STING = "OUT: STING",
    auto = "Automatic", weave = "Melee weave", melee = "Melee", turret = "Ranged",
}

local function Look()
    local now = GetTime()
    while hawks[1] and hawks[1] <= now do table.remove(hawks, 1) end
    local melee = DP.SwingRange("main", "wingClip") == true
    local near, fighting = DP.Enemies("wingClip")
    if melee and near == 0 then near = 1 end
    local marked, stung = DP.Aura("mark"), DP.Aura("sting")
    return {
        melee = melee,
        ranged = DP.SwingRange("ranged", "autoShot") == true,
        hawkRange = melee or DP.InRange("hawk") == true,
        near = near,
        fighting = fighting,
        dual = DP.DualWield(),
        -- it follows the hunter, so there is no way out of melee
        chased = DP.Tanking(),
        marked = marked,
        stung = stung,
        queued = DP.Queued("raptor"),
        hawks = #hawks,
        strong = DP.GroupLeft("strong"),
        quick = DP.GroupLeft("quick"),
        gcd = DP.GCD(),
        fight = DP.FightTime(),
        running = now - lastKick < KICK_SPEED,
        swungSinceShot = lastSwing > lastShot,
        sinceShot = now - lastShot,
        shotOnce = lastShot > 0,
    }
end

-- Strider Kick does not come up within the given time. A clock that ran out while the kick still is not ready means
-- something else is missing, mana for one: no reason to wait for it.
local function KickAway(s, seconds)
    if Ready("kick") then return false end
    return s.strong == 0 or s.strong > seconds or not Known("kick")
end

local function StrikesDone(s)
    return KickAway(s, 1) and not Ready("immolation") and not Ready("mongoose")
end

local function Melee(s) return s.melee end
local function Ranged(s) return s.ranged end
local function Started(s) return s.fight >= 5 end
local function Unmarked(s) return not s.marked end
local function Pack(s) return s.melee and s.near >= 2 end
local function Crowd(s) return s.fighting >= 5 end
local function Strike(s) return s.melee and not s.queued end
-- Summon Hawk and Arcane Shot share a cooldown: two hawks up, then a shot.
local function Hawk(s) return s.hawkRange and s.hawks < 2 end

-- Two-hander: strike on every walk in.
local fast = {
    { "rapidFire", function(s) return s.ranged and s.fight >= 5 end },
    { "@cooldowns", Ranged },
    { "mark", Unmarked },
    { "explosive", Pack },
    { "volley", Crowd },
    { "raptor", Strike },
    { "kick", Melee },
    { "mongoose", Melee },
    { "counter", Melee },
    { "immolation", Melee },
    { "wingClip", function(s) return s.melee and KickAway(s, 1.5) end },
    { "multi", function(s) return s.ranged and s.fighting >= 2 end },
    { "sting", function(s) return s.ranged and not s.stung end },
    { "hawk", Hawk },
    { "arcane", Ranged },
    -- the instant shot when a strike is waiting, so the walk in is not held up
    { "multi", function(s) return s.ranged and Ready("raptor") end },
    { "aimed", Ranged },
    { "multi", Ranged },
}

-- Two weapons: the shots first, then stay in melee until the strikes are used, which lets the off hand swing.
local slow = {
    { "rapidFire", Started },
    { "@cooldowns" },
    { "mark", Unmarked },
    { "explosive", Pack },
    { "volley", Crowd },
    { "multi", function(s) return s.ranged and s.fighting >= 2 end },
    { "aimed", Ranged },
    { "sting", function(s) return s.ranged and not s.stung end },
    { "raptor", Strike },
    { "kick", Melee },
    { "mongoose", Melee },
    { "counter", Melee },
    { "immolation", Melee },
    { "hawk", Hawk },
    { "arcane", Ranged },
    { "wingClip", function(s) return s.melee and StrikesDone(s) end },
}

local melee = {
    { "rapidFire", Started },
    { "@cooldowns", Started },
    { "explosive", Pack },
    { "volley", Crowd },
    { "raptor", Strike },
    { "mark", Unmarked },
    -- at range only on the way in, or out for the sting
    { "sting", function(s) return s.ranged and not s.stung end },
    { "arcane", Ranged },
    { "multi", Ranged },
    { "immolation", function(s) return s.melee and not s.ranged end },
    { "mongoose", function(s) return s.melee and not s.ranged end },
    { "counter", function(s) return s.melee and not s.ranged end },
    { "kick", function(s) return s.melee and not s.ranged end },
    { "hawk", function(s) return s.hawkRange and not s.ranged end },
    { "wingClip", function(s) return s.melee and not s.ranged end },
}

local turret = {
    { "rapidFire", Started },
    { "@cooldowns", Started },
    { "mark", Unmarked },
    { "volley", function(s) return s.fighting >= 4 end },
    { "multi", function(s) return s.ranged and s.fighting >= 2 end },
    { "sting", function(s) return s.ranged and not s.stung end },
    { "hawk", Hawk },
    { "arcane", Ranged },
    { "aimed", Ranged },
    { "sniper", Ranged },
}

local function List(s, mode)
    -- it hits the hunter and follows: nothing to weave or to shoot, so strike like the melee build
    if mode == "melee" or (s.chased and s.melee) then return melee end
    if mode == "turret" then return turret end
    return s.dual and slow or fast
end

local function Walk(s, mode)
    if s.chased or mode == "turret" then return end
    if mode == "melee" then
        if s.melee then
            return s.running and not s.stung and Known("sting") and "STING" or nil
        end
        -- out for the sting: back in once it is on
        if s.ranged and not s.stung and Ready("sting") then return end
        return "IN"
    end
    if s.dual then
        if s.melee then return StrikesDone(s) and "OUT" or nil end
        if s.ranged then
            local cooling = s.strong > 1 and s.quick > 1
            return s.shotOnce and s.sinceShot <= 1 and cooling and "IN" or "SHOOT"
        end
        return s.shotOnce and not s.swungSinceShot and "IN" or "OUT"
    end
    if s.swungSinceShot or not s.shotOnce then
        if s.ranged then return "SHOOT" end
        -- a strike is about to come up: use it before leaving
        if s.melee and (s.gcd > 0 and s.gcd <= .4 or s.strong > 0 and s.strong <= .4) then return "HIT" end
        return "OUT"
    end
    return s.melee and "HIT" or "IN"
end

DP.RegisterClass("HUNTER", {
    title = german and "Jäger" or "Hunter",
    note = german and "Automatisch: mit Streichertritt und zwei Waffen Nahkampf, mit Zweihandwaffe Melee-Weave, sonst Fernkampf."
        or "Automatic: with Strider Kick and two weapons melee, with a two-hander melee weave, ranged otherwise.",
    spells = {
        autoShot = 75, wingClip = 2974, raptor = 2973, mongoose = 1495, kick = 1317257, counter = 19306,
        immolation = 13795, explosive = 13813, sting = 1978, mark = 1130, arcane = 3044, aimed = 19434,
        multi = 2643, volley = 1510, hawk = 1293241, sniper = 1310687, rapidFire = 3045, bestialWrath = 19574,
        bloodFury = 20572, berserking = 20554,
    },
    -- Strider Kick, Aimed Shot and Multi-Shot share one cooldown, Arcane Shot and Summon Hawk another, the traps a third.
    shared = {
        kick = { "strong", 8 }, aimed = { "strong", 6 }, multi = { "strong", 6 },
        arcane = { "quick", 6 }, hawk = { "quick", 6 },
        immolation = { "trap", 30 }, explosive = { "trap", 30 },
    },
    auras = { sting = { 15 }, mark = { 120, any = true } },
    offGCD = { autoShot = true, raptor = true, rapidFire = true },
    cooldowns = { rapidFire = true, bestialWrath = true, bloodFury = true, berserking = true },
    others = { "bestialWrath", "bloodFury", "berserking" },
    defaults = { mode = "auto", cue = true },
    modes = { "auto", "weave", "melee", "turret" },
    words = words,
    cueColors = { IN = { 1, .35, .25 }, OUT = { .35, .8, 1 }, STING = { .35, .8, 1 }, SHOOT = { 1, .85, .3 }, HIT = { 1, .6, .2 } },
    Look = Look,
    List = List,
    Walk = Walk,
    Mode = function(setting)
        if setting == "weave" or setting == "melee" or setting == "turret" then return setting end
        if not Known("kick") then return "turret" end
        return DP.DualWield() and "melee" or "weave"
    end,
    OnCast = function(key, now)
        if key == "autoShot" then
            lastShot = now
        elseif key == "raptor" then
            lastSwing = now
        elseif key == "kick" then
            lastKick = now
        elseif key == "hawk" then
            table.insert(hawks, now + HAWK_TIME)
            if #hawks > 2 then table.remove(hawks, 1) end
        end
    end,
    OnSwing = function(kind, now)
        if kind == "ranged" then
            lastShot = now
        elseif kind == "main" then
            -- the off hand alone does not finish a weave
            lastSwing = now
        end
    end,
    OnFight = function(started)
        if started then lastSwing, lastShot = 0, 0 end
    end,
    Test = function()
        local s, A = Look(), DP.Answer
        DP.Say("melee=%s ranged=%s chased=%s dual=%s kick=%s", A(s.melee), A(s.ranged), A(s.chased), A(s.dual), A(Known("kick")))
        DP.Say("near=%s fighting=%s marked=%s stung=%s hawks=%s strong=%.1f quick=%.1f", A(s.near), A(s.fighting), A(s.marked),
            A(s.stung), A(s.hawks), s.strong, s.quick)
    end,
})
