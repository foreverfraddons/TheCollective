-- Keyline: events, looks and settings.
local _, A = ...
local U, K, B = A.UI, A.K, A.B
local P = A.Plain
local function bar(on, n, per, size, gap, when) return { on = on, n = n, per = per, size = size, gap = gap, when = when or "always", rest = 0, keyboard = false } end
local defaults = { shape = "key", keys = "line", glow = "pulse", wash = true, grey = false, numbers = true, words = true, range = true, ranks = true, empty = false, lock = true, down = true, tips = "calm", keysFor = "all",
  far = "d8483c", lit = "ffd75e", xp = true, xpW = 590, xpH = 10, hideXP = true, hideMenu = false, pages = { alt = 0, ctrl = 0, shift = 0, stance = true }, now = 1,
  bars = { bar(true, 12, 12, 46, 4), bar(true, 12, 12, 46, 4), bar(true, 12, 12, 46, 4), bar(true, 12, 1, 36, 4, "mouse"), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(false, 12, 12, 40, 4), bar(true, 10, 10, 32, 4), bar(true, 10, 10, 32, 4) } }
local function look(id, name, about, xpW, t, pos)
  local v = { xpW = xpW, pos = pos }
  for i = 1, 12 do
    local b = t[i] or bar(false, 12, 12, 40, 4)
    for _, k in ipairs({ "on", "n", "per", "size", "gap", "when", "rest", "keyboard" }) do v["bars." .. i .. "." .. k] = b[k] end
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
    if b.when ~= "always" and b.when ~= "fight" and b.when ~= "mouse" and b.when ~= "target" then b.when = "always" end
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
function A.OnOff() K.Binding(false); K.RangeAll(); A:Safe("apply", apply); if B.away then A:Print("off. The game's own bars come back after /reload.") end end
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
A:On("UPDATE_SHAPESHIFT_FORMS", function() A:Safe("apply", apply) end)
A:On("UPDATE_SHAPESHIFT_FORM", function() B.StanceState() end)
A:On("UPDATE_SHAPESHIFT_COOLDOWN", function() B.StanceState() end)
for _, e in ipairs({ "PET_BAR_UPDATE", "PET_BAR_UPDATE_COOLDOWN", "PET_BAR_UPDATE_USABLE" }) do A:On(e, function() B.PetState() end) end
A:OnUnit("UNIT_PET", "player", function() B.PetState() end)
for _, e in ipairs({ "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "UPDATE_EXHAUSTION", "UPDATE_FACTION" }) do A:On(e, function() B.XP() end) end
A:On("PLAYER_REGEN_DISABLED", function() if K.binding then K.Binding(false); A:Print("a fight started: setting keys stopped.") end end)

-- ---------------------------------------------------------------- settings
local WHEN = { { "always", "Always" }, { "fight", "Only in a fight" }, { "target", "In a fight or with a target" }, { "mouse", "When the mouse is on it" } }
local NAMES = A.Copy(B.NAMES); NAMES[11], NAMES[12] = "Stances", "Pet"
local function path(k) return "bars." .. A.db.now .. "." .. k end
local function opt(kind, key, label, ...)
  local r = { ... }
  return { "custom", 40, function(row)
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
  { name = "Bars", { "custom", 42, pick }, opt("toggle", "on", "Use this bar"), opt("slider", "n", "Buttons", 1, 12, 1), opt("slider", "per", "Buttons in a row", 1, 12, 1), opt("slider", "size", "Size", 20, 90, 1), opt("slider", "gap", "Space between", 0, 20, 1),
    opt("choice", "when", "Shows", WHEN), opt("slider", "rest", "Strength while your mouse is away", 0, 100, 5, function(v) return v .. "%" end, function() return A.db.bars[A.db.now].when == "mouse" end), opt("toggle", "keyboard", "Lay it out like the keyboard", nil, nil, nil, nil, function() return A.db.now <= 4 end) },
  { name = "Buttons", { "choice", "shape", "Shape", { { "key", "Key" }, { "square", "Square" }, { "rounded", "Rounded" }, { "circle", "Circle" }, { "six", "Six sides" }, { "cut", "Cut corners" } } },
    { "choice", "keys", "The key", { { "line", "On a line under the icon" }, { "corner", "In the corner" }, { "none", "Hidden" } } }, { "choice", "glow", "A spell that lights up", { { "pulse", "Pulses" }, { "steady", "Glows" }, { "line", "Only its key line" } } },
    { "toggle", "range", "Red when it is too far" }, { "toggle", "wash", "Colour the whole icon as well", hint = "Red when too far, blue without the mana, rage or energy." }, { "toggle", "numbers", "Seconds on cooldowns" }, { "toggle", "grey", "Grey while it comes back" },
    { "toggle", "ranks", "Star on spells you know in a higher rank", hint = "Handy after a visit to the trainer. Leave it off if you use low ranks on purpose." }, { "button", function() K.UpgradeRanks(); A:Changed("ranks") end, "Put the newest ranks on my bars", "Do it" },
    { "toggle", "words", "Names of macros" }, { "toggle", "empty", "Show empty buttons" }, { "colour", "far", "Colour for too far", adv = true }, { "colour", "lit", "Colour for lit up", adv = true } },
  { name = "Keys", { "text", "Press Set my keys, point at any button and press the key you want for it. A key that was in use moves over, and you can undo it. Keyline starts with the keys you already have." }, { "button", function() K.Binding(true) end, "Set my keys", "Start" },
    { "choice", "keysFor", "The keys are for", { { "all", "All my characters" }, { "me", "This character" } } }, { "toggle", "down", "Cast when the key goes down" }, { "toggle", "lock", "Hold Shift to move a spell" },
    { "head", "Bar 1 turns to another page" }, { "toggle", "pages.stance", "By stance, form and stealth" }, { "choice", "pages.shift", "While you hold Shift", PAGES }, { "choice", "pages.ctrl", "While you hold Ctrl", PAGES }, { "choice", "pages.alt", "While you hold Alt", PAGES } },
  { name = "The rest", { "toggle", "xp", "Experience line", hint = "At 60 it shows the faction you follow." }, { "slider", "xpW", "Its length", 100, 1600, 10, show = function() return A.db.xp end }, { "slider", "xpH", "Its height", 3, 30, 1, show = function() return A.db.xp end },
    { "choice", "tips", "Tooltips", { { "always", "Always" }, { "calm", "Not in a fight" }, { "none", "Never" } } }, { "toggle", "hideXP", "Hide the game's experience bar", hint = "Counts after /reload." }, { "toggle", "hideMenu", "Hide the game's menu buttons and bags", hint = "Counts after /reload." } },
}
local function preview(box)
  local b, pics = {}, { 136048, 135826, 132333, 136026, 135990, 132179, 136105, 136075, 136052, 135963, 132316, 132337 }
  for i = 1, 24 do b[i] = CreateFrame("Frame", nil, box); K.Dress(b[i]) end
  local KEY = { "1", "2", "3", "4", "5", "6", "SHIFT-1", "SHIFT-2", "SHIFT-3", "Q", "E", "BUTTON4" }
  return function()
    local c = A.db.bars[A.db.now]
    local n, per = c.n, math.min(c.per, c.n)
    local rows = math.ceil(n / per)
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
      end
    end
  end
end
A:Setup({ name = "Keyline", slug = "keyline", rev = 2, version = "0.1.1", rivals = { "EllesmereUIActionBars", "Bartender4", "Dominos", "ElvUI" }, slash = { "keyline", "kl" }, words = "keys", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 140, check = check,
  command = function(word) if word == "keys" then K.Binding(not K.binding); return true end end,
  start = function()
    A:Safe("build", function()
      B.Build()
      for i, key in ipairs(KEYS) do
        local at = looks[1].values.pos[key] or { 0, -200 + i * 30 }
        A:Piece(key, B.Set(i), NAMES[i], at[1], at[2], { size = "bars." .. i .. ".size", on = function() return B.Set(i).used end })
        A.limits["bars." .. i .. ".size"] = { 20, 90 }
      end
      A:Piece("xp", B.xp, "Experience", 0, -526, { on = function() return A.db.xp end })
    end)
  end })
