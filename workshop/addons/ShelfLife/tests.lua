--# grows under the mouse and calms down; the click buttons never move in a fight
local shelf, cells, slots = A.view(); assert(shelf:IsShown() and #A.shown >= 6, #A.shown)
local cx, cy = slots[3]:GetCenter(); W.cursor = { cx, cy }; shelf._over = true; W.Run(slots[3], "OnEnter"); W.Wait(0.2); assert(cells[3]:GetWidth() > 70, cells[3]:GetWidth()); assert(math.abs(cells[3]:GetCenter() - cx) < 2); assert(cells[7]:GetWidth() < 60)
W.Fight(true); W.cursor = { cx - 56, cy }; W.Wait(0.2); assert(cells[2]:GetWidth() > 60); shelf._over = false; W.Wait(0.2); assert(cells[3]:GetWidth() == 48); assert(A:Running() == 0); W.Fight(false)
--# drag things in, take them off, put them back
W.items[5] = { id = 5, name = "Potion" }; W.spells[6] = { name = "Bolt" }; W.bags[0] = { { itemID = 5, stackCount = 4 } }
--START
local shelf, cells, slots, bye = A.view(); local n = #A.db.list; W.held = { "item", 5 }; W.Run(slots[2], "OnReceiveDrag"); W.Wait(0.2); assert(#A.db.list == n + 1 and A.shown[2].name == "Potion" and slots[2]:GetAttribute("item") == "item:5" and cells[2].n:GetText() == "4")
W.held = { "spell", 1, "spell", 6 }; W.Run(slots[2], "OnReceiveDrag"); W.Wait(0.2); assert(slots[2]:GetAttribute("spell") == 6); W.held = { "macro", 1 }; W.Run(slots[1], "OnReceiveDrag"); W.Wait(0.2); assert(slots[1]:GetAttribute("macro") == "Mac")
A.Take(1); W.Wait(0.2); assert(A.shown[1].name ~= "Mac"); W.Wait(9); assert(not A.Put({ k = "item", id = 5 }, 1) == false); W.Fight(true); assert(A.Put({ k = "item", id = 5 }, 3) == false); W.Fight(false)
--# hides until the mouse is near, goes away in a fight, every edge and look
A:Set("hide", true); W.Wait(0.2); local shelf, cells, slots = A.view(); assert(shelf.show:GetAlpha() == 0 and shelf.strip:IsShown()); shelf._over = true; W.Run(slots[1], "OnEnter"); assert(shelf.show:GetAlpha() == 1); shelf._over = false; W.Wait(0.2); assert(shelf.show:GetAlpha() == 0)
A:Set("hide", false); A:Set("fight", "away"); W.Wait(0.1); W.Fight(true); assert(not shelf:IsShown()); W.Fight(false); W.Wait(0.1); assert(shelf:IsShown())
for _, e in ipairs({ "TOP", "LEFT", "RIGHT", "BOTTOM" }) do A:Set("edge", e); W.Wait(0.1); for _, l in ipairs(A.cfg.looks) do A:UseLook(l.id); W.Wait(0.1) end end
A.db.list = { 5, { k = "x", id = {} }, { k = "game", id = "nothing" }, { k = "game", id = "map" } }; A.cfg.check(A.db); A:Changed("list"); W.Wait(0.2); assert(#A.shown == 1)
--# menu buttons on the shelf, the rest behind one icon, the bag with its free places
W.Micro()
--START
local T = A.T; for _, id in ipairs({ "craft", "legacy", "finder", "mounts", "shop", "char" }) do assert(T.Get({ k = "game", id = id }).ok, id) end for _, id in ipairs({ "house", "journal", "help", "achieve" }) do assert(not T.Get({ k = "game", id = id }).ok, id) end
A.Put({ k = "game", id = "rest" }); A.Put({ k = "game", id = "finder" }); W.Wait(0.3); local _, cells, slots = A.view(); local r, b, c
for i, t in ipairs(A.shown) do if t.e.id == "rest" then r = slots[i] elseif t.e.id == "bags" then b = cells[i] elseif t.e.id == "char" then c = slots[i] end end
assert(b.n:GetText() == tostring(A.M.Free()), b.n:GetText()); W.Press(c); assert(W.opened[1] == "Character")
W.Press(r); local s = A.M.view(); assert(s:IsVisible()); local n = 0; for _, q in ipairs(s.b) do if q:IsShown() then n = n + 1; assert(q.x.id ~= "finder" and q.x.id ~= "char" and q.x.id ~= "menu") end end assert(n == 6, n); W.Press(r); assert(not s:IsShown())
for i, t in ipairs(A.shown) do if t.e.id == "menu" then GameMenuFrame = rawget(_G, "GameMenuFrame") or CreateFrame("Frame", "GameMenuFrame", UIParent); GameMenuFrame:Hide(); W.Press(slots[i]); assert(GameMenuFrame:IsShown(), "the game menu") end end A:Set("put.menu", true); W.Wait(0.3); assert(not MicroMenuContainer:IsVisible() and BagsBar:IsVisible()); A:Set("put.menu", false); W.Wait(0.3); assert(MicroMenuContainer:IsVisible())
