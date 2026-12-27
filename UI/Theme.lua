-- UI/Theme.lua: flat dark-slate look shared by every view. Plain textures only, no templates,
-- so it loads the same on 1.60.1 and 1.60.2 and can be reused by other addons.
local _, ns = ...
local T = {}
ns.Theme = T

local function c(r, g, b, a) return { r, g, b, a or 1 } end

T.color = {
  window = c(0.07, 0.08, 0.10, 0.96),
  header = c(0.09, 0.10, 0.13, 1),
  border = c(0.18, 0.21, 0.27, 1),
  card = c(0.10, 0.12, 0.16, 0.95),
  cardHover = c(0.14, 0.16, 0.21, 0.98),
  inset = c(0.05, 0.06, 0.08, 1),
  button = c(0.14, 0.16, 0.21, 1),
  buttonHover = c(0.19, 0.22, 0.28, 1),
  gold = c(0.89, 0.72, 0.34),
  goldDim = c(0.55, 0.45, 0.22),
  crimson = c(0.88, 0.32, 0.32),
  emerald = c(0.30, 0.76, 0.54),
  sky = c(0.42, 0.66, 0.92),
  violet = c(0.66, 0.54, 0.92),
  text = c(0.90, 0.91, 0.93),
  muted = c(0.58, 0.62, 0.69),
  faint = c(0.40, 0.43, 0.50),
  white = c(1, 1, 1),
}

T.PAD = 14
T.GAP = 7
T.FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"

function T.SetColor(tex, col, alpha)
  tex:SetColorTexture(col[1], col[2], col[3], alpha or col[4] or 1)
end

function T.Fill(parent, col, layer)
  local t = parent:CreateTexture(nil, layer or "BACKGROUND")
  T.SetColor(t, col)
  t:SetAllPoints(parent)
  return t
end

-- Flat panel: fill + 1px border drawn as four edge textures.
function T.Panel(frame, fill, border)
  frame.habFill = T.Fill(frame, fill or T.color.window)
  frame.habEdges = {}
  local b = border or T.color.border
  for i = 1, 4 do
    local e = frame:CreateTexture(nil, "BORDER")
    T.SetColor(e, b)
    frame.habEdges[i] = e
  end
  local e = frame.habEdges
  e[1]:SetPoint("TOPLEFT"); e[1]:SetPoint("TOPRIGHT"); e[1]:SetHeight(1)
  e[2]:SetPoint("BOTTOMLEFT"); e[2]:SetPoint("BOTTOMRIGHT"); e[2]:SetHeight(1)
  e[3]:SetPoint("TOPLEFT"); e[3]:SetPoint("BOTTOMLEFT"); e[3]:SetWidth(1)
  e[4]:SetPoint("TOPRIGHT"); e[4]:SetPoint("BOTTOMRIGHT"); e[4]:SetWidth(1)
  return frame
end

function T.SetPanelFill(frame, col)
  if frame.habFill then T.SetColor(frame.habFill, col) end
end

function T.Text(parent, size, col, flags)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont(T.FONT, size or 12, flags or "")
  local k = col or T.color.text
  fs:SetTextColor(k[1], k[2], k[3], k[4] or 1)
  fs:SetJustifyH("LEFT")
  fs:SetWordWrap(false)
  return fs
end

function T.ColorText(fs, col)
  fs:SetTextColor(col[1], col[2], col[3], col[4] or 1)
end

-- Flat button. kind: "normal" | "primary" (gold text) | "quiet".
function T.Button(parent, label, w, h, kind)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w or 72, h or 22)
  T.Panel(b, T.color.button, kind == "primary" and T.color.goldDim or T.color.border)
  b.label = T.Text(b, 11, kind == "primary" and T.color.gold or T.color.text)
  b.label:SetPoint("CENTER")
  b.label:SetJustifyH("CENTER")
  b.label:SetText(label or "")
  b:SetScript("OnEnter", function(self) T.SetPanelFill(self, T.color.buttonHover) end)
  b:SetScript("OnLeave", function(self) T.SetPanelFill(self, self.habActive and T.color.cardHover or T.color.button) end)
  function b:SetLabel(text) self.label:SetText(text) end
  function b:SetActive(on)
    self.habActive = on and true or false
    T.SetPanelFill(self, on and T.color.cardHover or T.color.button)
    T.ColorText(self.label, on and T.color.gold or T.color.text)
  end
  return b
end

