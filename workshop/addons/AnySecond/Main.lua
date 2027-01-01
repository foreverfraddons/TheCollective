-- Any Second: the rows, the runway and the wings, ready flashes, setups, and the look back after a fight.
local _, A = ...
local U, T = A.UI, A.T
local P = A.Plain
local K = A.K
local groups, state, fight, job = {}, {}, false, nil
A.state = state
local READY = { { "flash", "Flash" }, { "edge", "Lit edge" }, { "lift", "Lift" }, { "none", "Nothing" } }
local SOUNDS = { { "none", "No sound" }, { "tick", "Tick" }, { "bell", "Bell" }, { "chime", "Chime" } }
local KIT = { tick = "IG_MAINMENU_OPTION_CHECKBOX_ON", bell = "ALARM_CLOCK_WARNING_3", chime = "UI_EPICLOOT_TOAST" }
local NAMES = { { "main", "Main" }, { "util", "Utility" }, { "buffs", "Buffs" }, { "extra", "Trinkets and potions" }, { "bars", "Bars with names" } }
local function group(size, per, kind) return { size = size, per = per, kind = kind or "icons", hide = false, w = 200 } end
local function setup() return { main = {}, util = {}, buffs = {}, extra = { { t = "slot", id = 13 }, { t = "slot", id = 14 } }, bars = {} } end
local defaults = {
  style = "rows", click = false, when = "always", rest = 45, ready = "flash", readyColour = "ffd75e", sound = "none", calm = false, short = 3, numbers = true, grey = true, poor = true, poorColour = "ff4a4a", count = true, gapLess = true, back = true, span = 15,
  k = A.K.DEFAULTS,
  g = { key = group(40, 8), main = group(40, 10), util = group(30, 12), buffs = group(30, 12), extra = group(30, 6), bars = group(20, 1, "bars") },
  setups = { ["First"] = setup() }, sounds = {}, setup = "First", filled = false, now = "main", runW = 420, wingW = 170,
}
local function values(style, t)
  local v = { style = style, pos = t.pos }
  for k, g in pairs(t.g or {}) do v["g." .. k .. ".size"], v["g." .. k .. ".per"], v["g." .. k .. ".kind"], v["g." .. k .. ".hide"] = g[1], g[2], g[3] or "icons", g[4] or false end
  return v
end
local rowsG = { main = { 40, 10 }, util = { 30, 12 }, buffs = { 30, 12 }, extra = { 30, 6 }, bars = { 20, 1, "bars" } }
local looks = {
  { id = "rows", name = "Rows", about = "Every spell has its own fixed place.", values = values("rows", { g = rowsG, pos = { main = { 0, -330 }, util = { 0, -368 }, buffs = { 0, -132 }, extra = { 250, -330 }, bars = { 330, -200 } } }) },
  { id = "runway", name = "Runway", about = "One line. What comes back slides towards Ready.", values = values("runway", { g = rowsG, pos = { runway = { 0, -330 }, buffs = { 0, -132 }, extra = { 300, -330 }, bars = { 330, -200 } } }) },
  { id = "wings", name = "Wings", about = "Nothing on the screen until something counts. Left comes back, right runs out.", values = values("wings", { g = rowsG, pos = { left = { -260, -60 }, right = { 260, -60 }, extra = { 250, -330 }, bars = { 330, -200 } } }) },
}
-- a setup for each class that shares this profile
local function mineOnly()
  local d, _, class = A.db, UnitClass("player")
  d.of = type(d.of) == "table" and d.of or {}
  local s = d.setups[d.setup]
  if s and s.class == nil then s.class = class end
  if s and s.class ~= class then
    local n = d.of[class]
    if not (n and d.setups[n]) then n = class:sub(1, 1) .. class:sub(2):lower(); if d.setups[n] and d.setups[n].class ~= class then n = n .. " 2" end d.setups[n] = d.setups[n] or setup(); d.setups[n].class = class end
    d.setup = n
  end
  d.of[class] = d.setup
