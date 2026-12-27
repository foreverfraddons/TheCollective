--# lines come from the game's own window, land in the right tab, and are counted
W.chatTypes()
--START
W.gameChat("[Party] Tamsin: hello", "PARTY"); W.gameChat("[Guild] Oswin: hi there", "GUILD"); W.gameChat("Borin whispers: secret", "WHISPER"); W.Wait(0.2)
local box, _, unread = A.view(); assert(box:IsShown() and #box.lines._msg == 3, #box.lines._msg); assert(unread[2] == 1 and unread[3] == 1 and unread[4] == 1); assert(ChatFrame1:GetAlpha() == 0); ChatFrame1:SetAlpha(0.7); assert(ChatFrame1:GetAlpha() == 0)
box.tabs[3]:Click(); assert(#box.lines._msg == 1 and unread[3] == nil); A:Set("on", false); W.Wait(0.1); assert(ChatFrame1:GetAlpha() == 1 and not box:IsShown())
--# hidden lines are shown and never read; links, short names, my name, search, copy
W.chatTypes()
--START
W.gameChat(W.Hide("something"), "RAID"); W.gameChat("|Hchannel:channel:2|h[2. Trade - City]|h Hollis: see https://x.y/z now", "CHANNEL2"); W.gameChat("[Party] Borin: Fatedfr come here", "PARTY"); W.gameChat("[Party] Fatedfr: coming", "PARTY"); W.Wait(0.2)
local box = A.view(); local m = box.lines._msg; assert(W.Peek(m[1]) == "something"); assert(m[2]:find("%[2%. Trade%]") and m[2]:find("Haddon:BlahBlah:https://x.y/z")); assert(A.L.all[3].hit and not A.L.all[4].hit)
box.find.box:SetText("hollis"); assert(#box.lines._msg == 1); box.find.box:SetText(""); assert(#box.lines._msg == 4); A.Copy_("borin"); local _, c = A.view(); assert(c:IsShown() and c.e:GetText():find("Borin: Fatedfr come here") and not c.e:GetText():find("|")); A.Link_(nil, "addon:BlahBlah:https://x.y/z"); assert(c.e:GetText() == "https://x.y/z")
--# loot folds into one line, the loot tab shows all of it
W.chatTypes(); W.maybe.GOLD_AMOUNT = 1; W.maybe.SILVER_AMOUNT = 1; W.maybe.COPPER_AMOUNT = 1; GOLD_AMOUNT = "%d Gold"; SILVER_AMOUNT = "%d Silver"; COPPER_AMOUNT = "%d Copper"
--START
W.gameChat("You receive loot: [Silk]x3.", "LOOT"); W.gameChat("You receive loot: [Rag].", "LOOT"); W.gameChat("You loot 1 Gold, 2 Silver", "MONEY"); W.Wait(0.5); local box = A.view(); assert(#box.lines._msg == 0); W.Wait(5); assert(#box.lines._msg == 1 and box.lines._msg[1]:find("4 items"), box.lines._msg[1]); box.tabs[5]:Click(); assert(#box.lines._msg == 3, #box.lines._msg); box.tabs[1]:Click(); A.Link_(nil, "addon:BlahBlah:loot"); assert(#box.lines._msg == 4)
--# where I left off; fading; history over a reload without whispers; another chat addon
W.chatTypes()
--START
A.Left("away"); W.gameChat("[Guild] Oswin: hi", "GUILD"); W.gameChat("[Guild] Oswin: anyone", "GUILD"); A.Back(); local box = A.view(); assert(box.back:IsShown() and box.back.text:GetText() == "2 lines since you left"); box.back:Click(); assert(not box.back:IsShown())
W.Wait(30); assert(box:GetAlpha() < 0.5); assert(A:Running() == 0, A:Running()); W.gameChat("Borin whispers: x", "WHISPER"); assert(box:GetAlpha() == 1); W.Event("PLAYER_LOGOUT"); local h = A.sv.global.hist[A.char]; assert(#h == 3 or #h == 2, #h); for _, e in ipairs(h) do assert(e[2] ~= "whisper") end
W.loaded = { EllesmereUIChat = true }; A:Switch(); W.Wait(0.1); assert(A.held == "EllesmereUIChat" and not box:IsShown() and ChatFrame1:GetAlpha() == 1)
for _, l in ipairs(A.cfg.looks) do A:UseLook(l.id); W.Wait(0.2) end
--# after the review: www links, own lines with the game's time, two equal loots, whispers as bars while streaming
W.chatTypes()
--START
local L = A.L; assert(L.Polish("see https://www.x.y/z", A.db) == "see |cff7fb8e0|Haddon:BlahBlah:https://www.x.y/z|h[https://www.x.y/z]|h|r", L.Polish("see https://www.x.y/z", A.db)); assert(not L.Hit("18:05 [Party] [Fatedfr]: hi") and L.Hit("18:05 [Party] [Borin]: hi Fatedfr"))
W.gameChat("You receive loot: [Silk].", "LOOT"); W.gameChat("You receive loot: [Silk].", "LOOT"); assert(#L.all == 2, #L.all); W.gameChat("Borin whispers: secret", "WHISPER"); local box = A.view(); A.hub.stage = function() return true end; A.hub.onStage.blahblah(); local m = box.lines._msg; for _, t in ipairs(m) do assert(not t:find("secret")) end; A.hub.stage = nil
