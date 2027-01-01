-- Any Second: one key. Every press uses the first that can go: your interrupt, then an answer (Riposte after a parry).
-- The finishers are only shown, and flash when it is time; they can be put on the key as well, or on a press of their own. The addon lights the icon up; every cast is a press of yours.
-- Much is hidden in a fight (points, health, what the enemy casts). Such a value only ever goes into how see-through a frame is.
local _, A = ...
local U, T = A.UI, A.T
local P = A.Plain
local K = { icons = {} }
A.K = K
K.DEFAULTS = {
  on = false, key = "", place = "main", took = false, v = 1, react = {}, glow = 0.9,
  feint = true, kick = { on = true, mod = "SAME", first = false, key = "", own = {}, npc = { heal = true, bad = true, rest = false }, pc = { heal = true, bad = true, rest = false }, of = {} },
  fin = { on = true, mod = "NONE", key = "", what = "both", must = "snd", snd = 5, expose = 5, lead = 3 },
  kill = { on = true, mod = "NONE", key = "", at = 10, points = 3, spare = 12 },
  colour = { react = "f0c060", kick = "7cc4f5", fin = "f0c060", kill = "ff9a7a" },
}
K.START = { WARRIOR = { 7384, 6572, 34428, 5308 }, ROGUE = { 14251 }, HUNTER = { 19306, 1495 }, PALADIN = { 24275 } }
-- what opens it; hit / got: the same moment as the game reports a swing (for when it hides whether a spell can be used)
K.WHAT = {
  [7384] = { "Your target dodges. In Battle Stance.", hit = { DODGE = true } }, [6572] = { "You dodge, parry or block. In Defensive Stance.", got = { DODGE = true, PARRY = true, BLOCK = true } },
  [34428] = { "After a kill." }, [5308] = { "The target is under 20% health." }, [24275] = { "The target is under 20% health." },
  [14251] = { "You parry.", got = { PARRY = true } }, [19306] = { "You parry.", got = { PARRY = true } }, [1495] = { "You dodge.", got = { DODGE = true } },
}
K.KICKS = { ROGUE = { 1766 }, WARRIOR = { 6552, 72 }, MAGE = { 2139 }, SHAMAN = { 8042 }, PRIEST = { 15487 } }
local SND, EXPOSE, EVIS, OPEN = 5171, 8647, 2098, 5
local BOOK = { 9, 12, 15, 18, 21 }          -- (Slice and Dice by points, without a talent; the real ones are read from its own text)
local ARMOR = 30                             -- (Expose Armor: always)
local POINTS = 4
function K.Class() local _, c = UnitClass("player"); return c end
function K.Name(id) return id and C_Spell.GetSpellName(id) or nil end
local ranks = {}                             -- (asked once, and again when your spells change)
local function mine(id)
  local n = K.Name(id); if not n then return end
  local i = C_Spell.GetSpellInfo(n); local m = i and P(i.spellID)
  return m and P(C_SpellBook.IsSpellKnown(m)) and m or P(C_SpellBook.IsSpellKnown(id)) and id or nil, true
end
function K.Mine(id)                          -- the rank you know of it, or nil
  if not id then return end
  local m = ranks[id]; if m ~= nil then return m or nil end
  local r, sure = mine(id); if sure then ranks[id] = r or false end
  return r
end
function K.On() return A:Live() and A.db.k.on end

-- ---------------------------------------------------------------- your answers, in the order of the key
local function entry(id) return { id = id, key = true, snd = "none" } end
local fresh = {}
function K.List()
  local l = A.db.k.react[K.Class()]
  if type(l) == "table" then return l, true end
  local c = K.Class(); l = fresh[c]
  if not l then l = {}; for i, id in ipairs(K.START[c] or {}) do l[i] = entry(id) end fresh[c] = l end
  return l, false
