-- Keyline: events, looks and settings.
local _, A = ...
local U, K, B = A.UI, A.K, A.B
local P = A.Plain
local function bar(on, n, per, size, gap, when) return { on = on, n = n, per = per, size = size, gap = gap, when = when or "always", rest = 0, keyboard = false, fade = false, fadeT = 0.3, fight = 100, calm = 100, mount = false, tall = false, from = "tl", gapR = -1 } end
local defaults = { shape = "key", keys = "line", glow = "pulse", wash = true, grey = false, numbers = true, words = true, range = true, ranks = true, empty = false, hold = true, lock = true, down = true, tips = "calm", keysFor = "all",
  far = "d8483c", lit = "ffd75e", xp = true, xpW = 590, xpH = 10, hideXP = true, hideMenu = false, pages = { alt = 0, ctrl = 0, shift = 0, stance = true }, now = 1,
  bars = { bar(true, 12, 12, 46, 4), bar(true, 12, 12, 46, 4), bar(true, 12, 12, 46, 4), bar(true, 12, 1, 36, 4, "mouse"), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(true, 10, 10, 32, 4), bar(true, 10, 10, 32, 4) } }
local function look(id, name, about, xpW, t, pos)
  local v = { xpW = xpW, pos = pos }
  for i = 1, 12 do
    local b = t[i] or bar(false, 12, 12, 40, 4)
    for _, k in ipairs({ "on", "n", "per", "size", "gap", "when", "rest", "keyboard", "tall", "from", "gapR", "fade", "fadeT", "fight", "calm", "mount" }) do v["bars." .. i .. "." .. k] = b[k] end
  end
  return { id = id, name = name, about = about, values = v }
end
local function kb(n, size) local b = bar(true, n, 12, size, 4); b.keyboard = true; return b end
local st, pt = bar(true, 10, 10, 32, 4), bar(true, 10, 10, 32, 4)
local looks = {
  look("base", "Base", "Three rows of twelve in one block, a fourth at the right edge that shows when your mouse is there.", 596,
    { bar(true, 12, 12, 46, 4), bar(true, 12, 12, 46, 4), bar(true, 12, 12, 46, 4), bar(true, 12, 1, 36, 4, "mouse"), [11] = st, [12] = pt }, { bar1 = { 0, -486 }, bar2 = { 0, -422 }, bar3 = { 0, -358 }, bar4 = { 930, 0 }, stance = { -210, -302 }, pet = { 210, -302 }, xp = { 0, -526 } }),
  look("six", "Front six", "Six big buttons in the middle for what you press most, two blocks beside them.", 440,
    { bar(true, 6, 6, 68, 5), bar(true, 12, 4, 42, 4), bar(true, 12, 4, 42, 4), bar(true, 12, 1, 36, 4, "mouse"), [11] = st, [12] = pt }, { bar1 = { 0, -470 }, bar2 = { -325, -440 }, bar3 = { 325, -440 }, bar4 = { 930, 0 }, stance = { 0, -345 }, pet = { 0, -396 }, xp = { 0, -526 } }),
  look("keyboard", "Keyboard", "Buttons sit where the keys are on your keyboard. W, A, S and D stay open.", 640,
    { kb(12, 42), kb(11, 42), kb(8, 42), kb(10, 42), [11] = st, [12] = pt }, { bar1 = { -30, -325 }, bar2 = { -18, -384 }, bar3 = { -36, -443 }, bar4 = { -47, -502 }, stance = { -210, -272 }, pet = { 210, -272 }, xp = { 0, -534 } }),
}
local function check(db)
  for i = 1, 12 do
    if type(db.bars[i]) ~= "table" then db.bars[i] = A.Copy(defaults.bars[i]) end
    local b, d = db.bars[i], defaults.bars[i]
    for k, v in pairs(d) do if type(b[k]) ~= type(v) then b[k] = v end end
    b.n, b.per, b.size, b.gap, b.rest = A.Clamp(math.floor(b.n), 1, i > 10 and 10 or 12), A.Clamp(math.floor(b.per), 1, 12), A.Clamp(b.size, 20, 90), A.Clamp(b.gap, 0, 30), A.Clamp(b.rest, 0, 100)
    b.fadeT, b.fight, b.calm, b.gapR = A.Clamp(b.fadeT, 0, 2), A.Clamp(b.fight, 0, 100), A.Clamp(b.calm, 0, 100), A.Clamp(math.floor(b.gapR), -1, 30); if b.from ~= "tl" and b.from ~= "tr" and b.from ~= "bl" and b.from ~= "br" then b.from = "tl" end
    if b.when ~= "always" and b.when ~= "fight" and b.when ~= "mouse" and b.when ~= "target" and b.when ~= "calm" and b.when ~= "group" then b.when = "always" end
  end
