-- One frame: picture, bars, words, signs, cast bar. Health and power are hidden numbers: they go straight from the game into bars, texts and curves.
local _, A = ...
local U = A.UI
local P = A.Plain
local F = {}
A.F = F
local PCOL = { [0] = "3f74cf", [1] = "d8483c", [2] = "d88a3c", [3] = "f0d23c" }
local GREY = "6a6a6a"
-- ---------------------------------------------------------------- curves: how something looks at a given health, without us knowing the health
local curves = {}
local function step(key, at, low, high)
  local id = key .. at .. low .. high
  if not curves[id] and C_CurveUtil then local c = C_CurveUtil.CreateCurve(); c:SetType(Enum.LuaCurveType.Step); c:AddPoint(0, low); c:AddPoint(at, high); curves[id] = c end
  return curves[id]
end
local hundred
local function percent(u) if not hundred and C_CurveUtil then hundred = C_CurveUtil.CreateCurve(); hundred:AddPoint(0, 0); hundred:AddPoint(1, 100) end return UnitHealthPercent(u, false, hundred) end
function F.ByHealth(f, u, at, low, high) local c = step("h", at, low, high); if c then f:SetAlpha(UnitHealthPercent(u, false, c)) end end

function F.New(parent, key)
  local b = CreateFrame("Frame", nil, parent)
  b.key = key; b:SetAllPoints()
  b.hp = U.Bar(b, "4fb85a", 0.85); b.pp = U.Bar(b, PCOL[0], 0.85)
  b.hpLine = U.Edge(b.hp, "foot", 1); b.ppLine = U.Edge(b.pp, "foot", 1)
  -- healing on its way, and shields: two bars hung on the end of the health bar
  b.clip = CreateFrame("Frame", nil, b.hp); b.clip:SetAllPoints(); b.clip:SetClipsChildren(true)
  b.heal = CreateFrame("StatusBar", nil, b.clip); b.heal:SetStatusBarTexture(U.M .. "bar"); b.heal:SetStatusBarColor(0.45, 1, 0.5, 0.45); b.heal:SetMinMaxValues(0, 1); b.heal:SetValue(0); U.Clip(b.heal:GetStatusBarTexture(), b.hp)
  b.wall = CreateFrame("StatusBar", nil, b.clip); b.wall:SetStatusBarTexture(U.M .. "bar"); b.wall:SetStatusBarColor(0.85, 0.92, 1, 0.5); b.wall:SetMinMaxValues(0, 1); b.wall:SetValue(0); U.Clip(b.wall:GetStatusBarTexture(), b.hp)
  b.pic = CreateFrame("Frame", nil, b); b.pic.bg = U.Flat(b.pic, "foot", 0.9); b.pic.bg:SetAllPoints(); U.Clip(b.pic.bg, b.pic); b.pic.line = U.Edge(b.pic, "foot", 1)
  b.model = CreateFrame("PlayerModel", nil, b.pic); b.model:SetAllPoints(); b.model:EnableMouse(false)
  b.model:SetScript("OnModelLoaded", function() F.Model(b) end)
  b.flat = b.pic:CreateTexture(nil, "ARTWORK"); b.flat:SetAllPoints(); U.Clip(b.flat, b.pic)
  b.top = CreateFrame("Frame", nil, b); b.top:SetAllPoints(); b.top:SetFrameLevel(b.hp:GetFrameLevel() + 8)
  b.name = U.NameText(b.top, 13); b.name:SetWordWrap(false)
  b.pct = U.WorldText(b.top, 13, "text", true); b.num = U.WorldText(b.top, 11, "soft"); b.pow = U.WorldText(b.top, 10, "text")
  b.word = U.WorldText(b.top, 11, "gold", true); b.lvl = U.WorldText(b.top, 11, "soft")
  b.mark = b.top:CreateTexture(nil, "OVERLAY"); b.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons"); b.mark:SetSize(20, 20); b.mark:Hide()
  b.lead = U.Pic(b.top, "star", 11, "gold", "OVERLAY"); b.lead:Hide()
  -- low health: an edge with a slow beat inside a holder whose strength the game sets
  b.low = CreateFrame("Frame", nil, b.top); b.low:SetAllPoints(b.hp); b.low:SetAlpha(0); b.low.i = CreateFrame("Frame", nil, b.low); b.low.i:SetAllPoints(); b.low.e = U.Edge(b.low.i, "bad", 2)
  local g = b.low.i:CreateAnimationGroup(); g:SetLooping("BOUNCE"); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.35); a:SetDuration(0.8); b.low.g = g
  b.hit = CreateFrame("Frame", nil, b.top); b.hit:SetAllPoints(b.hp); U.Edge(b.hit, "gold", 1); b.hit:Hide()
  -- the eye: open while they look at you
  b.eye = CreateFrame("Frame", nil, b.top); b.eye:SetSize(18, 18); b.eye.t = b.eye:CreateTexture(nil, "OVERLAY"); b.eye.t:SetAllPoints(); b.eye.t:SetTexture(A.MEDIA .. "icon"); b.eye:SetAlpha(0)
  b.auraBox = CreateFrame("Frame", nil, b); b.auraBox:SetSize(10, 10)
  b.pts = {}; b.ptBox = CreateFrame("Frame", nil, b.top); b.ptBox:SetSize(10, 6)
  for i = 1, 5 do local p = CreateFrame("StatusBar", nil, b.ptBox); p:SetStatusBarTexture(U.M .. "bar"); p:SetStatusBarColor(U.Hex("f0c060")); p:SetMinMaxValues(i - 1, i); p:SetValue(0); p.back = U.Flat(p, "foot", 0.8); p.back:SetAllPoints(); U.Edge(p, "foot", 1); U.Clip(p.back, p); U.Clip(p:GetStatusBarTexture(), p); p:Hide(); b.pts[i] = p end
  local c = U.Bar(b, "gold", 0.85); b.cast = c; c.line = U.Edge(c, "foot", 1); c:Hide()
  c.i = U.Icon(c, 16); c.top = CreateFrame("Frame", nil, c); c.top:SetAllPoints(); c.t = U.WorldText(c.top, 11, "text"); c.t:SetWordWrap(false); c.time = U.WorldText(c.top, 11, "text", true); c.no = U.Pic(c.top, "cross", 11, "text", "OVERLAY"); c.no:Hide()
  local boss = key:find("^boss")
  -- a part that is a setting: the switch at the side is that setting
  local function own(name, off, on) return { path = function(k) return "s." .. k .. "." .. name end, get = function(k) return A.db.s[k][name] ~= off end, set = function(k, v) A:Set("s." .. k .. "." .. name, v and on or off) end } end
  local function flag(path) return { hides = path ~= "points", path = function() return path end, get = function() return A.db[path] end, set = function(_, v) A:Set(path, v) end } end
  local picOn = own("pic", "none", "3d"); picOn.hides = true          -- (switched off its place stays free; the choice None gives the place to the bars)
  local edge = (key == "target" or boss) and "last" or "low"
  for _, q in ipairs({ { "pic", "Picture", b.pic, { on = picOn, after = function(a) b.picA = a; F.Model(b) end } }, { "hp", "Health bar", b.hp, { noSize = true } }, { "pp", "Power bar", b.pp, { noSize = true, on = { path = function(k) return "s." .. k .. ".pw" end, get = function(k) return A.db.s[k].pw > 0 end, set = function(k, v) A:Set("s." .. k .. ".pw", v and 10 or 0) end } } }, { "name", "Name", b.name, { text = true } }, { "pct", "Percent", b.pct, { text = true } }, { "num", "Health in numbers", b.num, { text = true, on = { path = function(k) return "s." .. k .. ".num" end, get = function(k) return A.db.numbers and A.db.s[k].num end, set = function(k, v) if v then A:Set("numbers", true) end A:Set("s." .. k .. ".num", v) end } } }, { "pow", "Power in numbers", b.pow, { text = true } }, { "word", "Elite, rare, dead...", b.word, { text = true } }, { "lvl", "Level", b.lvl, { text = true } },
    { "mark", "Raid mark", b.mark }, { "lead", "Leader star", b.lead }, { "eye", "The eye", b.eye, (key == "target" or key == "focus" or boss) and { on = flag("eye") } or false }, { "cast", "Cast bar", b.cast, { on = own("cast", false, true) } }, { "ci", "Spell icon", b.cast.i }, { "ct", "Spell name", b.cast.t, { text = true } }, { "ctime", "Cast time", b.cast.time, { text = true } },
    { "auras", "Buffs and debuffs", b.auraBox, { on = own("aura", 0, 20) } }, { "pts", "Combo points", b.ptBox, key == "target" and { on = flag("points") } or false },
    { "low", edge == "last" and "Edge when almost dead" or "Edge when health is low", b.low, key ~= "targettarget" and { noMove = true, noSize = true, peek = true, on = { hides = true, path = function() return edge end, get = function() return A.db[edge] > 0 end, set = function(_, v) A:Set(edge, v and (edge == "last" and 20 or 35) or 0) end } } or false },
    { "hit", "Edge when attacked", b.hit, (key == "player" or key == "pet") and { noMove = true, noSize = true, peek = true, on = flag("threat") } or false } }) do if q[4] ~= false then A:Part(b, q[1], q[2], q[3], q[4]) end end
  return b
