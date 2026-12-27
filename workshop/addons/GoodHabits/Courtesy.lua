-- Courtesies: small kindnesses for people who aren't in your group.
-- The game never lets an addon cast by itself: one press of the button (or its key) is one spell, on the person it names. Saying thank you goes by itself.
-- It looks at people whose name bars are shown, at your target and at whom you point at, and only between fights: during one the game hides buffs and locks buttons.
local _, A = ...
local U, H = A.UI, A.H
local P = A.Plain
local N = { given = {}, back = {}, thanked = {} }
A.N = N
-- what each class gives others: first rank, the version for a whole group, who has use for it
N.GIVE = { PRIEST = { { 1243, 21562 }, { 14752, 27681, "mana" } }, MAGE = { { 1459, 23028, "mana" } }, DRUID = { { 1126, 21849 }, { 467 } }, PALADIN = { { 19742, 25894, "mana" }, { 19740, 25782, "other" } } }
-- one short heal per class (you can name another)
N.HEAL = { PRIEST = { 2061, 2050 }, PALADIN = { 19750, 635 }, SHAMAN = { 8004, 331 }, DRUID = { 8936, 5185 } }
local book
-- every rank you know, lowest first: { id, level }
local function ranks(id)
  if not book then
    book = {}
    local B, bank = C_SpellBook, Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    for l = 1, B.GetNumSpellBookSkillLines() do local line = B.GetSpellBookSkillLineInfo(l)
      for i = (line and line.itemIndexOffset or 0) + 1, line and line.itemIndexOffset + line.numSpellBookItems or 0 do local it = B.GetSpellBookItemInfo(i, bank)
        if it and it.spellID and it.name and not it.isPassive and (it.itemType == nil or it.itemType == Enum.SpellBookItemType.Spell) then book[it.name] = book[it.name] or {}; table.insert(book[it.name], { id = it.spellID, level = P(C_Spell.GetSpellLevelLearned(it.spellID), 0), rank = it.subName }) end
      end
    end
    for _, l in pairs(book) do table.sort(l, function(a, b) return a.level < b.level or a.level == b.level and a.id < b.id end) end
  end
  local n = id and C_Spell.GetSpellName(id)
  return n and book[n], n