end
local function set() local d = A.db; if not d.setups[d.setup] then d.setup = next(d.setups) or "First"; d.setups[d.setup] = d.setups[d.setup] or setup() end return d.setups[d.setup] end
A.Set_ = set
local function check(db)
  if type(db.setups) ~= "table" or not next(db.setups) then db.setups = { First = setup() } end
  for n, s in pairs(db.setups) do
    if type(n) ~= "string" or type(s) ~= "table" then db.setups[n] = nil else
      for _, g in ipairs(NAMES) do
        local o = {}
        for _, e in ipairs(type(s[g[1]]) == "table" and s[g[1]] or {}) do if type(e) == "table" and (e.t == "spell" or e.t == "buff" or e.t == "item" or e.t == "slot") and type(e.id) == "number" then o[#o + 1] = { t = e.t, id = e.id, any = e.any == true or nil } end end
        s[g[1]] = o
      end
    end
  end
end

-- ---------------------------------------------------------------- one icon (or one bar with a name)
local function newIcon(parent)
  local f = CreateFrame("Frame", nil, parent)
  f.pic = U.Icon(f, 30); f.pic:SetPoint("TOPLEFT"); f.edge = U.Edge(f, "foot", 1)
  f.cd = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate"); f.cd:SetAllPoints(f.pic); f.cd:SetDrawEdge(false); f.cd:SetDrawBling(false); f.cd:SetSwipeColor(0, 0, 0, 0.72); U.Sweep(f.cd)
  f.halo = f:CreateTexture(nil, "OVERLAY"); f.halo:SetTexture(U.M .. "halo"); f.halo:SetBlendMode("ADD"); f.halo:Hide()
  f.top = CreateFrame("Frame", nil, f); f.top:SetAllPoints(); f.top:SetFrameLevel(f.cd:GetFrameLevel() + 2)
  f.n = U.WorldText(f.top, 11, "text", true); f.n:SetPoint("BOTTOMRIGHT", f.pic, 1, 0)
  f.guess = U.WorldText(f.top, 11, "soft", true); f.guess:SetPoint("TOPLEFT", f.pic, 1, 0)
  local g = f.halo:CreateAnimationGroup(); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0); a:SetDuration(0.9); a:SetStartDelay(0.5); g:SetScript("OnFinished", function() f.halo:Hide() end); f.flash = g
  g = f:CreateAnimationGroup(); a = g:CreateAnimation("Translation"); a:SetOffset(0, 9); a:SetDuration(0.15); a:SetOrder(1); a = g:CreateAnimation("Translation"); a:SetOffset(0, -9); a:SetDuration(0.3); a:SetOrder(2); f.lift = g
  f.bar = U.Bar(f, "accent", 0.6); f.bar:Hide()
  f.name = U.WorldText(f.bar, 12, "text", true); f.name:SetPoint("LEFT", 5, 0); f.name:SetPoint("RIGHT", -5, 0); f.name:SetWordWrap(false)
  A:Part(f, "bar", "Time bar", f.bar, { noMove = true, noSize = true, bar = true }); A:Part(f, "n", "How many you carry", f.n, { text = true }); A:Part(f, "guess", "Sign for a guess", f.guess, { text = true }); A:Part(f, "halo", "Ready glow", f.halo); A:Part(f, "name", "Name", f.name, { text = true })
  return f
end
local function shapeIcon(f, size, bar, w)
  f:SetSize(bar and size + 3 + w or size, size); f.pic:SetSize(size, size)
  f.halo:ClearAllPoints(); f.halo:SetPoint("TOPLEFT", f.pic, -size * 0.24, size * 0.24); f.halo:SetPoint("BOTTOMRIGHT", f.pic, size * 0.24, -size * 0.24)
  f.bar:SetShown(bar and true or false)
  if bar then f.bar:ClearAllPoints(); f.bar:SetPoint("LEFT", size + 3, 0); f.bar:SetSize(w, size) end
  f.n:SetFont(U.BOLD, math.max(8, size * 0.32), "OUTLINE")
  A:Fit(f, bar and "bar" or "icon", size / 40)
end
-- not enough energy, rage or mana for it: red, like a button on a bar. The game says so itself (and may only let us show it, not read it)
-- would it go off now, as far as the game lets us know
local function can(e) if not e or e.t ~= "spell" and e.t ~= "run" then return true end local ok, yes = pcall(C_Spell.IsSpellUsable, e.id); if K.IsFeint(e) then local c = K.Chased(); if A.Secret(c) or c < 85 then return false end end return T.Enough(e.id) ~= false and (not ok or P(yes) ~= false) end
local function poor(f)
  local e, r, g, b = f.e, 1, 1, 1
  if e and (e.t == "spell" or e.t == "run") and A.db.poor then
    local have, _, ink = T.Enough(e.id, A.db.poorColour)
    if have == false then r, g, b = U.Hex(A.db.poorColour) elseif ink then r, g, b = ink:GetRGB() end
  end
  if f.litFor then          -- (the light goes out while it can't be cast. A lit edge comes back, a flash that was cut off doesn't)
    if A.db.ready == "edge" and not A.db.calm then f.halo:SetShown(can(e)) elseif not can(e) then f.flash:Stop(); f.halo:Hide(); f.litFor = nil end
  end
  f.pic:SetVertexColor(r, g, b, f.dim or 1)          -- (a colour without its strength would undo a dimmed picture)
end
local function show(f, e, s)
  local d = A.db
  f.e = e
  local name, pic = T.Info(e)
  if f.k ~= T.Key(e) or f.shownPic ~= pic then f.k, f.shownPic = T.Key(e), pic; f.pic:SetTexture(pic); f.name:SetText(name) end
  local on = s and s.on
  if on or f.litFor and f.litFor ~= f.k or d.ready ~= "edge" and not f.flash:IsPlaying() then f.flash:Stop(); f.halo:Hide(); f.litFor = nil end
  f.pic:SetDesaturated(d.grey and on and e.t ~= "buff" or e.t == "buff" and not on)
  f.dim = e.t == "buff" and not on and 0.35 or 1; f.pic:SetAlpha(f.dim)
  poor(f)
  f.cd:SetHideCountdownNumbers(not d.numbers or f.bar:IsShown())
  f.guess:SetText(on and s.guess and "~" or "")
  if on and s.obj then f.cd:SetCooldownFromDurationObject(s.obj) elseif on and s.s and s.d then f.cd:SetCooldown(s.s, s.d) else f.cd:Clear() end
  f.cd:SetReverse(e.t == "buff")
  if f.bar:IsShown() then
    f.bar:Tint(e.t == "buff" and "5c9ee0" or "accent")
    if on and s.obj then f.bar:SetTimerDuration(s.obj, nil, Enum.StatusBarTimerDirection.RemainingTime); f.plain = nil
    elseif on and s.s and s.d then f.bar:SetMinMaxValues(0, s.d); f.bar:SetValue(math.max(0, s.s + s.d - GetTime())); f.plain = s
    else f.bar:SetMinMaxValues(0, 1); f.bar:SetValue(e.t == "buff" and 0 or 1); f.plain = nil end
  end
  local n = d.count and e.t == "item" and C_Item.GetItemCount(e.id) or 0
  f.n:SetText(n > 1 and n or "")
