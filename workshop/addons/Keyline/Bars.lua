-- The bars: ten of actions, one of stances, one for the pet, and the experience line. Everything protected is set up between fights.
local _, A = ...
local U, K = A.UI, A.K
local P = A.Plain
local B = { bars = {} }
A.B = B
-- which of the game's pages each bar shows: the first eight are the game's own, so nothing has to move
B.PAGE = { 1, 6, 5, 3, 4, 13, 14, 15, 2, 10 }
B.NAMES = { "Bar 1", "Bar 2", "Bar 3", "Bar 4", "Bar 5", "Bar 6", "Bar 7", "Bar 8", "Bar 9", "Bar 10" }
-- keys as they lie on the keyboard; 0 = left open (W, and A S D in the row below)
local KEYROW = { [1] = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }, [2] = { 0.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5, 10.5, 11.5, 12.5 }, [3] = { 3.75, 4.75, 5.75, 6.75, 7.75, 8.75, 9.75, 10.75, 11.75, 12.75, 13.75, 14.75 }, [4] = { 1.25, 2.25, 3.25, 4.25, 5.25, 6.25, 7.25, 8.25, 9.25, 10.25, 11.25, 12.25 } }

local PAGING = [[ self:SetAttribute("page", tonumber(newstate) or 1); control:ChildUpdate("page", tonumber(newstate) or 1) ]]
local CHILD = [[ self:SetAttribute("action", (message - 1) * 12 + self:GetAttribute("n")) ]]
local function click(b) b:RegisterForClicks(A.db.down and "AnyDown" or "AnyUp"); b:SetAttribute("useOnKeyDown", A.db.down and true or false)
  b:SetAttribute("shift-type1", A.db.lock and A.db.pages.shift == 0 and b.pos and b:GetAttribute("n") and "none" or nil) end          -- (Shift and the mouse moves a spell, it never casts it; keys come in as "KEY")
local function drag(b)
  b:RegisterForDrag("LeftButton", "RightButton")
  b:SetScript("OnDragStart", function() if not InCombatLockdown() and b.slot and (IsShiftKeyDown() or not A.db.lock) then PickupAction(b.slot); K.Paint(b) end end)
  b:SetScript("OnReceiveDrag", function() if not InCombatLockdown() and b.slot then PlaceAction(b.slot); K.Paint(b) end end)
