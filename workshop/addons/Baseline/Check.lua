-- What should be up, and whether it is. Only ever reads between fights, and asks the game first whether it may.
local _, A = ...
local U = A.UI
local P = A.Plain
local C = {}
A.C = C
-- own buffs per class. one = any of these is fine, the first one you know is offered. Found by name, so every rank counts.
C.CLASS = {
  WARRIOR = { { "shout", "Battle Shout", { 6673 }, raid = true } },
  PRIEST = { { "inner", "Inner Fire", { 588 } }, { "fort", "Fortitude", { 21562, 1243 }, group = true }, { "spirit", "Divine Spirit", { 27681, 14752 }, group = true }, { "shadow", "Shadow Protection", { 27683, 976 }, group = true, off = true } },
  MAGE = { { "armor", "Armor", { 6117, 7302, 168 } }, { "int", "Intellect", { 23028, 1459 }, group = true } },
  DRUID = { { "mark", "Mark of the Wild", { 21849, 1126 }, group = true }, { "thorns", "Thorns", { 467 } }, { "omen", "Omen of Clarity", { 16864 } } },
  PALADIN = { { "bless", "A blessing", { 20217, 19740, 19742, 20911, 1022, 19977, 1038, 25782, 25894, 25898, 25899, 25890, 25895 } }, { "aura", "An aura", { 465, 7294, 19746, 20218, 19876, 19888, 19891 } } },
  WARLOCK = { { "armor", "Armor", { 706, 687 } } },
  HUNTER = { { "aspect", "An aspect", { 13165, 13163, 20043 } }, { "true", "Trueshot Aura", { 19506 } } },
  SHAMAN = { { "shield", "Lightning Shield", { 324 } }, { "main", "Weapon buff", { 8232, 8024, 8017, 8033 }, hand = 16 } },
  ROGUE = {},
}
-- what others give: only for the list at a ready check
C.RAID = { { "PRIEST", "Fortitude", { 21562, 1243 } }, { "PRIEST", "Divine Spirit", { 27681, 14752 } }, { "MAGE", "Intellect", { 23028, 1459 } }, { "DRUID", "Mark of the Wild", { 21849, 1126 } } }
local FOOD = 19705                                    -- (the name of every "well fed" buff)
function C.May()
  if InCombatLockdown() then return false end
  if C_Secrets and C_Secrets.ShouldAurasBeSecret then local ok, s = pcall(C_Secrets.ShouldAurasBeSecret); if not ok or A.Secret(s) or s then return false end end
  return true
end
-- name -> seconds left (or true when it has no end), for one player. nil = can't be read
function C.Auras(unit, into)
  wipe(into)
  for i = 1, 60 do
    local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, "HELPFUL")
    if not ok then return nil end
    if not a then break end
    local n = P(a.name)
    if n then local e = P(a.expirationTime, 0); into[n] = e and e > 0 and e - GetTime() or true end
  end
  return into
end
local mine = {}
local function best(ids)                               -- first of the list this character knows, in its highest rank
  for _, id in ipairs(ids) do local n = C_Spell.GetSpellName(id); local i = n and C_Spell.GetSpellInfo(n); if i and (C_SpellBook.IsSpellKnown(i.spellID)) then return i.spellID, n end end
