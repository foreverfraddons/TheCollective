-- Courtesies: small kindnesses for people who aren't in your group.
-- The game never lets an addon cast by itself: one press of the button (or its key) is one spell, on the person it names. Saying thank you goes by itself.
-- It looks at people whose name bars are shown, at your target and at whom you point at, and only between fights: during one the game hides buffs and locks buttons.
local _, A = ...
local U, H = A.UI, A.H
local P = A.Plain
local N = { given = {}, back = {}, thanked = {}, moved = {}, asking = {} }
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
-- (on Forever everybody has two names, and the game wants both with its own sign between them: "First Second")
local function full(u)
  local n, second = UnitName(u); n, second = P(n), P(second)
  if not n or n == "" then return end
  local C = rawget(_G, "Constants"); local sign = C and C.CharacterNameSeparatorConsts and C.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR or " "
  return second and second ~= "" and n .. sign .. second or n, n
end
N.Full = full
local calls = {}          -- (the full name -> what to call them on the button)
local long = {}          -- (who it is -> the fullest name we have seen)
local function person(u)
  if not UnitExists(u) or P(UnitIsPlayer(u)) ~= true or P(UnitIsUnit(u, "player"), true) or not P(UnitCanAssist("player", u), false) then return end
  if P(UnitIsDeadOrGhost(u), true) or P(UnitIsConnected(u), true) == false or P(UnitInParty(u), false) or P(UnitInRaid(u), false) then return end
  if A.db.noPvp and P(UnitIsPVP(u), false) and not P(UnitIsPVP("player"), false) then return end          -- (helping them would make you a target too)
  local who, n = full(u); if not who then return end
  local id_ = P(UnitGUID(u)) or who; if long[id_] and #long[id_] > #who then who = long[id_] else long[id_] = who end
  calls[who] = n
  return who, id_          -- (the same person can be seen in two ways, once without the second name: this tells them apart for sure)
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
-- the best buff this person has use for: the spell id, or nil. Whoever has it already is left alone, whatever its rank (unless you want lower ranks replaced)
function N.Wants(u, id_)
  local have
  for _, g in ipairs(N.Gives()) do
    local l, n = ranks(g[1])
    local mana = P(UnitPowerType(u)) == 0
    local group = g[2] and C_Spell.GetSpellName(g[2])
    local known = group or not g[2] or C_Spell.DoesSpellExist and C_Spell.DoesSpellExist(g[2]) == false          -- (the game loads names when asked: until then we could not see the version for a whole group on them)
    if not known then          -- (no answer after ten seconds: go on without it)
      if not N.asking[g[2]] then N.asking[g[2]] = GetTime() + 10; if C_Spell.RequestLoadSpellData then C_Spell.RequestLoadSpellData(g[2]) end end
      known = N.asking[g[2]] < GetTime()
    end
    if known and (g[3] ~= "mana" or mana) and (g[3] ~= "other" or not mana) then
      local level, best = P(UnitLevel(u), 0), nil
      for _, r in ipairs(l) do if level <= 0 or r.level <= level + 10 then best = r end end          -- (a rank far above their level would be refused)
      if best and best ~= l[#l] and (best.rank or "") == "" then best = nil end          -- (the game has not told us the ranks yet)
      if best and near(best.id, u) and P(C_Spell.IsSpellUsable(best.id)) ~= false then
        have = have or auras(u); if not have then return end
        local theirs, whole = have[n], group and have[group]
        local low = theirs and A.db.giveBetter and P(C_Spell.GetSpellLevelLearned(theirs), 0) or 0
        if whole or theirs and not (low > 0 and low < best.level) then N.given[id_ .. n] = nil end          -- (the game shows it to us: from here on what we see counts)
        if not whole and (N.given[id_ .. n] or 0) < GetTime() and (not theirs or low > 0 and low < best.level) then return best.id, n, best ~= l[#l] and best.rank or nil, theirs ~= nil end          -- (your highest needs no rank in the line)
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
-- how the button and a row look: the same here and in the editor
local function face(b)
  b.glow = b:CreateTexture(nil, "BACKGROUND"); b.glow:SetTexture(U.M .. "glow"); b.glow:SetBlendMode("ADD"); U.Wear(b.glow, "gold", 0.8, "tint")
  b.pic = U.Icon(b, 44); b.pic:SetPoint("CENTER"); b.edge = U.Edge(b, "gold", 1)
  b.name = U.NameText(b, 13); b.name:SetWordWrap(false); b.why = U.WorldText(b, 11, "soft"); b.why:SetWordWrap(false)
  A:Part(b, "pic", "Icon", b.pic, { noSize = true, noMove = true }); A:Part(b, "glow", "Glow", b.glow, { noMove = true }); A:Part(b, "name", "Name", b.name, { text = true }); A:Part(b, "why", "Why them", b.why, { text = true })
end
local function hurtFace(r)
  -- (all of it lies on one frame: the game decides by the hidden health whether that can be seen)
  r.in_ = CreateFrame("Frame", nil, r); r.in_:SetAllPoints(); r.in_:EnableMouse(false)
  r.bar = U.Bar(r.in_, "4fb85a", 0.9); r.line = U.Edge(r.bar, "bad", 1)
  r.pic = U.Icon(r.in_, 22); r.name = U.NameText(r.bar, 12); r.name:SetWordWrap(false)
  A:Part(r, "pic", "Icon", r.pic); A:Part(r, "bar", "Health bar", r.bar, { noSize = true, bar = true, line = r.line }); A:Part(r, "name", "Name", r.name, { text = true })
end
function N.Dress(b, kind)
  local d = A.db.court
  if kind == "courtesy" then
    local s, right = d.size, d.words ~= "left"
    b:SetSize(s, s); b.pic:SetSize(s, s); b.glow:ClearAllPoints(); b.glow:SetPoint("TOPLEFT", -s * 0.41, s * 0.41); b.glow:SetPoint("BOTTOMRIGHT", s * 0.41, -s * 0.41)
    b.name:SetFont(STANDARD_TEXT_FONT, d.font, "OUTLINE"); b.why:SetFont(U.FONT, math.max(8, d.font - 2), "OUTLINE"); b.name:SetWidth(d.font * 10.5); b.why:SetWidth(d.font * 10.5)
    b.name:ClearAllPoints(); b.why:ClearAllPoints()
    if d.words == "under" then b.name:SetPoint("TOP", b, "BOTTOM", 0, -4); b.why:SetPoint("TOP", b.name, "BOTTOM", 0, -2) else local a, z = right and "LEFT" or "RIGHT", right and "RIGHT" or "LEFT"; b.name:SetPoint("BOTTOM" .. a, b, z, right and 8 or -8, 1); b.why:SetPoint("TOP" .. a, b, z, right and 8 or -8, -2) end
    local j = d.words == "under" and "CENTER" or right and "LEFT" or "RIGHT"; b.name:SetJustifyH(j); b.why:SetJustifyH(j)
    b.name:SetShown(d.words ~= "none"); b.why:SetShown(d.words ~= "none")
  else
    local w, h = d.w, d.h
    b:SetSize(w, h); b.pic:SetSize(h - 2, h - 2); b.pic:ClearAllPoints(); b.pic:SetPoint("LEFT")
    b.bar:ClearAllPoints(); b.bar:SetPoint("TOPLEFT", h + 1, 0); b.bar:SetPoint("BOTTOMRIGHT")
    local f = math.max(8, math.floor(h / 2)); b.name:SetFont(STANDARD_TEXT_FONT, f, "OUTLINE"); b.name:ClearAllPoints(); b.name:SetPoint("LEFT", 6, 0); b.name:SetPoint("RIGHT", -6, 0)
  end
  A:Fit(b, kind)
end
-- for the editor: the same thing without the click
function N.Make(h, kind) local f = CreateFrame("Frame", nil, h); f:SetPoint("CENTER"); if kind == "courtesy" then face(f) else hurtFace(f) end return f end
function N.Draw(f, kind)
  N.Dress(f, kind)
  if kind == "courtesy" then f.pic:SetTexture(135932); f.name:SetText("Tamsin"); f.why:SetText("walks by") else f.pic:SetTexture(136048); f.name:SetText("Hurt stranger"); f.bar:SetMinMaxValues(0, 1); f.bar:SetValue(0.35) end
end
function N.Lay()          -- (out of a fight only: these are buttons that cast)
  if not box then return end
  local d = A.db.court; N.Dress(btn, "courtesy")
  local under = d.words == "under" and d.font * 2 + 12 or 0
  for i, r in ipairs(rows) do N.Dress(r, "hurt"); r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -d.size - 6 - under - (i - 1) * (d.h + 3)) end
  box:SetSize(math.max((d.words == "right" or d.words == "left") and d.size + 8 + d.font * 10.5 or d.size, H.on.heal and d.w or 0), d.size + under + (H.on.heal and 5 * (d.h + 3) + 6 or 0))
end
-- ---------------------------------------------------------------- the game only shows an addon people whose names it draws as name bars. While you want to help people passing by, those are on for friendly players (their names only)
local BARS, ONLY = "nameplateShowFriendlyPlayers", "nameplateShowOnlyNameForFriendlyPlayerUnits"
function N.Names(on)
  A:Safe("names", function()
    local g = A.sv.global; g.names = type(g.names) == "table" and g.names or {}; local was = g.names[A.char]          -- (how this character had them)
    if on and A.db.courtSee then
      if was == nil and C_CVar.GetCVar(BARS) ~= "1" then g.names[A.char] = C_CVar.GetCVar(ONLY) or "0"; C_CVar.SetCVar(ONLY, "1"); C_CVar.SetCVar(BARS, "1") end
    elseif was then g.names[A.char] = nil; C_CVar.SetCVar(BARS, "0"); C_CVar.SetCVar(ONLY, was) end
  end)
end
local function build()
  if box then return end
  box = CreateFrame("Frame", "GoodHabitsCourtesy", UIParent, "SecureHandlerStateTemplate"); box:SetSize(190, 60); box:SetFrameStrata("MEDIUM"); box:EnableMouse(false)
  btn = secure("GoodHabitsGive", box); btn:SetPoint("TOPLEFT"); face(btn)
  btn:HookScript("PostClick", function() if btn.who then N.given[btn.id .. btn.spell] = GetTime() + 3; N.asked = { btn.id, btn.spell, GetTime() + 5, calls[btn.who], nil, btn.who }; C_Timer.After(0.2, N.Look) end end)          -- (then the next one gets a turn; when the spell really went off, for longer)
  U.Hint(btn, "Courtesy", "One click casts it on the person it names, and gives you your own target back.")
  rows = {}
  for i = 1, 5 do
    local r = secure("GoodHabitsHeal" .. i, box); rows[i] = r; hurtFace(r); r:Hide()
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
local function show(u, who, id, n, rank, better, id_)
  btn.who, btn.spell, btn.id = who, n, id_
  btn:SetAttribute("macrotext", macro(u, who, n, rank))
  btn.pic:SetTexture(C_Spell.GetSpellTexture(id)); btn.name:SetText(calls[who] or who); btn.why:SetText((N.back[id_] and "buffed you" or better and "has a lower rank" or "walks by") .. (A.db.courtKey ~= "" and "  [" .. A.db.courtKey .. "]" or ""))
  btn:SetShown(A.db.courtBtn); keys()
end
local TOKENS = { "target", "mouseover" }; for i = 1, 40 do TOKENS[#TOKENS + 1] = "nameplate" .. i end
function N.Look()
  if not box or InCombatLockdown() or A.arranging then return end
  local rest = IsMounted() or P(UnitIsDeadOrGhost("player"), false) or UnitInVehicle and P(UnitInVehicle("player"), false)
  local seen, first, second, weak = {}, nil, nil, {}
  local heal = H.on.heal and N.Healing()
  if not rest then for _, u in ipairs(TOKENS) do
    local who, id_ = person(u)
    if who and not seen[id_] then
      seen[id_] = true; seen[who] = true
      if not first and (H.on.giveBuff or H.on.buffBack and N.back[id_]) then
        local id, n, rank, better = N.Wants(u, id_)
        if id then if N.back[id_] and H.on.buffBack then first = { u, who, id, n, rank, better, id_ } elseif H.on.giveBuff then second = second or { u, who, id, n, rank, better, id_ } end end
      end
      if heal and #weak < 5 and (u == "target" or u == "mouseover" or (N.moved[id_] or 0) > GetTime() or N.held and N.held[1] == id_ and N.held[2] > GetTime()) and near(heal, u) then weak[#weak + 1] = { u, who, id_ }; if u == "mouseover" then N.held = { id_, GetTime() + 5 } end end
    end
  end end
  local now = GetTime(); for who, t in pairs(N.back) do if t < now then N.back[who] = nil end end for who, t in pairs(N.moved) do if t < now then N.moved[who] = nil end end
  local pick = first or second
  -- whom you pointed at stays for five seconds, so the mouse can get to the button
  if pick and pick[1] == "mouseover" then N.keep = { pick, now + 5 } elseif not pick and N.keep and N.keep[2] > now and not seen[N.keep[1][7]] and (N.given[N.keep[1][7] .. N.keep[1][4]] or 0) < now and not rest then pick = N.keep[1] end
  if N.held and N.held[2] > now and not seen[N.held[1]] and heal and not rest and #weak < 5 then for i, r in ipairs(rows) do if r.id == N.held[1] and r:IsShown() then if i <= #weak + 1 then table.insert(weak, i, { nil, r.who, r.id }) end break end end end
  if pick then local m = pick[1] .. pick[2] .. pick[3] .. pick[7]; if btn.is ~= m .. tostring(UnitExists("target")) .. A.db.courtKey then btn.is = m .. tostring(UnitExists("target")) .. A.db.courtKey; show(unpack(pick, 1, 7)) end
  elseif btn.who or btn:IsShown() then btn.who, btn.is = nil, nil; btn:SetAttribute("macrotext", ""); btn:Hide(); keys() end
  -- the game hides how hurt somebody is: it decides itself, by the health, whether a row can be seen. Whoever is above your limit is not on the screen
  for i, r in ipairs(rows) do
    local w = weak[i]
    if w then
      local _, n = ranks(heal)
      local short = calls[w[2]] or w[2]; for k, o in ipairs(weak) do if k ~= i and (calls[o[2]] or o[2]) == short then short = w[2] end end          -- (two with the same first name: both names)
      r.who, r.id = w[2], w[3]; r:SetAttribute("macrotext", macro(w[1], w[2], n)); r.pic:SetTexture(C_Spell.GetSpellTexture(heal)); r.name:SetText(short)
      if w[1] then r.bar:SetMinMaxValues(0, UnitHealthMax(w[1])); r.bar:SetValue(UnitHealth(w[1])); r.in_:SetAlpha(UnitHealthPercent(w[1], false, hurt())) end
      r:Show()
    else r.who, r.id = nil, nil; r:Hide() end
  end
end
local function sample()
  btn.pic:SetTexture(135932); btn.name:SetText("Somebody"); btn.why:SetText("walks by"); btn:SetShown(H.on.giveBuff or H.on.buffBack or false)
  for i, r in ipairs(rows) do r:SetShown(H.on.heal and i == 1 or false); r.in_:SetAlpha(1); r.pic:SetTexture(136048); r.name:SetText("Hurt stranger"); r.bar:SetMinMaxValues(0, 1); r.bar:SetValue(0.35) end
end
function N.Refresh()
  local want = A:Live() and N.Cast()
  N.Names(A:Live() and (H.on.giveBuff or H.on.heal))
  if want then
    A:Safe("courtesy", function() build(); N.Lay(); btn.is = nil; if A.arranging then sample() else N.Look() end end)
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
      if u and P(UnitIsPlayer(u)) == true and not mineToo(u) then local who = full(u); if who then fn(who, u) end end
    end
  end
end end
local off = function() N.Refresh() end
-- (the cast that belongs to the press: one you make by hand on somebody else says nothing about them)
A:OnUnit("UNIT_SPELLCAST_SENT", "player", function(_, target, cast, id)
  local q = N.asked; if not q or q[3] < GetTime() or C_Spell.GetSpellName(P(id) or 0) ~= q[2] then return end
  target, cast = P(target), P(cast)
  if target and target ~= "" and q[4] and target ~= q[4] and target ~= q[6] and target:sub(1, #q[4] + 1) ~= q[4] .. " " and target:sub(1, #q[4] + 1) ~= q[4] .. "-" then N.asked = nil elseif not q[5] then q[5] = cast end
end)
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, cast, id)
  local q = N.asked; if not q or q[3] < GetTime() or q[5] and P(cast) and P(cast) ~= q[5] then return end
  local n = A.Plain(id) and C_Spell.GetSpellName(id); if n == q[2] then N.given[q[1] .. q[2]] = GetTime() + 1200; N.back[q[1]] = nil; N.asked, N.keep = nil, nil end
end)
H.Habit({ id = "giveBuff", moment = "Courtesies", name = "Buff people walking by", about = "A button lights up when somebody near lacks your buff. One press each.", On = off, Off = off, courtesy = true })
H.Habit({ id = "buffBack", moment = "Courtesies", name = "Buff people back", about = "Who buffs you comes first on the same button.", On = off, Off = off, ev = { UNIT_AURA = buffed(function(who, u) N.back[P(UnitGUID(u)) or who] = GetTime() + 60 end) }, courtesy = true })
H.Habit({ id = "heal", moment = "Courtesies", name = "Heal strangers in trouble", about = "Somebody near you who is badly hurt shows up in a row: click it.", On = off, Off = off, courtesy = true })
H.Habit({ id = "thank", moment = "Courtesies", name = "Thank who buffs me", about = "By itself, with an emote aimed at that person. The same person at most once in 5 minutes, never in a fight.", ev = { UNIT_AURA = buffed(function(who)
  if (N.thanked[who] or 0) > GetTime() then return end
  N.thanked[who] = GetTime() + 300          -- (each person has a rest of their own)
  C_Timer.After(1 + math.random(), function() if H.on.thank and not InCombatLockdown() and not P(UnitIsDeadOrGhost("player"), false) then A.Try(C_ChatInfo.PerformEmote, A.db.thankHow, who) end end)
end) } })
-- somebody else's stronger one is on them: the game says so when you try
A:On("UI_ERROR_MESSAGE", function(_, text) local q = N.asked; local no = rawget(_G, "SPELL_FAILED_AURA_BOUNCED"); if q and q[3] >= GetTime() and no and P(text) == no then N.given[q[1] .. q[2]] = GetTime() + 600; N.asked, N.keep = nil, nil; N.Look() end end)
-- whose health moves is worth a look: that tells apart who is hurt, or heals up, from everybody who just stands there
A:On("UNIT_HEALTH", function(u)
  u = P(u); if not H.on.heal or type(u) ~= "string" or InCombatLockdown() or not (u == "target" or u == "mouseover" or u:find("^nameplate")) or P(UnitIsPlayer(u)) ~= true then return end
  local id_ = P(UnitGUID(u)) or full(u); if id_ then N.moved[id_] = GetTime() + 15 end
end)
A:On("SPELLS_CHANGED", N.Forget)
A:On("SPELL_TEXT_UPDATE", N.Forget)
A:On("PLAYER_TARGET_CHANGED", function() if N.Cast() then N.Look() end end)
A:On("PLAYER_REGEN_DISABLED", function() if box then ClearOverrideBindings(box); key, btn.is = nil, nil end end)          -- (in a fight the key is your normal key; this comes just before the lock)
A:On("PLAYER_REGEN_ENABLED", function() if N.Cast() then N.Look() end end)
N.view = function() return box, btn, rows end
