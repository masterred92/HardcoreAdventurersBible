-- Hardcore Adventurer's Bible: ruleset, gear, dangers, treasure, legacy, combat safety, slash commands.
package.path = "./tests/?.lua;" .. package.path
local M = require("mock_wow")
M.install()

local ns = M.loadAddon(".", "HardcoreAdventurersBible")
M.fire("PLAYER_LOGIN")
local C, Core, R, W, B, G, DZ, TD, LD, Tr = ns.Compat, ns.Core, ns.Ruleset, ns.Window, ns.Banner, ns.SafeGear,
  ns.DangerZones, ns.TreasureData, ns.LegacyData, ns.Treasure

-- Quiet login
M.check(#M.prints == 0, "quiet login: nothing printed")
local db = HardcoreAdventurersBibleDB
M.check(type(db) == "table" and db.rulesetMode == "auto", "saved variables initialised, Auto by default")
M.check(not W.IsShown(), "window closed on login")

-- Ruleset: Auto without detection falls back to manual choice (standard)
local sf, how = R.Detect()
M.check(sf == false and how == "manual", "auto falls back to manual choice when nothing can detect")
R.SetMode("selffound")
M.check(db.manualRuleset == "selffound" and R.IsSelfFound(), "manual Self-Found applies")
R.SetMode("auto")
M.check(R.IsSelfFound() == true, "auto falls back to last manual choice (Self-Found)")
R.SetMode("standard")
R.SetMode("auto")
M.check(R.IsSelfFound() == false, "auto falls back to last manual choice (Standard)")

-- Aura fallback out of combat, skipped in combat
local auraCalls = 0
C_UnitAuras = { GetPlayerAuraBySpellID = function(id) auraCalls = auraCalls + 1; M.check(id == 431567, "aura lookup uses 431567"); return M.aura end }
M.aura = { spellId = 431567 }
R.ResetDetectionCache()
sf, how = R.Detect()
M.check(sf == true and how == "aura", "auto reads Self-Found buff out of combat")
M.lockdown = true
M.aura = nil
local before = auraCalls
sf, how = R.Detect()
M.check(auraCalls == before and sf == true and how == "aura", "in combat aura read skipped, last reading kept")
M.lockdown = false
sf = R.Detect()
M.check(sf == false, "buff gone out of combat means Standard")

-- Secret aura treated as unknown
local secretAura = {}
M.secret[secretAura] = true
R.ResetDetectionCache()
C_UnitAuras.GetPlayerAuraBySpellID = function() return secretAura end
sf, how = R.Detect()
M.check(how == "manual", "secret aura value treated as unknown")

-- 1.60.2 API wins
C_PlayerInfo = { IsUnitSelfFound = function(u) return u == "player" and M.apiSF end }
M.apiSF = true
sf, how = R.Detect()
M.check(sf == true and how == "api", "auto uses C_PlayerInfo.IsUnitSelfFound")
M.apiSF = false
M.check(R.IsSelfFound() == false, "api false means Standard")
R.SetMode("selffound")
M.check(R.IsSelfFound() == true, "manual choice overrides detection")
R.SetMode("auto")

-- Gear filtering
local all = G.List({})
local sfList = G.List({ selfFound = true })
local ahAll, ahSF = 0, 0
for _, it in ipairs(all) do if it.source == "ah" then ahAll = ahAll + 1 end end
for _, it in ipairs(sfList) do if it.source == "ah" then ahSF = ahSF + 1 end end
M.check(ahAll > 0, "standard list has AH / Trade entries")
M.check(ahSF == 0 and #sfList == #all - ahAll, "Self-Found hides AH / Trade entries")
local sources = {}
for _, it in ipairs(all) do sources[it.source] = true end
for _, s in ipairs({ "vendor", "quest", "craft", "crate", "dungeon", "ah" }) do M.check(sources[s], "source used: " .. s) end
local bands = {}
for _, it in ipairs(all) do bands[it.band] = true end
for _, b in ipairs(G.BANDS) do M.check(bands[b.key], "band has entries: " .. b.key) end
M.check(G.BandFor(26) == "26-35" and G.BandFor(60) == "56-60" and G.BandFor(1) == "1-15", "level bands")
M.check(G.ArmorFor("PRIEST", 20) == "cloth" and G.ArmorFor("WARRIOR", 20) == "mail" and G.ArmorFor("WARRIOR", 45) == "plate", "armor by class and level")
local cloth = G.List({ armor = "cloth" })
local badArmor = false
for _, it in ipairs(cloth) do if it.armor ~= "cloth" and it.armor ~= "any" then badArmor = true end end
M.check(#cloth > 0 and not badArmor, "armor filter keeps own armor and shared supplies")
local names = {}
for _, it in ipairs(all) do names[it.name] = true end
M.check(names["Target Dummy"] and names["Swiftness Potion"] and names["Limited Invulnerability Potion"] and names["Light of Elune"], "survival supplies included")
M.check(G.LOCKOUT_NOTE:find("24%-hour lockout") ~= nil, "24h lockout reminder")

-- Danger data
M.check(#DZ.ZONES >= 25, "danger zones curated")
local ids = {}
for _, z in ipairs(DZ.ZONES) do
  M.check(type(z.map) == "number" and z.summary and z.tip, "zone fields " .. tostring(z.name))
  ids[z.map] = true
  for _, s in ipairs(z.spots or {}) do
    M.check(s.x >= 0 and s.x <= 100 and s.y >= 0 and s.y <= 100, "spot coords in range " .. s.name)
  end
end
M.check(DZ.ByName("Duskwood") and DZ.ByName("Un'Goro Crater") and DZ.ByMap(1441), "key danger zones present")

-- Banner once per zone, mute, instance skip
M.mapID, M.zone, M.instance = 1431, "Duskwood", false
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(B.IsShown(), "banner shows on entering a danger zone")
B.Dismiss()
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(not B.IsShown(), "banner shows once per zone")
M.mapID, M.zone = 1429, "Elwynn Forest"
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(B.IsShown(), "banner shows for a new zone")
B.MuteCurrent()
M.check(db.mutedZones[1429] == true and not B.IsShown(), "mute zone stores mute and hides banner")
B.ResetSeen()
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(not B.IsShown(), "muted zone stays quiet")
M.mapID, M.zone, M.instance = 1441, "Thousand Needles", true
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(not B.IsShown(), "no banner inside instances")
M.instance = false
db.dangersOn = false
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(not B.IsShown(), "briefings can be turned off")
db.dangersOn = true
M.lockdown = true
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(B.IsShown(), "banner is combat-safe and can show in combat")
M.lockdown = false
B.Dismiss()
M.mapID, M.zone = 1453, "Stormwind City"
M.fire("ZONE_CHANGED_NEW_AREA")
M.check(not B.IsShown(), "no banner for zones without a briefing")

-- Treasure
M.check(#TD.ROUTES == 14, "14 curated treasure routes")
for _, r in ipairs(TD.ROUTES) do
  M.check(#r.stops >= 1 and (r.chest == "Battered Chest" or r.chest == "Solid Chest"), "route " .. r.zone)
  for _, s in ipairs(r.stops) do M.check(s.x > 0 and s.x < 100 and s.y > 0 and s.y < 100, "stop in range " .. r.zone) end
end
M.check(TD.REFERENCE_NOTE:find("Classic reference") ~= nil, "treasure labelled Classic reference")
local r0 = TD.ROUTES[1]
local ok = C.SetWaypoint(r0.map, r0.stops[1].x, r0.stops[1].y)
M.check(ok and M.waypoint and M.waypoint.uiMapID == r0.map and math.abs(M.waypoint.x - r0.stops[1].x / 100) < 1e-9, "waypoint uses C_Map.SetUserWaypoint")
M.noWaypoint = r0.map
M.check(C.SetWaypoint(r0.map, 10, 10) == false, "waypoint refused when map disallows it")
M.noWaypoint = nil

-- World map pins (guarded when the map is missing)
M.check(Tr.Init() == false, "pin provider skipped when WorldMapFrame is missing")
local canvasFrame = CreateFrame("Frame")
canvasFrame:SetSize(1000, 666)
local added
WorldMapFrame = { GetCanvas = function() return canvasFrame end, AddDataProvider = function(_, p) added = p end }
CreateFromMixins = function(m) local o = {}; for k, v in pairs(m) do o[k] = v end; return o end
MapCanvasDataProviderMixin = {}
M.check(Tr.Init() == true and added ~= nil, "pin provider added to world map")
added.GetMap = function() return { GetMapID = function() return 1429 end } end
added:RefreshAllData()
M.check(Tr.PinCount() == #TD.ByMap(1429)[1].stops, "pins drawn for the shown zone")
db.pinsOn = false
added:RefreshAllData()
M.check(Tr.PinCount() == 0, "pins hidden when turned off")
db.pinsOn = true

-- Legacy
M.check(#LD.CHALLENGES == 12, "12 Hardcore Legacy challenges")
local byId = {}
for _, ch in ipairs(LD.CHALLENGES) do byId[ch.id] = ch end
M.check(LD.Status(byId.taste, 9, false, false) == "open", "level milestone open below level")
M.check(LD.Status(byId.taste, 10, false, false) == "reached", "level milestone reached at level")
M.check(LD.Status(byId.taste, 10, true, false) == "done", "checkmark marks done")
M.check(LD.Status(byId.rely, 35, false, false) == "locked", "Self-Found challenge locked outside Self-Found")
M.check(LD.Status(byId.rely, 30, false, true) == "reached", "Self-Found challenge reached in Self-Found")
M.check(LD.Status(byId.bangalash, 36, false, false) == "open", "elite open early")
M.check(LD.Status(byId.bangalash, 37, false, false) == "warning", "warning within 3 levels of cap (<40)")
local st, left = LD.Status(byId.bangalash, 39, false, false)
M.check(st == "warning" and left == 1, "warning shows levels left")
M.check(LD.Status(byId.bangalash, 40, false, false) == "missed", "missed at the cap")
M.check(LD.Status(byId.bangalash, 45, true, false) == "done", "checked elite never missed")
M.check(byId.kilgar.cap == 46 and byId.myzrael.cap == 48 and byId.maltorius.cap == 48 and byId.frostwyrm.cap == 58, "elite caps")
M.check(byId.frostwyrm.windowMin == 56 and byId.maltorius.windowMin == 45 and byId.kilgar.windowMin == 38 and byId.myzrael.windowMin == 30 and byId.bangalash.windowMin == 28, "elite windows")
C_LegacySystem = { GetCurrentLegacyPoints = function() return 4 end }
M.check(C.LegacyPoints() == 4, "reads C_LegacySystem.GetCurrentLegacyPoints")

-- Window, tabs, slash commands
M.slash("/hab")
M.check(W.IsShown(), "/hab opens window")
local special = false
for _, n in ipairs(UISpecialFrames) do if n == "HardcoreAdventurersBibleFrame" then special = true end end
M.check(special, "Escape closes the window (UISpecialFrames)")
M.slash("/hab")
M.check(not W.IsShown(), "/hab closes window")
for _, t in ipairs({ "setup", "gear", "dangers", "treasure", "legacy" }) do
  M.slash("/hab", t)
  M.check(W.IsShown() and W.CurrentTab() == t, "/hab " .. t .. " opens tab")
end
M.check(db.lastTab == "legacy", "last tab saved")
M.slash("/hab", "ruleset selffound")
M.check(db.rulesetMode == "selffound", "/hab ruleset selffound")
M.slash("/hab", "ruleset standard")
M.check(db.rulesetMode == "standard", "/hab ruleset standard")
M.slash("/hab", "ruleset auto")
M.check(db.rulesetMode == "auto", "/hab ruleset auto")
M.slash("/hab", "ruleset nope")
M.check(M.printed("unknown ruleset"), "unknown ruleset reported")

-- Header ruleset pills and checkmark buttons
local f = W.Frame()
local sfPill = M.findByText(f, "Self-Found")[1]
M.check(sfPill ~= nil, "header has Self-Found pill")
sfPill:Click()
M.check(db.rulesetMode == "selffound", "header pill switches ruleset")
M.slash("/hab", "legacy")
local done = M.findByText(f, "Done")
M.check(#done >= 12, "legacy rows have Done buttons")
local checks = W.LegacyChecks()
done[1]:Click()
local n = 0
for _ in pairs(checks) do n = n + 1 end
M.check(n == 1, "Done button stores a checkmark for this character")
M.slash("/hab", "gear")
M.slash("/hab", "dangers")
M.slash("/hab", "treasure")
M.slash("/hab", "setup")

-- Combat safety
M.slash("/hab")
M.check(not W.IsShown(), "closed before combat test")
M.lockdown = true
M.slash("/hab")
M.check(not W.IsShown() and Core.IsDeferred("window"), "open in combat is deferred")
M.lockdown = false
M.fire("PLAYER_REGEN_ENABLED")
M.check(W.IsShown(), "deferred open runs after combat")
M.lockdown = false

-- Drag stops on combat start
local header = f.header
header.scripts.OnDragStart()
M.check(f.moving == true, "drag starts out of combat")
M.lockdown = true
M.fire("PLAYER_REGEN_DISABLED")
M.check(f.moving == false, "drag stops when combat starts")
header.scripts.OnDragStart()
M.check(f.moving ~= true, "drag cannot start in combat")
M.lockdown = false

-- Position save nil-guards GetPoint
local savedGetPoint = f.GetPoint
f.GetPoint = function() return nil end
M.check(Core.SavePosition(f) == false, "nil GetPoint does not save")
f.GetPoint = savedGetPoint
f:ClearAllPoints()
f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 30, -40)
M.check(Core.SavePosition(f) == true and db.pos.x == 30 and db.pos.point == "TOPLEFT", "position saved")
M.slash("/hab", "reset")
M.check(db.pos == nil, "/hab reset clears position")

-- No edit boxes anywhere
local function hasEdit(root)
  for _, ch in ipairs(root.children or {}) do
    if ch.kind == "EditBox" or hasEdit(ch) then return true end
  end
  return false
end
M.check(not hasEdit(UIParent), "no edit boxes (no keyboard focus steal)")

-- No always-on OnUpdate
local function hasUpdate(root)
  for _, ch in ipairs(root.children or {}) do
    if ch.scripts.OnUpdate or hasUpdate(ch) then return true end
  end
  return false
end
M.check(not hasUpdate(UIParent), "no OnUpdate polling")

M.done("test_hab")
