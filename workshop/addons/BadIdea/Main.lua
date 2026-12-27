-- Bad Idea: rows, lane and the curve at your feet; the warning; settings.
local _, A = ...
local U, T = A.UI, A.T
local P = A.Plain
local realName, realClass = UnitName, UnitClass           -- (one door for names, so the examples can use invented people)
local function UnitName(u) local n = A.names; if n then return n[u] and n[u][1] or u == "main" and "Old Gravemaw" or "" end return realName(u) end
local function UnitClass(u) local n = A.names; if n then return "", n[u] and n[u][4] or "PRIEST" end return realClass(u) end
local win, lane, feet, warn, job, fight, test = nil, nil, nil, nil, nil, false, false
local ROLES = { { "auto", "By itself" }, { "DAMAGER", "Damage" }, { "HEALER", "Healing" }, { "TANK", "Tanking" } }
local SOUNDS = { { "none", "No sound" }, { "alarm", "Alarm" }, { "bell", "Bell" }, { "thud", "Thud" } }
local KIT = { alarm = "RAID_WARNING", bell = "ALARM_CLOCK_WARNING_3", thud = "IG_QUEST_LOG_ABANDON_QUEST" }
local defaults = { rows = true, lane = false, feet = false, role = "auto", w = 230, h = 20, most = 5, others = 5, warm = 70, pull = 90, pets = true, when = "group", back = 0.85, class = true, need = true, loose = true,
  words = true, sides = false, sound = "alarm", from = "pulling", every = 3, colours = "normal", laneW = 360, feetW = 260 }
local function look(id, name, about, r, l, f, pos) return { id = id, name = name, about = about, values = { rows = r, lane = l, feet = f, pos = pos } } end
local looks = {
  look("rows", "Rows", "A row for each player, the other enemies underneath.", true, false, false, { rows = { 520, -240 }, lane = { 0, -250 }, feet = { 0, -190 } }),
  look("lane", "The lane", "Players walk towards the monster. Clear for one big enemy.", false, true, false, { rows = { 520, -240 }, lane = { 0, -250 }, feet = { 0, -190 } }),
  look("feet", "At your feet", "A curve under your character, only your own threat and a tile for each enemy.", false, false, true, { rows = { 520, -240 }, lane = { 0, -250 }, feet = { 0, -190 } }),
}
-- colours that stay apart for colour-blind eyes; every step also has its own sign and word
local BLIND = { safe = "4f8fe8", secure = "4f8fe8", warm = "f0e442", pulling = "e69f00", slipping = "e69f00", aggro = "d55e9b", lost = "d55e9b", off = "999999" }
local function stepColour(s) return A.db.colours == "blind" and BLIND[s] or T.STEP[s][2] end
A.StepColour = stepColour
local function classColour(u) local _, c = UnitClass(u); c = P(c); return c and U.ClassHex(c) or "b8b8b8" end

-- ---------------------------------------------------------------- pieces
local function newRow(parent)
  local r = CreateFrame("Frame", nil, parent)
  r.bar = U.Bar(r, "soft", 0.55); r.bar:SetAllPoints(); r.bar:SetMinMaxValues(0, 100)
  r.me = U.Edge(r.bar, "gold", 1); r.me:Key("gold", 0)
  r.sign = U.Pic(r.bar, "tick", 11, "text", "OVERLAY"); r.sign:SetPoint("LEFT", 5, 0)
  r.name = U.NameText(r.bar, 12); r.name:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE"); r.name:SetPoint("LEFT", 21, 0); r.name:SetPoint("RIGHT", -92, 0); r.name:SetWordWrap(false)
  r.word = U.WorldText(r.bar, 11, "text"); r.word:SetPoint("RIGHT", -44, 0); r.word:SetJustifyH("RIGHT")
  r.pct = U.WorldText(r.bar, 12, "text", true); r.pct:SetPoint("RIGHT", -5, 0); r.pct:SetJustifyH("RIGHT")
  A:Part(r, "bar", "Threat bar", r.bar, { noMove = true, noSize = true, bar = true }); A:Part(r, "sign", "Sign", r.sign); A:Part(r, "name", "Name", r.name, { text = true }); A:Part(r, "word", "Step in words", r.word, { text = true }); A:Part(r, "pct", "Percent", r.pct, { text = true })
  return r
