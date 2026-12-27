-- UI/Banner.lua: compact zone danger briefing at top-center. Once per zone per session, skipped
-- inside instances and for muted zones. Never takes keyboard focus. Showing our own banner is
-- allowed in combat; it touches no protected frame.
local _, ns = ...
local C, Core, T, DZ = ns.Compat, ns.Core, ns.Theme, ns.DangerZones
local B = {}
ns.Banner = B

local banner
local seen = {}
local currentZone

local function build()
  if banner then return banner end
  banner = CreateFrame("Frame", "HardcoreAdventurersBibleBanner", UIParent)
  banner:SetSize(420, 78)
  banner:SetPoint("TOP", UIParent, "TOP", 0, -120)
  banner:SetFrameStrata("DIALOG")
  T.Panel(banner, T.color.window, T.color.border)
  local stripe = banner:CreateTexture(nil, "ARTWORK")
  T.SetColor(stripe, T.color.crimson)
  stripe:SetWidth(3)
  stripe:SetPoint("TOPLEFT", 1, -1)
  stripe:SetPoint("BOTTOMLEFT", 1, 1)

  banner.zone = T.Text(banner, 13, T.color.text)
  banner.zone:SetPoint("TOPLEFT", 14, -9)
  banner.summary = T.Text(banner, 11, T.color.muted)
  banner.summary:SetPoint("TOPLEFT", 14, -29)
  banner.summary:SetWidth(300)
  banner.tip = T.Text(banner, 11, T.color.gold)
  banner.tip:SetPoint("TOPLEFT", 14, -46)
  banner.tip:SetWidth(300)

  local got = T.Button(banner, "Got it", 64, 22, "primary")
  got:SetPoint("TOPRIGHT", -10, -10)
  got:SetScript("OnClick", function()
    C.PlayClick()
    B.Dismiss()
  end)
  local mute = T.Button(banner, "Mute zone", 76, 22, "quiet")
  mute:SetPoint("TOPRIGHT", got, "BOTTOMRIGHT", 0, -6)
  mute:SetScript("OnClick", function()
    C.PlayClick()
    B.MuteCurrent()
  end)
  local details = T.Button(banner, "Details", 64, 22, "quiet")
  details:SetPoint("RIGHT", mute, "LEFT", -6, 0)
  details:SetScript("OnClick", function()
    C.PlayClick()
    B.Dismiss()
    ns.Window.Show("dangers")
  end)
  banner:Hide()
  B.frame = banner
  return banner
end

function B.IsShown()
  return banner ~= nil and banner:IsShown()
end

function B.Dismiss()
  if banner then banner:Hide() end
end

function B.MuteCurrent()
  if currentZone then Core.DB().mutedZones[currentZone.map] = true end
  B.Dismiss()
end

function B.ResetSeen()
  seen = {}
end

-- Called on ZONE_CHANGED_NEW_AREA and when entering the world.
function B.OnZoneChanged()
  local db = Core.DB()
  if C.InInstance() then B.Dismiss(); return false end
  local zone = DZ.Current(C.PlayerMapID(), C.ZoneName())
  if not zone then B.Dismiss(); return false end
  if not db.dangersOn or db.mutedZones[zone.map] or seen[zone.map] then
    if currentZone ~= zone then B.Dismiss() end
    return false
  end
  seen[zone.map] = true
  currentZone = zone
  build()
  banner.zone:SetText(zone.name .. "  ·  Levels " .. zone.levels)
  banner.summary:SetText(zone.summary)
  banner.tip:SetText(zone.tip)
  banner:Show()
  return true
end

function B.CurrentZone() return currentZone end
