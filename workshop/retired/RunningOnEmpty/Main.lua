-- Running on Empty: settings, looks, and when each part shows and moves.
local _, A = ...
local U, R = A.UI, A.R
if A.ModuleRev then A:ModuleRev("RunningOnEmpty", 1) end
local REAL = R.REAL
local parts, live = {}, {}
local class, fight = "WARRIOR", false
local SHAPES = { { "bar", "Straight" }, { "arc", "Arc" } }
local TEXTS = { { "none", "No number" }, { "percent", "Percent" }, { "number", "Amount" } }

local function part(w, h, font, text) return { show = true, w = w, h = h, font = font, shape = "bar", text = text or "none" } end
local defaults = {
  when = "fight", rest = 0, size = 1, low = "ff5c4d", ready = "ffd75e", pointColour = "f0c060", marks = true, cost = true, queued = "f0c060", lag = true,
  limits = { health = 35, mana = 30, rage = 60, energy = 80, ammo = 200, shards = 2, totem = 10 },
  parts = { health = part(240, 12, 11, "percent"), power = part(240, 16, 12, "number"), mana = part(240, 8, 10), points = part(240, 12, 11), cast = part(240, 18, 12), gcd = part(240, 3, 9),
    swing = part(240, 6, 9), five = part(240, 4, 9), totems = part(240, 18, 11) },
}
-- a look names the place, size and shape of every part
local function look(id, name, about, t)
  local v = { pos = {} }
  for key, p in pairs(t) do
    v.pos[key] = { p[1], p[2] }
    v["parts." .. key .. ".w"], v["parts." .. key .. ".h"], v["parts." .. key .. ".shape"] = p[3], p[4], p[5] or "bar"
    v["parts." .. key .. ".font"], v["parts." .. key .. ".text"] = p[6] or 11, p[7] or "none"
  end
  return { id = id, name = name, about = about, values = v }
end
local looks = {
  look("stack", "Stack", "One block under your feet, a line and a number for each thing.", {
    points = { 0, -166, 240, 12 }, health = { 0, -182, 240, 12, "bar", 11, "percent" }, power = { 0, -200, 240, 16, "bar", 12, "number" }, mana = { 0, -215, 240, 8 },
    five = { 0, -224, 240, 4 }, gcd = { 0, -230, 240, 3 }, swing = { 0, -238, 240, 6 }, cast = { 0, -260, 240, 18, "bar", 12 }, totems = { 0, -284, 240, 18 } }),
  look("arcs", "Arcs", "Curves beside your character. Your eyes stay on the fight.", {
    health = { -130, -20, 64, 256, "arc", 13, "percent" }, power = { 130, -20, 64, 256, "arc", 13, "percent" }, mana = { -108, -20, 58, 220, "arc", 10 }, five = { -92, -20, 52, 190, "arc", 9 },
    gcd = { 92, -20, 52, 190, "arc", 9 }, swing = { 108, -20, 58, 220, "arc", 9 }, points = { 0, -168, 170, 12 }, cast = { 0, -192, 200, 18, "bar", 12 }, totems = { 0, -218, 200, 18 } }),
  look("rail", "Rail", "One slim line: health to the left, power to the right, what you count in the middle.", {
    health = { -128, -190, 190, 7, "bar", 11, "none" }, power = { 128, -190, 190, 7, "bar", 11, "none" }, points = { 0, -190, 60, 16, "bar", 11 }, mana = { 128, -198, 190, 4 }, five = { 128, -204, 190, 3 },
    gcd = { 0, -202, 60, 3 }, swing = { -128, -198, 190, 4 }, cast = { 0, -218, 220, 14, "bar", 11 }, totems = { 0, -238, 220, 16, "bar", 10 } }),
}

-- ---------------------------------------------------------------- what is used, and what shows now
local function used(key) return A.db.parts[key].show and R.Suits(key, class) end
-- one cast bar of your own on the screen
local function ownBar(on) A.Veil({ "PlayerCastingBarFrame", "CastingBarFrame" }, on); for _, fn in pairs(A.hub.castSwap or {}) do A.Try(fn) end end
A.Used = used
local function visible(key)
  if A.arranging then return true end
  if key == "cast" then return live.cast ~= nil end
  if key == "mana" and not REAL.inForm() then return false end
  if key == "points" and not REAL.count(class) then return false end
  if key == "gcd" then return live.gcd == true end
  if key == "five" then return live.five ~= nil end
  if key == "swing" then return live.main ~= nil or live.second ~= nil end
  if key == "totems" then return live.totem == true end
  return true
