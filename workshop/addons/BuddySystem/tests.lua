--# four sources, each person once, alts under one person, search, card
W.friends = { { name = "Tamsin", connected = true, className = "Priest", level = 41, area = "Ironforge" }, { name = "Wren", connected = false, className = "Druid", level = 0 } }
W.bn = { { battleTag = "Gamer#1234", bnetAccountID = 1, gameAccountInfo = { isOnline = true, characterName = "Borin", classFilename = "WARRIOR", characterLevel = 44, areaName = "Wetlands", clientProgram = "WoW", wowProjectID = 9 } }, { battleTag = "Away#1", gameAccountInfo = { isOnline = true, clientProgram = "D4", richPresence = "Sanctuary" } } }
W.guild = true; WOW_PROJECT_ID = 9
C_FriendList = { GetNumFriends = function() return #W.friends end, GetFriendInfoByIndex = function(i) return W.friends[i] end, ShowFriends = function() end, IsFriend = function() end }; C_BattleNet = { GetFriendAccountInfo = function(i) return W.bn[i] end }; BNGetNumFriends = function() return #W.bn end
--START
A.Open(true); W.Wait(0.2); local B = A.B; assert(#B.all == 4, #B.all); local t = B.by.tamsin; assert(t.friend and t.guild and #t.chars == 1, tostring(t.friend) .. tostring(t.guild) .. #t.chars); local q = B.by["bn:gamer#1234"]; assert(q.class == "WARRIOR", "class " .. tostring(q.class) .. #q.chars); assert(B.by["bn:gamer#1234"].class == "WARRIOR" and B.by["bn:away#1"].other == "Sanctuary" and not B.Can(B.by["bn:away#1"], "invite") and B.Can(B.by["bn:gamer#1234"], "invite"))
B.Edit("wren", "main", "tamsin"); W.Wait(0.2); assert(#B.all == 3 and #B.by.tamsin.chars == 2, #B.all .. " " .. #B.by.tamsin.chars); assert(B.Match(B.by.tamsin, "wren"), "wren"); assert(B.Match(B.by.tamsin, "ironf"), "place " .. tostring(B.by.tamsin.place)); assert(not B.Match(B.by.tamsin, "zzz"))
B.Edit("tamsin", "star", true); B.Edit("tamsin", "nick", "Tammy"); W.Wait(0.2); local win = A.view(); assert(win.cols[1].rows[1].name:GetText():find("Tammy"), win.cols[1].rows[1].name:GetText()); win.cols[1].rows[1]:Click(); assert(win.card:IsShown(), "card"); assert(win.card.b[1]:IsShown(), "whisper")
for _, l in ipairs(A.cfg.looks) do A:UseLook(l.id); W.Wait(0.3) end
--# pop-ups: not at login, not in a fight, several become one
W.friends = { { name = "Tamsin", connected = false, className = "Priest" }, { name = "Oswin", connected = false, className = "Hunter" } }; C_FriendList = { GetNumFriends = function() return #W.friends end, GetFriendInfoByIndex = function(i) return W.friends[i] end, ShowFriends = function() end }
--START
A:Set("pop", "all"); W.Event("FRIENDLIST_UPDATE"); W.Wait(13); W.Event("FRIENDLIST_UPDATE"); W.Wait(1); W.friends[1].connected = true; W.Event("FRIENDLIST_UPDATE"); W.Wait(2.5); local _, _, pop = A.view(); assert(pop and pop:IsShown() and pop.t:GetText():find("Tamsin is on")); W.Wait(7); assert(not pop:IsShown())
W.friends[1].connected = false; W.Event("FRIENDLIST_UPDATE"); W.Wait(1); W.Fight(true); W.friends[1].connected = true; W.friends[2].connected = true; W.Event("FRIENDLIST_UPDATE"); W.Wait(3); assert(not pop:IsShown()); W.Fight(false); W.Wait(3); assert(pop:IsShown() and pop.t:GetText():find("are on"), pop.t:GetText())
--# people you met are remembered, and forgotten again
W.group = 2; W.units.party1 = { name = "Hollis", class = "WARLOCK", level = 33 }
--START
W.Event("GROUP_ROSTER_UPDATE"); W.Wait(3); assert(A.B.by.hollis and A.B.by.hollis.metN == 1); A.B.Book().met.hollis.t = time() - 40 * 86400; A.B.Forget(); A.B.Read(); assert(not A.B.by.hollis)
for _, m in ipairs({ "list", "faces", "line" }) do A:Set("mini", m); W.Wait(0.2) end
--# who is here with me
--START
local z = GetRealZoneText(); assert(A.Near({ on = true, place = z }) and not A.Near({ on = true, place = "Ironforge" }) and not A.Near({ on = false, place = z }))
--# covered: no name, nickname, note or other characters
--START
A.hub.stage = function() return true end; local n = A.Shown_({ key = "borin", shown = "Borin" }); assert(n:find("^Friend %d") and A.Shown_({ key = "borin", shown = "Borin" }) == n); A.hub.stage = nil; assert(A.Shown_({ key = "borin", shown = "Borin" }) == "Borin")
