-- One frame: picture, bars, words, signs, cast bar. Health and power are hidden numbers: they go straight from the game into bars, texts and curves.
local _, A = ...
local U = A.UI
local P = A.Plain
local F = {}
A.F = F
local PCOL = { [0] = "3f74cf", [1] = "d8483c", [2] = "d88a3c", [3] = "f0d23c" }
local GREY, DEEP = "6a6a6a", "006ac5"          -- (DEEP: mana in the look Solid)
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

-- ---------------------------------------------------------------- which way a bar runs, what hangs on its end, and bars that are curves
local END = { right = { "TOPRIGHT", "BOTTOMRIGHT" }, left = { "TOPLEFT", "BOTTOMLEFT" }, up = { "TOPLEFT", "TOPRIGHT" }, down = { "BOTTOMLEFT", "BOTTOMRIGHT" } }
local BACK = { right = "left", left = "right", up = "down", down = "up" }
F.END, F.BACK = END, BACK
function F.Run(bar, way) local w = U.WAYS[way]; bar:SetOrientation(w[1]); bar:SetReverseFill(w[2]); if bar.SetRotatesTexture then bar:SetRotatesTexture(w[1] == "VERTICAL" and not bar.curve) end bar.way = way end
-- a second bar that goes on where the first one ends (tex: the filled piece of that one). inside: it eats backwards into it
function F.Hang(bar, tex, way, long, inside)
  local go = inside and BACK[way] or way
  local mine, its = END[BACK[go]], END[way]
  F.Run(bar, go); bar:ClearAllPoints(); bar:SetPoint(mine[1], tex, its[1]); bar:SetPoint(mine[2], tex, its[2])
  if way == "up" or way == "down" then bar:SetHeight(long) else bar:SetWidth(long) end
end
-- file: the picture of the curve, nil: a straight bar again. flat: it lies down
function F.Curve(bar, file, flat)
  if file then
    bar.curve = flat and "HORIZONTAL" or "VERTICAL"
    if bar.curveIs ~= file then bar.curveIs = file; bar.texIs = nil; bar:GetStatusBarTexture():SetTexture(file); if not bar.shade then bar.shade = bar:CreateTexture(nil, "BACKGROUND"); bar.shade:SetAllPoints() end bar.shade:SetTexture(file); bar.back:Hide(); bar.shade:Show(); bar:Square(true) end
    bar.shade:SetVertexColor(0.03, 0.03, 0.03, 0.75)
  elseif bar.curve then bar.curve, bar.curveIs, bar.texIs = nil, nil, nil; bar:GetStatusBarTexture():SetTexture(U.M .. "bar"); bar.shade:Hide(); bar.back:Show(); bar:Square(false) end
end
F.CURVES = { arcs = true, close = true, crown = true }
-- a text about health or power. how: pct, num, max (of), both, miss, none
local SAY = { { "own", "As it came" }, { "pct", "72%" }, { "num", "1728" }, { "max", "1728 / 2400" }, { "both", "1728 - 72%" }, { "line", "1728 || 72%" }, { "miss", "-672" }, { "none", "Nothing" } }
local function short(v) if AbbreviateNumbers and type(v) == "number" then return AbbreviateNumbers(v) end return v end
local function write(t, how, now, most, missing, pc)
  if how == "pct" then t:SetFormattedText("%.0f%%", pc()) elseif how == "num" then t:SetText(short(now())) elseif how == "max" then t:SetFormattedText("%s / %s", short(now()), short(most())) elseif how == "both" then t:SetFormattedText("%s - %.0f%%", short(now()), pc()) elseif how == "line" then t:SetFormattedText("%s || %.0f%%", short(now()), pc())
  elseif how == "miss" then t:SetFormattedText("-%s", short(missing())) else t:SetText("") end
end
local function kindOf(b) return b.key:find("^boss") and "boss" or b.key end
local function says(b, id, def) return A.E.Get(kindOf(b), id, "say") or def end
-- a name cut after so many letters (never in the middle of one that is written with more than one sign)
local function cut(b, n)
  local most = A.E.Get(kindOf(b), "name", "cut")
  if not most or type(n) ~= "string" or A.Secret(n) then return n end
  local o, i = "", 0; for ch in n:gmatch("[%z\1-\127\194-\244][\128-\191]*") do i = i + 1; if i > most then return o .. "." end o = o .. ch end return n
