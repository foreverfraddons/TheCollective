-- Shelf Life: the row, growing under the mouse, dragging, hiding, looks and settings.
-- The picture is an ordinary frame that may grow at any time; the clicks land on fixed buttons under it, so nothing protected moves in a fight.
local _, A = ...
local U, T = A.UI, A.T
local P = A.Plain
local shelf, cells, slots, grow, fight, undo, bye = nil, {}, {}, nil, false, nil, nil
local EDGES = { { "BOTTOM", "Bottom" }, { "TOP", "Top" }, { "LEFT", "Left" }, { "RIGHT", "Right" } }
local MOST = 40
local function g(id) return { k = "game", id = id } end
local defaults = { style = "plank", edge = "BOTTOM", size = 48, big = 175, gap = 8, at = 0, off = 6, back = 0.85, few = 5, hide = false, fight = "stay", marks = "number", names = true, xp = false, put = { menu = false, bags = false }, first = { g("char"), g("spells"), g("quests"), g("map"), g("line"), g("bags"), g("social"), g("menu") } }
defaults.list = defaults.first; defaults.first = nil
local looks = {
  { id = "plank", name = "Plank", about = "The icons stand on a plank.", values = { style = "plank", size = 48, gap = 8, big = 175, back = 0.85 } }, { id = "loose", name = "Loose", about = "Only the icons, nothing behind them.", values = { style = "loose", size = 44, gap = 10, big = 190, back = 0 } },
  { id = "line", name = "The line", about = "Small marks on a thin line. They become icons when the mouse is there.", values = { style = "line", size = 40, gap = 6, big = 130, back = 0.85 } },
}
local function check(db)
  local o = {}
  for _, e in ipairs(db.list) do if type(e) == "table" and type(e.k) == "string" and (type(e.id) == "string" or type(e.id) == "number") and #o < MOST then o[#o + 1] = { k = e.k, id = e.id } end end
  db.list = o
end
local function up() return A.db.edge == "LEFT" or A.db.edge == "RIGHT" end

-- ---------------------------------------------------------------- one icon
local function newCell(parent)
  local c = CreateFrame("Frame", nil, parent); c:EnableMouse(false)
  c.shade = U.Pic(c, "glow", 40, "foot", "BACKGROUND"); c.pic = c:CreateTexture(nil, "ARTWORK"); c.pic:SetAllPoints(); c.back = U.Round(c, "panel", 0.95, "BORDER"); c.back:SetAllPoints(); c.line = U.Flat(c, "accent", 0.7, "ARTWORK"); c.dot = U.Pic(c, "dot", 8, "accent")
  c.dot:SetPoint("CENTER"); c.n = U.WorldText(c, 12, "text", true); c.n:SetPoint("BOTTOMRIGHT", -1, 1); c.badge = CreateFrame("Frame", nil, c); c.badge:SetSize(18, 18); c.badge:SetPoint("TOPRIGHT", 5, 5); c.badge.b = U.Pic(c.badge, "dot", 18, "bad"); c.badge.b:SetPoint("CENTER"); c.badge.t = U.Text(c.badge, 11, "text", true); c.badge.t:SetPoint("CENTER"); U.Clip(c.pic, c)
  A:Part(c, "n", "How many", c.n, { text = true }); A:Part(c, "badge", "Badge", c.badge, { noSize = true })
  return c
end
local function face(c, t, style, far)
  c.t = t
  c.back:SetShown(t.own and not far or false); c.line:SetShown(t.line and not far or false)
  c.pic:SetShown(not t.line and not far); c.dot:SetShown(far and not t.line or false); c.shade:Hide()
  if t.own then c.pic:SetTexCoord(-0.12, 1.12, -0.12, 1.12) else c.pic:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  if t.icon then c.pic:SetTexture(t.icon) end
  local n = t.count and t.count() or nil; c.n:SetText(n and (n ~= 1 or A.db.few > 0) and not far and n or ""); U.Wear(c.n, n and n <= A.db.few and "bad" or "text"); c.pic:SetDesaturated(n == 0)
  if t.free and not far then local q = A.Try(t.free) or 0; c.n:SetText(q); U.Wear(c.n, q <= 3 and "bad" or "text") end
  local how = A.db.marks
  local m = how ~= "off" and t.mark and A.Try(t.mark) or nil
  c.badge:SetShown(m ~= nil and m ~= false); if m then c.badge.t:SetText(how == "number" and tostring(m) or ""); c.badge:SetScale(how == "number" and 1 or 0.6) end