end
local function show()
  for _, key in ipairs(R.LIST) do
    local f = parts[key]
    if f then
      local on = A:Live() and used(key) and visible(key)
      f:SetShown(on)
      if on then
        local rest = A.db.when == "fight" and not fight and not A.arranging and key ~= "cast"
        f:SetAlpha(rest and A.db.rest / 100 or 1)
      end
    end
  end
end

local function power()
  if parts.power and used("power") then
    REAL.power(parts.power.bar, parts.power.bar.text, A.db.parts.power.text, { [0] = A.db.limits.mana, [1] = A.db.limits.rage, [3] = A.db.limits.energy })
  end
  if used("mana") and REAL.inForm() then REAL.mana(parts.mana.bar, parts.mana.bar.text, A.db.parts.mana.text) end
end
local function health() if used("health") then REAL.health(parts.health.bar, parts.health.bar.text, A.db.parts.health.text, A.db.limits.health) end end
local function count()
  if not used("points") then return end
  local kind, n, most, low = REAL.count(class)
  if kind then R.Count(parts.points, kind, n, most, low) end
end

-- ---------------------------------------------------------------- casts
local castClock
local function endCast()
  live.cast = nil
  castClock = A:Stop(castClock)
  if parts.power then parts.power.cost:Hide() end
  show()
end
local function cast(channel)
  local name, _, icon, s, e, _, a, b, c = (channel and UnitChannelInfo or UnitCastingInfo)("player")
  if name == nil then return endCast() end
  local id = channel and b or c
  local f = parts.cast
  local d = (channel and UnitChannelDuration or UnitCastingDuration)("player")
  if d then
    local way = Enum.StatusBarTimerDirection
    f.bar:SetTimerDuration(d, Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.Immediate, channel and way.RemainingTime or way.ElapsedTime)
  end
  f.bar:Tint(channel and "5c9ee0" or "accent")
  f.icon:SetTexture(icon); f.name:SetText(name)
  local rank = not A.Secret(id) and id and C_Spell.GetSpellSubtext(id)
  if rank and rank ~= "" and not A.Secret(name) then f.name:SetText(name .. "  |cffa6a6a6" .. rank .. "|r") end
  -- the tail in which the server already has your next key: only drawn when the times can be read
  local lagged
  if A.db.lag and not channel and A.Plain(s) and A.Plain(e) and e > s then
    local _, _, _, world = GetNetStats()
    local part2 = A.Clamp((world or 0) / (e - s), 0, 0.5)
    if part2 > 0 then f.lag:SetWidth(math.max(1, A.db.parts.cast.w * part2)); lagged = true end
  end
  f.lag:SetShown(lagged or false)
  live.cast = d or true
  castClock = A:Stop(castClock)
  if d then castClock = A:Every(0.1, function() f.bar.text:SetFormattedText("%.1f", d:GetRemainingDuration()) end); f.bar.text:SetFormattedText("%.1f", d:GetRemainingDuration()) end
  if A.db.cost and used("power") and not channel and A.Plain(UnitPowerType("player")) == 0 then
    local price = REAL.cost(id)
    if price then
      parts.power.cost:SetMinMaxValues(0, UnitPowerMax("player", 0)); parts.power.cost:SetValue(price); parts.power.cost:Show()
    end
  end
  show()
end

-- ---------------------------------------------------------------- our own clocks: swings and the five seconds. One frame script, only while something runs.
local clock
local function tick()
  local now, any = GetTime(), false
  local f = parts.swing
  for i, k in ipairs({ "main", "second" }) do
    local s = live[k]
    if s then
      local left = s[1] + s[2] - now
      if left <= 0 then live[k] = nil; show() else
        any = true
        local bar = i == 1 and f.bar or f.off
        bar:SetMinMaxValues(0, s[2]); bar:SetValue(s[2] - left)
      end
    end
  end
  f.bar:SetAlpha(live.main and 1 or 0); f.off:SetShown(live.second ~= nil)
  if live.five then
    local left = live.five - now
    if left <= 0 then live.five = nil; show() else any = true; parts.five.bar:SetValue(left) end
  end
  if not any then clock = A:Stop(clock) end
