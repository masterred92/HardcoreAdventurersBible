-- Data/TreasureMaps.lua: curated chest routes that anyone can open (Battered and Solid Chests).
-- Each stop is a real spawn point on Forever's zone maps, taken from the Forever client object data
-- (Out of Games Forever database, client maps 1.60.1.70959). Those spawn points come from Classic data
-- and have not been confirmed in Forever, so treat them as Classic reference: a place to look.
-- n = how many spawn points sit close together there (a chest stands on one of them at a time).
local _, ns = ...
local T = {}
ns.TreasureData = T

T.REFERENCE_NOTE = "Classic reference: chest spawn points come from Classic data placed on Forever's maps and are not yet confirmed in Forever. A chest stands on one of several nearby points at a time."
T.SAFETY_NOTE = "Outdoor enemies deal 20% more damage in Forever. Clear the guards around a chest one at a time."

T.ROUTES = {
  { map = 1429, zone = "Elwynn Forest", chest = "Battered Chest", levels = "1-10", faction = "Alliance", spawns = 48,
    note = "Kobold camps sit near some chests in the south-east. Clear guards one at a time.",
    stops = { { x = 71.2, y = 77.8, n = 4 }, { x = 76.4, y = 85.8, n = 4 }, { x = 79.4, y = 57.0, n = 4 } } },
  { map = 1426, zone = "Dun Morogh", chest = "Battered Chest", levels = "1-10", faction = "Alliance", spawns = 35,
    note = "Trogg and Wendigo camps guard some chests. Watch for Old Icebeard and Vagash.",
    stops = { { x = 29.2, y = 80.6, n = 5 }, { x = 40.0, y = 48.0, n = 4 }, { x = 72.0, y = 52.0, n = 4 } } },
  { map = 1438, zone = "Teldrassil", chest = "Battered Chest", levels = "1-10", faction = "Alliance", spawns = 23,
    note = "Gnarlpine camps guard some chests. Pull one guard at a time.",
    stops = { { x = 55.7, y = 27.2, n = 4 }, { x = 43.9, y = 59.8, n = 4 }, { x = 33.9, y = 35.7, n = 3 } } },
  { map = 1411, zone = "Durotar", chest = "Battered Chest", levels = "1-10", faction = "Horde", spawns = 36,
    note = "The north chests sit near Skull Rock. Stay clear of the Burning Blade cave.",
    stops = { { x = 52.6, y = 9.4, n = 6 }, { x = 42.6, y = 38.8, n = 4 }, { x = 52.0, y = 25.3, n = 4 } } },
  { map = 1420, zone = "Tirisfal Glades", chest = "Battered Chest", levels = "1-10", faction = "Horde", spawns = 19,
    note = "Scarlet and Rot Hide camps guard some chests.",
    stops = { { x = 24.7, y = 59.8, n = 3 }, { x = 31.3, y = 62.2, n = 2 }, { x = 49.7, y = 35.7, n = 2 } } },
  { map = 1412, zone = "Mulgore", chest = "Battered Chest", levels = "1-10", faction = "Horde", spawns = 27,
    note = "Bristleback and Palemane camps guard some chests.",
    stops = { { x = 51.9, y = 53.6, n = 3 }, { x = 32.7, y = 32.3, n = 2 }, { x = 36.5, y = 65.0, n = 2 } } },
  { map = 1436, zone = "Westfall", chest = "Battered Chest", levels = "10-20", faction = "Alliance", spawns = 40,
    note = "Defias and Harvest Watchers guard many chests. Never fight two Defias at once below 15.",
    stops = { { x = 29.6, y = 47.3, n = 6 }, { x = 44.5, y = 70.2, n = 4 }, { x = 44.0, y = 23.4, n = 4 } } },
  { map = 1432, zone = "Loch Modan", chest = "Battered Chest", levels = "10-20", faction = "Alliance", spawns = 31,
    note = "Trogg and Stonesplinter camps guard some chests.",
    stops = { { x = 67.9, y = 65.9, n = 3 }, { x = 34.5, y = 27.2, n = 2 }, { x = 36.2, y = 93.8, n = 2 } } },
  { map = 1439, zone = "Darkshore", chest = "Battered Chest", levels = "10-20", faction = "Alliance", spawns = 25,
    note = "Greymist murlocs guard some chests along the coast.",
    stops = { { x = 60.3, y = 18.4, n = 5 }, { x = 56.3, y = 26.3, n = 3 }, { x = 34.8, y = 85.1, n = 2 } } },
  { map = 1413, zone = "The Barrens", chest = "Battered Chest", levels = "10-25", faction = "Horde", spawns = 38,
    note = "Kolkar centaur camps guard some chests. Fight on the camp edge.",
    stops = { { x = 53.9, y = 43.1, n = 4 }, { x = 64.3, y = 47.3, n = 4 }, { x = 45.3, y = 54.3, n = 3 } } },
  { map = 1433, zone = "Redridge Mountains", chest = "Solid Chest", levels = "15-25", faction = "Alliance", spawns = 26,
    note = "Black Dragon Whelps come in groups. Pull one at a time.",
    stops = { { x = 22.8, y = 15.0, n = 3 }, { x = 30.2, y = 10.0, n = 3 }, { x = 61.1, y = 57.4, n = 2 } } },
  { map = 1437, zone = "Wetlands", chest = "Solid Chest", levels = "20-30", faction = "Alliance", spawns = 40,
    note = "Crocolisks and Dragonmaw orcs guard some chests.",
    stops = { { x = 13.6, y = 38.2, n = 3 }, { x = 13.9, y = 34.8, n = 3 }, { x = 42.7, y = 32.2, n = 3 } } },
  { map = 1431, zone = "Duskwood", chest = "Solid Chest", levels = "20-30", faction = "Alliance", spawns = 52,
    note = "Watch for Stitches on the road and Mor'Ladim at Raven Hill.",
    stops = { { x = 34.9, y = 81.2, n = 4 }, { x = 22.0, y = 72.2, n = 3 }, { x = 81.9, y = 59.8, n = 3 } } },
  { map = 1424, zone = "Hillsbrad Foothills", chest = "Solid Chest", levels = "20-30", faction = "Both", spawns = 18,
    note = "Alliance: stay far from Tarren Mill and its level 55 Deathguards.",
    stops = { { x = 77.3, y = 38.8, n = 3 }, { x = 43.9, y = 28.2, n = 3 }, { x = 27.9, y = 72.8, n = 2 } } },
}

local function bandMin(levels)
  return tonumber(levels:match("^(%d+)")) or 1
end
local function bandMax(levels)
  return tonumber(levels:match("(%d+)$")) or 60
end

-- Routes for a level: those whose zone range covers the level, or is within 3 levels of it.
function T.ForLevel(level)
  local out = {}
  for _, r in ipairs(T.ROUTES) do
    if level >= bandMin(r.levels) - 3 and level <= bandMax(r.levels) + 3 then out[#out + 1] = r end
  end
  return out
end

function T.ByMap(mapID)
  local out = {}
  for _, r in ipairs(T.ROUTES) do
    if r.map == mapID then out[#out + 1] = r end
  end
  return out
end