end
local function flash(f)
  local how = A.db.ready
  if how == "none" or not f:IsShown() then return end
  f.halo:SetVertexColor(U.Hex(A.db.readyColour))
  if how == "lift" and not A.db.calm then f.lift:Play() return end
  f.halo:SetAlpha(1); f.halo:Show(); f.litFor = f.k
  if how == "flash" or A.db.calm then f.flash:Play() end          -- (a lit edge stays until the next use)
end

-- ---------------------------------------------------------------- the holders
local function holder(k, label, x, y) local f = CreateFrame("Frame", nil, UIParent); f:SetFrameStrata("LOW"); f:SetSize(120, 30); f.icons = {}; f.k = k; groups[k] = f; A:Piece(k, f, label, x, y, { size = defaults.g[k] and "g." .. k .. ".size" or nil, on = function() return f.used end, placed = function() A.C.Write() end }); return f end
local extra = {}          -- (what lies on the one key and on none of the rows)
local function entries(k) return set()[k] or {} end
local function drawn(k) if k == "key" then return K.Own() and extra or {} end if k == "main" and #extra > 0 and not K.Own() then local o = {}; for _, e in ipairs(entries(k)) do o[#o + 1] = e end for _, e in ipairs(extra) do o[#o + 1] = e end return o end return entries(k) end
local function used(k)
  local style = A.C.Style()
  if k == "key" then return A.C.Fixed(groups.key) ~= nil or #extra > 0 and K.Own() and not (InCombatLockdown() and groups.main.armed ~= nil and style == "rows") end          -- (icons that can be clicked stay through the fight, and nothing shows twice)
  if style == "runway" then return k == "runway" or k == "buffs" or k == "extra" or k == "bars" end
  if style == "wings" then return k == "left" or k == "right" or k == "extra" or k == "bars" end
  return k ~= "runway" and k ~= "left" and k ~= "right"
end
local function rows(k)
  local f, g = groups[k], A.db.g[k]; local fixed, now = A.C.Fixed(f), {}; if fixed then g = fixed.g end          -- (icons you can click keep their places for the whole fight, also when they are ready or used up)
  local n, bar = 0, g.kind == "bars"
  local gap = 3
  local per = bar and 1 or math.max(1, g.per)
  for _, e in ipairs(fixed and fixed.list or drawn(k)) do
    if fixed or T.Have(e) or A.arranging then
      local s = state[T.Key(e)]
      if fixed or A.db.click and k ~= "buffs" or not (g.hide and not (s and s.on) and not A.arranging and f.lit ~= T.Key(e) and not K.Role(e)) then
        n = n + 1; now[n] = e
        local x = f.icons[n] or newIcon(f); f.icons[n] = x
        shapeIcon(x, g.size, bar, g.w); show(x, e, s); x:Show()
      end
    end
  end
  for i = n + 1, #f.icons do f.icons[i]:Hide(); f.icons[i].k = nil end
  local w1 = bar and g.size + 3 + g.w or g.size
  local cols = math.min(math.max(n, 1), per)
  local lines = math.max(1, math.ceil(n / per))
  f:SetSize(cols * (w1 + gap) - gap, lines * (g.size + gap) - gap)
  for i = 1, n do
    local row = math.floor((i - 1) / per)
    local inRow = math.min(n - row * per, per)
    local x = ((i - 1) % per - (inRow - 1) / 2) * (w1 + gap)
    f.icons[i]:ClearAllPoints(); f.icons[i]:SetPoint("TOP", f, "TOP", x, -row * (g.size + gap))
  end
  f.used = n > 0 and used(k); f.n = n
  if not InCombatLockdown() then f.fixed = now end
end
local function wing(k)
  local f, n = groups[k], 0
  local d = A.db
  local from = k == "left" and { "main", "util" } or { "buffs" }
  for _, g in ipairs(from) do for _, e in ipairs(entries(g)) do
    local s = state[T.Key(e)]
    if s and s.on and T.Have(e) and n < 14 or A.arranging and n < 4 then
      n = n + 1
      local x = f.icons[n] or newIcon(f); f.icons[n] = x
      shapeIcon(x, 22, true, d.wingW); show(x, e, s); x:ClearAllPoints(); x:SetPoint("BOTTOM", f, "BOTTOM", 0, (n - 1) * 25); x:Show()
    end
  end end
  for i = n + 1, #f.icons do f.icons[i]:Hide(); f.icons[i].k = nil end
  f:SetSize(d.wingW + 25, 120); f.used = used(k)