end
local function run() if not clock then clock = A:Every(0, tick) end end
local QUEUED = { 78, 845, 6807, 2973 }          -- Heroic Strike, Cleave, Maul, Raptor Strike: found by name, so every rank counts
local function swingColour()
  if not used("swing") then return end
  local waiting = false
  for _, id in ipairs(QUEUED) do
    local n = C_Spell.GetSpellName(id)
    if n and A.Plain(C_Spell.IsCurrentSpell(n)) then waiting = true end
  end
  parts.swing.bar:Tint(waiting and A.db.queued or "e8e2d6")
end
local function swing(duration, hand)
  if not used("swing") then return end
  local d = A.Plain(duration)
  if not d then                                  -- (hidden: the last speed we could read)
    local m, o = UnitAttackSpeed("player")
    d = A.Plain(hand == 1 and o or m) or live.speed or 2
  elseif hand ~= 1 then live.speed = d end
  if d <= 0 then return end
  live[hand == 1 and "second" or "main"] = { GetTime(), d, hand }
  local st = parts.swing.still
  st:SetShown(hand == 2 and A.db.parts.swing.shape ~= "arc")
  if hand == 2 then st:ClearAllPoints(); local x = A.db.parts.swing.w * A.db.size * math.max(0, 1 - 0.5 / d); st:SetPoint("TOP", parts.swing.bar, "TOPLEFT", x, 0); st:SetPoint("BOTTOM", parts.swing.bar, "BOTTOMLEFT", x, 0) end
  swingColour(); run(); show()
end
local function speed()
  local s, d = live.main, A.Plain((UnitAttackSpeed("player")))
  if s and d and d > 0 and s[3] ~= 2 and math.abs(d - s[2]) > 0.01 then      -- (haste in the middle of a swing: the same share is still to come)
    local now = GetTime()
    local done = A.Clamp((now - s[1]) / s[2], 0, 1)
    s[1], s[2] = now - done * d, d
  end
end

