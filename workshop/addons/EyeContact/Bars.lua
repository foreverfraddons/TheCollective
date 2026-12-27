-- Your own bars (they were an addon of their own, Running on Empty, before 0.3.0). Every one draws itself in a holder of its own. "src" hands out the numbers, so the settings picture can use examples.
local _, A = ...
local U = A.UI
local R = {}
A.R = R
local GCD = 29515                       -- (Forever's own global cooldown spell)
local POWER = { [0] = "4f8fe8", [1] = "d8483c", [2] = "d88a3c", [3] = "f0d23c" }
local HEALTH = "4fb85a"
R.POWER = POWER
R.LIST = { "health", "power", "mana", "points", "cast", "gcd", "swing", "five", "totems" }
R.NAMES = { health = "Health", power = "Mana, rage or energy", mana = "Mana while in a form", points = "Combo points, shards, ammo", cast = "Cast bar", gcd = "Global cooldown", swing = "Swing timer", five = "Five-second rule", totems = "Totems" }
-- which classes have use for a part
R.FOR = { mana = { DRUID = true }, points = { ROGUE = true, DRUID = true, WARLOCK = true, HUNTER = true, WARRIOR = true }, totems = { SHAMAN = true },
  five = { MAGE = true, PRIEST = true, WARLOCK = true, DRUID = true, SHAMAN = true, PALADIN = true, HUNTER = true } }
function R.Suits(key, class) return not R.FOR[key] or R.FOR[key][class] == true end

-- ---------------------------------------------------------------- colours that change at a limit. The game does the comparing: the number is hidden from us.
local curves = {}
local function limitCurve(normal, low, at)
  local k = normal .. low .. at
  if curves[k] == nil then
    curves[k] = false
    if C_CurveUtil and C_CurveUtil.CreateColorCurve then
      local c = C_CurveUtil.CreateColorCurve()
      c:SetType(Enum.LuaCurveType.Step)
      local r, g, b = U.Hex(low); c:AddPoint(0, CreateColor(r, g, b, 1))
      r, g, b = U.Hex(normal); c:AddPoint(at, CreateColor(r, g, b, 1))
      curves[k] = c
    end
  end
  return curves[k]
end
local hundred
local function percentCurve()
  if hundred == nil then
    hundred = false
    if C_CurveUtil and C_CurveUtil.CreateCurve then hundred = C_CurveUtil.CreateCurve(); hundred:AddPoint(0, 0); hundred:AddPoint(1, 100) end
  end
  return hundred or nil
end

-- the real numbers (many of them hidden: straight into a bar or a text with them)
local REAL = {}
R.REAL = REAL
function REAL.class() local _, c = UnitClass("player"); return c end
function REAL.power(bar, text, how, lim)
  local t = A.Plain(UnitPowerType("player"), 0)
  bar:SetMinMaxValues(0, UnitPowerMax("player", t)); bar:SetValue(UnitPower("player", t))
  local base = POWER[t] or POWER[0]
  local low = lim[t]
  local curve
  if low then
    if t == 0 then curve = limitCurve(base, A.db.res.low, low / 100) else curve = limitCurve(A.db.res.ready, base, low / 100) end      -- (rage and energy light up when there is enough)
  end
  local col = curve and UnitPowerPercent("player", t, false, curve)
  if col then bar:SetStatusBarColor(col:GetRGB()) else bar:SetStatusBarColor(U.Hex(base)) end
  if how == "percent" then text:SetFormattedText("%.0f%%", UnitPowerPercent("player", t, false, percentCurve())) elseif how == "number" then text:SetText(AbbreviateNumbers(UnitPower("player", t))) else text:SetText("") end
end
function REAL.mana(bar, text, how)
  bar:SetMinMaxValues(0, UnitPowerMax("player", 0)); bar:SetValue(UnitPower("player", 0)); bar:SetStatusBarColor(U.Hex(POWER[0]))
  if how == "percent" then text:SetFormattedText("%.0f%%", UnitPowerPercent("player", 0, false, percentCurve())) elseif how == "number" then text:SetText(AbbreviateNumbers(UnitPower("player", 0))) else text:SetText("") end
end
function REAL.inForm() return A.Plain(UnitPowerType("player"), 0) ~= 0 end
function REAL.health(bar, text, how, low)
  bar:SetMinMaxValues(0, UnitHealthMax("player")); bar:SetValue(UnitHealth("player"))
  local curve = low and limitCurve(HEALTH, A.db.res.low, low / 100)
  local col = curve and UnitHealthPercent("player", false, curve)
  if col then bar:SetStatusBarColor(col:GetRGB()) else bar:SetStatusBarColor(U.Hex(HEALTH)) end
  if how == "percent" then text:SetFormattedText("%.0f%%", UnitHealthPercent("player", false, percentCurve())) elseif how == "number" then text:SetText(AbbreviateNumbers(UnitHealth("player"))) else text:SetText("") end
end
-- what the class counts: kind, amount, how many fit, is it low
function REAL.count(class)
  if class == "ROGUE" or (class == "DRUID" and REAL.inForm()) then return "points", GetComboPoints("player", "target"), 5 end
  if class == "WARLOCK" then local n = C_Item.GetItemCount(6265); return "shards", n, nil, n <= A.db.res.limits.shards end
  if class == "HUNTER" or class == "WARRIOR" or class == "ROGUE" then
    local id = GetInventoryItemID("player", 0)
    if id then local n = C_Item.GetItemCount(id); return "ammo", n, nil, n <= A.db.res.limits.ammo end
  end
end
-- cost of the spell being cast, as mana
function REAL.cost(spell)
  if not spell or A.Secret(spell) then return end
  for _, c in ipairs(C_Spell.GetSpellPowerCost(spell) or {}) do
    if A.Plain(c.type) == 0 then local v = A.Plain(c.cost, 0); if v > 0 then return v end end
  end
end

-- ---------------------------------------------------------------- building
local ARC = { health = "L", mana = "L", five = "L", power = "R", swing = "R", gcd = "R" }
local THIN = { mana = true, five = true, swing = true, gcd = true }
-- its picture (a curve or a straight bar) and which way it fills
local function dress(bar, key, shape)
  local arc = shape == "arc" and ARC[key]
  if arc then A.F.Curve(bar, A.MEDIA .. (THIN[key] and "thin" or "arc") .. arc) else A.F.Curve(bar) end
  if bar.line then bar.line:SetShown(not arc) end
  local way = A.E.Get(key, "bar", "to"); if not way or arc and way ~= "down" then way = arc and "up" or way or "right" end
  A.F.Run(bar, way)
  return way
end
local function newBar(f)
  local b = U.Bar(f, "accent", 0.75)
  b:SetAllPoints()
  b.line = U.Edge(b, "foot", 1, 0.9)
  b.top = CreateFrame("Frame", nil, b); b.top:SetAllPoints()
  b.text = U.WorldText(b.top, 12, "text", true); b.text:SetPoint("CENTER")
  return b
end
local MAKE = {}
-- one bar with a number
function MAKE.plain(f) f.bar = newBar(f) end
function MAKE.power(f)
  f.bar = newBar(f)
  -- the piece of the bar the spell you are casting will use: a second bar, hung on the end of the first, that fills backwards
  local c = CreateFrame("StatusBar", nil, f.bar)
  f.cost = c
  c:SetStatusBarTexture(U.M .. "bar"); c:SetStatusBarColor(1, 1, 1, 0.45); c:SetReverseFill(true); c:SetMinMaxValues(0, 1); c:SetValue(0); c:Hide(); U.Clip(c:GetStatusBarTexture(), f.bar)
  -- marks at the price of your own spells
  f.marks = {}
end
function MAKE.points(f)
  f.bar = newBar(f)
  f.full = CreateFrame("StatusBar", nil, f.bar)          -- (only fills at five: from 4 to 5, all at once)
  f.full:SetAllPoints(); f.full:SetStatusBarTexture(U.M .. "bar"); f.full:SetMinMaxValues(4, 5); f.full:SetValue(0); U.Clip(f.full:GetStatusBarTexture(), f.bar)
  f.bar.top:SetFrameLevel(f.full:GetFrameLevel() + 2)
  f.cuts = {}
  for i = 1, 4 do f.cuts[i] = U.Flat(f.bar.top, "foot", 1, "ARTWORK"); f.cuts[i]:SetWidth(3) end
end
function MAKE.cast(f)
  f.bar = newBar(f)
  f.bar.text:ClearAllPoints(); f.bar.text:SetPoint("RIGHT", -6, 0)
  f.icon = U.Icon(f.bar.top, 20); f.icon:SetPoint("RIGHT", f.bar, "LEFT", -3, 0)
  f.name = U.WorldText(f.bar.top, 12, "text", true); f.name:SetPoint("LEFT", 6, 0); f.name:SetPoint("RIGHT", f.bar.text, "LEFT", -6, 0); f.name:SetWordWrap(false)
  f.lag = U.Flat(f.bar.top, "bad", 0.45, "BACKGROUND"); f.lag:SetPoint("TOPRIGHT", f.bar); f.lag:SetPoint("BOTTOMRIGHT", f.bar); f.lag:SetWidth(4); f.lag:Hide()
end
function MAKE.swing(f)
  f.bar = newBar(f)
  f.off = U.Bar(f, "soft", 0.6); f.off.line = U.Edge(f.off, "foot", 1, 0.9)
  f.off:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -2); f.off:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", 0, -2); f.off:SetHeight(4)
  f.still = U.Flat(f.bar.top, "gold", 0.9, "ARTWORK"); f.still:SetWidth(2); f.still:Hide()
