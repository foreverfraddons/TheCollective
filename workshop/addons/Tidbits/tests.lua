--# the bar fills, money is counted, warnings speak up
W.gear[1] = { id = 1, cur = 5, max = 100 }
A.PutBlock("gear", "left", 1); W.Wait(0.3)
local b = A.bars[1]; assert(b:IsShown()); assert(b.cells[1].block.id == "gear" and b.cells[1].state == "now")
W.player.money = W.player.money + 5000; W.Event("PLAYER_MONEY"); W.Wait(0.3); assert(A.B.login.made == 5000)
W.player.money = W.player.money - 2000; W.Event("PLAYER_MONEY"); assert(A.B.login.spent == 2000); assert(A.sv.global.gold["Fatedfr-Emberfall"].m == W.player.money)
--# every block reads and opens its card, also when the numbers are hidden
W.guild = true
GetProfessions = function() return 1 end; GetProfessionInfo = function() return "Fishing", 1, 100, 150 end
--START
A.db.bars[1].left, A.db.bars[1].mid, A.db.bars[1].right = {}, {}, {}
for _, x in ipairs(A.B.list) do table.insert(A.db.bars[1].left, x.id) end
A.db.bars[1].gap, A.db.bars[1].font = 60, 24; A:Changed("bars"); W.Wait(1)
local b = A.bars[1]
assert(b.hidden > 0 and b.more:IsShown()); b.more:Click(); W.Wait(0.1)
for _, x in ipairs(b.cells) do W.Run(x, "OnEnter"); W.Run(x, "OnLeave") end
local um, ux, ul = GetMoney, UnitXP, GetUnitSpeed
GetMoney = function() return W.Hide(5) end; UnitXP = function() return W.Hide(5) end; GetUnitSpeed = function() return W.Hide(7) end
W.Event("PLAYER_MONEY"); W.Event("PLAYER_XP_UPDATE"); W.Wait(1); assert(b.cells[1].old == true and b.cells[1].text:GetText():find("123"))
--# quiet line: only what needs you, all when the mouse comes near
A:UseLook("quiet"); W.Wait(0.3); local b = A.bars[1]
local function n() local k = 0; for _, x in ipairs(b.cells) do if x:IsShown() then k = k + 1 end end return k end
assert(n() == 0, n()); b._over = true; W.Run(b.zone, "OnEnter"); assert(n() >= 8); b._over = false; W.Wait(1); assert(n() == 0)
--# more bars, on every edge, removed again; damaged bars mended
for _, e in ipairs({ "TOP", "LEFT", "RIGHT", "FREE" }) do table.insert(A.db.bars, { edge = e, full = false, h = 30, font = 12, gap = 8, back = 1, look = "islands", when = "always", over = true, line = true, left = { "clock" }, mid = { "gold" }, right = {} }) end
A:Changed("bars"); W.Wait(0.3); assert(A.bars[5]:IsShown())
A.db.bars = { 5, { edge = "nowhere", h = 900, left = "x" } }; A:UseProfile("Default")
A.cfg.check(A.db); A:Changed("bars"); W.Wait(0.2); assert(#A.db.bars == 1 and A.db.bars[1].edge == "BOTTOM" and A.db.bars[1].h == 74); assert(not A.bars[5]:IsShown())
--# hides in a fight; another addon's feed becomes a block
W.maybe.LibStub = 1
LibStub = function() return { RegisterCallback = function() end, DataObjectIterator = function() return pairs({ Recount = { text = "12.5k", OnClick = function() W.fed = true end } }) end } end
--START
A.db.bars[1].when = "calm"; A.PutBlock("f:Recount", "left", 1); W.Wait(0.2); assert(A.bars[1].cells[1].text:GetText() == "12.5k"); A.bars[1].cells[1]:Click(); assert(W.fed)
W.Fight(true); assert(not A.bars[1]:IsShown()); W.Fight(false); assert(A.bars[1]:IsShown())
--# the word Menu opens a sheet with all the game's buttons; a fight shuts it; the game's own can go
W.Micro()
--START
A.PutBlock("menu", "right", 1); W.Wait(0.3); local c; for _, x in ipairs(A.bars[1].cells) do if x:IsShown() and x.block.id == "menu" then c = x end end assert(c)
c:GetScript("OnClick")(c, "LeftButton"); local s = A.M.view(); assert(s:IsVisible()); local n = 0; for _, b in ipairs(s.b) do if b:IsShown() then n = n + 1 end end assert(n == 11, n)
assert(not (A.bars[1].IsProtected and A.bars[1]:IsProtected()), "the bar stays free in a fight"); local _, to = s:GetPoint(1); assert(to == UIParent, "never hung on the bar")
W.Press(s.b[4]); assert(W.opened[1] == "Talent" and not s:IsShown()); c:GetScript("OnClick")(c, "LeftButton"); assert(s:IsVisible()); c:GetScript("OnClick")(c, "LeftButton"); assert(not s:IsShown(), "again shuts it"); c:GetScript("OnClick")(c, "LeftButton"); s.catch:GetScript("OnClick")(s.catch); assert(not s:IsShown())
c:GetScript("OnClick")(c, "LeftButton"); W.Fight(true); assert(not s:IsShown()); c:GetScript("OnClick")(c, "LeftButton"); assert(not s:IsShown()); W.Fight(false)
A:Set("put.menu", true); A:Set("put.bags", true); W.Wait(0.3); assert(not MicroMenuContainer:IsVisible() and not BagsBar:IsVisible()); A:Set("on", false); W.Wait(0.3); assert(MicroMenuContainer:IsVisible() and BagsBar:IsVisible())

--# edit mode: widgets go on, around, to another bar and off again by dragging; one step back; a fight closes it
--START
local E, bar = A.Edit, A.bars[1]
local function ids(g, i) return table.concat(A.db.bars[i or 1][g], ",") end
local function cell(id, i) for _, x in ipairs(A.bars[i or 1].cells) do if x:IsShown() and x.block and x.block.id == id then return x end end end
local function mid(f) local l, b, w, h = f:GetRect(); return l + w / 2, b + h / 2 end
local function drag(f, ...) W.cursor = { mid(f) }; W.mouse = true; f:GetScript("OnMouseDown")(f, "LeftButton"); W.Wait(0.05); for _, p in ipairs({ ... }) do W.cursor = p; W.Wait(0.05) end W.mouse = false; W.Wait(0.4) end
assert(E.Start()); W.Wait(0.4); local ui = E.Shot().ui; assert(ui:IsVisible() and ui.tray:IsVisible() and bar.ed:IsVisible())
assert(cell("gold") and not cell("*"), "all there")
local function tray(id) for _, b in ipairs(ui.tray.b) do if b.id == id then return b end end end
local x, y = mid(cell("clock")); drag(tray("speed"), { x + 3, y }); assert(ids("mid") == "clock,speed,place" or ids("mid") == "speed,clock,place", ids("mid")); assert(tray("speed").used)
x, y = mid(cell("gold")); drag(cell("gear"), { x - 30, y }); assert(ids("left") == "gear,gold,hour,bags", ids("left"))
drag(cell("gear"), { 900, 600 }); assert(ids("left") == "gold,hour,bags" and not tray("gear").used, "off: " .. ids("left"))
E.Undo(); W.Wait(0.2); assert(ids("left") == "gear,gold,hour,bags"); drag(tray("rep")); assert(ids("right"):find("^rep,"), "a click adds it: " .. ids("right"))
drag(tray("xp"), { 900, 600 }); assert(not (ids("left") .. ids("mid") .. ids("right")):find("xp"), "let go beside the bar: nothing")
-- resize one: its side makes it wider, its corner bigger, the panel says the same
drag(cell("gold")); local st = E.Shot(); assert(st.sel and st.sel.id == "gold" and ui.pop:IsVisible() and ui.pull.side:IsVisible(), "chosen")
local w0 = cell("gold"):GetWidth(); local sx, sy = mid(ui.pull.side); drag(ui.pull.side, { sx + 50, sy }); assert(math.abs(cell("gold"):GetWidth() - w0 - 50) < 2, "wider"); assert(math.abs(A.db.bars[1].own.gold.w - w0 - 50) < 2)
local _, f0 = cell("gold").text:GetFont(); sx, sy = mid(ui.pull.corner); drag(ui.pull.corner, { sx + 60, sy }); local _, f1 = cell("gold").text:GetFont(); assert(f1 > f0 and A.db.bars[1].own.gold.z > 1, f0 .. " " .. f1)
ui.pop.back:Click(); W.Wait(0.2); assert(A.db.bars[1].own.gold == nil and select(2, cell("gold").text:GetFont()) == f0)
drag(cell("mail")); w0 = cell("mail"):GetWidth(); sx, sy = mid(ui.pull.side); drag(ui.pull.side, { sx - 40, sy }); assert(math.abs(cell("mail"):GetWidth() - w0 - 40) < 2, "at the right end it grows to the left")
ui.pop.off:Click(); W.Wait(0.2); assert(not ids("right"):find("mail"))
-- every widget can be resized, on every edge
for _, e in ipairs({ "BOTTOM", "TOP", "LEFT", "RIGHT", "FREE" }) do
  local c = A.db.bars[1]; c.edge, c.full, c.len = e, e ~= "FREE", 0; A:Changed("bars"); W.Wait(0.4)
  for _, g in ipairs({ "left", "mid", "right" }) do local id = c[g][1]; drag(cell(id)); assert(ui.pull.side:IsVisible(), e .. id); local up = e == "LEFT" or e == "RIGHT"; local a, b = mid(ui.pull.side); local l0 = cell(id).long; local s = g == "right" and -1 or 1; drag(ui.pull.side, up and { a, b - 25 * s } or { a + 25 * s, b }); local k = up and "v" or "w"; assert(c.own[id] and c.own[id][k] and math.abs(c.own[id][k] - l0 - 25) < 2, e .. " " .. id .. " " .. l0); c.own[id] = nil end
end
A:Changed("bars"); E.Stop(); W.Wait(0.2); assert(not ui:IsShown() and not bar.ed:IsShown() and A:Running() < 8); assert(E.Start()); W.Fight(true); assert(not A.editing and not ui:IsShown()); assert(not E.Start()); W.Fight(false); assert(W.blocked == 0)
--# edit mode: the bar goes to any edge or anywhere, gets longer, shorter, thicker; more bars; what is saved is mended
--START
local E, bar = A.Edit, A.bars[1]
local function mid(f) local l, b, w, h = f:GetRect(); return l + w / 2, b + h / 2 end
local function drag(f, ...) W.cursor = { mid(f) }; W.mouse = true; f:GetScript("OnMouseDown")(f, "LeftButton"); W.Wait(0.05); for _, p in ipairs({ ... }) do W.cursor = p; W.Wait(0.05) end W.mouse = false; W.Wait(0.4) end
local SW, SH = UIParent:GetWidth(), UIParent:GetHeight(); assert(E.Start()); W.Wait(0.4); local ui = E.Shot().ui; local c = function() return A.db.bars[1] end
drag(bar.ed.grip, { SW / 2, SH - 10 }); assert(c().edge == "TOP" and c().full); local _, b, _, h = bar:GetRect(); assert(math.abs(b + h - SH) < 1, "at the top")
drag(bar.ed.grip, { 10, SH / 2 }); assert(c().edge == "LEFT"); local l, _, w, h2 = bar:GetRect(); assert(l == 0 and w >= 96 and math.abs(h2 - SH) < 1)
drag(bar.ed.grip, { 300, 500 }); assert(c().edge == "FREE" and not c().full and c().len > 0); l, b, w, h = bar:GetRect(); assert(math.abs(l - 274) < 2 and math.abs(b + h / 2 - 500) < 2, l .. " " .. b)
local w1 = w; local x, y = mid(bar.ed.tip); drag(bar.ed.tip, { x - 100, y }); l, b, w, h = bar:GetRect(); assert(math.abs(w - w1 + 100) < 2 and math.abs(l - 274) < 2, "shorter, its left end stays")
x, y = mid(bar.ed.thick); drag(bar.ed.thick, { x, y - 20 }); local _, b3, _, h3 = bar:GetRect(); assert(math.abs(h3 - h - 20) < 2 and math.abs(b3 + h3 - b - h) < 2, "thicker, its top stays")
drag(bar.ed.grip, { 700, 10 }); assert(c().edge == "BOTTOM" and c().full); x, y = mid(bar.ed.tip); drag(bar.ed.tip, { x - 200, y }); l, b, w = bar:GetRect(); assert(not c().full and math.abs(w - SW + 400) < 3 and math.abs(l + w / 2 - SW / 2) < 1, "shorter at both ends")
x, y = mid(bar.ed.tip); drag(bar.ed.tip, { SW - 2, y }); assert(c().full, "all the way again")
for _ = 1, 4 do E.Undo() end W.Wait(0.2)
-- a second bar, a widget over to it with its size, and gone again
for _, b in ipairs({ ui.top:GetChildren() }) do if b.text and b.text:GetText() == "Add a bar" then b:Click() end end W.Wait(0.3); assert(#A.db.bars == 2 and A.db.now == 2 and A.bars[2]:IsShown())
A.db.bars[1].own.gold = { z = 1.5 }; A:Changed("bars"); W.Wait(0.3); local g; for _, x in ipairs(A.bars[1].cells) do if x:IsShown() and x.block.id == "gold" then g = x end end x, y = mid(A.bars[2]); drag(g, { x, y }); assert(table.concat(A.db.bars[2].left, ",") .. table.concat(A.db.bars[2].mid, ",") .. table.concat(A.db.bars[2].right, ",") ~= "clock" and A.db.bars[2].own.gold.z == 1.5 and A.db.bars[1].own.gold == nil, "over to the other bar")
for _, b in ipairs({ ui.top:GetChildren() }) do if b.text and b.text:GetText() == "Remove" then b:Click() end end W.Wait(0.3); assert(#A.db.bars == 1 and not A.bars[2]:IsShown() and not A.bars[2].ed:IsShown()); E.Undo(); W.Wait(0.2); assert(#A.db.bars == 2)
ui.more:Click(); W.Wait(0.2); assert(ui.side:IsVisible()); for _, r in ipairs(ui.side.l.now) do if r.b then r.b:Click() end end W.Wait(0.1); for _, k in ipairs({ "islands", "quiet", "strip" }) do A.db.bars[1].look = k; A:Changed("bars"); W.Wait(0.2) end
-- very many on a short bar: nothing hides while you edit
local all = {}; for _, q in ipairs(A.B.list) do all[#all + 1] = q.id end A.db.bars[1].left, A.db.bars[1].mid, A.db.bars[1].right, A.db.bars[1].full, A.db.bars[1].len = all, {}, {}, false, 700; A:Changed("bars"); W.Wait(0.4); local n = 0; for _, x in ipairs(bar.cells) do if x:IsShown() then n = n + 1; local l2, _, w2 = x:GetRect(); local bl, _, bw = bar:GetRect(); assert(l2 >= bl and l2 + w2 <= bl + bw + 1, x.block.id) end end assert(n == #all and bar.tight, n)
ui:GetScript("OnKeyDown")(ui, "ESCAPE"); W.Wait(0.2); assert(not A.editing and bar.hidden > 0)
A.db.bars[1].own = { gold = { z = "x", w = 1e9, label = 5 }, bags = 7, [3] = {}, gear = { z = 0 / 0 } }; A.db.bars[1].len = 0 / 0; A.cfg.check(A.db); local o = A.db.bars[1].own; assert(o.gold.w == 600 and o.gold.z == nil and o.gold.label == nil and o.bags == nil and o.gear == nil and A.db.bars[1].len == 0)
--# the Layout Editor offers a bar's settings and the way into edit mode
--START
A.db.bars[1].edge = "FREE"; A.db.bars[1].full = false; A:Changed("bars"); W.Wait(0.2); assert(A:Arrange(true)); A:PickBox(A.pieces.bar1); W.Wait(0.1); local l = A.pieces.bar1.o.panel(); assert(#l > 6 and l[1][1] == "button"); l[1][2](); W.Wait(0.3); assert(A.editing and not A.arranging); SlashCmdList.TIDBITS("edit"); assert(not A.editing)

--# a profile and a layout from before edit mode work in it; a bar as long as it needs stays that way; nothing vanishes after Done; undo brings ties back
--START
local E = A.Edit; local function mid(f) local l, b, w, h = f:GetRect(); return l + w / 2, b + h / 2 end
local function drag(f, ...) W.cursor = { mid(f) }; W.mouse = true; f:GetScript("OnMouseDown")(f, "LeftButton"); W.Wait(0.05); for _, p in ipairs({ ... }) do W.cursor = p; W.Wait(0.05) end W.mouse = false; W.Wait(0.4) end
A.sv.profiles.Old = A.Copy(A.db); for _, b in ipairs(A.sv.profiles.Old.bars) do b.own, b.len = nil, nil end A.sv.layouts.Mine = { bars = A.Copy(A.sv.profiles.Old.bars) }
A:UseProfile("Old"); assert(A.db.bars[1].own and A.db.bars[1].len == 0); A.db.bars[1].own = nil; A:UseLook("Mine"); assert(A.db.bars[1].own); W.Wait(0.2)
local bar = A.bars[1]; local lvl = bar:GetFrameLevel(); A.db.bars[1].left, A.db.bars[1].mid, A.db.bars[1].right = { "gold" }, { "clock" }, {}; for _, q in ipairs(A.B.list) do if q.id ~= "gold" and q.id ~= "clock" then table.insert(A.db.bars[1].right, q.id) end end A:Changed("bars"); W.Wait(0.2)
assert(E.Start()); W.Wait(0.3); local tight = bar.tight; E.Stop(); W.Wait(0.3); assert((bar.hidden > 0) == (tight == true), "what you see is what you get " .. bar.hidden); assert(bar:GetFrameLevel() == lvl)
local c = A.db.bars[1]; c.left, c.right, c.full, c.len = { "gold", "bags" }, { "mail" }, false, 0; A.db.ties.bar1 = nil; A:Changed("bars"); W.Wait(0.2); E.Start(); W.Wait(0.3); drag(bar.ed.grip, { 600, 500 }); assert(c.edge == "FREE" and c.len == 0 and bar.hidden == 0)
A.db.ties.bar1 = { to = "x:y", x = 1, y = 2 }; drag(bar.ed.grip, { 700, 600 }); assert(A.db.ties.bar1 == nil); E.Undo(); assert(A.db.ties.bar1 and A.db.ties.bar1.x == 1); A.db.ties.bar1 = nil
W.cursor = { mid(bar.ed.grip) }; W.mouse = true; bar.ed.grip:GetScript("OnMouseDown")(bar.ed.grip, "LeftButton"); W.Wait(0.05); W.cursor = { 300, 300 }; W.Wait(0.1); W.Fight(true); W.mouse = false; assert(not A.editing); W.Fight(false); E.Start(); assert(E.Shot().ui.tray:GetAlpha() == 1); E.Stop()