-- ---------------------------------------------------------------- global cooldown
local gcdClock
local function gcd(again)
  if not used("gcd") then return end
  local i = C_Spell.GetSpellCooldown(R.GCD)
  local on = i and A.Plain(i.isActive) == true
  if on and (not live.gcd or again == true) then
    parts.gcd.bar:SetTimerDuration(C_Spell.GetSpellCooldownDuration(R.GCD), nil, Enum.StatusBarTimerDirection.RemainingTime)
    live.gcd = true; show()
    gcdClock = gcdClock or A:Every(0.1, function() gcd() end)          -- (the game doesn't say when a cooldown ends)
  elseif not on and live.gcd then live.gcd = nil; gcdClock = A:Stop(gcdClock); show() end
end

-- ---------------------------------------------------------------- totems
local totemClock
local function totemTick()
  local now, any = GetTime(), false
  for i, b in ipairs(parts.totems.t) do
    local t = live["t" .. i]
    if t then
      local left = t[1] + t[2] - now
      if left <= 0 then live["t" .. i] = nil; b:Hide() else
        any = true
        b:SetMinMaxValues(0, t[2]); b:SetValue(left); b.text:SetText(U.Time(left)); b:Tint(left <= A.db.limits.totem and A.db.low or b.base)
      end
    end
  end
  if not any then totemClock = A:Stop(totemClock) end
  if (live.totem or false) ~= any then live.totem = any; show() end
end
local function totems()
  if not used("totems") then return end
  for i, b in ipairs(parts.totems.t) do
    local have, name, s, d, icon = GetTotemInfo(i)
    if not (A.Secret(have) or A.Secret(s) or A.Secret(d)) then
      if have and d and d > 0 then live["t" .. i] = { s, d }; b.icon:SetTexture(icon); b:Show() else live["t" .. i] = nil; b:Hide() end
    end                                          -- (hidden: the bar we have keeps counting)
  end
  totemClock = totemClock or A:Every(0.25, totemTick)
  totemTick()
end

-- ---------------------------------------------------------------- putting it all on the screen
function A.OnRefresh()
  for _, key in ipairs(R.LIST) do R.Dress(parts[key], A.db.size) end
  parts.five.bar:SetMinMaxValues(0, 5); parts.five.bar:Tint("4f8fe8"); parts.gcd.bar:Tint("text")
  R.Marks(parts.power, { price = A.Prices, maxPower = function() return UnitPowerMax("player", (UnitPowerType("player"))) end })
  if A.arranging then
    for _, key in ipairs(R.LIST) do local b = parts[key].bar; if b then b:SetMinMaxValues(0, 1); b:SetValue(0.7) end end
    for i, b in ipairs(parts.totems.t) do b:SetMinMaxValues(0, 1); b:SetValue(1 - i * 0.2); b.text:SetText(tostring(60 - i * 12)); b:Show() end
    parts.cast.name:SetText("Your spell"); parts.cast.bar.text:SetText("1.4")
  else health(); power(); count(); swingColour(); gcd(); totems() end
  A:PlaceAll()
  show(); ownBar(used("cast"))
end
-- prices of the energy or rage spells you chose (or a sensible set per class), highest known rank by name
local PRICE = { ROGUE = { 1752, 2098, 408 }, WARRIOR = { 12294, 23881, 845 }, DRUID = { 5221, 1082 } }
function A.Prices()
  local o, seen = {}, {}
  for _, id in ipairs(PRICE[class] or {}) do
    local n = C_Spell.GetSpellName(id)
    local info = n and C_Spell.GetSpellInfo(n)          -- (by name: only what this character knows)
    for _, c in ipairs(info and C_Spell.GetSpellPowerCost(info.spellID) or {}) do
      local v = A.Plain(c.cost, 0)
      if A.Plain(c.type) == A.Plain(UnitPowerType("player"), 0) and v > 0 and not seen[v] then seen[v] = true; o[#o + 1] = v end
    end
  end
  return o
end
function A.OnArrange() A.OnRefresh() end
function A.OnOn() fight = InCombatLockdown() end
function A.OnOff()
  endCast()
  clock, gcdClock, totemClock = A:Stop(clock), A:Stop(gcdClock), A:Stop(totemClock)
  wipe(live)
  ownBar(false)
  for _, f in pairs(parts) do f:Hide() end
end

A:On("PLAYER_REGEN_DISABLED", function() fight = true; show() end)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; show() end)
A:OnUnit("UNIT_HEALTH", "player", health)
A:OnUnit("UNIT_MAXHEALTH", "player", health)
A:OnUnit("UNIT_POWER_FREQUENT", "player", function() power(); count() end)
A:OnUnit("UNIT_MAXPOWER", "player", function() power() end)
A:OnUnit("UNIT_DISPLAYPOWER", "player", function() A.OnRefresh() end)
A:On("PLAYER_TARGET_CHANGED", function() count() end)
A:On("BAG_UPDATE_DELAYED", function() count() end)
A:On("PLAYER_ENTERING_WORLD", function() A.OnRefresh() end)
A:OnUnit("UNIT_SPELLCAST_START", "player", function() if used("cast") then cast(false) end end)
A:OnUnit("UNIT_SPELLCAST_DELAYED", "player", function() if live.cast then cast(false) end end)
A:OnUnit("UNIT_SPELLCAST_CHANNEL_START", "player", function() if used("cast") then cast(true) end end)
A:OnUnit("UNIT_SPELLCAST_CHANNEL_UPDATE", "player", function() if live.cast then cast(true) end end)
for _, e in ipairs({ "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED" }) do
  A:OnUnit(e, "player", function() if live.cast and UnitCastingInfo("player") == nil and UnitChannelInfo("player") == nil then endCast() end end)
end
A:OnUnit("UNIT_SPELLCAST_CHANNEL_STOP", "player", endCast)
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, _, id)
  if used("five") and REAL.cost(id) then live.five = GetTime() + 5; run(); show() end
end)
A:On("PLAYER_SWING", swing)
A:OnUnit("UNIT_ATTACK_SPEED", "player", speed)
A:On("CURRENT_SPELL_CAST_CHANGED", swingColour)
A:On("SPELL_UPDATE_COOLDOWN", function() gcd(true) end)
A:On("PLAYER_TOTEM_UPDATE", totems)

