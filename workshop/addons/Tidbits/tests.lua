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
A.cfg.check(A.db); A:Changed("bars"); W.Wait(0.2); assert(#A.db.bars == 1 and A.db.bars[1].edge == "BOTTOM" and A.db.bars[1].h == 60); assert(not A.bars[5]:IsShown())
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