end
-- c: settings of this frame; style: side / face / quiet; right: mirrored (they stand on the right)
function F.Shape(b, c, style, right, k)
  k = k or 1
  b.c, b.style, b.right = c, style, right
  local w, h = c.w * k, c.h * k
  local big = c.pic ~= "none" and style ~= "quiet"
  local face = style == "face" and big
  local near, far = right and "RIGHT" or "LEFT", right and "LEFT" or "RIGHT"       -- (side by side: the picture is on the outside)
  if face then near, far = far, near end                                            -- (face to face: on the inside)
  local s = right and -1 or 1; if face then s = -s end
  local pw = c.pw * k
  for _, r in ipairs({ b.pic, b.hp, b.pp, b.name, b.pct, b.num, b.pow, b.word, b.lvl, b.mark, b.lead, b.eye, b.cast, b.cast.i, b.cast.t, b.cast.time, b.cast.no, b.heal, b.wall, b.auraBox, b.ptBox }) do r:ClearAllPoints() end
  b.pic:SetShown(big); b.pic:SetSize(h, h)
  local off = big and (h + 3) or 0
  if big then b.pic:SetPoint("TOP" .. near, b) end
  local fs = math.max(8, A.Round(c.font * k))
  b.name:SetFont(STANDARD_TEXT_FONT, fs, "OUTLINE"); b.pct:SetFont(U.BOLD, style == "quiet" and A.Round(fs * 1.9) or fs, "OUTLINE"); b.num:SetFont(U.FONT, math.max(8, fs - 2), "OUTLINE"); b.pow:SetFont(U.FONT, math.max(8, math.min(fs - 2, A.Round(pw))), "OUTLINE"); b.word:SetFont(U.BOLD, math.max(8, fs - 2), "OUTLINE"); b.lvl:SetFont(U.FONT, math.max(8, fs - 2), "OUTLINE")
  local nameH = face and fs + 6 or 0
  if style == "quiet" then
    local hh = math.max(4, 14 * k)
    b.pp:SetPoint("BOTTOMLEFT"); b.pp:SetPoint("BOTTOMRIGHT"); b.pp:SetHeight(math.max(pw, 1)); b.hp:SetPoint("BOTTOMLEFT", 0, pw + 2); b.hp:SetPoint("BOTTOMRIGHT", 0, pw + 2); b.hp:SetHeight(hh)
    b.pct:SetPoint("BOTTOM" .. far, b.hp, "TOP" .. far, 0, 2); b.name:SetPoint("BOTTOM" .. near, b.hp, "TOP" .. near, 0, 3); b.name:SetPoint("BOTTOM" .. far, b.hp, "TOP" .. far, -s * fs * 3.8, 3)
    b.num:SetPoint(far, b.hp, -s * 4, 0); b.word:SetPoint("BOTTOM" .. near, b.name, "TOP" .. near, 0, 2); b.lvl:SetPoint(near, b.word, far, s * 4, 0)
  else
    b.hp:SetPoint("TOP" .. near, s * off, -nameH); b.hp:SetPoint("BOTTOM" .. far, 0, pw + (pw > 0 and 3 or 0) + (face and h * 0.18 or 0)); b.pp:SetPoint("TOP" .. near, b.hp, "BOTTOM" .. near, 0, -2); b.pp:SetPoint("TOP" .. far, b.hp, "BOTTOM" .. far, face and -s * 14 * k or 0, -2); b.pp:SetHeight(math.max(pw, 1))
    if face then b.name:SetPoint("BOTTOM" .. near, b.hp, "TOP" .. near, s * 3, 3); b.name:SetPoint("BOTTOM" .. far, b.hp, "TOP" .. far, -s * 70 * k, 3) else b.name:SetPoint(near, b.hp, s * 7, c.h >= 34 and 7 * k or 0); b.name:SetPoint(far, b.hp, -s * 52 * k, c.h >= 34 and 7 * k or 0) end
    b.pct:SetPoint(far, b.hp, -s * 6, not face and c.h >= 34 and 7 * k or 0); b.num:SetPoint(face and near or far, b.hp, face and s * 6 or -s * 6, face and 0 or -8 * k)
    if face then b.word:SetPoint("BOTTOM" .. far, b.hp, "TOP" .. far, -s * 26 * k, 4); b.lvl:SetPoint("BOTTOM" .. far, b.hp, "TOP" .. far, -s * 3, 4) else b.lvl:SetPoint(near, b.hp, s * 7, -9 * k); b.word:SetPoint(near, b.lvl, far, s * 5, 0) end
  end
  b.num:SetShown(c.h >= 34 and c.num ~= false); b.lvl:SetShown(c.h >= 34 or face); b.word:SetShown(c.h >= 34 or style ~= "side")
  b.pp:SetShown(pw > 0); b.pow:SetPoint("CENTER", b.pp); b.pow:SetShown(pw >= 11)
  b.name:SetJustifyH(near)
  local back = face and not right or not face and right and A.db.mirror
  b.hp:SetReverseFill(back and true or false); b.pp:SetReverseFill(back and true or false)
  local tex = b.hp:GetStatusBarTexture()
  local e1, e2 = back and "RIGHT" or "LEFT", back and "LEFT" or "RIGHT"
  local bw = w - off
  b.heal:SetReverseFill(back and true or false); b.heal:SetPoint("TOP" .. e1, tex, "TOP" .. e2); b.heal:SetPoint("BOTTOM" .. e1, tex, "BOTTOM" .. e2); b.heal:SetWidth(bw)
  local t2 = b.heal:GetStatusBarTexture(); b.wall:SetReverseFill(back and true or false); b.wall:SetPoint("TOP" .. e1, t2, "TOP" .. e2); b.wall:SetPoint("BOTTOM" .. e1, t2, "BOTTOM" .. e2); b.wall:SetWidth(bw)
  b.mark:SetPoint("CENTER", b.hp, "TOP", 0, 2); b.lead:SetPoint("CENTER", big and b.pic or b.hp, "TOP" .. near, 0, 0); b.eye:SetPoint("CENTER", big and b.pic or b.hp, big and "BOTTOM" .. far or "TOP" .. near, big and 0 or -s * 12, big and 2 or 6)
  local ch = math.max(12, c.castH * k)
  local under = style == "face" and b.pp or b
  b.cast:SetHeight(ch); b.cast:SetPoint("TOPLEFT", under, "BOTTOMLEFT", ch + 3, -4); b.cast:SetPoint("TOPRIGHT", under, "BOTTOMRIGHT", 0, -4); b.cast.i:SetSize(ch, ch); b.cast.i:SetPoint("RIGHT", b.cast, "LEFT", -3, 0)
  b.cast.time:SetPoint("RIGHT", -5, 0); b.cast.t:SetPoint("LEFT", 6, 0); b.cast.t:SetPoint("RIGHT", b.cast.time, "LEFT", -5, 0); b.cast.no:SetPoint("CENTER", b.cast.i); b.cast.t:SetFont(U.FONT, math.max(8, math.min(fs, ch - 4)), "OUTLINE"); b.cast.time:SetFont(U.BOLD, math.max(8, math.min(fs, ch - 4)), "OUTLINE")
  local dot = math.max(8, 12 * k)
  local pn, pd = big and near or "LEFT", big and s or 1
  b.ptBox:SetSize(5 * dot * 1.6 + 12, math.max(4, dot * 0.55)); b.ptBox:SetPoint("BOTTOM" .. pn, b.hp, "TOP" .. pn, 0, face and nameH or 3)
  for i, p in ipairs(b.pts) do p:ClearAllPoints(); p:SetSize(dot * 1.6, math.max(4, dot * 0.55)); p:SetPoint("BOTTOM" .. pn, b.ptBox, "BOTTOM" .. pn, pd * (i - 1) * (dot * 1.6 + 3), 0) end
  local au, side = c.aura * k, right and "RIGHT" or "LEFT"
  b.auraBox:SetSize(math.max(1, c.auraMax * (au + 2)), math.max(1, au + (au > 0 and 4 + math.max(10 * k, au - 4 * k) or 0))); b.auraBox:SetPoint("BOTTOM" .. side, b, "TOP" .. side, 0, (style == "side" and 6 or 26) * k); b.auraBox:SetShown(c.aura > 0)
  if A.db.beat then b.low.g:Play() else b.low.g:Stop() end
  A:Fit(b, b.key:find("^boss") and "boss" or b.key, k)