end
C.Best = best
local function where() local _, k = IsInInstance(); if k == "party" then return "dungeon" elseif k == "raid" then return "raid" end return "world" end
C.Where = where
local function left(auras, names) local got; for _, n in ipairs(names) do local v = n and auras[n]; if v == true then return true elseif v and (not got or v > got) then got = v end end return got end
local groupA = {}
local function members()
  local o, n = {}, GetNumGroupMembers()
  for i = 1, IsInRaid() and n or n - 1 do local u = (IsInRaid() and "raid" or "party") .. i; if UnitExists(u) and P(UnitIsConnected(u), true) and not P(UnitIsDeadOrGhost(u), false) and not P(UnitIsUnit(u, "player"), false) then o[#o + 1] = u end end
  return o
end
-- players who lack one of these, and how many couldn't be looked at
function C.Lacking(ids)
  local names, lack, dark = {}, {}, 0
  for _, id in ipairs(ids) do names[#names + 1] = C_Spell.GetSpellName(id) end
  for _, u in ipairs(members()) do
    if P(UnitIsVisible(u), true) == false then dark = dark + 1
    elseif not C.Auras(u, groupA) then dark = dark + 1
    elseif not left(groupA, names) then lack[#lack + 1] = u end
  end
  return lack, dark
end
local function weapon(hand)
  local e1, e2 = C_PaperDollInfo.GetTemporaryEnchantmentInfo(16), C_PaperDollInfo.GetTemporaryEnchantmentInfo(17)
  local m, ms, o, os = e1 ~= nil, e1 and e1.remainingTimeMs, e2 ~= nil, e2 and e2.remainingTimeMs
  if hand == 16 then return P(m) and P(ms, 0) / 1000 or nil end
  return P(o) and P(os, 0) / 1000 or nil
end
local function item(id, l)
  local use = C_Item.GetItemSpell(id)
  return l and use and l[use]
end
-- the whole list: { key, name, icon, left (seconds / true / nil), state = "ok" / "soon" / "gone", spell / item / slot, unit, n (how many lack it), have (how many carried) }
function C.List()
  if not C.May() then return nil end
  local d, w, out = A.db, where(), {}
  if not C.Auras("player", mine) then return nil end
  local soon = d.soon * 60
  local function add(e)
    if d.skip[e.key] then return end
    e.state = e.n and e.n > 0 and "gone" or not e.left and "gone" or e.left ~= true and e.left < soon and "soon" or "ok"
    out[#out + 1] = e
  end
  local _, class = UnitClass("player")
  for _, b in ipairs(C.CLASS[class] or {}) do
    local on = d.own[b[1]]; if on == nil then on = not b.off end
    if on and d.where.own[w] then
      local id, name = best(b[3])
      if id then
        local e = { key = b[1], name = b[2], icon = C_Spell.GetSpellTexture(id), spell = id }
        if b.hand then e.left = weapon(b.hand); e.slot = nil else local names = {}; for _, q in ipairs(b[3]) do names[#names + 1] = C_Spell.GetSpellName(q) end e.left = left(mine, names) end
        if b.group and d.group and GetNumGroupMembers() > 0 then
          local lack, dark = C.Lacking(b[3])
          e.n, e.dark, e.who = #lack, dark, lack
          if e.left and #lack > 0 then e.unit = lack[1] end
        end
        add(e)
      end
    end
  end
  for _, s in ipairs(d.spells) do local id, name = best({ s }); if id and d.where.own[w] then add({ key = "s" .. s, name = name, icon = C_Spell.GetSpellTexture(id), spell = id, left = mine[name] }) end end
  -- things from your bags: food, elixirs, flasks, oils and poisons, as you put them on your list
  for _, t in ipairs(d.items) do
    local kind = t.kind
    if d.where[kind] and d.where[kind][w] then
      local have = C_Item.GetItemCount(t.id)
      local e = { key = "i" .. t.id .. (t.hand or ""), name = C_Item.GetItemNameByID(t.id) or "Item " .. t.id, icon = C_Item.GetItemIconByID(t.id), item = t.id, have = have, kind = kind }
      if kind == "food" then e.left = left(mine, { C_Spell.GetSpellName(FOOD) }) elseif kind == "weapon" then e.slot = t.hand or 16; e.left = weapon(e.slot); if e.slot == 17 and not GetInventoryItemID("player", 17) then e = nil end else e.left = item(t.id, mine) end
      if e then add(e) end
    end
  end
  if d.pet and (class == "HUNTER" or class == "WARLOCK") and d.where.own[w] and not UnitExists("pet") then local id = best(class == "HUNTER" and { 883 } or { 688, 697, 712, 691 }); if id then add({ key = "pet", name = "Your pet", icon = C_Spell.GetSpellTexture(id), spell = id }) end end
  return out
end
-- the extra one: how far your supplies go
function C.Supplies()
  local o = {}
  for _, t in ipairs(A.db.items) do local n = C_Item.GetItemCount(t.id); o[#o + 1] = { id = t.id, name = C_Item.GetItemNameByID(t.id) or "Item " .. t.id, n = n, low = n <= A.db.low, hours = n * (t.kind == "food" and 15 or t.kind == "flask" and 120 or t.kind == "weapon" and 30 or 60) / 60 } end
  return o
end
