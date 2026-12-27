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
--# the casting line: the helper loads what is next, a cast moves and is shot down the line, a broken one falls away
W.spells[403] = { name = "Lightning Bolt" }; W.known[403] = true; W.spells[8042] = { name = "Earth Shock" }; W.known[8042] = true; W.spells[999] = { name = "Silent" }
C_AssistedCombat = { id = 403, IsAvailable = function() return true, "" end, GetNextCastSpell = function() return C_AssistedCombat.id end }
W.maybe.C_AssistedCombat = 1
--START
W.Fight(true); W.Wait(0.3); local lane, st = A.laneView(); assert(lane:IsShown() and lane.how == "next" and lane.slot:IsShown(), "loaded")
W.cast = { name = "Lightning Bolt", s = W.now, d = 2, id = 403 }; W.Event("UNIT_SPELLCAST_START", "player", "g1", 403, 7); W.Wait(0.5); lane, st = A.laneView(); assert(lane.how == "cast" and st and lane.slot.halo:IsShown() and lane.bar:IsShown(), "casting"); assert(lane.slot:GetScale() > 1)
W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g9", 999, 8); assert(lane.how == "cast", "a silent spell changes nothing"); W.cast = nil; W.Event("UNIT_SPELLCAST_STOP", "player", "g1", 403, 7); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g1", 403, 7); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g1", 403, 7)
local n = 0; for _, b in ipairs(lane.pool) do if b.busy then n = n + 1 end end assert(n == 1, "one shot " .. n); local x1 = lane.pool[1]:GetCenter(); W.Wait(0.4); local x2 = lane.pool[1]:GetCenter(); assert(x2 > x1 + 40, "flies"); assert(lane.how == "next"); W.Wait(1); assert(not lane.pool[1]:IsShown())
C_AssistedCombat.id = 8042; W.Wait(0.2); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g2", 8042); assert(lane.pool[1].busy, "instant"); W.Wait(1.2)
W.cast = { name = "Lightning Bolt", s = W.now, d = 2, id = 403 }; W.Event("UNIT_SPELLCAST_START", "player", "g3", 403, 9); W.cast = nil; W.Event("UNIT_SPELLCAST_INTERRUPTED", "player", "g3", 403, nil, 9); assert(lane.how == "gone" and not lane.pool[1].busy); W.Wait(1); assert(lane.how == "next")
W.cast = { name = "Hail", s = W.now, d = 3, id = 403, channel = true }; W.Event("UNIT_SPELLCAST_CHANNEL_START", "player", "g4", 403, 11); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g4", 403, 11); assert(lane.how == "cast"); W.cast = nil; W.Event("UNIT_SPELLCAST_CHANNEL_STOP", "player", "g4", 403, nil, 11); assert(lane.pool[1].busy, "channel shot off")
W.Fight(false); W.Wait(2); assert(not lane:IsShown(), "gone after the fight"); A:Set("lane.on", false); W.Wait(0.2); assert(A:Running() == 0 or not lane:IsShown())
