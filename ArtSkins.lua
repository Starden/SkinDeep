local _, ns = ...

-- Art styles: numbers made the way artists make things (stained glass,
-- paper folding, watercolor, a neon tube, chalk, a blueprint, clay). On the
-- Styles tab, each earned by a feat (Feats.lua).

local F = ns.Fonts
local add = ns.AddSkin
local WHITE = { 1, 1, 1 }

---------------------------------------------------------------------------
-- Stained Glass: a rose window glows behind the number; crits shatter it
-- into colored shards.
---------------------------------------------------------------------------
add("stainedglass", {
    name = "Stained Glass", tagline = "A rose window glows behind every hit; crits shatter it into a spray of colored glass.",
    font = F.morpheus, size = 26, outline = "THICKOUTLINE",
    color = { 1, 0.95, 0.82 }, physColor = { 1, 0.98, 0.92 }, spellColor = { 1, 0.78, 0.4 },
    layers = { { x = 2, y = -2, color = { 0.12, 0.08, 0.06, 1 } } },
    motion = "rise", motionArgs = { speed = 16 },
    dur = 1.2, critDur = 1.8, critScale = 1.5, pop = 0.15,
    hitPieces = {
        { tex = "glow", size = 70, life = 0.7, color = { 1, 0.85, 0.6 }, alpha = 0.35 },
        { tex = "rosewindow", size = 56, snap = 0.8, snapTime = 0.15, life = 0.7, color = WHITE, alpha = 0.75, blend = "BLEND" },
    },
    critPieces = {
        { tex = "glow", size = 170, life = 0.9, color = { 1, 0.85, 0.6 }, alpha = 0.5 },
        { tex = "rosewindow", size = 118, snap = 0.85, snapTime = 0.15, life = 0.62, color = WHITE, alpha = 0.95, blend = "BLEND" },
        { tex = "holystar", size = 130, delay = 0.5, snap = 0.3, snapTime = 0.08, life = 0.28, color = { 1, 0.95, 0.8 }, alpha = 1 },
    },
    particles = { tex = "glassshard", count = 0, critCount = 22, size = { 10, 18 }, speed = { 70, 170 }, dir = { 0, 360 },
                  delay = 0.5, gravity = -240, life = { 0.6, 1.0 }, randomColor = true, blend = "BLEND", spin = 7, drag = 0.6 },
    particles2 = { tex = "twinkle", count = 1, critCount = 10, size = { 6, 10 }, speed = { 40, 100 }, dir = { 0, 360 },
                   delay = 0.5, gravity = 0, life = { 0.4, 0.7 }, color = { 1, 0.95, 0.8 } },
})

---------------------------------------------------------------------------
-- Origami: a paper crane folds open behind each crit and flies off.
---------------------------------------------------------------------------
local PAPER = { 1, 0.97, 0.9 }
add("origami", {
    name = "Origami", tagline = "A paper crane flutters past every hit; crits fold one open behind the number and send it flying.",
    font = F.friz, size = 25, outline = "THICKOUTLINE",
    color = PAPER, physColor = { 1, 0.99, 0.96 }, spellColor = { 1, 0.7, 0.62 },
    layers = { { x = 2, y = -2, color = { 0.55, 0.12, 0.08, 1 } } },
    motion = "rise", motionArgs = { speed = 14, sway = 4, freq = 3 },
    dur = 1.2, critDur = 1.9, critScale = 1.5, pop = 0.1,
    hitPieces = {
        { tex = "crane", size = { 40, 20 }, x = 46, y = 30, from = { -20, 6 }, move = 0.8, flap = { 0.15, 14 }, life = 0.85, color = WHITE, alpha = 1, blend = "BLEND" },
    },
    critPieces = {
        { tex = "crane", size = { 128, 64 }, y = 10, fromSize = { 8, 64 }, move = 0.28, flap = { 0.06, 12 }, hold = true,
          after = { at = 0.95, move = 0.6, x = 150, y = 110, size = { 64, 32 }, ease = "in" }, color = WHITE, alpha = 1, blend = "BLEND" },
        { tex = "holystar", size = 60, x = 44, y = 26, delay = 0.3, snap = 0.3, snapTime = 0.08, life = 0.25, color = PAPER, alpha = 0.9 },
        { tex = "crane", size = { 56, 28 }, x = -60, y = 40, fromSize = { 4, 28 }, move = 0.25, delay = 0.2, flap = { 0.1, 14 }, hold = true,
          after = { at = 1.0, move = 0.6, x = 60, y = 130, ease = "in" }, color = { 1, 0.85, 0.5 }, alpha = 1, blend = "BLEND" },
        { tex = "crane", size = { 48, 24 }, x = 70, y = 44, fromSize = { 4, 24 }, move = 0.25, delay = 0.32, flap = { 0.1, 16 }, hold = true,
          after = { at = 1.05, move = 0.6, x = 190, y = 120, ease = "in" }, color = { 0.6, 0.8, 1 }, alpha = 1, blend = "BLEND" },
    },
    critDecor = { tex = "glow", size = { 180, 100 }, color = { 1, 0.9, 0.8 }, alpha = 0.3, snap = 0.6, snapTime = 0.2 },
    particles2 = { tex = "twinkle", count = 0, critCount = 8, size = { 6, 10 }, speed = { 30, 80 }, dir = { 30, 150 },
                   delay = 0.3, gravity = 0, life = { 0.4, 0.8 }, color = PAPER },
    particles = { tex = "pixel", count = 0, critCount = 10, size = { 4, 7 }, speed = { 40, 100 }, dir = { 30, 150 },
                  delay = 0.28, gravity = -120, life = { 0.6, 1.0 }, color = { 0.95, 0.42, 0.34 }, altColor = PAPER, blend = "BLEND", spin = 6, sway = true },
})