end
local function runway()
  local f, d = groups.runway, A.db
  if not f.line then
    f.line = U.Flat(f, "foot", 0.7); f.line:SetPoint("LEFT"); f.line:SetPoint("RIGHT"); f.line:SetHeight(6)
    f.goal = U.Flat(f, "good", 0.9, "ARTWORK"); f.goal:SetSize(3, 34); f.goal:SetPoint("RIGHT")
    f.word = U.WorldText(f, 11, "good", true); f.word:SetPoint("BOTTOM", f.goal, "TOP", 0, 2); f.word:SetText("Ready")
    f.later = U.WorldText(f, 11, "soft"); f.later:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 2); f.later:SetText("Later")
  end
  local size = d.g.main.size * 0.8
  f:SetSize(d.runW, size)
  local n, later, now = 0, 0, GetTime()
  for _, g in ipairs({ "main", "util" }) do for _, e in ipairs(entries(g)) do
    local s = state[T.Key(e)]
    if s and s.on and T.Have(e) then
      n = n + 1
      local x = f.icons[n] or newIcon(f); f.icons[n] = x
      shapeIcon(x, size); show(x, e, s); x:Show()
      x.at = s; x:ClearAllPoints()
      local left = s.s and s.d and s.s + s.d - now
      if left and left > d.span or not left then x.later = true; x:SetPoint("CENTER", f, "LEFT", later * (size + 3), -size - 4); later = later + 1; if x.cd then x.cd:SetHideCountdownNumbers(not d.numbers) end
      else x.later = nil; x.cd:SetHideCountdownNumbers(true); x:SetPoint("CENTER", f, "LEFT", d.runW * (1 - math.max(left, 0) / d.span), 0) end
    end
  end end
  for i = n + 1, #f.icons do f.icons[i]:Hide(); f.icons[i].k = nil end
  f.used = used("runway"); f.moving = n > 0
end
local function slide()                                  -- (only the icons on the line, only their place)
  local f, d, now, crossed = groups.runway, A.db, GetTime(), false
  for _, x in ipairs(f.icons) do
    if x:IsShown() and x.at and x.at.s and x.at.d then
      local left = x.at.s + x.at.d - now
      if x.later then if left <= d.span then crossed = true end else x:SetPoint("CENTER", f, "LEFT", d.runW * (1 - math.max(left, 0) / d.span), 0) end
    end
  end
  if crossed then runway() end
end
local moving
local function visible()
  local d = A.db
  local a = 1
  if not fight and not A.arranging then a = d.when == "fight" and 0 or d.rest / 100 end
  for k, f in pairs(groups) do f:SetShown(A:Live() and used(k) and f.used ~= false and a > 0); f:SetAlpha(a) end
end
local function draw()
  if not InCombatLockdown() or #extra == 0 then extra = K.Extra() end
  for _, g in ipairs(NAMES) do if used(g[1]) then rows(g[1]) else groups[g[1]].used, groups[g[1]].fixed = false, nil end end
  if used("key") then rows("key") else groups.key.used, groups.key.fixed = false, nil end
  if used("left") then wing("left"); wing("right") end
  if used("runway") then runway(); if groups.runway.moving and not moving then moving = A:Every(0, slide) elseif not groups.runway.moving then moving = A:Stop(moving) end else moving = A:Stop(moving) end
  visible(); A.C.Write(); K.Paint()
end

-- ---------------------------------------------------------------- looking: at events, and five times a second while something counts
local spoke = 0
local owed = {}          -- (back, but not castable yet: it flashes when it is)
local function ready(e, s)
  if s.long and s.long < A.db.short then return end
  if K.On() and K.Role(e) then return end          -- (what lies on the key has lights of its own: this one would look like "kick now")
  if not can(e) then owed[T.Key(e)] = { e, s } return end
  owed[T.Key(e)] = nil
  for _, f in pairs(groups) do for _, x in ipairs(f.icons) do if x.k == T.Key(e) then flash(x) end end end
  if A.db.style == "wings" and e.t ~= "buff" then A.WingFlash(e) end
  if fight then
    local snd = A.db.sounds[T.Key(e)] or A.db.sound
    if snd ~= "none" and GetTime() - spoke > 0.4 then spoke = GetTime(); local id = SOUNDKIT and SOUNDKIT[KIT[snd]]; if id then PlaySound(id, "SFX") end end
  end
end
-- the look back: how long each spell on Main stood ready during the fight
local idle = {}
A.idle = idle
local function each(fn) local seen = {}; for _, g in ipairs(NAMES) do for _, e in ipairs(entries(g[1])) do local k = T.Key(e); if not seen[k] then seen[k] = true; fn(e, k, g[1]) end end end for _, e in ipairs(extra) do local k = T.Key(e); if e.t ~= "run" and not seen[k] then seen[k] = true; fn(e, k, "key") end end end
local again
local function look()
  if not A:Live() then return end
  local any, changed = false, false
  local now = GetTime()
  each(function(e, k, g)
    if not T.Have(e) then return end
    local s = state[k]
    if not s then s = {}; state[k] = s; changed = true end
    local was, start = s.on, s.s
    T.Read(e, s)
    if s.maybe and not s.on then any = true end
    if s.on then any = true; s.long = s.d or T.Base(e) end
    if (was and true or false) ~= (s.on and true or false) or s.on and start ~= s.s then
      changed = true
      if was and not s.on and e.t ~= "buff" then s.since = now; ready(e, s) end
      if s.on and not was and fight and g == "main" and e.t == "spell" then local i = idle[k]; if i and i.from then i.t = i.t + now - i.from; i.from = nil; i.uses = i.uses + 1 end end
      if was and not s.on and fight and idle[k] then idle[k].from = now end
    end
  end)
  if changed then draw() end
  for _, f in pairs(groups) do for _, x in ipairs(f.icons) do if x.plain and x:IsShown() then x.bar:SetValue(math.max(0, x.plain.s + x.plain.d - now)) end end end
  if any and not job then job = A:Every(0.2, look) elseif not any and job then job = A:Stop(job) end
end
A.Look_ = look
function A.WingFlash(e)
  local f = groups.left
  local x = f.pop or newIcon(f); f.pop = x
  shapeIcon(x, 34); show(x, e, nil); x:ClearAllPoints(); x:SetPoint("TOP", f, "BOTTOM", 0, -8); x:Show(); flash(x)
  x.stamp = GetTime(); local st = x.stamp
  C_Timer.After(1.4, function() if x.stamp == st then x:Hide() end end)
