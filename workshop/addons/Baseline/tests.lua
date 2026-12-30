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
W.player.class = "SHAMAN"; W.units.target = { name = "Hexer", class = "MAGE", npc = true, enemy = true }
--START
W.Fight(true); W.Wait(0.3); local lane, st = A.laneView(); assert(lane:IsShown() and lane.how == "next" and lane.slot:IsShown(), "loaded")
W.cast = { name = "Lightning Bolt", s = W.now, d = 2, id = 403 }; W.Event("UNIT_SPELLCAST_START", "player", "g1", 403, 7); W.Wait(0.5); lane, st = A.laneView(); assert(lane.how == "cast" and st and lane.slot.halo:IsShown() and lane.bar:IsShown(), "casting"); assert(lane.slot:GetScale() > 1)
W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g9", 999, 8); assert(lane.how == "cast", "a silent spell changes nothing"); W.cast = nil; W.Event("UNIT_SPELLCAST_STOP", "player", "g1", 403, 7); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g1", 403, 7); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g1", 403, 7)
local n = 0; for _, b in ipairs(lane.pool) do if b.busy then n = n + 1 end end assert(n == 1, "one shot " .. n); local x1 = lane.pool[1]:GetCenter(); W.Wait(0.4); local x2 = lane.pool[1]:GetCenter(); assert(x2 > x1 + 40, "flies"); assert(lane.how == "next"); W.Wait(1); assert(not lane.pool[1]:IsShown())
W.Wait(0.2); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g2", 8042); assert(lane.pool[1].busy, "instant"); W.Wait(1.2)
W.cast = { name = "Lightning Bolt", s = W.now, d = 2, id = 403 }; W.Event("UNIT_SPELLCAST_START", "player", "g3", 403, 9); W.cast = nil; W.Event("UNIT_SPELLCAST_INTERRUPTED", "player", "g3", 403, nil, 9); assert(lane.how == "gone" and not lane.pool[1].busy); W.Wait(1); assert(lane.how == "next")
W.cast = { name = "Hail", s = W.now, d = 3, id = 403, channel = true }; W.Event("UNIT_SPELLCAST_CHANNEL_START", "player", "g4", 403, 11); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g4", 403, 11); assert(lane.how == "cast"); W.cast = nil; W.Event("UNIT_SPELLCAST_CHANNEL_STOP", "player", "g4", 403, nil, 11); assert(lane.pool[1].busy, "channel shot off")
W.units.target = nil; W.Fight(false); W.Wait(2); assert(not lane:IsShown(), "gone after the fight"); A:Set("lane.on", false); W.Wait(0.2); assert(A:Running() == 0 or not lane:IsShown())
--# the rotation helper: order, cooldown, mana, range, keep up, points, your own list
W.player.class = "SHAMAN"; for id, n in pairs({ [324] = "Lightning Shield", [17364] = "Stormstrike", [8050] = "Flame Shock", [8042] = "Earth Shock", [403] = "Lightning Bolt", [915] = "Lightning Bolt" }) do W.spells[id] = { name = n }; W.known[id] = true end
W.units.target = { name = "Hexer", class = "MAGE", npc = true, enemy = true }
local text = { [324] = "Lasts 10 min.", [8050] = "Burns for 50 Fire damage over 12 sec." }; C_Spell.GetSpellDescription = function(id) return text[id] or "" end
W.no, W.far = {}, {}; C_Spell.IsSpellUsable = function(id) return not W.no[id], false end; C_Spell.IsSpellInRange = function(id) return not W.far[id] end
--START
local H = A.H; assert(H.Lasts(324) == 600 and H.Lasts(8050) == 12); W.Fight(true)
assert(H.Next() == 324, "shield first"); H.Cast(324); assert(H.Next() == 17364, "strike"); W.cds[17364] = { W.now, 6 }; W.Event("SPELL_UPDATE_COOLDOWN"); assert(H.Next() == 8050, "flame"); H.Cast(8050); assert(H.Next() == 8042); W.no[8042] = true; assert(H.Next() == 915, "the highest rank you know"); W.no[8042] = nil; W.far[8042] = true; assert(H.Next() == 915)
W.Wait(11.5); assert(H.Next() == 17364); W.far[17364] = true; assert(H.Next() == 8050, "runs out: again"); W.far[17364] = nil
W.cds[17364] = { W.now, 1.5, true }; W.Event("SPELL_UPDATE_COOLDOWN"); assert(H.Next() == 17364, "only the global cooldown")
assert(H.Add("Lightning Bolt") and not H.Add("Nonsense")); H.Change(function(l) table.insert(l, 1, table.remove(l, 5)) end); assert(H.Next() == 915, "your order"); H.Reset(); assert(H.Next() == 17364)
A.db.order.SHAMAN = { 5, { id = "x" }, { id = 403, how = "zz" } }; H.Check(A.db); assert(#A.db.order.SHAMAN == 1 and A.db.order.SHAMAN[1].how == "ready")
W.units.target = nil; W.Event("PLAYER_TARGET_CHANGED"); local id, why = H.Next(); assert(id == nil and why:find("Target an enemy")); W.Fight(false)
--# the line is as round as everything else until it has a roundness of its own; what 0.4.2 kept is carried over
local l = A.laneView(); local function is(n) return tostring(l.line:GetTexture()):find(n .. "$") end
A:Set("lane.lineH", 10); A:Set("lane.lineR", -1); A:Set("round", 3); W.Wait(0.2); assert(is("r3")); A:Set("round", 12); W.Wait(0.2); assert(is("r5"), l.line:GetTexture()); A:Set("lane.lineR", 0); W.Wait(0.2); assert(is("WHITE8X8")); A:Set("lane.lineR", 2); W.Wait(0.2); assert(is("r2")); A:Set("lane.lineH", 3); W.Wait(0.2); assert(is("r1"))
local d = A.db; d.lane.lineR = 0; d.lane.lineRound = false; A.cfg.check(d); assert(d.lane.lineR == -1); d.lane.lineR = 0; A.cfg.check(d); assert(d.lane.lineR == 0, "his own square stays")
A:ResetProfile(); assert(A.db.lane.lineRound and A.db.lane.lineR == -1); A:Set("lane.lineR", 0); A.cfg.check(A.db); assert(A.db.lane.lineR == 0, "square after a reset")
--# the line is a part of its own: thickness, colour, roundness, glow
local l = A.laneView(); A:Set("lane.lineH", 10); A:Set("lane.lineR", 8); A:Set("lane.lineOwn", true); A:Set("lane.lineColour", "ff0000"); A:Set("lane.glow", 50); W.Wait(0.2)
assert(l.track:GetHeight() == 10 and l.shine[1]:IsShown() and tostring(l.line:GetTexture()):find("r5") and l.parts.line and l.parts.slot); A.E.Put("lane", "line", "hide", true); A.L.Shape(l); assert(l.track:GetAlpha() == 0); A.db.ed = {}; A:Set("lane.glow", 0); W.Wait(0.2); assert(not l.shine[1]:IsShown())
--# Lightning Bolt only at five Maelstrom Weapon: by its cast time in a fight, by the game's light when that number stands still, by the buff itself between fights
W.player.class = "SHAMAN"; for id, n in pairs({ [17364] = "Stormstrike", [8042] = "Earth Shock", [403] = "Lightning Bolt", [915] = "Lightning Bolt" }) do W.spells[id] = { name = n }; W.known[id] = true end
W.spells[915].cast = 2500; W.units.target = { name = "Hexer", class = "MAGE", npc = true, enemy = true }; W.no = {}; C_Spell.IsSpellUsable = function(id) return not W.no[id], false end; C_Spell.IsSpellInRange = function() return true end
W.maybe.C_SpellActivationOverlay = 1; C_SpellActivationOverlay = { IsSpellOverlayed = function(id) return W.lit == id end }
--START
local H = A.H; A.db.order.SHAMAN = { { id = 403, how = "storm" }, { id = 17364, how = "ready" } }; H.Check(A.db); assert(A.db.order.SHAMAN[1].how == "storm")
W.Fight(true); assert(H.Next() == 17364, "no stacks"); W.spells[915].cast = 2000; assert(H.Next() == 17364); W.spells[915].cast = 500; W.lit = 915; assert(H.Next() == 17364, "four are not five, whatever glows"); W.lit = nil
W.spells[915].cast = 0; assert(H.Next() == 915, "five"); assert(A.sv.global.storm == "instant"); W.no[915] = true; assert(H.Next() == 17364, "still has to be castable"); W.no[915] = nil; W.spells[915].cast = 2500; assert(H.Next() == 17364, "spent")
W.lit = 915; assert(H.Next() == 915 and A.sv.global.storm == "lit"); W.lit = nil; W.Fight(false)
local n = 4; local old = C_UnitAuras.GetPlayerAuraBySpellID; C_UnitAuras.GetPlayerAuraBySpellID = function(id) if id == 408505 then return { applications = n } end return old and old(id) end; assert(H.Next() == 17364); n = 5; assert(H.Next() == 915, "the buff itself"); C_UnitAuras.GetPlayerAuraBySpellID = old
A:ToggleWindow(); W.Wait(0.2); local bolt, other = false, false; for _, h in ipairs(H.BOLT) do bolt = bolt or h[1] == "storm" end for _, h in ipairs(H.HOW) do other = other or h[1] == "storm" end assert(bolt and not other); assert(W.blocked == 0)