end
local function newBar(i)
  local f = CreateFrame("Frame", "KeylineBar" .. i, UIParent, "SecureHandlerStateTemplate")
  f:SetFrameStrata("LOW"); f.b = {}; f.i = i
  f:SetAttribute("_onstate-page", PAGING)
  for n = 1, 12 do
    local b = CreateFrame("CheckButton", "KeylineButton" .. i .. "_" .. n, f, "SecureActionButtonTemplate")
    b.bar, b.n = i, n; K.Dress(b); b.count = b.n
    b.n = b.n; b.pos = n
    b:SetAttribute("type", "action"); b:SetAttribute("n", n); b:SetAttribute("_childupdate-page", CHILD)
    b:SetScript("OnAttributeChanged", function(_, k, v) if k == "action" then v = P(v); if v ~= b.slot then local old = b.slot; if old and K.bySlot[old] then K.bySlot[old][b] = nil end b.slot = v; K.Range(old); if v then K.bySlot[v] = K.bySlot[v] or {}; K.bySlot[v][b] = true; K.Paint(b) end end end end)
    b:SetAttribute("action", (B.PAGE[i] - 1) * 12 + n)
    click(b); drag(b)
    f.b[n] = b; K.all[#K.all + 1] = b
  end
  B.bars[i] = f
  return f
end
-- when bar 1 turns to another page
function B.PageRule()
  local d, _, class = A.db, UnitClass("player")
  -- first what the game itself puts there: a creature you control, a vehicle, a special bar
  local C = C_ActionBar or {}
  local function n(fn, d2) local v = fn and P(fn()); return type(v) == "number" and v > 0 and v or d2 end
  local r = ("[overridebar]%d;[vehicleui][possessbar]%d;[shapeshift]%d;[bonusbar:5]11;"):format(n(C.GetOverrideBarIndex, 18), n(C.GetVehicleBarIndex, 16), n(C.GetTempShapeshiftBarIndex, 17))
  for _, m in ipairs({ "alt", "ctrl", "shift" }) do if d.pages[m] > 0 then r = r .. "[mod:" .. m .. "]" .. d.pages[m] .. ";" end end
  r = r .. "[bar:2]2;[bar:3]3;[bar:4]4;[bar:5]5;[bar:6]6;"
  if d.pages.stance then r = r .. "[bonusbar:1]7;[bonusbar:2]8;[bonusbar:3]9;[bonusbar:4]10;" end
  return r .. "1"
end
local function visible(c, extra)
  if c.mount then extra = (extra or "") .. "[mounted]hide;" end
  if c.when == "calm" then return (extra or "") .. "[combat]hide;show" end
  if c.when == "group" then return (extra or "") .. "[group]show;hide" end
  if c.when == "fight" then return (extra or "") .. "[combat]show;hide" end
  if c.when == "target" then return (extra or "") .. "[combat][@target,exists]show;hide" end
  return (extra or "") .. "show"
end
local function place(f, c, list, count)
  local gap, size = c.gap, c.size
  local kr = c.keyboard and KEYROW[f.i]
  local per = A.Clamp(c.per, 1, math.max(count, 1))
  local tall = size
  local gr = c.gapR >= 0 and c.gapR or gap
  local lines = math.ceil(math.max(count, 1) / per)          -- (rows, or columns when it stands upright)
  local cols, rows = c.tall and lines or per, c.tall and per or lines
  for n, b in ipairs(list) do
    local on = n <= count
    if on then
      K.Size(b, size, size); tall = b.tall
      b:SetSize(size, b.tall); b:ClearAllPoints()
      if kr then b:SetPoint("TOPLEFT", kr[n] * (size + gap), 0) else
        local x, y = (n - 1) % per, math.floor((n - 1) / per); if c.tall then x, y = y, x end
        if c.from == "tr" or c.from == "br" then x = cols - 1 - x end if c.from == "bl" or c.from == "br" then y = rows - 1 - y end
        b:SetPoint("TOPLEFT", x * (size + (c.tall and gr or gap)), -y * (b.tall + (c.tall and gap or gr)))
      end
      b:Show()
    else b:Hide() end
  end
  if count < 1 then f:SetSize(size, size) elseif kr then f:SetSize(kr[count] * (size + gap) + size, tall) else local gx, gy = c.tall and gr or gap, c.tall and gap or gr; f:SetSize(cols * (size + gx) - gx, rows * (tall + gy) - gy) end
end
-- fading: the bar stays where it is, only see-through (that is not a protected change)
local fight, moving, job = false, {}, nil
local function goal(f) local c = f.c; if A.arranging or K.binding or K.holding and f.i then return 1 end local a = (fight and c.fight or c.calm) / 100; if f.near then return math.max(a, 0.9) end if c.when == "mouse" or c.fade then a = a * c.rest / 100 end return a end
local function step(dt)
  for f in pairs(moving) do
    local a, to = f.now or 1, goal(f); local t = f.near and 0.12 or math.max(f.c.fadeT, 0.01)
    a = a < to and math.min(to, a + dt / t) or math.max(to, a - dt / t); f.now = a; f:SetAlpha(a); if a == to then moving[f] = nil end
  end
  if not next(moving) then job = A:Stop(job) end
end
local function fade(f, c, now)
  f.c = c
  if now or not A:Live() then f.now = goal(f); f:SetAlpha(f.now); moving[f] = nil return end
  if f.now == goal(f) then return end
  moving[f] = true; job = job or A:Every(0, step)
end
function B.Fades(on) fight = on or false; for i = 1, 12 do local f = B.Set(i); if f and f.c then fade(f, f.c) end end end
local function hover(f)
  local function enter() f.near = true; f.left = nil; fade(f, f.c) end
  local function leave() f.near = nil; C_Timer.After(0.25, function() if not f.near and f.c then fade(f, f.c) end end) end
  for _, b in ipairs(f.b) do b:HookScript("OnEnter", enter); b:HookScript("OnLeave", leave) end
end

-- ---------------------------------------------------------------- stances and the pet
local function stances()
  local f = B.stance
  local n = A.db.bars[11].on and GetNumShapeshiftForms() or 0
  for i = 1, 10 do
    local b = f.b[i]
    if i <= n then local pic, active, castable, id = GetShapeshiftFormInfo(i); b.icon:SetTexture(pic); b.icon:Show(); b.on = P(active) or nil; b.tip = function() GameTooltip:SetShapeshift(i) end; b:SetAttribute("type", "spell"); b:SetAttribute("spell", id); K.Line(b) end
  end
  return n
end
local function stanceState() for i, b in ipairs(B.stance.b) do if b:IsShown() then local pic, active = GetShapeshiftFormInfo(i); b.icon:SetTexture(pic); b.on = P(active) or nil; K.Line(b); local s, d = GetShapeshiftFormCooldown(i); if P(s) and P(d) then b.cd:SetCooldown(s, d) end end end end
local function pet()
  for i, b in ipairs(B.pet.b) do
    local name, pic, token, active, can, auto = GetPetActionInfo(i)
    if P(token) and P(pic) then pic = rawget(_G, pic) or pic end
    b.icon:SetTexture(pic); b.icon:SetShown(pic ~= nil); b.has = pic ~= nil
    b.on = P(active) or nil; b.auto:SetShown(P(can) and true or false); U.Wear(b.auto, P(auto) and "good" or "soft", 1, "tint")
    b:SetAlpha(pic and 1 or A.db.empty and 1 or 0)
    local s, d = GetPetActionCooldown(i); if P(s) and P(d) then b.cd:SetCooldown(s, d) end
    K.Line(b)
  end
end
B.StanceState, B.PetState = stanceState, pet
local function extra(name, n, setup)
  local f = CreateFrame("Frame", name, UIParent, "SecureHandlerStateTemplate"); f:SetFrameStrata("LOW"); f.b = {}
  for i = 1, n do local b = CreateFrame("CheckButton", name .. "Button" .. i, f, "SecureActionButtonTemplate"); K.Dress(b); b.pos = i; setup(b, i); click(b); f.b[i] = b end
  hover(f)
  return f
end

-- ---------------------------------------------------------------- the game's own bars: put away once, never written on
local attic
local GAME = { "MainActionBar", "MainMenuBar", "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarLeft", "MultiBarRight", "MultiBar5", "MultiBar6", "MultiBar7", "StanceBar", "PetActionBar", "PossessActionBar" }
function B.PutAway()
  if attic then return end
  attic = CreateFrame("Frame"); attic:Hide()
  local list = A.Copy(GAME)
  if A.db.hideXP and not A.hub.collective then list[#list + 1] = "StatusTrackingBarManager" end
  local c = A.hub.addons.thecollective; if A.db.hideMenu and not (c and (c.db == nil or c.db.on)) then list[#list + 1] = "MicroMenuContainer"; list[#list + 1] = "BagsBar" end
  for _, n in ipairs(list) do local f = rawget(_G, n); if type(f) == "table" and f.SetParent then f:SetParent(attic) end end
  B.away = true
end

-- ---------------------------------------------------------------- experience, and at 60 the faction you follow
local function xp()
  local f = B.xp
  if not (f and f:IsShown()) then return end
  local level = P(UnitLevel("player"), 1)
  if level >= GetMaxPlayerLevel() then
    local r = C_Reputation and C_Reputation.GetWatchedFactionData and C_Reputation.GetWatchedFactionData()
    local lo, hi, v = r and P(r.currentReactionThreshold), r and P(r.nextReactionThreshold), r and P(r.currentStanding)
    f.bar:SetShown(lo ~= nil); f.rest:Hide()
    if lo and hi and v then f.bar:SetMinMaxValues(0, math.max(hi - lo, 1)); f.bar:SetValue(v - lo); f.bar:Tint("6f9fe0"); f.text:SetText(r.name .. "  " .. v - lo .. " / " .. hi - lo) else f.text:SetText("") end
    return
  end
  local x, m, rest = P(UnitXP("player")), P(UnitXPMax("player")), P(GetXPExhaustion())
  if not x or not m or m <= 0 then return end
  f.bar:Show(); f.bar:SetMinMaxValues(0, m); f.bar:SetValue(x); f.bar:Tint("accent")
  f.rest:SetShown((rest or 0) > 0); f.rest:SetMinMaxValues(0, m); f.rest:SetValue(math.min(x + (rest or 0), m))
  f.text:SetText(("Level %d   %d%%%s"):format(level, x / m * 100, (rest or 0) > 0 and ("   rested %d%%"):format(rest / m * 100) or ""))
end
B.XP = xp

function B.Build()
  if B.built then return end
  B.built = true
  for i = 1, 10 do hover(newBar(i)) end
  B.stance = extra("KeylineStance", 10, function() end)
  B.pet = extra("KeylinePet", 10, function(b, i) b:SetAttribute("type", "pet"); b:SetAttribute("action", i); b.tip = function() GameTooltip:SetPetAction(i) end
    b.auto = U.Pic(b.top, "diamond", 9, "soft", "OVERLAY"); b.auto:SetPoint("TOPLEFT", b.icon, 1, -1) end)
  local f = CreateFrame("Frame", nil, UIParent); f:SetFrameStrata("LOW"); B.xp = f
  f.rest = U.Bar(f, "8fb7ff", 0.7); f.rest:SetAllPoints(); f.rest:SetAlpha(0.6); f.bar = U.Bar(f, "accent", 0); f.bar:SetAllPoints(); f.line = U.Edge(f, "foot", 1); f.bar:SetFrameLevel(f.rest:GetFrameLevel() + 1)
  f.text = U.WorldText(f.bar, 11, "text"); f.text:SetPoint("CENTER")
end
function B.Set(i) return i <= 10 and B.bars[i] or i == 11 and B.stance or B.pet end
-- You hold a spell, an item or a macro: every place on every bar you use lights up, also the empty ones, on faded bars and on bars that hide now.
local function rule(i, c) return (A.arranging or K.binding or K.holding and i <= 10) and "show" or visible(c, i == 12 and "[nopet]hide;" or "[petbattle]hide;") end
function B.Hold(on)
  on = on and A:Live() and A.db.hold and not InCombatLockdown() and not B.fighting or nil
  if on == K.holding or not B.built then return end
  K.holding = on
  for i = 1, 10 do
    local f, c = B.bars[i], A.db.bars[i]
    if f.used then
      if visible(c, "[petbattle]hide;") ~= "[petbattle]hide;show" then A:Safe("hold" .. i, function() if f.used then RegisterStateDriver(f, "visibility", rule(i, A.db.bars[i])) end end) end
      if f.c then fade(f, f.c) end
      for _, b in ipairs(f.b) do if b:IsShown() then K.Paint(b) end end
    end
  end
end
-- everything at once; only ever called between fights
function B.Apply(live)
  local d = A.db
  for i = 1, 12 do
    local f, c = B.Set(i), d.bars[i]
    local n = c.n
    for _, b in ipairs(f.b) do click(b) end
    if i == 11 then n = live and stances() or 0 end
    place(f, c, f.b, n)
    if live and c.on and n > 0 then
      RegisterStateDriver(f, "visibility", rule(i, c))
    else UnregisterStateDriver(f, "visibility"); f:Hide() end
    if i == 1 then if live then RegisterStateDriver(f, "page", B.PageRule()) else UnregisterStateDriver(f, "page") end end
    f.used = live and c.on and n > 0
    fade(f, c, true)
  end
  B.xp:SetSize(d.xpW, d.xpH); B.xp:SetShown(live and d.xp); B.xp.text:SetFont(U.FONT, A.Clamp(d.xpH, 9, 14), "OUTLINE"); B.xp.text:SetShown(d.xpH >= 9); xp()
end
