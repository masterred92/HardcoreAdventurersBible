-- Ruleset.lua: Auto / Standard Hardcore / Self-Found.
-- Auto asks C_PlayerInfo.IsUnitSelfFound (1.60.2). Without it, Auto reads the Self-Found Adventurer
-- buff (431567) outside combat. When neither can answer, Auto uses your last manual choice.
local _, ns = ...
local C, Core = ns.Compat, ns.Core
local R = {}
ns.Ruleset = R

R.MODES = { "auto", "standard", "selffound" }
R.LABELS = { auto = "Auto", standard = "Standard", selffound = "Self-Found" }

local listeners = {}
local lastAura -- last successful out-of-combat aura reading (true/false)

function R.OnChange(fn)
  listeners[#listeners + 1] = fn
end

local function notify()
  for _, fn in ipairs(listeners) do fn() end
end

function R.Mode()
  return Core.DB().rulesetMode
end

-- Returns isSelfFound (boolean), how it was decided ("api", "aura", "manual", "choice").
function R.Detect()
  local db = Core.DB()
  if db.rulesetMode == "standard" then return false, "choice" end
  if db.rulesetMode == "selffound" then return true, "choice" end
  local api = C.SelfFoundFromAPI()
  if api ~= nil then return api, "api" end
  local aura = C.SelfFoundFromAura()
  if aura ~= nil then
    lastAura = aura
    return aura, "aura"
  end
  if lastAura ~= nil then return lastAura, "aura" end
  return db.manualRuleset == "selffound", "manual"
end

function R.IsSelfFound()
  local sf = R.Detect()
  return sf
end

-- Effective ruleset name: "selffound" or "standard".
function R.Effective()
  return R.IsSelfFound() and "selffound" or "standard"
end

function R.StatusText()
  local sf, how = R.Detect()
  local name = sf and "Self-Found" or "Standard Hardcore"
  if R.Mode() ~= "auto" then return name end
  if how == "manual" then return name .. " (Auto: not detected, using your last choice)" end
  return name .. " (Auto)"
end

local ALIAS = {
  auto = "auto",
  standard = "standard", hc = "standard", hardcore = "standard", ["standard hc"] = "standard",
  selffound = "selffound", ["self-found"] = "selffound", ["self found"] = "selffound", sf = "selffound",
}

function R.Normalize(word)
  if type(word) ~= "string" then return nil end
  return ALIAS[word:lower():match("^%s*(.-)%s*$")]
end

-- Sets the mode. A manual choice is remembered as the Auto fallback.
function R.SetMode(mode)
  mode = R.Normalize(mode)
  if not mode then return false end
  local db = Core.DB()
  db.rulesetMode = mode
  if mode ~= "auto" then db.manualRuleset = mode end
  notify()
  return true
end

-- Called when auras change or combat ends, so Auto can re-read the buff.
function R.Refresh()
  notify()
end

function R.ResetDetectionCache()
  lastAura = nil
end
