-- UI/Window.lua: the main window. Header with the ruleset switcher, underline tabs, card lists.
local _, ns = ...
local C, Core, R, T = ns.Compat, ns.Core, ns.Ruleset, ns.Theme
local G, DZ, TD, LD = ns.SafeGear, ns.DangerZones, ns.TreasureData, ns.LegacyData
local W = {}
ns.Window = W

local WIDTH, HEIGHT = 700, 500
local ROW_W = WIDTH - T.PAD * 2 - 12

W.TABS = { "setup", "gear", "dangers", "treasure", "legacy" }
local TAB_LABEL = { setup = "Setup", gear = "Gear", dangers = "Dangers", treasure = "Treasure", legacy = "Legacy" }

local frame, scroll, content
local tabs, pills = {}, {}
local rows, chips = {}, {}
local current = "setup"
local pendingTab

local SOURCE_TONE = {
  vendor = "sky", quest = "emerald", craft = "violet", crate = "gold", dungeon = "muted", ah = "muted",
}

local function tone(name) return T.color[name] or T.color.muted end

-- Card rows --------------------------------------------------------------------------------
local function makeRow()
  local row = CreateFrame("Button", nil, content)
  row:SetSize(ROW_W, 46)
  T.Panel(row, T.color.card, T.color.border)
  row.title = T.Text(row, 12, T.color.text)
  row.title:SetPoint("TOPLEFT", 12, -8)
  row.sub = T.Text(row, 11, T.color.muted)
  row.sub:SetPoint("TOPLEFT", 12, -26)
  row.sub:SetWidth(ROW_W - 150)
  row.badges = {}
  for i = 1, 3 do row.badges[i] = T.Badge(row) end
  row.actions = {}
  for i = 1, 2 do
    local b = T.Button(row, "", 58, 22)
    b:Hide()
    row.actions[i] = b
  end
  row:SetScript("OnEnter", function(self) T.SetPanelFill(self, T.color.cardHover) end)
  row:SetScript("OnLeave", function(self) T.SetPanelFill(self, T.color.card) end)
  return row
end

local function getRow(i)
  if not rows[i] then rows[i] = makeRow() end
  return rows[i]
end

-- Lays out a list of card descriptors:
-- { title, sub, badges = { {text, tone} }, actions = { {label, fn, active} }, dim, titleTone, stripe }
local function renderCards(cards, top)
  local y = top or 0
  for i, card in ipairs(cards) do
    local row = getRow(i)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
    row.title:SetText(card.title or "")
    T.ColorText(row.title, card.titleTone and tone(card.titleTone) or (card.dim and T.color.faint or T.color.text))
    row.sub:SetText(card.sub or "")
    local bx = 12 + (row.title:GetStringWidth() or 0) + 8
    for j = 1, 3 do
      local b = row.badges[j]
      local spec = card.badges and card.badges[j]
      if spec then
        b:Set(spec[1], tone(spec[2]))
        b:ClearAllPoints()
        b:SetPoint("LEFT", row, "TOPLEFT", bx, -14)
        bx = bx + (b:GetWidth() or 40) + 5
        b:Show()
      else
        b:Hide()
      end
    end
    local ax = -10
    for j = 2, 1, -1 do
      local b = row.actions[j]
      local spec = card.actions and card.actions[j]
      if spec then
        b:SetLabel(spec.label)
        b:SetActive(spec.active)
        b:SetScript("OnClick", function()
          C.PlayClick()
          spec.fn()
          W.Refresh()
        end)
        b:ClearAllPoints()
        b:SetPoint("RIGHT", row, "RIGHT", ax, 0)
        ax = ax - 64
        b:Show()
      else
        b:Hide()
      end
    end
    row:Show()
    y = y + 46 + T.GAP
  end
  for i = #cards + 1, #rows do rows[i]:Hide() end
  content:SetSize(ROW_W, math.max(1, y))
  if scroll.habUpdateThumb then scroll.habUpdateThumb(scroll) end
  return y
end

-- Filter chips ------------------------------------------------------------------------------
local function getChip(i)
  if not chips[i] then chips[i] = T.Chip(frame.toolbar, "") end
  return chips[i]
end