-- Small pill badge with tinted fill and matching text. tone: color table.
function T.Badge(parent, tone)
  local f = CreateFrame("Frame", nil, parent)
  f:SetHeight(16)
  local fill = f:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints(f)
  f.text = T.Text(f, 10, tone or T.color.muted)
  f.text:SetPoint("CENTER")
  f.text:SetJustifyH("CENTER")
  function f:Set(text, t)
    t = t or T.color.muted
    self.text:SetText(text or "")
    T.ColorText(self.text, t)
    fill:SetColorTexture(t[1], t[2], t[3], 0.16)
    local w = self.text:GetStringWidth() or 30
    self:SetWidth(w + 12)
  end
  f:Set(nil, tone)
  return f
end

-- Underline tab: muted text, gold text + 2px gold underline when active, lighter on hover.
function T.Tab(parent, label, w)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w or 90, 28)
  b.label = T.Text(b, 12, T.color.muted)
  b.label:SetPoint("CENTER", 0, 1)
  b.label:SetJustifyH("CENTER")
  b.label:SetText(label)
  b.line = b:CreateTexture(nil, "ARTWORK")
  T.SetColor(b.line, T.color.gold)
  b.line:SetHeight(2)
  b.line:SetPoint("BOTTOMLEFT", 8, 0)
  b.line:SetPoint("BOTTOMRIGHT", -8, 0)
  b.line:Hide()
  b:SetScript("OnEnter", function(self) if not self.habActive then T.ColorText(self.label, T.color.text) end end)
  b:SetScript("OnLeave", function(self) if not self.habActive then T.ColorText(self.label, T.color.muted) end end)
  function b:SetActive(on)
    self.habActive = on and true or false
    T.ColorText(self.label, on and T.color.gold or T.color.muted)
    self.line:SetShown(on and true or false)
  end
  return b
end

-- Filter chip: pill that toggles gold when selected.
function T.Chip(parent, label)
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(20)
  T.Panel(b, T.color.button, T.color.border)
  b.label = T.Text(b, 11, T.color.muted)
  b.label:SetPoint("CENTER")
  b.label:SetJustifyH("CENTER")
  b.label:SetText(label)
  local w = b.label:GetStringWidth() or 40
  b:SetWidth(w + 18)
  function b:SetActive(on)
    self.habActive = on and true or false
    T.ColorText(self.label, on and T.color.gold or T.color.muted)
    if self.habEdges then for _, e in ipairs(self.habEdges) do T.SetColor(e, on and T.color.goldDim or T.color.border) end end
  end
  function b:SetLabel(text)
    self.label:SetText(text)
    self:SetWidth((self.label:GetStringWidth() or 40) + 18)
  end
  b:SetScript("OnEnter", function(self) T.SetPanelFill(self, T.color.buttonHover) end)
  b:SetScript("OnLeave", function(self) T.SetPanelFill(self, T.color.button) end)
  return b
end

-- Scroll area with mouse wheel and a slim thumb. Returns scroll, content.
local updateThumb

function T.Scroll(parent)
  local scroll = CreateFrame("ScrollFrame", nil, parent)
  scroll:EnableMouseWheel(true)
  local content = CreateFrame("Frame", nil, scroll)
  content:SetSize(1, 1)
  scroll:SetScrollChild(content)
  local track = CreateFrame("Frame", nil, parent)
  track:SetWidth(4)
  T.Fill(track, T.color.inset)
  local thumb = track:CreateTexture(nil, "ARTWORK")
  T.SetColor(thumb, T.color.border)
  thumb:SetWidth(4)
  thumb:SetPoint("TOP", track, "TOP", 0, 0)
  scroll.habTrack, scroll.habThumb = track, thumb
  scroll.habUpdateThumb = updateThumb

  updateThumb = function(self)
    local range = self:GetVerticalScrollRange() or 0
    local view = self:GetHeight() or 1
    if range <= 0 then track:Hide(); return end
    track:Show()
    local th = track:GetHeight() or view
    local size = math.max(24, th * view / (view + range))
    thumb:SetHeight(size)
    local pos = (self:GetVerticalScroll() or 0) / range
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -pos * (th - size))
  end

  scroll:SetScript("OnMouseWheel", function(self, delta)
    local range = self:GetVerticalScrollRange() or 0
    local v = (self:GetVerticalScroll() or 0) - (delta or 0) * 40
    if v < 0 then v = 0 elseif v > range then v = range end
    self:SetVerticalScroll(v)
    updateThumb(self)
  end)
  scroll:SetScript("OnScrollRangeChanged", function(self) updateThumb(self) end)
  return scroll, content
end

function T.PlaceTrack(scroll)
  local track = scroll.habTrack
  track:ClearAllPoints()
  track:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 4, 0)
  track:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 4, 0)
end
