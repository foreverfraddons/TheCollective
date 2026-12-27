--# your name is swapped wherever it is written, and only whole words
W.maybe.ChatFrameUtil = 1; EnumerateFrames = function(f) local seen = f == nil; for _, x in ipairs(W.frames) do if seen then return x end if x == f then seen = true end end end
--START
local f = CreateFrame("Frame", nil, UIParent); local t = f:CreateFontString(); t:SetFont("x", 12); t:SetText("Fatedfr won")
A:Set("alias", "Maskie"); A.GoLive(true); W.Wait(0.2); local N = A.N
assert(N.Text("Fatedfr won") == "Maskie won"); assert(N.Text("Fatedfr-Emberfall: hi") == "Maskie: hi"); assert(N.Text("Fatedfrown") == "Fatedfrown"); assert(StageName:Name("player", W.Hide("x")) == "Maskie"); assert(StageName:Text(W.Hide("x")) ~= "Maskie")
assert(W.cvars.UnitNameOwn == "0"); local lamp = A.view(); assert(lamp:IsShown())
A.GoLive(false); W.Wait(0.2); assert(W.cvars.UnitNameOwn == "1"); assert(StageName:Name("player", "Fatedfr") == "Fatedfr"); assert(not lamp:IsShown())
--# whispers become bars, hidden ones are dropped; Battle.net friends become parts; others too
C_BattleNet = { GetFriendAccountInfo = function(i) return { battleTag = "Gamer#1234", accountName = "|Kq1|k" } end }; BNGetNumFriends = function() return 1 end; W.units.party1 = { name = "Tamsin", class = "MAGE" }
--START
A.GoLive(true); W.Wait(0.2); local N = A.N
local s, m = N.Filter(nil, "CHAT_MSG_WHISPER", "secret plan", "Borin"); assert(s == false and not m:find("secret")); assert(N.Filter(nil, "CHAT_MSG_WHISPER", W.Hide("a"), "Borin") == true); assert(N.Filter(nil, "CHAT_MSG_SAY", W.Hide("a"), "Borin") == false)
assert(N.Text("Gamer#1234 is online") == "Friend 1 is online"); assert(N.Name("party1", "Tamsin") == "Tamsin"); A:UseLook("cast"); W.Wait(0.2); assert(N.Name("party1", "Tamsin") == "Player 1" and N.Name("party1", "Tamsin") == "Player 1")
--# the curtain, also in a fight; covers; the check page is honest
A.GoLive(true); W.Fight(true); SlashCmdList.STAGECURTAIN(); local _, _, c = A.view(); assert(c:IsShown()); SlashCmdList.STAGECURTAIN(); assert(not c:IsShown()); W.Fight(false)
A:UseLook("curtain"); W.Wait(0.2); local _, cov = A.view(); assert(cov.chat:IsShown() and cov.map:IsShown())
local n = 0; for _, x in ipairs(A.Checks()) do if x[1] == "no" then n = n + 1 end end; assert(n >= 3); A:Set("on", false); W.Wait(0.2); assert(not cov.chat:IsShown() and #A.Checks() == 1)
--# accented names are hidden too, parts of longer words are not
W.player.name = "Élan"
--START
A.GoLive(true); W.Wait(0.2); local N = A.N; assert(N.Text("[Élan]: hi, Élan!") == "[Streamer]: hi, Streamer!", N.Text("[Élan]: hi, Élan!")); assert(N.Text("Élanor and Élan-Realm went") == "Élanor and Streamer went", N.Text("Élanor and Élan-Realm went"))
--# names next to quotes, dots and colour codes
--START
A.GoLive(true); W.Wait(0.2); local N = A.N; for _, t in ipairs({ "%s’s pet", "%s…", "“%s”", "|cffc69b6d%s|r", "|r%s", "|cfff48cba[%s]|r" }) do assert(N.Text(t:format("Fatedfr")) == t:format("Streamer"), N.Text(t:format("Fatedfr"))) end assert(N.Text("xFatedfr") == "xFatedfr")
--# a friend without a name (empty, spaces, one letter, colour codes) never touches any text; leaving the stage puts every text back
local TAGS = { "", " ", "a#1", "|cff", "#12", "Gamer#1234" }
C_BattleNet = { GetFriendAccountInfo = function(i) return { battleTag = TAGS[i], accountName = i == 2 and "" or i == 3 and "|Kq1|k" or nil } end }; BNGetNumFriends = function() return #TAGS end
W.maybe.UNKNOWNOBJECT = 1; EnumerateFrames = function(f) local seen = f == nil; for _, x in ipairs(W.frames) do if seen then return x end if x == f then seen = true end end end
--START
A.sv.global.alts[""] = true; A.sv.global.alts["ab"] = true
local f = CreateFrame("Frame", nil, UIParent); local t = f:CreateFontString(); t:SetFont("x", 12); t:SetText("Gamer and Gamers: |cffffd200Game Menu|r")
A.GoLive(true); W.Wait(0.2); assert(A.N.Text("Skip") == "Skip" and A.N.Text("|cffa47fQuesticus|r") == "|cffa47fQuesticus|r" and A.N.Text("") == ""); assert(t:GetText():find("^Friend %d+ and Gamers: |cffffd200Game Menu|r$"), t:GetText())
A.GoLive(false); assert(t:GetText() == "Gamer and Gamers: |cffffd200Game Menu|r", t:GetText())