end

function F.New(parent, key)
  local b = CreateFrame("Frame", nil, parent)
  b.key = key; b:SetAllPoints()
  b.hp = U.Bar(b, "4fb85a", 0.85); b.pp = U.Bar(b, PCOL[0], 0.85)
  b.hpLine = U.Edge(b.hp, "foot", 1); b.ppLine = U.Edge(b.pp, "foot", 1)
  b.body = CreateFrame("Frame", nil, b); b.body.e = U.Edge(b.body, "000000", 1); b.body.e:SetShown(false)          -- (the look Solid: health and power are one box)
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
  b.hit = CreateFrame("Frame", nil, b.top); b.hit:SetAllPoints(b.hp); b.hit.e = U.Edge(b.hit, "gold", 1); b.hit:Hide()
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
  local function hue() return b.hex or U.ClassHex((select(2, UnitClass("player")))) end
  local picOn = own("pic", "none", "3d"); picOn.hides = true          -- (switched off its place stays free; the choice None gives the place to the bars)
  local edge = (key == "target" or boss) and "last" or "low"
  for _, q in ipairs({ { "pic", "Picture", b.pic, { on = picOn, after = function(a) b.picA = a; F.Model(b) end } }, { "hp", "Health bar", b.hp, { noSize = true, bar = true, line = b.hpLine, hue = hue, steer = true } }, { "pp", "Power bar", b.pp, { noSize = true, bar = true, line = b.ppLine, hue = hue, steer = true, on = { path = function(k) return "s." .. k .. ".pw" end, get = function(k) return A.db.s[k].pw > 0 end, set = function(k, v) A:Set("s." .. k .. ".pw", v and 10 or 0) end } } }, { "name", "Name", b.name, { text = true, hue = hue, cut = true } }, { "pct", "Percent", b.pct, { text = true, hue = hue, say = SAY } }, { "num", "Health in numbers", b.num, { text = true, hue = hue, say = SAY, on = { path = function(k) return "s." .. k .. ".num" end, get = function(k) return A.db.numbers and A.db.s[k].num end, set = function(k, v) if v then A:Set("numbers", true) end A:Set("s." .. k .. ".num", v) end } } }, { "pow", "Power in numbers", b.pow, { text = true, hue = hue, say = SAY } }, { "word", "Elite, rare, dead...", b.word, { text = true } }, { "lvl", "Level", b.lvl, { text = true, hue = hue } },
    { "mark", "Raid mark", b.mark }, { "lead", "Leader star", b.lead }, { "eye", "The eye", b.eye, (key == "target" or key == "focus" or boss) and { on = flag("eye") } or false }, { "cast", "Cast bar", b.cast, { bar = true, line = b.cast.line, hue = hue, on = own("cast", false, true) } }, { "ci", "Spell icon", b.cast.i }, { "ct", "Spell name", b.cast.t, { text = true } }, { "ctime", "Cast time", b.cast.time, { text = true } },
    { "auras", "Buffs and debuffs", b.auraBox, { on = own("aura", 0, 20) } }, { "pts", "Combo points", b.ptBox, key == "target" and { on = flag("points") } or false },
    { "low", edge == "last" and "Edge when almost dead" or "Edge when health is low", b.low, key ~= "targettarget" and { noMove = true, noSize = true, peek = true, on = { hides = true, path = function() return edge end, get = function() return A.db[edge] > 0 end, set = function(_, v) A:Set(edge, v and (edge == "last" and 20 or 35) or 0) end } } or false },
    { "hit", "Edge when attacked", b.hit, (key == "player" or key == "pet") and { noMove = true, noSize = true, peek = true, on = flag("threat") } or false } }) do if q[4] ~= false then A:Part(b, q[1], q[2], q[3], q[4]) end end
  return b