end
function N.Forget() book = nil end
local function class() local _, c = UnitClass("player"); return c end
function N.Gives()
  local o = {}
  for _, g in ipairs(N.GIVE[class()] or {}) do if ranks(g[1]) then o[#o + 1] = g end end
  for _, id in ipairs(A.db.giveExtra) do if ranks(id) then o[#o + 1] = { id } end end
  return o
end
function N.Healing()
  if A.db.healSpell > 0 and ranks(A.db.healSpell) then return A.db.healSpell end
  for _, id in ipairs(N.HEAL[class()] or {}) do if ranks(id) then return id end end
end
-- a person outside your group you can help right now: their full name, or nil
local function person(u)
  if not UnitExists(u) or P(UnitIsPlayer(u)) ~= true or P(UnitIsUnit(u, "player"), true) or not P(UnitCanAssist("player", u), false) then return end
  if P(UnitIsDeadOrGhost(u), true) or P(UnitIsConnected(u), true) == false or P(UnitInParty(u), false) or P(UnitInRaid(u), false) then return end
  if A.db.noPvp and P(UnitIsPVP(u), false) and not P(UnitIsPVP("player"), false) then return end          -- (helping them would make you a target too)
  local n, realm = UnitName(u); n, realm = P(n), P(realm)
  if not n or n == "" then return end
  return realm and realm ~= "" and n .. "-" .. realm or n
end
N.Person = person
local function near(id, u) return P(C_Spell.IsSpellInRange(id, u)) == true end
-- what runs on somebody, by name; nil when the game doesn't say
local function auras(u)
  local o = {}
  for i = 1, 40 do
    local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, u, i, "HELPFUL")
    if not ok or A.Secret(a) then return end
    if not a then return o end
    local n, id = P(a.name), P(a.spellId)
    if not n or not id then return end
    o[n] = id
  end
  return o
end
-- the best buff this person has use for: the spell id, or nil. A lower rank than you would give counts as missing
function N.Wants(u, who)
  local have
  for _, g in ipairs(N.Gives()) do
    local l, n = ranks(g[1])
    local mana = P(UnitPowerType(u)) == 0
    if (g[3] ~= "mana" or mana) and (g[3] ~= "other" or not mana) and (N.given[who .. n] or 0) < GetTime() then
      local level, best = P(UnitLevel(u), 0), nil
      for _, r in ipairs(l) do if level <= 0 or r.level <= level + 10 then best = r end end          -- (a rank far above their level would be refused)
      if best and best ~= l[#l] and (best.rank or "") == "" then best = nil end          -- (the game has not told us the ranks yet)
      if best and near(best.id, u) and P(C_Spell.IsSpellUsable(best.id)) ~= false then
        have = have or auras(u); if not have then return end
        local theirs, whole = have[n], g[2] and have[C_Spell.GetSpellName(g[2]) or ""]
        if not whole and (not theirs or P(C_Spell.GetSpellLevelLearned(theirs), 99) < best.level) then return best.id, n, best.rank, theirs ~= nil end
      end
    end
  end
end
-- ---------------------------------------------------------------- the button, and the people who are hurt underneath
local box, btn, rows, job, key
local function secure(name, parent) local b = CreateFrame("Button", name, parent, "SecureActionButtonTemplate"); b:RegisterForClicks("AnyUp"); b:SetAttribute("useOnKeyDown", false); b:SetAttribute("type", "macro"); return b end
-- targets them, casts, and gives you your own target back
local function macro(u, who, spell, rank)
  local cast = spell .. (rank and rank ~= "" and "(" .. rank .. ")" or "")
  -- (first nobody, then them by name: when they have walked off there is no target and no cast, never somebody else)
  return "/cleartarget\n/targetexact " .. who .. "\n/cast [@target,help,nodead] " .. cast .. (u == "target" and "" or UnitExists("target") and "\n/targetlasttarget" or "\n/cleartarget")
end
local STEP = {}
local function hurt() local at = A.db.healAt; if not STEP[at] then local c = C_CurveUtil.CreateCurve(); c:SetType(Enum.LuaCurveType.Step); c:AddPoint(0, 1); c:AddPoint(at / 100, 0); STEP[at] = c end return STEP[at] end
local function build()
  if box then return end
  box = CreateFrame("Frame", "GoodHabitsCourtesy", UIParent, "SecureHandlerStateTemplate"); box:SetSize(190, 60); box:SetFrameStrata("MEDIUM"); box:EnableMouse(false)
  btn = secure("GoodHabitsGive", box); btn:SetSize(44, 44); btn:SetPoint("TOPLEFT")
  btn.glow = btn:CreateTexture(nil, "BACKGROUND"); btn.glow:SetTexture(U.M .. "glow"); btn.glow:SetBlendMode("ADD"); btn.glow:SetPoint("TOPLEFT", -18, 18); btn.glow:SetPoint("BOTTOMRIGHT", 18, -18); U.Wear(btn.glow, "gold", 0.8, "tint")
  btn.pic = U.Icon(btn, 44); btn.pic:SetPoint("CENTER"); btn.edge = U.Edge(btn, "gold", 1)
  btn.name = U.NameText(btn, 13); btn.name:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE"); btn.name:SetPoint("TOPLEFT", btn, "TOPRIGHT", 8, -5); btn.name:SetWidth(136); btn.name:SetWordWrap(false)
  btn.why = U.WorldText(btn, 11, "soft"); btn.why:SetPoint("TOPLEFT", btn.name, "BOTTOMLEFT", 0, -3)
  btn:HookScript("PostClick", function() if btn.who then N.given[btn.who .. btn.spell] = GetTime() + 20; N.back[btn.who] = nil; C_Timer.After(0.2, N.Look) end end)          -- (then the next one gets a turn)
  U.Hint(btn, "Courtesy", "One click casts it on the person it names, and gives you your own target back.")
  rows = {}
  for i = 1, 5 do
    local r = secure("GoodHabitsHeal" .. i, box); rows[i] = r; r:SetSize(190, 24); r:SetPoint("TOPLEFT", 0, -50 - (i - 1) * 27)
    -- (always there, faintly, so you never click on something you can't see; bright when they are hurt)
    r.back = U.Round(r, "bg", 0.55); r.back:SetPoint("TOPLEFT", 25, 0); r.back:SetPoint("BOTTOMRIGHT"); r.dim = U.NameText(r, 12); r.dim:SetPoint("LEFT", 31, 0); r.dim:SetPoint("RIGHT", -6, 0); r.dim:SetWordWrap(false); r.dim:SetAlpha(0.45)
    r.in_ = CreateFrame("Frame", nil, r); r.in_:SetAllPoints(); r.in_:EnableMouse(false)
    r.bar = U.Bar(r.in_, "4fb85a", 0.9); r.bar:SetPoint("TOPLEFT", 25, 0); r.bar:SetPoint("BOTTOMRIGHT"); r.line = U.Edge(r.bar, "bad", 1)
    r.pic = U.Icon(r.in_, 22); r.pic:SetPoint("LEFT"); r.name = U.NameText(r.bar, 12); r.name:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE"); r.name:SetPoint("LEFT", 6, 0); r.name:SetPoint("RIGHT", -6, 0); r.name:SetWordWrap(false)
    r:Hide()
  end
  RegisterStateDriver(box, "visibility", "[combat]hide;show")
  A:Piece("courtesy", box, "Courtesy button", 300, -60, { on = function() return N.Cast() end })
end
function N.Cast() return (H.on.giveBuff or H.on.buffBack or H.on.heal) and true or false end          -- (one of the three that need a press)
local function keys()
  if not box or InCombatLockdown() then return end
  ClearOverrideBindings(box); key = nil
  if (H.on.giveBuff or H.on.buffBack) and A.db.courtKey ~= "" and btn.who then SetOverrideBindingClick(box, true, A.db.courtKey, "GoodHabitsGive"); key = A.db.courtKey end          -- (only while there is somebody: otherwise the key does its normal job)
end
local function show(u, who, id, n, rank, better)
  btn.who, btn.spell = who, n
  btn:SetAttribute("macrotext", macro(u, who, n, rank))
  btn.pic:SetTexture(C_Spell.GetSpellTexture(id)); btn.name:SetText(who:match("^[^%-]+")); btn.why:SetText((N.back[who] and "buffed you" or better and "has a lower rank" or "walks by") .. (A.db.courtKey ~= "" and "  [" .. A.db.courtKey .. "]" or ""))
  btn:SetShown(A.db.courtBtn); keys()
end
local TOKENS = { "target", "mouseover" }; for i = 1, 40 do TOKENS[#TOKENS + 1] = "nameplate" .. i end
function N.Look()
  if not box or InCombatLockdown() or A.arranging then return end
  local rest = IsMounted() or P(UnitIsDeadOrGhost("player"), false) or UnitInVehicle and P(UnitInVehicle("player"), false)
  local seen, first, second, weak = {}, nil, nil, {}
  local heal = H.on.heal and N.Healing()
  if not rest then for _, u in ipairs(TOKENS) do
    local who = person(u)
    if who and not seen[who] then
      seen[who] = true
      if not first and (H.on.giveBuff or H.on.buffBack and N.back[who]) then
        local id, n, rank, better = N.Wants(u, who)
        if id then if N.back[who] and H.on.buffBack then first = { u, who, id, n, rank, better } elseif H.on.giveBuff then second = second or { u, who, id, n, rank, better } end end
      end
      if heal and #weak < 5 and near(heal, u) then weak[#weak + 1] = { u, who }; if u == "mouseover" then N.held = { who, GetTime() + 5 } end end
    end
  end end
  local now = GetTime(); for who, t in pairs(N.back) do if t < now then N.back[who] = nil end end
  local pick = first or second
  -- whom you pointed at stays for five seconds, so the mouse can get to the button
  if pick and pick[1] == "mouseover" then N.keep = { pick, now + 5 } elseif not pick and N.keep and N.keep[2] > now and (N.given[N.keep[1][2] .. N.keep[1][4]] or 0) < now and not rest then pick = N.keep[1] end
  if N.held and N.held[2] > now and not seen[N.held[1]] and heal and not rest and #weak < 5 then for i, r in ipairs(rows) do if r.who == N.held[1] and r:IsShown() then table.insert(weak, math.min(i, #weak + 1), { nil, N.held[1] }) break end end end
  if pick then local m = pick[1] .. pick[2] .. pick[3]; if btn.is ~= m .. tostring(UnitExists("target")) .. A.db.courtKey then btn.is = m .. tostring(UnitExists("target")) .. A.db.courtKey; show(unpack(pick, 1, 6)) end
  elseif btn.who or btn:IsShown() then btn.who, btn.is = nil, nil; btn:SetAttribute("macrotext", ""); btn:Hide(); keys() end
  -- the game hides how hurt somebody is: it decides itself, by the health, whether a row can be seen
  for i, r in ipairs(rows) do
    local w = weak[i]
    if w then
      local _, n = ranks(heal)
      local short = w[2]:match("^[^%-]+")
      r.who = w[2]; r:SetAttribute("macrotext", macro(w[1], w[2], n)); r.pic:SetTexture(C_Spell.GetSpellTexture(heal)); r.name:SetText(short); r.dim:SetText(short)
      if w[1] then r.bar:SetMinMaxValues(0, UnitHealthMax(w[1])); r.bar:SetValue(UnitHealth(w[1])); r.in_:SetAlpha(UnitHealthPercent(w[1], false, hurt())) end
      r:Show()
    else r.who = nil; r:Hide() end
  end
end
local function sample()
  btn.pic:SetTexture(135932); btn.name:SetText("Somebody"); btn.why:SetText("walks by"); btn:SetShown(H.on.giveBuff or H.on.buffBack or false)
  for i, r in ipairs(rows) do r:SetShown(H.on.heal and i == 1 or false); r.in_:SetAlpha(1); r.pic:SetTexture(136048); r.name:SetText("Hurt stranger"); r.bar:SetMinMaxValues(0, 1); r.bar:SetValue(0.35) end
end
function N.Refresh()
  local want = A:Live() and N.Cast()
  if want then
    A:Safe("courtesy", function() build(); btn.is = nil; if A.arranging then sample() else N.Look() end end)
    job = job or A:Every(0.4, N.Look)
  else
    job = A:Stop(job)
    if box then A:Safe("courtesy", function() btn.who, btn.is = nil, nil; btn:Hide(); for _, r in ipairs(rows) do r:Hide() end ClearOverrideBindings(box) end) end
  end
end
-- ---------------------------------------------------------------- who buffed you
local function mineToo(u) return P(UnitIsUnit(u, "player"), true) or P(UnitInParty(u), false) or P(UnitInRaid(u), false) end
local function buffed(fn) return function(unit, info)
  if P(unit) ~= "player" or InCombatLockdown() or A.Secret(info) or type(info) ~= "table" or P(info.isFullUpdate, true) then return end
  local list = info.addedAuras; if A.Secret(list) or type(list) ~= "table" then return end
  for _, a in ipairs(list) do
    if not A.Secret(a) and P(a.isHelpful) == true and P(a.duration, 0) >= 60 then          -- (a real buff, not a heal that ticks)
      local u = P(a.sourceUnit)
      if u and P(UnitIsPlayer(u)) == true and not mineToo(u) then local n, realm = UnitName(u); n, realm = P(n), P(realm); if n then fn(realm and realm ~= "" and n .. "-" .. realm or n, u) end end
    end
  end
end end
local off = function() N.Refresh() end
H.Habit({ id = "giveBuff", moment = "Courtesies", name = "Buff people walking by", about = "A button lights up when somebody near lacks your buff, or has a lower rank. One press each.", On = off, Off = off, courtesy = true })
H.Habit({ id = "buffBack", moment = "Courtesies", name = "Buff people back", about = "Who buffs you comes first on the same button.", On = off, Off = off, ev = { UNIT_AURA = buffed(function(who) N.back[who] = GetTime() + 60 end) }, courtesy = true })
H.Habit({ id = "heal", moment = "Courtesies", name = "Heal strangers in trouble", about = "People near you stand in a faint row. It lights up when they are badly hurt: click it.", On = off, Off = off, courtesy = true })
H.Habit({ id = "thank", moment = "Courtesies", name = "Thank who buffs me", about = "By itself, with an emote. Everybody once in ten minutes, never in a fight.", ev = { UNIT_AURA = buffed(function(who)
  if (N.thanked[who] or 0) > GetTime() then return end
  N.thanked[who] = GetTime() + 600
  C_Timer.After(1 + math.random(), function() if H.on.thank and not InCombatLockdown() and not P(UnitIsDeadOrGhost("player"), false) then A.Try(C_ChatInfo.PerformEmote, A.db.thankHow, who) end end)
end) } })
A:On("SPELLS_CHANGED", N.Forget) A:On("SPELL_TEXT_UPDATE", N.Forget)
A:On("PLAYER_TARGET_CHANGED", function() if N.Cast() then N.Look() end end)
A:On("PLAYER_REGEN_DISABLED", function() if box then ClearOverrideBindings(box); key, btn.is = nil, nil end end)          -- (in a fight the key is your normal key; this comes just before the lock)
A:On("PLAYER_REGEN_ENABLED", function() if N.Cast() then N.Look() end end)
N.view = function() return box, btn, rows end
