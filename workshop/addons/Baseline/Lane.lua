-- The casting line. What to press next stands loaded at its start, moves while you cast it, and is shot down the line when the cast is done.
-- What to press next comes from your own list (Helper.lua); it is never worked out from hidden numbers, and nothing is ever cast for you.
local _, A = ...
local U = A.UI
local P = A.Plain
local L = { fly = {} }
A.L = L
local lane, slot, job, look, state, own
local function tex(id, fallback) local ok, t = pcall(C_Spell.GetSpellTexture, id); return ok and t or fallback end
local function newIcon(parent, size)
  local f = CreateFrame("Frame", nil, parent); f:SetSize(size, size); f:EnableMouse(false)
  f.tail = f:CreateTexture(nil, "BACKGROUND"); f.tail:SetTexture(U.M .. "fade"); f.tail:SetTexCoord(1, 0, 0, 1); f.tail:Hide(); U.Wear(f.tail, "gold", 0.55, "tint")
  f.halo = f:CreateTexture(nil, "BACKGROUND"); f.halo:SetTexture(U.M .. "glow"); f.halo:SetBlendMode("ADD"); U.Wear(f.halo, "gold", 1, "tint"); f.halo:Hide()
  f.pic = U.Icon(f, size); f.pic:SetPoint("CENTER"); f.edge = U.Edge(f, "foot", 1)
  return f
end
local function fit(f, s) f:SetSize(s, s); f.pic:SetSize(s, s); f.halo:ClearAllPoints(); f.halo:SetPoint("TOPLEFT", -s * 0.5, s * 0.5); f.halo:SetPoint("BOTTOMRIGHT", s * 0.5, -s * 0.5); f.tail:ClearAllPoints(); f.tail:SetPoint("RIGHT", f, "LEFT", 1, 0); f.tail:SetSize(s * 2.2, s * 0.5) end
function L.New(parent)
  local f = CreateFrame("Frame", nil, parent); f:EnableMouse(false)
  f.track = CreateFrame("Frame", nil, f); f.track:EnableMouse(false); f.track:SetPoint("LEFT"); f.track:SetPoint("RIGHT"); f.track:SetHeight(3); f.track:SetFrameLevel(f:GetFrameLevel() + 1)
  f.line = f.track:CreateTexture(nil, "ARTWORK"); f.line:SetAllPoints(); f.shine = {}
  for i = 1, 5 do local t = f.track:CreateTexture(nil, "BACKGROUND"); t:SetBlendMode("ADD"); t:Hide(); f.shine[i] = t end
  f.slot = newIcon(f, 34); f.slot:SetPoint("CENTER", f, "LEFT", 0, 0); f.slot:SetFrameLevel(f:GetFrameLevel() + 4)
  f.bar = U.Bar(f.slot, "gold", 0.8); f.bar:SetPoint("TOPLEFT", f.slot, "BOTTOMLEFT", 0, -3); f.bar:SetPoint("TOPRIGHT", f.slot, "BOTTOMRIGHT", 0, -3); f.bar:SetHeight(4); f.bar:Hide()
  f.word = U.WorldText(f.slot, 11, "soft", true); f.word:SetPoint("BOTTOM", f.slot, "TOP", 0, 4)
  f.pool = {}
  A:Part(f, "line", "The line", f.track, { noMove = true, noSize = true }); A:Part(f, "slot", "The loaded icon", f.slot, { noMove = true, noSize = true })
  A:Part(f, "word", "The word Next", f.word, { text = true }); A:Part(f, "bar", "Time bar", f.bar, { noSize = true, bar = true })
  return f
end
-- corners as round as you like, for something h high
local function round(t, r, h)
  if not r or r < 0 then r = U.Roundness() end          -- (-1: as round as everything else)
  r = math.min(A.Clamp(math.floor(r + 0.5), 0, 12), math.max(0, math.floor(h / 2)))
  t:SetTexture(r > 0 and U.M .. "r" .. r or "Interface\\Buttons\\WHITE8X8"); local g = r > 0 and math.min(r + 1, 13, math.floor(h / 2)) or 0; if t.SetTextureSliceMargins then t:SetTextureSliceMargins(g, g, g, g) end
end
-- the look of the line, for the casting line and for the line that says what is missing. key: a colour that says something (green: all is ready)
function L.Line(t, key, alpha)
  local d = A.db.lane
  t:SetHeight(d.lineH); round(t, d.lineR, d.lineH); U.Wear(t, key or d.lineOwn and d.lineColour or "accent", alpha, "tint")
