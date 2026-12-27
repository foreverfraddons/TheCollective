-- Your own bars: arrangements, and when each part shows and moves. Health, power and casts are in your frame already, so those three start switched off here.
local _, A = ...
local U, R = A.UI, A.R
local Y = {}
A.Y = Y
local REAL = R.REAL
local parts, live = {}, {}
local class, fight = "WARRIOR", false
local SHAPES = { { "bar", "Straight" }, { "arc", "Arc" } }
local TEXTS = { { "none", "No number" }, { "percent", "Percent" }, { "number", "Amount" } }

local function part(w, h, font, text) return { show = true, w = w, h = h, font = font, shape = "bar", text = text or "none" } end
local defaults = {
  on = true, look = "stack", when = "fight", rest = 0, size = 1, low = "ff5c4d", ready = "ffd75e", pointColour = "f0c060", marks = true, cost = true, queued = "f0c060", lag = true,
  limits = { health = 35, mana = 30, rage = 60, energy = 80, ammo = 200, shards = 2, totem = 10 },
  parts = { health = part(240, 12, 11, "percent"), power = part(240, 16, 12, "number"), mana = part(240, 8, 10), points = part(240, 12, 11), cast = part(240, 18, 12), gcd = part(240, 3, 9),
    swing = part(240, 6, 9), five = part(240, 4, 9), totems = part(240, 18, 11) },
}
for _, k in ipairs({ "health", "power", "cast" }) do defaults.parts[k].show = false end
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
  look("arcs", "In the curves", "The small ones bend along inside your curves.", {
    health = { -130, -20, 64, 256, "arc", 13, "percent" }, power = { 130, -20, 64, 256, "arc", 13, "percent" }, mana = { -108, -20, 58, 220, "arc", 10 }, five = { -92, -20, 52, 190, "arc", 9 },
    gcd = { 92, -20, 52, 190, "arc", 9 }, swing = { 108, -20, 58, 220, "arc", 9 }, points = { 0, -168, 170, 12 }, cast = { 0, -192, 200, 18, "bar", 12 }, totems = { 0, -218, 200, 18 } }),
  look("rail", "Rail", "One slim line: health to the left, power to the right, what you count in the middle.", {
    health = { -128, -190, 190, 7, "bar", 11, "none" }, power = { 128, -190, 190, 7, "bar", 11, "none" }, points = { 0, -190, 60, 16, "bar", 11 }, mana = { 128, -198, 190, 4 }, five = { 128, -204, 190, 3 },
    gcd = { 0, -202, 60, 3 }, swing = { -128, -198, 190, 4 }, cast = { 0, -218, 220, 14, "bar", 11 }, totems = { 0, -238, 220, 16, "bar", 10 } }),
}

-- ---------------------------------------------------------------- what is used, and what shows now
-- the old addon still running, or another one that does this job: these bars rest
function Y.Rests() local old = A.hub.addons.runningonempty; if old and old.Live and old:Live() then return "Running on Empty" end if not A.db.anyway and C_AddOns.IsAddOnLoaded("EllesmereUIResourceBars") then return "EllesmereUI" end end
local function used(key) return A.db.res.on and A.db.res.parts[key].show and R.Suits(key, class) and not Y.Rests() end
-- one cast bar of your own on the screen
local function ownBar() A.OwnBar(); for _, fn in pairs(A.hub.castSwap or {}) do A.Try(fn) end end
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
        local rest = A.db.res.when == "fight" and not fight and not A.arranging and key ~= "cast"
        f:SetAlpha(rest and A.db.res.rest / 100 or 1)
      end
    end
  end
end

local function power()
  if parts.power and used("power") then
    REAL.power(parts.power.bar, parts.power.bar.text, A.db.res.parts.power.text, { [0] = A.db.res.limits.mana, [1] = A.db.res.limits.rage, [3] = A.db.res.limits.energy })
  end
  if used("mana") and REAL.inForm() then REAL.mana(parts.mana.bar, parts.mana.bar.text, A.db.res.parts.mana.text) end
