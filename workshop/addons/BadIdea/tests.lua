--# damage dealer: safe, warm, pulling, one warning, room to spare
W.group = 3; W.units.party1 = { name = "Borin", class = "WARRIOR", role = "TANK" }; W.units.party2 = { name = "Tamsin", class = "MAGE" }
W.units.target = { name = "Gravemaw", enemy = true, npc = true, combat = true, class = "WARRIOR" }
--START
W.units.targettarget = W.units.party1
W.threat = { player = { target = { false, 0, 50, 5000 } }, party1 = { target = { true, 3, 100, 9000 } }, party2 = { target = { false, 0, 20, 2000 } } }
W.Fight(true); W.Wait(0.5); local win, _, _, warn = A.frames(); assert(win:IsShown()); assert(win.state:GetText() == "Safe"); assert(win.need:GetText():find("5.0k"), win.need:GetText()); assert(not A.lastShout)
W.threat.player.target = { false, 0, 75, 7500 }; W.Wait(0.5); assert(win.state:GetText() == "Warm"); assert(not A.lastShout)
W.threat.player.target = { false, 1, 93, 9300 }; W.Wait(0.5); assert(A.lastShout == "You are about to pull"); A.lastShout = nil; W.Wait(5); assert(not A.lastShout, "only once")
W.threat.player.target = { false, 0, 50, 5000 }; W.Wait(0.5); W.threat.player.target = { true, 3, 100, 9900 }; W.threat.party1.target = { false, 1, 95, 9500 }; W.Wait(0.5); assert(A.lastShout == "It comes to you")
W.Fight(false); W.Wait(0.3); assert(not win:IsShown()); assert(A:Running() == 0)
--# tank: slipping and loose
W.group = 3; W.player.role = "TANK"; W.units.party1 = { name = "Tamsin", class = "MAGE" }; W.units.target = { name = "Gravemaw", enemy = true, npc = true, combat = true, class = "WARRIOR" }; W.units.nameplate3 = { name = "Raider", enemy = true, npc = true, combat = true, class = "WARRIOR" }
--START
W.units.targettarget = W.player; W.units.nameplate3target = W.units.party1
W.threat = { player = { target = { true, 3, 100, 9000 }, nameplate3 = { false, 0, 30, 100 } }, party1 = { target = { false, 1, 95, 8600 } } }
W.Fight(true); W.Wait(0.3); local win = A.frames(); assert(win.state:GetText() == "Slipping"); assert(A.lastShout:find("Slipping: Tamsin")); assert(win.mobs[1].who:GetText() == "Tamsin")
W.threat.party1.target[3] = 40; W.Wait(3.5); W.units.nameplate3target = W.player; W.Wait(0.5); W.units.nameplate3target = W.units.party1; W.Wait(0.5); assert(A.lastShout == "Loose: Raider on Tamsin", A.lastShout)
--# hidden numbers: shown, never counted; alone it stays quiet; pretend group and all three looks
W.group = 2; W.units.party1 = { name = "Borin", class = "WARRIOR", role = "TANK" }; W.units.target = { name = "Boss", enemy = true, npc = true, combat = true, class = "WARRIOR" }
--START
W.threat = { player = { target = { false, 1, 93, 5000, hide = true } }, party1 = { target = { true, 3, 100, 9000, hide = true } } }
W.Fight(true); W.Wait(0.3); local win, lane, feet = A.frames(); assert(win.state:GetText() == "Pulling"); assert(win.rows[2].pct:GetText() == "93%")
for _, l in ipairs({ "lane", "feet", "rows" }) do A:UseLook(l); W.Wait(0.4) end
W.Fight(false); W.group = 0; W.units.party1 = nil; A.lastShout = nil; W.Fight(true); W.Wait(0.5); assert(not win:IsShown() and not A.lastShout)
