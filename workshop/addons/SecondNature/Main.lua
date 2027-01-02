-- Second Nature: the three ways to show it (big in the middle, on your bars, beside your character) and the settings.
local _, A = ...
local U = A.UI
-- Any Second has the reactions on its own icons and its own key now: when it does that, this one leaves them alone and keeps the lockboxes
function A.Yields(key) local o = A.hub.addons.anysecond; return o ~= nil and o.db ~= nil and type(o.db.k) == "table" and o.db.k.on == true and (not key or o.db.k.key ~= "") and o:Live() == true end
A.SOUND = { none = false, tick = "IG_MAINMENU_OPTION_CHECKBOX_ON", bell = "ALARM_CLOCK_WARNING_3", chime = "UI_EPICLOOT_TOAST", drum = "RAID_WARNING" }
local SOUNDS = { { "none", "No sound" }, { "tick", "Tick" }, { "bell", "Bell" }, { "chime", "Chime" }, { "drum", "Drum" } }
local R, K, L, S = A.R, A.K, A.L, A.S
local P = A.Plain
local mid, side, job, test, soon
local fight = false
local defaults = {
  show = { mid = true, bar = true, side = true }, list = {}, fill = {}, game = true, gameSnd = "none", key = "", colour = "ffd75e", calm = false,
  mid = { size = 64, font = 15, word = "name", click = false }, bar = { glow = 0.9, line = true }, side = { size = 26, font = 14, word = "name", to = "right", most = 3 },
  lock = { on = true, key = "", size = 44, font = 13, words = true, hard = false },
  sight = S.defaults,
}
local PLACE = { mid = { 0, -120 }, side = { 110, 20 }, lock = { -300, -60 } }
local function look(id, name, about, m, b, s) return { id = id, name = name, about = about, values = { ["show.mid"] = m, ["show.bar"] = b, ["show.side"] = s, pos = PLACE } } end
local looks = {
  look("all", "All three", "Big in the middle, lit on your bars, and a small mark beside you.", true, true, true),
  look("mid", "In the middle", "One big button under your character.", true, false, false),
  look("bars", "On your bars", "Nothing new on the screen: the ability itself lights up.", false, true, false),
  look("side", "Beside you", "A small mark with a word next to your character.", false, false, true),
}
local WORDS = { { "name", "Its name" }, { "now", "The word Now" }, { "none", "None" } }
local function word(e, how) return how == "name" and (R.Name(e.id) or "") or how == "now" and "Now" or "" end
local function pulse(f, t)          -- (a slow breath; the light never goes out in between)
  local g = t:CreateAnimationGroup(); g:SetLooping("BOUNCE"); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.45); a:SetDuration(0.45); f.breath = g
end
local function breathe(f, on) if on and not A.db.calm then if not f.breath:IsPlaying() then f.breath:Play() end else f.breath:Stop() end end

-- ---------------------------------------------------------------- big, in the middle
local function newMid(parent)
  local f = CreateFrame("Frame", nil, parent); f:EnableMouse(false)
  f.halo = f:CreateTexture(nil, "BACKGROUND"); f.halo:SetTexture(U.M .. "glow"); f.halo:SetBlendMode("ADD"); pulse(f, f.halo)
  f.pic = U.Icon(f, 64); f.pic:SetPoint("CENTER"); f.edge = U.Edge(f, "gold", 2)
  f.word = U.WorldText(f, 15, "text", true); f.word:SetPoint("TOP", f, "BOTTOM", 0, -6); f.word:SetWordWrap(false)
  f.k = U.WorldText(f, 13, "text", true); f.k:SetPoint("TOPRIGHT", -4, -4)
  A:Part(f, "pic", "Icon", f.pic, { noSize = true, noMove = true }); A:Part(f, "halo", "Glow", f.halo, { noMove = true }); A:Part(f, "word", "Name", f.word, { text = true }); A:Part(f, "k", "Key", f.k, { text = true })
  return f