end
-- ---------------------------------------------------------------- what the game tells
local function hexOf(u)
  if P(UnitIsPlayer(u), false) then local _, c = UnitClass(u); c = P(c); return c and U.ClassHex(c) or "9a9a9a" end
  if UnitIsTapDenied and P(UnitIsTapDenied(u), false) then return GREY, "Taken" end
  local r = P(UnitReaction(u, "player"), 4)
  return r <= 3 and "c8483c" or r == 4 and "d9b43c" or "4fb85a"
end
function F.Colour(b)
  local u = b.unit
  local hex, word = hexOf(u)
  if P(UnitIsConnected(u), true) == false then hex, word = GREY, "Offline" end
  if P(UnitIsDeadOrGhost(u), false) then word = P(UnitIsGhost and UnitIsGhost(u), false) and "Ghost" or "Dead"; end
  if b.style == "quiet" or A.db.dark then b.hp:SetStatusBarColor(0.2, 0.21, 0.22); if b.style == "quiet" then local r, g, bl = U.Hex(hex); b.hp:SetStatusBarColor(r * 0.85, g * 0.85, bl * 0.85) end b.name:SetTextColor(U.Hex(hex)) else local r, g, bl = U.Hex(hex); b.hp:SetStatusBarColor(r * 0.82, g * 0.82, bl * 0.82); b.name:SetTextColor(1, 1, 1) end
  local kind = P(UnitClassification and UnitClassification(u), "normal")
  local rare, elite = kind == "rare" or kind == "rareelite", kind == "elite" or kind == "rareelite"
  local boss = kind == "worldboss" or b.key:find("^boss")
  local w = word or (boss and "Boss" or rare and elite and "Rare elite" or rare and "Rare" or elite and "Elite") or ""
  b.word:SetText(w); b.word:SetTextColor(U.Hex((word == "Dead" or word == "Ghost") and "ff5c4d" or word and "a6a6a6" or rare and "c7c7cf" or "f0c060"))
  local e = not word and (boss or elite) and "gold" or not word and rare and "c7c7cf" or "foot"
  b.hpLine:Key(e); b.pic.line:Key(e)
  local lv = P(UnitLevel(u)); b.lvl:SetText(lv and (lv > 0 and lv or "??") or "")