---------------------------------------------------------------------------
-- Watercolor: pigment blooms behind each hit; crits bleed three colors
-- together and drip.
---------------------------------------------------------------------------
local BLUEWASH, ROSE, OCHRE = { 0.35, 0.6, 1 }, { 1, 0.42, 0.55 }, { 1, 0.78, 0.25 }
local function blot(color, x, y, size, delay, life)
    return { tex = "waterblot", size = size, x = x, y = y, rot = x * 0.05, delay = delay, snap = 0.35, snapTime = 0.5, grow = 0.25,
              life = life, color = color, alpha = 0.75, blend = "BLEND" }
end
add("watercolor", {
    name = "Watercolor", tagline = "Pigment blooms behind every hit; crits bleed three colors together and drip down the page.",
    font = F.morpheus, size = 26, outline = "THICKOUTLINE",
    color = { 0.98, 0.97, 1 }, physColor = { 1, 1, 1 }, spellColor = { 0.75, 0.85, 1 },
    layers = { { x = 2, y = -2, color = { 0.12, 0.18, 0.35, 1 } } },
    motion = "rise", motionArgs = { speed = 12 },
    dur = 1.25, critDur = 1.95, critScale = 1.5, pop = 0.1,
    hitPieces = { blot(BLUEWASH, 0, -2, 60, 0, 0.9) },
    critPieces = { blot(BLUEWASH, -22, 4, 110, 0, 1.6), blot(ROSE, 22, -6, 100, 0.12, 1.55), blot(OCHRE, 4, 16, 90, 0.24, 1.5) },
    critDecor = { tex = "splat", size = 130, color = { 0.45, 0.4, 0.75 }, alpha = 0.45, blend = "BLEND", randomRot = true, snap = 0.3, snapTime = 0.15 },
    critCycle = { { 0.85, 0.92, 1 }, { 1, 0.86, 0.9 }, { 1, 0.95, 0.8 } }, cyclePeriod = 0.35,
    particles2 = { tex = "drop", count = 0, critCount = 12, size = { 4, 8 }, aspect = 0.7, speed = { 80, 160 }, dir = { 0, 360 },
                   delay = 0.05, gravity = -200, life = { 0.4, 0.7 }, randomColor = true, blend = "BLEND" },
    particles = { tex = "drop", count = 0, critCount = 7, size = { 5, 9 }, aspect = 0.6, speed = { 5, 20 }, dir = { 250, 290 },
                  origin = { 0, -30 }, spread = { 90, 6 }, delay = { 0.3, 0.8 }, gravity = -120, life = { 0.6, 1.0 }, randomColor = true, blend = "BLEND", drag = 0, shrink = 0 },
})