end
local ELEMENT = { "d9643a", "8a6b3f", "3f86d9", "b9c7d9" }          -- fire, earth, water, air
function MAKE.totems(f)
  f.t = {}
  for i = 1, 4 do
    local b = U.Bar(f, ELEMENT[i], 0.7); b.line = U.Edge(b, "foot", 1, 0.9)
    b.icon = U.Icon(b, 16); b.icon:SetPoint("LEFT", 1, 0)
    b.text = U.WorldText(b, 11, "text", true); b.text:SetPoint("RIGHT", -4, 0)
    b.base = ELEMENT[i]
    f.t[i] = b
  end
end
MAKE.health, MAKE.mana, MAKE.gcd, MAKE.five = MAKE.plain, MAKE.plain, MAKE.plain, MAKE.plain
function R.New(parent, key)
  local f = CreateFrame("Frame", nil, parent)
  f.key = key
  MAKE[key](f)
  if f.bar and key ~= "gcd" then A:Part(f, "text", key == "cast" and "Cast time" or "Number", f.bar.text, { text = true }) end
  if f.name then A:Part(f, "name", "Spell name", f.name, { text = true }); A:Part(f, "icon", "Spell icon", f.icon); A:Part(f, "lag", "Connection delay", f.lag, { noMove = true, noSize = true }) end
  if f.off then A:Part(f, "off", "Off hand", f.off, { noSize = true, bar = true, line = f.off.line, to = false }) end
  if f.t then for i, b in ipairs(f.t) do local n = ({ "Fire", "Earth", "Water", "Air" })[i]; A:Part(f, "t" .. i, n, b, { bar = true, line = b.line }); A:Part(f, "i" .. i, n .. ": icon", b.icon); A:Part(f, "n" .. i, n .. ": time", b.text, { text = true }) end end
  if f.bar then A:Part(f, "bar", "Bar", f.bar, { noMove = true, noSize = true, bar = true, line = f.bar.line, steer = true, hue = function() return U.ClassHex((select(2, UnitClass("player")))) end }) end
  return f
