-- Data/LegacyChallenges.lua: the 12 Hardcore-only Legacy Points, from 1.60.2 PTR data (can change before launch).
-- kind: level (reach a level), selffound (reach a level in Self-Found), elite (solo kill + quest before a level cap).
-- cap is exclusive: "before level 40" means the challenge is missed once you reach 40 without it.
local _, ns = ...
local L = {}
ns.LegacyData = L

L.NOTE = "From 1.60.2 PTR data. Hardcore-only points can only be earned and spent on Hardcore."

L.CHALLENGES = {
  { id = "taste", kind = "level", name = "Just a Taste", level = 10, tip = "Reach level 10 on Hardcore." },
  { id = "standing", kind = "level", name = "Still Standing", level = 20, tip = "Reach level 20 on Hardcore." },
  { id = "odds", kind = "level", name = "Against the Odds", level = 30, tip = "Reach level 30 on Hardcore." },
  { id = "stubborn", kind = "level", name = "Too Stubborn to Die", level = 40, tip = "Reach level 40 on Hardcore." },
  { id = "defying", kind = "level", name = "Defying Death", level = 50, tip = "Reach level 50 on Hardcore." },

  { id = "rely", kind = "selffound", name = "No One to Rely On", level = 30, tip = "Reach level 30 in Self-Found." },
  { id = "alone", kind = "selffound", name = "Alone Against Death", level = 60, tip = "Reach level 60 in Self-Found." },

  { id = "bangalash", kind = "elite", name = "King of the Jungle", mob = "King Bangalash", mobLevel = 43,
    quest = "Big Game Hunter", zone = "Stranglethorn Vale", cap = 40, windowMin = 28, windowMax = 39,
    tip = "Two extra panthers join the fight and stay after a failed try. Opens after the Mastery chains." },
  { id = "kilgar", kind = "elite", name = "Behead the Overlord", mob = "Overlord Kilgar", mobLevel = 46,
    quest = "Bring Me His Head", zone = "Riverglades", cap = 46, windowMin = 38, windowMax = 45,
    tip = "Fast hits, a knockback and a stun charge, with ogres on the way in." },
  { id = "myzrael", kind = "elite", name = "Eldritch Binding", mob = "Myzrael", mobLevel = 44,
    quest = "Summoning the Princess", zone = "Arathi Highlands", cap = 48, windowMin = 30, windowMax = 47,
    tip = "She keeps summoning elementals. The summoning scroll is lost if the attempt fails." },
  { id = "maltorius", kind = "elite", name = "Death to the Overseer", mob = "Overseer Maltorius", mobLevel = 50,
    quest = "WANTED: Overseer Maltorius", zone = "Searing Gorge", cap = 48, windowMin = 45, windowMax = 47,
    tip = "Two elite guards stand next to him deep inside a cave." },
  { id = "frostwyrm", kind = "elite", name = "Soldier's Rest", mob = "Spectral Frostwyrm", mobLevel = 61,
    quest = "Soldier's Solace", zone = "Mount Hyjal", cap = 58, windowMin = 56, windowMax = 57,
    tip = "About 24,000 health. Its Frostbolt, Frostbolt Volley and Frost Breath can be interrupted." },
}

L.WARN_WITHIN = 3

-- Status of one challenge for a character.
-- checked: the player ticked it. selfFound: Self-Found is active.
-- Returns status, detail:
--   done     ticked by the player
--   reached  level milestone reached (tick it once you see the point)
--   missed   past the level cap without a tick
--   warning  within 3 levels of the cap
--   open     still available
--   locked   Self-Found challenge while Self-Found is not active
function L.Status(ch, level, checked, selfFound)
  level = level or 0
  if checked then return "done" end
  if ch.kind == "level" then
    if level >= ch.level then return "reached" end
    return "open", ch.level - level
  elseif ch.kind == "selffound" then
    if not selfFound then return "locked" end
    if level >= ch.level then return "reached" end
    return "open", ch.level - level
  end
  if level >= ch.cap then return "missed" end
  local left = ch.cap - level
  if left <= L.WARN_WITHIN then return "warning", left end
  return "open", left
end