end
function F.Name(b) local n = UnitName(b.unit); if A.hub.nameOf then n = A.hub.nameOf(b.unit, n) or n end b.name:SetText(n) end
function F.Health(b)
  local u, d = b.unit, A.db
  local mx = UnitHealthMax(u)
  b.hp:SetMinMaxValues(0, mx); b.hp:SetValue(UnitHealth(u))
  if P(UnitIsDeadOrGhost(u), false) then b.pct:SetText(""); b.num:SetText("") else
    b.pct:SetFormattedText("%.0f%%", percent(u))
    if d.numbers and AbbreviateNumbers then b.num:SetText(AbbreviateNumbers(UnitHealth(u))) else b.num:SetText("") end
  end
  if d.low > 0 and (b.key == "player" or b.key == "pet" or b.key == "focus") or d.last > 0 and (b.key == "target" or b.key:find("^boss")) then F.ByHealth(b.low, u, ((b.key == "target" or b.key:find("^boss")) and d.last or d.low) / 100, 1, 0) else b.low:SetAlpha(0) end
  if d.heals then
    b.heal:SetMinMaxValues(0, mx); b.heal:SetValue(UnitGetIncomingHeals and UnitGetIncomingHeals(u) or 0); b.wall:SetMinMaxValues(0, mx); b.wall:SetValue(UnitGetTotalAbsorbs and UnitGetTotalAbsorbs(u) or 0)
  else b.heal:SetValue(0); b.wall:SetValue(0) end
