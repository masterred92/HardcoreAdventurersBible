std = "lua51"
max_line_length = false
exclude_files = { "tests/**", "tools/**", ".release/**", ".lua/**", ".luarocks/**", "wow-ui/**", "wow-ui-ptr/**" }
-- Our own globals.
globals = { "HardcoreAdventurersBibleDB", "SLASH_HARDCOREADVENTURERSBIBLE1", "SlashCmdList" }
-- WoW API (checked against Blizzard's UI source by tools/verify_api.py).
read_globals = { "C_Map", "C_PlayerInfo", "C_UnitAuras", "C_LegacySystem", "C_Timer", "UiMapPoint",
  "CreateFrame", "UIParent", "GameTooltip", "UISpecialFrames", "CreateFromMixins", "MapCanvasDataProviderMixin", "WorldMapFrame",
  "GetRealZoneText", "GetBuildInfo", "GetLocale", "GetRealmName", "UnitName", "UnitGUID", "UnitLevel", "UnitClass",
  "UnitAffectingCombat", "InCombatLockdown", "IsInInstance", "issecretvalue", "PlaySound", "SOUNDKIT", "STANDARD_TEXT_FONT",
  "DEFAULT_CHAT_FRAME", "geterrorhandler" }
