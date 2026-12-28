--# a fight while it runs, and after it: hidden numbers are shown, never counted; then the share, sorted
W.spells[116] = W.spells[116] or { name = "Frostbolt" }; W.spells[120] = W.spells[120] or { name = "Cone of Cold" }
local function people() return { { "p2", "Corwin-Emberfall", "WARLOCK", 15960, spells = { { 116, 15960 } } }, { UnitGUID("player"), "Fatedfr", "MAGE", 18480, me = true, spells = { { 120, 3000 }, { 116, 15000 }, { 116, 480, "Water" } } }, { "p3", "Wren", "HUNTER", 5000 } } end
W.fights = { { 1, "Ashmaw", 60, list = people() }, { 2, "Old Gravemaw", 84, list = people() } }
A.DrawAll(); local f = A.meters[1]; assert(f:IsShown() and not A.meters[2]:IsShown())
assert(f.rows[1].name:GetText() == "Fatedfr" and f.rows[2].name:GetText() == "Corwin" and f.rows[1].right:GetText() == "47%" and f.rows[1].amt:GetText() == "18.5k", f.rows[1].right:GetText())
assert(f.title:GetText() == "Damage done" and f.fight:GetText() == "Last fight, 1:24", f.fight:GetText())
f.rows[2]:Click(); assert(f.who and f.title:GetText() == "Corwin" and f.rows[1].name:GetText() == W.spells[116].name and f.rows[1].amt:GetText() == "16.0k"); f.rows[1]:Click(); assert(not f.who and f.rows[1].name:GetText() == "Fatedfr", "and back")
W.fights[3] = { 3, "Next", 10, list = people() }; W.Fight(true); W.Wait(1.5); assert(f.fight:GetText() == "This fight" and W.Peek(f.rows[1].name:GetText()) == "Corwin-Emberfall", "the game's own order"); assert(f.rows[2].name:GetText() == "Fatedfr" and f.rows[2].right:IsShown())
f.rows[1]:Click(); assert(not f.who, "not theirs during a fight"); f.rows[2]:Click(); W.Wait(1); assert(f.who and #W.errors == 0 and f.rows[1]:IsShown() and W.Peek(f.rows[1].name:GetText()) == W.spells[120].name, "your own spells, live"); f.b2:Click(); assert(not f.who)
for _, r in ipairs(f.rows) do if r:IsShown() then W.Run(r, "OnEnter"); W.Run(r, "OnLeave") end end; local l, why = A.Lines(1); assert(l == nil and why:find("fight"))
W.Fight(false); W.Wait(1); assert(f.fight:GetText() == "Last fight, 0:10" and f.rows[1].name:GetText() == "Fatedfr" and W.blocked == 0)
--# every mode, every fight, every look; posting; clearing; a fight that is gone
W.fights = { { 7, "Ashmaw", 60, list = { { UnitGUID("player"), "Fatedfr", "MAGE", 500, me = true, died = 42, recap = 5 }, { "p2", "Corwin-Emberfall", "WARLOCK", 1500, died = 12 } } }, { 9, "Gravemaw", 30, list = { { "p2", "Corwin", "WARLOCK", 20 } } } }
local f = A.meters[1]; for _, k in ipairs({ "solid", "panel", "quiet" }) do A:UseLook(k); for _, m in ipairs(A.R.MODES) do A:Set("meters.1.mode", m[2]); for _, w in ipairs({ "Current", "Overall", 7, 99 }) do A.db.meters[1].fight = w; A:Changed("x"); W.Wait(0.1); assert(f:IsShown() and #W.errors == 0, m[2]) end end end
A:UseLook("solid"); A.db.meters[1].mode, A.db.meters[1].fight = "deaths", 7; A:Changed("x"); W.Wait(0.1); assert(f.rows[1].name:GetText() == "Fatedfr" and f.rows[1].amt:GetText() == "0:42" and not f.rows[1].right:IsShown(), "in the order they died"); local id; W.maybe.OpenDeathRecapUI = 1; OpenDeathRecapUI = function(x) id = x end; f.rows[1]:Click(); assert(id == 5)
A.db.meters[1].mode = "dps"; A:Changed("x"); W.Wait(0.1); assert(f.rows[1].name:GetText() == "Corwin" and f.rows[1].amt:GetText() == "25", f.rows[1].amt:GetText()); assert(f.fight:GetText() == "Ashmaw, 1:00")
A.db.meters[1].mode = "dmg"; A:Changed("x"); W.Wait(0.1); local l = A.Lines(1); assert(l[1] == "Tally: Damage done (Ashmaw, 1:00)" and l[2] == "1. Corwin  1500 (25)" and #l == 3, l[1] .. l[2])
IsInGroup = function() return true end; A.Post(1, "PARTY"); W.Wait(1); assert(W.said[1]:find("^2%. Fatedfr") and W.said[2] == "PARTY"); IsInGroup = function() return false end; W.said = nil; A.Post(1, "PARTY"); W.Wait(1); assert(W.said == nil)
SlashCmdList.TALLY("clear"); W.Wait(0.4); assert(#W.fights == 0 and f.none:IsShown() and f.none:GetText() == "Nothing counted yet." and A.db.meters[1].fight == "Current" or A.db.meters[1].fight == 7); W.cvars.damageMeterEnabled = "0"; A.DrawAll(); assert(f.none:GetText():find("switched off") and f.fix:IsShown()); f.fix:Click(); W.Wait(1); assert(W.cvars.damageMeterEnabled == "1" and not f.fix:IsShown())
--# many people: you are in the last row, the wheel turns, more meters beside it, each with its own size; shown when you want
local l = {}; for i = 1, 25 do l[i] = { "p" .. i, "Man" .. string.char(64 + i), "ROGUE", 3000 - i * 100 } end l[25] = { UnitGUID("player"), "Fatedfr", "MAGE", 5, me = true }; W.fights = { { 1, "Big", 100, list = l } }
local f = A.meters[1]; A.DrawAll(); local n = 0; for _, r in ipairs(f.rows) do if r:IsShown() then n = n + 1 end end assert(n == 7 and f.rows[7].name:GetText() == "Fatedfr" and f.rows[7].rank:GetText() == "25", n)
f:GetScript("OnMouseWheel")(f, -1); assert(f.rows[1].name:GetText() == "ManB"); for _ = 1, 50 do f:GetScript("OnMouseWheel")(f, -1) end assert(f.rows[7].name:GetText() == "Fatedfr" and f.rows[6].name:GetText() == "ManX"); for _ = 1, 50 do f:GetScript("OnMouseWheel")(f, 1) end assert(f.rows[1].name:GetText() == "ManA")
A.Another(1); W.Wait(0.2); local g = A.meters[2]; assert(g:IsShown() and A.db.meters[2].mode == "heal"); local a, b = A.Spot(f), A.Spot(g); assert(math.abs(a - b) >= A.db.meters[1].w); A:Set("meters.2.w", 400); W.Wait(0.1); assert(g:GetWidth() == 400 and f:GetWidth() == 240)
A.Another(1); A.Another(1); A.Another(1); W.Wait(0.2); assert(A.meters[4]:IsShown())
A:Set("when", "fight"); A:Set("stay", 10); W.Wait(0.2); assert(not f:IsShown()); W.Fight(true); W.Wait(0.5); assert(f:IsShown()); W.Fight(false); W.Wait(5); assert(f:IsShown()); W.Wait(12); assert(not f:IsShown()); assert(A:Arrange(true)); assert(f:IsShown()); A:Arrange(false)
--# the game's own windows step aside and come back; the old meter's settings come along once
CreateFrame("Frame", "DamageMeter", UIParent); DamageMeter:EnableMouse(true)
W.maybe.CCMeterDB = 1; CCMeterDB = { global = { meter = { w = 320, h = 260, mode = "heal", session = "Current", at = { 100, 700 }, shareLines = 10 }, meterOn = true } }
--START
W.Wait(0.3); assert(DamageMeter:GetAlpha() == 0); A:Set("hideGame", false); W.Wait(0.2); assert(DamageMeter:GetAlpha() == 1); A:Set("hideGame", true); W.Wait(0.2); A:Set("on", false); W.Wait(0.2); assert(DamageMeter:GetAlpha() == 1); A:Set("on", true)
assert(A.db.meters[1].w == 320 and A.db.meters[1].mode == "heal" and A.db.top == 10); local l, b, w, h = A.meters[1]:GetRect(); assert(math.abs(l - 100) < 2 and math.abs(b + h - 700) < 2, l .. " " .. b + h); A.db.meters[1].w = 200; A:UseProfile("Default"); assert(A.db.meters[1].w == 200)
--# the old CC Meter still running: ours rests until you say otherwise
CCMeter = { ShowMeter = function() end }; W.maybe.CCMeter = 1
--START
assert(not A:Live() and A.held:find("CC Meter")); A:Set("anyway", true); assert(A:Live())

--# who hit you, an enemy with a hyphen, a death twice, the game's rows that get the mouse again
local me = UnitGUID("player"); W.spells[116] = W.spells[116] or { name = "Frostbolt" }; local f = A.meters[1]
W.fights = { { 1, "A", 60, list = { { "c1", "Nerub-ar Guard", "", 900, spells = { { 116, 600, unit = "Corwin-Emberfall", class = "WARLOCK" }, { 99999, 300, unit = "Old-Maw", class = "" } } } } } }
A.db.meters[1].mode = "enemy"; A:Changed("x"); W.Wait(0.2); assert(f.rows[1].name:GetText() == "Nerub-ar Guard"); f.rows[1]:Click(); local a, b = f.rows[1].name:GetText(), f.rows[2].name:GetText(); assert(a:find("Corwin|r") and a:find(W.spells[116].name) and b == "Old-Maw", a .. " / " .. b); assert(A.Lines(1)[1]:find("Nerub%-ar Guard, Damage to each enemy"))
f.rows[1]:Click(); local l = {}; for i = 1, 12 do l[i] = { "p" .. i, "Man" .. string.char(64 + i), "ROGUE", 1, died = i } end l[2] = { me, "Fatedfr", "MAGE", 1, me = true, died = 2 }; l[12] = { me, "Fatedfr", "MAGE", 1, me = true, died = 12 }; W.fights = { { 2, "B", 60, list = l } }; A.db.meters[1].mode = "deaths"; A:Changed("x"); W.Wait(0.2); assert(f.rows[7].name:GetText() == "ManG", "nobody pushed out")

--# the game's own rows never catch the mouse
CreateFrame("Frame", "DamageMeter", UIParent); local r = CreateFrame("Button", nil, DamageMeter); r._mouse = true; r.IsMouseEnabled = function(s) return s._mouse end; r.EnableMouse = function(s, v) s._mouse = v end; ROW = r; W.maybe.ROW = 1
--START
W.Wait(0.5); assert(not ROW._mouse); ROW:EnableMouse(true); W.Fight(true); W.Wait(1.2); assert(not ROW._mouse, "again, also in a fight"); W.Fight(false); A:Set("hideGame", false); W.Wait(0.3); assert(ROW._mouse)
