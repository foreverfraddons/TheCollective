-- Baseline: the line, the one button and the list; the raid list at a ready check; settings.
local _, A = ...
local U, C = A.UI, A.C
local P = A.Plain
local home, list, raid, busy, checking = nil, nil, nil, false, false
local MOST = 16
local WHERES = { { "world", "World" }, { "dungeon", "Dungeon" }, { "raid", "Raid" } }
local KINDS = { { "own", "Your own buffs" }, { "weapon", "Oils, stones, poisons" }, { "food", "Food" }, { "elixir", "Elixirs" }, { "flask", "Flasks" } }
local defaults = { style = "line", marks = true, names = false, size = 40, w = 320, soon = 5, low = 5, group = true, pet = true, quiet = true, raidList = true, green = 2, lane = { on = true, help = true, word = true, bar = true, calm = false, left = false, when = "target", size = 34, time = 0.9, lineH = 3, lineR = -1, lineRound = false, lineOwn = false, lineColour = "e0a87f", glow = 0, glowSize = 10, glowColour = "f0c060" }, own = {}, spells = {}, items = {}, skip = {}, order = {},
  where = { own = { world = true, dungeon = true, raid = true }, weapon = { world = true, dungeon = true, raid = true }, food = { world = true, dungeon = true, raid = true }, elixir = { world = false, dungeon = true, raid = true }, flask = { world = false, dungeon = false, raid = true } } }