end
local function buildRows(parent)
  local f = U.Panel(parent, "bg", "line", 0.85)
  f.head = U.NameText(f, 13, "accent"); f.head:SetPoint("TOPLEFT", 9, -7); f.head:SetPoint("RIGHT", -70, 0); f.head:SetWordWrap(false)
  f.state = U.Text(f, 12, "text", true); f.state:SetPoint("TOPRIGHT", -9, -7)
  f.need = U.Text(f, 11, "soft"); f.line = U.Text(f, 11, "accent", true); f.line:SetText("Other enemies")
  f.rows, f.mobs = {}, {}
  A:Part(f, "head", "Enemy's name", f.head, { text = true }); A:Part(f, "state", "Your step", f.state, { text = true }); A:Part(f, "need", "Room to spare", f.need, { text = true }); A:Part(f, "line", "Other enemies", f.line, { text = true })
  return f
end
local function sign(tex, step) tex:SetTexture(U.M .. T.STEP[step][3]); U.Wear(tex, stepColour(step)) end
local function drawRows(f, main, rows, mobs, role, mine)
  local d = A.db
  f.bg:SetAlpha(d.back); f:SetWidth(d.w)
  f.head:SetText(main and (UnitName(main)) or "No enemy picked")
  local step = mine and mine.step
  f.state:SetText(step and T.STEP[step][1] or ""); if step then U.Wear(f.state, stepColour(step)) end
  -- the best few, and you always
  local n, y, meIn = 0, 28, false
  local most = math.min(d.most, #rows)
  for i = 1, #rows do if rows[i].me and i <= most then meIn = true end end
  for i = 1, most do
    local r = rows[i]
    if i == most and not meIn then for _, q in ipairs(rows) do if q.me then r = q end end end
    n = n + 1
    local x = f.rows[n] or newRow(f); f.rows[n] = x
    x:ClearAllPoints(); x:SetPoint("TOPLEFT", 6, -y); x:SetPoint("RIGHT", -6, 0); x:SetHeight(d.h); y = y + d.h + 2; x:Show()
    if r.pct then x.bar:SetValue(A.Clamp(r.tank and 100 or r.pct, 0, 100)); x.pct:SetText(("%d%%"):format(r.pct + 0.5))
    elseif r.raw ~= nil then x.bar:SetValue(r.raw); x.pct:SetFormattedText("%.0f%%", r.raw)                       -- (hidden: handed over unread)
    else x.bar:SetValue(({ [0] = 30, 75, 95, 100 })[r.state or 0]); x.pct:SetText("") end
    x.bar:SetStatusBarColor(U.Hex(d.class and classColour(r.unit) or stepColour(r.step or "safe")))
    x.name:SetText((UnitName(r.unit))); x.me:Key("gold", r.me and 1 or 0)
    sign(x.sign, r.step or "safe"); x.word:SetText(r.step ~= "safe" and T.STEP[r.step or "safe"][1] or ""); U.Wear(x.word, stepColour(r.step or "safe"))
  end
  for i = n + 1, #f.rows do f.rows[i]:Hide() end
  local need = d.need and mine and mine.need
  f.need:SetShown(need and true or false)
  if need then f.need:ClearAllPoints(); f.need:SetPoint("TOPLEFT", 9, -y - 2); f.need:SetText(("Room to spare: %s threat"):format(need >= 10000 and ("%.0fk"):format(need / 1000) or need >= 1000 and ("%.1fk"):format(need / 1000) or ("%d"):format(need))); y = y + 18 end
  local m = 0
  f.line:SetShown(#mobs > 0 and d.others > 0)
  if #mobs > 0 and d.others > 0 then
    f.line:ClearAllPoints(); f.line:SetPoint("TOPLEFT", 9, -y - 4); y = y + 20
    for i = 1, math.min(#mobs, d.others) do
      local e = mobs[i]
      m = m + 1
      local x = f.mobs[m]
      if not x then x = CreateFrame("Frame", nil, f); x.sign = U.Pic(x, "tick", 11, "text"); x.sign:SetPoint("LEFT", 5, 0); x.name = U.NameText(x, 12); x.name:SetPoint("LEFT", 21, 0); x.name:SetPoint("RIGHT", -96, 0); x.name:SetWordWrap(false); x.who = U.NameText(x, 12, "soft"); x.who:SetPoint("RIGHT", -5, 0); x.who:SetJustifyH("RIGHT"); f.mobs[m] = x end
      x:ClearAllPoints(); x:SetPoint("TOPLEFT", 6, -y); x:SetPoint("RIGHT", -6, 0); x:SetHeight(17); y = y + 17; x:Show()
      sign(x.sign, e.step or "safe"); x.name:SetText(e.name); x.who:SetText(e.who); x.who:SetTextColor(U.Hex(e.step and T.RANK[e.step] > 0 and stepColour(e.step) or "a6a6a6"))
    end
  end
  for i = m + 1, #f.mobs do f.mobs[i]:Hide() end
  f:SetHeight(math.max(y + 6, 40))
  A:Fit(f, "win"); for _, t in ipairs({ f.rows, f.mobs }) do for _, x in ipairs(t) do if x.parts then A:Fit(x, "row") end end end
end
local function buildLane(parent)
  local f = CreateFrame("Frame", nil, parent)
  f.road = U.Round(f, "foot", 0.7); f.road:SetPoint("LEFT"); f.road:SetPoint("RIGHT"); f.road:SetHeight(26)
  f.hot = U.Flat(f, "bad", 0.25, "BORDER"); f.hot:SetPoint("RIGHT", 0, 0); f.hot:SetHeight(24)
  f.mon = U.Pic(f, "diamond", 26, "bad", "OVERLAY"); f.mon:SetPoint("LEFT", f.road, "RIGHT", 4, 0)
  f.name = U.WorldText(f, 12, "accent", true); f.name:SetPoint("BOTTOMRIGHT", f.road, "TOPRIGHT", 0, 5); f.state = U.WorldText(f, 13, "text", true); f.state:SetPoint("BOTTOMLEFT", f.road, "TOPLEFT", 0, 5)
  f.dots = {}
  return f
end
local function drawLane(f, main, rows, mine)
  local w = A.db.laneW
  f:SetSize(w, 56); f.hot:SetWidth(w * (1 - A.db.pull / 100))
  f.name:SetText(main and (UnitName(main)) or ""); f.state:SetText(mine and mine.step and T.STEP[mine.step][1] or ""); if mine and mine.step then U.Wear(f.state, stepColour(mine.step)) end
  local n = 0
  for i = 1, math.min(#rows, 25) do
    local r = rows[i]
    local at = r.tank and 100 or r.pct or (r.state or 0) >= 1 and 92 or 25
    n = n + 1
    local x = f.dots[n]
    if not x then x = CreateFrame("Frame", nil, f); x.d = U.Pic(x, "dot", 14, "text"); x.d:SetPoint("CENTER"); x.r = U.Pic(x, "ring", 20, "gold", "OVERLAY"); x.r:SetPoint("CENTER"); x.t = U.WorldText(x, 10, "text"); x.t:SetPoint("TOP", x, "BOTTOM", 0, -4); f.dots[n] = x end
    x:SetSize(14, 14); x:ClearAllPoints(); x:SetPoint("CENTER", f.road, "LEFT", 10 + (w - 20) * A.Clamp(at, 0, 100) / 100, (r.me or r.tank) and 0 or ((i % 3) - 1) * 6)
    x.d:SetVertexColor(U.Hex(classColour(r.unit))); x.r:SetShown(r.me == true); x.t:SetText(r.me and "You" or r.tank and (UnitName(r.unit)) or ""); x:SetFrameLevel(f:GetFrameLevel() + (r.me and 9 or 3)); x:Show()
  end
  for i = n + 1, #f.dots do f.dots[i]:Hide() end
end
local ARC = 25
local function buildFeet(parent)
  local f = CreateFrame("Frame", nil, parent)
  f.arc = {}
  for i = 1, ARC do f.arc[i] = U.Pic(f, "dot", 9, "foot", "ARTWORK") end
  f.state = U.WorldText(f, 15, "text", true); f.state:SetPoint("CENTER", 0, 24); f.tiles = {}
  return f
end
local function drawFeet(f, mine, mobs)
  local w = A.db.feetW
  f:SetSize(w, w * 0.42)
  local at = mine and (mine.tank and 100 or mine.pct or (mine.state or 0) >= 1 and 92 or 20) or 0
  local step = mine and mine.step
  for i, t in ipairs(f.arc) do
    local a = math.pi + (i - 1) / (ARC - 1) * math.pi
    t:ClearAllPoints(); t:SetPoint("CENTER", f, "TOP", math.cos(a) * w * 0.47, math.sin(a) * w * 0.2 - 4)
    local on = (i - 1) / (ARC - 1) * 100 <= at and mine ~= nil
    t:SetSize(on and 10 or 7, on and 10 or 7); U.Wear(t, on and stepColour(step or "safe") or "foot", on and 1 or 0.7)
  end
  f.state:SetText(step and T.STEP[step][1] or ""); if step then U.Wear(f.state, stepColour(step)) end
  local n = math.min(#mobs, 10)
  for i = 1, n do
    local x = f.tiles[i] or U.Pic(f, "round", 14, "good", "OVERLAY"); f.tiles[i] = x
    x:ClearAllPoints(); x:SetPoint("BOTTOM", (i - (n + 1) / 2) * 18, 0); U.Wear(x, stepColour(mobs[i].step or "safe")); x:Show()
  end
  for i = n + 1, #f.tiles do f.tiles[i]:Hide() end
end

-- ---------------------------------------------------------------- the warning
local function buildWarn(parent)
  local f = CreateFrame("Frame", nil, parent); f:SetSize(420, 40)
  f.t = U.WorldText(f, 26, "bad", true); f.t:SetPoint("CENTER")
  local g = f:CreateAnimationGroup(); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0); a:SetDuration(0.6); a:SetStartDelay(1.6); g:SetScript("OnFinished", function() f:Hide() end); f.g = g
  f.sides = CreateFrame("Frame", nil, UIParent); f.sides:SetAllPoints(UIParent); f.sides:EnableMouse(false); f.sides:SetFrameStrata("BACKGROUND")
  local l = U.Pic(f.sides, "fade", 60, "bad"); l:ClearAllPoints(); l:SetPoint("TOPLEFT"); l:SetPoint("BOTTOMLEFT"); l:SetWidth(70)
  local r = U.Pic(f.sides, "fade", 60, "bad"); r:ClearAllPoints(); r:SetPoint("TOPRIGHT"); r:SetPoint("BOTTOMRIGHT"); r:SetWidth(70); r:SetTexCoord(1, 0, 0, 1)
  f.sides:Hide(); f.side = { l, r }
  return f
end
local last, said, looseSaid = 0, 0, {}
local function shout(text, step)
  local d, now = A.db, GetTime()
  if now - last < d.every then return false end
  last = now
  if d.words then warn.g:Stop(); warn.t:SetText(text); U.Wear(warn.t, stepColour(step)); warn:Show(); warn.g:Play() end
  if d.sides then for _, s in ipairs(warn.side) do U.Wear(s, stepColour(step), 0.5) end warn.sides:Show(); C_Timer.After(1.2, function() warn.sides:Hide() end) end
  if d.sound ~= "none" then local id = SOUNDKIT and SOUNDKIT[KIT[d.sound]]; if id then PlaySound(id, "SFX") end end
  A.lastShout = text
  return true
end
local function judge(mine, main, rows, mobs, role)
  if GetNumGroupMembers() == 0 and not (A.db.pets and UnitExists("pet")) then return end                    -- (alone there is nobody to pull it from)
  local from = T.RANK[A.db.from] or 2
  local r = mine and mine.step and T.RANK[mine.step] or 0
  if r < from then said = 0
  elseif r > said then          -- (worse than what was said last: say it again. Held back by the pause: try again next look)
    local ok
    if mine.step == "slipping" then ok = shout("Slipping: " .. (P((UnitName(mine.nextUnit or "player"))) or "someone") .. " is close", "slipping")
    elseif mine.step == "lost" then ok = shout("Lost it", "lost") elseif mine.step == "aggro" then ok = shout("It comes to you", "aggro") elseif mine.step == "warm" then ok = shout("Getting warm", "warm") else ok = shout("You are about to pull", "pulling") end
    if ok then said = r end
  end
  if not A.db.loose then return end
  for _, e in ipairs(mobs) do
    if e.loose and not looseSaid[e.unit] then looseSaid[e.unit] = shout(("Loose: %s on %s"):format(P(e.name) or "an enemy", P(e.who) or "someone"), "lost") or nil elseif not e.loose then looseSaid[e.unit] = nil end
  end
end

-- ---------------------------------------------------------------- one look at everything
local mobRows = {}
local function look_()
  local role = T.Role()
  T.Group()
  local main = T.Main()
  local rows = main and T.List(main) or wipe(T.rows)
  local mine
  local holder = rows[1] and rows[1].tank and rows[1].unit
  for _, r in ipairs(rows) do
    local ro = r.me and role or T.IsTank(r.unit) and "TANK" or "DAMAGER"
    r.step = T.Step(r, ro, T.IsTank(holder) and holder ~= r.unit)
    if ro ~= "TANK" and r.tank and not r.me then r.step = "aggro" elseif ro == "TANK" and r.step == "lost" and not r.me then r.step = "safe" end
    if r.me then mine = r end
  end
  local list, k = mobRows, 0
  for _, m in ipairs(T.Mobs()) do
    k = k + 1
    local e = list[k] or {}; list[k] = e
    e.unit = m
    local r = T.Read("player", m, e.r); e.r = r
    local h = T.Holder(m)
    e.name = UnitName(m); e.who = h and UnitName(h) or ""
    e.step = T.Step(r, role, T.IsTank(h)) or "safe"
    e.loose = h ~= nil and not T.IsTank(h) and P(UnitIsPlayer(h), false) and (role == "TANK" or P(UnitIsUnit(h, "player"), false)) and GetNumGroupMembers() > 0 and not (role ~= "TANK" and not P(UnitIsUnit(h, "player"), false))
    if role == "TANK" and h and not T.IsTank(h) and not P(UnitIsUnit(h, "player"), false) then e.step = "lost" end
  end
  for i = k + 1, #list do list[i] = nil end
  table.sort(list, function(a, b) local x, y = T.RANK[a.step], T.RANK[b.step]; if x ~= y then return x > y end return a.unit < b.unit end)
  return main, rows, mine, list, role
end
A.Look_ = look_
local function want() local d = A.db; return A:Live() and (A.arranging or test or fight and (d.when == "always" or GetNumGroupMembers() > 0 or d.pets and UnitExists("pet"))) end
local FAKE
local function fake()
  FAKE = FAKE or { { "Borin", 100, true, "WARRIOR" }, { "Fatedfr", 84, false, "SHAMAN", true }, { "Tamsin", 61, false, "MAGE" }, { "Oswin", 40, false, "HUNTER" }, { "Elspeth", 22, false, "PRIEST" } }
  return FAKE
end
local function paint()
  local d = A.db
  local on = want()
  local main, rows, mine, mobs, role
  if on and not (A.arranging or test) then main, rows, mine, mobs, role = look_() end
  if on and (A.arranging or test) then A.Example(win, lane, feet)
  elseif on then
    if d.rows then drawRows(win, main, rows, mobs, role, mine) end
    if d.lane then drawLane(lane, main, rows, mine) end
    if d.feet then drawFeet(feet, mine, mobs) end
    judge(mine, main, rows, mobs, role)
  end
  local any = on and (A.arranging or test or main ~= nil or #mobs > 0) or false
  win:SetShown(any and d.rows); lane:SetShown(any and d.lane); feet:SetShown(any and d.feet)
end
-- example people, for the settings picture, test and arrange
function A.Example(w, l, f, t)
  local rows, mine = {}, nil
  t = t or 0
  local by = {}
  for i, p in ipairs(fake()) do local pct = p[5] and A.Clamp(p[2] + math.sin(t) * 14, 0, 99) or p[2]; local r = { unit = "x" .. i, pct = pct, tank = p[3], state = p[3] and 3 or 0, me = p[5], need = p[5] and (100 - pct) * 62 or nil }; r.step = p[3] and "secure" or T.Step(r, "DAMAGER"); rows[i] = r; by["x" .. i] = p; if p[5] then mine = r end end
  local mobs = { { unit = "m1", name = "Dragonmaw Raider", who = "Tamsin", step = "lost" }, { unit = "m2", name = "Dragonmaw Shaman", who = "Borin", step = "safe" } }
  A.names = by
  if w then drawRows(w, "main", rows, mobs, "DAMAGER", mine) end
  if l then drawLane(l, "main", rows, mine) end
  if f then drawFeet(f, mine, mobs) end
  A.names = nil
end
local function clock() local on = want() and not A.arranging; if on and not job then job = A:Every(0.25, paint) elseif not on and job then job = A:Stop(job) end paint() end
function A.OnRefresh() clock(); A:PlaceAll() end
function A.OnOn() fight = InCombatLockdown() end
function A.OnOff() job = A:Stop(job); test = false; for _, f in ipairs({ win, lane, feet, warn, warn.sides }) do f:Hide() end end
function A.OnArrange(on) if on then warn.t:SetText("You are about to pull"); warn.g:Stop(); warn:Show() else warn:Hide() end clock() end
A:On("PLAYER_REGEN_DISABLED", function() fight = true; said = 0; wipe(looseSaid); clock() end)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; clock() end)
A:On("PLAYER_TARGET_CHANGED", function() said = 0; if job then paint() end end)
A:On("GROUP_ROSTER_UPDATE", clock)
A.frames = function() return win, lane, feet, warn end

local function preview(box)
  local w, l, f = buildRows(box), buildLane(box), buildFeet(box)
  local t, j = 0, nil
  local function go() w:SetPoint("CENTER"); l:SetPoint("CENTER"); f:SetPoint("CENTER"); local d = A.db; w:SetShown(d.rows); l:SetShown(d.lane); f:SetShown(d.feet)
    w:SetScale(math.min(1, 196 / math.max(w:GetHeight() or 100, 1))); A.Example(d.rows and w, d.lane and l, d.feet and f, t) end
  return go
end
local pct = function(v) return v .. "%" end
local pages = {
  { name = "What shows", { "toggle", "rows", "Rows" }, { "toggle", "lane", "The lane" }, { "toggle", "feet", "At your feet" }, { "choice", "role", "You are", ROLES, hint = "By itself: the role you have in the group." }, { "choice", "when", "Shows in a fight", { { "group", "In a group" }, { "always", "Always" } } },
    { "toggle", "need", "Room to spare", hint = "How much more threat it takes until the monster comes to you." }, { "slider", "others", "Other enemies", 0, 12, 1 }, { "slider", "most", "Players at most", 2, 15, 1, hint = "You are always one of them." }, { "toggle", "pets", "Pets count" },
    { "button", function() test = not test; if test and not A:Live() then test = false; A:Print("switch it on first.") end clock() end, "Show examples on the screen", "Test" } },
  { name = "Warnings", { "toggle", "words", "Words on the screen" }, { "toggle", "sides", "Stripes at the sides" }, { "choice", "sound", "Sound", SOUNDS }, { "choice", "from", "Warn from", { { "warm", "Warm" }, { "pulling", "Pulling" }, { "aggro", "Only when it comes to you" } } },
    { "toggle", "loose", "Loose enemies", hint = "For a tank: an enemy on someone who isn't tanking. For the others: an enemy on you." }, { "slider", "every", "Seconds between warnings", 1, 15, 1 }, { "button", function() if warn then last = 0; shout("You are about to pull", "pulling") end end, "Try the warning", "Try" },
    { "head", "The steps" }, { "slider", "warm", "Warm from", 30, 95, 5, pct }, { "slider", "pull", "Pulling and slipping from", 50, 99, 1, pct } },
  { name = "Size and colour", { "slider", "w", "Width of the rows", 150, 420, 5 }, { "slider", "h", "Height of a row", 14, 34, 1 }, { "slider", "back", "Background", 0, 1, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end }, { "toggle", "class", "Bars in class colours", hint = "Off: in the colour of the step." },
    { "choice", "colours", "Colours", { { "normal", "Standard" }, { "blind", "For colour-blind eyes" } } }, { "slider", "laneW", "Length of the lane", 160, 800, 10, show = function() return A.db.lane end }, { "slider", "feetW", "Width of the curve", 120, 500, 10, show = function() return A.db.feet end } },
}
local editor = { grip = function(k, id) return id == "*" and { w = "w", h = "h" } or nil end, parts = function(k) return k == "win" and { need = { "need" }, line = { "others" }, state = { "warm", "pull", "role" }, head = { "w" } } or { sign = { "colours", "warm", "pull" }, name = { "class", "h" }, word = { "warm", "pull" }, pct = { "h" } } end, kinds = { { "win", "Window" }, { "row", "A row" } }, make = function(h, k) local f = k == "win" and buildRows(h) or newRow(h); f:SetPoint("CENTER"); return f end, size = function(k) return A.db.w, k == "win" and 190 or A.db.h end,
  draw = function(f, k) if k == "win" then A.Example(f) else f:SetSize(A.db.w, A.db.h); f.bar:SetValue(72); f.bar:Tint(stepColour("pulling")); sign(f.sign, "pulling"); f.name:SetText("Fatedfr"); f.word:SetText("Pulling"); f.pct:SetText("72%"); A:Fit(f, "row") end end,
  rows = function() return { { "slider", "w", "Width of the rows", 150, 420, 5 }, { "slider", "h", "Height of a row", 14, 34, 1 }, { "slider", "back", "Background", 0, 1, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end }, { "toggle", "class", "Bars in class colours" } } end }
A:Setup({ editor = editor, name = "Bad Idea", slug = "badidea", rev = 5, version = "0.4.0", slash = { "badidea" }, defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 210,
  start = function()
    win, lane, feet, warn = buildRows(UIParent), buildLane(UIParent), buildFeet(UIParent), buildWarn(UIParent)
    for _, f in ipairs({ win, lane, feet, warn }) do f:SetFrameStrata("LOW"); f:Hide() end
    win:SetSize(230, 160); lane:SetSize(360, 56); feet:SetSize(260, 110)
    A:Piece("rows", win, "Threat rows", 520, -240, { size = "w", on = function() return A.db.rows end }); A:Piece("lane", lane, "Threat lane", 0, -250, { on = function() return A.db.lane end }); A:Piece("feet", feet, "Threat curve", 0, -190, { on = function() return A.db.feet end })
    A:Piece("warn", warn, "Threat warning", 0, 190)
    warn.g:Stop()
  end })
