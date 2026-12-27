-- Data/SafeGear.lua: safe, easy gear and survival supplies by level band.
-- source: vendor | quest | craft | crate | dungeon | ah
--   vendor  Vendor            quest  Solo Quest        craft  Self-Craft
--   crate   Waylaid Crate     dungeon Dungeon (24h Lockout)   ah  AH / Trade (hidden in Self-Found)
-- armor: cloth | leather | mail | plate | any. Item names and required levels come from the
-- WoW: Forever 1.60.1 client item data; sources describe how the item is normally obtained.
local _, ns = ...
local G = {}
ns.SafeGear = G

G.BANDS = {
  { key = "1-15", min = 1, max = 15 },
  { key = "16-25", min = 16, max = 25 },
  { key = "26-35", min = 26, max = 35 },
  { key = "36-45", min = 36, max = 45 },
  { key = "46-55", min = 46, max = 55 },
  { key = "56-60", min = 56, max = 60 },
}

G.SOURCE_LABEL = {
  vendor = "Vendor", quest = "Solo Quest", craft = "Self-Craft", crate = "Waylaid Crate",
  dungeon = "Dungeon (24h Lockout)", ah = "AH / Trade",
}

G.LOCKOUT_NOTE = "Dungeons have a 24-hour lockout below level 60, and level 60 characters cannot enter lower-level dungeons with you. Plan each run; there are no carries."

G.ITEMS = {
  -- 1-15 ---------------------------------------------------------------------------
  { band = "1-15", name = "Linen Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid. Bandages heal 25% more since the December 1 hotfix; keep a stack on you." },
  { band = "1-15", name = "Minor Healing Potion", source = "vendor", armor = "any", kind = "supply",
    tip = "Sold by general goods and alchemy vendors. Put one on your action bar early." },
  { band = "1-15", name = "Scroll of Protection", source = "vendor", armor = "any", kind = "supply",
    tip = "Vendor scroll. A small armor boost before a cave or a camp pull." },
  { band = "1-15", name = "Novice Ardent's Sash", source = "craft", armor = "cloth", kind = "gear",
    tip = "Tailoring trainer recipe, level 10. Healing cloth; fine for Self-Found." },
  { band = "1-15", name = "Novice Arcanist's Sash", source = "craft", armor = "cloth", kind = "gear",
    tip = "Tailoring trainer recipe, level 10. Damage cloth; fine for Self-Found." },
  { band = "1-15", name = "Pristine Boots", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 12 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "1-15", name = "Shadow Boots", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 12 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "1-15", name = "Shining Boots", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 12 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "1-15", name = "Green quest rewards for your armor type", source = "quest", armor = "any", kind = "gear",
    tip = "Pick solo quests with a gear reward you can use, and take the reward with Stamina." },
  { band = "1-15", name = "White vendor weapons and armor", source = "vendor", armor = "any", kind = "gear",
    tip = "Weapon and armor vendors sell plain upgrades. Cheap, safe, and open to Self-Found." },

  -- 16-25 --------------------------------------------------------------------------
  { band = "16-25", name = "Wool Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid. Bandage between pulls instead of eating when time matters." },
  { band = "16-25", name = "Healing Potion", source = "vendor", armor = "any", kind = "supply",
    tip = "Level 12. Vendor or alchemy. Keep two or more on your action bar." },
  { band = "16-25", name = "Swiftness Potion", source = "craft", armor = "any", kind = "supply",
    tip = "Alchemy. A short speed boost to escape a bad pull or a roaming elite." },
  { band = "16-25", name = "Target Dummy", source = "craft", armor = "any", kind = "supply",
    tip = "Engineering. Drops a dummy that pulls enemies off you while you run." },
  { band = "16-25", name = "Free Action Potion", source = "craft", armor = "any", kind = "supply",
    tip = "Level 20, alchemy. Breaks and blocks stuns and roots, such as Defias nets." },
  { band = "16-25", name = "Spidersilk Boots", source = "craft", armor = "cloth", kind = "gear",
    tip = "Tailoring trainer recipe, level 20." },
  { band = "16-25", name = "Pristine Circlet", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 20 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "16-25", name = "Shadow Circlet", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 20 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "16-25", name = "Shining Circlet", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 20 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "16-25", name = "Pristine Gown", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 22 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "16-25", name = "Pristine Leggings", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 25 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "16-25", name = "Dungeon blues for your armor type", source = "dungeon", armor = "any", kind = "gear",
    tip = "Deadmines, Wailing Caverns, Shadowfang Keep. Go with a group near your level." },
  { band = "16-25", name = "Auction House greens 'of the Bear' or 'of the Owl'", source = "ah", armor = "any", kind = "gear",
    tip = "Stamina suffixes add survival. Not available in Self-Found." },

  -- 26-35 --------------------------------------------------------------------------
  { band = "26-35", name = "Silk Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid. Restock before long trips away from town." },
  { band = "26-35", name = "Greater Healing Potion", source = "vendor", armor = "any", kind = "supply",
    tip = "Level 21. Vendor or alchemy." },
  { band = "26-35", name = "Heavy Silk Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid. Stronger bandage for the mid levels." },
  { band = "26-35", name = "Gilded Slippers", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 30 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "26-35", name = "Black Slippers", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 30 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "26-35", name = "Dungeon blues for your armor type", source = "dungeon", armor = "any", kind = "gear",
    tip = "Scarlet Monastery, Razorfen Kraul, Gnomeregan. One run per 24 hours below 60." },
  { band = "26-35", name = "Solo quest rewards with Stamina", source = "quest", armor = "any", kind = "gear",
    tip = "Prefer rewards with Stamina over pure damage stats on Hardcore." },

  -- 36-45 --------------------------------------------------------------------------
  { band = "36-45", name = "Mageweave Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid." },
  { band = "36-45", name = "Superior Healing Potion", source = "vendor", armor = "any", kind = "supply",
    tip = "Level 35. Vendor or alchemy." },
  { band = "36-45", name = "Restorative Potion", source = "craft", armor = "any", kind = "supply",
    tip = "Level 32, alchemy. Clears magic, curse, poison and disease effects." },
  { band = "36-45", name = "Gilded Handwraps", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 35 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "36-45", name = "Gilded Cord", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 40 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "36-45", name = "Dungeon blues for your armor type", source = "dungeon", armor = "any", kind = "gear",
    tip = "Uldaman, Razorfen Downs, Scarlet Monastery Cathedral. One run per 24 hours below 60." },
  { band = "36-45", name = "Auction House gear with Stamina", source = "ah", armor = "any", kind = "gear",
    tip = "Compare with vendor and quest gear first. Not available in Self-Found." },

  -- 46-55 --------------------------------------------------------------------------
  { band = "46-55", name = "Heavy Mageweave Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid." },
  { band = "46-55", name = "Major Healing Potion", source = "vendor", armor = "any", kind = "supply",
    tip = "Level 45. Vendor or alchemy." },
  { band = "46-55", name = "Limited Invulnerability Potion", source = "craft", armor = "any", kind = "supply",
    tip = "Level 45, alchemy. A few seconds of immunity to physical damage to escape a melee pack." },
  { band = "46-55", name = "Light of Elune", source = "quest", armor = "any", kind = "supply",
    tip = "Alliance quest item from Darkshore. Keeps for an emergency later in the game." },
  { band = "46-55", name = "Gilded Waistcord", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 47 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "46-55", name = "Gilded Gloves", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 50 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "46-55", name = "Gilded Sandals", source = "crate", armor = "cloth", kind = "gear",
    tip = "Level 50 cloth. Merchant's Favor pattern from Waylaid Crate turn-ins." },
  { band = "46-55", name = "Dungeon blues for your armor type", source = "dungeon", armor = "any", kind = "gear",
    tip = "Zul'Farrak, Maraudon, Sunken Temple. Enemies in level 50+ dungeons deal 10% more damage." },

  -- 56-60 --------------------------------------------------------------------------
  { band = "56-60", name = "Runecloth Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid." },
  { band = "56-60", name = "Heavy Runecloth Bandage", source = "craft", armor = "any", kind = "supply",
    tip = "First Aid, level 58." },
  { band = "56-60", name = "Major Healing Potion", source = "vendor", armor = "any", kind = "supply",
    tip = "Keep a full stack before elite quests and dungeon runs." },
  { band = "56-60", name = "Dungeon blues for your armor type", source = "dungeon", armor = "any", kind = "gear",
    tip = "Blackrock Depths, Dire Maul, Stratholme, Scholomance. Go with a group you trust." },
  { band = "56-60", name = "Solo quest rewards with Stamina", source = "quest", armor = "any", kind = "gear",
    tip = "Finish safer solo quests before elite ones." },
}