end
local function drawMid(f, e)
  local d = A.db.mid; local s = d.size
  f:SetSize(s, s); f.pic:SetSize(s, s); f.halo:ClearAllPoints(); f.halo:SetPoint("TOPLEFT", -s * 0.42, s * 0.42); f.halo:SetPoint("BOTTOMRIGHT", s * 0.42, -s * 0.42)
  f.halo:SetVertexColor(U.Hex(A.db.colour)); f.edge:Key(A.db.colour, 1)
  f.word:SetFont(U.BOLD, d.font, "OUTLINE"); f.k:SetFont(U.BOLD, math.max(9, math.floor(s * 0.22)), "OUTLINE")
  f.pic:SetTexture(C_Spell.GetSpellTexture(R.Mine(e.id) or e.id)); f.word:SetText(word(e, d.word)); f.k:SetText(e.key and A.db.key ~= "" and A.db.key or "")
  A:Fit(f, "mid")
end
-- ---------------------------------------------------------------- small, beside you
local function newLine(parent)
  local r = CreateFrame("Frame", nil, parent); r:EnableMouse(false)
  r.halo = r:CreateTexture(nil, "BACKGROUND"); r.halo:SetTexture(U.M .. "glow"); r.halo:SetBlendMode("ADD"); pulse(r, r.halo)
  r.pic = U.Icon(r, 26); r.edge = U.Edge(r, "gold", 1)
  r.word = U.WorldText(r, 14, "text", true); r.word:SetWordWrap(false)
  A:Part(r, "pic", "Icon", r.pic, { noSize = true, noMove = true }); A:Part(r, "halo", "Glow", r.halo, { noMove = true }); A:Part(r, "word", "Name", r.word, { text = true })
  return r
end
local function drawLine(r, e)
  local d = A.db.side; local s = d.size
  r:SetSize(s, s); r.pic:SetSize(s, s); r.pic:SetPoint("CENTER"); r.halo:ClearAllPoints(); r.halo:SetPoint("TOPLEFT", -s * 0.42, s * 0.42); r.halo:SetPoint("BOTTOMRIGHT", s * 0.42, -s * 0.42)
  r.halo:SetVertexColor(U.Hex(A.db.colour)); r.edge:Key(A.db.colour, 1)
  r.word:SetFont(U.BOLD, d.font, "OUTLINE"); r.word:ClearAllPoints(); if d.to == "left" then r.word:SetPoint("RIGHT", r, "LEFT", -7, 0) else r.word:SetPoint("LEFT", r, "RIGHT", 7, 0) end
  U.Wear(r.word, A.db.colour); r.pic:SetTexture(C_Spell.GetSpellTexture(R.Mine(e.id) or e.id)); r.word:SetText(word(e, d.word))
  A:Fit(r, "side")
end
local function drawSide(f, l)
  local d, n = A.db.side, 0
  f.r = f.r or {}
  for _, e in ipairs(l) do
    if n < d.most then n = n + 1; local r = f.r[n] or newLine(f); f.r[n] = r; r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -(n - 1) * (d.size + 6)); drawLine(r, e); r:Show(); breathe(r, true) end
  end
  for i = n + 1, #f.r do f.r[i]:Hide(); breathe(f.r[i], false) end
  return n