end
-- c: settings of this frame; style: side / face / quiet; right: mirrored (they stand on the right)
-- a frame whose bars are curves beside your character.
-- arcs: each has two on its own side, words under them. close: yours at both sides of you, the target's wider and thinner around them, its words above. crown: the target lies above your head.
local function curved(b, c, style, right, k, fs, ch)
  local w, h, M = c.w * k, c.h * k, A.MEDIA
  local me = b.key == "player"
  local row = fs * 1.9 + fs + 10 * k          -- (the words: a big percent and a line under it)
  local power = c.pw > 0
  for _, r in ipairs({ b.hp, b.pp, b.name, b.pct, b.num, b.pow, b.word, b.lvl, b.mark, b.lead, b.eye, b.cast, b.auraBox, b.ptBox }) do r:ClearAllPoints() end
  local hits
  local low = false          -- (the words stand above the curves)
  if style == "arcs" then          -- "(" for you, ")" for the target: health outside, power inside
    local H = math.max(h - row, 40); local u = H / 256
    local I, O, s = right and "LEFT" or "RIGHT", right and "RIGHT" or "LEFT", right and 1 or -1
    F.Curve(b.hp, M .. (right and "arcR" or "arcL")); F.Curve(b.pp, M .. (right and "thinR" or "thinL"))
    b.hp:SetSize(64 * u, H); b.hp:SetPoint("TOP" .. I, b, "TOP" .. I, s * 19 * u, 0); b.pp:SetSize(58 * u, 220 * u); b.pp:SetPoint(I, b, "TOP" .. I, 0, -H / 2)
    b.pct:SetPoint("TOP" .. I, b, "TOP" .. I, s * 4, -H - 2); b.num:SetPoint("BOTTOM" .. I, b, "TOP" .. I, s * fs * 4.6, -H - fs * 1.9); b.name:SetPoint("BOTTOM" .. I, b, "BOTTOM" .. I, s * 4, 2 * k); b.name:SetWidth(math.max(w - fs * 4, 20))
    b.lvl:SetPoint("BOTTOM" .. O, b, "BOTTOM" .. O, 0, 2 * k); b.word:SetPoint("BOTTOM" .. O, b, "BOTTOM" .. O, 0, fs + 5 * k); b.name:SetJustifyH(I)
    b.pow:SetPoint(O, b, "TOP" .. I, -s * 8, -H * 0.93)
    b.cast:SetPoint("TOPLEFT", b, "BOTTOMLEFT", ch + 3, -4); b.cast:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, -4)
    b.mark:SetPoint("BOTTOM", b, "TOP" .. I, s * 34 * u, 2); b.lead:SetPoint("BOTTOM" .. I, b.name, "TOP" .. O, 0, 0); b.eye:SetPoint("BOTTOM" .. I, b, "TOP" .. I, s * 70 * u, -H * 0.12)
    b.ptBox:SetPoint("TOP" .. I, b, "TOP" .. I, s * 80 * u, -H * 0.8); b.auraBox:SetPoint("TOP" .. (right and "RIGHT" or "LEFT"), b, "BOTTOM" .. (right and "RIGHT" or "LEFT"), 0, -ch - 10)
    hits = { 0, 0, H, 0 }
  elseif me then          -- health at your left, power at your right
    local H = math.max(h - row, 40); local u = H / 256
    F.Curve(b.hp, M .. "arcL"); F.Curve(b.pp, M .. "arcR")
    b.hp:SetSize(64 * u, H); b.hp:SetPoint("TOPLEFT"); b.pp:SetSize(64 * u, H); b.pp:SetPoint("TOPRIGHT")
    b.pct:SetPoint("TOP", b, "TOPLEFT", 60 * u, -H - 2); b.pow:SetPoint("TOP", b, "TOPRIGHT", -60 * u, -H - 4 - fs * 0.6); b.num:SetPoint("BOTTOM", b, "BOTTOMLEFT", 60 * u, 2 * k)
    b.name:SetPoint("BOTTOM", b, "BOTTOM", 0, 2 * k); b.name:SetWidth(math.max(w - 150 * u, 20)); b.name:SetJustifyH("CENTER"); b.lvl:SetPoint("BOTTOM", b, "BOTTOM", 0, fs + 6 * k); b.word:SetPoint("BOTTOM", b, "BOTTOM", 0, fs * 2 + 9 * k)
    b.cast:SetPoint("TOPLEFT", b, "BOTTOMLEFT", w * 0.16 + ch + 3, -4); b.cast:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", -w * 0.16, -4)
    b.mark:SetPoint("BOTTOM", b, "TOPLEFT", 60 * u, 2); b.lead:SetPoint("BOTTOM", b.name, "TOPLEFT", 0, 0); b.eye:SetPoint("BOTTOM", b, "TOP", 0, 0); b.ptBox:SetPoint("BOTTOM", b, "BOTTOM", 0, -30 * k); b.auraBox:SetPoint("TOP", b, "BOTTOM", 0, -ch - 10)
    hits = { 0, 0, H, 0 }
  else
    low = true
    local top
    if style == "crown" then          -- the target's health lies above your head, its power in it
      local u = w / 256; top = row
      F.Curve(b.hp, M .. "arcT", true); F.Curve(b.pp, M .. "thinT", true)
      b.hp:SetSize(w, 64 * u); b.hp:SetPoint("TOP", b, "TOP", 0, -row); b.pp:SetSize(220 * u, 58 * u); b.pp:SetPoint("TOP", b, "TOP", 0, -row - 19 * u)
      b.cast:SetPoint("TOPLEFT", b, "TOPLEFT", w * 0.2 + ch + 3, -row - 50 * u); b.cast:SetPoint("TOPRIGHT", b, "TOPRIGHT", -w * 0.2, -row - 50 * u)
      hits = { w * 0.12, w * 0.12, 0, math.max(0, h - row - 20 * u) }
    else          -- around yours: wider and thinner
      top = row + ch + 8 * k; local H = math.max(h - top, 40); local u = H / 256
      F.Curve(b.hp, M .. "thinL"); F.Curve(b.pp, M .. "thinR")
      b.hp:SetSize(68 * u, H); b.hp:SetPoint("BOTTOMLEFT"); b.pp:SetSize(68 * u, H); b.pp:SetPoint("BOTTOMRIGHT")
      b.cast:SetPoint("TOPLEFT", b, "TOP", -w * 0.24 + ch + 3, -row - 2); b.cast:SetPoint("TOPRIGHT", b, "TOP", w * 0.24, -row - 2)
      hits = { w * 0.22, w * 0.22, 0, H }
    end
    b.name:SetPoint("TOP", b, "TOP", 0, 0); b.name:SetWidth(math.max(w * 0.7, 20)); b.name:SetJustifyH("CENTER"); b.pct:SetPoint("TOP", b, "TOP", 0, -fs - 4 * k)
    local at = -fs * 1.5 - 4 * k
    b.lvl:SetPoint("RIGHT", b, "TOP", -fs * 2.4, at - fs * 0.6); b.word:SetPoint("LEFT", b, "TOP", fs * 2.4, at - fs * 0.6); b.num:SetPoint("LEFT", b, "TOP", fs * 2.4, at + fs * 0.4); b.pow:SetPoint("RIGHT", b, "TOP", -fs * 2.4, at + fs * 0.4)
    b.mark:SetPoint("RIGHT", b.name, "LEFT", -4, 0); b.mark:SetPoint("RIGHT", b, "TOP", -w * 0.36, -fs * 0.6); b.lead:SetPoint("LEFT", b, "TOP", w * 0.36, -fs * 0.6); b.eye:SetPoint("TOP", b, "TOP", 0, -top - (style == "crown" and 0 or 4))
    b.ptBox:SetPoint("BOTTOM", b, "TOP", 0, 3); b.auraBox:SetPoint("BOTTOM", b, "TOP", 0, (A.db.points and 14 or 5) * k)
  end
  b.cast:SetHeight(ch); b.hits = hits
  b.pp:SetShown(power); b.pow:SetShown(power)
  b.pct:SetJustifyH("CENTER")