end
local KEYS = { "bar1", "bar2", "bar3", "bar4", "bar5", "bar6", "bar7", "bar8", "bar9", "bar10", "stance", "pet" }
local function paintAll() for _, b in ipairs(K.all) do if b.slot then K.Paint(b) end end end
local function all(fn) for _, b in ipairs(K.all) do if b.slot and b.has and b:IsVisible() then fn(b) end end end
local function apply()
  B.Apply(A:Live()); K.Apply(A:Live())
  K.RangeAll()
  if A:Live() then paintAll(); B.StanceState(); B.PetState() end
  A:PlaceAll()
end
function A.OnRefresh() if not A:Safe("apply", apply) then paintAll() end end
function A.OnOn() A:Safe("away", function() K.Import(); B.PutAway() end) end
function A.OnOff() B.Hold(false); K.Binding(false); K.RangeAll(); A:Safe("apply", apply); if B.away then A:Print("off. The game's own bars come back after /reload.") end end
-- what you hold on the mouse. The game says so itself (SHOWGRID); looking at the mouse as well catches what it does not tell
local FITS = { spell = true, macro = true, flyout = true, mount = true, companion = true, battlepet = true, equipmentset = true, petaction = false }
local told = false
local function held()
  local kind, id = GetCursorInfo()
  kind = P(kind)
  if not kind then return false end
  if kind == "item" then return told or P(id) ~= nil and (C_Item.GetItemSpell(id) ~= nil or C_Item.IsEquippableItem(id) == true) end
  return FITS[kind] == true
end
local function look() B.Hold(held()) end
A:On("ACTIONBAR_SHOWGRID", function() told = true; look(); C_Timer.After(0, look) end)
A:On("ACTIONBAR_HIDEGRID", function() told = false; look(); C_Timer.After(0, look) end)
A:On("CURSOR_CHANGED", function() if GetCursorInfo() == nil then told = false end look() end)
A:On("PLAYER_REGEN_DISABLED", function() B.fighting = true; B.Hold(false) end)          -- (nothing can be put down in a fight; this comes just before the lock)
A:On("PLAYER_REGEN_ENABLED", function() B.fighting = nil; C_Timer.After(0, look) end)
function A.OnArrange(on) K.show = on or nil; A.OnRefresh() end

