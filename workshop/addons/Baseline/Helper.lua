-- The rotation helper: which of your spells to press next.
-- Blizzard's own assistant is switched off on Forever (it answers WRONG_WORLD_STATE_EXPRESSION), so this goes by a list of your own spells, top to bottom:
-- the first one that is ready, can be paid for, is in range and is not running already. It only uses what the game lets an addon read, and never casts.
local _, A = ...
local P = A.Plain
local H = {}
A.H = H
-- how a spell counts: ready = whenever it can be cast; keep = on the enemy, again when it runs out; self = on yourself; points = with five combo points
H.HOW = { { "ready", "Whenever it is ready" }, { "keep", "Keep it on the enemy" }, { "self", "Keep it on me" }, { "points", "At five combo points" } }
local STORM, BOLT = 408505, 403          -- the buff Maelstrom Weapon, and Lightning Bolt: the only spell it works on
H.BOLT = {}; for i, h in ipairs(H.HOW) do H.BOLT[i] = h end table.insert(H.BOLT, 2, { "storm", "At 5 Maelstrom Weapon" })
-- a list to start from, first ranks (your highest rank is used). Spells you don't have are skipped.
H.START = {
  WARRIOR = { { 6673, "self" }, { 5308 }, { 7384 }, { 12294 }, { 23881 }, { 23922 }, { 6572 }, { 1680 }, { 772, "keep" }, { 78 } },
  PALADIN = { { 21084, "self" }, { 24275 }, { 20271 }, { 20473 }, { 879 }, { 26573 } },
  HUNTER = { { 1130, "keep" }, { 1978, "keep" }, { 19434 }, { 2643 }, { 3044 }, { 1495 }, { 2973 } },
  ROGUE = { { 5171, "self" }, { 14251 }, { 2098, "points" }, { 16511 }, { 1752 } },
  PRIEST = { { 15286, "keep" }, { 589, "keep" }, { 8092 }, { 15407 }, { 585 } },
  SHAMAN = { { 324, "self" }, { 17364 }, { 8050, "keep" }, { 8042 }, { 403 } },
  MAGE = { { 2136 }, { 133 }, { 116 }, { 5143 } },
  WARLOCK = { { 172, "keep" }, { 980, "keep" }, { 18265, "keep" }, { 348, "keep" }, { 17962 }, { 686 } },
  DRUID = { { 1079, "points" }, { 22568, "points" }, { 1822, "keep" }, { 5221 }, { 1082 }, { 779 }, { 6807 }, { 8921, "keep" }, { 5570, "keep" }, { 5176 } },
}
local book, runs, cooling, points, onWhom = nil, {}, {}, 0, "?"
-- your spells by name: the highest rank you know
local function mine()
  if book then return book end
  book = {}
  local B, bank = C_SpellBook, Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
  for l = 1, B.GetNumSpellBookSkillLines() do
    local line = B.GetSpellBookSkillLineInfo(l)
    for i = (line and line.itemIndexOffset or 0) + 1, line and line.itemIndexOffset + line.numSpellBookItems or 0 do
      local it = B.GetSpellBookItemInfo(i, bank)
      if it and it.spellID and it.name and not it.isPassive and (it.itemType == nil or it.itemType == Enum.SpellBookItemType.Spell) then book[it.name] = it.spellID end          -- (higher ranks come later in the book)
    end
  end
  return book
