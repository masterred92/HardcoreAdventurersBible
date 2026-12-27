-- Data/DangerZones.lua: zone danger briefings. Coordinates are on Forever's zone maps.
-- Classic zones: positions come from Classic world data placed on Forever's maps (Classic reference).
-- New Forever zones (Riverglades, Shen'dralas, Mount Hyjal): positions from Forever world data; no
-- Hardcore death history exists for them yet.
-- Death counts and shares are Classic Hardcore community death-tracker numbers (Classic reference).
local _, ns = ...
local D = {}
ns.DangerZones = D

D.REFERENCE_NOTE = "Classic reference: death figures are from Classic Hardcore trackers. Forever Hardcore has no death history yet, and outdoor enemies in Forever deal 20% more damage."

D.ZONES = {
  { map = 1429, name = "Elwynn Forest", levels = "1-10",
    summary = "Kobold mines and Hogger's gnolls.",
    tip = "Do the mines at level 8 or higher and pull kobolds out one at a time.",
    spots = {
      { name = "Fargodeep Mine", x = 40.8, y = 79.6, level = "5-7", tip = "Kobold Tunnelers and Miners in tight tunnels. Pull one at a time back to the entrance." },
      { name = "Jasperlode Mine", x = 62.0, y = 53.3, level = "5-7", tip = "Same kobold danger. Never run deeper with adds behind you." },
      { name = "Hogger, Forest's Edge", x = 26.0, y = 90.0, level = "11 elite", tip = "Gnoll elite among his pack. Group up for him or stay away." },
    } },
  { map = 1426, name = "Dun Morogh", levels = "1-10",
    summary = "Wendigo cave, two level 11 elites, mountain falls.",
    tip = "Watch the Wendigo cave mouth and avoid shortcut jumps off cliffs.",
    spots = {
      { name = "Old Icebeard, Wendigo cave", x = 38.5, y = 54.2, level = "11 elite", tip = "Patrols by the cave. Do Wendigo quests from the entrance outward." },
      { name = "Vagash", x = 62.6, y = 46.0, level = "11 elite", tip = "Elite walking a short path. Check before you pull nearby." },
    } },
  { map = 1411, name = "Durotar", levels = "1-10",
    summary = "Skull Rock casters and Voidwalkers.",
    tip = "Enter Skull Rock at level 11 or later and clear slowly.",
    spots = {
      { name = "Skull Rock", x = 53.0, y = 9.5, level = "9-14", tip = "Burning Blade casters, Voidwalker Minions and Gazz'uz. Never chase into the back." },
    } },
  { map = 1438, name = "Teldrassil", levels = "1-10",
    summary = "Lord Melenas in the Fel Rock cave.",
    tip = "Pull from the cave entrance; go at level 9 or with a partner.",
    spots = {
      { name = "Fel Rock", x = 51.8, y = 50.4, level = "8", tip = "Lord Melenas with adds in a small cave." },
    } },
  { map = 1420, name = "Tirisfal Glades", levels = "1-10",
    summary = "Cursed Darkhounds come in groups.",
    tip = "Pull one Darkhound at a time and keep an escape path open." },
  { map = 1412, name = "Mulgore", levels = "1-10",
    summary = "Quietest starting zone; watch for the rare Snagglespear.",
    tip = "Check the level of any rare before you pull it." },
  { map = 1436, name = "Westfall", levels = "10-20",
    summary = "Defias Trappers, Pillagers and Harvest Watchers.",
    tip = "Never fight two Defias at once below level 15; break line of sight on Pillagers.",
    spots = {
      { name = "Westfall farms", x = 45.0, y = 37.0, level = "12-15", tip = "Trappers net you in place; Harvest Watchers hit hard." },
      { name = "Defias Pillagers", x = 30.5, y = 47.0, level = "12-15", tip = "Fireballs from range. Break line of sight behind hills or walls." },
    } },
  { map = 1421, name = "Silverpine Forest", levels = "10-20",
    summary = "Son of Arugal, a level 25 elite, and cliff falls.",
    tip = "Check the map near Pyrewood Village and in the north; stay off cliff edges.",
    spots = {
      { name = "Son of Arugal", x = 47.3, y = 34.0, level = "24-25 elite", tip = "Worgen elite with several spawn spots, one walking a path." },
      { name = "Son of Arugal (north)", x = 38.1, y = 15.2, level = "24-25 elite", tip = "Walks a path in the north of the zone." },
      { name = "Son of Arugal (south)", x = 45.0, y = 79.6, level = "24-25 elite", tip = "Southern spawn spot." },
    } },
  { map = 1413, name = "The Barrens", levels = "10-25",
    summary = "Kolkar centaur packs and rare elites in the north.",
    tip = "Fight on the edge of centaur camps and keep an escape line open.",
    spots = {
      { name = "Kolkar camp (north)", x = 45.0, y = 23.5, level = "12-16", tip = "Centaur packs standing close together, with hounds." },
      { name = "Stagnant Oasis", x = 55.0, y = 41.5, level = "12-16", tip = "Centaur packs. Pull singles from the edge." },
      { name = "Sister Rathtalon", x = 39.5, y = 15.0, level = "19 rare elite", tip = "Walks paths through low-level quest areas." },
      { name = "Takk the Leaper", x = 60.0, y = 8.5, level = "19 rare elite", tip = "Walks paths in the north Barrens." },
      { name = "The Crossroads", x = 53.0, y = 30.5, level = "40 guards", tip = "Alliance: leave the road well before the town." },
    } },
  { map = 1432, name = "Loch Modan", levels = "10-20",
    summary = "Stonesplinter Seers in the trogg caves.",
    tip = "Pull troggs out of caves one at a time." },
  { map = 1439, name = "Darkshore", levels = "10-20",
    summary = "Greymist Coastrunners along the beaches.",
    tip = "Watch for murloc runners calling friends; fight near the shore edge, not in the water." },
  { map = 1433, name = "Redridge Mountains", levels = "15-25",
    summary = "Black Dragon Whelps in groups and Blackrock elites.",
    tip = "Pull whelps one at a time; the Blackrock camp is a group quest.",
    spots = {
      { name = "Bellygrub", x = 10.6, y = 49.3, level = "24", tip = "A level 24 boar among level 16-17 boars west of Lakeshire. Read levels before pulling." },
      { name = "Blackrock camp, Gath'Ilzogg", x = 61.0, y = 57.0, level = "20-26 elite", tip = "Elite camp around an elite quest boss. Group of three or skip." },
    } },
  { map = 1431, name = "Duskwood", levels = "20-30",
    summary = "Stitches and Mor'Ladim, two roaming level 35 elites.",
    tip = "Watch the road and the Raven Hill cemetery before you travel.",
    spots = {
      { name = "Mor'Ladim, Raven Hill Cemetery", x = 17.5, y = 40.0, level = "35 elite", tip = "Walks a loop through the graveyard. Watch his loop before entering." },
      { name = "Stitches, Duskwood road", x = 28.0, y = 32.0, level = "35 elite", tip = "A quest event sends him walking the main road to Darkshire. Leave the road if you see him." },
    } },
  { map = 1437, name = "Wetlands", levels = "20-30",
    summary = "Crocolisks, Dragonmaw orcs and Dark Iron elite camps.",
    tip = "Stay on the north road past the Dark Iron camps.",
    spots = {
      { name = "Dark Iron camps, north road", x = 54.0, y = 22.0, level = "27-31 elite", tip = "Elite dwarves next to the road to Arathi. Ride past." },
    } },
  { map = 1440, name = "Ashenvale", levels = "20-30",
    summary = "Befouled Water Elementals and faction town guards.",
    tip = "Ride around the other faction's town.",
    spots = {
      { name = "Astranaar", x = 35.5, y = 50.5, level = "40 guards", tip = "Horde: ride around it." },
      { name = "Splintertree Post", x = 73.5, y = 62.5, level = "40 guards", tip = "Alliance: ride around it." },
    } },
  { map = 1424, name = "Hillsbrad Foothills", levels = "20-30",
    summary = "Tarren Mill Deathguards and cliff falls.",
    tip = "Alliance: give Tarren Mill a wide berth. Horde: same for Southshore.",
    spots = {
      { name = "Tarren Mill", x = 62.5, y = 22.5, level = "55 guards", tip = "Level 55 Deathguards next to the main road." },
      { name = "Southshore", x = 50.0, y = 55.5, level = "55 guards", tip = "Alliance town guards next to the main road." },
    } },
  { map = 1442, name = "Stonetalon Mountains", levels = "15-27",
    summary = "Besseleth, an elite spider quest target.",
    tip = "Group up for Besseleth or skip the quest.",
    spots = {
      { name = "Besseleth", x = 53.5, y = 73.0, level = "21 elite", tip = "Elite spider quest target." },
    } },
  { map = 1417, name = "Arathi Highlands", levels = "30-40",
    summary = "Witherbark trolls, the Syndicate and faction town guards.",
    tip = "Ride around the other faction's town at the crossroads.",
    spots = {
      { name = "Refuge Pointe", x = 46.0, y = 47.5, level = "41-50 guards", tip = "Horde: ride around it." },
      { name = "Hammerfall", x = 73.5, y = 33.5, level = "41-50 guards", tip = "Alliance: ride around it." },
    } },
  { map = 1416, name = "Alterac Mountains", levels = "30-40",
    summary = "Dalaran Shield Guards and the dragon Narillasanz.",
    tip = "Keep an eye on the sky and an escape route ready.",
    spots = {
      { name = "Narillasanz", x = 54.0, y = 48.0, level = "44 rare elite", tip = "Dragon flying a long path across the zone." },
    } },
  { map = 1434, name = "Stranglethorn Vale", levels = "30-45",
    summary = "Kurzen camps, the Mosh'Ogg ogres and Grom'gol guards.",
    tip = "Alliance: pass well away from Grom'gol Base Camp.",
    spots = {
      { name = "Mosh'Ogg Ogre Mound", x = 49.5, y = 28.0, level = "41-45 elite", tip = "Ogre elite camp; the Mosh'Ogg Butcher walks nearby. Group only." },
      { name = "Grom'gol Base Camp", x = 32.0, y = 28.0, level = "55 guards", tip = "Horde guards beside the main north-south road." },
    } },
  { map = 1441, name = "Thousand Needles", levels = "25-35",
    summary = "Falls from the mesas: about 40% of Classic Hardcore deaths here.",
    tip = "Use the lifts and paths, never take the short way down.",
    spots = {
      { name = "Mesa edges", x = 45.0, y = 50.0, level = "25-35", tip = "Most deaths here are falls. Wait for lifts to stop." },
    } },
  { map = 1443, name = "Desolace", levels = "30-40",
    summary = "Centaur villages and patrolling giants.",
    tip = "Clear one edge of a centaur village; Magram respawns faster since November 25.",
    spots = {
      { name = "Magram Village", x = 70.5, y = 74.5, level = "32-38", tip = "Centaur packs. Do not push into the middle." },
      { name = "Gelkis Village", x = 37.5, y = 88.0, level = "32-38", tip = "Centaur packs." },
      { name = "Deepstrider Giant", x = 66.3, y = 32.8, level = "38-40 elite", tip = "Walks paths across the open zone. Walk away early." },
      { name = "Deepstrider Searcher", x = 32.1, y = 24.7, level = "38-40 elite", tip = "Walks paths across the open zone." },
    } },
  { map = 1445, name = "Dustwallow Marsh", levels = "35-45",
    summary = "Coral Sharks, elite sharks off the coast.",
    tip = "Stay out of deep water along the coast.",
    spots = {
      { name = "Coastal waters", x = 71.0, y = 49.0, level = "46-47 elite", tip = "Elite sharks in the water." },
    } },
  { map = 1418, name = "Badlands", levels = "35-45",
    summary = "Zaricotl, a level 55 rare elite.",
    tip = "Scan for Zaricotl before crossing open ground.",
    spots = {
      { name = "Zaricotl", x = 56.1, y = 61.7, level = "55 rare elite", tip = "Wanders near its spawn spots (also 35.4, 66.5 and 34.5, 53.7)." },
    } },
  { map = 1446, name = "Tanaris", levels = "40-50",
    summary = "Wastewander packs with casters.",
    tip = "Pull singles from the edge of the camps.",
    spots = {
      { name = "Wastewander camps", x = 62.0, y = 32.0, level = "40-45", tip = "Thieves, rogues, assassins and shadow mages in packs." },
    } },
  { map = 1427, name = "Searing Gorge", levels = "43-50",
    summary = "Overseer Maltorius and lava.",
    tip = "Stay off lava edges; Maltorius has two elite guards in a cave." },
  { map = 1449, name = "Un'Goro Crater", levels = "48-55",
    summary = "Devilsaurs and King Mosh roam the crater.",
    tip = "Learn the patrol paths and watch behind you.",
    spots = {
      { name = "Devilsaur patrols", x = 52.0, y = 42.0, level = "54-56 elite", tip = "Six devilsaurs on patrol paths." },
      { name = "King Mosh", x = 35.3, y = 36.0, level = "60 rare elite", tip = "Rare elite on a long loop." },
    } },
  { map = 1428, name = "Burning Steppes", levels = "50-58",
    summary = "Patrolling drakes and Black Dragonspawn.",
    tip = "Watch the sky; about 29% of Classic Hardcore deaths here were to the world." },
  { map = 1425, name = "The Hinterlands", levels = "40-50",
    summary = "Vilebranch elite guards and cliffs.",
    tip = "Elite quest targets lead the deaths here. Group up or skip." },
  { map = 1452, name = "Winterspring", levels = "55-60",
    summary = "Elite giants and demons on the road into Mount Hyjal.",
    tip = "Come mounted at 57 or later and ride through without stopping.",
    spots = {
      { name = "Frostwhisper Gorge", x = 62.0, y = 69.0, level = "59-61 elite", tip = "Elite giants on the road." },
      { name = "Darkwhisper Gorge", x = 58.0, y = 82.0, level = "59-61 elite", tip = "Elite demons on the road into Mount Hyjal." },
    } },
  { map = 1456, name = "Thunder Bluff", levels = "City",
    summary = "Falls from the lifts.",
    tip = "Wait for the lift to stop before stepping on or off." },
  { map = 1458, name = "Undercity", levels = "City",
    summary = "Falls from the elevators.",
    tip = "Wait for the elevator; do not jump down shafts." },
  { map = 2548, name = "Riverglades", levels = "New zone",
    summary = "New Forever zone with many elites; no Hardcore death data yet.",
    tip = "Level here with an extra level of margin.",
    spots = {
      { name = "Ghostmaw", x = 53.5, y = 57.0, level = "42 elite", tip = "Wide roamer across the middle of the zone." },
      { name = "Gul'gash", x = 79.0, y = 37.0, level = "49 rare elite", tip = "Roams the east side, six levels above the zone's top." },
      { name = "Twilight's Shroud, Overlord Kilgar", x = 34.0, y = 44.0, level = "45-46 elite", tip = "Elite finale area full of ogres." },
    } },
  { map = 2652, name = "Shen'dralas", levels = "New zone",
    summary = "New Forever zone; no Hardcore death data yet.",
    tip = "Level here with an extra level of margin.",
    spots = {
      { name = "Corpsefeeder", x = 54.0, y = 33.0, level = "45 elite", tip = "Roams the northern valleys." },
    } },
  { map = 2482, name = "Mount Hyjal", levels = "New zone",
    summary = "New Forever zone with level 56-61 elites; no Hardcore death data yet.",
    tip = "Level here with an extra level of margin.",
    spots = {
      { name = "Sunderbark", x = 63.0, y = 74.5, level = "56 elite", tip = "Roams the Tainted Foothills, the first area you reach." },
      { name = "Spectral Frostwyrms, Mourning's Rest", x = 27.0, y = 52.0, level = "61 elite", tip = "Legacy challenge target. Interrupt its frost spells." },
    } },
}

local byMap, byName = {}, {}
for _, z in ipairs(D.ZONES) do
  byMap[z.map] = z
  byName[z.name] = z
end

function D.ByMap(mapID) return mapID and byMap[mapID] or nil end
function D.ByName(name) return name and byName[name] or nil end

-- Finds the zone for the player's current map, falling back to the zone name.
function D.Current(mapID, zoneName)
  return D.ByMap(mapID) or D.ByName(zoneName)
end
