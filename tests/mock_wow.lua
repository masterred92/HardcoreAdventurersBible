-- Minimal mock of the WoW: Forever client for offline tests. Not Blizzard code; just enough surface.
local M = {}
M.now, M.clock, M.lockdown = 1790000000, 1000, false
M.frames, M.prints, M.sounds, M.timers = {}, {}, {}, {}
M.secret = {}
M.level, M.class, M.zone, M.mapID, M.instance = 12, "PRIEST", "Westfall", 1436, false
M.guid = "Player-1-0001"

local METHODS = {}

local function region(kind, parent, name)
  local o = { kind = kind, parent = parent, name = name, scripts = {}, events = {}, points = {}, shown = true,
    width = 0, height = 0, children = {}, mouse = false }
  if parent and parent.children then parent.children[#parent.children + 1] = o end
  return setmetatable(o, { __index = function(t, k)
    local m = METHODS[k]
    if m then return m end
    return function() end
  end })
end
M.region = region

function METHODS.SetScript(t, s, fn) t.scripts[s] = fn end
function METHODS.GetScript(t, s) return t.scripts[s] end
function METHODS.HookScript(t, s, fn)
  local old = t.scripts[s]
  t.scripts[s] = function(...) if old then old(...) end fn(...) end
end
function METHODS.RegisterEvent(t, e) t.events[e] = true end
function METHODS.UnregisterEvent(t, e) t.events[e] = nil end
function METHODS.Show(t) t.shown = true end
function METHODS.Hide(t) t.shown = false end
function METHODS.SetShown(t, v) t.shown = v and true or false end
function METHODS.IsShown(t) return t.shown end
function METHODS.IsVisible(t) return t.shown and (not t.parent or not t.parent.IsVisible or t.parent:IsVisible()) end
function METHODS.SetText(t, v) t.text = v end
function METHODS.GetText(t) return t.text end
function METHODS.GetStringWidth(t) return #(tostring(t.text or "")) * 6 end
function METHODS.SetSize(t, w, h) t.width, t.height = w, h end
function METHODS.SetWidth(t, w) t.width = w end
function METHODS.SetHeight(t, h) t.height = h end
function METHODS.GetWidth(t) return t.width end
function METHODS.GetHeight(t) return t.height end
function METHODS.SetPoint(t, ...) t.points[#t.points + 1] = { ... } end
function METHODS.ClearAllPoints(t) t.points = {} end
function METHODS.GetPoint(t, i)
  local p = t.points[i or 1]
  if not p then return nil end
  return p[1], p[2], p[3], p[4], p[5]
end
function METHODS.GetNumPoints(t) return #t.points end
function METHODS.CreateFontString(t) return region("FontString", t) end
function METHODS.CreateTexture(t) return region("Texture", t) end
function METHODS.SetColorTexture(t, r, g, b, a) t.color = { r, g, b, a } end
function METHODS.SetAllPoints(t, rel) t.allPoints = rel or t.parent end
function METHODS.GetName(t) return t.name end
function METHODS.GetParent(t) return t.parent end
function METHODS.SetParent(t, p) t.parent = p end
function METHODS.EnableMouse(t, v) t.mouse = v ~= false end
function METHODS.IsMouseEnabled(t) return t.mouse end
function METHODS.GetFrameLevel(t) return t.level or 1 end
function METHODS.SetFrameLevel(t, l) t.level = l end
function METHODS.StartMoving(t) t.moving = true; M.movingStarts = (M.movingStarts or 0) + 1 end
function METHODS.StopMovingOrSizing(t) if t.moving then M.movingStops = (M.movingStops or 0) + 1 end t.moving = false end
function METHODS.SetScrollChild(t, c) t.child = c end
function METHODS.GetVerticalScroll(t) return t.vscroll or 0 end
function METHODS.SetVerticalScroll(t, v) t.vscroll = v end
function METHODS.GetVerticalScrollRange(t)
  if not t.child then return 0 end
  return math.max(0, (t.child.height or 0) - (t.height or 0))
end
function METHODS.Click(t, button)
  if t.scripts.OnClick then t.scripts.OnClick(t, button or "LeftButton") end
end

-- Finds descendant regions whose label or text equals s (for clicking buttons in tests).
function M.findByText(root, s, out)
  out = out or {}
  for _, ch in ipairs(root.children or {}) do
    local label = type(ch.label) == "table" and ch.label.text or ch.text
    if label == s then out[#out + 1] = ch end
    M.findByText(ch, s, out)
  end
  return out
end

function M.install(env)
  env = env or _G
  M.frames, M.prints, M.sounds, M.timers = {}, {}, {}, {}
  env.issecretvalue = function(v) return v ~= nil and M.secret[v] == true end
  env.time = function() return M.now end
  env.GetTime = function() return M.clock end
  env.GetBuildInfo = function() return "1.60.1", "71619", "Dec 2026", 16001 end
  env.GetLocale = function() return "enUS" end
  env.GetRealmName = function() return "TestRealm" end
  env.UnitName = function(u) if u == "player" then return "Tester" end end
  env.UnitGUID = function(u) if u == "player" then return M.guid end end
  env.UnitLevel = function() return M.level end
  env.UnitClass = function() return M.class, M.class end
  env.UnitFactionGroup = function() return "Alliance" end
  env.InCombatLockdown = function() return M.lockdown end
  env.UnitAffectingCombat = function() return M.lockdown end
  env.IsInInstance = function() return M.instance, M.instance and "party" or "none" end
  env.GetRealZoneText = function() return M.zone end
  env.C_Map = {
    GetBestMapForUnit = function() return M.mapID end,
    CanSetUserWaypointOnMap = function(id) return M.noWaypoint ~= id end,
    SetUserWaypoint = function(p) M.waypoint = p; return true end,
  }
  env.UiMapPoint = { CreateFromCoordinates = function(map, x, y) return { uiMapID = map, x = x, y = y } end }
  env.PlaySound = function(id) M.sounds[#M.sounds + 1] = id end
  env.SOUNDKIT = { IG_MAINMENU_OPTION_CHECKBOX_ON = 856 }
  env.UIParent = region("Frame", nil, "UIParent")
  env.UISpecialFrames = {}
  env.SlashCmdList = {}
  env.CreateFrame = function(kind, name, parent)
    local f = region(kind, parent or env.UIParent, name)
    M.frames[#M.frames + 1] = f
    if name then env[name] = f end
    return f
  end
  env.print = function(...) local t = {}; for i = 1, select("#", ...) do t[i] = tostring(select(i, ...)) end
    M.prints[#M.prints + 1] = table.concat(t, " ") end
  env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) M.prints[#M.prints + 1] = msg end }
  env.C_Timer = { After = function(d, fn) M.timers[#M.timers + 1] = fn end }
  -- Any use of the removed navigation API fails the test run.
  env.C_Navigation = setmetatable({}, { __index = function(_, k) error("C_Navigation." .. tostring(k) .. " used") end })
end

function M.loadAddon(dir, name)
  local ns = {}
  for line in io.lines(dir .. "/" .. name .. ".toc") do
    line = line:gsub("\r", "")
    if line:match("%.lua%s*$") then
      local path = line:gsub("\\", "/")
      assert(loadfile(dir .. "/" .. path))(name, ns)
    end
  end
  M.fire("ADDON_LOADED", name)
  return ns
end

function M.fire(event, ...)
  for _, f in ipairs(M.frames) do
    if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
  end
end

function M.slash(cmd, msg)
  for k, fn in pairs(SlashCmdList) do
    for i = 1, 5 do if _G["SLASH_" .. k .. i] == cmd then return fn(msg or "") end end
  end
  error("no slash command " .. cmd)
end

function M.printed(s) for _, p in ipairs(M.prints) do if p:find(s, 1, true) then return true end end return false end

M.fails, M.passes = 0, 0
function M.check(cond, label)
  if cond then M.passes = M.passes + 1 else M.fails = M.fails + 1; io.write("FAIL: ", label, "\n") end
end
function M.done(name)
  io.write(("%s: %d passed, %d failed\n"):format(name, M.passes, M.fails))
  os.exit(M.fails == 0 and 0 or 1)
end
return M