end
function F.Power(b)
  local u = b.unit
  if b.c.pw <= 0 then return end
  local t = P(UnitPowerType(u), 0)
  local v = UnitPower(u, t)
  b.pp:SetMinMaxValues(0, UnitPowerMax(u, t)); b.pp:SetValue(v); b.pp:SetStatusBarColor(U.Hex(PCOL[t] or PCOL[0]))
  if A.db.numbers and AbbreviateNumbers and b.c.pw >= 11 then b.pow:SetText(AbbreviateNumbers(v)) else b.pow:SetText("") end
end
-- a 3D figure does not fade with the frame it stands in: it is told itself, and put away when nothing of it is left
local function dressModel(b) b.model:SetPortraitZoom(1); if A.db.turn then b.model:SetFacing(b.right and -0.35 or 0.35) end end
function F.Model(b)
  local a = (b.picA or 1) * (b.restA or 1)
  local on = b.how == "3d" and a > 0.01
  if on and not b.model:IsShown() then b.model:Show(); if b.who then b.model:SetUnit(b.who); dressModel(b) end end
  if not on then b.model:Hide() end
  if b.model.SetModelAlpha then b.model:SetModelAlpha(a) end
end
local function figure(b, how, who) b.how, b.who = how, who; if how == "3d" then b.model:SetUnit(who); dressModel(b) end F.Model(b) end
function F.Picture(b)
  local how = b.pic:IsShown() and b.c.pic or "none"
  b.flat:SetShown(how == "flat" or how == "class"); figure(b, how, b.unit)
  if how == "3d" then return
  elseif how == "class" and P(UnitIsPlayer(b.unit), false) then local _, c = UnitClass(b.unit); c = P(c); if c then b.flat:SetAtlas("classicon-" .. c:lower()) else SetPortraitTexture(b.flat, b.unit) end
  elseif how ~= "none" then b.flat:SetTexCoord(0.1, 0.9, 0.1, 0.9); SetPortraitTexture(b.flat, b.unit) end
