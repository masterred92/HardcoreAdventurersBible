-- Treasure.lua: subtle chest pins on the world map for the curated routes.
-- Uses the world map's data provider system when it is loaded; does nothing if it is not.
local _, ns = ...
local Core, TD = ns.Core, ns.TreasureData
local Tr = {}
ns.Treasure = Tr

local provider
local pins = {}

local function canvas()
  if not WorldMapFrame or not WorldMapFrame.GetCanvas then return nil end
  return WorldMapFrame:GetCanvas()
end

local function clearPins()
  for _, p in ipairs(pins) do p:Hide() end
end

local function pinAt(i, parent)
  local p = pins[i]
  if not p then
    p = CreateFrame("Frame", nil, parent)
    p:SetSize(10, 10)
    local tex = p:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(p)
    tex:SetColorTexture(0.89, 0.72, 0.34, 0.85)
    p:EnableMouse(true)
    p:SetScript("OnEnter", function(self)
      if not GameTooltip then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(self.habTitle or "Treasure", 0.89, 0.72, 0.34)
      if self.habSub then GameTooltip:AddLine(self.habSub, 0.8, 0.8, 0.8, true) end
      GameTooltip:Show()
    end)
    p:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    pins[i] = p
  end
  p:SetParent(parent)
  return p
end

function Tr.RefreshPins()
  if provider and provider.RefreshAllData then provider:RefreshAllData() end
end

local function draw(mapID)
  clearPins()
  if not Core.DB().pinsOn then return 0 end
  local parent = canvas()
  if not parent then return 0 end
  local w, h = parent:GetWidth() or 0, parent:GetHeight() or 0
  if w <= 0 or h <= 0 then return 0 end
  local n = 0
  for _, route in ipairs(TD.ByMap(mapID)) do
    for _, s in ipairs(route.stops) do
      n = n + 1
      local p = pinAt(n, parent)
      p.habTitle = route.zone .. " · " .. route.chest
      p.habSub = route.note
      p:ClearAllPoints()
      p:SetPoint("CENTER", parent, "TOPLEFT", w * s.x / 100, -h * s.y / 100)
      local lvl = parent.GetFrameLevel and tonumber(parent:GetFrameLevel()) or 1
      p:SetFrameLevel(lvl + 5)
      p:Show()
    end
  end
  for i = n + 1, #pins do pins[i]:Hide() end
  return n
end
Tr.Draw = draw

function Tr.PinCount()
  local n = 0
  for _, p in ipairs(pins) do if p:IsShown() then n = n + 1 end end
  return n
end

-- Adds the provider once the world map exists.
function Tr.Init()
  if provider then return true end
  if not WorldMapFrame or not WorldMapFrame.AddDataProvider then return false end
  if not CreateFromMixins or not MapCanvasDataProviderMixin then return false end
  provider = CreateFromMixins(MapCanvasDataProviderMixin)
  provider.RefreshAllData = function(self)
    local map = self.GetMap and self:GetMap()
    local id = map and map.GetMapID and map:GetMapID()
    draw(id)
  end
  provider.RemoveAllData = function() clearPins() end
  provider.OnHide = function() clearPins() end
  local ok = pcall(WorldMapFrame.AddDataProvider, WorldMapFrame, provider)
  if not ok then provider = nil end
  return provider ~= nil
end