end
-- sizes along the row for a mouse at "at" (counted from the row's middle), nil = nobody there. The row keeps its middle.
local function spread(n, size, gap, big, at, widths)
  local total = -gap
  for i = 1, n do total = total + widths[i] + gap end
  local x, s, pos = -total / 2, {}, {}
  for i = 1, n do pos[i] = x + widths[i] / 2; x = x + widths[i] + gap end
  if not at then for i = 1, n do s[i] = 1 end return pos, s, total end
  local reach = size * 2.6
  for i = 1, n do local d = math.abs(pos[i] - at) / reach; s[i] = widths[i] < size and 1 or d < 1 and 1 + (big - 1) * (math.cos(d * math.pi) + 1) / 2 or 1 end
  -- the icon under the mouse stays under the mouse: the others move aside from there
  local near, best = 1, 1e9
  for i = 1, n do local d = math.abs(pos[i] - at); if d < best then best, near = d, i end end
  local out = { }
  out[near] = pos[near]
  for i = near + 1, n do out[i] = out[i - 1] + (widths[i - 1] * s[i - 1] + widths[i] * s[i]) / 2 + gap end
  for i = near - 1, 1, -1 do out[i] = out[i + 1] - (widths[i + 1] * s[i + 1] + widths[i] * s[i]) / 2 - gap end
  return out, s, total
end
A.Spread = spread
local function widthsOf(list, size) local w = {}; for i, t in ipairs(list) do w[i] = t.line and size * 0.3 or size end return w end
local function lay(f, cs, list, at, d)
  local vertical = d.edge == "LEFT" or d.edge == "RIGHT"
  local w = widthsOf(list, d.size)
  local pos, s, total = spread(#list, d.size, d.gap, d.big / 100, at, w)
  -- the plank grows along with the row
  local plank = f.plankOf or f
  if #list > 0 and plank.plank then
    local a, b = pos[1] - w[1] * s[1] / 2 - 12, pos[#list] + w[#list] * s[#list] / 2 + 12
    for _, q in ipairs({ plank.plank, plank.rim }) do q:ClearAllPoints(); if vertical then q:SetPoint("TOP", f, "CENTER", 0, -a); q:SetPoint("BOTTOM", f, "CENTER", 0, -b); q:SetWidth(d.size + 12) else q:SetPoint("LEFT", f, "CENTER", a, 0); q:SetPoint("RIGHT", f, "CENTER", b, 0); q:SetHeight(d.size + 12) end end
  end
  local E = { BOTTOM = { "BOTTOM", 0, 1 }, TOP = { "TOP", 0, -1 }, LEFT = { "LEFT", 1, 0 }, RIGHT = { "RIGHT", -1, 0 } }
  local e = E[d.edge]
  for i, t in ipairs(list) do
    local c = cs[i]
    local far = d.style == "line" and at == nil
    c:SetSize(vertical and d.size * s[i] or w[i] * s[i], vertical and w[i] * s[i] or d.size * s[i]); c:ClearAllPoints()
    if vertical then c:SetPoint(e[1], f, e[1], e[2] * 6, -pos[i]) else c:SetPoint(e[1], f, e[1], pos[i], e[3] * 6) end
    if c.far ~= far or c.t ~= t then face(c, t, d.style, far); c.far = far end
    c.line:ClearAllPoints(); c.line:SetPoint("CENTER"); if vertical then c.line:SetSize(d.size * 0.6, 2) else c.line:SetSize(2, d.size * 0.6) end
    A:Fit(c, "icon", d.size / 48)
  end
  return total
end
local list = {}
local function gather() wipe(list); for i, e in ipairs(A.db.list) do local t = T.Get(e); if t and t.ok then t.e, t.i = e, i; list[#list + 1] = t end end end
A.shown = list

-- ---------------------------------------------------------------- the mouse
local function mouseAt() local x, y = GetCursorPosition(); local s = shelf:GetEffectiveScale(); local cx, cy = shelf:GetCenter(); if not cx then return end if up() then return cy - y / s else return x / s - cx end end
local tipFor
local function tip(i)
  local t = list[i]
  if tipFor == i then return end
  tipFor = i
  if not (t and A.db.names and not t.line) then GameTooltip:Hide() return end
  GameTooltip:SetOwner(cells[i], A.db.edge == "TOP" and "ANCHOR_BOTTOM" or A.db.edge == "LEFT" and "ANCHOR_RIGHT" or A.db.edge == "RIGHT" and "ANCHOR_LEFT" or "ANCHOR_TOP")
  if t.tip then t.tip() else GameTooltip:SetText(t.name, U.Hex(U.c.gold)) end
  GameTooltip:Show()
end
local function calm() shelf.inside = nil; tipFor = nil; GameTooltip:Hide(); lay(shelf, cells, list, nil, A.db) end
local function follow()
  if not shelf:IsMouseOver(8, -8, -8, 8) and not A.dragging then grow = A:Stop(grow); calm(); A.Vis() return end
  local at = mouseAt()
  if at and at ~= shelf.inside then shelf.inside = at; lay(shelf, cells, list, at, A.db) end
end
local function enter(i) if not grow then grow = A:Every(0, follow); shelf.awake = true; A.Vis() end if i then tip(i) end end

-- ---------------------------------------------------------------- the fixed buttons that take the clicks
local function indexAt(x, y)
  local s = shelf:GetEffectiveScale(); local cx, cy = shelf:GetCenter()
  local at = up() and cy - y / s or x / s - cx
  local pos = spread(#list, A.db.size, A.db.gap, 1, nil, widthsOf(list, A.db.size))
  for i = 1, #list do if at < pos[i] then return i end end
  return #list + 1
end
local function tell(text) bye = bye or (function() local f = U.Panel(UIParent, "bg", "accent"); f:SetSize(290, 40); f:SetFrameStrata("DIALOG"); f:EnableMouse(true); f.t = U.Text(f, 13); f.t:SetPoint("LEFT", 12, 0); f.t:SetPoint("RIGHT", -110, 0); f.t:SetWordWrap(false); local b = U.Button(f, "Put it back", 92, function() if undo then A.db.list = undo; undo = nil; A:Changed("list") end f:Hide() end, 24); b:SetPoint("RIGHT", -8, 0); return f end)()
  bye.t:SetText(text); bye:ClearAllPoints(); bye:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 160); bye:Show(); bye.stamp = GetTime(); local st = bye.stamp; C_Timer.After(8, function() if bye.stamp == st then bye:Hide(); undo = nil end end) end
function A.Put(e, at)
  if InCombatLockdown() then A:Print("the shelf can change again after the fight.") return false end
  local l = A.db.list
  if #l >= MOST then A:Print("the shelf is full.") return false end
  if e.id ~= "line" then for i, x in ipairs(l) do if T.Key(x) == T.Key(e) then table.remove(l, i); if at and at > i then at = at - 1 end break end end end
  table.insert(l, A.Clamp(at or #l + 1, 1, #l + 1), { k = e.k, id = e.id }); A:Changed("list"); return true
end
function A.Take(i) local t = list[i]; if not t then return end undo = A.Copy(A.db.list); table.remove(A.db.list, t.i); tell(t.name .. " is off the shelf."); A:Changed("list") end
local function more(owner, i)
  local have = {}; for _, e in ipairs(A.db.list) do have[T.Key(e)] = true end
  local o = {}
  for _, e in ipairs(T.More(have)) do o[#o + 1] = { e, "Add: " .. T.Get(e).name } end
  while #o > 18 do table.remove(o) end
  U.Menu(owner, o, nil, function(e) A.Put(e, i + 1) end)
end
local function newSlot(i)
  local b = CreateFrame("Button", "ShelfLifeSlot" .. i, shelf, "SecureActionButtonTemplate"); b.i = i
  b:RegisterForClicks("AnyUp"); b:SetAttribute("useOnKeyDown", false); b:RegisterForDrag("LeftButton")
  b:SetScript("OnEnter", function() enter(i) end)
  b:SetScript("PreClick", function() if GetCursorInfo() and not InCombatLockdown() then b.drop = T.Held() end end)
  b:SetScript("PostClick", function(_, btn)
    local t = list[i]
    if b.drop then ClearCursor(); A.Put(b.drop, i); b.drop = nil return end
    if btn == "RightButton" then
      if InCombatLockdown() then return end
      U.Menu(b, { { "add", "Add something..." }, { "line", "Separator after this" }, { "off", "Take it off" }, { "set", "Shelf Life settings" } }, nil, function(v) if v == "add" then C_Timer.After(0, function() more(b, i) end) elseif v == "line" then A.Put({ k = "game", id = "line" }, i + 1) elseif v == "off" then A.Take(i) else A:ToggleWindow() end end)
    elseif t and t.run and not t.click then tipFor = nil; GameTooltip:Hide(); A.Try(t.run, btn, b) end
  end)
  b:SetScript("OnReceiveDrag", function() local h = not InCombatLockdown() and T.Held(); if h then ClearCursor(); A.Put(h, i) end end)
  b:SetScript("OnDragStart", function() if InCombatLockdown() then return end A.dragging = i; cells[i]:SetAlpha(0.35); b:SetAttribute("type1", nil) end)
  b:SetScript("OnDragStop", function()
    local from = A.dragging; A.dragging = nil
    if not from or not list[from] then return end
    cells[from]:SetAlpha(1)
    if shelf:IsMouseOver(60, -60, -60, 60) then local x, y = GetCursorPosition(); local to = indexAt(x, y); local e = table.remove(A.db.list, list[from].i); local goal = to > #list and #A.db.list + 1 or list[to].i; if goal > list[from].i then goal = goal - 1 end table.insert(A.db.list, A.Clamp(goal, 1, #A.db.list + 1), e); A:Changed("list") else A.Take(from) end
  end)
  return b
end
local function arm(b, t)
  b:SetAttribute("type1", nil); b:SetAttribute("item", nil); b:SetAttribute("spell", nil); b:SetAttribute("macro", nil); b:SetAttribute("clickbutton", nil)
  if t.item then b:SetAttribute("type1", "item"); b:SetAttribute("item", "item:" .. t.item) elseif t.spell then b:SetAttribute("type1", "spell"); b:SetAttribute("spell", t.spell) elseif t.macro then b:SetAttribute("type1", "macro"); b:SetAttribute("macro", t.macro)
  elseif t.click then b:SetAttribute("type1", "click"); b:SetAttribute("clickbutton", rawget(_G, t.click)) end
end
-- ---------------------------------------------------------------- experience along the plank
local function xp()
  local on = A.db.xp and not up()
  shelf.xp:SetShown(on)
  if on then local a, b = P(UnitXP("player")), P(UnitXPMax("player")); if a and b and b > 0 then shelf.xp:SetMinMaxValues(0, b); shelf.xp:SetValue(a) end end
end
local function apply()
  local d, live = A.db, A:Live()
  gather()
  local w = widthsOf(list, d.size); local total = -d.gap; for i = 1, #list do total = total + w[i] + d.gap end
  total = math.max(total, 40)
  local v = up()
  shelf:SetSize(v and d.size + 12 or total + 24, v and total + 24 or d.size + 12)
  local dx, dy = v and 0 or d.at, v and d.at or 0
  shelf:ClearAllPoints(); shelf:SetPoint(d.edge, UIParent, d.edge, d.edge == "LEFT" and d.off or d.edge == "RIGHT" and -d.off or dx, d.edge == "BOTTOM" and d.off or d.edge == "TOP" and -d.off or dy)
  shelf.plank:SetShown(d.style == "plank"); U.Wear(shelf.plank, "bg", d.back); shelf.rim:SetShown(d.style == "plank"); shelf.wire:SetShown(d.style == "line"); shelf.wire:ClearAllPoints()
  if v then shelf.wire:SetPoint("TOP"); shelf.wire:SetPoint("BOTTOM"); shelf.wire:SetWidth(2) else shelf.wire:SetPoint("LEFT"); shelf.wire:SetPoint("RIGHT"); shelf.wire:SetHeight(2) end
  local pos = spread(#list, d.size, d.gap, 1, nil, w)
  for i = 1, math.max(#slots, #list) do
    local t = list[i]
    if t then
      cells[i] = cells[i] or newCell(shelf.show); cells[i]:Show(); cells[i]:SetAlpha(1); cells[i].t = nil
      local b = slots[i] or newSlot(i); slots[i] = b; arm(b, t)
      b:ClearAllPoints(); if v then b:SetPoint("CENTER", 0, -pos[i]); b:SetSize(d.size + 12, w[i] + d.gap) else b:SetPoint("CENTER", pos[i], 0); b:SetSize(w[i] + d.gap, d.size + 12) end
      b:Show()
    else if slots[i] then slots[i]:Hide() end if cells[i] then cells[i]:Hide() end end
  end
  calm(); xp()
  shelf:SetShown(live and #list > 0)
  A.Vis()
end
-- hiding: only the picture fades; whether the clicks work is settled before a fight starts
function A.Vis()
  if not shelf then return end
  local d = A.db
  local want = 1
  if not A.arranging then
    if fight and d.fight == "away" then want = 0 elseif d.hide and not grow then want = 0 end
  end
  shelf.show:SetAlpha(want); shelf.strip:SetShown(shelf:IsShown() and want == 0 and not (fight and d.fight == "away"))
end
function A.OnRefresh() A.M.Away("menu", A.db.put.menu); A.M.Away("bags", A.db.put.bags); if not A:Safe("apply", apply) then calm() end end
function A.OnOff() A.M.Away("menu", false); A.M.Away("bags", false); grow = A:Stop(grow); A:Safe("apply", apply) end
function A.OnArrange() A.Vis() end
A:On("PLAYER_REGEN_DISABLED", function() fight = true; if A.db.fight == "away" then shelf:Hide() end A.Vis() end)          -- (still allowed at this very moment)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; A.OnRefresh() end)
local soon
local function refaces() if soon then return end soon = true; C_Timer.After(0.2, function() soon = nil; if A:Live() then for _, c in ipairs(cells) do c.t = nil end lay(shelf, cells, list, shelf.inside, A.db); xp() end end) end
for _, e in ipairs({ "BAG_UPDATE_DELAYED", "UPDATE_PENDING_MAIL", "PLAYER_XP_UPDATE" }) do A:On(e, refaces) end
A.MarksChanged = refaces
A.view = function() return shelf, cells, slots, bye end

-- ---------------------------------------------------------------- settings
local function board(row)
  local r = { b = {} }
  local t = U.Text(row, 12, "soft"); t:SetPoint("TOPLEFT", 14, -6); t:SetText("On the shelf now. Drag on the shelf itself to change the order; click here to take something off.")
  local h = U.Text(row, 13, "accent", true); h:SetText("Can be added"); local n2 = U.Text(row, 12, "soft"); n2:SetText("Items, spells and macros: drag them from your bags or books onto the shelf.")
  local function chip(i) local b = U.Button(row, "", 118, function() if r.b[i].on2 then A.Take(r.b[i].at) else A.Put(r.b[i].e) end end, 28); b.p = b:CreateTexture(nil, "ARTWORK"); b.p:SetSize(18, 18); b.p:SetPoint("LEFT", 6, 0); b.text:ClearAllPoints(); b.text:SetPoint("LEFT", 29, 0); b.text:SetPoint("RIGHT", -5, 0); b.text:SetWordWrap(false); r.b[i] = b; return b end
  function r:Read()
    local w = math.max(row:GetWidth() or 0, 400) - 28
    local per = math.floor((w + 6) / 124)
    local n, y = 0, 28
    local function put(e, on, at, k) local q = T.Get(e); if not q then return false end n = n + 1; local b = r.b[n] or chip(n); b.e, b.on2, b.at = e, on, at; b.p:SetTexture(q.icon or U.M .. "point"); b.text:SetText(q.name); b:Mark(on); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 14 + (k % per) * 124, -y - math.floor(k / per) * 33); b:Show(); return true end
    for i, q in ipairs(list) do put(q.e, true, i, i - 1) end
    y = y + math.ceil(math.max(#list, 1) / per) * 33 + 8; h:ClearAllPoints(); h:SetPoint("TOPLEFT", 14, -y); n2:ClearAllPoints(); n2:SetPoint("TOPLEFT", 14, -y - 20); y = y + 42
    local have = {}; for _, e in ipairs(A.db.list) do have[T.Key(e)] = true end
    local m = T.More(have); local k = 0; for _, e in ipairs(m) do if k < 40 and put(e, false, nil, k) then k = k + 1 end end
    y = y + math.ceil(k / per) * 33
    for i = n + 1, #r.b do r.b[i]:Hide() end
    r.h = y + 8
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local pages = {
  { name = "On the shelf", { "custom", 200, board } },
  { name = "How it stands", { "choice", "edge", "Edge of the screen", EDGES }, { "slider", "at", "Along the edge", -900, 900, 10 }, { "slider", "off", "Away from the edge", 0, 200, 2 }, { "slider", "size", "Size of the icons", 24, 80, 1 }, { "slider", "big", "They grow to", 100, 250, 5, function(v) return v .. "%" end }, { "slider", "gap", "Space between", 0, 30, 1 }, { "slider", "back", "Strength of the plank", 0, 1, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end, show = function() return A.db.style == "plank" end } },
  { name = "When", { "slider", "few", "Count turns red when I have this many left", 0, 50, 1, function(v) return v == 0 and "never" or v end, hint = "For potions, food and whatever else you put on the shelf." }, { "toggle", "hide", "Hide until the mouse is near", hint = "A thin strip stays at the edge." }, { "choice", "fight", "During a fight", { { "stay", "It stays" }, { "away", "It goes away" } }, hint = "Adding and moving icons waits until the fight is over." }, { "choice", "marks", "Marks for mail and full bags", { { "number", "Number" }, { "dot", "Dot" }, { "off", "Off" } } }, { "toggle", "names", "Names under the mouse" }, { "toggle", "xp", "Experience line on the plank" }, { "toggle", "put.menu", "Put the game's menu buttons away", hint = "All other menu buttons, on the first page, is an icon with the rest of them.", show = function() return not A.M.Ruled() end }, { "toggle", "put.bags", "Put the game's bag buttons away", show = function() return not A.M.Ruled() end } },
}
local function preview(box)
  local f, c = CreateFrame("Frame", nil, box), {}
  f.plank = U.Round(f, "bg", 0.85); f.plank:SetAllPoints(); f.wire = U.Flat(f, "accent", 0.8, "BACKGROUND")
  local job
  local function go(at)
    local d = A.db
    local l = #list > 0 and list or {}
    for i = 1, #l do c[i] = c[i] or newCell(f); c[i]:Show() end for i = #l + 1, #c do c[i]:Hide() end
    local e = { edge = d.edge == "TOP" and "TOP" or "BOTTOM", size = d.size, gap = d.gap, big = d.big, style = d.style }
    for _, x in ipairs(c) do x.t = nil end
    local total = lay(f, c, l, at, e)
    f:SetSize(total + 24, d.size + 12); f:ClearAllPoints(); f:SetPoint(e.edge, 0, e.edge == "TOP" and -8 or 8); f.plank:SetShown(d.style == "plank"); f.wire:SetShown(d.style == "line"); f.wire:ClearAllPoints(); f.wire:SetPoint("LEFT"); f.wire:SetPoint("RIGHT"); f.wire:SetHeight(2)
    f:SetScale(math.min(1, ((box:GetWidth() or 700) - 30) / (total + 60)))
  end
  box:EnableMouse(true)
  box:HookScript("OnEnter", function() if not job then job = A:Every(0, function() if not box:IsMouseOver() then job = A:Stop(job); go(-60) return end local x = GetCursorPosition(); go(x / f:GetEffectiveScale() - (f:GetCenter() or 0)) end) end end)
  return function() if not job then go(-60) end end
end
local function import()          -- (one time: the dock's icons and place from Command Center)
  local g2 = A.sv.global
  local cc = rawget(_G, "CommandCenterDB"); cc = type(cc) == "table" and type(cc.global) == "table" and cc.global
  if g2.tookOver or not cc then return end
  g2.tookOver = true
  local q = cc.qbDock; if type(q) == "table" then if type(q.size) == "number" then A.db.size = A.Clamp(q.size, 24, 80) end if type(q.edge) == "string" and (q.edge == "LEFT" or q.edge == "RIGHT" or q.edge == "TOP" or q.edge == "BOTTOM") then A.db.edge = q.edge end end
end
local editor = { grip = function(_, id) return id == "*" and { w = "size", h = "size" } or nil end, parts = { n = { "few" }, badge = { "marks" } }, kinds = { { "icon", "An icon" } }, make = function(h) local c = newCell(h); c:SetPoint("CENTER"); return c end, size = function() return A.db.size, A.db.size end,
  draw = function(c) c:SetSize(A.db.size, A.db.size); c.shade:Hide(); c.back:Hide(); c.line:Hide(); c.dot:Hide(); c.pic:SetTexture(136048); c.pic:Show(); c.n:SetText("12"); c.badge:Show(); c.badge.t:SetText("3"); c.badge:SetScale(1); A:Fit(c, "icon") end,
  rows = function() return { { "slider", "size", "Size", 24, 80, 1 }, { "slider", "gap", "Space between", 0, 30, 1 }, { "slider", "big", "How big under the mouse", 100, 220, 5 } } end }
A:Setup({ editor = editor, name = "Shelf Life", slug = "shelflife", rev = 6, version = "0.4.0", rival = function() return A.CC("dockMode") and "Command Center's dock" or nil end, slash = { "shelf", "shelflife" }, defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 140, open = { list = true }, check = check,
  start = function()
    A.Try(import)
    A:Safe("build", function()
      shelf = CreateFrame("Frame", "ShelfLifeShelf", UIParent, "SecureHandlerBaseTemplate"); shelf:SetFrameStrata("MEDIUM"); shelf:EnableMouse(false)
      shelf.show = CreateFrame("Frame", nil, UIParent); shelf.show:SetAllPoints(shelf); shelf.show:SetFrameStrata("MEDIUM"); shelf.show:SetFrameLevel(20); shelf.show:EnableMouse(false)
      shelf.plank = U.Round(shelf.show, "bg", 0.85); shelf.plank:SetAllPoints(); shelf.rim = U.Round(shelf.show, "line", 1, "BORDER", "edge"); shelf.rim:SetAllPoints(); shelf.wire = U.Flat(shelf.show, "accent", 0.8, "BACKGROUND")
      shelf.plankOf = shelf.show; shelf.show.plank, shelf.show.rim = shelf.plank, shelf.rim
      shelf.xp = U.Bar(shelf.show, "accent", 0.5); shelf.xp:SetPoint("BOTTOMLEFT", 8, 2); shelf.xp:SetPoint("BOTTOMRIGHT", -8, 2); shelf.xp:SetHeight(2)
      shelf.strip = CreateFrame("Frame", nil, UIParent); shelf.strip:SetAllPoints(shelf); shelf.strip:EnableMouse(false); shelf.strip.t = U.Flat(shelf.strip, "accent", 0.5); shelf.strip.t:SetPoint("CENTER"); shelf.strip.t:SetSize(80, 3); shelf.strip:Hide()
      shelf:HookScript("OnShow", function() shelf.show:Show() end); shelf:HookScript("OnHide", function() shelf.show:Hide(); shelf.strip:Hide() end)
    end)
  end })
A.hub.listeners[#A.hub.listeners + 1] = function() if A:Live() then A:Changed("hub") end end