end
function F.Signs(b)
  local u = b.unit
  b.lead:SetShown(P(UnitIsGroupLeader(u), false) == true)
  local m = GetRaidTargetIndex(u)
  if m == nil then b.mark:Hide() elseif A.Secret(m) then b.mark:SetShown(SetRaidTargetIconTexture ~= nil and pcall(SetRaidTargetIconTexture, b.mark, m)) else b.mark:SetTexCoord((m - 1) % 4 * 0.25, (m - 1) % 4 * 0.25 + 0.25, math.floor((m - 1) / 4) * 0.25, math.floor((m - 1) / 4) * 0.25 + 0.25); b.mark:Show() end
end
-- the extra one: is it looking at you?
function F.Eye(b)
  local u = b.unit
  if not A.db.eye or u == "player" or u == "pet" or u == "targettarget" or not UnitExists(u .. "target") then b.eye:SetAlpha(0) return end
  local me = UnitIsUnit(u .. "target", "player")
  if A.Secret(me) then if b.eye.SetAlphaFromBoolean then b.eye:SetAlphaFromBoolean(me, 1, 0) end else b.eye:SetAlpha(me and 1 or 0) end
end
function F.Threat(b)
  local u = b.unit
  if not A.db.threat or not (b.key == "player" or b.key == "pet") then b.hit:Hide() return end
  local s = UnitThreatSituation(u)
  b.hit:SetShown(not A.Secret(s) and (s or 0) >= 2)
end
function F.Points(b)
  local _, c = UnitClass("player")
  local on = b.key == "target" and A.db.points and (c == "ROGUE" or c == "DRUID") and UnitCanAttack("player", "target")
  local n = on and GetComboPoints and GetComboPoints("player", "target") or 0
  if on and not A.Secret(n) and n == 0 then on = false end
  for _, p in ipairs(b.pts) do p:SetShown(on and true or false); if on then p:SetValue(n) end end
end
-- ---------------------------------------------------------------- casts
local casting, job = {}, nil
local function tick()
  local now, any = GetTime(), false
  for b, x in pairs(casting) do
    local c = b.cast
    if x.gone then
      if now > x.gone then casting[b] = nil; c:Hide() end any = true
    else
      any = true
      if x.s then
        local at = (now - x.s) / math.max(x.e - x.s, 0.01)
        if at >= 1.05 then casting[b] = nil; c:Hide() else c:SetValue(x.channel and 1 - at or at); c.time:SetFormattedText("%.1f", math.max(x.e - now, 0)) end
      elseif x.dur then c.time:SetFormattedText("%.1f", x.dur:GetRemainingDuration()) end
    end
  end
  if not any then job = A:Stop(job) end
end
function F.CastOff(b, why)
  local c, x = b.cast, casting[b]
  if not x or x.gone then if not x then c:Hide() end return end
  if why then c:SetMinMaxValues(0, 1); c:SetValue(1); c:Tint("bad"); c.t:SetText(why); c.time:SetText(""); x.gone = GetTime() + 0.7 else casting[b] = nil; c:Hide() end