end
local function health() if used("health") then REAL.health(parts.health.bar, parts.health.bar.text, A.db.res.parts.health.text, A.db.res.limits.health) end end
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
  if A.db.res.lag and not channel and A.Plain(s) and A.Plain(e) and e > s then
    local _, _, _, world = GetNetStats()
    local part2 = A.Clamp((world or 0) / (e - s), 0, 0.5)
    if part2 > 0 then local q = A.db.res.parts.cast; if f.way == "up" or f.way == "down" then f.lag:SetHeight(math.max(1, q.h * A.db.res.size * part2)) else f.lag:SetWidth(math.max(1, q.w * A.db.res.size * part2)) end lagged = true end
  end
  f.lag:SetShown(lagged or false)
  live.cast = d or true
  castClock = A:Stop(castClock)
  if d then castClock = A:Every(0.1, function() f.bar.text:SetFormattedText("%.1f", d:GetRemainingDuration()) end); f.bar.text:SetFormattedText("%.1f", d:GetRemainingDuration()) end
  if A.db.res.cost and used("power") and not channel and A.Plain(UnitPowerType("player")) == 0 then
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
  parts.swing.bar:Tint(waiting and A.db.res.queued or "e8e2d6")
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
  st:SetShown(hand == 2 and A.db.res.parts.swing.shape ~= "arc")
  if hand == 2 then local q, z, way = A.db.res.parts.swing, A.db.res.size, parts.swing.way; local x = math.max(0, 1 - 0.5 / d); R.Line(st, parts.swing.bar, way == "up" or way == "down", (way == "left" or way == "down") and 1 - x or x, q.w * z, q.h * z, 2) end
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
        b:SetMinMaxValues(0, t[2]); b:SetValue(left); b.text:SetText(U.Time(left)); b:Tint(left <= A.db.res.limits.totem and A.db.res.low or b.base)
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
function Y.Refresh()
  if not parts.health then return end
  for _, key in ipairs(R.LIST) do R.Dress(parts[key], A.db.res.size) end
  parts.five.bar:SetMinMaxValues(0, 5); parts.five.bar:Tint("4f8fe8"); parts.gcd.bar:Tint("text")
  R.Marks(parts.power, { price = A.Prices, maxPower = function() return UnitPowerMax("player", (UnitPowerType("player"))) end })
  if A.arranging then
    for _, key in ipairs(R.LIST) do local b = parts[key].bar; if b then b:SetMinMaxValues(0, 1); b:SetValue(0.7) end end
    for i, b in ipairs(parts.totems.t) do b:SetMinMaxValues(0, 1); b:SetValue(1 - i * 0.2); b.text:SetText(tostring(60 - i * 12)); b:Show() end
    parts.cast.name:SetText("Your spell"); parts.cast.bar.text:SetText("1.4")
  else health(); power(); count(); swingColour(); gcd(); totems() end
  show()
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
function Y.On() fight = InCombatLockdown(); A.Try(Y.Take) end
function Y.Off()
  if not parts.health then return end
  endCast()
  clock, gcdClock, totemClock = A:Stop(clock), A:Stop(gcdClock), A:Stop(totemClock)
  wipe(live)
  for _, f in pairs(parts) do f:Hide() end
end