end
-- dir: 1 = towards the right
local function dir() return A.db.lane.left and -1 or 1 end
local function shape(f)
  local d = A.db.lane
  f:SetSize(A.db.w, d.size); L.Line(f.line, nil, 0.9); f.track:SetHeight(d.lineH)
  for i, t in ipairs(f.shine) do          -- (the glow: five soft edges round each other)
    local o = d.glowSize * i / 5; t:SetShown(d.glow > 0); t:ClearAllPoints(); t:SetPoint("TOPLEFT", -o, o); t:SetPoint("BOTTOMRIGHT", o, -o); round(t, (d.lineR < 0 and U.Roundness() or d.lineR) + o, d.lineH + 2 * o); U.Wear(t, d.glowColour, d.glow / 100 * 0.3, "tint")
  end
  fit(f.slot, d.size); f.slot:ClearAllPoints(); f.slot:SetPoint("CENTER", f, d.left and "RIGHT" or "LEFT", 0, 0)
  f.slot.tail:Hide()
  A:Fit(f, "lane")
end
L.Shape = shape
-- one icon on its way. t runs 0 to 1: a short push back, then off
local function step(f, b, dt)
  b.t = b.t + dt / A.db.lane.time
  if b.t >= 1 then b:Hide(); b.busy = nil return end
  local x
  if A.db.lane.calm then x = b.t else x = b.t < 0.12 and -0.02 * math.sin(b.t / 0.12 * math.pi) or ((b.t - 0.12) / 0.88) ^ 0.75 end
  b:ClearAllPoints(); b:SetPoint("CENTER", f, dir() < 0 and "RIGHT" or "LEFT", x * A.db.w * dir(), 0)
  b:SetAlpha(b.t > 0.8 and (1 - b.t) / 0.2 or 1); b.tail:SetShown(b.t > 0.12 and not A.db.lane.calm)
end
function L.Shoot(f, pic)
  local b; for _, q in ipairs(f.pool) do if not q.busy then b = q break end end
  if not b then if #f.pool >= 10 then return end b = newIcon(f, 30); b:SetFrameLevel(f:GetFrameLevel() + 2); f.pool[#f.pool + 1] = b end
  fit(b, A.db.lane.size * 0.8); b.pic:SetTexture(pic); b.t = 0; b.busy = true; b:SetAlpha(1); b:Show()
  if dir() < 0 then b.tail:ClearAllPoints(); b.tail:SetPoint("LEFT", b, "RIGHT", -1, 0); b.tail:SetTexCoord(0, 1, 0, 1) else b.tail:SetTexCoord(1, 0, 0, 1) end
  step(f, b, 0)
  return b
end
-- the loaded icon: how = "next", "cast", "gone" or nil
function L.Load(f, how, pic, key)
  local s = f.slot
  if f.how == how and f.key == key and how ~= nil then return end
  if how and (f.how ~= how or f.key ~= key) then s.drop = how == "next" and not A.db.lane.calm and 0.18 or nil end
  f.how, f.key, f.age = how, key, 0
  s:SetShown(how ~= nil); f.bar:SetShown(how == "cast" and A.db.lane.bar)
  if not how then return end
  if pic then s.pic:SetTexture(pic) end
  s.pic:SetDesaturated(how == "gone"); s.halo:SetShown(how == "cast"); s:SetAlpha(how == "next" and 0.85 or 1); s:SetScale(1)
  s.edge:Key(how == "cast" and "gold" or how == "gone" and "bad" or "accent"); f.word:SetText(how == "next" and A.db.lane.word and "Next" or "")
end
function L.Step(f, dt)
  local s, any = f.slot, false
  f.age = (f.age or 0) + dt
  for _, b in ipairs(f.pool) do if b.busy then step(f, b, dt); any = true end end
  if f.how == "cast" then
    local w = A.db.lane.calm and 0.5 or 0.5 + 0.5 * math.sin(f.age * 9)
    s.halo:SetAlpha(0.35 + 0.65 * w); s:SetScale(1 + (A.db.lane.calm and 0 or 0.05 + 0.05 * w)); any = true
  elseif f.how == "gone" then
    if not A.db.lane.calm then s:SetScale(1 + 0.12 * math.sin(f.age * 50) * math.max(0, 1 - f.age * 3)) end
    s:SetAlpha(math.max(0, 1 - f.age * 1.6)); if f.age > 0.6 then L.Load(f, nil) end any = true
  elseif s.drop then s.drop = s.drop - dt; s:SetAlpha(0.85 * (1 - math.max(0, s.drop) / 0.18)); s:SetScale(1 + math.max(0, s.drop) * 1.5); if s.drop <= 0 then s.drop = nil end any = true end
  return any
