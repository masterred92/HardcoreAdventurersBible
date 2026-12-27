-- Core.lua: saved settings, chat output (only when you type a command), and combat-safe frame helpers.
local ADDON, ns = ...
ns.ADDON = ADDON
local C = ns.Compat
local Core = {}
ns.Core = Core

Core.VERSION = "1.0.0"

Core.DEFAULTS = {
  rulesetMode = "auto",       -- auto | standard | selffound
  manualRuleset = "standard", -- used by Auto when Self-Found cannot be detected
  dangersOn = true,           -- zone danger briefings
  pinsOn = true,              -- world map treasure pins
  gearMyLevel = true,
  gearArmor = "auto",         -- auto | all | cloth | leather | mail | plate
  dangerThisZone = false,
  treasureMyLevel = true,
}

local db

local function copyDefaults(t)
  for k, v in pairs(Core.DEFAULTS) do
    if t[k] == nil then t[k] = v end
  end
end

function Core.InitDB()
  if type(HardcoreAdventurersBibleDB) ~= "table" then HardcoreAdventurersBibleDB = {} end
  db = HardcoreAdventurersBibleDB
  copyDefaults(db)
  if db.rulesetMode ~= "auto" and db.rulesetMode ~= "standard" and db.rulesetMode ~= "selffound" then db.rulesetMode = "auto" end
  if db.manualRuleset ~= "standard" and db.manualRuleset ~= "selffound" then db.manualRuleset = "standard" end
  db.mutedZones = type(db.mutedZones) == "table" and db.mutedZones or {}
  db.legacy = type(db.legacy) == "table" and db.legacy or {}
  db.pos = type(db.pos) == "table" and db.pos or nil
  return db
end

function Core.DB()
  return db or Core.InitDB()
end

-- Prints only in response to a slash command. Nothing is printed on login.
function Core.Print(msg)
  if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
    DEFAULT_CHAT_FRAME:AddMessage("|cffE3B857Hardcore Adventurer's Bible|r: " .. tostring(msg))
  elseif print then
    print("Hardcore Adventurer's Bible: " .. tostring(msg))
  end
end

-- Combat-safe frame helpers ---------------------------------------------------------------
-- Protected-safe calls on our own frames (Show/Hide/SetPoint/size) are deferred while the
-- lockdown is active and replayed on PLAYER_REGEN_ENABLED.
local deferred = {}

function Core.Defer(key, fn)
  deferred[key] = fn
end

function Core.IsDeferred(key)
  return deferred[key] ~= nil
end

function Core.RunDeferred()
  if C.InLockdown() then return end
  local todo = deferred
  deferred = {}
  for _, fn in pairs(todo) do
    local ok, err = pcall(fn)
    if not ok and geterrorhandler then geterrorhandler()(err) end
  end
end

function Core.DeferredCount()
  local n = 0
  for _ in pairs(deferred) do n = n + 1 end
  return n
end

-- Runs fn now, or later (after combat) when locked down. Returns true when it ran now.
function Core.SafeLayout(key, fn)
  if C.InLockdown() then
    Core.Defer(key, fn)
    return false
  end
  fn()
  return true
end

-- Makes a frame movable by its title area, and stops any drag the moment combat starts.
local draggables = {}

function Core.MakeDraggable(frame, handle, onStop)
  handle = handle or frame
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)
  handle:EnableMouse(true)
  handle:RegisterForDrag("LeftButton")
  handle:SetScript("OnDragStart", function()
    if C.InLockdown() then return end
    frame.habMoving = true
    frame:StartMoving()
  end)
  handle:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    frame.habMoving = false
    if onStop then onStop(frame) end
  end)
  draggables[#draggables + 1] = frame
end

function Core.StopDrags()
  for _, frame in ipairs(draggables) do
    if frame.habMoving then
      frame:StopMovingOrSizing()
      frame.habMoving = false
    end
  end
end

-- Saves a frame position; GetPoint can return nil, so every value is checked.
function Core.SavePosition(frame)
  if not frame.GetPoint then return false end
  local point, _, relPoint, x, y = frame:GetPoint(1)
  point, relPoint = C.Safe(point), C.Safe(relPoint)
  x, y = C.SafeNumber(x), C.SafeNumber(y)
  if type(point) ~= "string" or x == nil or y == nil then return false end
  if type(relPoint) ~= "string" then relPoint = point end
  Core.DB().pos = { point = point, relPoint = relPoint, x = x, y = y }
  return true
end

function Core.RestorePosition(frame, defaultPoint, dx, dy)
  local p = Core.DB().pos
  frame:ClearAllPoints()
  if p and type(p.point) == "string" and type(p.x) == "number" and type(p.y) == "number" then
    frame:SetPoint(p.point, UIParent, type(p.relPoint) == "string" and p.relPoint or p.point, p.x, p.y)
  else
    frame:SetPoint(defaultPoint or "CENTER", UIParent, defaultPoint or "CENTER", dx or 0, dy or 0)
  end
end