---------------------------------------------------------------------------
-- Neon Sign: every hit glows in a pink neon tube; crits flicker on, buzz
-- and spit sparks.
---------------------------------------------------------------------------
local NEONPINK, NEONOFF = { 1, 0.55, 0.88 }, { 0.3, 0.12, 0.22 }
add("neonsign", {
    name = "Neon Sign", tagline = "Every hit glows in a pink neon tube; crits flicker on in a frame of light, buzz and spit sparks.",
    font = F.arialn, size = 24, outline = "OUTLINE",
    color = { 1, 0.86, 0.96 }, physColor = { 1, 0.92, 0.98 }, spellColor = { 0.6, 0.9, 1 },
    layers = { { x = 1.5, y = 0, color = { 1, 0.2, 0.7, 0.9 } }, { x = -1.5, y = 0, color = { 1, 0.2, 0.7, 0.9 } },
               { x = 0, y = 1.5, color = { 1, 0.2, 0.7, 0.9 } }, { x = 0, y = -1.5, color = { 1, 0.2, 0.7, 0.9 } } },
    motion = "rise", motionArgs = { speed = 12 },
    dur = 1.2, critDur = 1.85, critScale = 1.5, pop = 0, noSpring = true,
    critCycle = { NEONPINK, NEONOFF, NEONPINK, NEONOFF, NEONOFF, NEONPINK, NEONPINK, NEONPINK, NEONOFF, NEONPINK, NEONPINK,
                  NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK, NEONPINK }, cyclePeriod = 0.06,
    hitPieces = { { tex = "glow", size = { 110, 50 }, life = 0.8, color = { 1, 0.25, 0.7 }, alpha = 0.4 } },
    critPieces = {
        { tex = "glow", size = { 190, 90 }, delay = 0.35, life = 1.3, color = { 1, 0.25, 0.7 }, alpha = 0.55 },
        { tex = "edgeframe", size = { 140, 56 }, delay = 0.35, pulse = { 0.02, 40 }, hold = true, color = { 0.4, 0.85, 1 }, alpha = 0.9 },
        { tex = "spark", size = 14, x = 66, y = 22, delay = 0.5, flicker = true, life = 0.4, color = { 1, 0.95, 0.6 }, alpha = 1 },
    },
    glowColor = { 1, 0.25, 0.7 }, glowAlpha = 0.4,
    particles = { tex = "spark", count = 0, critCount = 10, size = { 3, 6 }, aspect = 0.4, speed = { 60, 140 }, dir = { 200, 340 },
                  origin = { 66, 22 }, delay = 0.5, gravity = -260, life = { 0.3, 0.6 }, color = { 1, 0.95, 0.6 }, orient = true },
})

---------------------------------------------------------------------------
-- Chalkboard: numbers written in chalk; hits get underlined, crits circled
-- twice, in a puff of chalk dust.
---------------------------------------------------------------------------
local CHALK, YCHALK = { 0.95, 0.96, 0.92 }, { 1, 0.88, 0.35 }
add("chalkboard", {
    name = "Chalkboard", tagline = "Numbers written in chalk: hits get underlined; crits are circled twice in a puff of chalk dust.",
    font = F.script, size = 26, outline = "OUTLINE",
    color = CHALK, physColor = CHALK, spellColor = { 0.75, 0.95, 1 },
    layers = { { x = 2, y = -2, color = { 0.1, 0.2, 0.14, 0.9 } } },
    motion = "rise", motionArgs = { speed = 10 },
    fadeIn = 0.2,
    dur = 1.25, critDur = 1.9, critScale = 1.5, pop = 0, noFlash = true,
    hitPieces = {
        { tex = "chalkline", size = { 80, 8 }, y = -16, reveal = "right", move = 0.25, delay = 0.12, life = 0.9, color = CHALK, alpha = 0.9 },
    },
    critPieces = {
        { tex = "pixel", size = { 160, 74 }, hold = true, color = { 0.1, 0.22, 0.15 }, alpha = 0.55, blend = "BLEND" },
        { tex = "chalkline", size = { 120, 10 }, y = -20, reveal = "right", move = 0.25, delay = 0.2, hold = true, color = CHALK, alpha = 0.95 },
        { tex = "chalkcircle", size = { 140, 62 }, reveal = "right", move = 0.3, delay = 0.45, hold = true, color = YCHALK, alpha = 1 },
        { tex = "chalkcircle", size = { 132, 58 }, rot = 0.08, reveal = "left", move = 0.3, delay = 0.7, hold = true, color = YCHALK, alpha = 0.8 },
    },
    noGlow = true,
    particles = { tex = "glow", count = 1, critCount = 12, size = { 3, 6 }, speed = { 10, 30 }, dir = { 240, 300 },
                  origin = { 0, -20 }, spread = { 120, 10 }, delay = { 0.2, 0.9 }, gravity = -40, life = { 0.6, 1.0 }, color = CHALK, sway = true, drag = 0, shrink = 0 },
})