end
local function begin()
  wipe(idle)
  local now = GetTime()
  idle.start = now
  for _, e in ipairs(entries("main")) do if e.t == "spell" and T.Have(e) then local s = state[T.Key(e)]; idle[T.Key(e)] = { e = e, t = 0, uses = 0, from = not (s and s.on) and now or nil } end end
end
local function finish()
  local now = GetTime()
  local long = now - (idle.start or now)
  local o = {}
  for k, i in pairs(idle) do if type(i) == "table" then if i.from then i.t = i.t + now - i.from; i.from = nil end o[#o + 1] = { e = i.e, t = i.t, uses = i.uses, share = long > 0 and A.Clamp(i.t / long, 0, 1) or 0 } end end
  table.sort(o, function(a, b) return a.t > b.t end)
  if long >= 15 and #o > 0 then A.sv.global.last = { long = long, list = o, t = time() } end
end

function A.OnRefresh()
  local d = A.db
  for i, g in ipairs({ { "runway", "Runway", 0, -330 }, { "left", "Coming back", -260, -60 }, { "right", "Running out", 260, -60 } }) do if not groups[g[1]] then holder(g[1], g[2], g[3], g[4]) end end
  mineOnly(); local s = set()
  if not s.filled then local m, u = T.Suggest(); if #m + #u > 0 then s.filled = true; if #s.main == 0 and #s.util == 0 then s.main, s.util = m, u end end end
  K.Take()
  if not d.pos.key then          -- (beside Main, wherever that is, in a gap between your other rows)
    local m = d.pos.main or d.pos.runway or { 0, -330 }
    for _, y in ipairs({ -44, 44, -86, 86, -128 }) do local free = true; for k, q in pairs(d.pos) do if k ~= "main" and type(q) == "table" and math.abs((q[1] or 0) - m[1]) < 200 and math.abs((q[2] or 0) - m[2] - y) < 36 then free = false end end if free then d.pos.key = { m[1], m[2] + y } break end end
  end
  extra = K.Extra(); K.Write(); K.Clock(InCombatLockdown()); K.Tell()
  look(); draw(); A:PlaceAll(); A.C.Write()
end
table.insert(A.hub.listeners, function(what, who) if what == "READY" and who and who.cfg and who.cfg.slug == "secondnature" and A.ready and A:Live() then A:Changed("k") end end)
function A.OnArrange() draw() end
function A.OnOn() fight = InCombatLockdown() end
function A.OnOff() job, moving = A:Stop(job), A:Stop(moving); wipe(state); wipe(owed); K.Clock(false); K.Forget(); for _, f in pairs(groups) do f:Hide() end A.C.Write(); K.Write(); K.Tell() end
A:On("SPELL_UPDATE_COOLDOWN", look)
local soon
local function purse() if soon or not A:Live() then return end soon = true; C_Timer.After(0, function() soon = nil; if A:Live() then for _, f in pairs(groups) do for _, x in ipairs(f.icons) do if x:IsShown() then poor(x) end end if f.pop and f.pop:IsShown() then poor(f.pop) end end local there = {}; if next(owed) then each(function(_, k) there[k] = true end) end for k, o in pairs(owed) do if not there[k] or o[2].on or not T.Have(o[1]) then owed[k] = nil elseif can(o[1]) then ready(o[1], o[2]) end end end end) end
A:On("SPELL_UPDATE_USABLE", purse)
A:OnUnit("UNIT_POWER_UPDATE", "player", purse)
A:OnUnit("UNIT_THREAT_SITUATION_UPDATE", "player", purse)
A:On("PLAYER_TARGET_CHANGED", purse)
A:On("BAG_UPDATE_COOLDOWN", look)
A:On("PLAYER_EQUIPMENT_CHANGED", function() look(); draw() end)
A:On("BAG_UPDATE_DELAYED", function() draw() end)
A:On("SPELLS_CHANGED", function() if A.ready then look(); draw() end end)
A:OnUnit("UNIT_AURA", "player", function() if not InCombatLockdown() then look() end end)
A:OnUnit("UNIT_SPELLCAST_SENT", "player", function() T.last = GetTime() end)
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, _, id)
  T.last = GetTime()
  id = P(id)
  if not id then return end
  T.casts[id] = GetTime()
  -- a buff may sit on the bar as another rank of the same spell
  local name = C_Spell.GetSpellName(id)
  each(function(e) if e.id ~= id and (e.t == "buff" or e.t == "spell") and C_Spell.GetSpellName(e.id) == name then T.casts[e.id] = GetTime() end end)
  look()
end)
A:On("PLAYER_REGEN_DISABLED", function() fight = true; begin(); visible() end)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; finish(); look(); if next(A.C.all) then draw() else visible() end end)
A.groups = groups