A:On("PLAYER_REGEN_DISABLED", function() fight = true; show() end)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; show() end)
A:OnUnit("UNIT_HEALTH", "player", health)
A:OnUnit("UNIT_MAXHEALTH", "player", health)
A:OnUnit("UNIT_POWER_FREQUENT", "player", function() power(); count() end)
A:OnUnit("UNIT_MAXPOWER", "player", function() power() end)
A:OnUnit("UNIT_DISPLAYPOWER", "player", function() Y.Refresh() end)
A:On("PLAYER_TARGET_CHANGED", function() count() end)
A:On("BAG_UPDATE_DELAYED", function() count() end)
A:On("PLAYER_ENTERING_WORLD", function() Y.Refresh() end)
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
  if f.health then local h = f.health; h.bar:SetValue(0.72); h.bar:SetStatusBarColor(U.Hex("4fb85a")); h.bar.text:SetText(A.db.res.parts.health.text == "percent" and "72%" or A.db.res.parts.health.text == "number" and "1730" or "") end
  if f.power then local pw = f.power; pw.bar:SetValue(0.55); pw.bar:SetStatusBarColor(U.Hex(R.POWER[class == "ROGUE" and 3 or class == "WARRIOR" and 1 or 0])); pw.bar.text:SetText(A.db.res.parts.power.text == "percent" and "55%" or A.db.res.parts.power.text == "number" and "1512" or "") pw.cost:SetShown(A.db.res.cost); pw.cost:SetMinMaxValues(0, 1); pw.cost:SetValue(0.12) end
  if f.points then if class == "WARLOCK" then R.Count(f.points, "shards", 4) elseif class == "HUNTER" then R.Count(f.points, "ammo", 640) else R.Count(f.points, "points", 3, 5) end end
  if f.cast then f.cast.bar:SetValue(0.6); f.cast.name:SetText("Your spell"); f.cast.bar.text:SetText("1.1"); f.cast.icon:SetTexture(136048); f.cast.lag:SetShown(A.db.res.lag) end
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
      local p, piece = A.db.res.parts[key], A.pieces[key]
      at[key] = A.db.pos[key] or { piece and piece.x or 0, piece and piece.y or 0 }
      if p.show and R.Suits(key, class) and key ~= "mana" then lo, hi = math.min(lo, at[key][2] - p.h / 2), math.max(hi, at[key][2] + p.h / 2) end
    end
    local k = math.min(0.9, ((box:GetHeight() or 176) - 14) / (hi - lo + 10))
    man:ClearAllPoints(); man:SetPoint("CENTER", head, 0, (24 - (hi + lo) / 2) * k); man:SetSize(34 * k, 34 * k); body:SetSize(44 * k, 66 * k)
    for _, key in ipairs(R.LIST) do
      local x, p = f[key], A.db.res.parts[key]
      R.Dress(x, k)
      x:ClearAllPoints()
      x:SetPoint("CENTER", head, "CENTER", at[key][1] * k, (at[key][2] - (hi + lo) / 2) * k)
      x:SetShown(p.show and R.Suits(key, class) and key ~= "mana")
      if x.bar then x.bar:SetMinMaxValues(0, 1) end
    end
    A.Sample(f)
  end
end

-- ---------------------------------------------------------------- for the settings and the editor
Y.warnings = { { "head", "Your own bars change colour" }, { "slider", "res.limits.health", "Health under", 0, 90, 5, function(v) return v .. "%" end }, { "slider", "res.limits.mana", "Mana under", 0, 90, 5, function(v) return v .. "%" end }, { "slider", "res.limits.ammo", "Ammo at", 0, 1000, 20 }, { "slider", "res.limits.shards", "Soul shards at", 0, 20, 1 }, { "slider", "res.limits.totem", "Totem's last seconds", 0, 30, 1, function(v) return v .. " s" end },
  { "colour", "res.low", "Colour for low" }, { "slider", "res.limits.rage", "Rage from", 5, 100, 5 }, { "slider", "res.limits.energy", "Energy from", 5, 100, 5 }, { "colour", "res.ready", "Colour for enough, and for five points" } }