local function slotEvent(slot) slot = P(slot, 0); if slot == 0 then paintAll() else for b in pairs(K.bySlot[slot] or {}) do K.Paint(b) end end end
A:On("ACTIONBAR_SLOT_CHANGED", slotEvent)
A:On("PLAYER_ENTERING_WORLD", function() A.OnRefresh() end)
A:On("ACTIONBAR_UPDATE_COOLDOWN", function() all(K.Cool) end)
A:On("ACTIONBAR_UPDATE_USABLE", function() all(K.Usable) end)
A:On("ACTIONBAR_UPDATE_STATE", function() all(K.State) end)
A:On("ACTION_RANGE_CHECK_UPDATE", function(slot, near, checks)
  slot = P(slot); if not slot then return end
  local far = P(checks) == true and P(near) == false or nil
  for b in pairs(K.bySlot[slot] or {}) do if b.far ~= far then b.far = far; K.Line(b); K.Usable(b) end end
end)
local function glow(on) return function(id) id = P(id); if not id then return end K.litSpells[id] = on or nil; for _, b in ipairs(K.all) do if b.kind == "spell" and b.id == id then K.Lit(b, on) end end end end
A:On("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", glow(true))
A:On("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", glow(false))
A:On("SPELLS_CHANGED", function() K.ForgetRanks(); if B.built then paintAll() end end)
A:On("BAG_UPDATE_DELAYED", function() for _, b in ipairs(K.all) do if b.kind == "item" or b.kind == "macro" or b.kind == "spell" then local n = C_ActionBar.GetActionDisplayCount; b.count:SetText(n and n(b.slot) or "") end end end)
local function redraw() if A.db.now >= 11 and A.window and A.hub and not A.redrawing then A.redrawing = true; C_Timer.After(0.1, function() A.redrawing = nil; A:Fire("REFRESHED") end) end end          -- (the picture of the stance and the pet bar goes along)
A:On("UPDATE_SHAPESHIFT_FORMS", function() A:Safe("apply", apply); redraw() end)
A:On("UPDATE_SHAPESHIFT_FORM", function() B.StanceState(); redraw() end)
A:On("UPDATE_SHAPESHIFT_COOLDOWN", function() B.StanceState() end)
for _, e in ipairs({ "PET_BAR_UPDATE", "PET_BAR_UPDATE_COOLDOWN", "PET_BAR_UPDATE_USABLE" }) do A:On(e, function() B.PetState(); if e == "PET_BAR_UPDATE" then redraw() end end) end
A:OnUnit("UNIT_PET", "player", function() B.PetState(); redraw() end)
for _, e in ipairs({ "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "UPDATE_EXHAUSTION", "UPDATE_FACTION" }) do A:On(e, function() B.XP() end) end
A:On("PLAYER_REGEN_ENABLED", function() B.Fades() end)
A:On("PLAYER_REGEN_DISABLED", function() B.Fades(true); if K.binding then K.Binding(false); A:Print("a fight started: setting keys stopped.") end end)

-- ---------------------------------------------------------------- settings
local WHEN = { { "always", "Always" }, { "fight", "Only in a fight" }, { "calm", "Only outside fights" }, { "target", "In a fight or with a target" }, { "group", "In a group" }, { "mouse", "When the mouse is on it" } }
-- the list behind a bar's box in move mode: this bar, then all of them
local WHENS = { { "always", "Always" }, { "fight", "In fights" }, { "calm", "Outside fights" }, { "target", "Fight or target" }, { "group", "In a group" }, { "mouse", "Mouse on it" } }
local FROM = { { "tl", "Top left" }, { "tr", "Top right" }, { "bl", "Bottom left" }, { "br", "Bottom right" } }
local function pct(v) return ("%d%%"):format(v) end
local NAMES_ = { [11] = "Only the stances", [12] = "Only the pet bar" }
local function lastFree() for i = 1, 10 do if not A.db.bars[i].on then return i end end end
-- another bar: the next one that isn't used, in the middle of the screen
function A.AddBar()
  if InCombatLockdown() then A:Print("after the fight.") return end
  local i = lastFree(); if not i then A:Print("all ten bars are in use.") return end
  local key = "bar" .. i
  A.db.pos[key], A.db.ties[key] = { 0, 60 }, nil; A:Set("bars." .. i .. ".on", true)
  C_Timer.After(0.15, function() local p = A.pieces[key]; if A.arranging and p then A:Arrange(false, true); A:Arrange(true, true); A:PickBox(p) end end)
  return i
end
local function anyway(i)          -- (rows and buttons in a row are the same thing seen from two sides)
  local c = A.db.bars[i]
  return { function() return math.ceil(c.n / math.max(1, math.min(c.per, c.n))) end, function(v) A:Set("bars." .. i .. ".per", math.max(1, math.ceil(A.db.bars[i].n / v))) end }
end
local function every(k) return { function() return A.db.bars[1][k] end, function(v) for n = 1, 10 do A.db.bars[n][k] = v end A:Changed("bars") end } end
local function panel(i)
  local q = "bars." .. i .. "."
  local function c() return A.db.bars[i] end
  local function fades() return c().fade or c().when == "mouse" end
  local list = { top = 2, { "button", A.AddBar, "Add an action bar", hint = "Up to ten.", show = function() return lastFree() ~= nil end }, { "button", function() K.Quick() end, "Quick keybinds", hint = "Everything but the bars fades away. Point at a button and press a key." },
    { "head", i > 10 and NAMES_[i] or "Only bar " .. i }, { "slider", q .. "n", "How many buttons", 1, i > 10 and 10 or 12, 1 }, { "slider", { function() return anyway(i)[1]() end, function(v) anyway(i)[2](v) end }, "Rows", 1, i > 10 and 10 or 12, 1, show = function() return not c().keyboard and not c().tall end }, { "slider", { function() return anyway(i)[1]() end, function(v) anyway(i)[2](v) end }, "Columns", 1, i > 10 and 10 or 12, 1, show = function() return not c().keyboard and c().tall end },
    { "choice", { function() return c().tall and "v" or "h" end, function(v) if (v == "v") ~= c().tall then A:Set(q .. "tall", v == "v") end end }, "Lies", { { "h", "Across" }, { "v", "Up and down" } }, show = function() return not c().keyboard end }, { "choice", q .. "from", "Starts at", FROM, show = function() return not c().keyboard end },
    { "slider", q .. "size", "Size", 20, 90, 1 }, { "slider", q .. "gap", "Space between", 0, 30, 1 }, { "slider", q .. "gapR", "Space between rows", -1, 30, 1, function(v) return v < 0 and "same" or tostring(v) end, show = function() return not c().keyboard end },
    { "head", "When you see it" }, { "choice", q .. "when", "Shown", WHENS }, { "slider", q .. "fight", "Strength in fights", 0, 100, 5, pct }, { "slider", q .. "calm", "Strength outside fights", 0, 100, 5, pct }, { "toggle", q .. "fade", "Fade away without the mouse", show = function() return c().when ~= "mouse" end },
    { "slider", q .. "rest", "What stays of it then", 0, 100, 5, pct, show = fades }, { "slider", q .. "fadeT", "How slowly it fades", 0, 2, 0.1, function(v) return ("%.1f s"):format(v) end, show = fades }, { "toggle", q .. "mount", "Gone while you ride" } }
  if i <= 4 then table.insert(list, 10, { "toggle", q .. "keyboard", "Like the keyboard" }) end
  if i <= 10 then
    list[#list + 1] = { "head", "Copy or remove this bar" }
    list[#list + 1] = { "button", function() local me = A.Copy(c()); for n = 1, 10 do if n ~= i then local on, m = A.db.bars[n].on, A.db.bars[n].n; for k, v in pairs(me) do A.db.bars[n][k] = v end A.db.bars[n].on, A.db.bars[n].n, A.db.bars[n].keyboard = on, m, false end end A:Changed("bars") end, "All bars like this one", hint = "Size, space, rows, fading. Not how many buttons." }
    list[#list + 1] = { "button", function() A:Set(q .. "on", false); C_Timer.After(0.15, function() if A.arranging then A:Arrange(false, true); A:Arrange(true, true) end end) end, "Take this bar away", hint = "Its spells stay on it. Add an action bar brings it back." }
  end
  for _, o in ipairs({ { "head", "The look of all bars" },
    { "slider", every("size"), "Size of all bars", 20, 90, 1 }, { "slider", every("gap"), "Space in all bars", 0, 30, 1 }, { "choice", "shape", "Shape", { { "key", "Key" }, { "square", "Square" }, { "rounded", "Rounded" }, { "circle", "Circle" }, { "six", "Six sides" }, { "cut", "Cut corners" } } }, { "choice", "keys", "The key", { { "line", "On a line" }, { "corner", "In the corner" }, { "none", "Hidden" } } },
    { "toggle", "empty", "Show empty buttons" }, { "toggle", "words", "Names of macros" }, { "toggle", "numbers", "Seconds on cooldowns" }, { "toggle", "lock", "Hold Shift to move a spell" } }) do list[#list + 1] = o end
  return list
end
local NAMES = A.Copy(B.NAMES); NAMES[11], NAMES[12] = "Stances", "Pet"
local function path(k) return "bars." .. A.db.now .. "." .. k end
local function opt(kind, key, label, ...)
  local r = { ... }
  return { line = { kind, { function() return A:Get(path(key)) end, function(v) A:Set(path(key), v) end }, label, r[1], r[2], r[3], r[4], show = r[5] }, "custom", 40, function(row)
    local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(label)
    local function get() return A:Get(path(key)) end
    local function set(v) A:Set(path(key), v) end
    local c = kind == "toggle" and U.Check(row, get, set) or kind == "choice" and U.Choice(row, 210, r[1], get, set) or U.Slider(row, 250, r[1], r[2], r[3], get, set, r[4])
    c:SetPoint("RIGHT", -14, 0); return c
  end, show = r[5] }
end
local function pick(row)
  local r = { b = {} }
  for i = 1, 12 do local b = U.Button(row, i <= 10 and tostring(i) or NAMES[i], i <= 10 and 40 or 72, function() A.db.now = i; A:Changed("now") end); b:SetPoint("LEFT", i <= 10 and 14 + (i - 1) * 45 or 14 + 450 + (i - 11) * 77, 0); r.b[i] = b end
  function r:Read() for i, b in ipairs(r.b) do b:Mark(i == A.db.now); b:SetAlpha(A.db.bars[i].on and 1 or 0.55) end end
  return r
end
local PAGES = { { 0, "Nothing" }, { 2, "Bar 9" }, { 3, "Bar 4" }, { 4, "Bar 5" }, { 5, "Bar 3" }, { 6, "Bar 2" } }
local pages = {
  { name = "Bars", covered = true, { line = { "choice", { function() return A.db.now end, function(v) A.db.now = v; A:Changed("now") end }, "Which bar", function() local o = {}; for i, n in ipairs(NAMES) do o[i] = { i, n } end return o end }, "custom", 42, pick }, opt("toggle", "on", "Use this bar"), opt("slider", "n", "Buttons", 1, 12, 1), opt("slider", "per", "Buttons in a row", 1, 12, 1), opt("slider", "size", "Size", 20, 90, 1), opt("slider", "gap", "Space between", 0, 20, 1),
    opt("slider", "gapR", "Space between rows", -1, 30, 1, function(v) return v < 0 and "the same" or tostring(v) end), opt("toggle", "tall", "Upright: fills downwards first"), opt("choice", "from", "Starts at", FROM),
    opt("choice", "when", "Shows", WHEN), opt("slider", "fight", "Strength in fights", 0, 100, 5, pct), opt("slider", "calm", "Strength outside fights", 0, 100, 5, pct), opt("toggle", "fade", "Fade away while the mouse isn't on it"), opt("slider", "rest", "What stays of it then", 0, 100, 5, pct, function() local c = A.db.bars[A.db.now]; return c.fade or c.when == "mouse" end), opt("slider", "fadeT", "How slowly it fades", 0, 2, 0.1, function(v) return ("%.1f s"):format(v) end, function() local c = A.db.bars[A.db.now]; return c.fade or c.when == "mouse" end), opt("toggle", "mount", "Gone while you ride"), { "button", function() A.AddBar() end, "Another action bar", "Add", show = function() return lastFree() ~= nil end }, opt("toggle", "keyboard", "Lay it out like the keyboard", nil, nil, nil, nil, function() return A.db.now <= 4 end) },
  { name = "Buttons", { "choice", "shape", "Shape", { { "key", "Key" }, { "square", "Square" }, { "rounded", "Rounded" }, { "circle", "Circle" }, { "six", "Six sides" }, { "cut", "Cut corners" } } },
    { "choice", "keys", "The key", { { "line", "On a line under the icon" }, { "corner", "In the corner" }, { "none", "Hidden" } } }, { "choice", "glow", "A spell that lights up", { { "pulse", "Pulses" }, { "steady", "Glows" }, { "line", "Only its key line" } } },
    { "toggle", "range", "Red when it is too far" }, { "toggle", "wash", "Colour the whole icon as well", hint = "Red when too far, blue without the mana, rage or energy." }, { "toggle", "numbers", "Seconds on cooldowns" }, { "toggle", "grey", "Grey while it comes back" },
    { "toggle", "ranks", "Star on spells you know in a higher rank", hint = "Handy after a visit to the trainer. Leave it off if you use low ranks on purpose." }, { "button", function() K.UpgradeRanks(); A:Changed("ranks") end, "Put the newest ranks on my bars", "Do it" },
    { "toggle", "words", "Names of macros" }, { "toggle", "empty", "Show empty buttons" }, { "toggle", "hold", "Light up every place while I hold something", hint = "A spell, an item or a macro on the mouse. Faded and hidden bars show as well." }, { "colour", "far", "Colour for too far", adv = true }, { "colour", "lit", "Colour for lit up", adv = true } },
  { name = "Keys", { "text", "Press Set my keys, point at any button and press the key you want for it. A key that was in use moves over, and you can undo it. Keyline starts with the keys you already have." }, { "button", function() K.Quick() end, "Set my keys", "Start" },
    { "choice", "keysFor", "The keys are for", { { "all", "All my characters" }, { "me", "This character" } } }, { "toggle", "down", "Cast when the key goes down" }, { "toggle", "lock", "Hold Shift to move a spell" },
    { "head", "Bar 1 turns to another page" }, { "toggle", "pages.stance", "By stance, form and stealth" }, { "choice", "pages.shift", "While you hold Shift", PAGES }, { "choice", "pages.ctrl", "While you hold Ctrl", PAGES }, { "choice", "pages.alt", "While you hold Alt", PAGES } },
  { name = "The rest", { "toggle", "xp", "Experience line", hint = "At 60 it shows the faction you follow." }, { "slider", "xpW", "Its length", 100, 1600, 10, show = function() return A.db.xp end }, { "slider", "xpH", "Its height", 3, 30, 1, show = function() return A.db.xp end },
    { "choice", "tips", "Tooltips", { { "always", "Always" }, { "calm", "Not in a fight" }, { "none", "Never" } } }, { "toggle", "hideXP", "Hide the game's experience bar", hint = "Counts after /reload.", show = function() return not A.hub.collective end }, { "toggle", "hideMenu", "Hide the game's menu buttons and bags", hint = "Counts after /reload.", show = function() local c = A.hub.addons.thecollective; return not (c and c.db and c.db.on) end } },
}
local function preview(box)
  local b, pics = {}, { 136048, 135826, 132333, 136026, 135990, 132179, 136105, 136075, 136052, 135963, 132316, 132337 }
  for i = 1, 24 do b[i] = CreateFrame("Frame", nil, box); K.Dress(b[i]) end
  local KEY = { "1", "2", "3", "4", "5", "6", "SHIFT-1", "SHIFT-2", "SHIFT-3", "Q", "E", "BUTTON4" }
  local none = U.Text(box, 13, "soft"); none:SetPoint("CENTER")
  return function()
    local c = A.db.bars[A.db.now]
    -- the stance bar and the pet bar: what is really on them now
    local real = A.db.now == 11 and {} or A.db.now == 12 and {} or nil
    if A.db.now == 11 then for i = 1, GetNumShapeshiftForms() or 0 do local pic, on = GetShapeshiftFormInfo(i); real[i] = { pic, A.Plain(on) == true, (GetBindingKey("SHAPESHIFTBUTTON" .. i)) } end
    elseif A.db.now == 12 and UnitExists("pet") then for i = 1, 10 do local name, pic, token, on, _, auto = GetPetActionInfo(i); if type(name) ~= "nil" then real[#real + 1] = { A.Plain(token) and A.Plain(pic) and rawget(_G, pic) or pic, A.Plain(on) == true, (GetBindingKey("BONUSACTIONBUTTON" .. i)), A.Plain(auto) == true } end end end
    none:SetShown(real ~= nil and #real == 0); none:SetText(A.db.now == 11 and "This character has no stances or forms." or "You have no pet out. Its bar shows here as soon as you do.")
    if real and #real == 0 then for _, x in ipairs(b) do x:Hide() end return end          -- (nothing to draw; the game gives an error when something is divided by nothing)
    local n = real and #real or c.n; local per = math.max(1, math.min(c.per, n))
    local rows = math.max(1, math.ceil(n / per))
    local tall = c.size * (A.db.keys == "line" and 1.3 or 1) + c.gap
    if per < 4 then per = math.min(n, 12); rows = 1 end                    -- (a tall bar lies down in the picture)
    local k = math.min(1.2, ((box:GetWidth() or 700) - 40) / (per * (c.size + c.gap)), ((box:GetHeight() or 130) - 16) / (rows * tall))
    for i, x in ipairs(b) do
      x:SetShown(i <= n)
      if i <= n then
        local s = c.size * k
        K.Size(x, s, s); x:SetSize(s, x.tall); x:ClearAllPoints()
        x:SetPoint("TOPLEFT", box, "CENTER", ((i - 1) % per - per / 2) * (s + c.gap * k), rows * tall * k / 2 - math.floor((i - 1) / per) * tall * k)
        x.icon:SetTexture(pics[(i - 1) % 12 + 1]); x.icon:Show(); K.ShowKey(x, KEY[(i - 1) % 12 + 1])
        x.far, x.lit, x.on = i == 3 or nil, i == 5 or nil, i == 1 or nil
        K.Lit(x, i == 5); x.icon:SetVertexColor(U.Hex(i == 3 and A.db.wash and A.db.far or i == 7 and A.db.wash and "6f8fd8" or "ffffff"))
        if i == 4 then x.cd:SetCooldown(GetTime() - 3, 11) else x.cd:Clear() end
        x.icon:SetDesaturated(i == 4 and A.db.grey); x.up:SetShown(i == 6 and A.db.ranks); x.n:SetText(i == 8 and "12" or "")
        if real then          -- (nothing made up here)
          local r = real[i]; x.icon:SetTexture(r[1]); K.ShowKey(x, r[3]); x.far, x.lit, x.on = nil, nil, r[2] or nil; K.Lit(x, r[4] == true); K.Line(x); x.icon:SetVertexColor(1, 1, 1); x.icon:SetDesaturated(false); x.cd:Clear(); x.up:Hide(); x.n:SetText("")
        end
      end
    end
  end
end
local function now() return A.db.bars[A.db.now] end
local function barSize() local p = "bars." .. A.db.now .. ".size"; return { function() return A:Get(p) end, function(v) A:Set(p, v) end, 20, 90 } end
local editor = { grip = function(_, id) if id == "*" then local g = barSize(); return { w = g, h = g } end end, parts = { key = { "keys", "range", "far" }, line = { "keys", "glow", "lit", "range", "far" }, n = { "numbers" }, word = { "words" }, up = { "ranks" }, halo = { "glow", "lit" } }, kinds = { { "button", "Button" } }, make = function(h) local f = CreateFrame("Frame", nil, h); f:SetPoint("CENTER"); K.Dress(f); return f end, size = function() return now().size, now().size * 1.35 end,
  draw = function(x) K.Size(x, now().size, now().size); x:SetSize(now().size, x.tall); x.icon:SetTexture(136048); x.icon:Show(); K.ShowKey(x, "SHIFT-1"); x.lit = true; K.Lit(x, true); x.up:Show(); x.n:SetText("12"); x.word:SetText("Macro") end,
  rows = function() return { { "choice", "shape", "Shape", { { "key", "Key" }, { "square", "Square" }, { "rounded", "Rounded" }, { "circle", "Circle" }, { "six", "Six sides" }, { "cut", "Cut corners" } } }, { "choice", "keys", "Keys", { { "line", "On a line" }, { "corner", "In the corner" }, { "none", "Not shown" } } }, { "slider", "bars.1.size", "Size of bar 1", 20, 90, 1 }, { "toggle", "ranks", "Star for a higher rank" } } end }
A:Setup({ editor = editor, name = "Keyline", slug = "keyline", rev = 11, version = "0.4.6", rivals = { "EllesmereUIActionBars", "Bartender4", "Dominos", "ElvUI" }, slash = { "keyline", "kl" }, words = "keys", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 140, check = check,
  command = function(word) if word == "keys" then if K.binding then K.Binding(false) else K.Quick() end; return true end end,
  start = function()
    A:Safe("build", function()
      B.Build()
      for i, key in ipairs(KEYS) do
        local at = looks[1].values.pos[key] or { 0, -200 + i * 30 }
        A:Piece(key, B.Set(i), NAMES[i], at[1], at[2], { panel = function() return panel(i) end, size = "bars." .. i .. ".size", on = function() return B.Set(i).used end })
        A.limits["bars." .. i .. ".size"] = { 20, 90 }
      end
      A:Piece("xp", B.xp, "Experience", 0, -526, { on = function() return A.db.xp end, size = "xpW", free = { "xpW", "xpH" }, keep = { "xp" }, resize = function(w, h) B.xp:SetSize(w, h) end })
    end)
  end })
