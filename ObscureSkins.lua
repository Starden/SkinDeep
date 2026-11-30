local _, ns = ...

-- Obscure Azeroth: deep cuts from WoW's own history (Barrens chat, a prize
-- boar, the Deeprun Tram's secret, a crawdad that grants wishes...). On the
-- World tab, each earned by a feat (Feats.lua). The art is SkinDeep's own.

local F = ns.Fonts
local add = ns.AddSkin
local WHITE = { 1, 1, 1 }
local GOLD = { 1, 0.85, 0.4 }

-- Labels: extra lines of text on a crit (or a hit), each with its own
-- time, place and drift; a list of choices picks one at random per hit.
--   { text = "..." or { "...", ... }, x, y, size, color, delay, life, rise }
local function labels(hitDefs, critDefs, font)
    local function kit(p)
        local c = ns.Engine.Container(p, "labels", true)
        c.fs = c.fs or {}
        return c
    end
    local function onSpawn(p, e, crit)
        local defs = e.kind == "dmg" and (crit and critDefs or not crit and hitDefs) or nil
        p.labelDefs = defs
        if not defs then return end
        local c = kit(p)
        for i, d in ipairs(defs) do
            local fs = c.fs[i]
            if not fs then
                fs = c:CreateFontString(nil, "OVERLAY")
                c.fs[i] = fs
            end
            ns.Engine.SetFont(fs, d.font or font, d.size or 10, "OUTLINE")
            local text = d.text
            if type(text) == "table" then text = text[math.random(#text)] end
            fs:SetText(text)
            local col = d.color or WHITE
            fs:SetTextColor(col[1], col[2], col[3], 1)
            fs:SetAlpha(0)
            fs:Show()
        end
        for i = #defs + 1, #c.fs do c.fs[i]:Hide() end
    end
    local function onUpdate(p, t)
        local defs = p.labelDefs
        if not defs then return end
        local c = p.containers.labels
        for i, d in ipairs(defs) do
            local fs = c.fs[i]
            local k = t - (d.delay or 0)
            local life = d.life or (p.dur - (d.delay or 0))
            if k < 0 then
                fs:SetAlpha(0)
            else
                local a = math.min(1, k / 0.08)
                if k > life * 0.7 then a = a * math.max(0, 1 - (k - life * 0.7) / (life * 0.3)) end
                fs:SetAlpha(math.max(0, math.min(1, a)))
                fs:ClearAllPoints()
                fs:SetPoint("CENTER", c, "CENTER", d.x or 0, (d.y or 0) + (d.rise or 0) * math.min(k, life))
            end
        end
    end
    return onSpawn, onUpdate
end
ns.Labels = labels

---------------------------------------------------------------------------
-- Barrens Chat: every hit gets a line of General chat; crits flood it.
---------------------------------------------------------------------------
local CHAT = { 1, 0.78, 0.65 }
local CHATTER = { "[1. General]: LF healer for WC", "[1. General]: WTS [Linen Cloth] x20", "[1. General]: is Ashenvale contested?",
                  "[1. General]: LFM Ragefire Chasm", "[1. General]: anyone seen Hogger", "[1. General]: lol", "[1. General]: where do I train" }
local barrensCrit = {}
for i, line in ipairs({ "[1. General]: LF healer for WC", "[1. General]: WTS [Linen Cloth] x20", "[1. General]: LFM Ragefire Chasm",
                         "[1. General]: anyone know where Mankrik's wife is?", "[1. General]: MANKRIK'S WIFE?!" }) do
    barrensCrit[i] = { text = line, y = -16 - i * 11, size = i == 5 and 10 or 8.5, delay = 0.05 + i * 0.09, rise = 0,
                       color = i == 5 and { 1, 0.9, 0.55 } or CHAT }
end
local barrensSpawn, barrensUpdate = labels({ { text = CHATTER, y = -22, size = 8, life = 0.9, rise = 8, color = CHAT } }, barrensCrit, F.arialn)
add("barrenschat", {
    group = "world", listNote = "The Barrens",
    name = "Barrens Chat", tagline = "Every hit gets a line of General chat; crits flood it until someone asks where Mankrik's wife is.",
    font = F.arialn, size = 22, outline = "THICKOUTLINE",
    color = { 1, 0.84, 0.62 }, physColor = { 1, 0.92, 0.8 }, spellColor = { 1, 0.7, 0.45 },
    layers = { { x = 1.5, y = -1.5, color = { 0.25, 0.12, 0.02, 1 } } },
    motion = "rise", motionArgs = { speed = 14 },
    dur = 1.2, critDur = 1.9, critScale = 1.45, pop = 0.2,
    critPieces = {
        { tex = "pixel", size = { 190, 62 }, y = -49, snap = 0.9, snapTime = 0.1, hold = true, color = { 0, 0, 0 }, alpha = 0.45, blend = "BLEND" },
    },
    critDecor = { tex = "chatbubbleL", size = { 132, 56 }, y = 4, color = { 0.16, 0.12, 0.08 }, alpha = 0.75, blend = "BLEND", snap = 0.6, snapTime = 0.12 },
    drum = { count = 5, gap = 0.09, amp = 0.05 },
    glowColor = CHAT, glowAlpha = 0.2,
    particles2 = { tex = "chatbubbleL", count = 0, critCount = 7, size = { 14, 22 }, aspect = 2, speed = { 30, 70 }, dir = { 60, 120 },
                   spread = { 120, 10 }, delay = { 0.1, 0.5 }, gravity = 20, life = { 0.6, 1.0 }, color = { 1, 0.85, 0.65 }, blend = "BLEND", drag = 0.5, shrink = 0 },
    onSpawn = barrensSpawn, onUpdate = barrensUpdate,
})

---------------------------------------------------------------------------
-- Princess: Brackwell Pumpkin Patch's prize boar charges through; crits
-- crown her.
---------------------------------------------------------------------------
local PINKY = { 1, 0.75, 0.85 }
add("princess", {
    group = "world", listNote = "Elwynn Forest",
    name = "Princess", tagline = "The prize boar of Brackwell Pumpkin Patch trots past every hit; crits send her charging through and crown her.",
    font = F.morpheus, size = 26, outline = "THICKOUTLINE",
    color = { 1, 0.78, 0.86 }, physColor = { 1, 0.9, 0.94 }, spellColor = { 1, 0.6, 0.75 },
    layers = { { x = 2, y = -2, color = { 0.4, 0.08, 0.2, 1 } } },
    motion = "rise", motionArgs = { speed = 16 },
    dur = 1.2, critDur = 1.85, critScale = 1.5, pop = 0.15, shake = 4, shakeAt = 0.25,
    hitPieces = {
        { tex = "boar", size = { 40, 20 }, x = 70, y = -22, from = { -70, -22 }, ease = "linear", move = 0.8, life = 0.85, rock = { at = 0, n = 6, gap = 0.12, amp = 0.08 },
          color = WHITE, alpha = 1, blend = "BLEND" },
    },
    critPieces = {
        { tex = "groundring", size = { 170, 60 }, y = -44, delay = 0.25, grow = 0.6, life = 0.5, color = { 0.85, 0.7, 0.5 }, alpha = 0.8 },
        { tex = "boar", size = { 96, 48 }, x = 30, y = -24, from = { -190, -24 }, move = 0.32, rock = { at = 0, n = 4, gap = 0.08, amp = 0.1 }, hold = true,
          color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "crown", size = { 30, 15 }, x = 56, y = 4, from = { 56, 40 }, ease = "in", move = 0.16, delay = 0.45, wobble = { 0.25, 30, 6 }, hold = true,
          color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "holystar", size = 44, x = 56, y = 6, delay = 0.6, snap = 0.3, snapTime = 0.08, life = 0.3, color = GOLD, alpha = 1 },
    },
    critTitle = { text = "SQUEE!", x = 12, y = 40, size = 12, font = F.morpheus, pop = 1.2, delay = 0.3, colors = { PINKY, WHITE }, shadowColor = { 0.4, 0.08, 0.2 } },
    glowColor = PINKY, glowAlpha = 0.25,
    particles = { tex = "puff", count = 1, critCount = 8, size = { 10, 16 }, speed = { 15, 40 }, dir = { 60, 120 },
                  origin = { 0, -40 }, spread = { 140, 6 }, delay = { 0, 0.3 }, gravity = 10, life = { 0.5, 0.8 }, color = { 0.8, 0.66, 0.48 }, blend = "BLEND", drag = 1 },
})

---------------------------------------------------------------------------
-- Deeprun Tram: the tram rattles past; on crits something with a long neck
-- rises out of the water below the tracks.
---------------------------------------------------------------------------
local DEEP = { 0.15, 0.4, 0.55 }
add("deepruntram", {
    group = "world", listNote = "Deeprun Tram",
    name = "Deeprun Tram", tagline = "The tram rattles past every hit; on crits something long-necked rises from the water under the tracks.",
    font = F.friz, size = 25, outline = "THICKOUTLINE",
    color = { 0.85, 0.93, 1 }, physColor = { 0.93, 0.97, 1 }, spellColor = { 0.55, 0.8, 1 },
    layers = { { x = 2, y = -2, color = { 0.04, 0.12, 0.25, 1 } } },
    motion = "rise", motionArgs = { speed = 12 },
    dur = 1.2, critDur = 2.0, critScale = 1.45, pop = 0.1, shake = 3,
    drum = { count = 6, gap = 0.13, amp = 0.04 },
    critTitle = { text = "ALL ABOARD!", y = 40, size = 13, font = F.friz, pop = 1.2, delay = 0.05,
                  colors = { { 1, 0.85, 0.45 }, WHITE }, shadowColor = { 0.04, 0.12, 0.25 } },
    critDecor = { tex = "glow", size = { 200, 70 }, y = -56, color = { 0.3, 0.7, 0.9 }, alpha = 0.45, delay = 0.5 },
    particles2 = { tex = "drop", count = 0, critCount = 10, size = { 4, 8 }, aspect = 0.6, speed = { 60, 130 }, dir = { 50, 130 },
                   origin = { 48, -52 }, delay = 0.55, gravity = -320, life = { 0.5, 0.8 }, color = { 0.6, 0.88, 1 }, blend = "BLEND" },
    hitPieces = {
        { tex = "pixel", size = { 120, 2 }, y = -28, life = 0.8, color = { 0.55, 0.58, 0.62 }, alpha = 0.9, blend = "BLEND" },
        { tex = "tramcar", size = { 52, 26 }, x = 70, y = -16, from = { -70, -16 }, ease = "linear", move = 0.8, life = 0.85, jitter = { 0.6, 0.8 },
          color = WHITE, alpha = 1, blend = "BLEND" },
    },
    critPieces = {
        { tex = "pixel", size = { 300, 30 }, y = -56, hold = true, color = DEEP, alpha = 0.55, blend = "BLEND" },
        { tex = "seaserpent", size = { 34, 68 }, x = 48, y = -36, reveal = "up", move = 0.35, delay = 0.55, hold = true,
          after = { at = 1.35, move = 0.4, y = -90, ease = "in" }, color = { 0.35, 0.62, 0.5 }, alpha = 1, blend = "BLEND" },
        { tex = "pixel", size = { 300, 2.5 }, y = -30, hold = true, color = { 0.6, 0.62, 0.66 }, alpha = 1, blend = "BLEND" },
        { tex = "tramcar", size = { 104, 52 }, x = 220, y = -4, from = { -220, -4 }, ease = "linear", move = 1.1, life = 1.15, jitter = { 0.8, 1.1 },
          color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "novaring", size = 50, x = 48, y = -52, delay = 0.55, grow = 0.8, life = 0.5, color = { 0.6, 0.85, 1 }, alpha = 0.7 },
    },
    glowColor = { 0.5, 0.75, 1 }, glowAlpha = 0.2,
    particles = { tex = "bubble", count = 0, critCount = 10, size = { 4, 8 }, speed = { 15, 40 }, dir = { 70, 110 },
                  origin = { 48, -56 }, spread = { 40, 6 }, delay = { 0.5, 1.0 }, gravity = 20, life = { 0.5, 0.9 }, color = { 0.6, 0.9, 1 } },
})

---------------------------------------------------------------------------
-- CLUCK!: a chicken bobs by each hit; crits are a battle chicken bursting
-- out in a storm of feathers.
---------------------------------------------------------------------------
add("cluck", {
    group = "world", listNote = "Chickens",
    name = "CLUCK!", tagline = "A chicken bobs by every hit; crits are a battle chicken bursting out in a storm of feathers.",
    font = F.skurri, size = 27, outline = "THICKOUTLINE",
    color = { 1, 0.95, 0.82 }, physColor = { 1, 0.98, 0.92 }, spellColor = { 1, 0.7, 0.3 },
    layers = { { x = 2, y = -2, color = { 0.45, 0.2, 0, 1 } } },
    motion = "rise", motionArgs = { speed = 16 },
    dur = 1.15, critDur = 1.8, critScale = 1.5, pop = 0.2, shake = 3, shakeAt = 0.2,
    hitPieces = {
        { tex = "chicken", size = 26, x = -40, y = -6, rock = { at = 0, n = 4, gap = 0.16, amp = 0.2 }, life = 0.8, color = WHITE, alpha = 1, blend = "BLEND" },
    },
    critPieces = {
        { tex = "groundring", size = { 150, 55 }, y = -40, delay = 0.2, grow = 0.6, life = 0.45, color = { 0.9, 0.85, 0.7 }, alpha = 0.7 },
        { tex = "chicken", size = 64, x = 52, y = 6, from = { 52, -40 }, move = 0.2, delay = 0.12, flap = { 0.18, 30 }, life = 1.2,
          color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "holystar", size = 80, x = 52, y = 6, delay = 0.2, snap = 0.3, snapTime = 0.08, life = 0.25, color = { 1, 0.95, 0.75 }, alpha = 1 },
    },
    critTitle = { text = "CLUCK!", x = 52, y = 46, size = 14, font = F.skurri, pop = 1.4, delay = 0.22, colors = { { 1, 0.8, 0.2 }, WHITE, { 1, 0.3, 0.2 } }, shadowColor = { 0.4, 0.15, 0 } },
    particles = { tex = "feather", count = 0, critCount = 14, size = { 8, 14 }, speed = { 60, 150 }, dir = { 0, 360 },
                  origin = { 52, 6 }, delay = 0.2, gravity = -60, life = { 0.7, 1.1 }, color = { 0.98, 0.96, 0.9 }, blend = "BLEND", spin = 4, sway = true, drag = 2 },
})

---------------------------------------------------------------------------
-- Jumper Cables: goblin engineering. Clamps spark on hits; crits clamp on
-- both sides, CLEAR!, and the charge jumps across.
---------------------------------------------------------------------------
local ZAP = { 0.6, 0.85, 1 }
add("jumpercables", {
    group = "world", listNote = "Engineering",
    name = "Jumper Cables", tagline = "Goblin engineering: clamps spark beside every hit; crits clamp on both sides, call CLEAR! and the charge jumps across.",
    font = F.block, size = 23, outline = "OUTLINE",
    color = { 0.9, 0.97, 1 }, physColor = { 0.95, 0.98, 1 }, spellColor = { 0.55, 0.85, 1 },
    layers = { { x = 2, y = -2, color = { 0.05, 0.12, 0.25, 1 } } },
    motion = "zap", motionArgs = { speed = 16, step = 0.05, jolt = 3 },
    dur = 1.1, critDur = 1.75, critScale = 1.5, pop = 0.1, shake = 6, shakeAt = 0.3,
    hitPieces = {
        { tex = "cableclamp", size = { 30, 15 }, x = -40, y = -10, life = 0.6, color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "spark", size = 12, x = -26, y = -10, delay = 0.08, flicker = true, life = 0.3, color = { 1, 0.95, 0.6 }, alpha = 1 },
    },
    critPieces = {
        { tex = "cableclamp", size = { 52, 26 }, x = -58, y = -6, from = { -120, -6 }, move = 0.15, hold = true, color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "cableclamp", size = { 52, 26 }, x = 58, y = -6, rot = math.pi, from = { 120, -6 }, move = 0.15, hold = true, color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "forkbolt", size = { 24, 96 }, y = -6, rot = math.pi / 2, delay = 0.3, life = 0.35, flicker = true, front = true, color = ZAP, alpha = 1 },
        { tex = "forkbolt", size = { 20, 96 }, y = -2, rot = -math.pi / 2, delay = 0.36, life = 0.3, flicker = true, front = true, color = WHITE, alpha = 1 },
        { tex = "holystar", size = 110, delay = 0.3, snap = 0.3, snapTime = 0.08, life = 0.25, color = ZAP, alpha = 1 },
        { tex = "smoke", size = 70, x = -40, y = 30, delay = 0.6, snap = 0.5, snapTime = 0.3, spin = 0.6, life = 0.9, color = { 0.6, 0.6, 0.62 }, alpha = 0.45, blend = "BLEND" },
    },
    critTitle = { text = "CLEAR!", y = 40, size = 13, font = F.block, pop = 1.2, delay = 0.12, colors = { WHITE, ZAP }, shadowColor = { 0.05, 0.12, 0.25 } },
    particles = { tex = "spark", count = 1, critCount = 14, size = { 3, 6 }, aspect = 0.4, speed = { 90, 190 }, dir = { 0, 360 },
                  delay = 0.3, gravity = -200, life = { 0.25, 0.5 }, color = { 1, 0.95, 0.6 }, altColor = ZAP, orient = true },
})

---------------------------------------------------------------------------
-- Mr. Pinchy: the magical crawdad clacks under each hit; crits clack once
-- more and grant a wish.
---------------------------------------------------------------------------
add("mrpinchy", {
    group = "world", listNote = "Fishing",
    name = "Mr. Pinchy", tagline = "The magical crawdad clacks under every hit; crits clack once more and grant a wish in a swirl of light.",
    font = F.morpheus, size = 26, outline = "THICKOUTLINE",
    color = { 1, 0.86, 0.78 }, physColor = { 1, 0.94, 0.9 }, spellColor = { 1, 0.6, 0.45 },
    layers = { { x = 2, y = -2, color = { 0.4, 0.08, 0.02, 1 } } },
    motion = "rise", motionArgs = { speed = 16 },
    dur = 1.2, critDur = 1.9, critScale = 1.5, pop = 0.15,
    hitPieces = {
        { tex = "crawdad", size = 26, x = 38, y = -14, pulse = { 0.08, 26 }, life = 0.7, color = WHITE, alpha = 1, blend = "BLEND" },
    },
    critPieces = {
        { tex = "novaring", size = 60, y = -36, delay = 0.05, grow = 0.6, life = 0.45, color = { 0.55, 0.85, 1 }, alpha = 0.6 },
        { tex = "crawdad", size = 58, y = -34, from = { 0, -70 }, move = 0.2, pulse = { 0.08, 22 }, hold = true, color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "rezspiral", size = { 90, 170 }, y = 20, delay = 0.45, snap = 0.6, snapTime = 0.2, life = 1.0, color = GOLD, alpha = 0.7 },
        { tex = "holystar", size = 100, y = 6, delay = 0.45, snap = 0.3, snapTime = 0.08, life = 0.35, color = { 1, 0.95, 0.7 }, alpha = 1 },
    },
    critTitle = { text = "A wish!", y = 46, size = 12, font = F.morpheus, pop = 1.1, delay = 0.5, colors = { GOLD, WHITE }, shadowColor = { 0.3, 0.15, 0 } },
    particles = { tex = "twinkle", count = 0, critCount = 14, size = { 6, 11 }, speed = { 30, 90 }, dir = { 0, 360 },
                  delay = 0.45, gravity = 20, life = { 0.6, 1.0 }, color = GOLD, altColor = WHITE },
    particles2 = { tex = "bubble", count = 1, critCount = 6, size = { 4, 8 }, speed = { 15, 35 }, dir = { 70, 110 },
                   origin = { 0, -30 }, gravity = 20, life = { 0.5, 0.8 }, color = { 0.6, 0.9, 1 } },
})

---------------------------------------------------------------------------
-- Bang the Gong: Zul'Farrak's gong. Hits tap it; crits bang it, and the
-- sound rolls out across the sand.
---------------------------------------------------------------------------
local BRONZE = { 1, 0.78, 0.35 }
local gongCrit = {
    { tex = "groundring", size = { 190, 70 }, y = -50, delay = 0.12, grow = 0.6, life = 0.6, color = { 0.95, 0.8, 0.5 }, alpha = 0.8 },
    { tex = "gong", size = 120, y = 12, jitter = { 2.5, 0.45 }, delay = 0, snap = 0.7, snapTime = 0.12, hold = true, color = WHITE, alpha = 1, blend = "BLEND" },
    { tex = "holystar", size = 100, y = 10, delay = 0.12, snap = 0.3, snapTime = 0.08, life = 0.22, color = BRONZE, alpha = 0.7 },
}
for i = 0, 2 do
    gongCrit[#gongCrit + 1] = { tex = "ring", size = 80, y = 10, delay = 0.12 + i * 0.16, grow = 1.6, life = 0.55, color = BRONZE, alpha = 0.55 }
end
add("bangthegong", {
    group = "world", listNote = "Zul'Farrak",
    name = "Bang the Gong", tagline = "Hits tap Zul'Farrak's gong; crits bang it, and the sound rolls out in rings across the sand.",
    font = F.skurri, size = 27, outline = "THICKOUTLINE",
    color = { 1, 0.88, 0.6 }, physColor = { 1, 0.94, 0.8 }, spellColor = { 1, 0.66, 0.3 },
    layers = { { x = 2, y = -2, color = { 0.35, 0.18, 0, 1 } } },
    motion = "rise", motionArgs = { speed = 14 },
    dur = 1.15, critDur = 1.85, critScale = 1.5, pop = 0.25, shake = 7, shakeAt = 0.12,
    drum = { count = 3, gap = 0.16, amp = 0.1 },
    hitPieces = {
        { tex = "ring", size = 30, x = -40, y = 4, grow = 1.2, life = 0.4, color = BRONZE, alpha = 0.8 },
    },
    critPieces = gongCrit,
    critTitle = { text = "GONG!", y = 66, size = 15, font = F.skurri, pop = 1.4, delay = 0.12, colors = { BRONZE, WHITE }, shadowColor = { 0.35, 0.18, 0 } },
    glowColor = BRONZE, glowAlpha = 0.25,
    particles = { tex = "rock", count = 0, critCount = 8, size = { 4, 8 }, speed = { 40, 100 }, dir = { 60, 120 },
                  origin = { 0, -46 }, spread = { 140, 6 }, delay = 0.12, gravity = -300, life = { 0.4, 0.7 }, color = { 0.85, 0.72, 0.5 }, blend = "BLEND", spin = 5 },
})

---------------------------------------------------------------------------
-- Broken Tooth: the Badlands' fastest cat. Hits rake twice in a blink; crits
-- pounce in a flurry of six rakes.
---------------------------------------------------------------------------
local CLAWLIGHT = { 1, 0.9, 0.75 }
local toothCrit = {
    { tex = "cathead", size = 70, x = -40, y = 20, from = { -110, 30 }, move = 0.15, life = 0.6, color = { 0.42, 0.3, 0.2 }, alpha = 0.9, blend = "BLEND" },
}
for i = 0, 5 do
    toothCrit[#toothCrit + 1] = { tex = "claws", size = 58, x = -24 + i * 10, y = (i % 2) * 8 - 4, rot = (i % 2 == 0) and -0.35 or 0.4,
                                  delay = 0.1 + i * 0.06, snap = 0.5, snapTime = 0.05, life = 0.3, front = true, color = CLAWLIGHT, alpha = 1 }
end
toothCrit[#toothCrit + 1] = { tex = "splat", size = 40, rot = 1, delay = 0.2, snap = 0.3, snapTime = 0.1, life = 0.9, color = { 0.6, 0.04, 0.04 }, alpha = 0.85, blend = "BLEND" }
add("brokentooth", {
    group = "world", listNote = "Badlands",
    name = "Broken Tooth", tagline = "The Badlands' fastest cat: hits rake twice in a blink; crits pounce in a flurry of six.",
    font = F.skurri, size = 27, outline = "THICKOUTLINE",
    color = { 1, 0.85, 0.62 }, physColor = { 1, 0.93, 0.8 }, spellColor = { 1, 0.6, 0.35 },
    layers = { { x = 2, y = -2, color = { 0.35, 0.1, 0, 1 } } },
    motion = "rise", motionArgs = { speed = 20 },
    dur = 1.0, critDur = 1.6, critScale = 1.5, pop = 0.1,
    twin = { at = 0.04, gap = 0.08, px = 4 },
    drum = { count = 6, gap = 0.06, amp = 0.06 },
    hitPieces = {
        { tex = "claws", size = 34, x = -6, rot = -0.3, snap = 0.5, snapTime = 0.05, life = 0.2, front = true, color = CLAWLIGHT, alpha = 1 },
        { tex = "claws", size = 34, x = 8, rot = 0.35, delay = 0.08, snap = 0.5, snapTime = 0.05, life = 0.2, front = true, color = CLAWLIGHT, alpha = 1 },
    },
    critPieces = toothCrit,
    glowColor = { 1, 0.6, 0.3 }, glowAlpha = 0.2,
    particles = { tex = "spark", count = 0, critCount = 12, size = { 3, 6 }, aspect = 0.4, speed = { 90, 180 }, dir = { 0, 360 },
                  delay = 0.1, gravity = -100, life = { 0.2, 0.4 }, color = CLAWLIGHT, orient = true },
})

---------------------------------------------------------------------------
-- Undercut!: every hit wears a price tag in gold; crits get undercut by a
-- single copper.
---------------------------------------------------------------------------
local TAG = { 0.96, 0.9, 0.72 }
add("undercut", {
    group = "world", listNote = "Auction House",
    name = "Undercut!", tagline = "Every hit wears a price tag in gold; crits get undercut by a single copper.",
    font = F.friz, size = 23, outline = "THICKOUTLINE",
    format = "%sg", critFormat = "%sg",
    color = { 1, 0.85, 0.3 }, physColor = { 1, 0.92, 0.55 }, spellColor = { 1, 0.75, 0.25 },
    layers = { { x = 1.5, y = -1.5, color = { 0.3, 0.18, 0, 1 } } },
    motion = "rise", motionArgs = { speed = 14 },
    dur = 1.15, critDur = 1.85, critScale = 1.45, pop = 0.15,
    hitPieces = {
        { tex = "pricetag", size = { 100, 25 }, x = 4, rot = -0.04, snap = 0.8, snapTime = 0.12, life = 0.8, color = TAG, alpha = 0.85, blend = "BLEND" },
    },
    critPieces = {
        { tex = "pricetag", size = { 140, 35 }, x = 6, rot = -0.05, snap = 0.8, snapTime = 0.12, hold = true, color = TAG, alpha = 0.9, blend = "BLEND" },
        { tex = "pricetag", size = { 110, 28 }, x = 26, y = -30, rot = 0.1, from = { 140, -30 }, move = 0.12, delay = 0.45, hold = true,
          color = { 1, 0.45, 0.4 }, alpha = 1, blend = "BLEND" },
        { tex = "holystar", size = 60, x = 26, y = -30, delay = 0.55, snap = 0.3, snapTime = 0.08, life = 0.25, color = { 1, 0.6, 0.5 }, alpha = 1 },
    },
    critTitle = { text = "Undercut by 1c!", x = 22, y = -30, size = 9, font = F.friz, pop = 1, delay = 0.55, colors = { WHITE }, shadowColor = { 0.4, 0.05, 0.02 } },
    glowColor = GOLD, glowAlpha = 0.2,
    particles = { tex = "coin", count = 0, critCount = 8, size = { 7, 11 }, speed = { 50, 120 }, dir = { 40, 140 },
                  delay = 0.45, gravity = -380, life = { 0.5, 0.8 }, spin = 6, color = GOLD, blend = "BLEND" },
})

---------------------------------------------------------------------------
-- Need Roll: the loot dice. A die tumbles by each hit; crits roll Need on
-- the loot bar and win.
---------------------------------------------------------------------------
local NEEDGREEN = { 0.35, 0.95, 0.4 }
add("needroll", {
    group = "world", listNote = "Loot",
    name = "Need Roll", tagline = "A loot die tumbles by every hit; crits roll Need, the loot bar fills, and you win.",
    font = F.friz, size = 25, outline = "THICKOUTLINE",
    color = { 0.9, 1, 0.9 }, physColor = { 0.95, 1, 0.95 }, spellColor = { 0.55, 1, 0.6 },
    layers = { { x = 2, y = -2, color = { 0.02, 0.2, 0.05, 1 } } },
    motion = "rise", motionArgs = { speed = 14 },
    dur = 1.15, critDur = 1.85, critScale = 1.45, pop = 0.15,
    hitPieces = {
        { tex = "lootdie", size = 16, x = 40, y = -10, from = { 70, 10 }, move = 0.35, spin = -10, life = 0.6, color = WHITE, alpha = 1, blend = "BLEND" },
    },
    critPieces = {
        { tex = "pixel", size = { 124, 16 }, y = -30, hold = true, color = { 0.05, 0.05, 0.05 }, alpha = 0.85, blend = "BLEND" },
        { tex = "pixel", size = { 120, 12 }, y = -30, reveal = "right", move = 0.6, hold = true, color = { 0.2, 0.75, 0.3 }, alpha = 1, blend = "BLEND" },
        { tex = "lootdie", size = 28, x = 74, y = -30, from = { 140, 20 }, move = 0.45, spin = -14, wobble = { 0.3, 30, 6 }, hold = true,
          color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "holystar", size = 70, x = 74, y = -30, delay = 0.45, snap = 0.3, snapTime = 0.08, life = 0.25, color = NEEDGREEN, alpha = 1 },
    },
    critTitle = { text = "NEED", x = -50, y = -30, size = 12, font = F.friz, pop = 1.2, delay = 0.5, colors = { NEEDGREEN, WHITE }, shadowColor = { 0.02, 0.2, 0.05 } },
    glowColor = NEEDGREEN, glowAlpha = 0.2,
    particles = { tex = "twinkle", count = 0, critCount = 8, size = { 6, 10 }, speed = { 30, 80 }, dir = { 40, 140 },
                  delay = 0.5, gravity = 0, life = { 0.4, 0.8 }, color = NEEDGREEN, altColor = WHITE },
})

---------------------------------------------------------------------------
-- Noggenfogger: the elixir's three effects in turn. Crits flash to a
-- skeleton, drift down on a feather, then shrink.
---------------------------------------------------------------------------
local NOGG = { 0.7, 0.55, 1 }
add("noggenfogger", {
    group = "world", listNote = "Gadgetzan",
    name = "Noggenfogger", tagline = "The elixir's three effects in turn: crits flash to a skeleton, drift down on a feather, then shrink.",
    font = F.morpheus, size = 26, outline = "THICKOUTLINE",
    color = { 0.95, 0.88, 1 }, physColor = { 0.97, 0.94, 1 }, spellColor = { 0.75, 0.55, 1 },
    layers = { { x = 2, y = -2, color = { 0.2, 0.06, 0.35, 1 } } },
    motion = "rise", motionArgs = { speed = 12 },
    dur = 1.15, critDur = 1.95, critScale = 1.5, pop = 0, noSpring = true,
    critScaleKeys = { { 0, 1 }, { 1.15, 1 }, { 1.35, 0.45 }, { 1.95, 0.45 } },
    hitPieces = {
        { tex = "smoke", size = 30, x = -30, y = 4, snap = 0.4, snapTime = 0.2, life = 0.5, color = NOGG, alpha = 0.6 },
    },
    critPieces = {
        { tex = "smoke", size = 110, steady = true, life = 0.5, snap = 0.4, snapTime = 0.2, color = NOGG, alpha = 0.6 },
        { tex = "skull", size = 54, y = 4, delay = 0.05, snap = 1.4, snapTime = 0.1, life = 0.42, front = true, color = { 0.95, 0.93, 0.85 }, alpha = 0.8 },
        { tex = "feather", size = { 20, 44 }, x = 34, y = -10, from = { 34, 40 }, rot = 0.5, move = 0.7, delay = 0.5, flap = { 0.35, 6 }, life = 0.8,
          color = { 0.95, 0.93, 0.98 }, alpha = 1, blend = "BLEND" },
        { tex = "holystar", size = 70, steady = true, delay = 1.15, snap = 0.3, snapTime = 0.08, life = 0.25, color = NOGG, alpha = 1 },
    },
    critTitle = { text = "Noggenfogger!", y = 44, size = 11, font = F.morpheus, pop = 1, delay = 0.05, colors = { NOGG, WHITE }, shadowColor = { 0.2, 0.06, 0.35 } },
    glowColor = NOGG, glowAlpha = 0.25,
})

---------------------------------------------------------------------------
-- Many Whelps: a whelp flits past each hit; crits loose the whole brood.
---------------------------------------------------------------------------
local WHELP = { 0.68, 0.24, 0.18 }
local whelpCrit = {}
for i = 1, 4 do
    whelpCrit[i] = { tex = "whelp", size = 36, pivot = { 0, -46 }, rot = i * math.pi / 2, spin = 4.5, delay = 0.05, life = 1.2, flap = { 0.15, 28 },
                     color = WHELP, alpha = 1, blend = "BLEND" }
end
add("manywhelps", {
    group = "world", listNote = "Onyxia's Lair",
    name = "Many Whelps", tagline = "A whelp flits past every hit; crits loose the whole brood. Handle it.",
    font = F.skurri, size = 27, outline = "THICKOUTLINE",
    color = { 1, 0.78, 0.55 }, physColor = { 1, 0.9, 0.78 }, spellColor = { 1, 0.5, 0.25 },
    layers = { { x = 2, y = -2, color = { 0.35, 0.05, 0, 1 } } },
    motion = "rise", motionArgs = { speed = 16 },
    dur = 1.15, critDur = 1.85, critScale = 1.5, pop = 0.15,
    hitPieces = {
        { tex = "whelp", size = 22, x = 70, y = 16, from = { -70, 0 }, move = 0.7, ease = "linear", flap = { 0.15, 30 }, life = 0.75, color = WHELP, alpha = 1, blend = "BLEND" },
    },
    critPieces = whelpCrit,
    critTitle = { text = "MANY WHELPS!", y = 50, size = 13, font = F.skurri, pop = 1.4, delay = 0.25, colors = { { 1, 0.6, 0.3 }, WHITE, { 1, 0.35, 0.2 } }, shadowColor = { 0.35, 0.05, 0 } },
    glowColor = { 1, 0.45, 0.2 }, glowAlpha = 0.25,
    particles = { tex = "whelp", count = 0, critCount = 12, size = { 20, 30 }, speed = { 60, 130 }, dir = { 0, 360 },
                  delay = { 0.1, 0.5 }, gravity = 0, life = { 0.9, 1.3 }, color = WHELP, blend = "BLEND", sway = true, drag = 0.5, shrink = 0 },
    particles2 = { tex = "spark", count = 0, critCount = 10, size = { 3, 6 }, speed = { 40, 90 }, dir = { 60, 120 },
                   delay = 0.2, gravity = 30, life = { 0.4, 0.7 }, color = { 1, 0.55, 0.2 } },
})

---------------------------------------------------------------------------
-- Lost in Battle: Mankrik's quest. A quest mark appears by each hit; crits
-- find what he was looking for, and the quest completes.
---------------------------------------------------------------------------
local QUEST = { 1, 0.82, 0.1 }
local lostSpawn, lostUpdate = labels(nil, {
    { text = "Beaten Corpse", y = -48, size = 9, delay = 0.35, color = { 0.95, 0.9, 0.75 } },
}, F.friz)
add("lostinbattle", {
    group = "world", listNote = "The Barrens",
    name = "Lost in Battle", tagline = "Mankrik's quest: a quest mark appears by every hit; crits find what he was looking for, and the quest completes.",
    font = F.friz, size = 25, outline = "THICKOUTLINE",
    color = { 1, 0.9, 0.62 }, physColor = { 1, 0.95, 0.82 }, spellColor = { 1, 0.75, 0.35 },
    layers = { { x = 2, y = -2, color = { 0.3, 0.18, 0.02, 1 } } },
    motion = "rise", motionArgs = { speed = 12 },
    dur = 1.2, critDur = 1.95, critScale = 1.45, pop = 0.1,
    hitPieces = {
        { tex = "questmark", size = { 10, 20 }, x = 36, y = 12, snap = 1.6, snapTime = 0.1, wobble = { 0.2, 30, 6 }, life = 0.7, color = WHITE, alpha = 1, blend = "BLEND" },
    },
    critPieces = {
        { tex = "groundring", size = { 160, 56 }, y = -40, delay = 0.3, grow = 0.4, life = 0.6, color = { 0.8, 0.65, 0.4 }, alpha = 0.6 },
        { tex = "corpse", size = { 96, 24 }, y = -36, delay = 0.25, snap = 0.8, snapTime = 0.15, hold = true, color = { 0.72, 0.58, 0.42 }, alpha = 1, blend = "BLEND" },
        { tex = "questturn", size = { 18, 36 }, y = 46, from = { 0, 70 }, move = 0.2, delay = 0.55, wobble = { 0.25, 30, 6 }, hold = true, color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "holystar", size = 60, y = 46, delay = 0.62, snap = 0.3, snapTime = 0.08, life = 0.3, color = QUEST, alpha = 1 },
    },
    critTitle = { text = "Quest complete", y = 72, size = 11, font = F.friz, pop = 0.8, delay = 0.62, colors = { QUEST, WHITE }, shadowColor = { 0.3, 0.18, 0 } },
    glowColor = QUEST, glowAlpha = 0.2,
    particles = { tex = "twinkle", count = 0, critCount = 8, size = { 6, 10 }, speed = { 20, 60 }, dir = { 60, 120 },
                  origin = { 0, 46 }, delay = 0.6, gravity = 20, life = { 0.5, 0.9 }, color = QUEST },
    onSpawn = lostSpawn, onUpdate = lostUpdate,
})