end
function F.Cast(b, again)
  local u, c = b.unit, b.cast
  if not b.c.cast or b.key == "player" and not A.OwnCast() then casting[b] = nil; c:Hide() return end
  local channel = false
  local name, text, icon, s, e, _, _, no = UnitCastingInfo(u)
  if type(name) == "nil" then channel = true; name, text, icon, s, e, _, no = UnitChannelInfo(u) end
  if type(name) == "nil" then if not again then F.CastOff(b) end return end
  c.i:SetTexture(icon); c.t:SetText(type(text) ~= "nil" and text or name)
  -- gold: can be stopped. Grey with a cross: can not.
  if u == "player" or type(no) == "nil" then c:Tint("gold"); c.no:Hide()
  elseif not A.Secret(no) then c:Tint(no and "8a8a8a" or "gold"); c.no:SetShown(no == true); c.no:SetAlpha(1)
  else
    local g, y = CreateColor(U.Hex("8a8a8a")), CreateColor(U.Hex(U.c.gold))
    c:SetStatusBarColor(C_CurveUtil.EvaluateColorFromBoolean(no, g, y):GetRGB()); c.no:Show(); if c.no.SetAlphaFromBoolean then c.no:SetAlphaFromBoolean(no, 1, 0) else c.no:Hide() end
  end
  local x = { channel = channel }
  if not A.Secret(s) and not A.Secret(e) and s and e then x.s, x.e = s / 1000, e / 1000; c:SetMinMaxValues(0, 1); c:SetValue(channel and 1 or 0)
  else
    local d = (channel and UnitChannelDuration or UnitCastingDuration)(u)
    if d then x.dur = d; c:SetTimerDuration(d, nil, channel and Enum.StatusBarTimerDirection.RemainingTime or Enum.StatusBarTimerDirection.ElapsedTime) end
  end
  casting[b] = x; c:Show(); job = job or A:Every(0.03, tick)
end
function F.Drop(b) if casting[b] then casting[b] = nil; b.cast:Hide() end if not next(casting) then job = A:Stop(job) end end
function F.StopAll() job = A:Stop(job); for b in pairs(casting) do b.cast:Hide() end wipe(casting) end
-- ---------------------------------------------------------------- buffs and debuffs, drawn by the game
function F.Auras(b)
  local X, c = A.Auras, b.c
  local want = c.aura .. "|" .. c.auraMax .. "|" .. tostring(c.mine) .. "|" .. b.style .. tostring(b.right)
  if b.auraSig ~= want then
    if not X.Open() then X.Later(b, function() F.Auras(b) end) return end
    X.Shown(b.bufs, false); X.Shown(b.debs, false); b.bufs, b.debs = nil, nil
    if c.aura > 0 then
      local side = b.right and "RIGHT" or "LEFT"
      b.debs = X.Row(b.auraBox, { size = c.aura, max = c.auraMax, filter = c.mine and "HARMFUL|PLAYER" or "HARMFUL", point = "BOTTOM" .. side, tint = true }); b.bufs = X.Row(b.auraBox, { size = math.max(10, c.aura - 4), max = c.auraMax, filter = "HELPFUL", point = "BOTTOM" .. side })
      if b.debs then b.debs:SetPoint("BOTTOM" .. side, b.auraBox) end
      if b.bufs then b.bufs:SetPoint("BOTTOM" .. side, b.auraBox, 0, c.aura + 4) end
    end
    if c.aura == 0 or b.debs or b.bufs or X.ok == false then b.auraSig = want end
  end
  X.Unit(b.debs, b.unit); X.Unit(b.bufs, b.unit)
end
function F.All(b)
  if not UnitExists(b.unit) then return end
  F.Name(b); F.Colour(b); F.Health(b); F.Power(b); F.Picture(b); F.Signs(b); F.Eye(b); F.Threat(b); F.Points(b); F.Cast(b); F.Auras(b)