end
-- a line across a bar, at that share of its length
function R.Line(t, bar, tall, share, w, h, thick)
  t:ClearAllPoints()
  if tall then t:SetPoint("LEFT", bar, "BOTTOMLEFT", 0, h * share); t:SetPoint("RIGHT", bar, "BOTTOMRIGHT", 0, h * share); t:SetHeight(thick) else t:SetPoint("TOP", bar, "TOPLEFT", w * share, 0); t:SetPoint("BOTTOM", bar, "BOTTOMLEFT", w * share, 0); t:SetWidth(thick) end
end
-- size, shape, letters
function R.Dress(f, k)
  local p = A.db.res.parts[f.key]
  k = k or 1
  f:SetSize(p.w * k, p.h * k)
  if f.bar then
    f.way = dress(f.bar, f.key, p.shape)
    if f.full then A.F.Run(f.full, f.way) end if f.off then A.F.Run(f.off, f.way == "left" and "left" or "right") end
    f.bar.text:SetFont(U.BOLD, math.max(8, p.font * k), "OUTLINE")
    if p.shape == "arc" and ARC[f.key] then
      f.bar.text:ClearAllPoints(); f.bar.text:SetPoint(ARC[f.key] == "L" and "BOTTOMRIGHT" or "BOTTOMLEFT", f, "BOTTOM", ARC[f.key] == "L" and 14 * k or -14 * k, -4)
    elseif f.key ~= "cast" then f.bar.text:ClearAllPoints(); f.bar.text:SetPoint("CENTER") end
  end
  if f.name then f.name:SetFont(U.BOLD, math.max(8, p.font * k), "OUTLINE"); f.icon:SetSize(p.h * k, p.h * k) end
  local tall = f.way == "up" or f.way == "down"
  if f.cuts then for i, c in ipairs(f.cuts) do R.Line(c, f.bar, tall, i / 5, p.w * k, p.h * k, 3) end end
  if f.lag then local a, b = unpack(A.F.END[f.way]); f.lag:ClearAllPoints(); f.lag:SetPoint(a, f.bar); f.lag:SetPoint(b, f.bar); f.lag:SetSize(4, 4) end
  if f.cost then
    A.F.Hang(f.cost, f.bar:GetStatusBarTexture(), f.way, (tall and p.h or p.w) * k, true); f.cost:SetAlpha(f.bar.curve and 0 or 1)          -- (on a curve there is no place for it)
  end
  if f.t then
    local w = (p.w * k - 9) / 4
    for i, b in ipairs(f.t) do b:ClearAllPoints(); b:SetPoint("LEFT", (i - 1) * (w + 3), 0); b:SetSize(w, p.h * k); b.icon:SetSize(p.h * k - 2, p.h * k - 2); b.text:SetFont(U.BOLD, math.max(8, p.font * k), "OUTLINE") end
  end
  A:Fit(f, f.key, k)