---------------------------------------------------------------------------
-- Blueprint: numbers drafted on a grid; crits get dimension lines.
---------------------------------------------------------------------------
local INKBLUE, DRAFT = { 0.88, 0.95, 1 }, { 0.75, 0.88, 1 }
add("blueprint", {
    name = "Blueprint", tagline = "Numbers drafted on a blueprint grid; crits get measured with dimension lines, to the millimeter.",
    font = F.arialn, size = 24, outline = "OUTLINE",
    format = "%s", critFormat = "%s mm",
    color = INKBLUE, physColor = { 0.95, 0.98, 1 }, spellColor = { 0.6, 0.85, 1 },
    layers = { { x = 1.5, y = -1.5, color = { 0.05, 0.15, 0.4, 1 } } },
    motion = "rise", motionArgs = { speed = 10 },
    dur = 1.2, critDur = 1.85, critScale = 1.5, pop = 0.1,
    hitPieces = {
        { tex = "bpgrid", size = { 96, 48 }, snap = 0.9, snapTime = 0.12, life = 0.8, color = DRAFT, alpha = 0.6 },
    },
    critPieces = {
        { tex = "pixel", size = { 176, 92 }, hold = true, color = { 0.08, 0.2, 0.45 }, alpha = 0.6, blend = "BLEND" },
        { tex = "bpgrid", size = { 176, 92 }, snap = 0.95, snapTime = 0.15, hold = true, color = DRAFT, alpha = 0.8 },
        { tex = "dimline", size = { 128, 12 }, y = -24, fromSize = { 2, 12 }, move = 0.3, delay = 0.2, hold = true, color = WHITE, alpha = 1 },
        { tex = "dimline", size = { 40, 12 }, x = -72, rot = math.pi / 2, fromSize = { 2, 12 }, move = 0.3, delay = 0.35, hold = true, color = WHITE, alpha = 1 },
    },
    critTitle = { text = "APPROVED", x = 40, y = 30, size = 13, font = F.skurri, pop = 1.6, delay = 0.62,
                  colors = { { 1, 0.3, 0.25 }, { 1, 0.55, 0.45 } }, shadowColor = { 0.3, 0.02, 0.02 } },
    critDecor = { tex = "glow", size = { 200, 100 }, color = { 0.4, 0.7, 1 }, alpha = 0.3, snap = 0.6, snapTime = 0.15 },
    particles = { tex = "pixel", count = 0, critCount = 10, size = { 2, 4 }, speed = { 20, 60 }, dir = { 200, 340 },
                  origin = { 0, -24 }, spread = { 120, 4 }, delay = 0.2, gravity = -80, life = { 0.5, 0.9 }, color = { 0.85, 0.92, 1 }, blend = "BLEND" },
    noGlow = true,
})

---------------------------------------------------------------------------
-- Claymation: squishy clay numbers; crits get pressed by a thumb, twice.
---------------------------------------------------------------------------
local CLAY = { 0.95, 0.55, 0.25 }
add("claymation", {
    name = "Claymation", tagline = "Squishy clay numbers wobble into place; crits get pressed by a thumb, twice, and keep the prints.",
    font = F.skurri, size = 29, outline = "THICKOUTLINE",
    color = CLAY, physColor = { 1, 0.75, 0.5 }, spellColor = { 0.5, 0.75, 1 },
    layers = { { x = 2, y = -2, color = { 0.42, 0.16, 0.04, 1 } }, { x = 3.5, y = -3.5, color = { 0.22, 0.08, 0.02, 1 } } },
    motion = "boing", motionArgs = { speed = 12, amp = 0.3, freq = 18, decay = 4 },
    dur = 1.2, critDur = 1.8, critScale = 1.5, pop = 0, noSpring = true,
    critScaleKeys = { { 0, 1 }, { 0.2, 1 }, { 0.26, 0.82 }, { 0.36, 1.08 }, { 0.46, 1 }, { 0.5, 0.84 }, { 0.6, 1.06 }, { 0.7, 1 } },
    hitPieces = {
        { tex = "thumbprint", size = 18, x = 12, y = 2, delay = 0.15, snap = 1.4, snapTime = 0.08, life = 0.7, front = true, color = { 0.45, 0.18, 0.05 }, alpha = 0.6, blend = "BLEND" },
    },
    critPieces = {
        { tex = "thumbprint", size = 30, x = -16, y = 2, delay = 0.24, snap = 1.5, snapTime = 0.08, hold = true, front = true, color = { 0.35, 0.12, 0.03 }, alpha = 1, blend = "BLEND" },
        { tex = "thumbprint", size = 28, x = 18, y = -4, rot = 0.6, delay = 0.48, snap = 1.5, snapTime = 0.08, hold = true, front = true, color = { 0.35, 0.12, 0.03 }, alpha = 1, blend = "BLEND" },
    },
    noGlow = true,
    critTitle = { text = "SQUISH!", y = 40, size = 14, font = F.skurri, pop = 1.4, delay = 0.24,
                  colors = { CLAY, { 1, 0.85, 0.6 } }, shadowColor = { 0.3, 0.1, 0.02 } },
    particles = { tex = "rock", count = 0, critCount = 8, size = { 4, 7 }, speed = { 50, 110 }, dir = { 30, 150 },
                  delay = 0.24, gravity = -300, life = { 0.4, 0.7 }, color = CLAY, blend = "BLEND", spin = 5 },
    particles2 = { tex = "rock", count = 0, critCount = 6, size = { 3, 6 }, speed = { 40, 90 }, dir = { 30, 150 },
                   delay = 0.48, gravity = -300, life = { 0.4, 0.7 }, color = { 0.75, 0.38, 0.15 }, blend = "BLEND", spin = 5 },
})
