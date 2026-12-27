--# hidden mana, a cast with its price, five seconds, totems (shaman)
W.spells[403] = { name = "Lightning Bolt", cost = 200, rank = "Rank 3" }
W.Fight(true)
W.Event("UNIT_HEALTH", "player"); W.Event("UNIT_POWER_FREQUENT", "player", "MANA")
assert(A.parts.power:IsShown() and A.parts.power:GetAlpha() == 1)
assert(A.parts.power.bar:GetValue() == 1500)
W.cast = { name = "Lightning Bolt", id = 403, s = W.now, d = 2.5 }
W.Event("UNIT_SPELLCAST_START", "player", "id", 403); W.Wait(0.3)
assert(A.parts.cast:IsShown()); assert(A.parts.power.cost:IsShown() and A.parts.power.cost:GetValue() == 200)
W.cast = nil; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "id", 403); W.Event("UNIT_SPELLCAST_STOP", "player"); W.Wait(0.2)
assert(not A.parts.cast:IsShown()); assert(A.parts.five:IsShown()); W.Wait(5.2); assert(not A.parts.five:IsShown(), "five seconds over")
W.totems = { { "Searing Totem", W.now, 30 } }; W.Event("PLAYER_TOTEM_UPDATE", 1); W.Wait(0.5)
assert(A.parts.totems:IsShown()); W.totems = {}; W.Event("PLAYER_TOTEM_UPDATE", 1); W.Wait(0.5); assert(not A.parts.totems:IsShown())
W.Fight(false); assert(A.parts.power:GetAlpha() == 0); assert(A:Running() == 0, "clocks " .. A:Running())
--# rogue: hidden combo points, swings with both hands, global cooldown
W.player.class, W.player.ptype = "ROGUE", 3; W.player.power[3], W.player.powerMax[3] = 60, 100
W.spells[1752] = { name = "Sinister Strike", cost = 45, ctype = 3 }
--START
W.Fight(true); W.combo = 5; W.Event("UNIT_POWER_FREQUENT", "player", "COMBO_POINTS"); assert(A.parts.points:IsShown()); assert(A.parts.points.full:GetValue() == 5)
W.Event("PLAYER_SWING", 2.4, 0); W.Event("PLAYER_SWING", 1.8, 1); W.Wait(0.5); assert(A.parts.swing:IsShown() and A.parts.swing.off:IsShown())
W.Event("PLAYER_SWING", W.Hide(2.4), 0); W.Wait(3); assert(not A.parts.swing:IsShown())
W.cds[29515] = { W.now, 1, true }; W.Event("SPELL_UPDATE_COOLDOWN"); assert(A.parts.gcd:IsShown()); W.Wait(1.3); assert(not A.parts.gcd:IsShown())
assert(#A.Prices() == 1); assert(not A.Used("totems") and not A.Used("five"))
--# off in the middle of a cast leaves nothing running
W.Fight(true); W.spells[403] = { name = "Lightning Bolt", cost = 200 }
W.cast = { name = "Lightning Bolt", id = 403, s = W.now, d = 2.5 }; W.Event("UNIT_SPELLCAST_START", "player"); W.Event("PLAYER_SWING", 2, 0); W.Wait(0.2)
A:Set("on", false); W.Wait(0.3); assert(A:Running() == 0); for _, f in pairs(A.parts) do assert(not f:IsShown()) end