end
-- ---------------------------------------------------------------- examples, for settings and for moving
local EX = { player = { "Fatedfr", "SHAMAN", 0.72, 0.55, 42 }, target = { "Ashmaw Matriarch", nil, 0.46, 0.8, 44, "Elite" }, targettarget = { "Borin", "WARRIOR", 0.88, 0.4, 43 }, focus = { "Hexer Volm", nil, 0.9, 0.7, 43 }, pet = { "Bramble", nil, 0.64, 0.8, 41, green = true }, boss = { "Old Grimjaw", nil, 0.31, 1, 45, "Boss" } }
-- what only comes in play: buffs, points, and the warning edges (those while they are chosen)
local BUFF, HARM = { 135987, 136076, 135932, 136078 }, { 136207, 136118, 132154, 136197 }
function F.Stage(b)
  local c, side, d = b.c, b.right and "RIGHT" or "LEFT", b.right and -1 or 1
  b.exA = b.exA or {}
  local n = 0
  if c.aura > 0 then for row, pics in ipairs({ HARM, BUFF }) do
    local z = row == 1 and c.aura or math.max(10, c.aura - 4)
    for i = 1, math.min(row == 1 and 4 or 3, c.auraMax) do n = n + 1; local t = b.exA[n] or U.Icon(b.auraBox, z); b.exA[n] = t; t:SetSize(z, z); t:SetTexture(pics[i]); t:ClearAllPoints(); t:SetPoint("BOTTOM" .. side, d * (i - 1) * (z + 2), row == 1 and 0 or c.aura + 4); t:Show() end
  end end
  for i = n + 1, #b.exA do b.exA[i]:Hide() end
  local pts = b.key == "target" and A.db.points
  for _, p in ipairs(b.pts) do p:SetShown(pts and true or false); p:SetValue(3) end
  local on = A.E.P and A.E.P.part
  b.low:SetAlpha(on == "low" and 1 or 0); b.hit:SetShown(on == "hit")
end
function F.Example(b)
  local e = EX[b.key:find("^boss") and "boss" or b.key]
  local hex = e[2] and U.ClassHex(e[2]) or e.green and "4fb85a" or "c8483c"
  local r, g, bl = U.Hex(hex)
  local names = b.style == "quiet" or A.db.dark
  if A.db.dark and b.style ~= "quiet" then b.hp:SetStatusBarColor(0.2, 0.21, 0.22) else b.hp:SetStatusBarColor(r * 0.82, g * 0.82, bl * 0.82) end
  b.name:SetTextColor(names and r or 1, names and g or 1, names and bl or 1); b.name:SetText(e[1]); b.hp:SetMinMaxValues(0, 1); b.hp:SetValue(e[3]); b.pp:SetValue(e[4]); b.pp:SetStatusBarColor(U.Hex(b.key == "targettarget" and PCOL[1] or PCOL[0]))
  b.pct:SetText(("%d%%"):format(e[3] * 100)); b.num:SetText(A.db.numbers and ("%d"):format(e[3] * 2400) or ""); b.pow:SetText(A.db.numbers and ("%d"):format(e[4] * 3000) or ""); b.lvl:SetText(e[5]); b.word:SetText(e[6] or ""); b.word:SetTextColor(U.Hex("f0c060"))
  local line = e[6] and "gold" or "foot"; b.hpLine:Key(line); b.pic.line:Key(line)
  if b.pic:IsShown() then b.flat:SetShown(b.c.pic ~= "3d"); figure(b, b.c.pic, "player"); if b.c.pic == "3d" then elseif e[2] and b.c.pic == "class" then b.flat:SetAtlas("classicon-" .. e[2]:lower()) else SetPortraitTexture(b.flat, "player") end end
  b.eye:SetAlpha(A.db.eye and b.key == "target" and 1 or 0); b.heal:SetMinMaxValues(0, 1); b.heal:SetValue(A.db.heals and b.key == "player" and 0.12 or 0); b.wall:SetValue(0); U.Clip(b.wall:GetStatusBarTexture(), b.hp)
  b.low:SetAlpha(b.key:find("^boss") and A.db.last >= 31 and 1 or 0)
  local c = b.cast; c:SetShown(b.c.cast and b.key ~= "pet" and b.key ~= "targettarget"); c:SetMinMaxValues(0, 1); c:SetValue(0.6); c:Tint(b.key == "focus" and "8a8a8a" or "gold"); c.no:SetShown(b.key == "focus"); c.t:SetText(b.key == "player" and "Healing Wave" or b.key == "focus" and "Dark Rite" or "Cinder Breath"); c.time:SetText("1.2"); c.i:SetTexture(136048)
  if b.edStage then b.lead:Show(); b.mark:SetTexCoord(0, 0.25, 0, 0.25); b.mark:Show(); b.eye:SetAlpha(A.db.eye and 1 or 0); F.Stage(b) end          -- (in the editor every part can be seen)
end