-- ---------------------------------------------------------------- the picture above the settings: the same parts, with example numbers
function A.Sample(f)
  if f.health then local h = f.health; h.bar:SetValue(0.72); h.bar:SetStatusBarColor(U.Hex("4fb85a")); h.bar.text:SetText(A.db.parts.health.text == "percent" and "72%" or A.db.parts.health.text == "number" and "1730" or "") end
  if f.power then local pw = f.power; pw.bar:SetValue(0.55); pw.bar:SetStatusBarColor(U.Hex(R.POWER[class == "ROGUE" and 3 or class == "WARRIOR" and 1 or 0])); pw.bar.text:SetText(A.db.parts.power.text == "percent" and "55%" or A.db.parts.power.text == "number" and "1512" or "") pw.cost:SetShown(A.db.cost); pw.cost:SetMinMaxValues(0, 1); pw.cost:SetValue(0.12) end
  if f.points then if class == "WARLOCK" then R.Count(f.points, "shards", 4) elseif class == "HUNTER" then R.Count(f.points, "ammo", 640) else R.Count(f.points, "points", 3, 5) end end
  if f.cast then f.cast.bar:SetValue(0.6); f.cast.name:SetText("Your spell"); f.cast.bar.text:SetText("1.1"); f.cast.icon:SetTexture(136048); f.cast.lag:SetShown(A.db.lag) end
  if f.gcd then f.gcd.bar:SetValue(0.4); f.gcd.bar:Tint("text") end
  if f.swing then f.swing.bar:SetValue(0.5); f.swing.bar:Tint("e8e2d6"); f.swing.off:SetShown(f.swing.edStage == true) end
  if f.five then f.five.bar:SetValue(0.6); f.five.bar:Tint("4f8fe8") end
  if f.totems then for i, b in ipairs(f.totems.t) do b:SetMinMaxValues(0, 1); b:SetValue(1 - i * 0.2); b.text:SetText(tostring(70 - i * 15)); b.icon:SetTexture(136020 + i) end end
end
local function preview(box)
  local f = {}
  local head = CreateFrame("Frame", nil, box); head:SetPoint("CENTER"); head:SetSize(1, 1)
  local man = U.Pic(box, "dot", 26, "soft", "BORDER"); man:SetPoint("CENTER", head, 0, 52); man:SetAlpha(0.35)
  local body = U.Round(box, "soft", 0.35, "BORDER"); body:SetSize(34, 52); body:SetPoint("TOP", man, "BOTTOM", 0, -1)
  for _, key in ipairs(R.LIST) do f[key] = R.New(box, key) end
  return function()
    -- as big as fits, with everything in it
    local lo, hi, at = -10, 40, {}
    for _, key in ipairs(R.LIST) do
      local p, piece = A.db.parts[key], A.pieces[key]
      at[key] = A.db.pos[key] or { piece and piece.x or 0, piece and piece.y or 0 }
      if p.show and R.Suits(key, class) and key ~= "mana" then lo, hi = math.min(lo, at[key][2] - p.h / 2), math.max(hi, at[key][2] + p.h / 2) end
    end
    local k = math.min(0.9, ((box:GetHeight() or 176) - 14) / (hi - lo + 10))
    man:ClearAllPoints(); man:SetPoint("CENTER", head, 0, (24 - (hi + lo) / 2) * k); man:SetSize(34 * k, 34 * k); body:SetSize(44 * k, 66 * k)
    for _, key in ipairs(R.LIST) do
      local x, p = f[key], A.db.parts[key]
      R.Dress(x, k)
      x:ClearAllPoints()
      x:SetPoint("CENTER", head, "CENTER", at[key][1] * k, (at[key][2] - (hi + lo) / 2) * k)
      x:SetShown(p.show and R.Suits(key, class) and key ~= "mana")
      if x.bar then x.bar:SetMinMaxValues(0, 1) end
    end
    A.Sample(f)
  end
end

