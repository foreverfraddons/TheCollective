--# 123 in, summon out, accepted by the game's own answer, order and time to go
W.player.class = "WARLOCK"; W.spells[698] = { name = "Ritual of Summoning" }; W.group = 4; W.units.party1 = { name = "Borin", class = "WARRIOR" }; W.units.party2 = { name = "Tamsin", class = "PRIEST", role = "HEALER" }; W.units.party3 = { name = "Oswin", class = "HUNTER" }
CheckInteractDistance = function() return false end; W.bags[0] = { { itemID = 6265, stackCount = 5 } }
--START
A.Open(true); W.Event("CHAT_MSG_PARTY", "123", "Borin"); assert(#A.L.list == 0, "only after Summons are up"); A.Up(); assert(W.said[1]:find("Menethil Harbor"))
W.Event("CHAT_MSG_PARTY", "123 pls", "Borin-Emberfall"); W.Event("CHAT_MSG_PARTY", "1234", "Tamsin"); W.Event("CHAT_MSG_PARTY", "123", "Stranger"); W.Event("CHAT_MSG_PARTY", W.Hide("123"), "Oswin"); W.Event("CHAT_MSG_PARTY", "123", "Tamsin"); W.Wait(0.2)
local win, rows = A.view(); assert(#A.L.list == 2 and rows[1].e.name == "Borin" and rows[1]:GetAttribute("macrotext1") == "/target party1\n/cast Ritual of Summoning")
A:Set("first", "role"); W.Wait(0.2); assert(rows[1].e.name == "Tamsin"); A:Set("first", "asked"); W.Wait(0.2)
rows[1]:Click("LeftButton"); assert(W.said[1] == "Summoning Borin, clicky clicky!"); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 698); assert(A.L.by.Borin.state == "offered")
C_IncomingSummon.IncomingSummonStatus = function(u) return u == "party1" and 2 or 0 end; W.Wait(20); assert(A.L.by.Borin.state == "accepted"); W.Wait(1.5); assert(A:Running() == 0); assert(A.L.Eta() < 30)
W.Event("CHAT_MSG_PARTY", "-123", "Tamsin"); W.Wait(0.1); assert(#A.L.list == 1); W.Fight(true); W.Event("CHAT_MSG_PARTY", "123", "Oswin"); W.Wait(0.3); W.Fight(false); W.Wait(0.3); assert(rows[1].e.name == "Oswin")
--# silence becomes no; own words only when switched on; other looks draw
W.player.class = "WARLOCK"; W.spells[698] = { name = "Ritual of Summoning" }; W.group = 3; W.units.party1 = { name = "Borin", class = "WARRIOR" }; W.units.party2 = { name = "Tamsin", class = "PRIEST" }; CheckInteractDistance = function() return false end
--START
A.Open(true); A.Up(); W.Event("CHAT_MSG_SAY", "summon please", "Borin"); assert(#A.L.list == 0); A:Set("words", true); W.Event("CHAT_MSG_SAY", "summon please", "Borin"); assert(#A.L.list == 1); W.Event("CHAT_MSG_SAY", "that summon was great", "Tamsin"); assert(#A.L.list == 1)
A.L.Begin(A.L.list[1]); W.Event("UNIT_SPELLCAST_CHANNEL_STOP", "player", "x", 698); W.Wait(125); assert(A.L.list[1].state == "declined"); for _, l in ipairs(A.cfg.looks) do A:UseLook(l.id); W.Wait(0.2) end
--# other classes: the card, asking, place in line
W.group = 2; W.units.party1 = { name = "Morla", class = "WARLOCK" }
--START
W.Event("CHAT_MSG_ADDON", "CONVENE1", "UP:Searing Gorge", "PARTY", "Morla"); local _, _, card = A.view(); assert(card:IsShown() and card.ask:IsShown()); card.ask:Click(); assert(W.said[1] == "123"); W.Event("CHAT_MSG_ADDON", "CONVENE1", "Q2:Fatedfr", "PARTY", "Morla"); assert(card.t:GetText() == "Number 2 in line"); W.Event("CONFIRM_SUMMON"); assert(card.t:GetText() == "Your summon is here")
