-- HardcoreAdventurersBible.lua: events and slash commands. Quiet on login: nothing is printed.
local ADDON, ns = ...
local Core, R, W, B = ns.Core, ns.Ruleset, ns.Window, ns.Banner

local HELP = {
  "/hab - open or close the window",
  "/hab setup | gear | dangers | treasure | legacy - open a tab",
  "/hab ruleset auto | standard | selffound - choose the ruleset",
  "/hab reset - reset the window position",
}

local TAB_WORDS = { setup = "setup", gear = "gear", dangers = "dangers", danger = "dangers", treasure = "treasure", legacy = "legacy" }

local function resetPosition()
  Core.DB().pos = nil
  local f = W.Frame()
  if not f then return end
  Core.SafeLayout("position", function()
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
  end)
end

function ns.Slash(msg)
  msg = (msg or ""):lower():match("^%s*(.-)%s*$")
  local word, rest = msg:match("^(%S*)%s*(.-)$")
  if word == "" then
    W.Toggle()
  elseif TAB_WORDS[word] then
    W.ShowTab(TAB_WORDS[word])
  elseif word == "ruleset" then
    if rest == "" then
      Core.Print("ruleset: " .. R.Mode() .. " - " .. R.StatusText())
    elseif R.SetMode(rest) then
      Core.Print("ruleset set to " .. R.Mode() .. " - " .. R.StatusText())
    else
      Core.Print("unknown ruleset '" .. rest .. "'. Use auto, standard or selffound.")
    end
  elseif word == "reset" then
    resetPosition()
    Core.Print("window position reset.")
  else
    for _, line in ipairs(HELP) do Core.Print(line) end
  end
end

SLASH_HARDCOREADVENTURERSBIBLE1 = "/hab"
SlashCmdList.HARDCOREADVENTURERSBIBLE = ns.Slash

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("UNIT_AURA")

local loaded = false

ev:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 == ADDON and not loaded then
      loaded = true
      Core.InitDB()
      W.RestoreLastTab()
    elseif arg1 == "Blizzard_WorldMap" then
      ns.Treasure.Init()
    end
  elseif event == "PLAYER_LOGIN" then
    Core.InitDB()
    ns.Treasure.Init()
  elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
    B.OnZoneChanged()
  elseif event == "PLAYER_REGEN_DISABLED" then
    Core.StopDrags()
  elseif event == "PLAYER_REGEN_ENABLED" then
    Core.RunDeferred()
    R.Refresh()
  elseif event == "PLAYER_LEVEL_UP" then
    if W.IsShown() then W.Refresh() end
  elseif event == "UNIT_AURA" then
    if arg1 == "player" and R.Mode() == "auto" then R.Refresh() end
  end
end)

ns.Events = ev