end
function H.Best(name) return name and mine()[name] end
local function name(id) return id and C_Spell.GetSpellName(id) end
-- the list of this class: yours, or the one to start from
function H.List()
  local _, class = UnitClass("player")
  local l = A.db.order[class]
  if type(l) ~= "table" then
    l = {}; for _, e in ipairs(H.START[class] or {}) do l[#l + 1] = { id = e[1], how = e[2] or "ready" } end
    return l, false
  end
  return l, true
end
function H.Change(fn)
  local _, class = UnitClass("player")
  local l = A.Copy((H.List())); fn(l); A.db.order[class] = l; A:Changed("order")
end
function H.Reset() local _, class = UnitClass("player"); A.db.order[class] = nil; A:Changed("order") end
function H.Add(text)
  local n = strtrim(text or "")
  if tonumber(n) then n = name(tonumber(n)) or n end
  local info = C_Spell.GetSpellInfo(n); n = info and info.name or n
  local id = H.Best(n)
  if not id then return false end
  for _, e in ipairs((H.List())) do if name(e.id) == n then return true end end
  H.Change(function(l) l[#l + 1] = { id = id, how = "ready" } end)
  return true
end
-- how long it runs: read from the spell's own text ("over 12 sec", "for 30 min", "Lasts 2 min")
local lasts = {}
function H.Lasts(id)
  if lasts[id] then return lasts[id] end
  local d = P(C_Spell.GetSpellDescription(id)); if type(d) ~= "string" or d == "" then return end
  local best
  for _, w in ipairs({ "over ", "[Ll]asts ", "for " }) do
    if not best then local n, u = d:match(w .. "([%d%.]+) (%a+)"); n = tonumber(n); if n and u:find("^sec") then best = n elseif n and u:find("^min") then best = n * 60 elseif n and u:find("^hour") then best = n * 3600 end end
  end
  lasts[id] = best
  return best
end
-- ---------------------------------------------------------------- what we saw ourselves
local function target() return P(UnitGUID("target")) or onWhom end
-- a cast of yours landed
function H.Cast(id)
  id = P(id); local n = name(id); if not n then return end
  local e; for _, x in ipairs((H.List())) do if name(x.id) == n then e = x end end
  if n == name(20271) then for _, x in ipairs((H.List())) do if x.how == "self" then runs["me/" .. (name(x.id) or "")] = nil end end end          -- (Judgement uses up the seal)
  if not e then return end
  if e.how == "keep" or e.how == "self" then 
    local by = P(C_Spell.GetSpellDescription(id)); by = type(by) == "string" and points > 0 and tonumber(by:match(points .. " points?%s*:%s*([%d%.]+) sec"))          -- (longer with more combo points)
    runs[(e.how == "self" and "me" or target()) .. "/" .. n] = GetTime() + (by or H.Lasts(id) or math.huge)
  end          -- (no time in its text: once is enough for this enemy)
  if e.how == "points" or n == name(5171) then points = 0 elseif e.how == "ready" then points = math.min(points + 1, 5) end
end
local lookAt = 0
-- between fights the game still tells what runs on you: then that counts
local function check(l)
  if InCombatLockdown() or GetTime() < lookAt then return end
  lookAt = GetTime() + 1
  for _, e in ipairs(l) do
    if e.how == "self" then
      local n = name(e.id); local ok, a = pcall(C_UnitAuras.GetAuraDataBySpellName, "player", n or "", "HELPFUL")
      if n and ok and not A.Secret(a) then local x = a and P(a.expirationTime); runs["me/" .. n] = a and (x and x > 0 and x or math.huge) or nil end
    end
  end
end
-- five Maelstrom Weapon? Buffs are hidden in a fight, but each one makes Lightning Bolt 20% shorter: with five it is instant, and how long a cast takes isn't hidden.
-- Should the game keep that number still, its own light on the spell counts.
local most = {}
function H.Storm(id)
  if not InCombatLockdown() then local ok, a = pcall(C_UnitAuras.GetPlayerAuraBySpellID, STORM); if ok and a and not A.Secret(a) then local n = P(a.applications); if n then return n >= 5 end end end
  local i = C_Spell.GetSpellInfo(id); local t = i and P(i.castTime); local g = A.sv.global
  if t then
    if t == 0 then g.storm = "instant"; return true end          -- (noted, so we know which way works)
    most[id] = math.max(most[id] or 0, t); if t < most[id] * 0.9 then return false end          -- (shorter, but not there yet)
  end
  local o = rawget(_G, "C_SpellActivationOverlay"); local ok, on = pcall(function() return o.IsSpellOverlayed(id) end)
  if ok and P(on) then g.storm = "lit"; return true end
  return false
end
local function five() local n = GetComboPoints and P(GetComboPoints("player", "target")); return (n or points) >= 5 end
local function ready(e)
  local n = name(e.id); local id = H.Best(n)
  if not id then return end
  local use = P(C_Spell.IsSpellUsable(id)); if use == false then return end          -- (mana, rage, form, combo points, an enemy that is nearly dead: the game knows)
  local c = C_Spell.GetSpellCooldown(id); if c and P(c.isActive) and cooling[n] then return end
  if P(C_Spell.IsCurrentSpell(id)) then return end
  if e.how == "self" or e.how == "keep" then local till = runs[(e.how == "self" and "me" or target()) .. "/" .. n]; if till and till - GetTime() > (e.how == "self" and 3 or 1) then return end end
  if e.how == "points" and not five() then return end
  if e.how == "storm" and not H.Storm(id) then return end
  if e.how ~= "self" and P(C_Spell.IsSpellInRange(id, "target")) == false then return end
  return id
end
-- the spell to press, or nil and why
function H.Next()
  local l = H.List()
  if #l == 0 then return nil, "Your list is empty. Add a spell below." end
  check(l)
  local any, foe = false, P(UnitCanAttack("player", "target"), false) and not P(UnitIsDead("target"), false)
  for _, e in ipairs(l) do
    if H.Best(name(e.id)) then any = true; if foe or e.how == "self" and UnitAffectingCombat("player") then local id = ready(e); if id then return id end end end
  end
  return nil, not any and "You know none of the spells in your list yet." or not foe and "Target an enemy and it shows what to press." or "Nothing in your list can be pressed right now."
end
-- the game says inside this moment whether a spell is really cooling down, or only waits for the global cooldown
A:On("SPELL_UPDATE_COOLDOWN", function()
  if not (A.db.lane.on and A.db.lane.help) then return end
  for _, e in ipairs((H.List())) do
    local n = name(e.id); local id = H.Best(n); local c = id and C_Spell.GetSpellCooldown(id)
    if c then cooling[n] = P(c.isActive) and P(c.isOnGCD) ~= true or nil end
  end
end)
A:On("SPELLS_CHANGED", function() book = nil; wipe(lasts); wipe(most); A:Fire("ORDER") end)
A:On("PLAYER_TARGET_CHANGED", function()
  points = 0
  if P(UnitGUID("target")) == nil then for k in pairs(runs) do if k:sub(1, 2) == "?/" then runs[k] = nil end end end          -- (we can't tell enemies apart: start again)
end)
A:On("PLAYER_REGEN_ENABLED", function() local now = GetTime(); for k, t in pairs(runs) do if k:sub(1, 3) ~= "me/" or t < now then runs[k] = nil end end end)
-- ---------------------------------------------------------------- the list in the settings
function H.Rows(row)
  local U = A.UI
  local r = { l = {} }
  function r:Read()
    local l = H.List()
    for i, e in ipairs(l) do
      local x = r.l[i]
      if not x then
        x = CreateFrame("Frame", nil, row); x:SetHeight(34); x:SetPoint("TOPLEFT", 0, -(i - 1) * 36); x:SetPoint("RIGHT")
        x.n = U.Text(x, 12, "soft"); x.n:SetPoint("LEFT", 14, 0); x.n:SetText(i)
        x.i = U.Icon(x, 26); x.i:SetPoint("LEFT", 36, 0); x.t = U.Text(x, 13); x.t:SetPoint("LEFT", 72, 0); x.t:SetWordWrap(false)
        local function b(t, w, right, fn, tip) local q = U.Button(x, t, w, fn, 24); q:SetPoint("RIGHT", right, 0); U.Hint(q, tip, ""); return q end
        x.x = b("", 26, -14, function() H.Change(function(z) table.remove(z, i) end) end, "Take it off the list"); U.Pic(x.x, "cross", 9, "button"):SetPoint("CENTER")
        x.d = b("", 26, -44, function() H.Change(function(z) if z[i + 1] then z[i], z[i + 1] = z[i + 1], z[i] end end) end, "Later"); U.Pic(x.d, "down", 10, "button"):SetPoint("CENTER")
        x.u = b("", 26, -74, function() H.Change(function(z) if i > 1 then z[i], z[i - 1] = z[i - 1], z[i] end end) end, "Sooner"); local up = U.Pic(x.u, "down", 10, "button"); up:SetPoint("CENTER"); up:SetTexCoord(0, 1, 1, 0)
        x.h = U.Choice(x, 190, function() local z = H.List()[i]; return z and name(z.id) == name(BOLT) and H.BOLT or H.HOW end, function() local z = H.List()[i]; return z and z.how end, function(v) H.Change(function(z) z[i].how = v end) end); x.h:SetPoint("RIGHT", -108, 0); x.t:SetPoint("RIGHT", x.h, "LEFT", -8, 0)
        r.l[i] = x
      end
      local n = name(e.id); local id = H.Best(n); local s = id and (e.how == "keep" or e.how == "self") and H.Lasts(id)
      x.i:SetTexture(C_Spell.GetSpellTexture(id or e.id)); x.i:SetDesaturated(not id); x.t:SetText((n or "?") .. (not id and "  |cffa6a6a6not learned|r" or s and ("  |cffa6a6a6%s|r"):format(U.Time(s)) or ""))
      x.h:Read(); x.u:SetAlpha(i > 1 and 1 or 0.35); x.d:SetAlpha(i < #l and 1 or 0.35); x:Show()
    end
    for i = #l + 1, #r.l do r.l[i]:Hide() end
    r.h = math.max(#l * 36, 10)
  end
  function r:Height() r:Read(); return r.h end
  return r
end
function H.Check(db)
  for class, l in pairs(db.order) do
    if type(l) ~= "table" or type(class) ~= "string" then db.order[class] = nil else
      for i = #l, 1, -1 do local e = l[i]; if type(e) ~= "table" or type(e.id) ~= "number" or e.id ~= math.floor(e.id) or e.id < 1 or e.id > 2147483647 or i > 30 then table.remove(l, i) elseif not ({ ready = 1, keep = 1, self = 1, points = 1, storm = 1 })[e.how] then e.how = "ready" end end
    end
  end
end
H.view = function() return runs, cooling end