end
-- ---------------------------------------------------------------- on your bars, whoever draws them
local BARS = { "ActionButton%d", "MultiBarBottomLeftButton%d", "MultiBarBottomRightButton%d", "MultiBarRightButton%d", "MultiBarLeftButton%d", "MultiBar5Button%d", "MultiBar6Button%d", "MultiBar7Button%d" }
for i = 1, 12 do BARS[#BARS + 1] = "KeylineButton" .. i .. "_%d" end
for i = 1, 10 do BARS[#BARS + 1] = "ElvUI_Bar" .. i .. "Button%d" end
local MANY = { { "BT4Button%d", 180 }, { "DominosActionButton%d", 168 } }
local buttons, where, marks = nil, nil, {}
local function gather()          -- (the buttons themselves: once; what lies on them: whenever that changed)
  buttons = {}
  local function take(n) local b = rawget(_G, n); if type(b) == "table" and b.GetAttribute then buttons[#buttons + 1] = b end end
  for _, q in ipairs(BARS) do for i = 1, 12 do take(q:format(i)) end end
  for _, q in ipairs(MANY) do if rawget(_G, q[1]:format(1)) then for i = 1, q[2] do take(q[1]:format(i)) end end end
end
local function slotOf(b) local s = P(b.slot) or P(b._state_type) == "action" and P(b._state_action) or P(b.action) or P(b:GetAttribute("action")); return type(s) == "number" and s > 0 and s or nil end
local function onBars(name)
  if not buttons then gather() end
  if not where then
    where = {}
    for _, b in ipairs(buttons) do
      local s = slotOf(b)
      if s then
        local kind, id, sub = GetActionInfo(s); kind, id, sub = P(kind), P(id), P(sub)
        local n = id and (kind == "spell" or kind == "macro" and sub == "spell") and R.Name(id)
        if n then where[n] = where[n] or {}; table.insert(where[n], b) end
      end
    end
  end
  return where[name]
end
local function mark(b)
  local m = marks[b]; if m then return m end
  m = CreateFrame("Frame", nil, b); m:EnableMouse(false); m:SetFrameLevel((b:GetFrameLevel() or 1) + 6); marks[b] = m
  m:SetPoint("TOPLEFT", b.icon or b, 0, 0); m:SetPoint("BOTTOMRIGHT", b.icon or b, 0, 0)
  m.halo = m:CreateTexture(nil, "OVERLAY"); m.halo:SetTexture(U.M .. "halo"); m.halo:SetBlendMode("ADD"); pulse(m, m.halo)
  m.edge = U.Edge(m, "gold", 2); m:Hide()
  return m
end
local function drawBars(l)
  for _, m in pairs(marks) do m.want = false end
  for _, e in ipairs(l) do
    for _, b in ipairs(e.bar and onBars(R.Name(e.id)) or {}) do
      local m = mark(b); m.want = true
      local w = math.max(P(m:GetWidth(), 36) or 36, 16) * 0.24
      m.halo:ClearAllPoints(); m.halo:SetPoint("TOPLEFT", -w, w); m.halo:SetPoint("BOTTOMRIGHT", w, -w)
      local r, g, bl = U.Hex(A.db.colour); local k = A.db.bar.glow; m.halo:SetVertexColor(r * k, g * k, bl * k); m.edge:Key(A.db.colour, A.db.bar.line and 1 or 0)
    end
  end
  for _, m in pairs(marks) do m:SetShown(m.want); breathe(m, m.want) end
end
A.marks = marks

-- ---------------------------------------------------------------- all of it
local FAKE = { { id = 14251, key = true }, { id = 7384 } }
local function mine(l, k) local o = {}; for _, e in ipairs(l) do if e[k] then o[#o + 1] = e end end return o end
local function example() local l = {}; for _, e in ipairs((R.List())) do if #l < 2 and R.Name(e.id) then l[#l + 1] = e end end return #l > 0 and l or FAKE end
local function paint()
  if not mid then return end
  local d = A.db
  if A.Yields() then mid:Hide(); side:Hide(); breathe(mid, false); drawSide(side, {}); drawBars({}); return end
  local l = R.Look()
  if A:Live() and (A.arranging or test) then
    local x = example(); drawMid(mid, x[1]); drawSide(side, x)
    if test then drawBars(d.show.bar and x or {}) end
    mid:SetShown(d.show.mid); side:SetShown(d.show.side); breathe(mid, d.show.mid)
    return
  end
  local m = d.show.mid and mine(l, "mid")[1]
  if m then drawMid(mid, m) end
  mid:SetShown(m ~= nil and m ~= false); breathe(mid, m and true or false)
  side:SetShown(d.show.side and drawSide(side, mine(l, "side")) > 0 or false)
  drawBars(d.show.bar and l or {})
end
function A.Soon() if soon then return end soon = true; C_Timer.After(0, function() soon = nil; if A:Live() then paint() end end) end
local function clock() local on = A:Live() and fight and not A.Yields(); if on and not job then job = A:Every(0.2, paint) elseif not on and job then job = A:Stop(job) end end          -- (what runs out has no moment of its own)
function A.OnRefresh() local d = A.db.side; side:SetSize(d.size, d.size); A:PlaceAll(); K.Write(); L.Refresh(); clock(); paint(); S.Refresh() end
function A.OnOn() fight = InCombatLockdown(); where = nil end
function A.OnOff() test = false; job = A:Stop(job); R.Forget(); mid:Hide(); side:Hide(); breathe(mid, false); drawSide(side, {}); drawBars({}); K.Write(); L.Refresh(); S.Stop() end
function A.OnArrange() test = false; K.Write(); L.Refresh(); paint(); S.Refresh() end
A:On("PLAYER_REGEN_DISABLED", function() fight = true; test = false; clock(); A.Soon() end)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; clock(); A.Soon() end)
A:On("SPELLS_CHANGED", function() where = nil; K.Write(); A.Soon() end)
for _, e in ipairs({ "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "PLAYER_ENTERING_WORLD" }) do A:On(e, function() where = nil; if e == "PLAYER_ENTERING_WORLD" then buttons = nil end A.Soon() end) end
A:On("UPDATE_SHAPESHIFT_FORM", function() where = nil end)
A.frames = function() return mid, side end

-- ---------------------------------------------------------------- the settings
local waitKey
local function keyButton(parent, path, w, title, hint)
  local b
  b = U.Button(parent, "", w, function() local o = waitKey; waitKey = nil; if o then o:EnableKeyboard(false); o:Read() end waitKey = b; b.text:SetText("Press a key"); b:EnableKeyboard(true) end, 24)
  b:EnableKeyboard(false)
  b:SetScript("OnKeyDown", function(_, key)
    if waitKey ~= b or key:match("^[LR]?SHIFT$") or key:match("^[LR]?CTRL$") or key:match("^[LR]?ALT$") then return end
    waitKey = nil; b:EnableKeyboard(false)
    if key == "ESCAPE" then key = "" else key = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. key end
    A:Set(path, key); b:Read()
  end)
  b:SetScript("OnHide", function() if waitKey == b then waitKey = nil end b:EnableKeyboard(false) end)
  function b:Read() if waitKey ~= b then local k = A:Get(path); b.text:SetText(k ~= "" and "Key: " .. k or "Set a key") end end
  U.Hint(b, title, hint)
  return b
end
local function keyRow(path, title, hint) return function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(title); local b = keyButton(row, path, 150, title, hint); b:SetPoint("RIGHT", -14, 0); return b end end
-- your abilities, in the order of the key. Two lines each: what it is and when, then where it shows
local SWITCH = { { "key", "On the key" }, { "mid", "Middle" }, { "bar", "Bars" }, { "side", "Beside you" } }
local function rowsOf(row)
  local r = { l = {} }
  r.none = U.Text(row, 13, "soft"); r.none:SetPoint("TOPLEFT", 14, -8); r.none:SetPoint("RIGHT", -14, 0); r.none:SetWordWrap(true)
  function r:Read()
    local l = R.List()
    r.none:SetText("Your class has no answer of this kind to start with. What the game lights up for a talent still shows. You can add an ability of your own below."); r.none:SetShown(#l == 0)
    for i, e in ipairs(l) do
      local x = r.l[i]
      if not x then
        x = CreateFrame("Frame", nil, row); x:SetHeight(72); x:SetPoint("TOPLEFT", 0, -(i - 1) * 78); x:SetPoint("RIGHT")
        x.i = U.Icon(x, 30); x.i:SetPoint("TOPLEFT", 14, -4); x.t = U.Text(x, 13, "text", true); x.t:SetPoint("TOPLEFT", 54, -4); x.w = U.Text(x, 11, "soft"); x.w:SetPoint("TOPLEFT", 54, -21); x.w:SetPoint("RIGHT", -110, 0); x.w:SetWordWrap(false)
        local function b(right, fn, tip) local q = U.Button(x, "", 26, fn, 24); q:SetPoint("TOPRIGHT", right, -6); U.Hint(q, tip, ""); return q end
        x.x = b(-14, function() R.Change(function(z) table.remove(z, i) end) end, "Take it off the list"); U.Pic(x.x, "cross", 9, "button"):SetPoint("CENTER")
        x.d = b(-44, function() R.Change(function(z) if z[i + 1] then z[i], z[i + 1] = z[i + 1], z[i] end end) end, "Later"); U.Pic(x.d, "down", 10, "button"):SetPoint("CENTER")
        x.u = b(-74, function() R.Change(function(z) if i > 1 then z[i], z[i - 1] = z[i - 1], z[i] end end) end, "Sooner"); local up = U.Pic(x.u, "down", 10, "button"); up:SetPoint("CENTER"); up:SetTexCoord(0, 1, 1, 0)
        x.c = {}
        local at = 54
        for n, s in ipairs(SWITCH) do
          local c = U.Check(x, function() local z = R.List()[i]; return z and z[s[1]] end, function(v) R.Change(function(z) z[i][s[1]] = v end) end); c:SetPoint("TOPLEFT", at, -44); x.c[n] = c
          local t = U.Text(x, 12, "soft"); t:SetPoint("LEFT", c, "RIGHT", 6, 0); t:SetText(s[2]); at = at + 44 + math.ceil(P(t:GetStringWidth(), 50) or 50) + 14
        end
        x.s = U.Choice(x, 110, SOUNDS, function() local z = R.List()[i]; return z and z.snd end, function(v) R.Change(function(z) z[i].snd = v end); R.Sound(v) end); x.s:SetPoint("TOPRIGHT", -14, -40)
        r.l[i] = x
      end
      local m = R.Mine(e.id); local w = R.WHAT[e.id]
      x.i:SetTexture(C_Spell.GetSpellTexture(m or e.id)); x.i:SetDesaturated(not m); x.t:SetText((R.Name(e.id) or "?") .. (not m and "  |cffa6a6a6not learned|r" or "")); x.w:SetText(w and w[1] or "Whenever the game says you can use it.")
      for _, c in ipairs(x.c) do c:Read() end x.s:Read(); x.u:SetAlpha(i > 1 and 1 or 0.35); x.d:SetAlpha(i < #l and 1 or 0.35); x:Show()
    end
    for i = #l + 1, #r.l do r.l[i]:Hide() end
    r.h = #l == 0 and 56 or #l * 78
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function fillWords() local id = R.Filler(); local n = id and R.Name(id); return n and ("While nothing is lit the key does |cffffffff%s|r."):format(n) or "While nothing is lit the key does nothing." end
local function setFill(v)
  v = strtrim(v or "")
  if v == "" then A.db.fill[R.Class()] = 0; A:Changed("fill") return end
  local i = C_Spell.GetSpellInfo(tonumber(v) or v); local id = i and P(i.spellID)
  if id and R.Mine(id) then A.db.fill[R.Class()] = id; A:Changed("fill") else A:Print("you don't know a spell called " .. v .. ".") end
end
local pct = function(v) return ("%d%%"):format(v * 100 + 0.5) end
local MID = { { "slider", "mid.size", "Size", 30, 140, 1 }, { "slider", "mid.font", "Letters", 9, 30, 1 }, { "choice", "mid.word", "Word under it", WORDS }, { "toggle", "mid.click", "Can be clicked", hint = "Then it keeps that spot for the whole fight: clicks there never reach the world." } }
local SIDE = { { "slider", "side.size", "Size", 14, 64, 1 }, { "slider", "side.font", "Letters", 9, 30, 1 }, { "choice", "side.word", "Word", WORDS }, { "choice", "side.to", "Word stands", { { "right", "Right of it" }, { "left", "Left of it" } } }, { "slider", "side.most", "At most", 1, 6, 1 } }
local LOCK = { { "slider", "lock.size", "Size of the button", 24, 96, 1 }, { "slider", "lock.font", "Letters", 9, 24, 1 }, { "toggle", "lock.words", "Name and number" } }
local function own(k) return k == "mid" and MID or k == "side" and SIDE or k == "warn" and S.Warn() or LOCK end
local function on(k) return function() return A.db.show[k] end end
local function with(l, show) local o = {}; for i, x in ipairs(l) do local c = {}; for a, b in pairs(x) do c[a] = b end c.show = show; o[i] = c end return o end
local function join(...) local o = {}; for _, l in ipairs({ ... }) do if l.name then for a, b in pairs(l) do if type(a) ~= "number" then o[a] = b end end end for _, x in ipairs(l) do o[#o + 1] = x end end return o end
local function rogue() return R.Class() == "ROGUE" end
local pages = {
  { name = "Reactions", noPreview = true, { "text", "Any Second does this now, on its own icons and with its own key. What you set here rests until you switch One key off there.", show = function() return A.Yields() end },
    { "text", "In your order: the first one that is open goes first. You press, the game never lets an addon do it for you." },
    { "custom", 78, rowsOf },
    { "edit", function(v) if v ~= "" and not R.Add(v) then A:Print("that can't be added: " .. v) end end, "Add an ability", "Name", hint = "For something you can't always press. Anything else would be lit all the time." },
    { "button", function() R.Reset() end, "Back to the list you started with", "Start over" },
    { "head", "What a talent lights up" }, { "toggle", "game", "Show it too", hint = "The free or instant spells the game itself lights on your bars." }, { "choice", "gameSnd", "Sound", SOUNDS, show = function() return A.db.game end } },
  { name = "One key", noPreview = true, { "text", "Any Second does this now, on its own icons and with its own key. What you set here rests until you switch One key off there.", show = function() return A.Yields() end },
    { "text", "One key for all of your answers. It uses the first ability that is open, in your order." },
    { "custom", 40, keyRow("key", "Reaction key", "Click, then press the key. Escape takes it off. This key then does this instead of what it does now.") },
    { "text", fillWords }, { "edit", setFill, "Otherwise", "Name of a spell", hint = "What the key does while nothing is open. Empty: nothing." },
    { "text", "The order can't change during a fight. What you change then counts from the end of it." } },
  join({ name = "How it shows", { "text", "Any Second does this now, on its own icons and with its own key. What you set here rests until you switch One key off there.", show = function() return A.Yields() end }, { "toggle", "show.mid", "Big, in the middle" }, { "toggle", "show.bar", "Lit on your bars" }, { "toggle", "show.side", "Small, beside you" }, { "colour", "colour", "Colour of the light" }, { "toggle", "calm", "Steady light", hint = "No breathing: it is on or off." },
    { "button", function() if not A:Live() then A:Print("switch it on first.") return end if A.Yields() then A:Print("Any Second shows these now.") return end test = not test; paint() end, "Show examples on the screen", "Test" } },
    { { "head", "In the middle", show = on("mid") } }, with(MID, on("mid")), { { "head", "On your bars", show = on("bar") }, { "slider", "bar.glow", "Strength of the light", 0, 1, 0.05, pct, show = on("bar") }, { "toggle", "bar.line", "A line round the button", show = on("bar") } }, { { "head", "Beside you", show = on("side") } }, with(SIDE, on("side"))),
  { name = "Lockboxes", noPreview = true, inEditor = true, of = "lock",
    { "text", function() return not rogue() and "This part is for rogues." or not L.Can() and "You have not learned Pick Lock yet." or "The button is there while you carry a locked box, and rests during a fight. One tap, one box, easiest first." end },
    { "toggle", "lock.on", "Lockbox button", show = rogue }, { "custom", 40, keyRow("lock.key", "Key", "Click, then press the key. Escape takes it off. It is only taken while you carry a box you can pick; the rest of the time it does its normal job."), show = rogue },
    { "toggle", "lock.hard", "Also show boxes that are too hard", hint = "With the skill they ask for. The button can't pick those.", show = rogue }, unpack(with(LOCK, rogue)) },
  S.Page(SOUNDS),
}
-- the picture above the pages: one of each
local function preview(box)
  local m, s, b = newMid(box), CreateFrame("Frame", nil, box), CreateFrame("Frame", nil, box)
  m:SetPoint("CENTER", -150, 8); s:SetSize(30, 30); s:SetPoint("CENTER", 110, 0); b:SetSize(3 * 38, 36); b:SetPoint("CENTER", -10, 0)
  for i = 1, 3 do local p = U.Icon(b, 36); p:SetPoint("LEFT", (i - 1) * 39, 0); p:SetTexture(({ 132090, 132336, 136189 })[i]); b[i] = p end
  b.m = CreateFrame("Frame", nil, b); b.m:SetAllPoints(b[2]); b.m.halo = b.m:CreateTexture(nil, "OVERLAY"); b.m.halo:SetTexture(U.M .. "halo"); b.m.halo:SetBlendMode("ADD"); b.m.halo:SetPoint("TOPLEFT", -9, 9); b.m.halo:SetPoint("BOTTOMRIGHT", 9, -9); b.m.edge = U.Edge(b.m, "gold", 2)
  return function()
    local d, x = A.db, example()
    m:SetShown(d.show.mid); s:SetShown(d.show.side); b:SetShown(d.show.bar)
    drawMid(m, x[1]); m:SetScale(math.min(1, 84 / d.mid.size)); drawSide(s, { x[1] }); breathe(m, false); breathe(s.r[1], false); s:SetScale(math.min(1, 44 / d.side.size))
    b[2]:SetTexture(C_Spell.GetSpellTexture(x[1].id)); local r, g, bl = U.Hex(d.colour); local k = d.bar.glow; b.m.halo:SetVertexColor(r * k, g * k, bl * k); b.m.edge:Key(d.colour, d.bar.line and 1 or 0)
  end
end
local editor = { kinds = { { "mid", "Big, in the middle" }, { "side", "Beside you" }, { "lock", "Lockbox button" }, { "warn", "Stealth warning" } },
  grip = function(k, id) if k == "warn" then return id == "*" and { w = "sight.warn.size", h = "sight.warn.size" } or nil end return id == "*" and { w = k .. ".size", h = k .. ".size" } or nil end,
  parts = function(k) if k == "warn" then return { eye = { "sight.warn.eye", "sight.high" }, name = { "sight.warn.text", "sight.warn.size" }, say = { "sight.warn.text", "sight.high" } } end return k == "lock" and { n = { "lock.size" }, name = { "lock.font", "lock.words" }, why = { "lock.font" } } or { halo = { "colour", "calm" }, word = { k .. ".word", k .. ".font" }, k = { "mid.size" } } end,
  make = function(h, k) if k == "warn" then local f = S.NewWarn(h); f:SetPoint("CENTER", 0, 20); return f end if k == "lock" then return L.Make(h) end local f = k == "mid" and newMid(h) or newLine(h); f:SetPoint("CENTER"); return f end,
  size = function(k) if k == "warn" then local s = A.db.sight.warn.size; return s * 11, s * 5 end local d = A.db[k]; if k == "mid" then return d.size, d.size + 30 end return d.size + 8 + d.font * 7, d.size end,
  draw = function(f, k) if k == "warn" then S.Example(f) elseif k == "lock" then L.Example(f) elseif k == "mid" then drawMid(f, example()[1]) else drawLine(f, example()[1]) end end,
  rows = own }
A:Setup({ editor = editor, name = "Second Nature", slug = "secondnature", rev = 10, version = "0.5.1", slash = { "second", "secondnature" }, words = "test, sight", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 130,
  open = { list = true, fill = true }, mine = { key = true, ["lock.key"] = true }, check = R.Check,
  command = function(w) if w == "sight" then S.Test() return true end if w == "test" then if A.Yields() then A:Print("Any Second shows these now.") elseif A:Live() and not InCombatLockdown() then test = not test; paint() end return true end end,
  start = function()
    mid, side = newMid(UIParent), CreateFrame("Frame", nil, UIParent); side:EnableMouse(false)
    for _, f in ipairs({ mid, side }) do f:SetFrameStrata("MEDIUM"); f:Hide() end
    mid:SetSize(64, 64); side:SetSize(26, 26)
    A:Piece("mid", mid, "Reaction, big", 0, -120, { size = "mid.size", on = function() return A.db.show.mid end, placed = K.At })
    A:Piece("side", side, "Reaction, beside you", 110, 20, { size = "side.size", on = function() return A.db.show.side end }); S.Start()
  end })