local function look(id, name, about, style, marks, names, size) return { id = id, name = name, about = about, values = { style = style, marks = marks, names = names, size = size } } end
local looks = {
  look("line", "The line", "What is up is a small mark on a thin line. What is missing stands up.", "line", true, false, 40), look("bare", "Bare line", "Only what is missing or running out, with its name.", "line", false, true, 40),
  look("one", "One button", "Only the next thing to do. Keep clicking the same spot until all is set.", "one", false, true, 52), look("list", "The list", "Rows with words at the side.", "list", false, true, 26),
}
local function check(db)
  A.H.Check(db)
  if not db.lane.lineRound then db.lane.lineRound = true; if db.lane.lineR == 0 then db.lane.lineR = -1 end end          -- (0.4.2 and before: square unless you chose; now as round as everything else)
  local o = {}
  for _, t in ipairs(db.items) do if type(t) == "table" and type(t.id) == "number" and (t.kind == "food" or t.kind == "elixir" or t.kind == "flask" or t.kind == "weapon") then o[#o + 1] = { id = t.id, kind = t.kind, hand = t.hand == 17 and 17 or t.kind == "weapon" and 16 or nil } end end
  db.items = o
  for k in pairs(db.skip) do db.skip[k] = nil end                  -- (skipping lasts until the next fight, never longer)
  for i = #db.spells, 1, -1 do if type(db.spells[i]) ~= "number" then table.remove(db.spells, i) end end
end

-- ---------------------------------------------------------------- one entry: a picture that can be clicked. real = a protected button
local function newCell(parent, real, i)
  local b = CreateFrame("Button", real and "BaselineButton" .. i or nil, parent, real and "SecureActionButtonTemplate" or nil)
  b.icon = U.Icon(b, 40); b.icon:SetPoint("BOTTOMLEFT"); b.edge = U.Edge(b, "foot", 1)
  b.n = U.WorldText(b, 13, "text", true); b.name = U.WorldText(b, 11, "text"); b.t = U.WorldText(b, 11, "gold", true)
  A:Part(b, "n", "How many lack it", b.n, { text = true }); A:Part(b, "name", "Name", b.name, { text = true }); A:Part(b, "t", "Time left", b.t, { text = true })
  if real then
    b:RegisterForClicks("AnyDown", "AnyUp")
    b:SetScript("PostClick", function(_, btn, down) if btn == "RightButton" and not down and b.e then A.db.skip[b.e.key] = true; A:Print(b.e.name .. ": left out until after the next fight."); A.Soon() end end)
    b:SetScript("OnEnter", function()
      local e = b.e; if not e then return end
      GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText(e.name, U.Hex(U.c.gold))
      if e.have == 0 then GameTooltip:AddLine("None left in your bags.", U.Hex(U.c.bad)) elseif e.have then GameTooltip:AddLine("You carry " .. e.have .. ".", 1, 1, 1) end
      if e.n and e.n > 0 then local who = {}; for k = 1, math.min(#e.who, 8) do who[k] = P((UnitName(e.who[k])), "?") end GameTooltip:AddLine(e.n .. " without: " .. table.concat(who, ", ") .. (#e.who > 8 and "..." or ""), 1, 1, 1, true) end
      if e.dark and e.dark > 0 then GameTooltip:AddLine(e.dark .. " too far away to check.", U.Hex(U.c.soft)) end
      GameTooltip:AddLine("Click: put it on. Right-click: not now.", U.Hex(U.c.soft)); GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end
  return b
end
local function act(b, e)
  b:SetAttribute("type1", nil); b:SetAttribute("spell", nil); b:SetAttribute("item", nil); b:SetAttribute("target-slot", nil); b:SetAttribute("unit", nil)
  if e.spell then b:SetAttribute("type1", "spell"); b:SetAttribute("spell", e.spell); b:SetAttribute("unit", e.unit or "player")
  elseif e.item and (e.have or 0) > 0 then b:SetAttribute("type1", "item"); b:SetAttribute("item", "item:" .. e.item); if e.slot then b:SetAttribute("target-slot", e.slot) end end
end
local function dressCell(b, e, size, h, names, right)
  b:SetSize(size, h); b.icon:SetSize(size, h); b.icon:SetTexCoord(0.08, 0.92, 0.5 - 0.42 * h / size, 0.5 + 0.42 * h / size)
  b.icon:SetTexture(e.icon); b.icon:SetDesaturated(e.have == 0); b.icon:SetAlpha(e.have == 0 and 0.5 or 1)
  b.edge:Key(e.state == "gone" and "accent" or e.state == "soon" and "gold" or "foot")
  b.n:ClearAllPoints(); b.n:SetPoint("BOTTOMRIGHT", b.icon, -1, 1); b.n:SetText(e.n and e.n > 0 and e.n or e.have == 0 and "0" or "")
  b.t:ClearAllPoints(); b.t:SetText(e.state == "soon" and U.Time(e.left) or "")
  b.name:ClearAllPoints(); b.name:SetText(names and e.name or ""); b.name:SetWidth(0)
  if right then b.name:SetPoint("LEFT", b.icon, "RIGHT", 7, 0); b.t:SetPoint("LEFT", b.name, "RIGHT", 6, 0) else b.name:SetPoint("TOP", b.icon, "BOTTOM", 0, -10); b.t:SetPoint("BOTTOM", b.icon, "TOP", 0, 2) end
  A:Fit(b, "cell", size / 40)
end
-- draws the entries into f; make(i) hands out a cell. Used by the real one and by the settings picture.
local function draw(f, all, make, set)
  local d = A.db
  local up, standing, n = 0, {}, 0
  for _, e in ipairs(all) do if e.state == "ok" then up = up + 1 else standing[#standing + 1] = e end end
  table.sort(standing, function(a, b) local x, y = (a.have == 0 and 2 or 0) + (a.state == "soon" and 1 or 0), (b.have == 0 and 2 or 0) + (b.state == "soon" and 1 or 0); return x < y end)
  local style = d.style
  if style == "one" then for i = #standing, 2, -1 do standing[i] = nil end end
  f.line:SetShown(style == "line"); f.word:SetShown(style ~= "list" or #standing == 0)
  A.L.Line(f.line, #standing == 0 and "good" or nil, 0.9)
  f.word:SetText(#standing == 0 and "All set" or ""); U.Wear(f.word, "good")
  local marks = 0
  if style == "line" and d.marks and #standing > 0 then
    for i = 1, up do local m = f.marks[i] or U.Pic(f, "diamond", 8, "good", "OVERLAY"); f.marks[i] = m; m:ClearAllPoints(); m:SetPoint("CENTER", f.line, "LEFT", 10 + (i - 1) * 13, 0); m:Show() end
    marks = up
  end
  for i = marks + 1, #f.marks do f.marks[i]:Hide() end
  local w = style == "line" and d.w or style == "list" and 230 or d.size
  f:SetSize(w, style == "list" and math.max(1, math.min(#standing, MOST)) * (d.size + 5) or d.size + 4)
  f.line:SetWidth(d.w)
  for i = 1, math.min(#standing, MOST) do
    local e = standing[i]
    local b = make(i)
    n = i
    local h = style == "line" and e.state == "soon" and math.floor(d.size / 2) or d.size
    dressCell(b, e, d.size, h, d.names, style == "list")
    b:ClearAllPoints()
    if style == "list" then b:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(i - 1) * (d.size + 5)) elseif style == "one" then b:SetPoint("BOTTOM", f, "BOTTOM", 0, 2)
    else local gap = d.names and math.max(d.size + 26, 70) or d.size + 6; b:SetPoint("BOTTOM", f, "BOTTOM", (i - (math.min(#standing, MOST) + 1) / 2) * gap + (marks > 0 and math.min(marks * 6, 40) or 0), 4) end          -- (never to the line itself: the game refuses to hang a protected button on a drawing)
    set(b, e)
  end
  return n, #standing
end
local function newHome(parent)
  local f = CreateFrame("Frame", nil, parent)
  f.line = f:CreateTexture(nil, "ARTWORK"); f.line:SetPoint("BOTTOM", 0, 0); A.L.Line(f.line, nil, 0.9); f.word = U.WorldText(f, 14, "good", true); f.word:SetPoint("BOTTOM", f.line, "TOP", 0, 6); f.marks = {}
  return f
end

-- ---------------------------------------------------------------- when it shows
local cells = {}
local function calmTime()
  if checking then return false end
  local d = A.db
  if P(UnitIsDeadOrGhost("player"), false) then return true end
  if d.quiet and (IsResting() or IsMounted() or UnitOnTaxi and UnitOnTaxi("player")) then return true end
  return false
end
local nextJob
local function paint()
  busy = false
  if InCombatLockdown() or not home then return end
  if A.arranging then
    home.done = nil; home:Show(); draw(home, A.Fake(), function(i) return cells[i] end, function(b, e) b.e = nil; b:Show() end); return
  end
  local all = A:Live() and not calmTime() and C.List() or nil
  nextJob = A:Stop(nextJob)
  if not all then
    -- the game hides buffs here right now: a grey line, never "missing"
    local dark = A:Live() and not calmTime() and not C.May()
    for _, b in ipairs(cells) do b:Hide() end
    home.done = nil; home:SetShown(dark or false); if dark then home:SetSize(A.db.w, 20); home.line:SetWidth(A.db.w); home.line:Show(); A.L.Line(home.line, "soft", 0.5); home.word:Show(); home.word:SetText("Can't check here"); U.Wear(home.word, "soft"); for _, m in ipairs(home.marks) do m:Hide() end end
    return
  end
  local n, missing = draw(home, all, function(i) return cells[i] end, function(b, e) b.e = e; act(b, e); b:Show() end)
  for i = n + 1, MOST do cells[i]:Hide(); cells[i].e = nil end
  if missing > 0 then home.done = nil; home:Show()
  elseif home:IsShown() and not home.done then home.done = true; C_Timer.After(A.db.green, function() if home.done and not A.arranging then A:Safe("hide", function() home:Hide() end) end end)
  elseif not home.done then home:Hide() end
  -- one alarm for the next thing that gets close to running out, no clock in between
  local soonest
  for _, e in ipairs(all) do if type(e.left) == "number" then local t = e.left - A.db.soon * 60; if t < 0 then t = 20 end if not soonest or t < soonest then soonest = t end end end
  if soonest then nextJob = A:Every(math.max(soonest, 1) + 0.5, function() nextJob = A:Stop(nextJob); paint() end) end
end
function A.Soon() if busy then return end busy = true; C_Timer.After(0.15, function() if A:Live() or A.arranging then paint() else busy = false end end) end
function A.Fake()
  return { { key = "a", name = "Fortitude", icon = 135987, left = 3000, state = "ok" }, { key = "b", name = "Shield", icon = 136051, left = 500, state = "ok" }, { key = "c", name = "Food", icon = 134062, state = "gone", have = 12 }, { key = "d", name = "Weapon buff", icon = 136018, left = 184, state = "soon" }, { key = "e", name = "Intellect", icon = 135932, state = "gone", n = 3, who = {} }, { key = "f", name = "Elixir", icon = 134812, state = "gone", have = 0 } }
end

-- ---------------------------------------------------------------- the raid list at a ready check
local function raidShow(on)
  if not on then if raid then raid:Hide() end return end
  if not raid then
    raid = U.Panel(UIParent, "bg", "accent"); raid:SetFrameStrata("DIALOG"); raid:SetSize(330, 60); raid:EnableMouse(true); raid.rows = {}
    raid.t = U.Text(raid, 14, "accent", true); raid.t:SetPoint("TOPLEFT", 12, -10); raid.t:SetText("Before you go")
    local x = U.Button(raid, "", 24, function() raid:Hide() end, 22); x:SetPoint("TOPRIGHT", -7, -7); U.Pic(x, "cross", 10, "button"):SetPoint("CENTER")
    raid.say = U.Button(raid, "Tell the group", 110, function() local o = {}; for _, r in ipairs(raid.rows) do if r:IsShown() and r.n > 0 then o[#o + 1] = r.what .. " " .. r.n end end if #o > 0 then C_ChatInfo.SendChatMessage("Missing: " .. table.concat(o, ", "), IsInRaid() and "RAID" or "PARTY") end end, 24)
    A:Piece("raid", raid, "Raid list", 420, 160, { on = function() return A.db.raidList end })
  end
  local y, k = 38, 0
  local has = {}
  for i = 1, GetNumGroupMembers() do local _, c = UnitClass((IsInRaid() and "raid" or "party") .. i); c = P(c); if c then has[c] = true end end
  local _, me = UnitClass("player"); has[me] = true
  for _, b in ipairs(C.RAID) do
    if has[b[1]] then
      local lack, dark = C.Lacking(b[3])
      k = k + 1
      local r = raid.rows[k]
      if not r then r = CreateFrame("Frame", nil, raid); r.i = U.Icon(r, 22); r.i:SetPoint("LEFT", 12, 0); r.a = U.Text(r, 13); r.a:SetPoint("LEFT", 42, 0); r.b = U.NameText(r, 11, "soft"); r.b:SetPoint("LEFT", 160, 0); r.b:SetPoint("RIGHT", -12, 0); r.b:SetWordWrap(false); raid.rows[k] = r end
      r:SetHeight(28); r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -y); r:SetPoint("RIGHT"); y = y + 28; r:Show()
      r.what, r.n = b[2], #lack
      r.i:SetTexture(C_Spell.GetSpellTexture(b[3][1])); r.a:SetText(b[2]); local who = {}; for j = 1, math.min(#lack, 6) do who[j] = P((UnitName(lack[j])), "?") end
      r.b:SetText((#lack == 0 and "|cff40ff59everybody|r" or #lack .. " without: " .. table.concat(who, ", ")) .. (dark > 0 and "  (" .. dark .. " too far)" or ""))
    end
  end
  for i = k + 1, #raid.rows do raid.rows[i]:Hide() end
  raid.say:ClearAllPoints(); raid.say:SetPoint("TOPLEFT", 12, -y - 6); raid:SetHeight(y + 38); raid:SetShown(k > 0)
end

function A.OnRefresh()
  A:Safe("refresh", function()
    if A:Live() then RegisterStateDriver(list, "visibility", "[combat]hide;show") else UnregisterStateDriver(list, "visibility"); list:Hide() end
    paint(); A:PlaceAll(); A.L.Refresh()
  end)
end
function A.OnOff() nextJob = A:Stop(nextJob); raidShow(false); A.OnRefresh() end
function A.OnArrange(on) A.L.Refresh(); A:Safe("arr", paint); if raid then raid:SetShown(on and A.db.raidList) elseif on and A.db.raidList then raidShow(true); raid:Show() end end
A:OnUnit("UNIT_AURA", "player", function() if not InCombatLockdown() then A.Soon() end end)
for _, e in ipairs({ "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD", "PLAYER_UPDATE_RESTING", "PLAYER_MOUNT_DISPLAY_CHANGED", "GROUP_ROSTER_UPDATE", "ADDON_RESTRICTION_STATE_CHANGED", "SPELLS_CHANGED", "PLAYER_ALIVE", "PLAYER_UNGHOST", "WEAPON_ENCHANT_CHANGED" }) do A:On(e, function() if e == "PLAYER_REGEN_ENABLED" then wipe(A.db.skip); C_Timer.After(1.5, A.Soon) else A.Soon() end end) end
A:OnUnit("UNIT_INVENTORY_CHANGED", "player", function() A.Soon() end)
A:On("PLAYER_REGEN_DISABLED", function() raidShow(false) end)
A:On("READY_CHECK", function() checking = true; A.Soon(); if A.db.raidList and GetNumGroupMembers() > 0 and C.May() then raidShow(true) end end)
A:On("READY_CHECK_FINISHED", function() checking = false; A.Soon() end)
A.view = function() return home, cells, raid end

-- ---------------------------------------------------------------- settings
local function items(row)
  local r = { l = {} }
  local e = U.Edit(row, 300, "Food, elixir, oil...: item number or shift-click", nil); e:SetPoint("TOPLEFT", 14, -6)
  local kind = "elixir"
  local k = U.Choice(row, 150, { { "food", "Food" }, { "elixir", "Elixir" }, { "flask", "Flask" }, { "weapon", "Main hand" }, { "weapon2", "Off hand" } }, function() return kind end, function(v) kind = v end); k:SetPoint("LEFT", e, "RIGHT", 8, 0)
  local add = U.Button(row, "Add", 60, function()
    local id = tonumber(e.box:GetText():match("item:(%d+)") or e.box:GetText())
    if id and C_Item.GetItemInfoInstant(id) then table.insert(A.db.items, { id = id, kind = kind:gsub("2", ""), hand = kind == "weapon2" and 17 or kind == "weapon" and 16 or nil }); e.box:SetText(""); A:Changed("items") else A:Print("that isn't an item number.") end
  end); add:SetPoint("LEFT", k, "RIGHT", 8, 0)
  if hooksecurefunc and rawget(_G, "ChatEdit_InsertLink") then hooksecurefunc("ChatEdit_InsertLink", function(l) if l and e.box:IsVisible() and e.box:HasFocus() then e.box:SetText(l:match("item:%d+") or "") end end) end
  function r:Read()
    local s = C.Supplies()
    for i, t in ipairs(A.db.items) do
      local x = r.l[i]
      if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(30); x.i = U.Icon(x, 22); x.i:SetPoint("LEFT", 14, 0); x.a = U.NameText(x, 13); x.a:SetPoint("LEFT", 44, 0); x.b = U.Text(x, 12, "soft"); x.b:SetPoint("RIGHT", -52, 0); x.no = U.Button(x, "", 26, function() table.remove(A.db.items, x.n); A:Changed("items") end); x.no:SetPoint("RIGHT", -14, 0); U.Pic(x.no, "cross", 10, "button"):SetPoint("CENTER"); r.l[i] = x end
      x.n = i; x.i:SetTexture(C_Item.GetItemIconByID(t.id)); x.a:SetText(s[i].name .. "  |cffa6a6a6" .. (t.kind == "weapon" and (t.hand == 17 and "off hand" or "main hand") or t.kind) .. "|r")
      x.b:SetText(("%d left, lasts about %s"):format(s[i].n, s[i].hours < 1 and ("%d min"):format(s[i].hours * 60) or ("%.0f h"):format(s[i].hours))); U.Wear(x.b, s[i].low and "bad" or "soft")
      x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -40 - (i - 1) * 32); x:SetPoint("RIGHT"); x:Show()
    end
    for i = #A.db.items + 1, #r.l do r.l[i]:Hide() end
    r.h = 46 + #A.db.items * 32
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function whereTable(row)
  local r = { c = {} }
  for j, w in ipairs(WHERES) do local t = U.Text(row, 12, "accent", true); t:SetPoint("TOPRIGHT", -14 - (3 - j) * 90, -8); t:SetText(w[2]) end
  for i, k in ipairs(KINDS) do
    local t = U.Text(row, 13); t:SetPoint("TOPLEFT", 14, -8 - i * 28); t:SetText(k[2])
    for j, w in ipairs(WHERES) do local p = "where." .. k[1] .. "." .. w[1]; local c = U.Check(row, function() return A:Get(p) end, function(v) A:Set(p, v) end); c:SetPoint("TOPRIGHT", -14 - (3 - j) * 90, -5 - i * 28); r.c[#r.c + 1] = c end
  end
  function r:Read() for _, c in ipairs(r.c) do c:Read() end end
  return r
end
local function ownRow(row)
  local r = { c = {} }
  function r:Read()
    local _, class = UnitClass("player")
    local n = 0
    for _, b in ipairs(C.CLASS[class] or {}) do
      n = n + 1
      local x = r.c[n]
      if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(32); x.i = U.Icon(x, 22); x.i:SetPoint("LEFT", 14, 0); x.t = U.Text(x, 13); x.t:SetPoint("LEFT", 44, 0); x.c = U.Check(x, function() local v = A.db.own[b[1]]; if v == nil then return not b.off end return v end, function(v) A.db.own[b[1]] = v; A:Changed("own") end); x.c:SetPoint("RIGHT", -14, 0); r.c[n] = x end
      local id = C.Best(b[3])
      x.i:SetTexture(C_Spell.GetSpellTexture(id or b[3][1])); x.t:SetText(b[2] .. (id and "" or "  |cffa6a6a6not learned yet|r")); x.c:Read(); x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -(n - 1) * 34); x:SetPoint("RIGHT")
    end
    r.h = math.max(n * 34, 10)
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function says() local id, why = A.H.Next(); return id and "Press now: " .. tostring(C_Spell.GetSpellName(id)) .. "." or why end
local pages = {
  { name = "What to check", { "head", "Your own" }, { "custom", 40, ownRow }, { "edit", function(v) local i = C_Spell.GetSpellInfo(tonumber(v) or v); if i then table.insert(A.db.spells, i.spellID); A:Changed("spells") else A:Print("you don't know a spell with that name.") end end, "Another spell of yours", "Name, then Enter" },
    { "button", function() wipe(A.db.spells); A:Changed("spells") end, "Forget the spells you added", "Forget", show = function() return #A.db.spells > 0 end }, { "head", "From your bags, and how long they last" }, { "custom", 46, items }, { "slider", "low", "Red when you carry this few", 0, 40, 1 }, { "head", "Where it checks" }, { "custom", 180, whereTable } },
  { name = "Casting line", { "toggle", "lane.on", "Show what you cast on the line", hint = "The icon moves while you cast, then it is shot down the line." }, { "toggle", "lane.help", "Rotation helper", hint = "Loads what to press next at the start of the line, from your list on the page Rotation." },
    { "text", function() return "Rotation helper: " .. says() end, show = function() return A.db.lane.help end },
    { "choice", "lane.when", "Show it", { { "target", "With an enemy targeted, and in fights" }, { "fight", "In fights and while casting" }, { "always", "Always" } } }, { "slider", "lane.size", "Size of the icons", 18, 64, 1 }, { "slider", "lane.time", "Time down the line", 0.4, 2.5, 0.1, function(v) return ("%.1f s"):format(v) end }, { "slider", "w", "Length of the line", 120, 700, 10 },
    { "head", "The line" }, { "slider", "lane.lineH", "Thickness", 1, 24, 1 }, { "slider", "lane.lineR", "Roundness", -1, 12, 1, function(v) return v < 0 and "As all" or v == 0 and "Square" or tostring(v) end, show = function() return A.db.lane.lineH >= 2 end }, { "toggle", "lane.lineOwn", "A colour of its own" }, { "colour", "lane.lineColour", "Colour", show = function() return A.db.lane.lineOwn end },
    { "slider", "lane.glow", "Glow", 0, 100, 5, function(v) return v == 0 and "none" or v .. "%" end }, { "slider", "lane.glowSize", "Size of the glow", 2, 24, 1, show = function() return A.db.lane.glow > 0 end }, { "colour", "lane.glowColour", "Colour of the glow", show = function() return A.db.lane.glow > 0 end }, { "head", "While you cast" },
    { "toggle", "lane.left", "Shoot to the left" }, { "toggle", "lane.bar", "Thin bar with the cast's time" }, { "toggle", "lane.word", "The word Next" }, { "toggle", "lane.calm", "Calm", hint = "No shaking, growing or glowing tails." } },
  { name = "Rotation", { "toggle", "lane.help", "Rotation helper", hint = "Shows the next spell at the start of the casting line." }, { "text", function() return says() .. " It takes the first spell from the top that is ready, that you can pay for, that reaches, and that isn't running already." end }, { "head", "Your spells, the most important first" }, { "custom", 40, function(row) return A.H.Rows(row) end },
    { "edit", function(v) if not A.H.Add(v) then A:Print("that isn't a spell in your spellbook.") end end, "Add a spell", "Name, then Enter" }, { "button", function() A.H.Reset() end, "Start again with the list for my class", "Start again" },
    { "text", "Blizzard has its own assistant switched off on Forever, so Baseline goes by this list. It can't see whether a curse or poison was resisted: it counts from your cast, so a shield that is used up early comes back in the list after the fight. The lists to start from are plain ones, so put them in the order you like." } },
  { name = "When and how", { "choice", "style", "Shows as", { { "line", "The line" }, { "one", "One button" }, { "list", "A list" } } }, { "toggle", "marks", "Marks for what is up", show = function() return A.db.style == "line" end }, { "toggle", "names", "Names" }, { "slider", "size", "Size", 20, 72, 1 }, { "slider", "w", "Length of the line", 120, 700, 10, show = function() return A.db.style == "line" end },
    { "slider", "soon", "Runs out soon", 1, 15, 1, function(v) return v .. " min" end }, { "toggle", "group", "What others in the group lack" }, { "toggle", "pet", "When your pet is gone" }, { "toggle", "quiet", "Quiet in towns, inns and on a mount", hint = "A ready check still shows it." }, { "toggle", "raidList", "Raid list at a ready check" }, { "slider", "green", "The green line stays", 1, 10, 1, function(v) return v .. " s" end, adv = true } },
}
local function preview(box)
  local f, c = newHome(box), {}
  f:SetPoint("CENTER", 0, 14)
  -- the casting line underneath, playing the same three spells over and over
  local L, demo = A.L, A.L.New(box); demo:SetPoint("CENTER", 0, -46)
  local pics, n, t, phase = { 135812, 136048, 135846 }, 1, 0, 0
  demo:SetScript("OnUpdate", function(_, dt)
    if not A.db.lane.on then return end
    t = t + dt; L.Step(demo, dt)
    if phase == 0 then L.Load(demo, A.db.lane.help and "next" or nil, pics[n], n); if t > 0.8 then phase, t = 1, 0; L.Load(demo, "cast", pics[n], "c" .. n) end
    elseif phase == 1 then demo.bar:SetValue(math.min(1, t / 1.4)); if t > 1.4 then phase, t = 0, 0; L.Shoot(demo, pics[n]); n = n % 3 + 1 end end
  end)
  return function() demo:SetShown(A.db.lane.on); L.Shape(demo); demo:SetScale(math.min(1, 420 / A.db.w)); local n = draw(f, A.Fake(), function(i) c[i] = c[i] or newCell(f, false, i); return c[i] end, function(b) b:Show() end); for i = n + 1, #c do c[i]:Hide() end f:SetScale(math.min(1, 76 / math.max(f:GetHeight(), 1))) end
end
local editor = { grip = function(k, id) if k == "cell" then return id == "*" and { w = "size", h = "size" } or nil end return (id == "*" or id == "slot") and { w = id == "*" and "w" or "lane.size", h = "lane.size" } or id == "line" and { w = "w", h = "lane.lineH" } or nil end, parts = function(k) return k == "cell" and { n = { "group" }, name = { "names" }, t = { "soon" } } or { word = { "lane.word", "lane.help" }, bar = { "lane.bar" }, line = { "w", "lane.lineH", "lane.lineR", "lane.lineOwn", "lane.lineColour", "lane.glow", "lane.glowSize", "lane.glowColour" }, slot = { "lane.size", "lane.help", "lane.time", "lane.left", "lane.calm" } } end, kinds = { { "cell", "Buff icon" }, { "lane", "Casting line" } }, make = function(h, k) local f = k == "cell" and newCell(h, false, 0) or A.L.New(h); f:SetPoint("CENTER"); return f end, size = function(k) return k == "cell" and A.db.size or A.db.w + A.db.lane.size, k == "cell" and A.db.size + 34 or 80 end,
  draw = function(f, k) if k == "cell" then dressCell(f, { name = "Food", icon = 134062, state = "soon", left = 184, n = 3, have = 5 }, A.db.size, A.db.size, true) else A.L.Shape(f); f.how = nil; A.L.Load(f, "cast", 136048, "ed"); f.word:SetText("Next"); f.bar:Show(); f.bar:SetValue(0.6) end end,
  rows = function(k) return k == "cell" and { { "slider", "size", "Size", 20, 72, 1 }, { "toggle", "names", "Names" } } or { { "toggle", "lane.on", "Show it" }, { "slider", "lane.size", "Size of the icons", 18, 64, 1 }, { "slider", "w", "Length of the line", 120, 700, 10 }, { "toggle", "lane.bar", "Thin bar with the time" }, { "toggle", "lane.word", "The word Next" }, { "toggle", "lane.left", "Shoot to the left" } } end }
A:Setup({ editor = editor, name = "Baseline", slug = "baseline", rev = 7, version = "0.4.3", rivals = { "EllesmereUIAuraBuffReminders" }, slash = { "baseline" }, defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 170, open = { own = true, spells = true, items = true, skip = true, order = true }, check = check,
  start = function()
    A:Safe("build", function()
      list = CreateFrame("Frame", "BaselineHolder", UIParent, "SecureHandlerStateTemplate"); list:SetAllPoints(UIParent); list:EnableMouse(false); list:SetFrameStrata("MEDIUM")
      home = newHome(list); home:SetSize(320, 44); home:Hide()
      for i = 1, MOST do cells[i] = newCell(home, true, i); cells[i]:Hide() end
      A.L.Build(home)
      A:Piece("home", home, "Baseline", 0, -215, { size = "size" })
    end)
  end })
A:Listen("PROFILE", function() check(A.db) end)          -- (a new or an older profile gets the same care as at login)