end
function K.Change(fn) local l = A.Copy((K.List())); fn(l); A.db.k.react[K.Class()] = l; A:Changed("k.react") end
function K.Reset() A.db.k.react[K.Class()] = nil; A:Changed("k.react") end
local function find(text) local n = strtrim(text or ""); if n == "" then return end local i = C_Spell.GetSpellInfo(tonumber(n) or n); local id = i and P(i.spellID); return id and K.Mine(id) and id or nil end
K.Find = find
function K.Add(text)
  local id = find(text); if not id then return false end
  for _, e in ipairs((K.List())) do if K.Name(e.id) == K.Name(id) then return true end end
  if #K.List() >= 8 then return false end
  K.Change(function(l) l[#l + 1] = entry(id) end)
  return true
end
-- your interrupts: the class's own, or the one you named
function K.Kicks()
  local k, o = A.db.k.kick, {}
  if not k.on then return o end
  local own = k.own[K.Class()]
  for _, id in ipairs(own and { own } or K.KICKS[K.Class()] or {}) do local m = K.Mine(id); if m then o[#o + 1] = m end end
  return o
end
local function good(id) return type(id) == "number" and id == math.floor(id) and id > 0 and id <= 2147483647 end
K.RULES = { { "none", "As set above" }, { "heal", "Only heals and helpful" }, { "bad", "Only dangerous" }, { "both", "Helpful and dangerous" }, { "all", "Everything" }, { "never", "Never" } }
function K.Check(db)
  local k = db.k
  if k.v < 2 then k.v = 2; if k.kick.mod == "SHIFT" then k.kick.mod = "SAME" end if k.fin.mod == "CTRL" then k.fin.mod = "SAME" end end          -- (0.6.0 had them on Shift and Ctrl)
  if k.v < 3 then k.v = 3; k.fin.mod, k.kill.mod = "NONE", "NONE" end          -- (0.6.1 had the finishers on the key, where any press spent the points)
  k.fin.snd, k.fin.expose, k.kill.points = math.floor(k.fin.snd), math.floor(k.fin.expose), math.floor(k.kill.points)
  for c, l in pairs(k.react) do
    if type(c) ~= "string" or type(l) ~= "table" then k.react[c] = nil else
      local o = {}
      for i = 1, 8 do local e = l[i]; if type(e) == "table" and good(e.id) then o[#o + 1] = { id = e.id, key = e.key ~= false, snd = type(e.snd) == "string" and A.SND[e.snd] ~= nil and e.snd or "none" } end end
      k.react[c] = o
    end
  end
  for c, id in pairs(k.kick.own) do if type(c) ~= "string" or not good(id) then k.kick.own[c] = nil end end
  for w, r in pairs(k.kick.of) do local ok = false; for i = 2, #K.RULES do ok = ok or r == K.RULES[i][1] end if type(w) ~= "string" or not ok then k.kick.of[w] = nil end end
end

-- ---------------------------------------------------------------- the finishers
function K.Rogue() return K.Class() == "ROGUE" end
local function finisher(id, on) return K.Rogue() and on and K.Mine(id) or nil end
function K.Snd() local f = A.db.k.fin; return finisher(SND, f.on and f.what ~= "expose") end
function K.Expose() local f = A.db.k.fin; return finisher(EXPOSE, f.on and f.what ~= "snd") end
function K.Kill() return finisher(EVIS, A.db.k.kill.on) end
local len = {}          -- (read between fights from the spell's own text, so a talent counts)
function K.Learn()
  local id = K.Rogue() and K.Mine(SND); if not id or InCombatLockdown() then return end
  local text = P(C_Spell.GetSpellDescription(id)); if type(text) ~= "string" then return end
  local o, n = {}, 0
  for line in text:gmatch("[^\r\n]+") do local k, s = line:match("^%s*(%d)[^%d]+(%d+[%.,]?%d*)"); k = tonumber(k); s = s and tonumber((s:gsub(",", "."))); if k and k >= 1 and k <= 5 and s and s >= 5 and s < 120 then o[k] = s; n = n + 1 end end
  if n == 5 then len = o end
end
function K.Len(p) return len[p] or BOOK[p] end
-- the order of the key: the one that must never run out goes first, and gets as many turns as fit into the time of the other
function K.Order()
  local f, s, e = A.db.k.fin, K.Snd(), K.Expose()
  if not (s and e) then return s and { SND } or e and { EXPOSE } or {} end
  local a, b = K.Len(f.snd), ARMOR
  if f.must == "snd" then local o = { SND, EXPOSE }; for _ = 2, math.min(3, math.floor(b / a)) do o[#o + 1] = SND end return o end
  local o = { EXPOSE, SND }; for _ = 2, math.min(3, math.floor(a / b)) do o[#o + 1] = EXPOSE end
  return o
end
-- where the key stands in that order. The game walks on when a finisher went off, from the first press on, and starts anew after a fight; this keeps count beside it
local seq, at, began, waiting = {}, 1, false, nil
local function restart() at, began, waiting = 1, false, nil end
function K.Next() return seq[at] end
local armors = {}          -- (whose armor you took, by who he is)
local snd, armor, held = nil, nil, nil          -- (snd = { at, w = how much each number of points weighs, dur }, armor = { at, on })
K.times = function() return snd, armor end
local curves = {}
local function curve(id, ...)
  local c = curves[id]; if c then return c end
  if not (C_CurveUtil and C_CurveUtil.CreateCurve) then return end
  c = C_CurveUtil.CreateCurve(); c:SetType(Enum.LuaCurveType.Step); for _, p in ipairs({ ... }) do c:AddPoint(p[1], p[2]) end
  curves[id] = c
  return c
end
local function points() return P(GetComboPoints and GetComboPoints("player", "target")) end
-- 1 with just n points, else 0: a plain number, or a hidden one straight from the game
local function exactly(n)
  local p = points(); if p then return p == n and 1 or 0 end
  local c = n < 5 and curve("e" .. n, { 0, 0 }, { (n - 0.5) / 5, 1 }, { (n + 0.5) / 5, 0 }) or curve("e5", { 0, 0 }, { 0.9, 1 })
  return c and UnitPowerPercent("player", POINTS, false, c) or 0
end
local function health(low)
  local p = A.db.k.kill.on and K.Kill() and A.db.k.kill.at or 0
  if p <= 0 then return low and 0 or 1 end
  local c = curve((low and "l" or "h") .. p, { 0, low and 1 or 0 }, { p / 100 + 0.0001, low and 0 or 1 })
  return c and UnitHealthPercent("target", false, c) or (low and 0 or 1)
end
local ONE = { 1, 0, 0, 0, 0 }
local function sndLeft(n) return snd and snd.at + (snd.dur or K.Len(n)) - GetTime() or 0 end
local function armorLeft() return armor and armor.at + ARMOR - GetTime() or 0 end
local function guid() return P(UnitGUID("target")) end
local function readBuff()                    -- between fights the buff itself can be read
  local id = K.Rogue() and K.Mine(SND); if not id or InCombatLockdown() then return end
  local ok, a = pcall(C_UnitAuras.GetPlayerAuraBySpellID, id)
  if not ok then return end
  local d, e = a and P(a.duration), a and P(a.expirationTime)
  if d and e and d > 0 then snd = { at = e - d, w = ONE, dur = d } elseif not a then snd = nil end
end

-- ---------------------------------------------------------------- answers: open or not
local FEINT = 1966
local open, lit, cools, isOn, told = {}, {}, {}, {}, {}
-- (whether it is only the short wait every spell gives can be trusted just while the game tells of a cooldown, so that is when it is noted)
local function look(m) if m then local c = C_Spell.GetSpellCooldown(m); cools[m] = c ~= nil and P(c.isActive) == true and P(c.isOnGCD) ~= true or nil end end
local function note() for _, e in ipairs((K.List())) do look(K.Mine(e.id)) end for _, m in ipairs(K.Kicks()) do look(m) end if K.Rogue() then look(K.Mine(FEINT)) end end
local function cooling(id)
  local c = C_Spell.GetSpellCooldown(id); if c and P(c.isActive) == false then cools[id] = nil; return false end
  -- (your own cast and its length by the book are the surest)
  local cast, b = A.T.casts[id], A.T.Base({ t = "spell", id = id }); if b and b > 1.6 and cast and cast + b > GetTime() then return true end
  return cools[id] == true
end
local function usable(id) local ok, can, poor = pcall(C_Spell.IsSpellUsable, id); if not ok then return end return P(can), P(poor) end
-- could it go off now: false, or how much light the energy lets through (1, or the game's own hidden 1 or 0)
local function castable(id)
  id = K.Mine(id) or id; if cooling(id) then return false end
  local have, much = A.T.Enough(id); if have == false then return false end
  return have == nil and much or 1
end
local function blocked(id) local c = castable(id); return not A.Secret(c) and c == false end
local function isOpen(e, mine)
  local n = K.Name(e.id)
  for q in pairs(lit) do if K.Name(q) == n then return blocked(mine) == false end end
  if cooling(mine) then return false end
  local can = usable(mine)
  if can == nil then return (open[n] or 0) > GetTime() end
  return can
end
local function sound(s) local id = A.SND[s] and SOUNDKIT and SOUNDKIT[A.SND[s]]; if id then PlaySound(id, "SFX") end end
K.Sound = sound
function K.Look()                            -- isOn[name] = this answer is open now
  local now = {}
  if K.On() and not P(UnitIsDeadOrGhost("player"), false) then
    for _, e in ipairs((K.List())) do
      local m = K.Mine(e.id)
      if m and isOpen(e, m) then local n = K.Name(e.id); now[n] = true; if not isOn[n] then if (told[n] or 0) + 2 < GetTime() and not K.IsFeint(e) then sound(e.snd) end told[n] = GetTime() end end
    end
    for q in pairs(lit) do local n = K.Name(q); if n and not blocked(q) then now[n] = true end end
  end
  isOn = now
  return now
end

-- ---------------------------------------------------------------- what an enemy casts
-- the rule for the one you fight: his own, his class's, or the general one
function K.Who(unit)
  if P(UnitIsPlayer(unit), false) then local _, c = UnitClass(unit); return P(c) and "c:" .. P(c) or nil, true end
  local g = P(UnitGUID(unit)); local id = g and g:match("^%a+%-%d+%-%d+%-%d+%-%d+%-(%d+)")
  return id and "n:" .. id or nil, false
end
function K.Rule(who, player)
  local k = A.db.k.kick; local r = who and k.of[who]; local g = player and k.pc or k.npc
  if r == "never" then return false, false, false elseif r == "all" then return true, true, true elseif r == "both" then return true, true, false elseif r == "heal" then return true, false, false elseif r == "bad" then return false, true, false end
  return g.heal, g.bad, g.rest
end
local function casting()                     -- the spell and whether it can't be stopped, hidden or not; nil = he casts nothing
  local name, _, _, _, _, trade, _, no, id = UnitCastingInfo("target")
  if name == nil then name, _, _, _, _, trade, no, id = UnitChannelInfo("target") end
  if name == nil or P(trade) == true then return end
  return id, no
end
local function foe() return UnitExists("target") and P(UnitCanAttack("player", "target"), false) and not P(UnitIsDeadOrGhost("target"), false) end
K.met = function() A.sv.global.met = type(A.sv.global.met) == "table" and A.sv.global.met or {}; return A.sv.global.met end
local function meet()
  if not foe() or P(UnitIsPlayer("target"), true) then return end
  local who, n = K.Who("target"), P(UnitName("target")); if not who or type(n) ~= "string" then return end
  local l = K.met()
  for i = #l, 1, -1 do if type(l[i]) ~= "table" or l[i][1] == who then table.remove(l, i) end end
  table.insert(l, 1, { who, n }); while #l > 12 do table.remove(l) end
end

-- ---------------------------------------------------------------- the light: frames inside each other, so that every hidden yes or no can only take it away
local function lamp(f, i)
  f.lamps = f.lamps or {}; local l = f.lamps[i]; if l then return l end
  local function inside(p) local x = CreateFrame("Frame", nil, p); x:EnableMouse(false); x:SetPoint("TOPLEFT", f.pic); x:SetPoint("BOTTOMRIGHT", f.pic); return x end
  l = inside(f); l:SetFrameLevel(f.cd:GetFrameLevel() + 3); l.gate = inside(l); l.two = inside(l.gate); l.b = {}
  for n = 1, 5 do
    local b = inside(l.two); l.b[n] = b
    b.halo = b:CreateTexture(nil, "OVERLAY"); b.halo:SetTexture(U.M .. "halo"); b.halo:SetBlendMode("ADD"); b.edge = U.Edge(b, "gold", 2)
    local g = b.halo:CreateAnimationGroup(); g:SetLooping("BOUNCE"); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.45); a:SetDuration(0.45); b.breath = g; b:Hide()
  end
  f.lamps[i] = l; l:Hide()
  return l
end
local function burn(b, on, hue, size)
  if not on then if b:IsShown() then b.breath:Stop(); b:Hide() end return end
  if b.hue ~= hue or b.size ~= size or b.k ~= A.db.k.glow then
    b.hue, b.size, b.k = hue, size, A.db.k.glow; local w, r, g, c = size * 0.28, U.Hex(hue); local k = b.k
    b.halo:SetVertexColor(r * k, g * k, c * k); b.halo:ClearAllPoints(); b.halo:SetPoint("TOPLEFT", -w, w); b.halo:SetPoint("BOTTOMRIGHT", w, -w); b.edge:Key(hue, 1)
  end
  b:Show(); if A.db.calm then b.breath:Stop() elseif not b.breath:IsPlaying() then b.breath:Play() end
end
local function dark(f, i)
  local l = f.lamps and f.lamps[i]; if l then for _, b in ipairs(l.b) do burn(b, false) end l:Hide() end
  local s = f.sparks and f.sparks[i]; if s and s:IsShown() then for _, b in ipairs(s.b) do b.blink:Stop(); b:Hide() end s:Hide() end
end
-- a finisher's flash. It is made of bars that are full from so many points on and empty below: a bar takes the hidden number as it is
local function spark(f, i)
  f.sparks = f.sparks or {}; local l = f.sparks[i]; if l then return l end
  l = CreateFrame("Frame", nil, f); l:EnableMouse(false); l:SetAllPoints(f.pic); l:SetFrameLevel(f.cd:GetFrameLevel() + 3); l.b = {}; l.gate = CreateFrame("Frame", nil, l); l.gate:EnableMouse(false); l.gate:SetAllPoints(f.pic)
  for n = 1, 5 do
    local b = CreateFrame("Frame", nil, l.gate); b:SetAllPoints(f.pic); b:EnableMouse(false); l.b[n] = b
    local on = CreateFrame("Frame", nil, b); on:SetAllPoints(f.pic); on:EnableMouse(false); b.bars = {}
    for k = 1, 3 do local s = CreateFrame("StatusBar", nil, on); s:EnableMouse(false); b.bars[k] = s end          -- (the light around it, its rim, and the icon itself)
    local g = on:CreateAnimationGroup(); g:SetLooping("BOUNCE"); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.08); a:SetDuration(0.26); b.blink = g; b:Hide()
  end
  f.sparks[i] = l; l:Hide()
  return l
end
local function dress(b, f, hue, size)
  local round = U.Roundness(); if b.hue == hue and b.size == size and b.k == A.db.k.glow and b.round == round then return end
  b.hue, b.size, b.k, b.round = hue, size, A.db.k.glow, round; local w, r, g, c = size * 0.4, U.Hex(hue)
  for k, s in ipairs(b.bars) do
    s:SetStatusBarTexture(k == 1 and U.M .. "halo" or k == 2 and U.M .. "e" .. round or U.M .. "f" .. round); local t = s:GetStatusBarTexture(); if k ~= 2 then t:SetBlendMode("ADD") end
    s:SetStatusBarColor(r, g, c, k == 3 and 0.55 * b.k or k == 1 and b.k or 1); s:ClearAllPoints(); local o = k == 1 and w or 0; s:SetPoint("TOPLEFT", f.pic, -o, o); s:SetPoint("BOTTOMRIGHT", f.pic, o, -o)
  end
end
-- how see-through by a yes or no that may be hidden
local function yes(frame, v, a, b)
  if A.Secret(v) then if frame.SetAlphaFromBoolean then frame:SetAlphaFromBoolean(v, a, b) else frame:SetAlpha(0) end else frame:SetAlpha(v and a or b) end
end
-- can = would it go off now (nothing flashes that can't be cast). need = with so many points; much = how much the target's health lets through; cond(n) = is it time, if the last Slice and Dice had n points
local function flash(f, i, can, hue, need, much, cond, value)
  local all, any = 0, false
  for n = 1, 5 do if cond and cond(n) then all = all + 1; any = true end end
  if not any or not A.Secret(can) and not can then dark(f, i) return end
  local l, size, w = spark(f, i), P(f.pic:GetWidth(), 40), snd and snd.w or ONE
  local pts = GetComboPoints and GetComboPoints("player", "target") or 0; if K.trying then pts = 5 end if value ~= nil then pts = value end
  l:SetAlpha(much); l.gate:SetAlpha(can); l:Show()
  for n = 1, 5 do
    local b = l.b[n]; local on = all == 5 and n == 1 or all < 5 and cond(n) and (A.Secret(w[n]) or w[n] > 0)          -- (true whatever it had: no need to know)
    if on then
      dress(b, f, hue, size); for _, s in ipairs(b.bars) do s:SetMinMaxValues(need - 1, need); s:SetValue(pts) end
      b:SetAlpha(all == 5 and 1 or w[n]); b:Show(); if A.db.calm then b.blink:Stop() elseif not b.blink:IsPlaying() then b.blink:Play() end
    elseif b:IsShown() then b.blink:Stop(); b:Hide() end
  end
end
-- one lamp: one and two are how much they let through; each(n) = is layer n on, and how much of it
local function shine(f, i, can, hue, one, two, each)
  local any = false
  for n = 1, 5 do if each(n) then any = true break end end
  if not any or not A.Secret(can) and not can then dark(f, i) return end
  local l, size = lamp(f, i), P(f.pic:GetWidth(), 40)
  l:SetAlpha(one); l.gate:SetAlpha(can); l.two:SetAlpha(two); l:Show()
  for n = 1, 5 do local on, much = each(n); burn(l.b[n], on, hue, size); if on then l.b[n]:SetAlpha(much) end end
end
local function kickLight(f, can, id, no)
  local who, player = K.Who("target"); local heal, bad, rest = K.Rule(who, player)
  local hue, size = A.db.k.colour.kick, P(f.pic:GetWidth(), 40)
  if id == nil or not (heal or bad or rest) then dark(f, 1); dark(f, 2) return end
  local all = heal and bad and rest
  local ok, helps, lethal = pcall(function() return C_Spell.IsSpellHelpful(id), C_Spell.IsSpellImportant(id) end)
  if not ok or helps == nil or lethal == nil then all = heal or bad or rest; helps, lethal = false, false; heal, bad = false, false end          -- (the game says nothing about it: better a light too many than none)
  local l = lamp(f, 1); if no == nil then no = false end
  yes(l, no, 0, 1); l.gate:SetAlpha(can); l.two:SetAlpha(1); l:Show()
  burn(l.b[1], all, hue, size); l.b[1]:SetAlpha(1)
  burn(l.b[2], heal and not all, hue, size); if heal and not all then yes(l.b[2], helps, 1, 0) end
  burn(l.b[3], bad and not all, hue, size); if bad and not all then yes(l.b[3], lethal, 1, 0) end
  burn(l.b[4], false); burn(l.b[5], false)
  if rest and not all then
    local m = lamp(f, 2); yes(m, no, 0, 1); m.gate:SetAlpha(can); yes(m.two, helps, 0, 1); m:Show(); burn(m.b[1], true, hue, size); yes(m.b[1], lethal, 0, 1); for n = 2, 5 do burn(m.b[n], false) end
  else dark(f, 2) end
end
-- seconds on a finisher's icon. When the points were hidden there are five clocks on top of each other, and only the right one can be seen
local function clocks(f, e)
  local s = e.fin == "snd" and snd or e.fin == "expose" and armor or nil
  f.five = f.five or {}
  for n = 1, 5 do
    local c = f.five[n]
    local d = s and (e.fin == "expose" and (n == 1 and ARMOR or nil) or e.fin == "snd" and (s.dur and (n == 1 and s.dur or nil) or not s.dur and K.Len(n)) or nil)
    local w = s and (e.fin == "expose" and ONE or s.w)[n]
    if d and s.at + d > GetTime() and (A.Secret(w) or w > 0) then
      if not c then c = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate"); c:SetAllPoints(f.pic); c:SetDrawEdge(false); c:SetDrawBling(false); c:SetSwipeColor(0, 0, 0, 0.72); U.Sweep(c); c:SetReverse(true); f.five[n] = c end
      if c.from ~= s.at or c.long ~= d then c.from, c.long = s.at, d; c:SetCooldown(s.at, d) end
      c:SetHideCountdownNumbers(not A.db.numbers); c:SetAlpha(w); c:Show()
    elseif c then c.from = nil; c:Hide() end
  end
end
local MODS = { ALT = "A", CTRL = "C", SHIFT = "S" }
local function short(key) if key == "" then return "" end local m = ""; for _, q in ipairs({ "ALT", "CTRL", "SHIFT" }) do if ("-" .. key):find("%-" .. q .. "%-") then m = m .. MODS[q] end end local last = key:match("([^%-]+)$") or "-"; return (m ~= "" and m .. "-" or "") .. last end
K.Short = short
local role = {}          -- role[name] = what this spell is on the key
-- Feint is only worth a light in a group, when your target is after you or nearly is: how near, 0 to 100 (100 = after you). On bosses the game hides that number: it can only be given to a bar
function K.IsFeint(e) return A.db.k.feint and K.Rogue() and (e.t == "spell" or e.t == "run") and K.Name(FEINT) ~= nil and K.Name(e.id) == K.Name(FEINT) end
function K.Chased()
  if not (InCombatLockdown() and IsInGroup() and foe()) or P(UnitIsPlayer("target"), false) or P(UnitGroupRolesAssigned("player")) == "TANK" then return 0 end
  local tank, state, pct = UnitDetailedThreatSituation("player", "target"); local plain = P(state); if plain == nil then plain = P(UnitThreatSituation("player", "target")) end
  if P(tank) == true or plain and plain >= 1 or P(UnitIsUnit("targettarget", "player"), false) then return 100 end
  if pct == nil then return 0 end
  return pct
end
function K.Role(e) return e.t ~= "buff" and e.t ~= "item" and e.t ~= "slot" and role[K.Name(e.id) or 0] or nil end
local function clear(f)
  dark(f, 1); dark(f, 2); if f.keyText then f.keyText:SetText("") end
  for _, c in pairs(f.five or {}) do c.from = nil; c:Hide() end
end
local function yep() return true end
-- for a look between fights: all of them flash for a few seconds
function K.Try()
  if K.trying or not K.On() then return end
  local seen = false; for _, g in pairs(A.groups) do for _, f in ipairs(g.icons) do seen = seen or f:IsVisible() and f.e and (f.e.t == "run" or K.Role(f.e) == "kill") and true or false end end
  if not seen then A:Print("their icons are not on the screen right now. Under When ready you can let the rows show always.") return end
  K.trying = true; K.Paint(); C_Timer.After(4, function() K.trying = nil; K.Paint() end) end
-- a short record of what the game answers in a fight (kept with the settings, the last 60 changes): to see afterwards why a light was on or off
local wrote = {}
local function tell(v) if v == nil then return "-" elseif A.Secret(v) then return "hidden" end return tostring(v) end
local function record(e, r)
  local id = K.Mine(e.id) or e.id; local _, kind = pcall(UnitPowerType, "player"); local ok, can, short = pcall(C_Spell.IsSpellUsable, id); local have, much = A.T.Enough(id); local c = C_Spell.GetSpellCooldown(id)
  local said = table.concat({ r, "enough " .. tell(have) .. "/" .. tell(much), "usable " .. (ok and tell(can) .. "/" .. tell(short) or "error"), "cooling " .. tell(cooling(id)), "active " .. tell(c and c.isActive) .. "/" .. tell(c and c.isOnGCD), "points " .. tell(points()), "lit " .. tell(isOn[K.Name(id) or ""]) }, ", ")
  if wrote[id] == said then return end
  wrote[id] = said; local g = A.sv.global; g.seen = type(g.seen) == "table" and g.seen or {}
  table.insert(g.seen, ("%.1f power %s: %s"):format(GetTime(), tell(UnitPower("player", P(kind) or 3)), said)); while #g.seen > 60 do table.remove(g.seen, 1) end
end
-- every icon on the screen that lies on the key
function K.Paint()
  if not A.ready then return end
  local on = K.On(); local now = K.Look()
  local fight = on and foe()
  local id, no; if fight then id, no = casting() end
  local nextUp = K.Next()
  local war = fight and InCombatLockdown()          -- (nothing flashes at an enemy you only look at)
  for _, g in pairs(A.groups) do for _, f in ipairs(g.icons) do
    local e = f.e; local r = on and f:IsShown() and e and K.Role(e)
    if not r then if f.dressed then f.dressed = nil; clear(f) end
    else
      if f.dressed ~= r then if f.dressed then clear(f) end f.dressed = r end          -- (another spell came to lie here)
      if not f.keyText then local over = CreateFrame("Frame", nil, f); over:EnableMouse(false); over:SetAllPoints(f.pic); over:SetFrameLevel(f.cd:GetFrameLevel() + 9); f.keyText = U.WorldText(over, 11, "text", true); f.keyText:SetPoint("TOPRIGHT", f.pic, 0, -1); A:Part(f, "key", "Key", f.keyText, { text = true }) end
      local w = P(f.pic:GetWidth(), 40); if f.keyFor ~= w then f.keyFor = w; f.keyText:SetFont(U.BOLD, math.max(8, w * 0.27), "OUTLINE") end f.keyText:SetText((r ~= "react" or not K.kept or K.kept[K.Name(e.id)]) and short(K.keys[r] or "") or "")
      if war and r ~= "feint" then A.Try(record, e, r) end
      if r == "feint" or r == "react" and K.IsFeint(e) then
        local c = 0; if war then c = K.Chased() end
        flash(f, 1, castable(e.id), A.db.k.colour.react, 85, 1, (A.Secret(c) or c >= 85) and yep or nil, c)
      elseif r == "react" then
        local yep = now[K.Name(e.id)] == true
        f.dim = yep and 1 or 0.5; f.pic:SetAlpha(f.dim); shine(f, 1, castable(e.id), A.db.k.colour.react, 1, 1, function(n) return yep and n == 1, 1 end)
      elseif r == "kick" then
        local can = castable(e.id); local use, short = usable(e.id)
        if not A.Secret(can) and not can or use == false and short ~= true then id = nil end          -- (coming back, no energy, or the wrong stance)
        kickLight(f, can or 0, id, no); if fight then id, no = casting() end
      elseif r == "snd" or r == "expose" then
        if e.t == "run" then clocks(f, e) end
        local d = A.db.k.fin; local own, lead, a = K.Snd(), d.lead, K.Expose() and armorLeft()
        local keyed = d.mod ~= "NONE" and K.keys.snd ~= nil          -- (on a key the light says what that key does next; else simply what is due)
        local me, first = r == "snd", d.must == r or not own or not a
        flash(f, 1, K.trying and 1 or castable(e.id), A.db.k.colour.fin, d[r], K.trying and 1 or war and health(false) or 0, K.trying and yep or war and function(n)
          local s, x = own and sndLeft(n) <= lead or false, a and a <= lead or false
          if keyed then return nextUp == (me and SND or EXPOSE) and (s or x) end
          if me then return s and (first or not x) end
          return x and (first or not s)
        end)
      elseif r == "kill" then
        flash(f, 1, K.trying and 1 or castable(e.id), A.db.k.colour.kill, A.db.k.kill.points, K.trying and 1 or war and health(true) or 0, (K.trying or war and A.db.k.kill.at > 0) and yep or nil)
        local own, spare, a = K.Snd(), math.max(A.db.k.kill.spare, A.db.k.fin.lead + 1), K.Expose() and armorLeft()
        flash(f, 2, castable(e.id), A.db.k.colour.kill, 5, war and health(false) or 0, war and not K.trying and function(n) return not (own and sndLeft(n) < spare) and not (a and a < spare) end or nil)
      end
    end
  end end
end
local soon
function K.Soon() if soon then return end soon = true; C_Timer.After(0, function() soon = nil; if A:Live() then K.Paint() end end) end

-- ---------------------------------------------------------------- which icons there are
-- what lies on the key and on none of your rows gets an icon of its own
function K.Extra()
  local o, seen = {}, {}
  wipe(role); if not K.On() then return o end
  local function add(id, r, e) local n = K.Name(id); if not n or role[n] then return end role[n] = r; if not seen[n] then seen[n] = true; o[#o + 1] = e or { t = "spell", id = id } end end
  local mainOnly = A.C.Style() ~= "rows"
  local set = A.Set_()
  for _, g in ipairs({ "main", "util", "extra", "bars" }) do if not mainOnly or g == "extra" or g == "bars" then for _, e in ipairs(set[g] or {}) do if e.t == "spell" and T.Have(e) then local n = K.Name(e.id); if n then seen[n] = true end end end end end
  for _, e in ipairs((K.List())) do local m = K.Mine(e.id); if m and e.key then add(m, "react") end end
  for _, m in ipairs(K.Kicks()) do add(m, "kick") end
  local s, x, k = K.Snd(), K.Expose(), K.Kill()
  if s then add(s, "snd", { t = "run", id = s, fin = "snd" }) end
  if x then add(x, "expose", { t = "run", id = x, fin = "expose" }) end
  if k then add(k, "kill") end
  local f = A.db.k.feint and K.Rogue() and K.Name(FEINT); if f and not role[f] then role[f] = "feint" end          -- (wherever you have put it: it gets no icon of its own)
  return o
end
-- at the end of Main, or in a row of their own (always so where Main isn't on the screen)
function K.Own() return A.db.k.place == "own" or A.C.Style() ~= "rows" end

-- ---------------------------------------------------------------- the keys themselves: written between fights, only used in them
local b
K.keys = {}
local function build()
  if b then return end
  b = {}
  for _, k in ipairs({ "react", "kick", "fin", "kill" }) do
    local x = CreateFrame("Button", "AnySecondKey" .. k, UIParent, "SecureActionButtonTemplate"); b[k] = x
    x:SetSize(1, 1); x:SetPoint("BOTTOMLEFT"); x:EnableMouse(false); x:RegisterForClicks("AnyDown", "AnyUp"); x:SetAttribute("type", "macro")
  end
  -- (the game begins to count at the first press that really casts: with an enemy, on the edge of the key that you chose in its options)
  local function press(_, _, down)
    local want = not (C_CVar and C_CVar.GetCVarBool) or C_CVar.GetCVarBool("ActionButtonUseKeyDown") ~= false
    if #seq > 1 and (down and true or false) == want and foe() then began = true end
  end
  b.fin:SetScript("PreClick", press); b.react:SetScript("PreClick", function(...) if K.shared then press(...) end end)
end
K.view = function() return b end
local function lines(l, how) local o, n = {}, 0; for _, id in ipairs(l) do local s = how .. K.Name(id); if n + #s + 1 <= 255 then o[#o + 1] = s; n = n + #s + 1 end end return table.concat(o, "\n") end
-- F with Shift is SHIFT-F, in the order the game wants; nil when the key holds that one already
local function with(key, mod)
  if key == "" then return end
  local has, last = {}, key
  for _, m in ipairs({ "ALT", "CTRL", "SHIFT" }) do if ("-" .. key):find("%-" .. m .. "%-") then has[m] = true end end
  last = key:gsub("^ALT%-", ""):gsub("^CTRL%-", ""):gsub("^SHIFT%-", "")
  if has[mod] then return end
  has[mod] = true
  return (has.ALT and "ALT-" or "") .. (has.CTRL and "CTRL-" or "") .. (has.SHIFT and "SHIFT-" or "") .. last
end
K.With = with
function K.Texts()
  local react, t = {}, {}
  for _, e in ipairs((K.List())) do if e.key and K.Mine(e.id) then react[#react + 1] = e.id end end
  local k = A.db.k
  t.react = lines(react, "/cast "); t.kick = lines(K.Kicks(), "/cast [harm,nodead] ")
  local o = K.Order()
  if #o == 1 then t.fin = "/cast [harm,nodead] " .. K.Name(o[1]) elseif #o > 1 then local n = {}; for i, id in ipairs(o) do n[i] = K.Name(id) end t.fin = "/castsequence [harm,nodead] reset=combat " .. table.concat(n, ", ") else t.fin = "" end
  t.kill = K.Kill() and "/cast [harm,nodead] " .. K.Name(EVIS) or ""
  -- all on one press: your answers, then the interrupt (or the other way round), then the finisher (the game reads 255 letters)
  local all, kept = {}, {}
  local one = k.kick.mod == "SAME" and t.kick ~= "" and t.kick or nil
  if one and k.kick.first then all[1] = one end
  local tail = k.fin.mod == "SAME" and t.fin or ""
  local left = 255 - (one and #one + 1 or 0) - (tail ~= "" and #tail + 1 or 0)
  for line in t.react:gmatch("[^\n]+") do if #line + 1 <= left then left = left - #line - 1; all[#all + 1] = line; kept[line:sub(7)] = true end end
  if one and not k.kick.first then all[#all + 1] = one end          -- (an answer that is open goes before the interrupt: Kick would take the energy it needs)
  if tail ~= "" then all[#all + 1] = tail end
  t.react = table.concat(all, "\n")
  return t, o, kept
end
-- which key does what. The first one that asks for a key gets it
function K.Plan(t)
  local d, o, taken = A.db.k, {}, {}
  K.clash = nil
  for _, k in ipairs({ "react", "kick", "fin", "kill" }) do
    if t[k] ~= "" and not (k ~= "react" and (d[k].mod == "SAME" or d[k].mod == "NONE")) then
      local key = k == "react" and d.key or d[k].mod == "OWN" and d[k].key or d[k].mod ~= "OWN" and with(d.key, d[k].mod) or nil
      if key and key ~= "" then if taken[key] then K.clash = key else taken[key] = true; o[k] = key end elseif d.key ~= "" and k ~= "react" and d[k].mod ~= "OWN" then K.clash = d.key end
    end
  end
  return o
end
function K.Write()
  if not (A.ready and A.db and (A.db.k.on or b)) then return end
  A:Safe("keys", function()
    build(); K.Learn()
    local t, o, kept = K.Texts(); K.kept, K.shared = kept, A.db.k.fin.mod == "SAME"; local plan = K.On() and K.Plan(t) or {}
    ClearOverrideBindings(b.react)
    for _, k in ipairs({ "react", "kick", "fin", "kill" }) do
      b[k]:SetAttribute("macrotext", t[k])
      if plan[k] then SetOverrideBindingClick(b.react, true, plan[k], b[k]:GetName()) end
    end
    if t.fin ~= K.finText then K.finText = t.fin; restart() end
    local d = A.db.k; local kick, fin = d.kick.mod == "SAME" and plan.react or plan.kick, d.fin.mod == "SAME" and plan.react or plan.fin
    seq, K.keys, K.texts = o, { react = plan.react, kick = kick, snd = fin, expose = fin, kill = plan.kill }, t
    if at > #seq then restart() end
    K.Soon()
  end)
end

-- ---------------------------------------------------------------- what happens
local job
function K.Clock(fight) local go = K.On() and fight; if go and not job then job = A:Every(0.15, K.Paint) elseif not go and job then job = A:Stop(job) end end          -- (what runs out has no moment of its own)
function K.Forget() wipe(open); wipe(lit); wipe(cools); isOn = {}; snd, armor, held = nil, nil, nil; wipe(armors); if not InCombatLockdown() then restart() end for _, g in pairs(A.groups) do for _, f in ipairs(g.icons) do if f.dressed then f.dressed = nil; clear(f) end end end end
-- Second Nature did this before: its key and its list come along once, and it steps back
function K.Take()
  local k = A.db.k
  if k.took then return end
  local o = A.hub.addons.secondnature; if not (o and o.db and o.db.on and type(o.db.key) == "string") then return end
  k.took = true
  if o.db.key == "" or k.key ~= "" then return end
  k.key, k.on = o.db.key, true
  for c, l in pairs(o.db.list or {}) do if type(l) == "table" then k.react[c] = A.Copy(l) end end
  K.Check(A.db)
end
local stepped
function K.Tell() local now = K.On() and "on" .. A.db.k.key or false; if now == stepped then return end stepped = now; local o = A.hub.addons.secondnature; if o and o.Changed and o.ready then o:Changed("key") end end
local function swing(what) return function(_, how)
  how = P(how); if type(how) ~= "string" or not K.On() then return end
  for _, e in ipairs((K.List())) do local w = K.WHAT[e.id]; if w and w[what] and w[what][how] then open[K.Name(e.id) or ""] = GetTime() + OPEN end end
  K.Soon()
end end
A:OnUnit("UNIT_COMBAT", "player", swing("got")); A:OnUnit("UNIT_COMBAT", "target", swing("hit"))
A:OnUnit("UNIT_SPELLCAST_SENT", "player", function(_, _, cast, id)
  id = P(id); if not (id and K.On()) then return end
  local n = K.Name(id)
  if began and seq[at] and K.Name(seq[at]) == n then waiting = P(cast) or n end
  if K.Rogue() and (n == K.Name(SND) or n == K.Name(EXPOSE) or n == K.Name(EVIS)) then          -- (kept for a look at it later: could the points be read, and how many were spent)
    local g = A.sv.global; g.fin = type(g.fin) == "table" and g.fin or {}; table.insert(g.fin, { t = math.floor(GetTime()), s = n, p = points() or "hidden" }); while #g.fin > 20 do table.remove(g.fin, 1) end
  end
  if K.Rogue() and n == K.Name(SND) then held = { w = {} }; for i = 1, 5 do held.w[i] = exactly(i) end end
end)
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, cast, id)
  id = P(id); if not (id and K.On()) then return end
  local n = K.Name(id); if not n then return end
  open[n] = nil
  if K.Rogue() then
    if n == K.Name(SND) then snd = { at = GetTime(), w = held and held.w or { 0, 0, 0, 0, 0 } }; if not held then snd.w[A.db.k.fin.snd] = 1 end held = nil
    elseif n == K.Name(EXPOSE) then armor = { at = GetTime(), on = guid() }; if armor.on then armors[armor.on] = armor end end
    if waiting and (waiting == P(cast) or waiting == n) then waiting = nil; at = at + 1; if at > #seq then restart() end end
  end
  K.Soon()
end)
for _, e in ipairs({ "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED" }) do A:OnUnit(e, "player", function(_, cast) if waiting and waiting == P(cast) then waiting, held = nil, nil end end) end
for _, e in ipairs({ "START", "STOP", "FAILED", "INTERRUPTED", "SUCCEEDED", "CHANNEL_START", "CHANNEL_STOP", "INTERRUPTIBLE", "NOT_INTERRUPTIBLE" }) do A:OnUnit("UNIT_SPELLCAST_" .. e, "target", function() if K.On() then K.Soon() end end) end
A:OnUnit("UNIT_POWER_UPDATE", "player", function() if K.On() then K.Soon() end end)
A:OnUnit("UNIT_AURA", "player", function() if K.On() and not InCombatLockdown() then readBuff(); K.Soon() end end)
A:On("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", function(id) id = P(id); if id then lit[id] = true; K.Soon() end end)
A:On("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", function(id) id = P(id); if id then lit[id] = nil; K.Soon() end end)
for _, e in ipairs({ "SPELL_UPDATE_USABLE", "UPDATE_SHAPESHIFT_FORM", "PLAYER_ALIVE", "PLAYER_UNGHOST" }) do A:On(e, function() if K.On() then K.Soon() end end) end
A:On("SPELL_UPDATE_COOLDOWN", function() if K.On() then note(); K.Soon() end end)
A:On("PLAYER_DEAD", function() restart(); snd, armor = nil, nil; K.Soon() end)
A:On("PLAYER_TARGET_CHANGED", function()
  if not K.On() then return end
  for _, e in ipairs((K.List())) do local w = K.WHAT[e.id]; if w and w.hit then open[K.Name(e.id) or ""] = nil end end
  local g = guid(); armor = g and armors[g] or nil          -- (another one: his armor is whole, unless you were on him before)
  meet(); K.Soon()
end)
A:On("PLAYER_REGEN_DISABLED", function() K.trying = nil; K.Clock(true); K.Soon() end)
A:On("PLAYER_REGEN_ENABLED", function() K.Clock(false); restart(); wipe(armors); if armor and armor.on then armors[armor.on] = armor end if K.On() then readBuff() end K.Soon() end)
A:On("SPELLS_CHANGED", function() wipe(ranks); if A.ready then K.Write() end end)
A:On("SPELL_TEXT_UPDATE", function() if A.ready and K.On() and K.Rogue() and #len == 0 then K.Learn(); if #len > 0 then K.Write() end end end)