end
function R.Marks(f, src)
  local p = A.db.res.parts.power
  local n = 0
  if A.db.res.marks and p.shape ~= "arc" and src.price then
    for _, cost in ipairs(src.price()) do
      n = n + 1
      local m = f.marks[n]
      if not m then
        m = CreateFrame("StatusBar", nil, f.bar); m:SetAllPoints(); m:SetStatusBarTexture(U.M .. "bar"); m:SetStatusBarColor(1, 1, 1, 0)
        m.tick = m:CreateTexture(nil, "OVERLAY"); m.tick:SetColorTexture(1, 1, 1, 0.8)
        f.marks[n] = m
      end
      local t, way = m:GetStatusBarTexture(), f.way or "right"; A.F.Run(m, way); local a, b = unpack(A.F.END[way]); m.tick:ClearAllPoints(); m.tick:SetPoint(a, t); m.tick:SetPoint(b, t); m.tick:SetSize(1, 1)
      m:SetMinMaxValues(0, src.maxPower()); m:SetValue(cost); m:Show()
    end
  end
  for i = n + 1, #f.marks do f.marks[i]:Hide() end
end
function R.Count(f, kind, n, most, low)
  if kind == "points" then
    f.bar:SetMinMaxValues(0, most); f.bar:SetValue(n); f.bar:Tint(A.db.res.pointColour)
    f.full:SetValue(n); f.full:SetStatusBarColor(U.Hex(A.db.res.ready)); f.full:Show()
    f.bar.text:SetText("")
  else
    f.bar:SetMinMaxValues(0, 1); f.bar:SetValue(1); f.bar:Tint(low and A.db.res.low or (kind == "shards" and "8a5fc7" or "6b5a48"))
    f.full:Hide(); f.bar.text:SetText((kind == "shards" and "Shards " or "Ammo ") .. n)
  end
  for i = 1, 4 do f.cuts[i]:SetShown(kind == "points") end
end
R.GCD = GCD