end
-- the look Solid: health and power in one dark-edged box, dull deep colours, bold white letters with a shadow
local CROWN = "Interface\\GroupFrame\\UI-Group-LeaderIcon"
local function dressed(b, on)          -- (what only this look has: put on, and taken off again for another one)
  if not on and not b.solid then return end
  b.solid = on or nil
  local host = on and b.body or nil
  b.hp:Within(host); b.pp:Within(host); U.Clip(b.heal:GetStatusBarTexture(), host or b.hp); U.Clip(b.wall:GetStatusBarTexture(), host or b.hp)
  for _, q in ipairs({ b.hp, b.pp, b.cast }) do U.OwnTex(q, on and "matte" or nil) end
  b.body.e:SetShown(on)
  for _, t in ipairs({ b.name, b.pct, b.pow, b.word, b.cast.t, b.cast.time }) do U.Drop(t, on) end
  if on then b.lead:SetTexture(CROWN); U.Wear(b.lead, "ffffff", 1, "tint"); b.lead:SetSize(15, 15) else b.lead:SetTexture(U.M .. "star"); U.Wear(b.lead, "gold", 1, "tint"); b.lead:SetSize(11, 11) end
end
local function solid(b, c, right, k, fs, off, pw)
  local near, far, s = right and "RIGHT" or "LEFT", right and "LEFT" or "RIGHT", right and -1 or 1
  for _, r in ipairs({ b.hp, b.pp, b.body, b.name, b.pct, b.pow, b.word, b.mark, b.lead, b.eye }) do r:ClearAllPoints() end
  b.body:SetPoint("TOP" .. near, b, s * off, 0); b.body:SetPoint("BOTTOM" .. far, b)
  b.hp:SetPoint("TOPLEFT", b.body); b.hp:SetPoint("BOTTOMRIGHT", b.body, 0, pw); b.pp:SetPoint("TOPLEFT", b.hp, "BOTTOMLEFT"); b.pp:SetPoint("TOPRIGHT", b.hp, "BOTTOMRIGHT"); b.pp:SetHeight(math.max(pw, 1))
  local x = math.max(5, 7 * k)
  b.name:SetPoint("LEFT", b.hp, x, 0); b.name:SetPoint("RIGHT", b.hp, -x - fs * 3.2, 0); b.name:SetJustifyH("LEFT"); b.pct:SetPoint("RIGHT", b.hp, -x, 0)
  b.pow:SetPoint("RIGHT", b.pp, -x + 1, 0); b.num:Hide(); b.lvl:Hide()
  -- Dead, Offline, Elite: on the power bar, or over the name. Too low for that: only Dead, where the percent stands
  b.wordLow = pw < 11 and c.h * k - pw < fs * 2 + 14 or nil
  if pw >= 11 then b.word:SetPoint("LEFT", b.pp, x, 0) elseif b.wordLow then b.word:SetPoint("RIGHT", b.hp, -x, 0) else b.word:SetPoint("TOPLEFT", b.hp, x, -2) end
  b.lead:SetPoint("TOPLEFT", b.body, 1, -1); b.mark:SetPoint("CENTER", b.body, "TOP", 0, 2); b.eye:SetPoint("CENTER", b.body, "TOPRIGHT", -13, 0)