Y.page = { name = "Your bars", noPreview = true, inEditor = true, covered = true, of = function(k) return R.NAMES[k] ~= nil end, { "custom", 184, function(row) local box = U.Panel(row, "foot", "line"); box:SetPoint("TOPLEFT", 12, -4); box:SetPoint("BOTTOMRIGHT", -12, 4); box:SetClipsChildren(true); box:SetHeight(176); return { Read = preview(box) } end },
  { "text", function() local r = Y.Rests(); return r == "Running on Empty" and "|cfff0c060These bars rest: the old addon Running on Empty is still switched on.|r Everything it did is in here now, so you can switch it off in the addon list." or "|cfff0c060These bars rest: " .. tostring(r) .. " does this job now.|r" end, show = function() return Y.Rests() ~= nil end },
  { "toggle", "res.on", "Bars close to your character" }, { line = { "choice", { function() return A.db.res.look end, function(v) Y.Look(v) end }, "Arrangement", function() local o = { { "stack", "Stack" }, { "rail", "Rail" } }; if Y.Nested() or A.db.res.look == "arcs" then table.insert(o, 2, { "arcs", "Inside the curves" }) end return o end }, "custom", 44, function(row) local r = { b = {} }; for n, l in ipairs(looks) do local b = U.Button(row, l.name, 110, function() Y.Look(l.id) end); b:SetPoint("LEFT", 14 + (n - 1) * 116, 0); U.Hint(b, l.name, l.about); r.b[n] = b end function r:Read() for n, b in ipairs(r.b) do b:Mark(A.db.res.look == looks[n].id); if looks[n].id == "arcs" then b:SetShown(Y.Nested() or A.db.res.look == "arcs"); b:ClearAllPoints(); b:SetPoint("LEFT", 14 + 2 * 116, 0) elseif n == 3 then b:ClearAllPoints(); b:SetPoint("LEFT", 14 + 116, 0) end end end return r end } }
for _, key in ipairs(R.LIST) do table.insert(Y.page, { "toggle", "res.parts." .. key .. ".show", R.NAMES[key], hint = (key == "health" or key == "power" or key == "cast") and "Your own frame shows this too." or nil, show = function() return R.Suits(key, class) end }) end
for _, o in ipairs({ { "head", "When and how" }, { "choice", "res.when", "Shows", { { "fight", "Only in a fight" }, { "always", "Always" } }, hint = "The cast bar always shows while you cast." },
  { "slider", "res.rest", "How much of it stays between fights", 0, 100, 5, function(v) return v .. "%" end, show = function() return A.db.res.when == "fight" end },
  { "slider", "res.size", "Size of everything", 0.6, 1.6, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end },
  { "toggle", "res.cost", "What your cast will use", hint = "Marks the piece of your mana that the spell you are casting takes." },
  { "toggle", "res.marks", "Marks at the price of your main attacks", hint = "Thin lines on the rage or energy bar.", adv = true },
  { "toggle", "res.lag", "Connection delay on the cast bar", adv = true },
  { "colour", "res.pointColour", "Combo points", adv = true }, { "colour", "res.queued", "Swing with an attack waiting", adv = true },
  }) do table.insert(Y.page, o) end