-- ---------------------------------------------------------------- settings
local function where(e) for _, g in ipairs(NAMES) do for i, q in ipairs(entries(g[1])) do if T.Key(q) == T.Key(e) then return g[1], i end end end end
function A.PutSpell(e, g, at)                        -- on one bar only: putting it somewhere else moves it
  local was, i = where(e)
  if was then table.remove(entries(was), i); if was == g and at and at > i then at = at - 1 end end
  if g then table.insert(entries(g), A.Clamp(at or #entries(g) + 1, 1, #entries(g) + 1), e) end
  A:Changed("setups")
end
local function board(row)
  local r = { b = {} }
  for i, g in ipairs(NAMES) do local p = U.Panel(row, "bg", "line"); p.t = U.Text(p, 12, "accent", true); p.t:SetPoint("TOPLEFT", 10, -7); p.t:SetText(g[2]); p.icons = {}; p.g = g[1]; r.b[i] = p end
  local function chip(p, i)
    local b = CreateFrame("Button", nil, p); b:SetSize(34, 34); b.pic = U.Icon(b, 34); b.pic:SetPoint("CENTER"); b.edge = U.Edge(b, "line", 1)
    b:RegisterForClicks("AnyUp"); b:RegisterForDrag("LeftButton"); b:SetMovable(true); p.icons[i] = b
    b:SetScript("OnEnter", function() b.edge:Key("accent"); GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText((T.Info(b.e)), U.Hex(U.c.gold)); GameTooltip:AddLine(T.Have(b.e) and "Drag it, or click for more." or "This character doesn't have it now, so it stays off the screen.", 1, 1, 1, true); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() b.edge:Key("line"); GameTooltip:Hide() end)
    b:SetScript("OnDragStart", function() GameTooltip:Hide(); b:SetFrameStrata("TOOLTIP"); b:StartMoving() end)
    b:SetScript("OnDragStop", function()
      b:StopMovingOrSizing(); b:SetFrameStrata("HIGH")
      local x, y = b:GetCenter()
      for _, q in ipairs(r.b) do local l, bt, w, h = q:GetRect(); if l and x and x >= l and x <= l + w and y >= bt and y <= bt + h then local at = math.floor((x - l - 8) / 38) + 1 + math.floor((bt + h - 24 - y) / 38) * r.per; A.PutSpell(b.e, q.g, at); return end end
      A.PutSpell(b.e)                                 -- (dropped outside: off the bars)
    end)
    b:SetScript("OnClick", function()
      local g, at = where(b.e)
      local o = {}
      for _, n in ipairs(NAMES) do if n[1] ~= g then o[#o + 1] = { n[1], "Move to " .. n[2] } end end
      o[#o + 1] = { "<", "Move left" }; o[#o + 1] = { ">", "Move right" }; o[#o + 1] = { "snd", "Sound: " .. (A.db.sounds[T.Key(b.e)] or "as the others") }
      if b.e.t ~= "slot" and b.e.t ~= "item" then o[#o + 1] = { "kind", b.e.t == "buff" and "Watch its cooldown" or "Watch the buff on me" } end
      o[#o + 1] = { "off", "Take it off" }
      U.Menu(b, o, nil, function(v)
        if v == "<" then A.PutSpell(b.e, g, math.max(at - 1, 1)) elseif v == ">" then A.PutSpell(b.e, g, at + 2) elseif v == "off" then A.PutSpell(b.e)
        elseif v == "kind" then b.e.t = b.e.t == "buff" and "spell" or "buff"; b.e.any = true; A:Changed("setups")
        elseif v == "snd" then local k = T.Key(b.e); local was, nx = A.db.sounds[k], nil; for i2, q in ipairs(SOUNDS) do if q[1] == was then nx = SOUNDS[i2 + 1] and SOUNDS[i2 + 1][1] end end if not was then nx = "none" end A.db.sounds[k] = nx; A:Print((T.Info(b.e)) .. ": sound " .. (nx or "as the others")); A:Changed("sounds")
        else A.PutSpell(b.e, v) end
      end)
    end)
    return b
  end
  function r:Read()
    local w = math.max(row:GetWidth() or 0, 400) - 28
    r.per = math.floor((w - 12) / 38)
    local y = 4
    for _, p in ipairs(r.b) do
      local l = entries(p.g)
      for i, e in ipairs(l) do
        local b = p.icons[i] or chip(p, i); b.e = e
        local _, pic = T.Info(e); b.pic:SetTexture(pic); b.pic:SetDesaturated(not T.Have(e)); b.pic:SetAlpha(T.Have(e) and 1 or 0.5)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", 8 + ((i - 1) % r.per) * 38, -24 - math.floor((i - 1) / r.per) * 38); b:Show()
      end
      for i = #l + 1, #p.icons do p.icons[i]:Hide() end
      local h = 32 + math.max(1, math.ceil(#l / r.per)) * 38
      p:ClearAllPoints(); p:SetPoint("TOPLEFT", 14, -y); p:SetSize(w, h); y = y + h + 6
    end
    r.h = y
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function back(row)
  local r = { l = {} }
  local head = U.Text(row, 13, "soft"); head:SetPoint("TOPLEFT", 14, -8); head:SetPoint("RIGHT", -14, 0)
  function r:Read()
    local last = A.sv.global.last
    head:SetText(last and ("Your last fight lasted %s. The bar shows how much of it each spell stood ready. It is only a look back, there is no right or wrong here."):format(U.Time(last.long)) or "After your next fight of 15 seconds or more, this shows how long each spell on Main stood ready.")
    local n = 0
    for _, i in ipairs(last and last.list or {}) do
      if type(i.e) == "table" then
        n = n + 1
        local x = r.l[n]
        if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(28); x.pic = U.Icon(x, 22); x.pic:SetPoint("LEFT", 14, 0); x.name = U.NameText(x, 13); x.name:SetPoint("LEFT", 44, 0); x.bar = U.Bar(x, "accent", 0.6); x.bar:SetPoint("LEFT", 250, 0); x.bar:SetPoint("RIGHT", -130, 0); x.bar:SetHeight(10); x.t = U.Text(x, 12, "soft"); x.t:SetPoint("RIGHT", -14, 0); r.l[n] = x end
        local name, pic = T.Info(i.e); x.pic:SetTexture(pic); x.name:SetText(name); x.bar:SetValue(i.share); x.t:SetText(("%s ready, %dx used"):format(U.Time(i.t), i.uses))
        x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -46 - (n - 1) * 30); x:SetPoint("RIGHT"); x:Show()
      end
    end
    for i = n + 1, #r.l do r.l[i]:Hide() end
    r.h = 56 + n * 30
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function setups() local o = {}; for n in pairs(A.db.setups) do o[#o + 1] = { n, n } end table.sort(o, function(a, b) return a[1] < b[1] end) return o end
local pct = function(v) return v .. "%" end
local pages = {
  { name = "Spells",
    { "custom", 40, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText("Setup"); local c = U.Choice(row, 180, setups, function() return A.db.setup end, function(v) A:Set("setup", v) end); c:SetPoint("LEFT", 70, 0)
      local e = U.Edit(row, 250, "Add a spell or item: name or number", function(v) local x = T.Find(v); if x then A.PutSpell(x, x.t == "item" and "extra" or "main") else A:Print("nothing found for \"" .. v .. "\". Try its number, or shift-click it.") end end); e:SetPoint("RIGHT", -14, 0)
      if hooksecurefunc and rawget(_G, "ChatEdit_InsertLink") then hooksecurefunc("ChatEdit_InsertLink", function(link) if link and e.box:IsVisible() and e.box:HasFocus() then e.box:SetText(link:match("%a+:%d+") or "") end end) end
      return c end },
    { "custom", 300, board },
    { "edit", function(v) v = strtrim(v):sub(1, 24); if v ~= "" and not A.db.setups[v] then A.db.setups[v] = A.Copy(set()); A:Set("setup", v) end end, "New setup, starting as a copy of this one", "A name, then Enter", hint = "One for each way you play. Change with /anysecond setup and its name." },
    { "button", function() local n = 0; for _ in pairs(A.db.setups) do n = n + 1 end if n > 1 then A.db.setups[A.db.setup] = nil; A.db.setup = next(A.db.setups); A:Changed("setup") else A:Print("one setup stays.") end end, "Delete this setup", "Delete", adv = true },
    { "button", function() local m, u = T.Suggest(); local s = set(); s.main, s.util = m, u; A:Changed("setups") end, "Fill Main and Utility from my spellbook", "Fill" } },
  { name = "Bars", { "toggle", "click", "Click to cast", hint = "Click an icon to use it. They then stay in place in a fight, ready or not." }, { "text", "Buffs can't be clicked, and neither can the icons that move on the runway or in the wings.", show = function() return A.db.click end } },
  { name = "When ready", { "choice", "ready", "An icon that is ready", READY }, { "colour", "readyColour", "Its colour" }, { "choice", "sound", "Sound in a fight", SOUNDS, hint = "Never two at once. A spell can have its own: click it on the Spells page." },
    { "toggle", "k.feint", "Feint only when it helps", hint = "It lights up in a group, when your target is after you or nearly is.", show = function() return K.Rogue() end }, { "slider", "short", "Skip cooldowns under", 0, 30, 1, function(v) return v .. " s" end }, { "toggle", "calm", "Calm", hint = "Nothing jumps." },
    { "head", "On the screen" }, { "choice", "when", "Shows", { { "always", "Always" }, { "fight", "Only in a fight" } } }, { "slider", "rest", "Strength between fights", 10, 100, 5, pct, show = function() return A.db.when == "always" end },
    { "toggle", "numbers", "Seconds on the icons" }, { "toggle", "grey", "Grey while it comes back" }, { "toggle", "poor", "Red without enough energy, rage or mana" }, { "colour", "poorColour", "Its colour", show = function() return A.db.poor end }, { "toggle", "count", "How many you carry", adv = true },
    { "slider", "span", "Runway: seconds on the line", 5, 60, 5, show = function() return A.db.style == "runway" end }, { "slider", "runW", "Runway: length", 200, 900, 10, show = function() return A.db.style == "runway" end }, { "slider", "wingW", "Wings: length of the bars", 80, 320, 10, show = function() return A.db.style == "wings" end } },
  { name = "Last fight", { "custom", 60, back } },
}
for _, g in ipairs(NAMES) do
  local p = "g." .. g[1] .. "."
  local icons = function() return A:Get(p .. "kind") == "icons" end
  for _, o in ipairs({ { "head", g[2] }, { "choice", p .. "kind", "As", { { "icons", "Icons" }, { "bars", "Bars with names" } } }, { "slider", p .. "size", "Size", 14, 72, 1 }, { "slider", p .. "per", "Icons in a row", 1, 16, 1, show = icons }, { "slider", p .. "w", "Length of the bars", 80, 400, 10, show = function() return not icons() end }, { "toggle", p .. "hide", "Hide what is ready", adv = true } }) do table.insert(pages[2], o) end
end
for i, p in ipairs(A.KeyPages) do table.insert(pages, 1 + i, p) end
local function preview(box)
  local ex, ic = { 136048, 135826, 136026, 136105, 135990, 136075, 136052 }, {}
  local line, goal = U.Flat(box, "foot", 0.7, "BORDER"), U.Flat(box, "good", 0.9, "ARTWORK")
  line:SetSize(420, 6); line:SetPoint("CENTER"); goal:SetSize(3, 34); goal:SetPoint("CENTER", 210, 0)
  for i = 1, 14 do ic[i] = newIcon(box) end
  return function()
    local d, st, n = A.db, A.db.style, 0
    line:SetShown(st == "runway"); goal:SetShown(st == "runway")
    local list = {}
    for _, g in ipairs({ "main", "util", "buffs" }) do for _, e in ipairs(entries(g)) do list[#list + 1] = { g, (select(2, T.Info(e))) } end end
    if #list == 0 then for i = 1, 7 do list[i] = { i < 5 and "main" or i < 7 and "util" or "buffs", ex[i] } end end
    local count = { main = 0, util = 0, buffs = 0 }
    local total = { main = 0, util = 0, buffs = 0 }
    for _, e in ipairs(list) do total[e[1]] = total[e[1]] + 1 end
    for i, x in ipairs(ic) do
      local e = list[i]
      x:SetShown(e ~= nil)
      if e then
        local g = d.g[e[1]]; count[e[1]] = count[e[1]] + 1; local c = count[e[1]]
        x.pic:SetTexture(e[2]); x:ClearAllPoints()
        local on = i % 3 ~= 1
        if st == "wings" then shapeIcon(x, 20, true, 130); local lft = e[1] ~= "buffs" and i % 2 == 0; x:SetShown(i <= 6); x:SetPoint("CENTER", lft and -170 or 170, 40 - math.floor((i - 1) / 2) * 24); x.name:SetText("A spell"); x.bar:SetValue(1 - i * 0.13); on = false
        elseif st == "runway" then shapeIcon(x, g.size * 0.8); x:SetShown(i <= 6); x:SetPoint("CENTER", 210 - (i - 1) * 74, 0); on = i > 1
        else shapeIcon(x, g.size); local cols = math.min(total[e[1]], 10); x:SetPoint("CENTER", (c - (cols + 1) / 2) * (g.size + 3), e[1] == "main" and 6 or e[1] == "util" and -d.g.main.size / 2 - g.size / 2 or d.g.main.size / 2 + g.size / 2 + 10) end
        if on then x.cd:SetCooldown(GetTime() - i * 2, 12 + i * 5) else x.cd:Clear() end
        x.cd:SetHideCountdownNumbers(not d.numbers); x.pic:SetDesaturated(d.grey and on); x.n:SetText(""); x.guess:SetText(""); x.pic:SetVertexColor(U.Hex(d.poor and i == 4 and d.poorColour or "ffffff"))
        x.halo:SetShown(i == 1 and d.ready ~= "none" and st ~= "wings"); x.halo:SetVertexColor(U.Hex(d.readyColour))
      end
    end
  end
end
local editor = { grip = function(k, id) return id == "*" and { w = k == "bar" and "g.main.w" or "g.main.size", h = "g.main.size" } or nil end, parts = { n = { "count" }, halo = { "ready", "readyColour", "calm" }, name = { "g.main.w", "g.util.w", "g.buffs.w", "g.extra.w" } }, kinds = { { "icon", "Icon" }, { "bar", "Bar with a name" } }, make = function(h) local f = newIcon(h); f:SetPoint("CENTER"); return f end, size = function(k) local g = A.db.g.main; return k == "bar" and g.w + g.size + 3 or g.size, g.size end,
  draw = function(f, k) shapeIcon(f, A.db.g.main.size, k == "bar", A.db.g.main.w); f.pic:SetTexture(136048); f.cd:SetCooldown(GetTime() - 4, 12); f.cd:SetHideCountdownNumbers(k == "bar" or not A.db.numbers); f.n:SetText("5"); f.guess:SetText("~"); f.halo:SetVertexColor(U.Hex(A.db.readyColour)); f.halo:Show(); f.name:SetText("A spell"); f.bar:SetMinMaxValues(0, 1); f.bar:SetValue(0.6) end,
  rows = function() return { { "toggle", "click", "Click to cast" }, { "slider", "g.main.size", "Size: Main", 16, 80, 1 }, { "slider", "g.util.size", "Size: Utility", 16, 80, 1 }, { "slider", "g.buffs.size", "Size: Buffs", 16, 80, 1 }, { "slider", "g.extra.size", "Size: Trinkets", 16, 80, 1 }, { "toggle", "numbers", "Seconds on it" }, { "toggle", "count", "How many you carry" }, { "toggle", "grey", "Grey while it comes back" }, { "toggle", "poor", "Red without enough energy" }, { "colour", "poorColour", "Its colour", show = function() return A.db.poor end } } end }
A:Setup({ editor = editor, name = "Any Second", slug = "anysecond", rev = 12, version = "0.6.5", rivals = { "EllesmereUICooldownManager" }, slash = { "anysecond", "any" }, words = "setup (and its name)", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 150, open = { setups = true, sounds = true, ["k.react"] = true, ["k.kick.own"] = true, ["k.kick.of"] = true }, mine = { ["k.on"] = true, ["k.key"] = true, ["k.kick.key"] = true, ["k.fin.key"] = true, ["k.kill.key"] = true, ["k.took"] = true }, check = function(db) check(db); K.Check(db) end,
  start = function() for i, g in ipairs(NAMES) do local at = looks[1].values.pos[g[1]]; holder(g[1], "Any Second: " .. g[2], at[1], at[2]) end holder("key", "Any Second: One key", 0, -290) end,
  command = function(word, rest) if word == "setup" then for n in pairs(A.db.setups) do if n:lower() == rest:lower() then A:Set("setup", n); A:Print("setup " .. n .. "."); return true end end A:Print("no setup with that name."); return true end end })