end
-- which way: your choice for this bar, as far as its shape allows
local function wayOf(b, id, def)
  local w = A.E.Get(kindOf(b), id, "to"); if not w then return def end
  local bar = id == "hp" and b.hp or b.pp
  if bar.curve and (U.WAYS[w][1] ~= bar.curve) then return def end
  return w
end
local function overlay(f, bar, key, alpha)          -- the warnings on a curve: the curve itself lights up
  local on = bar.curveIs
  if on and not f.c then f.c = (f.i or f):CreateTexture(nil, "OVERLAY"); f.c:SetAllPoints(bar); f.c:SetVertexColor(U.Hex(U.c[key])); f.c:SetAlpha(alpha) end
  if f.c then f.c:SetShown(on ~= nil); if on then f.c:SetTexture(on) end end
  f.e:SetShown(on == nil)
end
function F.Shape(b, c, style, right, k)
  k = k or 1
  local curvy = F.CURVES[style] and (b.key == "player" or b.key == "target") and style or nil
  if F.CURVES[style] then style = "quiet" end          -- (the others stay small and thin)
  b.c, b.style, b.right, b.curvy, b.hits = c, style, right, curvy, nil
  if not curvy then F.Curve(b.hp); F.Curve(b.pp) end
  dressed(b, style == "solid")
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
  if curvy then curved(b, c, curvy, right, k, fs, ch) end
  if b.solid then b.name:SetFont(U.NameFont(), fs, "OUTLINE"); b.pow:SetFont(U.BOLD, math.max(8, math.min(fs - 2, A.Round(pw))), "OUTLINE"); solid(b, c, right, k, fs, off, pw) end
  -- which way they fill, and what is hung on the end of the health bar
  local side = curvy and (b.hp.curve == "HORIZONTAL" and "right" or "up") or back and "left" or "right"
  local way = wayOf(b, "hp", side); F.Run(b.hp, way); F.Run(b.pp, wayOf(b, "pp", side))
  b.clip:SetShown(not curvy)
  local long = (way == "up" or way == "down") and math.max(P(b.hp:GetHeight(), 0), 1) or w - off
  F.Hang(b.heal, b.hp:GetStatusBarTexture(), way, long); F.Hang(b.wall, b.heal:GetStatusBarTexture(), way, long)
  -- the power bar can be shorter or longer than the health bar
  local pl = style == "quiet" and w or w - off - (face and 14 * k or 0); b.ppLong = pl / k
  local len = not curvy and A.E.Get(kindOf(b), "pp", "len")
  if len then b.pp:ClearAllPoints(); if style == "quiet" then b.pp:SetPoint("BOTTOM" .. near, b) else b.pp:SetPoint("TOP" .. near, b.hp, "BOTTOM" .. near, 0, b.solid and 0 or -2) end b.pp:SetSize(math.max(pl * len, 4), math.max(pw, 1)) end
  local function line(id) return not curvy and (not b.solid or (A.E.Get(kindOf(b), id, "edge") or 0) > 0 or A.E.Get(kindOf(b), id, "ec") ~= nil) end          -- (Solid has one line round both, unless you want one)
  b.hpLine:SetShown(line("hp")); b.ppLine:SetShown(line("pp"))
  overlay(b.low, b.hp, "bad", 0.8); overlay(b.hit, b.hp, "gold", 0.45)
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
  if b.style == "quiet" or A.db.dark then b.hp:SetStatusBarColor(0.2, 0.21, 0.22); if b.style == "quiet" then local r, g, bl = U.Hex(hex); b.hp:SetStatusBarColor(r * 0.85, g * 0.85, bl * 0.85) end b.name:SetTextColor(U.Hex(hex)) else local r, g, bl = U.Hex(hex); local q = b.solid and 0.7 or 0.82; b.hp:SetStatusBarColor(r * q, g * q, bl * q); b.name:SetTextColor(1, 1, 1) end
  if b.hex ~= hex then b.hex = hex; A.E.Hue(b) end
  local kind = P(UnitClassification and UnitClassification(u), "normal")
  local rare, elite = kind == "rare" or kind == "rareelite", kind == "elite" or kind == "rareelite"
  local boss = kind == "worldboss" or b.key:find("^boss")
  local w = word or (boss and "Boss" or rare and elite and "Rare elite" or rare and "Rare" or elite and "Elite") or ""
  if b.solid and b.wordLow and word ~= "Dead" and word ~= "Ghost" then w = "" end
  b.word:SetText(w); b.word:SetTextColor(U.Hex((word == "Dead" or word == "Ghost") and "ff5c4d" or word and "a6a6a6" or rare and "c7c7cf" or "f0c060"))
  local e = not word and (boss or elite) and "gold" or not word and rare and "c7c7cf" or "foot"
  b.hpLine:Key(e); b.pic.line:Key(e); b.body.e:Key(e == "foot" and "000000" or e)
  local lv = P(UnitLevel(u)); b.lvl:SetText(lv and (lv > 0 and lv or "??") or "")
