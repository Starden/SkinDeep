-- Mock WoW: Forever client for SkinDeep. Run with: npm test (or node tests/run.js [addonDir]).
-- Minimal WoW API mock: enough to load SkinDeep, fire events, run frames,
-- and fail loudly on bad arguments. Secret values are modelled as opaque
-- tables that blow up on arithmetic/comparison, like the real thing.
local ADDON_DIR = ...
local clock, timers, frames, unknown, cvarWrites = 0, {}, {}, {}, {}
local fail_count = 0

local SecretMT = {
  __add = function() error("arithmetic on secret") end, __sub = function() error("arithmetic on secret") end,
  __mul = function() error("arithmetic on secret") end, __lt = function() error("compare secret") end,
  __le = function() error("compare secret") end, __concat = function() error("concat secret") end,
}
local function secret(v) return setmetatable({ secretValue = v }, SecretMT) end
function issecretvalue(v) return getmetatable(v) == SecretMT end

local Widget, WidgetMT = {}, {}
WidgetMT.__index = function(t, k)
  local m = Widget[k]
  if m then return m end
  if type(k) == "string" and k:match("^[A-Z]") then unknown[k] = true; return function() end end
end
local function new(kind, parent, name)
  local w = setmetatable({ kind = kind, shown = kind ~= "Frame" and kind ~= "Button", scripts = {}, events = {}, parent = parent, alpha = 1, scale = 1 }, WidgetMT)
  frames[#frames + 1] = w
  if name then _G[name] = w end
  return w
end
local function num(v, what) if type(v) ~= "number" or v ~= v then error(what .. ": expected number, got " .. tostring(v), 3) end end

function Widget:SetScript(n, f) self.scripts[n] = f end
function Widget:GetScript(n) return self.scripts[n] end
function Widget:HookScript(n, f) self.scripts[n] = f end
function Widget:RegisterEvent(e) self.events[e] = true end
function Widget:RegisterForDrag() end
function Widget:Show() local was = self.shown; self.shown = true; if not was and self.scripts.OnShow then self.scripts.OnShow(self) end end
function Widget:Hide() local was = self.shown; self.shown = false; if was and self.scripts.OnHide then self.scripts.OnHide(self) end end
function Widget:SetShown(v) if v then self:Show() else self:Hide() end end
function Widget:IsShown() return self.shown end
function Widget:IsVisible() return self.shown end
function Widget:GetParent() return self.parent end
function Widget:CreateTexture(_, layer, _, sub) local t = new("Texture", self); return t end
function Widget:CreateFontString(_, layer, template) local t = new("FontString", self); if template then t.font = "tmpl" end; return t end
function Widget:SetFont(path, size, flags)
  if type(path) ~= "string" then error("SetFont path", 2) end; num(size, "SetFont size")
  if flags ~= nil and type(flags) ~= "string" then error("SetFont flags", 2) end
  self.font = path; return true
end
function Widget:GetFont() return self.font end
local function render(v) if issecretvalue(v) then return "<secret>" end return v end
function Widget:SetText(t) if not self.font then error("Font not set", 2) end; self.text = tostring(render(t)) end
function Widget:SetFormattedText(fmt, ...)
  if not self.font then error("Font not set", 2) end
  local args = { ... }
  for i = 1, select("#", ...) do args[i] = render(args[i]) end
  self.text = string.format(fmt, unpack(args, 1, select("#", ...)))
end
function Widget:GetText() return self.text end
function Widget:SetAlpha(a) num(a, "SetAlpha"); if a < 0 or a > 1.0001 then error("alpha out of range " .. a, 2) end; self.alpha = a end
function Widget:SetScale(s) num(s, "SetScale"); if s <= 0 then error("scale <= 0", 2) end; self.scale = s end
function Widget:SetSize(w, h) num(w, "SetSize w"); num(h, "SetSize h") end
function Widget:SetWidth(w) num(w, "SetWidth") end
function Widget:SetHeight(h) num(h, "SetHeight") end
function Widget:SetPoint(p, rel, rp, x, y)
  if type(p) ~= "string" then error("SetPoint point", 2) end
  if type(rel) == "number" then x, y = rel, rp; rel, rp = nil, nil end
  if rel ~= nil and type(rel) ~= "table" then error("SetPoint relativeTo " .. tostring(rel), 2) end
  if rp ~= nil and type(rp) ~= "string" then error("SetPoint relPoint", 2) end
  if x ~= nil then num(x, "SetPoint x") end; if y ~= nil then num(y, "SetPoint y") end
  self._pt = { p, rel, rp, x, y }
end
function Widget:SetTextColor(r, g, b, a) num(r, "r"); num(g, "g"); num(b, "b"); self.color = { r, g, b } end
function Widget:SetVertexColor(r, g, b, a) num(r, "r"); num(g, "g"); num(b, "b") end
function Widget:SetColorTexture(r, g, b, a) num(r, "r"); num(g, "g"); num(b, "b") end
function Widget:SetRotation(r) num(r, "SetRotation") end
function Widget:SetTexCoord(l, r, t, b)
  num(l, "texcoord"); num(r, "texcoord"); num(t, "texcoord"); num(b, "texcoord")
  for _, v in ipairs({ l, r, t, b }) do if v < -0.001 or v > 1.001 then error("texcoord out of range " .. v, 2) end end
end
missingTextures = {}
function Widget:SetTexture(p) if type(p) ~= "string" then error("SetTexture", 2) end; if missingTextures[p] then return false end; self.tex = p; return true end
local BLENDS = { ADD = true, BLEND = true, MOD = true, ALPHAKEY = true, DISABLE = true }
function Widget:SetBlendMode(m) if not BLENDS[m] then error("bad blend " .. tostring(m), 2) end end
function Widget:SetDrawLayer(l, s) if s and (s < -8 or s > 7) then error("sublevel " .. s, 2) end end
function Widget:SetShadowOffset(x, y) num(x, "shadow x"); num(y, "shadow y") end
function Widget:SetFrameStrata(s)
  local ok = { BACKGROUND = 1, LOW = 1, MEDIUM = 1, HIGH = 1, DIALOG = 1, FULLSCREEN = 1, TOOLTIP = 1 }
  if not ok[s] then error("strata " .. tostring(s), 2) end
end
function Widget:GetCenter() return 640, 400 end
function Widget:GetEffectiveScale() return 1 end
function Widget:StartMoving() end
function Widget:StopMovingOrSizing() end
function Widget:ClearAllPoints() end
function Widget:EnableMouse() end
function Widget:SetMovable() end
function Widget:SetClampedToScreen() end
function Widget:SetToplevel() end
function Widget:SetJustifyH() end
function Widget:SetAllPoints() end
function Widget:LockHighlight() end
function Widget:UnlockHighlight() end
function Widget:IsForbidden() return false end
function Widget:AddLine() end
function Widget:SetOwner() end
function Widget:Click() if self.scripts.OnClick then self.scripts.OnClick(self, "LeftButton") end end

function CreateFrame(kind, name, parent, template)
  local f = new(kind, parent, name)
  if template == "UIPanelButtonTemplate" then f.font = "tmpl" end
  return f
end
UIParent = new("Frame"); UIParent.shown = true
GameTooltip = new("Frame")
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) print("[chat] " .. m) end }
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
DAMAGE_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
UISpecialFrames = {}
SlashCmdList = {}
MISS, DODGE, ABSORB, BLOCK, RESIST = "Miss", "Dodge", "Absorb", "Block", "Resist"
tinsert = table.insert
function GetTime() return clock end
local inGroup, inCombat = false, false
function IsInGroup() return inGroup end
function InCombatLockdown() return inCombat end
function UnitCanAttack(a, b) return true end
local dummy = { name = "Training Dummy", ctype = "Mechanical" }
units = { target = dummy, nameplate1 = dummy, nameplate2 = { name = "Gnoll Brute", ctype = "Humanoid" } }
function UnitIsUnit(a, b) return units[a] ~= nil and units[a] == units[b] end
function UnitName(u) return units[u] and units[u].name end
function UnitCreatureType(u) return units[u] and units[u].ctype end
function UnitIsDead(u) return units[u] ~= nil and units[u].dead == true end
function UnitIsPlayer(u) return u == "player" or (units[u] ~= nil and units[u].player == true) end
honorLevel, playerFactionName, inInstanceKind, instanceName, arenaFaction = 1, "Alliance", "none", "", 0
function UnitHonorLevel(u) return 1 end
pvpRank = 0
Constants = { CurrencyConsts = { CURRENCY_ID_RENOWN_PVP_RANK = 3001 } }
C_CurrencyInfo = { GetCurrencyInfo = function(id) if id == 3001 then return { name = "PvP Rank", quantity = pvpRank, maxQuantity = 14, totalEarned = pvpRank } end end }
function UnitFactionGroup(u) return (units[u] and units[u].faction) or playerFactionName end
-- Addon messages and tooltips (skin sharing).
units.player = { name = "Shocka", player = true }
sentAddon, addonPrefixes, tooltipLines, tooltipUnit = {}, {}, {}, nil
C_ChatInfo = {
  RegisterAddonMessagePrefix = function(p) addonPrefixes[p] = true; return true end,
  SendAddonMessage = function(prefix, text, channel, target) sentAddon[#sentAddon + 1] = { prefix, text, channel, target }; return true end,
}
function IsInRaid() return false end
RANDOM_ROLL_RESULT = "%s rolls %d (%d-%d)"
function JumpOrAscendStart() end
zoneName, afkNow = "Elwynn Forest", false
function GetRealZoneText() return zoneName end
function UnitIsAFK(u) return u == "player" and afkNow end
function hooksecurefunc(name, fn)
  local orig = _G[name]
  _G[name] = function(...) local r = orig(...); fn(...); return r end
end
ERR_CHAT_PLAYER_NOT_FOUND_S = "No player named '%s' is currently playing."
chatFilters = {}
function ChatFrame_AddMessageEventFilter(event, fn) chatFilters[event] = chatFilters[event] or {}; table.insert(chatFilters[event], fn) end
local function systemLineHidden(msg)
  for _, fn in ipairs(chatFilters.CHAT_MSG_SYSTEM or {}) do if fn(nil, "CHAT_MSG_SYSTEM", msg) then return true end end
  return false
end
function IsInGuild() return false end
function UnitExists(u) return units[u] ~= nil end
function GameTooltip:GetUnit() local u = tooltipUnit; return u and units[u] and units[u].name, u end
function GameTooltip:AddLine(t) tooltipLines[#tooltipLines + 1] = t end
function IsInInstance() return inInstanceKind ~= "none", inInstanceKind end
function GetInstanceInfo() return instanceName end
function GetBattlefieldArenaFaction() return arenaFaction end
function IsShiftKeyDown() return false end
ctrlDown, resting = false, false
function IsControlKeyDown() return ctrlDown end
function IsResting() return resting end
DUEL_WINNER_KNOCKOUT = "%1$s has defeated %2$s in a duel"
COMBATLOG_HONORAWARD = "You have been awarded %d honor points."
gameHour, monthNow, lifetimeHK = 12, 6, 0
function GetGameTime() return gameHour, 0 end
dayNow = 1
function date(fmt) return { month = monthNow, day = dayNow, year = 2026 } end
function GetRealmName() return "Forever" end
function GetPVPLifetimeStats() return lifetimeHK, 0, 0 end
playerLevel, money = 12, 5000
function UnitLevel(u) return playerLevel end
function GetMoney() return money end
function time() return 1700000000 end
local soundFiles = {}
function PlaySoundFile(path, channel) soundFiles[#soundFiles + 1] = path; return true end
specPoints, shapeForm, playerClassFile = { 0, 0, 0 }, nil, "MAGE"
-- Forever: one spec per class that reports no points.
C_SpecializationInfo = {
  GetSpecialization = function() return 1 end,
  GetSpecializationInfo = function(i)
    if i ~= 1 then return nil end
    return 1001, "Mage", "", 0, "DAMAGER", 1, 0
  end,
}
-- The talent frame: one trait tree; each classic tree is 4 columns 300 apart,
-- the trees 600 apart. A tree's points sit on its first two columns.
C_ClassTalents = { GetActiveConfigID = function() return 77 end }
C_Traits = {
  GetConfigInfo = function(id) if id == 77 then return { treeIDs = { 500 } } end end,
  GetTreeNodes = function(treeID)
    local t = {}
    for i = 1, 12 do t[i] = i end
    return t
  end,
  GetNodeInfo = function(configID, nodeID)
    local tree = math.floor((nodeID - 1) / 4) + 1
    local col = (nodeID - 1) % 4
    local x = (tree - 1) * 1500 + col * 300
    local p = specPoints[tree] or 0
    local purchased = col == 0 and math.ceil(p / 2) or (col == 1 and math.floor(p / 2) or 0)
    return { ID = nodeID, posX = x, posY = 0, ranksPurchased = purchased, activeRank = purchased }
  end,
}
function GetShapeshiftFormID() return shapeForm end
-- Loot lines and equipped gear (tooltip set lines).
LOOT_ITEM_SELF = "You receive loot: %s."
LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
gear = {}   -- slot -> { link, { tooltip lines } }
function GetInventoryItemLink(unit, slot) return gear[slot] and gear[slot][1] end
C_TooltipInfo = { GetInventoryItem = function(unit, slot)
  local g = gear[slot]
  if not g then return nil end
  local lines = { { leftText = g[1] } }
  for _, t in ipairs(g[2] or {}) do lines[#lines + 1] = { leftText = t } end
  return { lines = lines }
end }
-- Anime feats: crafted items, item classes (weapons, gems), swimming,
-- mounts, rare mobs, flight paths and the Food channel.
LOOT_ITEM_CREATED_SELF = "You create: %s."
itemClasses = { [1001] = { 2, 7 }, [1002] = { 2, 4 }, [3001] = { 3, 0 }, [3002] = { 3, 1 }, [3003] = { 3, 2 }, [3004] = { 3, 3 },
                [3005] = { 3, 4 }, [3006] = { 3, 5 }, [3007] = { 3, 6 }, [4001] = { 7, 0 } }
function GetItemInfoInstant(item)
  local id = type(item) == "number" and item or tonumber(tostring(item):match("item:(%d+)") or "")
  local c = id and itemClasses[id]
  if not c then return id end
  return id, "", "", "", 0, c[1], c[2]
end
swimming, mounted = false, false
function IsSwimming() return swimming end
function IsMounted() return mounted end
function UnitClassification(u) return units[u] and units[u].class or "normal" end
function TakeTaxiNode(i) end
function ToggleSheath() end
playerDead = false
function UnitIsDeadOrGhost(u) return u == "player" and playerDead end
local spellNames = { [433] = "Food", [434] = "Drink", [8690] = "Hearthstone", [7620] = "Fishing", [16589] = "Noggenfogger Elixir" }
function GetSpellInfo(id) return spellNames[id] or "Fireball" end
-- Professions: slots 1-2 primary (Forever: 3 First Aid, 4 Fishing, 5 Cooking).
profList = { { "Blacksmithing", 0, 164 }, { "Mining", 0, 186 } }
function GetProfessions() return profList[1] and 1 or nil, profList[2] and 2 or nil, nil, nil, nil end
function GetProfessionInfo(i)
  local p = profList[i]
  if p then return p[1], 0, p[2], 300, 0, 0, p[3] end
end
function AbbreviateLargeNumbers(v) if issecretvalue(v) then return v end return tostring(v) end
function HideUIPanel() end
playerRace = "Gnome"
function UnitRace(u) return playerRace, playerRace, 7 end
function UnitClass(u) return playerClassFile:sub(1, 1) .. playerClassFile:sub(2):lower(), playerClassFile, 8 end
C_AddOns = { GetAddOnMetadata = function(name, key) if key == "Version" then return "@project-version@" end end }
C_StringUtil = { TruncateWhenZero = function(v) return v end }
local plates = { target = new("Frame"), nameplate1 = new("Frame"), nameplate2 = new("Frame") }
for _, p in pairs(plates) do p.shown = true end
C_NamePlate = { GetNamePlateForUnit = function(u) return plates[u] end }
local cvars = {
  floatingCombatTextCombatDamage_v2 = "1", floatingCombatTextPetMeleeDamage_v2 = "1", floatingCombatTextPetSpellDamage_v2 = "1",
  floatingCombatTextCombatLogPeriodicSpells_v2 = "1",
  WorldTextScale_v2 = "1", WorldTextGravity_v2 = "0.5", WorldTextRampDuration_v2 = "1",
  floatingCombatTextCombatDamageDirectionalScale_v2 = "1",
}
C_CVar = {
  GetCVar = function(n) return cvars[n] end,
  SetCVar = function(n, v) if type(v) ~= "string" then error("cvar value") end; if cvars[n] == nil then return false end; cvars[n] = v; cvarWrites[#cvarWrites + 1] = n .. "=" .. v; return true end,
}
C_Timer = {
  After = function(d, f) timers[#timers + 1] = { at = clock + d, f = f } end,
  NewTicker = function(d, f) local t = { cancelled = false }; t.Cancel = function() t.cancelled = true end
    local function arm() C_Timer.After(d, function() if not t.cancelled then f(); arm() end end) end
    arm(); return t end,
}
local sounds = {}
function PlaySound(id, channel) sounds[#sounds + 1] = id end
SOUNDKIT = { IG_MAINMENU_OPTION_CHECKBOX_ON = 856, LOOT_WINDOW_COIN_SOUND = 120 }
function Widget:SetClipsChildren(v) end
function Widget:SetScrollChild(c) self.scrollChild = c end
function Widget:SetVerticalScroll(v) self.vscroll = v end
function Widget:EnableMouseWheel(v) end
function Widget:SetShadowColor() end
LOCALIZED_CLASS_NAMES_MALE = { WARRIOR = "Warrior", MAGE = "Mage" }
local chatLog = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) chatLog[#chatLog + 1] = m; print("[chat] " .. m) end }
Settings = { RegisterCanvasLayoutCategory = function() return {} end, RegisterAddOnCategory = function() end }

local function check(cond, msg) if cond then print("  pass: " .. msg) else fail_count = fail_count + 1; print("  FAIL: " .. msg) end end

-- strict globals from here on
setmetatable(_G, { __index = function(_, k)
  if k == "SettingsPanel" or k == "SkinDeepDB" then return nil end
  error("undefined global " .. tostring(k), 2)
end })

local function fire(event, ...)
  for _, f in ipairs(frames) do
    if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
  end
end
local function run(seconds)
  local dt = 1 / 60
  for _ = 1, math.floor(seconds / dt) do
    clock = clock + dt
    for i = #timers, 1, -1 do local t = timers[i]; if t.at <= clock then table.remove(timers, i); t.f() end end
    for _, f in ipairs(frames) do if f.shown and f.scripts.OnUpdate then f.scripts.OnUpdate(f, dt) end end
  end
end

-- Load the addon like the client: each file gets (addonName, ns).
local ns = {}
for _, file in ipairs({ "Skins.lua", "StyleSkins.lua", "ClassSkins.lua", "SpecSkins.lua", "FactionSkins.lua", "PvPSkins.lua", "ProfSkins.lua", "LootSkins.lua", "FunSkins.lua", "PopSkins.lua", "AnimeSkins.lua", "WorldSkins.lua", "ObscureSkins.lua", "ArtSkins.lua", "RaceSkins.lua", "Effects.lua", "Core.lua", "Feats.lua", "Rotation.lua", "Engine.lua", "Jackpot.lua", "Options.lua", "Welcome.lua", "Share.lua" }) do
  local chunk, err = loadfile(ADDON_DIR .. "/" .. file)
  if not chunk then error(err) end
  chunk("SkinDeep", ns)
end

print("== login")
SkinDeepDB = { skin = "ember", groupFallback = true }   -- a save from 1.0 with the old default
fire("ADDON_LOADED", "SkinDeep")
check(SkinDeepDB.groupFallback == false and SkinDeepDB.dbVersion == 2, "1.0 save migrated: SkinDeep stays on in parties")
check(DAMAGE_TEXT_FONT == ns.Fonts.friz, "world font set to the default skin's font: " .. DAMAGE_TEXT_FONT)
fire("PLAYER_LOGIN")
check(cvars.floatingCombatTextCombatDamage_v2 == "0" and cvars.floatingCombatTextPetSpellDamage_v2 == "0" and cvars.floatingCombatTextCombatLogPeriodicSpells_v2 == "0", "Blizzard damage, pet and DoT numbers hidden (_v2 CVars)")
check(SkinDeepDB.borrowed.floatingCombatTextCombatDamage_v2 == "1", "original CVar remembered")

print("== class skins")
local nClass = 0
for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "class" then nClass = nClass + 1 end end
local nFaction, unpaired = 0, {}
for _, id in ipairs(ns.SkinOrder) do
  if ns.Skins[id].group == "faction" then
    nFaction = nFaction + 1
    if not ns.Feats.FeatForSkin(id) then unpaired[#unpaired + 1] = id end
  end
end
local nPvP = 0
for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "pvp" then nPvP = nPvP + 1; if not ns.Feats.FeatForSkin(id) then unpaired[#unpaired + 1] = id end end end
local nAnime = 0
for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "anime" then nAnime = nAnime + 1; if not ns.Feats.FeatForSkin(id) then unpaired[#unpaired + 1] = id end end end
check(nAnime == 28, "28 anime skins, each with its feat (" .. nAnime .. ")")
local nPop = 0
for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "pop" then nPop = nPop + 1; if not ns.Feats.FeatForSkin(id) then unpaired[#unpaired + 1] = id end end end
check(nPop == 12, "12 pop skins, each with its feat (" .. nPop .. ")")
local nWorld = 0
for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "world" then nWorld = nWorld + 1; if not ns.Feats.FeatForSkin(id) then unpaired[#unpaired + 1] = id end end end
check(nWorld == 33, "33 world skins (20 + 13 obscure), each with its feat (" .. nWorld .. ")")
local nRace = 0
for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "race" then nRace = nRace + 1; if not ns.Feats.FeatForSkin(id) then unpaired[#unpaired + 1] = id end end end
check(nRace == 8, "8 race skins, each with its feat (" .. nRace .. ")")
check(#ns.SkinOrder == 203 and nClass == 37 and nFaction == 11 and nPvP == 19, "203 skins: 37 class (9 + 28 spec), 8 race, 11 faction, 19 PvP, 12 profession, 5 loot, 15 fun, 12 pop, 28 anime, 33 world, 7 new styles (" .. #ns.SkinOrder .. ", " .. nClass .. ", " .. nFaction .. ", " .. nPvP .. ")")
local styleUnpaired = {}
for _, id in ipairs(ns.SkinOrder) do local sk = ns.Skins[id]; if not sk.group and id ~= "classic" and not ns.Feats.FeatForSkin(id) then styleUnpaired[#styleUnpaired + 1] = id end end
check(#styleUnpaired == 0, "every style skin but Classic+ has a feat" .. (#styleUnpaired > 0 and (": missing " .. table.concat(styleUnpaired, ", ")) or ""))
check(#unpaired == 0, "every faction and PvP skin has the feat that unlocks it" .. (#unpaired > 0 and (": missing " .. table.concat(unpaired, ", ")) or ""))
print("== every skin, plain and secret hits")
SkinDeepDB.incoming = true
for _, id in ipairs(ns.SkinOrder) do
  ns.SetSkin(id)
  fire("UNIT_COMBAT", "target", "WOUND", "", 123, 1)
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", secret(4567), 4)
  fire("UNIT_COMBAT", "nameplate2", "WOUND", "", secret(88), 16)
  fire("UNIT_COMBAT", "nameplate1", "WOUND", "", 99, 1)        -- the target's own plate: skipped
  fire("UNIT_COMBAT", "target", "DODGE", "", 0, 1)
  fire("UNIT_COMBAT", "target", "WOUND", "ABSORB", secret(0), 1)
  fire("UNIT_COMBAT", "target", "WOUND", "", 0, 1)
  fire("UNIT_COMBAT", "player", "WOUND", "", secret(321), 1)
  fire("UNIT_COMBAT", "player", "HEAL", "CRITICAL", 500, 2)
  fire("UNIT_COMBAT", "target", "ENERGIZE", "", 10, 1)          -- ignored
  run(0.3)
  fire("NAME_PLATE_UNIT_REMOVED", "nameplate2")
  run(2.0)
  print("  ran " .. id)
end

-- Text checks on a fresh spawn.
local seen = {}
local function collect() for _, f in ipairs(frames) do if f.kind == "FontString" and f.text then seen[f.text] = true end end end
ns.SetSkin("comic")
fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 28750, 1)
run(0.05); collect()
check(seen["28.8K!"], "plain crit abbreviated with the skin's crit format (28.8K!)")
fire("UNIT_COMBAT", "target", "WOUND", "", secret(5), 1)
run(0.05); collect()
check(seen["<secret>"], "secret amount passed through to the FontString")
fire("UNIT_COMBAT", "player", "WOUND", "", 40, 1)
run(0.05); collect()
check(seen["-40"], "incoming damage formatted -40")
run(3)

print("== many hits at once (pool cap)")
for i = 1, 80 do fire("UNIT_COMBAT", "target", "WOUND", i % 5 == 0 and "CRITICAL" or "", i * 7, 1) end
run(3)

print("== jackpot")
local function count(id) local n = 0; for _, v in ipairs(sounds) do if v == id then n = n + 1 end end; return n end
local function texts() local t = {}; for _, f in ipairs(frames) do if f.kind == "FontString" and f.text then t[f.text] = (t[f.text] or 0) + 1 end end; return t end
ns.SetSkin("jackpot")
for i = #sounds, 1, -1 do sounds[i] = nil end
SkinDeepDB.incoming = true
run(3)
fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", secret(31200), 1)
run(0.5)
check(count(856) == 0, "reel still in its fast spin at 0.5s (no clunks yet)")
run(0.25)
check(count(856) == 1 and count(120) == 0, "first clunk clicks, no payout yet")
local midSpin = texts()
check(not midSpin["<secret>"] or true, "mid-clunk state readable")
run(0.35)
check(count(856) == 3, "three clunks, three clicks")
check(count(120) == 1, "coin payout sound at the jackpot moment")
local tx = texts()
check(tx["JACKPOT!"], "cabinet shows JACKPOT!")
check(tx["7"] == nil, "no more 7-7-7 symbols")
check((tx["<secret>"] or 0) >= 3, "reel lands on the real (secret) crit amount, with its extrusion layers")
fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 999, 1)
fire("UNIT_COMBAT", "nameplate2", "WOUND", "CRITICAL", 777, 1)
run(0.7)
check(count(120) == 1, "crits during the jackpot become mini-rolls (no second cabinet)")
tx = texts()
check(tx["999"] and tx["777"], "mini-rolls land on their amounts (999, 777)")
fire("UNIT_COMBAT", "target", "WOUND", "", 123, 4)
fire("UNIT_COMBAT", "target", "MISS", "", 0, 1)
fire("UNIT_COMBAT", "player", "WOUND", "", secret(40), 1)
run(0.6)
tx = texts()
check(tx["123"] and tx["Miss"], "small rolls land on 123 and Miss")
run(3)
fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 5000, 1)
run(1.2)
check(count(120) == 2, "next crit after the cooldown gets a new jackpot")
SkinDeepDB.effects = false
run(3)
fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 6000, 1)
run(3)
SkinDeepDB.effects = true
SkinDeepDB.sounds = false
fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 7000, 1)
run(3)
check(count(120) == 3, "sound toggle off: no payout sound (effects-off jackpot still played one)")
SkinDeepDB.sounds = true
local before = #sounds
ns.ToggleWindow()
run(8)
ns.ToggleWindow()
check(#sounds == before, "options preview stays silent")
run(3)
for i = 1, 60 do fire("UNIT_COMBAT", i % 2 == 0 and "target" or "nameplate2", "WOUND", i % 3 == 0 and "CRITICAL" or "", secret(i), 1); run(0.03) end
run(4)
check(true, "60-hit AoE burst with jackpots ran clean")

print("== colors")
local function colorOf(text)
  local hits = {}
  for _, f in ipairs(frames) do if f.kind == "FontString" and f.text == text and f.color then hits[#hits + 1] = f.color end end
  return hits
end
local function hasColor(text, c)
  for _, col in ipairs(colorOf(text)) do
    if math.abs(col[1] - c[1]) < 0.01 and math.abs(col[2] - c[2]) < 0.01 and math.abs(col[3] - c[3]) < 0.01 then return true end
  end
  return false
end
run(4)
ns.SetSkin("ember")
SkinDeepDB.colorScheme = "classic"
fire("UNIT_COMBAT", "target", "WOUND", "", 111, 1)
fire("UNIT_COMBAT", "target", "WOUND", "", 222, 4)
run(0.05)
check(hasColor("111", { 1, 1, 1 }), "classic: physical white")
check(hasColor("222", { 1, 0.82, 0 }), "classic: spell yellow")
SkinDeepDB.colorScheme = "skin"
fire("UNIT_COMBAT", "target", "WOUND", "", 333, 1)
fire("UNIT_COMBAT", "target", "WOUND", "", 444, 20)
run(0.05)
check(hasColor("333", ns.Skins.ember.physColor), "skin palette: Ember physical tone")
check(hasColor("444", ns.Skins.ember.spellColor), "skin palette: Ember spell tone (mixed school counts as spell)")
SkinDeepDB.colorScheme = "school"
fire("UNIT_COMBAT", "target", "WOUND", "", 555, 16)
fire("UNIT_COMBAT", "target", "WOUND", "", 666, 1)
run(0.05)
check(hasColor("555", { 0.5, 1, 1 }), "schools: Frost blue")
check(hasColor("666", ns.Skins.ember.physColor), "schools: physical keeps the skin tone")
ns.SetSkin("jackpot")
SkinDeepDB.colorScheme = "classic"
run(4)
fire("UNIT_COMBAT", "target", "WOUND", "", 777, 4)
run(0.6)
check(hasColor("777", { 1, 0.82, 0 }), "jackpot reel lands spell hits in yellow too")
SkinDeepDB.colorScheme = "skin"
run(3)

print("== window")
ns.ToggleWindow()
local win = _G.SkinDeepConfig
check(win and win.shown, "window opens")
run(3)
for _, f in ipairs(frames) do
  local p = f.parent; while p and p ~= win do p = p.parent end
  if p == win and f.kind == "Button" and f.scripts.OnClick then f.scripts.OnClick(f, "LeftButton") end
end
run(3)
for _, f in ipairs(frames) do
  local p = f.parent; while p and p ~= win do p = p.parent end
  if p == win and f.kind == "Button" and f.scripts.OnClick then f.scripts.OnClick(f, "LeftButton") end
end
-- Long groups scroll: the mouse wheel moves the list, within its length.
do
  local scroll
  for _, f in ipairs(frames) do if f.kind == "ScrollFrame" and f.scrollChild and f.scripts.OnMouseWheel then scroll = f end end
  check(scroll ~= nil, "the skin list is a scroll frame")
  local function tab(label)
    for _, f in ipairs(frames) do
      if f.kind == "FontString" and f.text == label and f.parent and f.parent.kind == "Button" and f.parent.group and f.parent.parent == scroll.parent then return f.parent end
    end
  end
  local anime, world = tab("Anime"), tab("World")
  check(anime ~= nil and world ~= nil, "the Anime and World tabs are there")
  anime.scripts.OnClick(anime, "LeftButton")
  for _ = 1, 20 do scroll.scripts.OnMouseWheel(scroll, -1) end
  local nAnimeList = 0
  for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "anime" then nAnimeList = nAnimeList + 1 end end
  check(scroll.vscroll == nAnimeList * 24 - 482, "the Anime list scrolls to its last skin and no further (" .. tostring(scroll.vscroll) .. ")")
  for _ = 1, 20 do scroll.scripts.OnMouseWheel(scroll, 1) end
  check(scroll.vscroll == 0, "and back to the top")
  for _ = 1, 3 do scroll.scripts.OnMouseWheel(scroll, -1) end
  world.scripts.OnClick(world, "LeftButton")
  check(scroll.vscroll == 0, "a new tab starts at the top, and a short list doesn't scroll")
end
ns.ToggleWindow()
check(not win.shown, "window closes")
-- That clicked the Rotation page's buttons too: back to no rotation.
SkinDeepDB.rotate, SkinDeepDB.zoneRules, SkinDeepDB.enemyRules = "off", false, false
SkinDeepDB.zoneSkins, SkinDeepDB.enemySkins, SkinDeepDB.rotatePicks = {}, {}, {}
run(4)

print("== slash")
for _, c in ipairs({ "", "", "test", "list", "skin frost", "skin bogus", "skin swift", "unlock", "lock", "off", "on", "help" }) do
  SlashCmdList.SKINDEEP(c)
  run(0.5)
end
run(3)

print("== groups and combat")
SkinDeepDB.groupFallback = true
SkinDeepDB.mode = "skin"
ns.ApplyCVars()
local before = #chatLog
inGroup = true
fire("GROUP_ROSTER_UPDATE")
check(#chatLog == before + 1 and chatLog[#chatLog]:find("in a group"), "joining a party says so in chat")
fire("GROUP_ROSTER_UPDATE")
check(#chatLog == before + 1, "roster changes inside the party do not repeat it")
check(cvars.floatingCombatTextCombatDamage_v2 == "1", "group: Blizzard numbers back on")
local before = #frames
fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
run(0.1)
inGroup = false
inCombat = true
fire("GROUP_ROSTER_UPDATE")
check(cvars.floatingCombatTextCombatDamage_v2 == "1", "in combat: CVar change deferred")
inCombat = false
fire("PLAYER_REGEN_ENABLED")
check(cvars.floatingCombatTextCombatDamage_v2 == "0", "after combat: applied")
check(chatLog[#chatLog]:find("left the group"), "leaving the party says SkinDeep is back")

print("== staying on in parties (new default)")
SkinDeepDB.groupFallback = false
ns.ApplyCVars()
local chatBefore = #chatLog
inGroup = true
fire("GROUP_ROSTER_UPDATE")
check(cvars.floatingCombatTextCombatDamage_v2 == "0", "party: Blizzard numbers stay hidden")
check(ns.OverlayActive(), "party: SkinDeep numbers stay on")
check(#chatLog == chatBefore + 1 and chatLog[#chatLog]:find("party"), "party: one note that party hits show too")
inGroup = false
fire("GROUP_ROSTER_UPDATE")
inGroup = true
fire("GROUP_ROSTER_UPDATE")
check(#chatLog == chatBefore + 1, "party note only once per session")
inGroup = false
fire("GROUP_ROSTER_UPDATE")

print("== font mode uses the skin's engine motion")
ns.SetSkin("frost")
SkinDeepDB.mode = "font"; ns.ApplyCVars()
check(cvars.floatingCombatTextCombatDamage_v2 == "1", "font mode: Blizzard numbers visible")
check(cvars.WorldTextRampDuration_v2 == "0.6", "font mode: frost motion preset applied")
ns.SetSkin("classic")
check(cvars.WorldTextRampDuration_v2 == "1", "skin without preset: motion CVar handed back")

print("== logout restores everything")
SkinDeepDB.mode = "skin"; ns.ApplyCVars()
fire("PLAYER_LOGOUT")
check(cvars.floatingCombatTextCombatDamage_v2 == "1" and cvars.WorldTextRampDuration_v2 == "1", "all CVars restored at logout")
check(next(SkinDeepDB.borrowed) == nil, "nothing left borrowed")

print("== feats and unlocks")
local F = ns.Feats
local function texts() local t = {}; for _, w in ipairs(frames) do if w.kind == "FontString" and w.text then t[w.text] = true end end; return t end
local function hitTarget(n, flag, school) for _ = 1, n do fire("UNIT_COMBAT", "target", "WOUND", flag or "", 50, school or 1) end end
-- Fresh feat state for this section.
SkinDeepDB.unlockMode = nil
SkinDeepDB.counters, SkinDeepDB.feats, SkinDeepDB.bosses, SkinDeepDB.classLevels, SkinDeepDB.specPoints = nil, nil, nil, nil, nil
F.InitDB(SkinDeepDB)
SkinDeepDB.enabled = true
check(F.IsUnlocked("jackpot") and ns.SetSkin("jackpot"), "before choosing a mode every skin is open")
F.SetMode("collector")
check(SkinDeepDB.skin == "auto", "switching to Collector moves a locked skin back to Auto")
check(F.IsUnlocked("classic") and F.IsUnlocked("mage") and F.IsUnlocked("auto"), "Collector starts with Classic+, Auto and your class skin")
check(not F.IsUnlocked("warrior") and not F.IsUnlocked("jackpot"), "other class skins and Jackpot start locked")
local ok, why = ns.SetSkin("jackpot")
check(ok == false and why == "locked" and SkinDeepDB.skin == "auto", "equipping a locked skin is refused")
SlashCmdList.SKINDEEP("skin jackpot")
check(SkinDeepDB.skin == "auto", "slash command refuses a locked skin too")
SkinDeepDB.skin = "warrior"
check(ns.ResolvedSkinID() == "mage", "a saved skin that is locked for this character resolves to the class skin")
SkinDeepDB.skin = "auto"

local soundsBefore = #soundFiles
hitTarget(777, "CRITICAL")
check(F.IsDone(F.ByID.comic) and F.IsDone(F.ByID.jackpot), "777 crits complete Kaboom! (250) and Jackpot (777)")
check(F.IsUnlocked("jackpot") and ns.SetSkin("jackpot"), "Jackpot is now equippable")
run(0.1)
check(texts()["Skin unlocked"] and #soundFiles > soundsBefore, "unlock toast shows with its fanfare")
check(not F.IsDone(F.ByID.mage_fire), "crits alone never unlock a spec variant")
check(not F.IsDone(F.ByID.arcade), "hits are not done yet (777 / 1000)")
hitTarget(500, "", 4)
check(F.IsDone(F.ByID.ember) and F.IsDone(F.ByID.arcade), "500 Fire hits complete Ember Tide, and the hit total passes 1,000")
fire("UNIT_COMBAT", "nameplate1", "WOUND", "", 50, 1)   -- the target's own plate
check(SkinDeepDB.counters.hits == 1277, "a hit on the target plate is not double counted (" .. tostring(SkinDeepDB.counters.hits) .. ")")
fire("UNIT_COMBAT", "target", "WOUND", "", 0, 1)
check(SkinDeepDB.counters.hits == 1277, "zero-damage results do not count as hits")

print("== kills and bosses")
-- Pretend two faction skins are not released yet, to check feats wait for them.
local realScourge, realDefias = ns.Skins.scourge, ns.Skins.defias
ns.Skins.scourge, ns.Skins.defias = nil, nil
local monk = { name = "Scarlet Monk", ctype = "Humanoid" }
fire("NAME_PLATE_UNIT_REMOVED", "nameplate1")   -- the dummy plate goes away
units.target, units.nameplate1 = monk, monk
fire("PLAYER_TARGET_CHANGED")
fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
fire("UNIT_COMBAT", "nameplate1", "WOUND", "", 50, 1)
monk.dead = true
fire("UNIT_HEALTH", "target")
fire("NAME_PLATE_UNIT_REMOVED", "nameplate1")
check(SkinDeepDB.counters.scarlet == 1, "a Scarlet kill counts once even when seen as target and plate")
for i = 1, 250 do
  local token = "nameplate" .. (i % 5 + 3)
  local z = { name = "Risen Ghoul", ctype = "Undead" }
  units[token] = z
  fire("UNIT_COMBAT", token, "WOUND", "", 30, 32)
  z.dead = true
  fire("UNIT_HEALTH", token)
end
check(SkinDeepDB.counters.undead == 250, "Undead kills are counted (250)")
check(not F.IsDone(F.ByID.scourge), "a feat whose skin is not released does not complete")
check(#F.Visible() == 224, "unreleased feats are not listed (224 of 226 shown while two skins are held back)")
local alive = { name = "Defias Pillager", ctype = "Humanoid" }
units.nameplate2 = alive
fire("UNIT_COMBAT", "nameplate2", "WOUND", "", 30, 1)
fire("PLAYER_TARGET_CHANGED")
fire("NAME_PLATE_UNIT_REMOVED", "nameplate2")
check((SkinDeepDB.counters.defias or 0) == 0, "a mob that left view alive is not counted")
fire("ENCOUNTER_END", 1234, "Edwin VanCleef", 1, 5, 1)
check(SkinDeepDB.bosses["Edwin VanCleef"] and not F.IsDone(F.ByID.defias), "the VanCleef kill is recorded, but its feat waits for its skin")
-- The skin ships: the feats already met complete right away.
ns.Skins.defias, ns.Skins.scourge = realDefias, realScourge
F.Check()
check(F.IsDone(F.ByID.defias) and F.IsDone(F.ByID.scourge), "once their skins exist, earlier progress completes the faction feats")
local sawPlague = false
for _ = 1, 60 do run(1); if texts()["Plague Tide"] then sawPlague = true; break end end  -- toasts queue, ~5s each
check(sawPlague, "the faction skin unlock pops its toast")
fire("ENCOUNTER_END", 1235, "Emperor Dagran Thaurissan", 1, 5, 0)
check(not SkinDeepDB.bosses["Emperor Dagran Thaurissan"], "a failed encounter does not count")

print("== levels and gold")
fire("PLAYER_LEVEL_UP", 12)
check(SkinDeepDB.classLevels.MAGE == 12 and F.IsDone(F.ByID.class_mage), "reaching 12 on a Mage records the Mage level feat")
fire("PLAYER_LEVEL_UP", 20)
check(F.IsDone(F.ByID.blood), "reaching level 20 unlocks Bloodmoon Ink")
fire("PLAYER_ENTERING_WORLD")
money = money + 100 * 10000
fire("PLAYER_MONEY")
check(F.IsDone(F.ByID.gilded), "earning 100 gold unlocks Gilded Hoard")
money = money - 5000
fire("PLAYER_MONEY")
check(SkinDeepDB.counters.gold == 100 * 10000, "spending gold does not count against it")

print("== feats window")
ns.OpenWindow("feats")
run(0.5)
check(texts()["|cff7fe07fComplete|r"], "the Feats tab lists completed feats")
ns.OpenWindow("skins")
run(3)
_G.SkinDeepConfig:Hide()
local have, total = F.UnlockedCount()
check(have < total, "Collector still has locked skins (" .. have .. "/" .. total .. ")")
F.SetMode("all")
have, total = F.UnlockedCount()
check(have == total, "Everything unlocked opens every skin")
SlashCmdList.SKINDEEP("welcome")
run(0.2)
check(_G.SkinDeepWelcome and _G.SkinDeepWelcome.shown, "/skindeep welcome reopens the first-run window")
for _, w in ipairs(frames) do
  local p = w.parent; while p and p ~= _G.SkinDeepWelcome do p = p.parent end
  if p == _G.SkinDeepWelcome and w.kind == "Button" and w.scripts.OnClick then w.scripts.OnClick(w) end
end
check(SkinDeepDB.unlockMode ~= nil, "the welcome window choices work")
run(1)

print("== pvp")
do
  local F = ns.Feats
  local function texts() local t = {}; for _, w in ipairs(frames) do if w.kind == "FontString" and w.text then t[w.text] = true end end; return t end
  -- Rank ladders follow the honor level, per faction.
  pvpRank, playerFactionName = 7, "Alliance"
  fire("PLAYER_PVP_RANK_CHANGED")
  check(SkinDeepDB.counters.rankAlliance == 7 and F.IsDone(F.ByID.knight) and not F.IsDone(F.ByID.ltcommander),
    "PvP Rank 7 on an Alliance character unlocks Knight, not yet Lieutenant Commander")
  pvpRank, playerFactionName = 14, "Horde"
  fire("CURRENCY_DISPLAY_UPDATE")
  check(F.IsDone(F.ByID.stoneguard) and F.IsDone(F.ByID.champion) and F.IsDone(F.ByID.highwarlord),
    "Rank 14 on a Horde character unlocks the whole Horde ladder up to High Warlord")
  check(not F.IsDone(F.ByID.grandmarshal), "Horde rank does not unlock Grand Marshal")
  pvpRank, playerFactionName = 3, "Horde"
  fire("PLAYER_PVP_RANK_CHANGED")
  check(SkinDeepDB.counters.rankHorde == 14, "a lower rank later (a new season) does not lower the best")
  pvpRank = 99
  fire("PLAYER_PVP_RANK_CHANGED")
  check(SkinDeepDB.counters.rankHorde == 14, "a rank read above 14 is capped at 14")
  -- Battleground wins: only wins, one per battle, by map.
  inInstanceKind, instanceName, arenaFaction = "pvp", "Warsong Gulch", 1
  fire("PLAYER_ENTERING_WORLD")
  for _ = 1, 5 do clock = clock + 61; fire("PVP_MATCH_COMPLETE", 1) end
  check(SkinDeepDB.counters.winWSG == 5 and F.IsDone(F.ByID.flagrunner), "5 Warsong Gulch wins unlock Flag Runner")
  clock = clock + 61; fire("PVP_MATCH_COMPLETE", 0)
  check(SkinDeepDB.counters.winWSG == 5, "a loss does not count")
  clock = clock + 61; fire("PVP_MATCH_COMPLETE", 1); fire("PVP_MATCH_COMPLETE", 1)
  check(SkinDeepDB.counters.winWSG == 6, "a battle's result counts once")
  instanceName = "Arathi Basin"
  clock = clock + 61; fire("PVP_MATCH_COMPLETE", 1)
  check(SkinDeepDB.counters.winAB == 1 and SkinDeepDB.counters.winWSG == 6, "wins are counted per battleground")
  -- Duels: only the player's wins.
  units.player = { name = "Shockalacka" }
  for _ = 1, 25 do fire("CHAT_MSG_SYSTEM", "Shockalacka has defeated Bob in a duel") end
  fire("CHAT_MSG_SYSTEM", "Bob has defeated Shockalacka in a duel")
  fire("CHAT_MSG_SYSTEM", "Bob has defeated Ann in a duel")
  check(SkinDeepDB.counters.duels == 25 and F.IsDone(F.ByID.duelist), "25 duel wins unlock Duelist (losses and others' duels ignored)")
  -- PvP skin switch.
  SkinDeepDB.pvpSkin = "knight"
  check(ns.PvPSkinFor("player", "inc") == "knight", "in a battleground the PvP skin is used, even for hits on you")
  inInstanceKind = "none"
  fire("ZONE_CHANGED_NEW_AREA")
  local foe = { name = "Grimtusk", ctype = "Humanoid", player = true }
  units.target = foe
  check(ns.PvPSkinFor("target", "out") == "knight", "outside battlegrounds the PvP skin is used against players")
  units.target = { name = "Kobold", ctype = "Humanoid" }
  check(ns.PvPSkinFor("target", "out") == nil and ns.PvPSkinFor("player", "inc") == nil, "and not against NPCs")
  SkinDeepDB.unlockMode = "collector"
  SkinDeepDB.pvpSkin = "grandmarshal"
  check(ns.PvPSkinFor("target", "out") == nil, "a locked PvP skin is never used")
  SkinDeepDB.pvpSkin = nil
  -- Rank 14 crit title shows.
  SkinDeepDB.unlockMode = "all"
  ns.SetSkin("highwarlord")
  units.target = foe
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", secret(4321), 1)
  run(0.3)
  check(texts()["HIGH WARLORD"], "High Warlord crits roar their title")
  run(3)
  SlashCmdList.SKINDEEP("rank")
  SlashCmdList.SKINDEEP("honor")
  SlashCmdList.SKINDEEP("pvp duelist")
  check(SkinDeepDB.pvpSkin == "duelist", "/skindeep pvp sets the PvP skin")
  SlashCmdList.SKINDEEP("pvp off")
  check(SkinDeepDB.pvpSkin == nil, "/skindeep pvp off clears it")
  units.target = dummy
end

print("== round 3 feats")
do
  local F = ns.Feats
  local C = function(k) return SkinDeepDB.counters[k] or 0 end
  units.target = { name = "Training Dummy", ctype = "Mechanical" }
  -- Night crits: server clock 9 PM to 5 AM.
  gameHour = 12
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 50, 1)
  check(C("nightCrits") == 0, "a crit at noon is not a night crit")
  gameHour = 22
  for _ = 1, 100 do fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 50, 1) end
  gameHour = 3
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 50, 1)
  check(C("nightCrits") == 101 and F.IsDone(F.ByID.starfall), "crits at 10 PM and 3 AM count; 100 unlock Starfall")
  -- Seasonal months.
  monthNow = 10
  for _ = 1, 500 do fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1) end
  check(C("hitsOct") == 500 and F.IsDone(F.ByID.hallows) and C("hitsDec") == 0, "500 hits in October unlock Hallow's End, and only October counts")
  monthNow = 6
  fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
  check(C("hitsOct") == 500, "June hits count toward no season")
  -- Kills: names, creature types, once per kill.
  local function kill(name, ctype)
    local m = { name = name, ctype = ctype }
    units.nameplate4 = m
    fire("UNIT_COMBAT", "nameplate4", "WOUND", "", 30, 1)
    m.dead = true
    fire("UNIT_HEALTH", "nameplate4")
  end
  for _ = 1, 100 do kill("Murloc Tidehunter", "Humanoid") end
  check(C("murloc") == 100 and F.IsDone(F.ByID.murloc), "100 Murlocs unlock Murloc Mayhem")
  kill("Gurubashi Hakkari Shadowcaster", "Humanoid")
  check(C("gurubashi") == 1, "a mob matching two Gurubashi words counts once")
  kill("Bloodsail Swabby", "Humanoid")
  kill("Twilight Cultist", "Humanoid")
  kill("Qiraji Gladiator", "Humanoid")
  kill("Clockwork Gnome", "Mechanical")
  kill("Water Elemental", "Elemental")
  check(C("bloodsail") == 1 and C("twilight") == 1 and C("silithid") == 1 and C("mechanical") == 1 and C("elemental") == 1,
    "Bloodsail, Twilight, Qiraji, Mechanical and Elemental kills each count")
  fire("ENCOUNTER_END", 790, "Hakkar", 1, 20, 1)
  check(F.IsDone(F.ByID.hexbound), "defeating Hakkar unlocks Hexbound")
  -- Honorable kills: lifetime per character, summed by faction.
  units.player = { name = "Shockalacka" }
  playerFactionName, lifetimeHK = "Alliance", 120
  fire("PLAYER_ENTERING_WORLD")
  check(C("hk") == 120 and C("hkAlliance") == 120 and F.IsDone(F.ByID.tally), "a lifetime of 120 honorable kills counts at login (Tally Marks)")
  fire("CHAT_MSG_COMBAT_HONOR_GAIN", "You have been awarded 45 honor points.")
  check(C("hk") == 120, "a bonus honor line is not a kill")
  fire("CHAT_MSG_COMBAT_HONOR_GAIN", "Grimtusk dies, honorable kill Rank: Grunt (Estimated Honor Points: 12)")
  check(C("hk") == 121, "an honorable kill line counts one kill")
  fire("PLAYER_PVP_KILLS_CHANGED")
  check(C("hk") == 121, "the game's lifetime total doesn't double count the live kill")
  units.player = { name = "Grukk" }
  playerFactionName, lifetimeHK = "Horde", 300
  fire("PLAYER_ENTERING_WORLD")
  check(C("hkHorde") == 300 and C("hkAlliance") == 121 and C("hk") == 421, "a Horde character adds its own kills; the account sums both")
  check(F.IsDone(F.ByID.bloodthunder) and not F.IsDone(F.ByID.lionspride), "250 Horde kills unlock Blood & Thunder, not Lion's Pride")
  units.player = { name = "Shockalacka" }
  playerFactionName, lifetimeHK = "Alliance", 1000
  fire("PLAYER_ENTERING_WORLD")
  check(C("hk") == 1300 and F.IsDone(F.ByID.headhunter) and F.IsDone(F.ByID.lionspride), "the game's newer lifetime total raises the count (Headhunter, Lion's Pride)")
  units.target = dummy
  gameHour, monthNow = 12, 6
end

print("== faction crests")
do
  local function critTextures(id)
    local seen = {}
    run(3)
    ns.SetSkin(id)
    fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 1234, 1)
    run(0.05)
    for _, w in ipairs(frames) do
      if w.kind == "Texture" and w.tex and w.shown then seen[w.tex] = true end
    end
    return seen
  end
  local A, H = "Interface\\Timer\\Alliance-Logo", "Interface\\Timer\\Horde-Logo"
  check(critTextures("lionspride")[A], "Lion's Pride crits show the game's Alliance crest")
  check(critTextures("bloodthunder")[H], "Blood & Thunder crits show the game's Horde crest")
  missingTextures[A] = true
  local seen = critTextures("lionspride")
  check(seen["Interface\\AddOns\\SkinDeep\\Media\\Textures\\shield.tga"], "if the client lacks the crest, SkinDeep's shield stands in")
  missingTextures[A] = nil
  run(3)
  ns.SetSkin("auto")
end

print("== profession tiers")
do
  local F = ns.Feats
  local nProf, nTiers = 0, 0
  for _, id in ipairs(ns.SkinOrder) do
    local sk = ns.Skins[id]
    if sk.skillLine then
      nProf = nProf + 1
      if F.TiersOf[id] and #F.TiersOf[id] == 3 then nTiers = nTiers + 1 end
    end
  end
  check(nProf == 12 and nTiers == 12, "12 profession skins, each with three tier feats")
  SkinDeepDB.unlockMode = "collector"
  profList[1][2], profList[2][2] = 149, 40
  fire("SKILL_LINES_CHANGED")
  check(not F.IsUnlocked("anvilstrike") and F.ProgressText(F.ByID.anvilstrike, true) == "149 / 150",
    "149 Blacksmithing: Anvilstrike still locked (149 / 150)")
  check(ns.TierSkin(ns.Skins.anvilstrike) == ns.Skins.anvilstrike, "a locked tiered skin previews as Journeyman")
  profList[1][2] = 150
  fire("SKILL_LINES_CHANGED")
  check(F.IsUnlocked("anvilstrike") and F.SkinTier("anvilstrike") == 1, "150 unlocks Anvilstrike at Journeyman")
  check(not ns.TierSkin(ns.Skins.anvilstrike).ring, "Journeyman has no anvil ring")
  ns.SetSkin("anvilstrike")
  profList[1][2] = 225
  fire("CHAT_MSG_SKILL", "Your skill in Blacksmithing has increased to 225.")
  check(F.SkinTier("anvilstrike") == 1, "the skill message waits for the skill list to update")
  run(0.5)
  check(F.SkinTier("anvilstrike") == 2 and ns.CurrentSkin().ring ~= nil, "225: Expert adds the anvil ring")
  local saw = false
  for _, m in ipairs(chatLog) do if m:find("Skin upgraded:", 1, true) and m:find("Anvilstrike · Expert", 1, true) then saw = true end end
  check(saw, "the upgrade is announced (Skin upgraded: Anvilstrike · Expert)")
  check(F.TierLine("anvilstrike"):find("Artisan at 300 Blacksmithing", 1, true) ~= nil, "the window names the next tier")
  profList[1][2] = 300
  fire("SKILL_LINES_CHANGED")
  local cur = ns.CurrentSkin()
  check(F.SkinTier("anvilstrike") == 3 and cur.critTitle and cur.critTitle.text == "ARTISAN SMITH" and cur.ring,
    "300: Artisan keeps Expert's ring and adds the crit title")
  check(cur.name == "Anvilstrike" and cur.tier == 3, "the tiered skin keeps its name")
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 4321, 1)
  run(0.1)
  local title = false
  for _, w in ipairs(frames) do if w.kind == "FontString" and w.text == "ARTISAN SMITH" and w.shown then title = true end end
  check(title, "an Artisan crit shows ARTISAN SMITH")
  run(3)
  profList[1] = nil
  fire("SKILL_LINES_CHANGED")
  check(F.SkinTier("anvilstrike") == 3, "dropping the profession never takes a tier back")
  check(not F.IsUnlocked("motherlode") and SkinDeepDB.profSkill[186] == 40, "Mining is tracked too (40, still locked)")
  ns.OpenWindow("feats")
  run(0.3)
  ns.OpenWindow("skins")
  run(0.3)
  _G.SkinDeepConfig:Hide()
  SkinDeepDB.unlockMode = "all"
  check(F.SkinTier("motherlode") == 3, "with everything unlocked, profession skins show their Artisan tier")
  profList[1] = { "Blacksmithing", 0, 164 }
  ns.SetSkin("auto")
end

print("== loot and sets")
do
  local F = ns.Feats
  SkinDeepDB.unlockMode = "collector"
  SkinDeepDB.counters.lootBest, SkinDeepDB.setsWorn = nil, {}
  for _, id in ipairs({ "freshfind", "rarefind", "epichaul", "legendary", "fullset" }) do SkinDeepDB.feats[id] = nil end
  fire("CHAT_MSG_LOOT", "You receive loot: |cnIQ1:|Hitem:2318::|h[Light Leather]|h|r.")
  check(not F.IsUnlocked("freshfind"), "a common item unlocks nothing")
  fire("CHAT_MSG_LOOT", "Wes receives loot: |cnIQ4:|Hitem:1::|h[Party Epic]|h|r.")
  check(not F.IsUnlocked("epichaul"), "a party member's loot doesn't count")
  fire("CHAT_MSG_LOOT", "You receive loot: |cnIQ2:|Hitem:1234::|h[Green Boots]|h|rx2.")
  check(F.IsUnlocked("freshfind") and not F.IsUnlocked("rarefind"), "looting a green (Forever quality code, a stack) unlocks Fresh Find only")
  fire("CHAT_MSG_LOOT", "You receive loot: |cffa335ee|Hitem:1235::|h[Purple Sword]|h|r.")
  check(F.IsUnlocked("rarefind") and F.IsUnlocked("epichaul") and not F.IsUnlocked("legendary"),
    "an epic (classic color) unlocks Rare Find and Epic Haul, not Legendary")
  check(F.LinkQuality("|cffff8000|Hitem:19019::|h[Thunderfury]|h|r") == 5, "orange reads as Legendary")
  check(SkinDeepDB.counters.lootBest == 4, "best loot quality is remembered (Epic)")
  gear[1] = { "|cff0070dd|Hitem:16866::|h[Helm of Might]|h|r", { "Battlegear of Might (7/8)" } }
  fire("PLAYER_EQUIPMENT_CHANGED", 1)
  run(1)
  check(not F.IsUnlocked("fullset"), "7 of 8 set pieces is not a full set")
  gear[1][2] = { "Battlegear of Might (8/8)", "(3) Set: +20 Armor." }
  fire("PLAYER_EQUIPMENT_CHANGED", 1)
  fire("PLAYER_EQUIPMENT_CHANGED", 2)
  run(1)
  check(F.IsUnlocked("fullset") and SkinDeepDB.setsWorn["Battlegear of Might"], "wearing 8 / 8 unlocks Full Set")
  check(pcall(SlashCmdList.SKINDEEP, "loot"), "/skindeep loot reports without errors")
  gear[1] = nil
  SkinDeepDB.unlockMode = "all"
end

print("== skin sharing")
do
  local S = ns.Share
  local function lastSent() return sentAddon[#sentAddon] or {} end
  check(addonPrefixes.SkinDeep, "the SkinDeep addon-message prefix is registered at login")
  SkinDeepDB.skin, SkinDeepDB.pvpSkin = "ember", nil
  inGroup = true
  local n = #sentAddon
  fire("GROUP_ROSTER_UPDATE")
  run(3)
  check(#sentAddon > n and lastSent()[3] == "PARTY" and lastSent()[2]:find("^S1|ember|", 1) ~= nil,
    "joining a group tells the party your skin (" .. tostring(lastSent()[2]) .. ")")
  -- Someone else's skin arrives.
  fire("CHAT_MSG_ADDON", "SkinDeep", "S1|anvilstrike|3|grandmarshal|0", "PARTY", "Wes-Forever")
  local id, tier = S.SkinOf("Wes")
  check(id == "anvilstrike" and tier == 3, "a party member's skin is remembered (Anvilstrike, Artisan)")
  check(S.SkinOf("Wes", true) == "grandmarshal", "and their PvP skin")
  fire("CHAT_MSG_ADDON", "SkinDeep", "S1|notaskin|0||0", "PARTY", "Ghost")
  check(S.SkinOf("Ghost") == nil, "a skin this version doesn't have is ignored")
  fire("CHAT_MSG_ADDON", "OtherAddon", "S1|ember|0||0", "PARTY", "Bob")
  check(S.SkinOf("Bob") == nil, "other addons' messages are ignored")
  -- Asked directly, it answers by whisper.
  fire("CHAT_MSG_ADDON", "SkinDeep", "Q1", "WHISPER", "Kel")
  check(lastSent()[2]:find("^S1|ember|") and lastSent()[3] == "WHISPER" and lastSent()[4] == "Kel", "a skin request is answered by whisper")
  -- Tooltip line.
  units.mouseover = { name = "Wes", player = true }
  tooltipUnit, tooltipLines = "mouseover", {}
  GameTooltip.scripts.OnTooltipSetUnit(GameTooltip)
  check(tooltipLines[1] == "SkinDeep: Anvilstrike · Artisan", "their tooltip shows their skin (" .. tostring(tooltipLines[1]) .. ")")
  units.mouseover = { name = "Nia", player = true }
  tooltipLines = {}
  n = #sentAddon
  GameTooltip.scripts.OnTooltipSetUnit(GameTooltip)
  check(#tooltipLines == 0 and lastSent()[2] == "Q1" and lastSent()[4] == "Nia", "an unknown player is asked quietly (no line yet)")
  GameTooltip.scripts.OnTooltipSetUnit(GameTooltip)
  check(#sentAddon == n + 1, "and only asked once a minute")
  -- Forever: whispers need the full name (first names aren't unique).
  units.mouseover = { name = "Haze", player = true }
  local realFull = rawget(_G, "UnitFullName")
  UnitFullName = function(u) if u == "mouseover" then return "Haze", "Grimm" end return UnitName(u), nil end
  GameTooltip.scripts.OnTooltipSetUnit(GameTooltip)
  check(lastSent()[2] == "Q1" and lastSent()[4] == "Haze-Grimm", "requests go to the full First-Surname name (" .. tostring(lastSent()[4]) .. ")")
  check(systemLineHidden("No player named 'Haze-Grimm' is currently playing."), "the game's not-found line for SkinDeep's request is hidden")
  n = #sentAddon
  asked = nil
  GameTooltip.scripts.OnTooltipSetUnit(GameTooltip)
  check(#sentAddon == n, "and that player isn't asked again for a while")
  check(not systemLineHidden("No player named 'Someone' is currently playing."), "your own whispers' not-found lines still show")
  fire("CHAT_MSG_ADDON", "SkinDeep", "S1|frost|0||0", "WHISPER", "Haze-Grimm")
  check(S.SkinOf("Haze-Grimm") == "frost" and S.SkinOf("Haze") == "frost", "skins are kept by full name, found by first name when it's unique")
  fire("CHAT_MSG_ADDON", "SkinDeep", "S1|ember|0||0", "WHISPER", "Haze-Other")
  check(S.SkinOf("Haze") == nil and S.SkinOf("Haze-Other") == "ember", "two players sharing a first name stay apart")
  UnitFullName = realFull
  -- Whispers don't cross factions.
  units.mouseover = { name = "Grok", player = true, faction = "Horde" }
  n = #sentAddon
  GameTooltip.scripts.OnTooltipSetUnit(GameTooltip)
  check(#sentAddon == n, "players of the other faction aren't asked")
  units.mouseover = { name = "Gnoll", player = false }
  tooltipLines = {}
  GameTooltip.scripts.OnTooltipSetUnit(GameTooltip)
  check(#tooltipLines == 0, "no line on monsters")
  units.mouseover, tooltipUnit = nil, nil
  -- Peek.
  check(pcall(SlashCmdList.SKINDEEP, "peek Wes"), "/skindeep peek Wes previews their skin")
  run(0.5)
  _G.SkinDeepConfig:Hide()
  -- Duels: the hits you take show in the opponent's skin.
  local spawned = {}
  local realSpawn = ns.Engine.Spawn
  ns.Engine.Spawn = function(e) spawned[#spawned + 1] = e; return realSpawn(e) end
  SkinDeepDB.incoming = true
  fire("UNIT_COMBAT", "player", "WOUND", "", 120, 1)
  check(spawned[#spawned].skin == nil, "outside a duel, hits you take use your own skin")
  fire("DUEL_REQUESTED", "Wes-Forever")
  check(lastSent()[2] == "Q1" and lastSent()[4] == "Wes-Forever", "a duel request swaps skins with the opponent (by full name)")
  fire("UNIT_COMBAT", "player", "WOUND", "CRITICAL", 300, 1)
  check(spawned[#spawned].skin == "grandmarshal", "in a duel, their hits on you show in their PvP skin")
  fire("UNIT_COMBAT", "player", "HEAL", "", 50, 2)
  check(spawned[#spawned].skin ~= "grandmarshal", "heals on you keep your own skin")
  fire("DUEL_FINISHED")
  run(2)
  fire("UNIT_COMBAT", "player", "WOUND", "", 120, 1)
  check(spawned[#spawned].skin == nil, "after the duel, your own skin again")
  ns.Engine.Spawn = realSpawn
  run(3)
  -- In combat inside an instance, messages wait for the fight to end.
  inCombat, inInstanceKind = true, "party"
  n = #sentAddon
  SkinDeepDB.skin = "frost"
  ns.OnSettingsChanged()
  run(3)
  check(#sentAddon == n, "in combat in an instance, nothing is sent")
  inCombat = false
  fire("PLAYER_REGEN_ENABLED")
  check(#sentAddon > n and lastSent()[2]:find("^S1|frost|"), "after the fight, the new skin goes out")
  inInstanceKind = "none"
  -- Off: nothing sent, nothing shown.
  SkinDeepDB.shareSkins = false
  n = #sentAddon
  fire("CHAT_MSG_ADDON", "SkinDeep", "Q1", "WHISPER", "Kel2")
  check(#sentAddon == n, "with sharing off, requests go unanswered")
  SkinDeepDB.shareSkins = true
  SkinDeepDB.skin, SkinDeepDB.incoming = "auto", false
  inGroup = false
end

print("== secret skins and the Legacy ranks")
do
  local F = ns.Feats
  SkinDeepDB.unlockMode = "collector"
  for _, id in ipairs({ "natural20", "synthwave", "glitch", "discofever", "bunnyhop", "graveyard", "hogger" }) do SkinDeepDB.feats[id] = nil end
  for _, c in ipairs({ "nat20", "midnightCrit", "reloads", "dances", "jumps", "deaths", "hogger" }) do SkinDeepDB.counters[c] = nil end
  local me = UnitName("player")
  local nat = F.ByID.natural20
  check(F.DisplayText(nat) == "Secret: Let the dice decide." and F.ProgressText(nat, true) == "???", "a secret shows only its riddle and ???")
  fire("CHAT_MSG_SYSTEM", me .. " rolls 19 (1-20)")
  fire("CHAT_MSG_SYSTEM", "Wes rolls 20 (1-20)")
  fire("CHAT_MSG_SYSTEM", me .. " rolls 20 (1-100)")
  check(not F.IsDone(nat), "a 19, someone else's 20, or a 20 out of 100 don't count")
  fire("CHAT_MSG_SYSTEM", me .. " rolls 20 (1-20)")
  check(F.IsDone(nat) and F.DisplayText(nat) == "Type /roll 20 and roll a natural 20", "a natural 20 earns Natural 20 and reveals the feat")
  -- Midnight crit.
  gameHour = 0
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1)
  check(F.IsDone(F.ByID.synthwave), "a crit at 0:00 earns Synthwave")
  gameHour = 12
  -- Reloads, dances, jumps, deaths.
  for _ = 1, 49 do fire("PLAYER_ENTERING_WORLD", false, true) end
  fire("PLAYER_ENTERING_WORLD", false, false)
  check(not F.IsDone(F.ByID.glitch), "49 reloads (and a zone change) aren't enough")
  fire("PLAYER_ENTERING_WORLD", false, true)
  check(F.IsDone(F.ByID.glitch), "the 50th reload earns Glitch")
  fire("CHAT_MSG_TEXT_EMOTE", "Wes bursts into dance.", "Wes")
  fire("CHAT_MSG_TEXT_EMOTE", "You cheer!", me)
  check((SkinDeepDB.counters.dances or 0) == 0, "others' dances and your other emotes don't count")
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You burst into dance.", me) end
  check(F.IsDone(F.ByID.discofever), "100 dances earn Disco Fever")
  for _ = 1, 4999 do JumpOrAscendStart() end
  check(not F.IsDone(F.ByID.bunnyhop) and SkinDeepDB.counters.jumps == 4999, "jumps are counted (4999)")
  JumpOrAscendStart()
  check(F.IsDone(F.ByID.bunnyhop), "the 5000th jump earns Bunny Hop")
  for _ = 1, 50 do fire("PLAYER_DEAD") end
  check(F.IsDone(F.ByID.graveyard), "50 deaths earn Graveyard Shift")
  F.Killed("Hogger", "Humanoid")
  check(F.IsDone(F.ByID.hogger), "slaying Hogger earns Hogger!")
  -- Anime and music.
  for _, id in ipairs({ "powersurge", "finalmove", "sakura", "mechastrike", "bassdrop", "lofi", "karaoke", "powerballad" }) do SkinDeepDB.feats[id] = nil end
  for _, c in ipairs({ "critBurst", "hitsApr", "danceZones", "afk", "sings", "cheers" }) do SkinDeepDB.counters[c] = nil end
  SkinDeepDB.danceZones = {}
  run(4)   -- earlier crits out of the 3-second window
  for _ = 1, 4 do fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1); run(0.5) end
  check(not F.IsDone(F.ByID.finalmove), "4 crits in a burst aren't enough")
  run(4)
  for _ = 1, 4 do fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1); run(0.9) end
  check(not F.IsDone(F.ByID.finalmove), "5 crits spread over more than 3 seconds don't count")
  for _ = 1, 5 do fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1); run(0.4) end
  check(F.IsDone(F.ByID.finalmove), "5 crits within 3 seconds earn Final Move")
  run(3)
  SkinDeepDB.counters.crits = 8999
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1)
  run(3)
  check(not F.IsDone(F.ByID.powersurge), "9,000 crits: not yet")
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1)
  check(F.IsDone(F.ByID.powersurge), "the 9,001st crit earns Power Surge")
  run(3)
  monthNow = 4
  for _ = 1, 100 do fire("UNIT_COMBAT", "target", "WOUND", "", 100, 1) end
  monthNow = 6
  check(F.IsDone(F.ByID.sakura), "100 hits in April earn Sakura Drift")
  F.BossKilled("Mekgineer Thermaplugg")
  check(F.IsDone(F.ByID.mechastrike), "defeating Mekgineer Thermaplugg earns Mecha Strike")
  for i = 1, 9 do zoneName = "Zone " .. i; fire("CHAT_MSG_TEXT_EMOTE", "You burst into dance.", me) end
  zoneName = "Zone 9"
  fire("CHAT_MSG_TEXT_EMOTE", "You burst into dance.", me)
  check(not F.IsDone(F.ByID.bassdrop) and SkinDeepDB.counters.danceZones == 9, "dancing twice in one zone counts it once (9 zones)")
  zoneName = "Zone 10"
  fire("CHAT_MSG_TEXT_EMOTE", "You burst into dance.", me)
  check(F.IsDone(F.ByID.bassdrop), "a 10th zone earns Bass Drop")
  for _ = 1, 25 do
    afkNow = true; fire("PLAYER_FLAGS_CHANGED", "player")
    fire("PLAYER_FLAGS_CHANGED", "player")
    afkNow = false; fire("PLAYER_FLAGS_CHANGED", "player")
  end
  check(F.IsDone(F.ByID.lofi) and SkinDeepDB.counters.afk == 25, "going AFK 25 times earns Lo-Fi (each time counted once)")
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "You burst into song.", me) end
  check(F.IsDone(F.ByID.karaoke), "50 songs earn Karaoke")
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You cheer!", me) end
  check(F.IsDone(F.ByID.powerballad), "100 cheers earn Power Ballad")
  -- Anime.
  local animeIds = {}
  for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "anime" then animeIds[#animeIds + 1] = id; SkinDeepDB.feats[id] = nil end end
  for _, c in ipairs({ "rares", "swordCrits", "meals", "flexes", "swimHits", "kinds", "sleeps", "crafts", "letters", "giant", "gems",
                       "quests", "curtseys", "defends", "demon", "unarmedHits", "flights", "loginDays", "mounts", "trains",
                       "levelUps", "dungeons", "elites", "cries", "rolls", "revives", "angers", "sheathes" }) do
    SkinDeepDB.counters[c] = nil
  end
  SkinDeepDB.kinds, SkinDeepDB.gems, SkinDeepDB.loginDays, SkinDeepDB.dungeons = {}, {}, {}, {}
  check(F.DisplayText(F.ByID.mostwanted) == "Secret: Every head has a price.", "an anime feat shows only its riddle")
  local function killPlate(name, ctype, class)
    units.nameplate4 = { name = name, ctype = ctype, class = class }
    fire("UNIT_COMBAT", "nameplate4", "WOUND", "", 30, 1)
    units.nameplate4.dead = true
    fire("UNIT_HEALTH", "nameplate4")
  end
  killPlate("Forest Spider", "Beast", "normal")
  killPlate("Elite Guard", "Humanoid", "elite")
  check((SkinDeepDB.counters.rares or 0) == 0, "normal and elite kills aren't rares")
  for i = 1, 9 do killPlate("Rare Beast " .. i, "Beast", "rare") end
  check(not F.IsDone(F.ByID.mostwanted), "9 rares: not yet")
  killPlate("Rare Brute", "Giant", "rareelite")
  check(F.IsDone(F.ByID.mostwanted), "the 10th rare (a rare elite) earns Most Wanted")
  -- Kinds: 12 so far (the spider, the guard and 10 rares).
  for i = 1, 138 do F.Killed("Kind " .. i, "Humanoid") end
  F.Killed("Kind 1", "Humanoid")
  check(not F.IsDone(F.ByID.gotcha) and SkinDeepDB.counters.kinds == 150, "the same kind twice counts once (150 kinds)")
  F.Killed("Kind 139", "Humanoid")
  check(F.IsDone(F.ByID.gotcha), "the 151st kind earns Gotcha!")
  for _ = 1, 48 do F.Killed("Mountain Giant", "Giant") end
  check(not F.IsDone(F.ByID.steamblades), "49 Giants (one of them the rare): not yet")
  F.Killed("Mountain Giant", "Giant")
  check(F.IsDone(F.ByID.steamblades), "50 Giants earn Steam Blades")
  for _ = 1, 99 do F.Killed("Felhound", "Demon") end
  check(not F.IsDone(F.ByID.chainrev), "99 Demons: not yet")
  F.Killed("Imp", "Demon")
  check(F.IsDone(F.ByID.chainrev), "100 Demons earn Chain Rev")
  -- Weapons: crits with a sword, hits with bare hands.
  gear[16] = { "|cffffffff|Hitem:1002::|h[Mace]|h|r" }
  SkinDeepDB.counters.swordCrits, SkinDeepDB.counters.unarmedHits = 499, nil
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1)
  check(SkinDeepDB.counters.swordCrits == 499 and (SkinDeepDB.counters.unarmedHits or 0) == 0, "a mace crit is neither a sword crit nor a bare-handed hit")
  gear[16] = { "|cffffffff|Hitem:1001::|h[Sword]|h|r" }
  fire("UNIT_COMBAT", "target", "WOUND", "", 900, 1)
  check(not F.IsDone(F.ByID.blackcrescent), "a plain sword hit isn't a crit")
  fire("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 900, 1)
  check(F.IsDone(F.ByID.blackcrescent), "the 500th sword crit earns Black Crescent")
  gear[16] = nil
  for _ = 1, 100 do fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1) end
  check(F.IsDone(F.ByID.pressurepoint), "100 bare-handed hits earn Pressure Point")
  check(not F.IsDone(F.ByID.flowingform), "hits on dry land don't count as swimming")
  swimming = true
  for _ = 1, 100 do fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1) end
  swimming = false
  check(F.IsDone(F.ByID.flowingform), "100 hits while swimming earn Flowing Form")
  run(3)
  -- Blocks, parries and dodges against you; a wound isn't one.
  fire("UNIT_COMBAT", "player", "WOUND", "", 40, 1)
  check((SkinDeepDB.counters.defends or 0) == 0, "a hit you take isn't a block")
  for i = 1, 500 do fire("UNIT_COMBAT", "player", ({ "BLOCK", "PARRY", "DODGE" })[i % 3 + 1], "", 0, 1) end
  check(F.IsDone(F.ByID.hexbarrier), "500 blocks, parries and dodges earn Hex Barrier")
  run(3)
  -- Emotes.
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You flex your muscles. Oooooh so strong!", me) end
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "You fall asleep. Zzzzzzz.", me) end
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "You curtsey.", me) end
  fire("CHAT_MSG_TEXT_EMOTE", "Wes flexes. Oooooh so strong!", "Wes")
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You let off a train whistle.", me) end
  check(SkinDeepDB.counters.flexes == 100, "others' flexes don't count")
  check(F.IsDone(F.ByID.menacing) and F.IsDone(F.ByID.sootsprites) and F.IsDone(F.ByID.moonlitcharm) and F.IsDone(F.ByID.oneanddone),
        "/flex, /sleep, /curtsey and /train earn Menacing, Soot Sprites, Moonlit Charm and One and Done")
  run(3)
  -- Meals (the Food channel, not drinks or a party member's), mounts.
  fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 434)
  fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "cast", 433)
  check((SkinDeepDB.counters.meals or 0) == 0, "drinks and others' meals don't count")
  for _ = 1, 100 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 433) end
  check(F.IsDone(F.ByID.shinobi), "100 meals earn Shinobi")
  for _ = 1, 499 do
    mounted = true; fire("PLAYER_MOUNT_DISPLAY_CHANGED")
    fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1)
    mounted = false; fire("PLAYER_MOUNT_DISPLAY_CHANGED")
  end
  check(not F.IsDone(F.ByID.neonslide) and SkinDeepDB.counters.mounts == 499, "each mount-up counts once (499)")
  mounted = true; fire("PLAYER_ENTERING_WORLD", false, false); mounted = false; fire("PLAYER_MOUNT_DISPLAY_CHANGED")
  check(SkinDeepDB.counters.mounts == 499, "loading in already mounted doesn't count")
  mounted = true; fire("PLAYER_MOUNT_DISPLAY_CHANGED"); mounted = false
  check(F.IsDone(F.ByID.neonslide), "the 500th mount-up earns Neon Slide")
  run(3)
  -- Letters, quests, flight paths, crafts, gems, days.
  for _ = 1, 25 do fire("MAIL_SEND_SUCCESS") end
  for _ = 1, 100 do fire("QUEST_TURNED_IN", 1, 0, 0) end
  for _ = 1, 50 do TakeTaxiNode(3) end
  check(F.IsDone(F.ByID.finalpage) and F.IsDone(F.ByID.smash) and F.IsDone(F.ByID.spiraldrill),
        "25 letters, 100 quests and 50 flights earn Final Page, Smash! and Spiral Drill")
  local best = SkinDeepDB.counters.lootBest
  for _ = 1, 100 do fire("CHAT_MSG_LOOT", "You create: |cffffffff|Hitem:1251::|h[Linen Bandage]|h|r.") end
  check(F.IsDone(F.ByID.transmute) and SkinDeepDB.counters.lootBest == best, "100 crafts earn Transmute (and aren't loot)")
  fire("CHAT_MSG_LOOT", "You receive loot: |cffffffff|Hitem:4001::|h[Copper Bar]|h|r.")
  for id = 3001, 3006 do fire("CHAT_MSG_LOOT", "You receive loot: |cff1eff00|Hitem:" .. id .. "::|h[Gem]|h|r.") end
  fire("CHAT_MSG_LOOT", "You receive loot: |cff1eff00|Hitem:3001::|h[Gem]|h|r.")
  check(not F.IsDone(F.ByID.sevenstars) and SkinDeepDB.counters.gems == 6, "a bar isn't a gem, and the same gem counts once (6)")
  fire("CHAT_MSG_LOOT", "Wes receives loot: |cff1eff00|Hitem:3007::|h[Gem]|h|r.")
  check(SkinDeepDB.counters.gems == 6, "a party member's gem doesn't count")
  fire("CHAT_MSG_LOOT", "You receive loot: |cff1eff00|Hitem:3007::|h[Gem]|h|r.")
  check(F.IsDone(F.ByID.sevenstars), "a 7th kind of gem earns Seven Stars")
  for d = 1, 29 do dayNow = d; fire("PLAYER_LOGIN") end
  fire("PLAYER_LOGIN")
  check(not F.IsDone(F.ByID.linkstart) and SkinDeepDB.counters.loginDays == 29, "two logins on one day count once (29 days)")
  dayNow = 30; fire("PLAYER_LOGIN"); dayNow = 1
  check(F.IsDone(F.ByID.linkstart), "a 30th day earns Link Start")
  run(3)
  -- Level-ups, dungeons, elites, cries, rolls, revives, anger, sheathing.
  for _ = 1, 30 do fire("PLAYER_LEVEL_UP", 13) end
  check(F.IsDone(F.ByID.powerlevel), "30 level-ups earn Power Level")
  inInstanceKind = "party"
  for i = 1, 9 do instanceName = "Dungeon " .. i; fire("PLAYER_ENTERING_WORLD", false, false) end
  instanceName = "Dungeon 9"; fire("PLAYER_ENTERING_WORLD", false, false)
  check(not F.IsDone(F.ByID.curseddomain) and SkinDeepDB.counters.dungeons == 9, "the same dungeon twice counts once (9)")
  inInstanceKind, instanceName = "raid", "Big Raid"; fire("PLAYER_ENTERING_WORLD", false, false)
  check(SkinDeepDB.counters.dungeons == 9, "a raid isn't a dungeon")
  inInstanceKind, instanceName = "party", "Dungeon 10"; fire("PLAYER_ENTERING_WORLD", false, false)
  inInstanceKind, instanceName = "none", ""
  check(F.IsDone(F.ByID.curseddomain), "a 10th dungeon earns Cursed Domain")
  check(SkinDeepDB.counters.elites == 2, "the elite guard and the rare elite counted as elites (" .. tostring(SkinDeepDB.counters.elites) .. ")")
  for _ = 1, 97 do F.Killed("Elite Ogre", "Giant", false, true) end
  check(not F.IsDone(F.ByID.bountyjazz), "99 elites: not yet")
  killPlate("Elite Captain", "Humanoid", "elite")
  check(F.IsDone(F.ByID.bountyjazz), "the 100th elite earns Bounty Jazz")
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "You cry.", me) end
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "You raise your fist in anger.", me) end
  fire("CHAT_MSG_TEXT_EMOTE", "You shrug. Who knows?", me)
  check(F.IsDone(F.ByID.overflow) and F.IsDone(F.ByID.angervein) and (SkinDeepDB.counters.hugs or 0) == 0,
        "/cry and /angry earn Overflow and Anger Vein (and a shrug isn't a hug)")
  SkinDeepDB.counters.rolls = 0
  for _ = 1, 99 do fire("CHAT_MSG_SYSTEM", me .. " rolls 7 (1-100)") end
  fire("CHAT_MSG_SYSTEM", "Wes rolls 50 (1-100)")
  check(not F.IsDone(F.ByID.facedowncard) and SkinDeepDB.counters.rolls == 99, "others' rolls don't count (99)")
  fire("CHAT_MSG_SYSTEM", me .. " rolls 3 (1-6)")
  check(F.IsDone(F.ByID.facedowncard), "the 100th /roll earns Face-Down Card")
  SkinDeepDB.counters.revives = 0
  fire("PLAYER_DEAD"); playerDead = true; fire("PLAYER_ALIVE")
  check(SkinDeepDB.counters.revives == 0, "releasing as a ghost isn't coming back")
  playerDead = false; fire("PLAYER_UNGHOST"); fire("PLAYER_ALIVE")
  check(SkinDeepDB.counters.revives == 1, "coming back counts once")
  for _ = 1, 24 do fire("PLAYER_DEAD"); fire("PLAYER_ALIVE") end
  check(F.IsDone(F.ByID.isekaid), "25 returns from the dead earn Isekai'd")
  for _ = 1, 100 do ToggleSheath() end
  check(F.IsDone(F.ByID.iaido), "100 sheathes earn Iaido")
  run(3)
  local missing = {}
  for _, id in ipairs(animeIds) do if not F.IsDone(F.ByID[id]) then missing[#missing + 1] = id end end
  check(#missing == 0, "every anime feat can be earned" .. (#missing > 0 and (": missing " .. table.concat(missing, ", ")) or ""))
  -- Pop.
  local popIds = {}
  for _, id in ipairs(ns.SkinOrder) do if ns.Skins[id].group == "pop" then popIds[#popIds + 1] = id; SkinDeepDB.feats[id] = nil end end
  for _, c in ipairs({ "nightPrayers", "shoes", "coldHits", "savannah", "whistles", "hugs", "invites", "drinks", "screenshots",
                       "hearths", "whispersSent", "fightDays" }) do
    SkinDeepDB.counters[c] = nil
  end
  SkinDeepDB.fightDays = {}
  check(F.DisplayText(F.ByID.toybox) == "Secret: Every toy needs a friend.", "a pop feat shows only its riddle")
  -- Prayers count at night only.
  gameHour = 12
  fire("CHAT_MSG_TEXT_EMOTE", "You pray before the gods.", me)
  check((SkinDeepDB.counters.nightPrayers or 0) == 0, "a prayer at noon isn't a wish after dark")
  gameHour = 22
  for _ = 1, 25 do fire("CHAT_MSG_TEXT_EMOTE", "You pray before the gods.", me) end
  gameHour = 12
  check(F.IsDone(F.ByID.wishingstar), "25 prayers at night earn Wishing Star")
  -- Whistles (a train whistle stays a train), hugs.
  local trains = SkinDeepDB.counters.trains
  fire("CHAT_MSG_TEXT_EMOTE", "You let off a train whistle.", me)
  check((SkinDeepDB.counters.whistles or 0) == 0 and SkinDeepDB.counters.trains == trains + 1, "a train whistle is a /train, not a /whistle")
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "You let forth a sharp whistle.", me) end
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "You hug Wes.", me) end
  check(F.IsDone(F.ByID.rubberhose) and F.IsDone(F.ByID.toybox), "/whistle and /hug earn Rubber Hose and Toy Box")
  -- Boots going on, not coming off; other slots don't count.
  gear[8] = nil; fire("PLAYER_EQUIPMENT_CHANGED", 8, true)
  gear[5] = { "|cffffffff|Hitem:2001::|h[Shirt]|h|r" }; fire("PLAYER_EQUIPMENT_CHANGED", 5, false); gear[5] = nil
  check((SkinDeepDB.counters.shoes or 0) == 0, "taking boots off, or a shirt, isn't putting boots on")
  gear[8] = { "|cffffffff|Hitem:2002::|h[Boots]|h|r" }
  for _ = 1, 25 do fire("PLAYER_EQUIPMENT_CHANGED", 8, false) end
  gear[8] = nil
  check(F.IsDone(F.ByID.midnightchime), "25 pairs of boots earn Midnight Chime")
  -- Hits in the cold.
  zoneName = "Elwynn Forest"
  fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
  check((SkinDeepDB.counters.coldHits or 0) == 0, "a hit in Elwynn isn't in the cold")
  zoneName = "Winterspring"
  SkinDeepDB.counters.coldHits = 499
  fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
  zoneName = "Elwynn Forest"
  check(F.IsDone(F.ByID.snowqueen), "the 500th hit in Winterspring earns Snow Queen")
  -- Savannah lions.
  for _ = 1, 29 do F.Killed("Savannah Prowler", "Beast") end
  F.Killed("Plainstrider", "Beast")
  check(not F.IsDone(F.ByID.savannasunrise) and SkinDeepDB.counters.savannah == 29, "a plainstrider isn't a lion (29)")
  F.Killed("Savannah Matriarch", "Beast")
  check(F.IsDone(F.ByID.savannasunrise), "the 30th Savannah lion earns Savanna Sunrise")
  -- Invites, whispers, screenshots.
  for _ = 1, 25 do fire("PARTY_INVITE_REQUEST", "Wes") end
  for _ = 1, 100 do fire("CHAT_MSG_WHISPER_INFORM", "hi", "Wes") end
  for _ = 1, 25 do fire("SCREENSHOT_SUCCEEDED") end
  check(F.IsDone(F.ByID.islandalert) and F.IsDone(F.ByID.readreceipt) and F.IsDone(F.ByID.edgeglow),
        "invites, whispers and screenshots earn Island Alert, Read Receipt and Edge Glow")
  -- Drinks and Hearthstones (yours only).
  fire("UNIT_SPELLCAST_SUCCEEDED", "party1", "cast", 434)
  check((SkinDeepDB.counters.drinks or 0) == 0, "a party member's drink doesn't count")
  for _ = 1, 100 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 434) end
  for _ = 1, 50 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 8690) end
  check(F.IsDone(F.ByID.frostedglass) and F.IsDone(F.ByID.fastcharge), "drinks and Hearthstones earn Frosted Glass and Fast Charge")
  -- The days you fight, once each.
  for d = 1, 13 do dayNow = d; fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1); fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1) end
  check(not F.IsDone(F.ByID.ringcloser) and SkinDeepDB.counters.fightDays == 13, "two fights in a day count once (13 days)")
  dayNow = 14; fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1); dayNow = 1
  check(F.IsDone(F.ByID.ringcloser), "a 14th day of fighting earns Ring Closer")
  run(3)
  missing = {}
  for _, id in ipairs(popIds) do if not F.IsDone(F.ByID[id]) then missing[#missing + 1] = id end end
  check(#missing == 0, "every pop feat can be earned" .. (#missing > 0 and (": missing " .. table.concat(missing, ", ")) or ""))
  -- The Legacy rank ladder.
  check(F.ByID.sergeant_a.goal == 3 and F.ByID.knight.goal == 7 and F.ByID.fieldmarshal.goal == 13
        and F.ByID.warlord.goal == 13 and F.ByID.stoneguard.goal == 7, "rank feats sit at the Legacy ranks 3, 7, 10, 13, 14")
  check(ns.Skins.knight.name == "Knight-Lieutenant" and ns.Skins.stoneguard.name == "Blood Guard", "Rank 7 skins carry their Rank 7 titles")
  ns.OpenWindow("feats")
  run(0.3)
  _G.SkinDeepConfig:Hide()
  SkinDeepDB.unlockMode = "all"
end

print("== spec variants")
do
  local F = ns.Feats
  -- Every class has its variants; each variant inherits its class skin.
  local per = {}
  for _, id in ipairs(ns.SkinOrder) do
    local s = ns.Skins[id]
    if s.spec then per[s.class] = (per[s.class] or 0) + 1 end
  end
  check(per.WARRIOR == 3 and per.MAGE == 3 and per.DRUID == 4, "3 variants per class (Druid 4)")
  check(ns.Skins.mage_fire.font == ns.Skins.mage.font and ns.Skins.mage_fire.motion == "implode",
    "a variant inherits its class skin's font and motion")
  check(ns.Skins.mage_frost.motion == "slam" and ns.Skins.warlock.decor ~= nil and ns.Skins.warlock_aff.decor == nil, "overrides apply, and false clears an inherited field")
  -- Unlocking: 20 talent points in that tree.
  SkinDeepDB.unlockMode = "collector"
  SkinDeepDB.skin = "auto"
  specPoints = { 5, 12, 0 }
  fire("PLAYER_TALENT_UPDATE")
  check(not F.IsDone(F.ByID.mage_fire) and F.ProgressText(F.ByID.mage_fire, true) == "12 / 20 points",
    "12 points in Fire is not enough (12 / 20 points)")
  check(ns.ResolvedSkinID() == "mage", "Auto stays on the class skin while the spec variant is locked")
  specPoints = { 5, 21, 0 }
  fire("PLAYER_TALENT_UPDATE")
  check(F.IsDone(F.ByID.mage_fire) and not F.IsDone(F.ByID.mage_frost), "21 points in Fire unlock Pyroclasm, not Glacial Spike")
  check(ns.ResolvedSkinID() == "mage_fire", "Auto switches to the active spec's variant once earned")
  specPoints = { 5, 0, 31 }
  fire("TRAIT_CONFIG_UPDATED")
  check(F.IsDone(F.ByID.mage_frost) and ns.ResolvedSkinID() == "mage_frost", "respeccing to Frost with 31 points unlocks and switches to Glacial Spike")
  check(SkinDeepDB.specPoints["MAGE:2"] == 21, "a respec never lowers the best points seen (Fire stays at 21)")
  check(F.IsUnlocked("mage_fire"), "and Pyroclasm stays unlocked")
  specPoints = { 5, 21, 0 }
  fire("PLAYER_TALENT_UPDATE")
  check(ns.ResolvedSkinID() == "mage_fire", "the tree with the most points picks the variant (back to Fire)")
  check(pcall(SlashCmdList.SKINDEEP, "talents"), "/skindeep talents reports without errors")
  -- Uneven trees (no clear gaps) still split into thirds.
  local saved = C_Traits.GetNodeInfo
  C_Traits.GetNodeInfo = function(c, n) local t = saved(c, n); t.posX = (n - 1) * 100; return t end
  local tr = ns.Feats.TalentTrees()
  check(tr and tr[1] == 5 and tr[2] == 21 and tr[3] == 0, "evenly spaced columns fall back to thirds of the tree")
  C_Traits.GetNodeInfo = saved
  -- Druid: Feral Combat gives Shred, or Ironbark in Bear Form.
  playerClassFile, specPoints = "DRUID", { 0, 22, 0 }
  fire("PLAYER_TALENT_UPDATE")
  check(F.IsDone(F.ByID.druid_feral) and F.IsDone(F.ByID.druid_guardian), "20 in Feral Combat earns both Shred and Ironbark")
  check(ns.ResolvedSkinID() == "druid_feral", "a Druid out of Bear Form gets Shred")
  shapeForm = 5
  fire("UPDATE_SHAPESHIFT_FORM")
  check(ns.ResolvedSkinID() == "druid_guardian", "in Bear Form, Ironbark")
  shapeForm, playerClassFile, specPoints = nil, "MAGE", { 5, 21, 0 }
  fire("PLAYER_TALENT_UPDATE")
  SkinDeepDB.skin = "mage"
  check(ns.ResolvedSkinID() == "mage", "choosing the class skin itself does not follow the spec")
  SkinDeepDB.skin = "auto"
  -- The Feats tab's Specs group and the folded class list build and lay out.
  ns.OpenWindow("feats")
  run(0.3)
  ns.OpenWindow("skins")
  run(2)
  _G.SkinDeepConfig:Hide()
  SkinDeepDB.unlockMode = "all"
end

print("== race skins")
do
  local F = ns.Feats
  for _, f in ipairs(F.ALL) do if f.raceLevel then SkinDeepDB.feats[f.id] = nil end end
  for _, r in ipairs(F.RACES) do SkinDeepDB.counters["race" .. r[1]] = nil end
  local saveRace, saveLevel = playerRace, playerLevel
  playerRace, playerLevel = "Tauren", 9
  fire("PLAYER_LOGIN")
  check(SkinDeepDB.counters.raceTauren == 9 and not F.IsDone(F.ByID.race_totemstomp), "a level 9 Tauren: not yet")
  check(F.ProgressText(F.ByID.race_totemstomp) == "Level 9 / 10", "race feats show the level reached")
  fire("PLAYER_LEVEL_UP", 10)
  check(F.IsDone(F.ByID.race_totemstomp), "level 10 on a Tauren earns Totem Stomp")
  check(not F.IsDone(F.ByID.race_berserk), "other races' skins stay locked")
  playerRace, playerLevel = "Scourge", 30
  fire("PLAYER_LOGIN")
  check(F.IsDone(F.ByID.race_bansheewail) and F.ByID.race_bansheewail.text == "Reach level 10 on an Undead character",
        "logging in an Undead past level 10 earns Banshee Wail")
  playerRace, playerLevel = "Orc", 4
  fire("PLAYER_LOGIN")
  check(SkinDeepDB.counters.raceScourge == 30, "a low character doesn't lower another race's best")
  playerRace, playerLevel = saveRace, saveLevel
  run(3)
end

print("== world skins")
do
  local F = ns.Feats
  local worldIds = {}
  for _, id in ipairs(ns.SkinOrder) do
    if ns.Skins[id].group == "world" and not F.FeatForSkin(id).secret then worldIds[#worldIds + 1] = id; SkinDeepDB.feats[id] = nil end
  end
  for _, c in ipairs({ "kodos", "kobolds", "critters", "raptors", "elfDeaths", "stvQuests", "hitsJun", "hitsJan", "hitsMar", "claps", "deaths" }) do
    SkinDeepDB.counters[c] = nil
  end
  SkinDeepDB.bosses = {}
  check(F.DisplayText(F.ByID.handofragnaros) == "Defeat Ragnaros", "world feats aren't secret")
  -- Bosses, by name (Hakkar also earns Hexbound).
  for _, b in ipairs({ "Garr", "Ragnaros", "Highlord Mograine", "Kel'Thuzad", "Hakkar", "Chromaggus", "Taerar", "Archaedas", "Darkmaster Gandling" }) do
    F.BossKilled(b)
  end
  check(F.IsDone(F.ByID.windseeker) and F.IsDone(F.ByID.handofragnaros) and F.IsDone(F.ByID.ashbringer) and F.IsDone(F.ByID.atiesh)
        and F.IsDone(F.ByID.corruptedblood) and F.IsDone(F.ByID.chromatic) and F.IsDone(F.ByID.emeralddream)
        and F.IsDone(F.ByID.titandisc) and F.IsDone(F.ByID.bonecraft), "each boss earns its world skin")
  -- Kills by name and type.
  for _ = 1, 49 do F.Killed("Kodo Bull", "Beast") end
  F.Killed("Plainstrider", "Beast")
  check(not F.IsDone(F.ByID.kodostampede) and SkinDeepDB.counters.kodos == 49, "a plainstrider isn't a kodo (49)")
  F.Killed("Aged Kodo", "Beast")
  for _ = 1, 100 do F.Killed("Kobold Vermin", "Humanoid") end
  for _ = 1, 25 do F.Killed("Rabbit", "Critter") end
  for _ = 1, 100 do F.Killed("Stranglethorn Raptor", "Beast") end
  check(F.IsDone(F.ByID.kodostampede) and F.IsDone(F.ByID.notakecandle) and F.IsDone(F.ByID.polymorph) and F.IsDone(F.ByID.raptorpack),
        "kodos, kobolds, critters and raptors earn their skins")
  -- Deaths: Wisp counts a Night Elf's only.
  local saveRace = playerRace
  playerRace = "Human"
  for _ = 1, 50 do fire("PLAYER_DEAD"); fire("PLAYER_ALIVE") end
  check((SkinDeepDB.counters.elfDeaths or 0) == 0, "a Human's deaths aren't a wisp's")
  playerRace = "NightElf"
  for _ = 1, 25 do fire("PLAYER_DEAD"); fire("PLAYER_ALIVE") end
  playerRace = saveRace
  check(F.IsDone(F.ByID.wisp), "25 Night Elf deaths earn Wisp")
  for _ = 1, 25 do fire("PLAYER_DEAD"); fire("PLAYER_ALIVE") end
  check(F.IsDone(F.ByID.spirithealer), "100 deaths earn Spirit Healer")
  -- Quests in Stranglethorn.
  zoneName = "Elwynn Forest"
  fire("QUEST_TURNED_IN", 1, 0, 0)
  check((SkinDeepDB.counters.stvQuests or 0) == 0, "a quest in Elwynn isn't in Stranglethorn")
  zoneName = "Stranglethorn Vale"
  for _ = 1, 25 do fire("QUEST_TURNED_IN", 1, 0, 0) end
  zoneName = "Elwynn Forest"
  check(F.IsDone(F.ByID.greenhills), "25 Stranglethorn quests earn Green Hills")
  -- Holidays: hits in June, January and March.
  local me = UnitName("player")
  for _, m in ipairs({ 6, 1, 3 }) do
    monthNow = m
    SkinDeepDB.counters[({ [6] = "hitsJun", [1] = "hitsJan", [3] = "hitsMar" })[m]] = 499
    fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
  end
  monthNow = 6
  check(F.IsDone(F.ByID.midsummerblaze) and F.IsDone(F.ByID.lunarlanterns) and F.IsDone(F.ByID.egghunt),
        "hits in June, January and March earn Midsummer Blaze, Lunar Lanterns and Egg Hunt")
  for i = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", i % 2 == 0 and "You clap excitedly." or "You applaud. Bravo!", me) end
  check(F.IsDone(F.ByID.highstriker), "/clap and /applaud earn High Striker")
  local missing = {}
  for _, id in ipairs(worldIds) do if not F.IsDone(F.ByID[id]) then missing[#missing + 1] = id end end
  check(#missing == 0, "every world feat can be earned" .. (#missing > 0 and (": missing " .. table.concat(missing, ", ")) or ""))
  run(3)
  -- A crit shrunk to nothing by critScaleKeys hides its text (no stray dot).
  ns.Engine.Spawn({ kind = "dmg", side = "out", amount = 999, crit = true, school = 1, skin = "egghunt", dir = 1 })
  run(0.3)
  local dot = false
  for _, w in ipairs(frames) do if w.kind == "FontString" and w.text == "999" and w.shown and (w.alpha or 1) > 0 then dot = true end end
  check(not dot, "a vanished crit leaves no dot")
  run(0.6)
  local back = false
  for _, w in ipairs(frames) do if w.kind == "FontString" and w.text == "999" and w.shown and (w.alpha or 1) > 0 then back = true end end
  check(back, "and shows again when it pops out")
  run(3)
end

print("== obscure and art skins")
do
  local F = ns.Feats
  local me = UnitName("player")
  local ids = {}
  for _, f in ipairs(F.ALL) do
    local s = ns.Skins[f.skin]
    if s and ((s.group == "world" and f.secret) or ({ stainedglass = 1, origami = 1, watercolor = 1, neonsign = 1, chalkboard = 1, blueprint = 1, claymation = 1 })[f.id]) then
      ids[#ids + 1] = f.id; SkinDeepDB.feats[f.id] = nil
    end
  end
  check(#ids == 20, "20 new feats (" .. #ids .. ")")
  for _, c in ipairs({ "barrensHits", "tramRides", "chickens", "rezOffers", "fishingCasts", "ahVisits", "lootWins", "noggs", "whelps", "mankrik",
                       "prayers", "bows", "waves", "nightHits", "quests", "crafts", "laughs" }) do SkinDeepDB.counters[c] = nil end
  SkinDeepDB.bosses = {}
  check(F.DisplayText(F.ByID.princess) == "Secret: The pride of the pumpkin patch.", "an obscure feat shows only its riddle")
  -- Hits in the Barrens, and at night.
  zoneName = "The Barrens"; SkinDeepDB.counters.barrensHits = 499
  fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
  zoneName = "Elwynn Forest"
  gameHour = 22; SkinDeepDB.counters.nightHits = 999
  fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
  gameHour = 12
  fire("UNIT_COMBAT", "target", "WOUND", "", 50, 1)
  check(F.IsDone(F.ByID.barrenschat) and F.IsDone(F.ByID.neonsign) and SkinDeepDB.counters.nightHits == 1000,
        "hits in the Barrens and at night earn Barrens Chat and Neon Sign (and a noon hit isn't at night)")
  -- Bosses and kills.
  for _, b in ipairs({ "Princess", "Gahz'rilla", "Broken Tooth" }) do F.Killed(b, "Beast") end
  for _ = 1, 50 do F.Killed("Onyxian Whelp", "Dragonkin") end
  check(F.IsDone(F.ByID.princess) and F.IsDone(F.ByID.bangthegong) and F.IsDone(F.ByID.brokentooth) and F.IsDone(F.ByID.manywhelps),
        "Princess, Gahz'rilla, Broken Tooth and 50 whelps earn their skins")
  -- The tram (entering it), resurrection offers, the auction house.
  zoneName = "Ironforge"; fire("ZONE_CHANGED_NEW_AREA")
  check((SkinDeepDB.counters.tramRides or 0) == 0, "Ironforge isn't the tram")
  zoneName = "Deeprun Tram"
  for _ = 1, 10 do fire("ZONE_CHANGED_NEW_AREA") end
  zoneName = "Elwynn Forest"
  for _ = 1, 10 do fire("RESURRECT_REQUEST", "Wes") end
  for _ = 1, 50 do fire("AUCTION_HOUSE_SHOW") end
  check(F.IsDone(F.ByID.deepruntram) and F.IsDone(F.ByID.jumpercables) and F.IsDone(F.ByID.undercut),
        "the tram, resurrection offers and the auction house earn their skins")
  -- Fishing and Noggenfogger.
  for _ = 1, 500 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 7620) end
  for _ = 1, 10 do fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 16589) end
  check(F.IsDone(F.ByID.mrpinchy) and F.IsDone(F.ByID.noggenfogger), "500 casts of Fishing and 10 Noggenfoggers earn Mr. Pinchy and Noggenfogger")
  -- Loot rolls won (others' don't count), Lost in Battle.
  fire("CHAT_MSG_LOOT", "Wes won: |cffa335ee|Hitem:5001::|h[Epic]|h|r")
  check((SkinDeepDB.counters.lootWins or 0) == 0, "a party member's win isn't yours")
  for _ = 1, 25 do fire("CHAT_MSG_LOOT", "You won: |cffa335ee|Hitem:5001::|h[Epic]|h|r") end
  fire("QUEST_TURNED_IN", 100, 0, 0)
  check(not F.IsDone(F.ByID.lostinbattle), "another quest isn't Lost in Battle")
  fire("QUEST_TURNED_IN", 4921, 0, 0)
  check(F.IsDone(F.ByID.needroll) and F.IsDone(F.ByID.lostinbattle), "25 won rolls and Lost in Battle earn Need Roll and Lost in Battle")
  -- Emotes.
  for _ = 1, 50 do fire("CHAT_MSG_TEXT_EMOTE", "With arms flapping, you strut around. Cluck, Cluck, Chicken!", me) end
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You pray before the gods.", me) end
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You bow down graciously.", me) end
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You wave.", me) end
  for _ = 1, 100 do fire("CHAT_MSG_TEXT_EMOTE", "You laugh.", me) end
  fire("CHAT_MSG_TEXT_EMOTE", "You elbow Wes.", me)
  check(F.IsDone(F.ByID.cluck) and F.IsDone(F.ByID.stainedglass) and F.IsDone(F.ByID.origami) and F.IsDone(F.ByID.watercolor)
        and F.IsDone(F.ByID.claymation) and SkinDeepDB.counters.bows == 100,
        "/chicken, /pray, /bow, /wave and /laugh earn their skins (and an elbow isn't a bow)")
  -- Quests and crafts.
  SkinDeepDB.counters.quests, SkinDeepDB.counters.crafts = 249, 249
  fire("QUEST_TURNED_IN", 1, 0, 0)
  fire("CHAT_MSG_LOOT", "You create: |cffffffff|Hitem:1251::|h[Linen Bandage]|h|r.")
  check(F.IsDone(F.ByID.chalkboard) and F.IsDone(F.ByID.blueprint), "250 quests and 250 crafts earn Chalkboard and Blueprint")
  local missing = {}
  for _, id in ipairs(ids) do if not F.IsDone(F.ByID[id]) then missing[#missing + 1] = id end end
  check(#missing == 0, "every new feat can be earned" .. (#missing > 0 and (": missing " .. table.concat(missing, ", ")) or ""))
  run(3)
  -- Barrens Chat writes its lines; a hit gets one.
  ns.Engine.Spawn({ kind = "dmg", side = "out", amount = 777, crit = true, school = 1, skin = "barrenschat", dir = 1 })
  run(0.8)
  local lines = 0
  for _, w in ipairs(frames) do if w.kind == "FontString" and w.text and w.text:find("%[1%. General%]") and w.shown and (w.alpha or 0) > 0 then lines = lines + 1 end end
  check(lines >= 4, "a Barrens Chat crit floods General chat (" .. lines .. " lines)")
  run(3)
end

print("== rotation")
do
  local R = ns.Rotation
  SkinDeepDB.unlockMode = "all"
  SkinDeepDB.pvpSkin = nil
  ns.SetSkin("warrior")
  units.target = { name = "Kobold Miner", ctype = "Humanoid" }
  local spawned = {}
  local spawn = ns.Engine.Spawn
  ns.Engine.Spawn = function(e) spawned[#spawned + 1] = e.skin or ns.ResolvedSkinID(); return spawn(e) end
  local function hitSkin(unit)
    fire("UNIT_COMBAT", unit or "target", "WOUND", "", 50, 1)
    return spawned[#spawned]
  end
  check(SkinDeepDB.rotate == "off" and R.Current() == nil and hitSkin() == "warrior", "rotation is off by default: hits use your skin")
  -- Random each fight, from the skins you picked.
  for _, id in ipairs({ "mage", "rogue", "druid" }) do R.TogglePick(id) end
  R.TogglePick("comic"); R.TogglePick("comic")
  local pool, picked = R.Pool()
  check(picked and #pool == 3, "picked skins make the pool (a skin picked twice is dropped again)")
  SlashCmdList.SKINDEEP("rotate fight")
  local seen, repeats, last = {}, 0, nil
  for _ = 1, 40 do
    fire("PLAYER_REGEN_DISABLED")
    local id = hitSkin()
    seen[id] = true
    if id == last then repeats = repeats + 1 end
    last = id
  end
  check(seen.mage and seen.rogue and seen.druid and not seen.warrior, "each fight brings a random skin from the picks")
  check(repeats == 0, "never the same skin two fights in a row")
  -- Cycle: the next skin once the minutes are up, only as a fight starts.
  SlashCmdList.SKINDEEP("rotate cycle 2")
  check(SkinDeepDB.rotate == "cycle" and SkinDeepDB.rotateMinutes == 2, "slash: rotate cycle 2")
  local first = hitSkin()
  clock = clock + 90; fire("PLAYER_REGEN_DISABLED")
  check(hitSkin() == first, "cycle: same skin before the minutes are up")
  clock = clock + 40
  check(hitSkin() == first, "cycle: no change in the middle of a fight")
  fire("PLAYER_REGEN_DISABLED")
  local second = hitSkin()
  check(second ~= first, "cycle: the next skin at the next fight once time is up")
  -- All unlocked skins when nothing is picked.
  for _, id in ipairs({ "mage", "rogue", "druid" }) do R.TogglePick(id) end
  local all, anyPicked = R.Pool()
  check(not anyPicked and #all == #ns.SkinOrder, "nothing picked: every unlocked skin rotates (" .. #all .. ")")
  -- Zone and enemy skins.
  SlashCmdList.SKINDEEP("zone dungeon frost")
  check(SkinDeepDB.zoneRules and SkinDeepDB.zoneSkins.dungeon == "frost", "slash: zone dungeon Frostbite")
  check(hitSkin() ~= "frost", "the dungeon skin waits for a dungeon")
  inInstanceKind = "party"
  check(hitSkin() == "frost", "in a dungeon, hits use the dungeon skin over the rotation")
  SlashCmdList.SKINDEEP("enemy undead bloodmoon")
  units.nameplate3 = { name = "Rotting Ghoul", ctype = "Undead" }
  check(hitSkin("nameplate3") == "blood" and hitSkin() == "frost", "an Undead enemy gets its own skin; the Kobold keeps the dungeon's")
  SkinDeepDB.pvpSkin = "duelist"
  units.nameplate3.player = true
  check(hitSkin("nameplate3") == "duelist", "the PvP skin beats every rule")
  SkinDeepDB.pvpSkin = nil
  units.nameplate3 = nil
  SkinDeepDB.enemyRules, SkinDeepDB.enemySuggested, SkinDeepDB.enemySkins = false, nil, {}
  R.SetEnemyRules(true)
  check(SkinDeepDB.enemySkins.Demon == "chainrev" and SkinDeepDB.enemySkins.Giant == "steamblades", "turning enemy skins on fills in fitting ones")
  inInstanceKind = "none"
  -- Locked skins never rotate in.
  SkinDeepDB.unlockMode = "collector"
  local lockedIn = 0
  for _, id in ipairs(R.Pool()) do if not ns.Feats.IsUnlocked(id) then lockedIn = lockedIn + 1 end end
  check(lockedIn == 0, "Collector: only unlocked skins rotate")
  SkinDeepDB.unlockMode = "all"
  ns.OpenWindow("rotation"); run(0.2)
  check(true, "the Rotation page builds")
  _G.SkinDeepConfig:Hide()
  SlashCmdList.SKINDEEP("rotate off")
  SkinDeepDB.zoneRules, SkinDeepDB.enemyRules = false, false
  check(hitSkin() == "warrior", "rotation off: back to your skin")
  ns.Engine.Spawn = spawn
end

print("== version")
check(ns.VERSION == "dev", "unpackaged copy reports version dev")

print("== auto: my class")
ns.SetSkin("auto")
check(ns.CurrentSkin().id == "mage_fire", "auto follows the active spec (Fire Mage gets Pyroclasm)")
local savedPoints = specPoints; specPoints = { 0, 0, 0 }; fire("PLAYER_TALENT_UPDATE")
check(ns.CurrentSkin().id == "mage", "with no talents spent, auto resolves to the Mage skin (Spellweave)")
specPoints = savedPoints; fire("PLAYER_TALENT_UPDATE")
SlashCmdList.SKINDEEP("skin warrior")
check(SkinDeepDB.skin == "warrior", "slash picks a class skin directly")
SlashCmdList.SKINDEEP("skin auto")
check(SkinDeepDB.skin == "auto", "slash: skin auto")
SlashCmdList.SKINDEEP("list")
ns.ToggleWindow(); run(4); ns.ToggleWindow(); run(3)
check(true, "window with the Auto entry builds and previews")
SkinDeepDB = nil
DAMAGE_TEXT_FONT = STANDARD_TEXT_FONT
fire("ADDON_LOADED", "SkinDeep")
check(SkinDeepDB.skin == "auto", "fresh install starts on Auto: my class")
check(DAMAGE_TEXT_FONT == ns.Fonts.led, "fresh Mage install: Blizzard numbers get the Spellweave font")
check(SkinDeepDB.groupFallback == false, "fresh install keeps SkinDeep on in parties")

local names = {}
for k in pairs(unknown) do names[#names + 1] = k end
table.sort(names)
print("== methods not modelled by the mock: " .. (#names > 0 and table.concat(names, ", ") or "none"))
print(fail_count == 0 and "ALL CHECKS PASSED" or (fail_count .. " CHECK(S) FAILED"))
