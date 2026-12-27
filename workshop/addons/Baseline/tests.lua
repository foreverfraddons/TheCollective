--# shows what is missing, one click each, green when all is up, gone in a fight
W.spells[324] = { name = "Lightning Shield" }; W.known[324] = true; W.spells[8232] = { name = "Windfury Weapon" }; W.known[8232] = true
--START
local home, cells = A.view(); W.Wait(0.3); assert(home:IsShown()); assert(cells[1].e.key == "shield" and cells[1]:GetAttribute("spell") == 324 and cells[1]:GetAttribute("unit") == "player"); assert(cells[2]:IsShown())
W.auras.player = { { name = "Lightning Shield", expirationTime = W.now + 600 } }; W.wpn = 1200000; W.Event("UNIT_AURA", "player"); W.Wait(0.3); assert(not cells[1]:IsShown()); assert(home.word:GetText() == "All set"); W.Wait(2.5); assert(not home:IsShown())
W.Wait(310); assert(home:IsShown() and cells[1].e.state == "soon", "warns before it runs out"); W.auras.player = {}; W.Fight(true); W.Event("UNIT_AURA", "player"); W.Wait(1); W.Fight(false); W.Wait(2); assert(cells[1]:IsShown())
W.Run(cells[1], "PostClick", "RightButton", false); W.Wait(0.3); assert(cells[1].e == nil or cells[1].e.key ~= "shield"); W.Fight(true); W.Fight(false); W.Wait(2); assert(cells[1].e.key == "shield")
--# food and oils from the bags; supplies; never "missing" where the game hides buffs
W.items[50] = { id = 50, name = "Stew", spell = 1 }; W.items[51] = { id = 51, name = "Oil", spell = 2 }; W.spells[19705] = { name = "Well Fed" }; W.bags[0] = { { itemID = 50, stackCount = 4 } }
--START
A.db.items = { { id = 50, kind = "food" }, { id = 51, kind = "weapon", hand = 16 }, { id = 9, kind = "junk" } }; A.cfg.check(A.db); assert(#A.db.items == 2); A:Changed("x"); W.Wait(0.4)
local home, cells = A.view(); assert(cells[1].e.item == 50 and cells[1]:GetAttribute("item") == "item:50"); assert(cells[2].e.have == 0 and cells[2]:GetAttribute("type1") == nil)
assert(A.C.Supplies()[1].hours == 1); C_Secrets.ShouldAurasBeSecret = function() return true end; W.Event("ADDON_RESTRICTION_STATE_CHANGED"); W.Wait(0.4); assert(home.word:GetText() == "Can't check here" and not cells[1]:IsShown())
--# a priest in a group: who lacks Fortitude, raid list at a ready check
W.player.class = "PRIEST"; W.spells[1243] = { name = "Power Word: Fortitude" }; W.known[1243] = true; W.group = 3; W.units.party1 = { name = "Borin", class = "WARRIOR" }; W.units.party2 = { name = "Tamsin", class = "MAGE" }
--START
W.auras.player = { { name = "Power Word: Fortitude", expirationTime = 0 } }; W.auras.party1 = W.auras.player; W.Event("READY_CHECK"); W.Wait(0.4)
local home, cells, raid = A.view(); assert(cells[1].e.key == "fort" and cells[1].e.n == 1 and cells[1]:GetAttribute("unit") == "party2", tostring(cells[1].e and cells[1].e.key)); assert(raid:IsShown() and raid.rows[1].b:GetText():find("Tamsin")); W.Fight(true); assert(not raid:IsShown())
--# quiet in an inn, unless there is a ready check
W.spells[324] = { name = "Lightning Shield" }; W.known[324] = true
--START
IsResting = function() return true end; W.Event("PLAYER_UPDATE_RESTING"); W.Wait(0.4); local home = A.view(); assert(not home:IsShown()); W.Event("READY_CHECK"); W.Wait(0.4); assert(home:IsShown())
--# one button shows one thing at a time
W.spells[324] = { name = "Lightning Shield" }; W.known[324] = true; W.spells[8232] = { name = "Windfury Weapon" }; W.known[8232] = true; W.spells[5] = { name = "Extra" }; W.known[5] = true
--START
A.db.spells = { 5 }; A:UseLook("one"); W.Wait(0.4); local _, cells = A.view(); assert(cells[1]:IsShown() and not cells[2]:IsShown())
