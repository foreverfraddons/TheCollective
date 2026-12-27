--# a fresh install does nothing at all
assert(A.H.Listening() == 0); for _, v in pairs(A.db.h) do assert(v == false) end
--# repairs, but keeps the gold you want to keep
CanMerchantRepair = function() return true end; GetRepairAllCost = function() return 50000, true end; RepairAllItems = function(g) W.repaired = g and "guild" or "own" end; CanGuildBankRepair = function() return true end; GetGuildBankWithdrawMoney = function() return W.limit or -1 end
--START
A:Set("h.repair", true); W.Wait(0.1); W.Event("MERCHANT_SHOW"); assert(W.repaired == "own"); W.repaired = nil
A:Set("keep", 500); W.Event("MERCHANT_SHOW"); assert(W.repaired == nil); A:Set("keep", 0); A:Set("guildBank", true); W.Event("MERCHANT_SHOW"); assert(W.repaired == "guild"); W.limit = 10; W.Event("MERCHANT_SHOW"); assert(W.repaired == "own")
--# restock: right amount, packs, not more than the money, never what costs tokens
W.items[1] = { id = 1, name = "Rune" }; W.items[2] = { id = 2, name = "Arrow" }; W.items[3] = { id = 3, name = "Badge" }
W.shop = { { 1, { name = "Rune", price = 1000, stackCount = 1, numAvailable = -1 } }, { 2, { name = "Arrow", price = 10, stackCount = 200, numAvailable = -1 } }, { 3, { name = "Badge", price = 1, stackCount = 1, hasExtendedCost = true } } }
W.bought = {}
GetMerchantNumItems = function() return #W.shop end; GetMerchantItemID = function(i) return W.shop[i][1] end; C_MerchantFrame = { GetItemInfo = function(i) return W.shop[i][2] end }; GetMerchantItemMaxStack = function() return 10 end
BuyMerchantItem = function(i, n) W.bought[i] = (W.bought[i] or 0) + (n or W.shop[i][2].stackCount) end
--START
A.db.stock[1], A.db.stock[2], A.db.stock[3] = 25, 500, 5; W.bags[0] = { { itemID = 1, stackCount = 5 } }
A:Set("h.restock", true); W.Wait(0.1); W.Event("MERCHANT_SHOW"); assert(W.bought[1] == 20, W.bought[1]); assert(W.bought[2] == 600); assert(W.bought[3] == nil)
W.bought = {}; W.player.money = 3500; W.Event("MERCHANT_SHOW"); assert(W.bought[1] == 3)
--# the loot feed joins the same thing, counts money, and goes quiet
W.maybe.LOOT_ITEM_SELF_MULTIPLE, W.maybe.LOOT_ITEM_PUSHED_SELF_MULTIPLE, W.maybe.LOOT_ITEM_PUSHED_SELF = 1, 1, 1
LOOT_ITEM_SELF = "You receive loot: %s."; LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."; W.items[9] = { id = 9, name = "Silk" }
--START
A:Set("h.feed", true); W.Wait(0.2)
local l = "|cffffffff|Hitem:9::|h[Silk]|h|r"
W.Event("CHAT_MSG_LOOT", "You receive loot: " .. l .. "x3."); W.Event("CHAT_MSG_LOOT", "You receive loot: " .. l .. "."); W.Event("CHAT_MSG_LOOT", W.Hide("x"))
W.player.money = W.player.money + 200; W.Event("PLAYER_MONEY"); W.player.money = W.player.money + 100; W.Event("PLAYER_MONEY")
local f = A.pieces.feed.frame; assert(f.rows[1].text:GetText():find("3"), f.rows[1].text:GetText()); assert(f.rows[2].text:GetText():find("Silk.*x4"), f.rows[2].text:GetText())
W.Wait(14); assert(not f.rows[1]:IsShown()); assert(A:Running() == 0)
--# fishing: rod, cast, reel in, and the key is itself again in a fight
W.keys = {}; W.known[7731] = true; W.spells[7731] = { name = "Fishing" }
ClearOverrideBindings = function() assert(not W.combat, "blocked"); W.keys = {} end; SetOverrideBinding = function(_, _, k, a) assert(not W.combat); W.keys[k] = a end; SetOverrideBindingClick = function(_, _, k, b) assert(not W.combat); W.keys[k] = b end
--START
A:Set("fishKey", "F"); A:Set("h.fish", true); W.Wait(0.2); assert(W.keys.F == "GoodHabitsRod"); assert(GoodHabitsRod:GetAttribute("spell") == "Fishing")
W.Event("UNIT_SPELLCAST_CHANNEL_START", "player", "x", 7731); assert(W.keys.F == "INTERACTTARGET"); assert(W.cvars.SoftTargetInteract == "3")
W.Event("UNIT_SPELLCAST_CHANNEL_STOP", "player", "x", 7731); assert(W.keys.F == "GoodHabitsRod"); assert(W.cvars.SoftTargetInteract == "0")
W.Fight(true); assert(W.keys.F == nil); W.Fight(false); assert(W.keys.F == "GoodHabitsRod"); A:Set("h.fish", false); W.Wait(0.2); assert(W.keys.F == nil)
--# invites: friends after three seconds, strangers never
C_FriendList = { IsFriend = function(g) return g == "good" end }; AcceptGroup = function() W.joined = true end; StaticPopup_Hide = function() end; C_BattleNet = {}; IsGuildMember = function() return false end
--START
A:Set("h.invite", true); W.Wait(0.1)
W.Event("PARTY_INVITE_REQUEST", "Bad", false, false, false, false, false, "bad"); W.Wait(4); assert(not W.joined)
W.Event("PARTY_INVITE_REQUEST", "Tamsin", false, false, false, false, false, "good"); W.Wait(2); assert(not W.joined); W.Wait(1.3); assert(W.joined)
--# combat text takes hidden numbers; crosshair in a fight; three views; coin on the best reward
GetNumQuestChoices = function() return 2 end; GetQuestItemLink = function(_, i) return "item:" .. i end; GetQuestItemInfo = function() return "", 1, 1 end; W.items[1] = { id = 1, name = "a", price = 5 }; W.items[2] = { id = 2, name = "b", price = 9 }
--START
QuestInfoRewardsFrame = { RewardButtons = { CreateFrame("Frame", nil, UIParent), CreateFrame("Frame", nil, UIParent) } }; for _, b in ipairs(QuestInfoRewardsFrame.RewardButtons) do b:SetSize(9, 9); b:SetPoint("CENTER") end
A:Set("h.text", true); A:Set("h.cross", true); A:Set("h.coin", true); W.Wait(0.2)
W.Fight(true); W.Event("UNIT_COMBAT", "player", "WOUND", "", W.Hide(55), 1); W.Event("UNIT_COMBAT", "player", "DODGE", "", 0, 1); W.Event("UNIT_COMBAT", "player", "HEAL", "", 80, 1); W.Fight(false)
W.Event("QUEST_COMPLETE")
A:ToggleWindow(); for _, v in ipairs({ "tiles", "say", "moment" }) do A:Set("view", v); W.Wait(0.2) end
--# after the review: repair and restock together keep what you want to keep; the feed forgets old lines; codes don't bring a shopping list
CanMerchantRepair = function() return true end; GetRepairAllCost = function() return 40000, true end; RepairAllItems = function() W.repaired = true end; W.player.money = 100000; GetMerchantNumItems = function() return 1 end; GetMerchantItemID = function() return 77 end; GetMerchantItemMaxStack = function() return 20 end; C_MerchantFrame = { GetItemInfo = function() return { name = "Bandage", price = 1000, stackCount = 1, numAvailable = -1 } end }; BuyMerchantItem = function(_, n) W.bought = (W.bought or 0) + (n or 1) end
--START
A:Set("keep", 5); A.db.stock[77] = 20; A:Set("h.repair", true); A:Set("h.restock", true); W.Wait(0.1); W.Event("MERCHANT_SHOW"); assert(W.repaired and W.bought == 10, tostring(W.bought))
local d = A.Copy(A.db); d.stock = { [5] = 999 }; assert(A:Import(A.Encode("goodhabits", d), "x")); assert(A.db.stock[77] == 20 and A.db.stock[5] == nil)