local function renderChips(list)
  local x = 0
  for i, spec in ipairs(list) do
    local ch = getChip(i)
    ch:SetLabel(spec.label)
    ch:SetActive(spec.active)
    ch:SetScript("OnClick", function()
      C.PlayClick()
      spec.fn()
      W.Refresh()
    end)
    ch:ClearAllPoints()
    ch:SetPoint("LEFT", frame.toolbar, "LEFT", x, 0)
    ch:Show()
    x = x + (ch:GetWidth() or 50) + 6
  end
  for i = #list + 1, #chips do chips[i]:Hide() end
  frame.toolbar:SetShown(#list > 0)
end

-- Header status -----------------------------------------------------------------------------
local function updateHeader()
  local db = Core.DB()
  for mode, p in pairs(pills) do p:SetActive(db.rulesetMode == mode) end
  local lvl = C.PlayerLevel()
  local sf = R.IsSelfFound()
  frame.status:SetText(("Level %d  ·  %s"):format(lvl, sf and "Self-Found" or "Standard Hardcore"))
  T.ColorText(frame.status, sf and T.color.emerald or T.color.muted)
end

-- Views -------------------------------------------------------------------------------------
local function setupView()
  local db = Core.DB()
  renderChips({})
  local sf = R.IsSelfFound()
  local cards = {
    { title = "Ruleset", sub = R.StatusText(),
      badges = { { sf and "Self-Found" or "Standard HC", sf and "emerald" or "sky" } } },
    { title = "Zone Danger Briefings", sub = "A small banner when you enter a dangerous zone, once per zone.",
      badges = { { db.dangersOn and "On" or "Off", db.dangersOn and "emerald" or "muted" } },
      actions = { { label = db.dangersOn and "Turn off" or "Turn on", fn = function() db.dangersOn = not db.dangersOn end } } },
    { title = "World Map Treasure Pins", sub = "Subtle chest pins on the world map for the curated routes.",
      badges = { { db.pinsOn and "On" or "Off", db.pinsOn and "emerald" or "muted" } },
      actions = { { label = db.pinsOn and "Turn off" or "Turn on", fn = function()
        db.pinsOn = not db.pinsOn
        if ns.Treasure then ns.Treasure.RefreshPins() end
      end } } },
    { title = "Muted zones", sub = "Zones where you chose Mute zone on the briefing banner.",
      badges = { { tostring((function() local n = 0; for _ in pairs(db.mutedZones) do n = n + 1 end; return n end)()), "muted" } },
      actions = { { label = "Unmute all", fn = function() db.mutedZones = {} end } } },
    { title = "Hardcore rules to remember", sub = "Death is permanent. PvP only after /pvp. Avoid the other faction's towns: their guards are level 40-55." },
    { title = "Dungeons", sub = G.LOCKOUT_NOTE, badges = { { "24h Lockout", "muted" } } },
  }
  if sf then
    cards[#cards + 1] = { title = "Self-Found", sub = "No Auction House, no trading, no mail with other players. Vendors, quests, crafting and groups stay open.",
      badges = { { "Self-Found", "emerald" } } }
  end
  cards[#cards + 1] = { title = "Commands", sub = "/hab  ·  /hab setup | gear | dangers | treasure | legacy  ·  /hab ruleset auto|standard|selffound  ·  /hab reset" }
  renderCards(cards)
end

local ARMORS = { "cloth", "leather", "mail", "plate" }
local ARMOR_LABEL = { cloth = "Cloth", leather = "Leather", mail = "Mail", plate = "Plate" }

local function gearArmor(db)
  if db.gearArmor == "all" then return nil end
  if db.gearArmor == "auto" then return G.ArmorFor(C.PlayerClass(), C.PlayerLevel()) end
  return db.gearArmor
end

local function gearView()
  local db = Core.DB()
  local lvl = C.PlayerLevel()
  local chipList = {
    { label = "My Level", active = db.gearMyLevel, fn = function() db.gearMyLevel = true end },
    { label = "All Levels", active = not db.gearMyLevel, fn = function() db.gearMyLevel = false end },
    { label = "My Armor", active = db.gearArmor == "auto", fn = function() db.gearArmor = "auto" end },
  }
  for _, a in ipairs(ARMORS) do
    chipList[#chipList + 1] = { label = ARMOR_LABEL[a], active = db.gearArmor == a, fn = function() db.gearArmor = a end }
  end
  chipList[#chipList + 1] = { label = "All Armor", active = db.gearArmor == "all", fn = function() db.gearArmor = "all" end }
  renderChips(chipList)

  local sf = R.IsSelfFound()
  local armor = gearArmor(db)
  local list = G.List({ band = db.gearMyLevel and G.BandFor(lvl) or nil, armor = armor, selfFound = sf })
  local cards = { { title = "Dungeons", sub = G.LOCKOUT_NOTE, badges = { { "24h Lockout", "muted" } } } }
  if sf then
    cards[#cards + 1] = { title = "Self-Found sources only", sub = "Auction House and trade picks are hidden. Vendors, solo quests, your own crafts and Waylaid Crates stay.",
      badges = { { "Self-Found", "emerald" } } }
  end
  local lastBand
  for _, it in ipairs(list) do
    if not db.gearMyLevel and it.band ~= lastBand then
      lastBand = it.band
      cards[#cards + 1] = { title = "Levels " .. it.band:gsub("%-", "–"), sub = "", titleTone = "gold" }
    end
    local badges = { { G.SOURCE_LABEL[it.source] or it.source, SOURCE_TONE[it.source] or "muted" } }
    if it.armor ~= "any" then badges[#badges + 1] = { ARMOR_LABEL[it.armor], "muted" } end
    if it.kind == "supply" then badges[#badges + 1] = { "Supply", "muted" } end
    cards[#cards + 1] = { title = it.name, sub = it.tip, badges = badges }
  end
  if #list == 0 then cards[#cards + 1] = { title = "Nothing for this filter", sub = "Try All Levels or All Armor." } end
  renderCards(cards)
end

local function pinSpot(map, x, y, label)
  local ok, why = C.SetWaypoint(map, x, y)
  if ok then
    Core.Print(("waypoint set: %s (%.1f, %.1f)"):format(label, x, y))
  else
    Core.Print("could not set waypoint: " .. tostring(why))
  end
end

local function dangersView()
  local db = Core.DB()
  local cur = DZ.Current(C.PlayerMapID(), C.ZoneName())
  renderChips({
    { label = "This Zone", active = db.dangerThisZone, fn = function() db.dangerThisZone = true end },
    { label = "All Zones", active = not db.dangerThisZone, fn = function() db.dangerThisZone = false end },
  })
  local cards = { { title = "Danger briefings", sub = DZ.REFERENCE_NOTE } }
  local zones = {}
  if db.dangerThisZone then
    if cur then zones[1] = cur end
  else
    for _, z in ipairs(DZ.ZONES) do zones[#zones + 1] = z end
  end
  if #zones == 0 then cards[#cards + 1] = { title = "No briefing for this zone", sub = "Switch to All Zones to browse every briefing." } end
  for _, z in ipairs(zones) do
    local muted = db.mutedZones[z.map] == true
    local zone = z
    cards[#cards + 1] = { title = z.name, sub = z.summary .. " " .. z.tip, titleTone = (cur == z) and "gold" or nil,
      badges = { { "Levels " .. z.levels, "muted" }, muted and { "Muted", "muted" } or nil },
      actions = { { label = muted and "Unmute" or "Mute", active = muted, fn = function()
        db.mutedZones[zone.map] = (not muted) or nil
      end } } }
    for _, s in ipairs(z.spots or {}) do
      local spot = s
      cards[#cards + 1] = { title = "   " .. s.name, sub = s.tip,
        badges = { { s.level, (s.level:find("elite") or s.level:find("guards")) and "crimson" or "muted" } },
        actions = { { label = "Pin", fn = function() pinSpot(zone.map, spot.x, spot.y, zone.name .. " - " .. spot.name) end } } }
    end
  end
  renderCards(cards)
end

local function treasureView()
  local db = Core.DB()
  local lvl = C.PlayerLevel()
  renderChips({
    { label = "My Level", active = db.treasureMyLevel, fn = function() db.treasureMyLevel = true end },
    { label = "All Levels", active = not db.treasureMyLevel, fn = function() db.treasureMyLevel = false end },
  })
  local routes = db.treasureMyLevel and TD.ForLevel(lvl) or TD.ROUTES
  local cards = {
    { title = "Treasure routes", sub = TD.REFERENCE_NOTE },
    { title = "Stay safe", sub = TD.SAFETY_NOTE, titleTone = "crimson" },
  }
  if #routes == 0 then cards[#cards + 1] = { title = "No route near your level", sub = "Switch to All Levels to see every route." } end
  for _, r in ipairs(routes) do
    local route = r
    cards[#cards + 1] = { title = r.zone, sub = r.note,
      badges = { { r.chest, "gold" }, { "Levels " .. r.levels, "muted" }, { r.faction, "muted" } },
      actions = { { label = "Pin", fn = function()
        local s = route.stops[1]
        pinSpot(route.map, s.x, s.y, route.zone .. " " .. route.chest)
      end } } }
    for i, s in ipairs(r.stops) do
      local stop = s
      cards[#cards + 1] = { title = ("   Stop %d: %.1f, %.1f"):format(i, s.x, s.y),
        sub = ("%d spawn point%s close together."):format(s.n or 1, (s.n or 1) == 1 and "" or "s"),
        actions = { { label = "Pin", fn = function() pinSpot(route.map, stop.x, stop.y, route.zone .. " stop " .. i) end } } }
    end
  end
  renderCards(cards)
end

local function legacyChecks()
  local db = Core.DB()
  local key = C.CharacterKey()
  db.legacy[key] = type(db.legacy[key]) == "table" and db.legacy[key] or {}
  return db.legacy[key]
end
W.LegacyChecks = legacyChecks

local STATUS_BADGE = {
  done = { "Done", "emerald" }, reached = { "Level reached", "emerald" }, missed = { "Missed", "crimson" },
  warning = { "Close to cap", "crimson" }, locked = { "Self-Found only", "muted" },
}

local function legacyView()
  renderChips({})
  local lvl = C.PlayerLevel()
  local sf = R.IsSelfFound()
  local checks = legacyChecks()
  local points = C.LegacyPoints()
  local cards = {
    { title = "Hardcore Legacy Points", sub = LD.NOTE .. (points and ("  ·  Your Legacy level: " .. points) or ""),
      badges = { { "12 points", "gold" } } },
  }
  local groups = { { "level", "Leveling" }, { "selffound", "Self-Found" }, { "elite", "Solo elites" } }
  for _, g in ipairs(groups) do
    cards[#cards + 1] = { title = g[2], sub = "", titleTone = "gold" }
    for _, ch in ipairs(LD.CHALLENGES) do
      if ch.kind == g[1] then
        local checked = checks[ch.id] == true
        local status, n = LD.Status(ch, lvl, checked, sf)
        local badges = {}
        if ch.kind == "elite" then badges[#badges + 1] = { "Cap <" .. ch.cap, (status == "warning" or status == "missed") and "crimson" or "muted" } end
        if STATUS_BADGE[status] then badges[#badges + 1] = { STATUS_BADGE[status][1], STATUS_BADGE[status][2] } end
        local sub
        if ch.kind == "elite" then
          sub = ("%s (%d), %s · %s · window %d-%d"):format(ch.mob, ch.mobLevel, ch.zone, ch.quest, ch.windowMin, ch.windowMax)
          if status == "warning" then sub = sub .. (" · only %d level%s before the cap"):format(n, n == 1 and "" or "s") end
          if status == "open" and lvl < ch.windowMin then sub = sub .. (" · opens at %d"):format(ch.windowMin) end
        else
          sub = ch.tip
          if status == "open" and n then sub = sub .. (" · %d level%s to go"):format(n, n == 1 and "" or "s") end
        end
        local id = ch.id
        cards[#cards + 1] = { title = ch.name, sub = sub, badges = badges,
          dim = status == "locked" or status == "missed",
          titleTone = (status == "warning" or status == "missed") and "crimson" or nil,
          actions = { { label = checked and "Undo" or "Done", active = checked, fn = function()
            checks[id] = (not checked) or nil
          end } } }
      end
    end
  end
  renderCards(cards)
end

local VIEWS = { setup = setupView, gear = gearView, dangers = dangersView, treasure = treasureView, legacy = legacyView }

-- Window ------------------------------------------------------------------------------------
local function build()
  if frame then return frame end
  frame = CreateFrame("Frame", "HardcoreAdventurersBibleFrame", UIParent)
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetFrameStrata("MEDIUM")
  frame:SetClampedToScreen(true)
  T.Panel(frame, T.color.window, T.color.border)
  Core.RestorePosition(frame, "CENTER", 0, 40)

  -- Header
  local header = CreateFrame("Frame", nil, frame)
  header:SetPoint("TOPLEFT", 1, -1)
  header:SetPoint("TOPRIGHT", -1, -1)
  header:SetHeight(44)
  T.Fill(header, T.color.header)
  frame.header = header
  Core.MakeDraggable(frame, header, function(f) Core.SavePosition(f) end)

  local title = T.Text(header, 15, T.color.gold)
  title:SetPoint("LEFT", 14, 7)
  title:SetText("Hardcore Adventurer's Bible")
  frame.status = T.Text(header, 11, T.color.muted)
  frame.status:SetPoint("LEFT", 14, -10)

  local close = T.Button(header, "X", 24, 24, "quiet")
  close:SetPoint("RIGHT", -10, 0)
  close:SetScript("OnClick", function() W.Hide() end)

  -- Segmented ruleset switcher
  local seg = CreateFrame("Frame", nil, header)
  seg:SetSize(3 * 76 + 4, 26)
  seg:SetPoint("RIGHT", close, "LEFT", -10, 0)
  T.Panel(seg, T.color.inset, T.color.border)
  for i, mode in ipairs(R.MODES) do
    local p = T.Button(seg, R.LABELS[mode], 74, 22)
    p:SetPoint("LEFT", 2 + (i - 1) * 76, 0)
    p:SetScript("OnClick", function()
      C.PlayClick()
      R.SetMode(mode)
    end)
    pills[mode] = p
  end

  -- Tabs
  local tabBar = CreateFrame("Frame", nil, frame)
  tabBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)
  tabBar:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, 0)
  tabBar:SetHeight(30)
  local line = tabBar:CreateTexture(nil, "ARTWORK")
  T.SetColor(line, T.color.border)
  line:SetHeight(1)
  line:SetPoint("BOTTOMLEFT")
  line:SetPoint("BOTTOMRIGHT")
  for i, key in ipairs(W.TABS) do
    local t = T.Tab(tabBar, TAB_LABEL[key], 96)
    t:SetPoint("LEFT", 8 + (i - 1) * 96, 0)
    t:SetScript("OnClick", function()
      C.PlayClick()
      W.ShowTab(key)
    end)
    tabs[key] = t
  end

  -- Toolbar for filter chips
  frame.toolbar = CreateFrame("Frame", nil, frame)
  frame.toolbar:SetPoint("TOPLEFT", tabBar, "BOTTOMLEFT", T.PAD, -8)
  frame.toolbar:SetPoint("TOPRIGHT", tabBar, "BOTTOMRIGHT", -T.PAD, -8)
  frame.toolbar:SetHeight(22)

  scroll, content = T.Scroll(frame)
  scroll:SetPoint("TOPLEFT", frame.toolbar, "BOTTOMLEFT", 0, -8)
  scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -T.PAD - 10, T.PAD)
  T.PlaceTrack(scroll)

  if UISpecialFrames then table.insert(UISpecialFrames, "HardcoreAdventurersBibleFrame") end
  frame:Hide()
  W.frame = frame
  return frame
end

function W.Frame() return frame end
function W.IsShown() return frame ~= nil and frame:IsShown() end
function W.CurrentTab() return current end

function W.Refresh()
  if not frame then return end
  updateHeader()
  for key, t in pairs(tabs) do t:SetActive(key == current) end
  local view = VIEWS[current] or setupView
  view()
  scroll:ClearAllPoints()
  if frame.toolbar:IsShown() then
    scroll:SetPoint("TOPLEFT", frame.toolbar, "BOTTOMLEFT", 0, -8)
  else
    scroll:SetPoint("TOPLEFT", frame.toolbar, "TOPLEFT", 0, 0)
  end
  scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -T.PAD - 10, T.PAD)
end

local function showNow(tab)
  build()
  if tab and VIEWS[tab] then current = tab end
  Core.DB().lastTab = current
  frame:Show()
  scroll:SetVerticalScroll(0)
  W.Refresh()
end

-- Opens the window (optionally on a tab). In combat the open is deferred until combat ends.
function W.Show(tab)
  if C.InLockdown() then
    pendingTab = tab or pendingTab
    Core.Defer("window", function() showNow(pendingTab); pendingTab = nil end)
    return false
  end
  showNow(tab)
  return true
end

function W.Hide()
  if not frame then return true end
  if C.InLockdown() then
    Core.Defer("window", function() frame:Hide() end)
    return false
  end
  Core.CancelDeferredWindow()
  frame:Hide()
  return true
end

function Core.CancelDeferredWindow()
  Core.Defer("window", function() end)
  pendingTab = nil
end

function W.Toggle(tab)
  if W.IsShown() and (tab == nil or tab == current) then return W.Hide() end
  return W.Show(tab)
end

function W.ShowTab(tab)
  if not VIEWS[tab] then return false end
  current = tab
  if frame and frame:IsShown() then
    Core.DB().lastTab = current
    scroll:SetVerticalScroll(0)
    W.Refresh()
    return true
  end
  return W.Show(tab)
end

function W.RestoreLastTab()
  local t = Core.DB().lastTab
  if t and VIEWS[t] then current = t end
end

R.OnChange(function()
  if W.IsShown() then W.Refresh() end
end)
