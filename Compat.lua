-- Compat.lua: every WoW client call goes through here. Each call is feature-tested first, and any
-- secret value is treated as unknown (nil) instead of being compared, used in maths or formatted.
local _, ns = ...
local C = {}
ns.Compat = C

local isSecretFn = issecretvalue
function C.IsSecret(v)
  return isSecretFn ~= nil and v ~= nil and isSecretFn(v) == true
end

-- Returns v, or nil when v is a secret value.
function C.Safe(v)
  if C.IsSecret(v) then return nil end
  return v
end

function C.SafeNumber(v)
  v = C.Safe(v)
  if type(v) == "number" then return v end
  return nil
end

function C.SafeString(v)
  v = C.Safe(v)
  if type(v) == "string" then return v end
  return nil
end

-- True while protected actions are locked (combat lockdown).
function C.InLockdown()
  if InCombatLockdown then return C.Safe(InCombatLockdown()) == true end
  if UnitAffectingCombat then return C.Safe(UnitAffectingCombat("player")) == true end
  return false
end

function C.PlayerLevel()
  if UnitLevel then return C.SafeNumber(UnitLevel("player")) or 0 end
  return 0
end

-- "MAGE", "PRIEST", ... or nil.
function C.PlayerClass()
  if not UnitClass then return nil end
  local _, class = UnitClass("player")
  return C.SafeString(class)
end

function C.ZoneName()
  if GetRealZoneText then return C.SafeString(GetRealZoneText()) end
  return nil
end

function C.InInstance()
  if not IsInInstance then return false end
  local inside = IsInInstance()
  return C.Safe(inside) == true
end

-- Current uiMapID of the player, or nil (can be unavailable inside instances).
function C.PlayerMapID()
  if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
  local ok, id = pcall(C_Map.GetBestMapForUnit, "player")
  if not ok then return nil end
  return C.SafeNumber(id)
end

-- Per-character key for saved checkmarks.
function C.CharacterKey()
  if UnitGUID then
    local guid = C.SafeString(UnitGUID("player"))
    if guid then return guid end
  end
  local name = UnitName and C.SafeString(UnitName("player")) or "player"
  local realm = GetRealmName and C.SafeString(GetRealmName()) or "realm"
  return realm .. "-" .. name
end

-- Self-Found detection -------------------------------------------------------------------
C.SELF_FOUND_SPELL = 431567 -- "Self-Found Adventurer" buff

-- true / false when the 1.60.2 API answers, nil when it is not available.
function C.SelfFoundFromAPI()
  if not (C_PlayerInfo and C_PlayerInfo.IsUnitSelfFound) then return nil end
  local ok, v = pcall(C_PlayerInfo.IsUnitSelfFound, "player")
  if not ok then return nil end
  v = C.Safe(v)
  if type(v) == "boolean" then return v end
  return nil
end

-- true / false from the Self-Found buff, nil when it cannot be read (in combat, restricted, missing API).
function C.SelfFoundFromAura()
  if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return nil end
  if C.InLockdown() then return nil end
  local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, C.SELF_FOUND_SPELL)
  if not ok then return nil end
  if C.IsSecret(aura) then return nil end
  return aura ~= nil
end

-- Waypoints ------------------------------------------------------------------------------
-- Places the built-in map pin. x, y are zone percentages (0-100). Returns true when set.
function C.SetWaypoint(mapID, x, y)
  if type(mapID) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then return false, "bad spot" end
  if not (C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates) then
    return false, "waypoints unavailable"
  end
  if C_Map.CanSetUserWaypointOnMap then
    local ok, can = pcall(C_Map.CanSetUserWaypointOnMap, mapID)
    if ok and C.Safe(can) == false then return false, "this map does not allow waypoints" end
  end
  local ok, point = pcall(UiMapPoint.CreateFromCoordinates, mapID, x / 100, y / 100)
  if not ok or point == nil then return false, "waypoints unavailable" end
  local ok2, wasSet = pcall(C_Map.SetUserWaypoint, point)
  if not ok2 then return false, "waypoints unavailable" end
  if C.Safe(wasSet) == false then return false, "waypoint refused" end
  return true
end

-- Legacy ---------------------------------------------------------------------------------
function C.LegacyPoints()
  if not (C_LegacySystem and C_LegacySystem.GetCurrentLegacyPoints) then return nil end
  local ok, n = pcall(C_LegacySystem.GetCurrentLegacyPoints)
  if not ok then return nil end
  return C.SafeNumber(n)
end

function C.PlayClick()
  if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON then
    pcall(PlaySound, SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
  end
end