-- ---------------------------------------------------------------- settings
local pages = {
  { name = "Parts" }, { name = "Sizes" },
  { name = "Warnings",
    { "head", "Colour changes when something runs low" },
    { "slider", "limits.health", "Health under", 0, 90, 5, function(v) return v .. "%" end },
    { "slider", "limits.mana", "Mana under", 0, 90, 5, function(v) return v .. "%" end },
    { "slider", "limits.ammo", "Ammo at", 0, 1000, 20 }, { "slider", "limits.shards", "Soul shards at", 0, 20, 1 },
    { "slider", "limits.totem", "Totem's last seconds", 0, 30, 1, function(v) return v .. " s" end },
    { "colour", "low", "Colour for low" },
    { "head", "And when there is enough" },
    { "slider", "limits.rage", "Rage from", 5, 100, 5 }, { "slider", "limits.energy", "Energy from", 5, 100, 5 },
    { "colour", "ready", "Colour for enough, and for five points" } },
}
for _, key in ipairs(R.LIST) do
  table.insert(pages[1], { "toggle", "parts." .. key .. ".show", R.NAMES[key], show = function() return R.Suits(key, class) end })
  local on = function() return A.db.parts[key].show and R.Suits(key, class) end
  local p = pages[2]
  table.insert(p, { "head", R.NAMES[key], show = on })
  table.insert(p, { "slider", "parts." .. key .. ".w", "Width", 30, 500, 2, show = on })
  table.insert(p, { "slider", "parts." .. key .. ".h", "Height", 2, 320, 1, show = on })
  table.insert(p, { "slider", "parts." .. key .. ".font", "Letters", 8, 24, 1, adv = true, show = on })
  if key == "health" or key == "power" or key == "mana" then table.insert(p, { "choice", "parts." .. key .. ".text", "Number on it", TEXTS, show = on }) end
  if key ~= "points" and key ~= "cast" and key ~= "totems" then table.insert(p, { "choice", "parts." .. key .. ".shape", "Shape", SHAPES, adv = true, show = on }) end
end
for _, o in ipairs({ { "head", "When and how" }, { "choice", "when", "Shows", { { "fight", "Only in a fight" }, { "always", "Always" } }, hint = "The cast bar always shows while you cast." },
  { "slider", "rest", "How much of it stays between fights", 0, 100, 5, function(v) return v .. "%" end, show = function() return A.db.when == "fight" end },
  { "slider", "size", "Size of everything", 0.6, 1.6, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end },
  { "toggle", "cost", "What your cast will use", hint = "Marks the piece of your mana that the spell you are casting takes." },
  { "toggle", "marks", "Marks at the price of your main attacks", hint = "Thin lines on the rage or energy bar.", adv = true },
  { "toggle", "lag", "Connection delay on the cast bar", adv = true },
  { "colour", "pointColour", "Combo points", adv = true }, { "colour", "queued", "Swing with an attack waiting", adv = true },
  }) do table.insert(pages[1], o) end

local editor = { kinds = {}, make = function(h, k) local f = R.New(h, k); f:SetPoint("CENTER"); return f end, size = function(k) return A.db.parts[k].w, A.db.parts[k].h + 20 end, draw = function(f, k) f.edStage = true; R.Dress(f, 1); if f.bar then f.bar:SetMinMaxValues(0, 1) end A.Sample({ [k] = f }) end,
  rows = function(k) local q = "parts." .. k .. "."; return { { "toggle", q .. "show", "Show it" }, { "slider", q .. "w", "Width", 30, 500, 2 }, { "slider", q .. "h", "Height", 2, 320, 1 }, { "slider", q .. "font", "Letters", 8, 24, 1 } } end }
for _, k in ipairs(R.LIST) do if R.Suits(k, (select(2, UnitClass("player")))) then editor.kinds[#editor.kinds + 1] = { k, ({ power = "Power", gcd = "Global", five = "Five sec", swing = "Swing", cast = "Cast" })[k] or R.NAMES[k] } end end
A:Setup({ editor = editor, name = "Running on Empty", slug = "runningonempty", rev = 2, version = "0.2.0", rivals = { "EllesmereUIResourceBars" }, slash = { "empty", "runningonempty" }, defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 176,
  start = function()
    class = REAL.class()
    for i, key in ipairs(R.LIST) do
      local f = R.New(UIParent, key)
      f:SetFrameStrata("LOW"); f:Hide()
      parts[key] = f
      local at = looks[1].values.pos[key]
      A:Piece(key, f, R.NAMES[key], at[1], at[2], { size = "size", on = function() return used(key) end })
    end
  end })
A.parts, A.live = parts, live