end
function F.Name(b) local n = UnitName(b.unit); if A.hub.nameOf then n = A.hub.nameOf(b.unit, n) or n end b.name:SetText(cut(b, n)) end
function F.Health(b)
  local u, d = b.unit, A.db
  local mx = UnitHealthMax(u)
  b.hp:SetMinMaxValues(0, mx); b.hp:SetValue(UnitHealth(u))
  if P(UnitIsDeadOrGhost(u), false) then b.pct:SetText(""); b.num:SetText("") else
    local function now() return UnitHealth(u) end local function most() return mx end local function miss() return UnitHealthMissing(u) end local function pc() return percent(u) end
    write(b.pct, says(b, "pct", "pct"), now, most, miss, pc); write(b.num, d.numbers and says(b, "num", "num") or "none", now, most, miss, pc)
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
  b.pp:SetMinMaxValues(0, UnitPowerMax(u, t)); b.pp:SetValue(v); b.pp:SetStatusBarColor(U.Hex(b.solid and t == 0 and DEEP or PCOL[t] or PCOL[0]))
  write(b.pow, A.db.numbers and (b.curvy or b.c.pw >= 11) and says(b, "pow", b.solid and t == 0 and "line" or "num") or "none", function() return v end, function() return UnitPowerMax(u, t) end, function() return UnitPowerMissing(u, t) end, function() percent(u); return UnitPowerPercent(u, t, false, hundred) end)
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
  if A.db.dark and b.style ~= "quiet" then b.hp:SetStatusBarColor(0.2, 0.21, 0.22) else local q = b.solid and 0.7 or 0.82; b.hp:SetStatusBarColor(r * q, g * q, bl * q) end
  b.name:SetTextColor(names and r or 1, names and g or 1, names and bl or 1); b.hex = hex; A.E.Hue(b); b.name:SetText(cut(b, e[1])); b.hp:SetMinMaxValues(0, 1); b.hp:SetValue(e[3]); b.pp:SetValue(e[4]); b.pp:SetStatusBarColor(U.Hex(b.key == "targettarget" and PCOL[1] or b.solid and DEEP or PCOL[0]))
  local function ex(t, id, def, share, all) local n = math.floor(share * all + 0.5); write(t, says(b, id, def), function() return tostring(n) end, function() return tostring(all) end, function() return tostring(all - n) end, function() return share * 100 end) end
  ex(b.pct, "pct", "pct", e[3], 2400); ex(b.num, "num", A.db.numbers and "num" or "none", e[3], 2400); ex(b.pow, "pow", A.db.numbers and (b.solid and "line" or "num") or "none", e[4], 3000); if not A.db.numbers then b.num:SetText(""); b.pow:SetText("") end b.lvl:SetText(e[5]); b.word:SetText(not (b.solid and b.wordLow) and e[6] or ""); b.word:SetTextColor(U.Hex("f0c060"))
  local line = e[6] and "gold" or "foot"; b.hpLine:Key(line); b.pic.line:Key(line); b.body.e:Key(e[6] and "gold" or "000000")
  if b.pic:IsShown() then b.flat:SetShown(b.c.pic ~= "3d"); figure(b, b.c.pic, "player"); if b.c.pic == "3d" then elseif e[2] and b.c.pic == "class" then b.flat:SetAtlas("classicon-" .. e[2]:lower()) else SetPortraitTexture(b.flat, "player") end end
  b.eye:SetAlpha(A.db.eye and b.key == "target" and 1 or 0); b.heal:SetMinMaxValues(0, 1); b.heal:SetValue(A.db.heals and b.key == "player" and 0.12 or 0); b.wall:SetValue(0); U.Clip(b.wall:GetStatusBarTexture(), b.hp)
  b.low:SetAlpha(b.key:find("^boss") and A.db.last >= 31 and 1 or 0)
  local c = b.cast; c:SetShown(b.c.cast and b.key ~= "pet" and b.key ~= "targettarget"); c:SetMinMaxValues(0, 1); c:SetValue(0.6); c:Tint(b.key == "focus" and "8a8a8a" or "gold"); c.no:SetShown(b.key == "focus"); c.t:SetText(b.key == "player" and "Healing Wave" or b.key == "focus" and "Dark Rite" or "Cinder Breath"); c.time:SetText("1.2"); c.i:SetTexture(136048)
  if b.edStage then b.lead:Show(); b.mark:SetTexCoord(0, 0.25, 0, 0.25); b.mark:Show(); b.eye:SetAlpha(A.db.eye and 1 or 0); F.Stage(b) end          -- (in the editor every part can be seen)
end