-- Armor worn by each class while leveling. Hunters and Shamans start in leather and can wear mail from 40.
function G.ArmorFor(class, level)
  if class == "MAGE" or class == "PRIEST" or class == "WARLOCK" then return "cloth" end
  if class == "ROGUE" or class == "DRUID" then return "leather" end
  if class == "HUNTER" or class == "SHAMAN" then return (level or 0) >= 40 and "mail" or "leather" end
  if class == "WARRIOR" or class == "PALADIN" then return (level or 0) >= 40 and "plate" or "mail" end
  return nil
end

function G.BandFor(level)
  level = level or 1
  for _, b in ipairs(G.BANDS) do
    if level >= b.min and level <= b.max then return b.key end
  end
  return "56-60"
end

-- opts: band (key or nil = all), armor (cloth/leather/mail/plate or nil = all), selfFound (bool), kind (gear/supply or nil)
function G.List(opts)
  opts = opts or {}
  local out = {}
  for _, it in ipairs(G.ITEMS) do
    local ok = true
    if opts.band and it.band ~= opts.band then ok = false end
    if ok and opts.armor and it.armor ~= "any" and it.armor ~= opts.armor then ok = false end
    if ok and opts.selfFound and it.source == "ah" then ok = false end
    if ok and opts.kind and it.kind ~= opts.kind then ok = false end
    if ok then out[#out + 1] = it end
  end
  return out
end