end
-- ---------------------------------------------------------------- the real one
function L.Next() return A.H.Next() end          -- (Helper.lua)
local function wants() local w = A.db.lane.when; return A.arranging or w == "always" or state ~= nil or UnitAffectingCombat("player") or w == "target" and P(UnitCanAttack("player", "target"), false) and not P(UnitIsDead("target"), false) end
local function busy() for _, b in ipairs(lane.pool) do if b.busy then return true end end return false end
local function guide()
  if not lane then return end
  if A.arranging then L.Load(lane, "next", 136048, "x") return end
  if state then return end
  if lane.how == "gone" then return end
  local id = A.db.lane.help and wants() and L.Next()
  if id then L.Load(lane, "next", tex(id, 134400), id) else L.Load(lane, nil) end
  local show = wants() or busy(); lane:SetShown(show and true or false)
end
local function run() if job then return end job = A:Every(0, function(dt) if not L.Step(lane, dt) then job = A:Stop(job) end end) end
local function mine(id)          -- a real spell of yours, not one of the many silent ones behind it
  id = P(id); if not id then return false end
  if C_Spell.IsSpellPassive and P(C_Spell.IsSpellPassive(id)) then return false end
  if id == 75 or id == 6603 or id == 5019 then return false end
  return C_SpellBook.IsSpellKnown(id) and true or false
end
local function start(channel, id)
  if not lane or not A:Live() or not A.db.lane.on then return end
  local name, _, pic = (channel and UnitChannelInfo or UnitCastingInfo)("player")
  if name == nil then return end
  state = { channel = channel, bar = P(id) }; L.n = (L.n or 0) + 1; lane:Show()
  L.Load(lane, "cast", pic, "c" .. L.n); state.pic = pic
  local d = (channel and UnitChannelDuration or UnitCastingDuration)("player"); local way = Enum.StatusBarTimerDirection
  if d then lane.bar:SetTimerDuration(d, nil, channel and way.RemainingTime or way.ElapsedTime) else lane.bar:Hide() end
  run()
end
local function done(id, guid, bar)
  if not lane or not A:Live() or not A.db.lane.on then return end
  guid = P(guid); if guid and guid == own then return end          -- (the game says it twice for some)
  bar = P(bar)
  local ends = state and not state.channel and (state.bar == nil or bar == state.bar)
  if not ends and not mine(id) then return end
  own = guid
  A.H.Cast(id)
  if state and state.channel and (bar and bar == state.bar or not bar) then return end          -- (a channel is shot off when it ends)
  local pic = ends and state.pic or tex(id, 134400)
  if ends then state = nil; L.Load(lane, nil) end lane:Show(); L.Shoot(lane, pic); run(); guide()
end
local function stop(bad)
  if not state or not lane then return end
  local s = state; state = nil
  if s.channel and not bad then L.Load(lane, nil); L.Shoot(lane, s.pic) else L.Load(lane, "gone", s.pic, "g" .. (L.n or 0)) end
  run()
end
function L.Build(home)
  lane = L.New(UIParent); lane:SetFrameStrata("LOW"); lane:SetPoint("CENTER", home, "BOTTOM", 0, 1); lane:Hide(); L.lane = lane
end
function L.Refresh()
  if not lane then return end
  local yes = A:Live() and A.db.lane.on
  look = A:Stop(look)
  if not yes then state = nil; job = A:Stop(job); L.Load(lane, nil); for _, b in ipairs(lane.pool) do b.busy = nil; b:Hide() end lane:Hide() return end
  shape(lane); lane.how = nil; guide(); look = A:Every(0.1, guide)
end
A:OnUnit("UNIT_SPELLCAST_START", "player", function(_, _, _, bar) start(false, bar) end)
A:OnUnit("UNIT_SPELLCAST_CHANNEL_START", "player", function(_, _, _, bar) start(true, bar) end)
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, guid, id, bar) done(id, guid, bar) end)
A:OnUnit("UNIT_SPELLCAST_INTERRUPTED", "player", function() stop(true) end)
A:OnUnit("UNIT_SPELLCAST_CHANNEL_STOP", "player", function() if state and state.channel then stop(false) end end)
-- (STOP comes before SUCCEEDED or after it: a cast that has neither landed nor broken off a moment later is over)
A:OnUnit("UNIT_SPELLCAST_STOP", "player", function() local s = state; if s and not s.channel then C_Timer.After(0.15, function() if state == s then stop(true) end end) end end)
A.laneView = function() return lane, state end
