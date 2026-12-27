# Hardcore Adventurer's Bible (WoW: Forever) v1.0.0
*I gotta HAB it.* Type `/hab` in game to open it.

**A survival field guide for WoW: Forever Hardcore.** Plan your run before you pull: pick your ruleset, find safe gear and supplies, read a short danger briefing for each zone, follow curated treasure chest routes, and track all 12 Hardcore-only Legacy Points, including the solo elites you lose forever if you out-level them.

Hardcore Adventurer's Bible is a separate addon from Dwarf Explorer's Bible. It has no professions, alts or auction price features, and it stays quiet: nothing is printed on login.

## Commands

| Command | What it does |
| --- | --- |
| `/hab` | Open or close the window |
| `/hab setup` | Setup: ruleset, briefings, map pins |
| `/hab gear` | Safe & Easy Gear |
| `/hab dangers` | Zone Danger Briefings |
| `/hab treasure` | Treasure routes |
| `/hab legacy` | Hardcore Legacy tracker |
| `/hab ruleset auto` | Detect Self-Found automatically |
| `/hab ruleset standard` | Standard Hardcore |
| `/hab ruleset selffound` | Self-Found |
| `/hab reset` | Reset the window position |

Press `Escape` to close the window.

## Features

### Setup and ruleset
- A three-way switch in the header: **Auto**, **Standard**, **Self-Found**.
- **Auto** uses `C_PlayerInfo.IsUnitSelfFound` on 1.60.2. Without it, Auto reads the Self-Found Adventurer buff outside combat. If neither can answer, Auto uses your last manual choice.
- One-click switches for zone danger briefings and world map treasure pins.

### Safe & Easy Gear
- Level bands 1-15, 16-25, 26-35, 36-45, 46-55 and 56-60, with **My Level** / **All Levels** and armor filters.
- Every pick has a source badge: **Vendor**, **Solo Quest**, **Self-Craft**, **Waylaid Crate**, **Dungeon (24h Lockout)** or **AH / Trade**.
- In Self-Found, **AH / Trade** picks are hidden.
- Survival supplies such as Target Dummy, Swiftness Potion, Free Action Potion, Limited Invulnerability Potion, Light of Elune and bandages.
- A reminder that dungeons have a 24-hour lockout below level 60, and that level 60 characters cannot enter lower-level dungeons with you.

### Zone Danger Briefings
- Curated danger spots: caves, roaming elites, faction guards, falls and deep water, with map coordinates and survival tips.
- Entering a dangerous zone shows one small banner, once per zone. **Got it** closes it, **Mute zone** stops it for that zone, **Details** opens the Dangers tab.
- No banner inside instances.
- **Pin** puts the built-in map waypoint on a danger spot.

### Treasure routes
- Curated routes for Battered Chests and Solid Chests, which anyone can open.
- **Pin** sets a map waypoint, and subtle pins appear on the world map (can be turned off).

### Hardcore Legacy tracker
- All 12 Hardcore-only Legacy Points: 5 leveling, 2 Self-Found and 5 solo elites.
- Leveling points light up when you reach the level. Tick **Done** to record a point.
- Solo elites show their level cap. A warning appears within 3 levels of the cap, and the challenge is marked missed once you pass the cap without ticking it.
- Shows your Legacy level when `C_LegacySystem.GetCurrentLegacyPoints` is available (1.60.2).

## About the data

- The 12 Hardcore Legacy Points come from 1.60.2 PTR data and may change before Hardcore launches on February 4, 2027.
- Death figures in the danger briefings are **Classic reference** numbers from Classic Hardcore death trackers. Forever Hardcore has no death history yet, and outdoor enemies in Forever deal 20% more damage.
- Chest spawn points are **Classic reference** positions shown on Forever's zone maps. They have not been confirmed in Forever, so treat them as places to look.
- Danger spot positions for the Classic zones come from Classic world data placed on Forever's maps. The new Forever zones have no Hardcore death data yet.

## Hardcore safety

- Opening, closing and moving the window wait until combat ends if you are in combat.
- Dragging stops as soon as combat starts.
- No edit boxes, no keyboard focus changes, and no per-frame updates while idle.
- No `C_Navigation` calls.

## Install

Copy the `HardcoreAdventurersBible` folder into `World of Warcraft/_forever_/Interface/AddOns/`.

## Development

`sh tests/run.sh [wow-ui-source] [wow-ui-source 1.60.2]` runs syntax checks, luacheck, the mock-client tests and the API check.

## License

MIT. See [LICENSE](LICENSE).

World of Warcraft is a trademark of Blizzard Entertainment.