Y.kinds = {}
for _, k in ipairs(R.LIST) do if R.Suits(k, (select(2, UnitClass("player")))) then Y.kinds[#Y.kinds + 1] = { k, "Bars: " .. R.NAMES[k] } end end
Y.make = function(h, k) local f = R.New(h, k); f:SetPoint("CENTER"); return f end
Y.size = function(k) return A.db.res.parts[k].w, A.db.res.parts[k].h + 20 end
Y.draw = function(f, k) f.edStage = true; R.Dress(f, 1); if f.bar then f.bar:SetMinMaxValues(0, 1) end A.Sample({ [k] = f }) end
-- the settings of one bar that are not its size or place
local EXTRA = { health = { "res.limits.health", "res.low" }, power = { "res.limits.mana", "res.limits.rage", "res.limits.energy", "res.low", "res.ready", "res.cost", "res.marks" }, points = { "res.pointColour", "res.ready", "res.limits.ammo", "res.limits.shards", "res.low" }, cast = { "res.lag" }, swing = { "res.queued" }, totems = { "res.limits.totem", "res.low" } }
Y.part = function(k)          -- (whichever part of a bar you click: everything of that bar)
  local o, by = Y.rows(k), {}
  for _, l in ipairs({ Y.warnings, Y.page }) do for _, x in ipairs(l) do if type(x[2]) == "string" then by[x[2]] = x end end end
  for _, p in ipairs(EXTRA[k] or {}) do if by[p] then o[#o + 1] = by[p] end end
  if k ~= "cast" then for _, p in ipairs({ "res.when", "res.rest" }) do o[#o + 1] = by[p] end end
  return o
end
Y.rows = function(k) local q = "res.parts." .. k .. "."; local o = { { "toggle", q .. "show", "Show it" }, { "slider", q .. "w", "Width", 30, 500, 2 }, { "slider", q .. "h", "Height", 2, 320, 1 }, { "slider", q .. "font", "Letters", 8, 24, 1 } }
  if k == "health" or k == "power" or k == "mana" then o[#o + 1] = { "choice", q .. "text", "Number", TEXTS } end if k ~= "points" and k ~= "cast" and k ~= "totems" then o[#o + 1] = { "choice", q .. "shape", "Shape", SHAPES } end return o end
Y.defaults, Y.looks = defaults, looks
-- one of the arrangements: place, size and shape of every bar. pos: other places than its own (CollectiveUI's layouts)
function Y.Look(id, pos)
  local l; for _, x in ipairs(looks) do if x.id == id then l = x end end
  if not l then return false end
  for path, v in pairs(l.values) do if path ~= "pos" then A:Set("res." .. path, v) end end
  for k, at in pairs(l.values.pos) do local p = pos and pos[k] or at; A.db.pos[k] = { p[1], p[2] }; A.db.ties[k] = nil end
  A.db.res.look = id; A:PlaceAll(); A:Changed("res.look"); return true
end
-- (a look of the frames says where the frames stand; the bars stay where you have them)
-- With curves as your frame the small bars bend along inside them; with another look they are a block again.
local INSIDE = { arcs = { mana = { -90, -20 }, five = { -74, -20 }, gcd = { 74, -20 }, swing = { 90, -20 }, points = { 0, -238 }, cast = { 0, -258 }, totems = { 0, -282 } } }
for _, k in ipairs({ "close", "crown" }) do INSIDE[k] = { points = { 0, -232 }, cast = { 0, -252 }, totems = { 0, -276 } } end
function Y.Nested() return A.F.CURVES[A.db.style] == true end
local use = A.UseLook
function A:UseLook(id)
  local pos, ties, was, d = A.Copy(A.db.pos), A.Copy(A.db.ties), Y.Nested(), A.db.res
  if not use(A, id) then return false end
  d = A.db.res
  local built, now = A:Look(id) ~= nil, Y.Nested()          -- (one you saved yourself brings its own places)
  if built then for _, k in ipairs(R.LIST) do A.db.pos[k], A.db.ties[k] = pos[k], ties[k] end end
  if now and not was then          -- (how you had the bars is kept for when you leave the curves)
    local keep = { look = d.look, parts = A.Copy(d.parts), pos = {}, ties = {} }; for _, k in ipairs(R.LIST) do keep.pos[k], keep.ties[k] = pos[k], ties[k] end
    local mine, tied = A.Copy(A.db.pos), A.Copy(A.db.ties); Y.Look("arcs", INSIDE[A.db.style]); d.keep = keep
    if not built then A.db.pos, A.db.ties = mine, tied end
  elseif now and built then          -- (from one kind of curves to another: only the places)
    local own = INSIDE[A.db.style]; for _, l in ipairs(looks) do if l.id == "arcs" then for k, at in pairs(l.values.pos) do local p = own and own[k] or at; A.db.pos[k] = { p[1], p[2] }; A.db.ties[k] = nil end end end
  elseif was and not now then
    local keep = d.keep; d.keep = nil
    if type(keep) == "table" and type(keep.parts) == "table" then
      for k, p in pairs(keep.parts) do if d.parts[k] then p.show = d.parts[k].show; d.parts[k] = p end end d.look = keep.look
      if built then for _, k in ipairs(R.LIST) do A.db.pos[k], A.db.ties[k] = keep.pos and keep.pos[k], keep.ties and keep.ties[k] end end
      Y.Check(A.db)
    elseif d.look == "arcs" then local mine, tied = A.Copy(A.db.pos), A.Copy(A.db.ties); Y.Look("stack"); if not built then A.db.pos, A.db.ties = mine, tied end end
  end
  A.db.look = id; A:PlaceAll(); A:Changed("look"); return true
end
function Y.Check(db)
  local d = db.res
  for k, p in pairs(defaults.parts) do local c = d.parts[k]; for n, v in pairs(p) do if type(c[n]) ~= type(v) then c[n] = v end end c.w, c.h, c.font = A.Clamp(c.w, 30, 500), A.Clamp(c.h, 2, 320), A.Clamp(c.font, 8, 24); if c.shape ~= "arc" then c.shape = "bar" end end
  d.size = A.Clamp(d.size, 0.6, 1.6)
  local keep = d.keep
  if keep ~= nil then
    local ok = type(keep) == "table" and type(keep.look) == "string" and type(keep.parts) == "table" and type(keep.pos) == "table" and type(keep.ties) == "table"
    if ok then for k in pairs(keep.parts) do if not defaults.parts[k] or type(keep.parts[k]) ~= "table" then ok = false end end for _, at in pairs(keep.pos) do if type(at) ~= "table" or type(at[1]) ~= "number" or type(at[2]) ~= "number" then ok = false end end for _, t in pairs(keep.ties) do if type(t) ~= "table" or type(t.to) ~= "string" or type(t.x) ~= "number" or type(t.y) ~= "number" then ok = false end end end
    if not ok then d.keep = nil end
  end
end
-- what you had set in Running on Empty comes along, once
local function take()
  local old, a = rawget(_G, "RunningOnEmptyDB"), A.hub.addons.runningonempty
  if type(old) ~= "table" or type(old.profiles) ~= "table" then return end
  local name = type(old.chars) == "table" and old.chars[A.char] or "Default"
  local p = old.profiles[name]
  if type(p) ~= "table" then return end
  local function off(first) if a and a.Set and a.db and a.db.on ~= false then a:Set("on", false); if first then A:Print("Running on Empty is a part of Eye Contact now. Your settings came along (/eye, Your bars), and the old addon is switched off: you can remove it once each of your characters has logged in.") end end end
  if A.db.res.from then off(A.db.res.from ~= name) return end          -- (this profile has its bars already, maybe from another character)
  A.db.res.from = name
  if p.on == false and not (a and a.db and a.db.on ~= false) then A.db.res.on = false end
  for k, v in pairs(defaults) do if type(p[k]) == type(v) and k ~= "on" and k ~= "look" then A.db.res[k] = A.Copy(p[k]) end end
  if A.db.s.player.on then for _, k in ipairs({ "health", "power", "cast" }) do if type(A.db.res.parts[k]) == "table" then A.db.res.parts[k].show = false end end end          -- (your frame shows those three)
  for k, def in pairs(defaults.parts) do if type(A.db.res.parts[k]) ~= "table" then A.db.res.parts[k] = A.Copy(def) end end
  Y.Check(A.db)
  for _, k in ipairs(R.LIST) do local at = type(p.pos) == "table" and p.pos[k]; if type(at) == "table" and tonumber(at[1]) and tonumber(at[2]) then A.db.pos[k] = { at[1], at[2] } end
    local t = type(p.ties) == "table" and p.ties[k]; if type(t) == "table" and type(t.to) == "string" then A.db.ties[k] = { to = t.to:gsub("^runningonempty:", "eyecontact:"), x = tonumber(t.x) or 0, y = tonumber(t.y) or 0 } end end
  off(true); A:PlaceAll()
end
Y.Take = take
function Y.Start()
  class = REAL.class()
  for _, key in ipairs(R.LIST) do
    local f = R.New(UIParent, key); f:SetFrameStrata("LOW"); f:Hide(); parts[key] = f
    local at = looks[1].values.pos[key]
    A:Piece(key, f, R.NAMES[key], at[1], at[2], { size = "res.size", on = function() return used(key) end })
  end
end
A.parts, A.live = parts, live
