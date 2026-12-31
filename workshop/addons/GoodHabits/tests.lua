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
--# courtesies: lower rank or none, back first, not twice, not in a fight, not for the group, own target back; thanks once
W.player.class = "PRIEST"; W.player.level = 40; for id, x in pairs({ [1243] = { "Fortitude", "Rank 1", 1 }, [1244] = { "Fortitude", "Rank 2", 12 }, [1245] = { "Fortitude", "Rank 3", 24 }, [21562] = { "Prayer", "Rank 1", 48 }, [2061] = { "Flash Heal", "Rank 1", 20 } }) do W.spells[id] = { name = x[1], rank = x[2], lvl = x[3] }; if id ~= 21562 then W.known[id] = true end end
C_Spell.GetSpellLevelLearned = function(id) return W.spells[id] and W.spells[id].lvl or 0 end; UnitIsPVP = function(u) return u == "nameplate3" end; UnitInParty = function(u) return u == "nameplate4" end; UnitInRaid = function() return false end; UnitCanAssist = function(_, u) return UnitIsFriend("player", u) end
for i, n in ipairs({ "Tamsin", "Borin", "Flagged", "Mate" }) do W.units["nameplate" .. i] = { name = n, class = "WARRIOR", level = 40, hp = 100, hpMax = 100 } end W.units.nameplate2.level = 5
W.keys = {}; ClearOverrideBindings = function() assert(not W.combat, "blocked"); W.keys = {} end; SetOverrideBindingClick = function(_, _, k, b) assert(not W.combat); W.keys[k] = b end; C_ChatInfo = C_ChatInfo or {}; C_ChatInfo.PerformEmote = function(e, n) W.said = (W.said or "") .. e .. ">" .. n .. " " end
--START
W.auras.nameplate1 = { { name = "Fortitude", spellId = 1243 } }; A:Set("courtKey", "F8"); A:Set("h.giveBuff", true); W.Wait(0.6); local box, btn, rows = A.N.view(); assert(btn.who == "Borin", "Tamsin has it, in a lower rank: left alone"); A:Set("giveBetter", true); W.Wait(0.6)
assert(btn:IsShown() and btn.who == "Tamsin" and btn:GetAttribute("macrotext"):find("Fortitude\n") and btn:GetAttribute("macrotext"):find("/cleartarget"), tostring(btn:GetAttribute("macrotext"))); assert(W.keys.F8 == "GoodHabitsGive" and btn.why:GetText():find("lower rank"))
W.auras.nameplate1 = { { name = "Fortitude", spellId = 1245 } }; W.Wait(0.6); assert(btn.who == "Borin" and btn:GetAttribute("macrotext"):find("Rank 2"), "a rank they can take"); W.auras.nameplate2 = { { name = "Prayer", spellId = 21562 } }; W.Wait(0.6); assert(not btn:IsShown() and W.keys.F8 == nil, "nobody left: flagged and group don't count")
A:Set("h.buffBack", true); A:Set("h.thank", true); W.auras.nameplate1, W.auras.nameplate2 = {}, {}; W.Wait(0.2); W.Event("UNIT_AURA", "player", { isFullUpdate = false, addedAuras = { { isHelpful = true, duration = 1800, sourceUnit = "nameplate2" }, { isHelpful = true, duration = 12, sourceUnit = "nameplate1" } } }); W.Event("UNIT_AURA", "player", { isFullUpdate = false, addedAuras = { { isHelpful = true, duration = 1800, sourceUnit = "nameplate2" } } })
W.Wait(2.5); assert(btn.who == "Borin" and btn.why:GetText():find("buffed you"), "back first"); assert(W.said == "THANK>Borin ", tostring(W.said)); W.Run(btn, "PostClick", "LeftButton", false); W.Wait(0.6); assert(btn.who == "Tamsin", "then the next")
A:Set("h.heal", true); W.units.nameplate1.hp = 30; W.Wait(0.6); assert(not rows[1]:IsShown(), "nobody whose health stands still"); W.Event("UNIT_HEALTH", "nameplate1"); W.Event("UNIT_HEALTH", "nameplate2"); W.Wait(0.6); assert(rows[1]:IsShown() and rows[1].name:GetText() == "Tamsin" and (W.Peek(rows[1].in_:GetAlpha()) == 1 or error("alpha " .. tostring(W.Peek(rows[1].in_:GetAlpha())) .. tostring(rows[1]:GetAttribute("macrotext")))) and W.Peek(rows[2].in_:GetAlpha()) == 0 and rows[1]:GetAttribute("macrotext"):find("Flash Heal")); assert(not rows[3]:IsShown())
assert(btn:GetAttribute("macrotext"):find("^/cleartarget\n/targetexact Tamsin\n")); assert(W.keys.F8); W.Fight(true); assert(W.keys.F8 == nil, "the key is itself in a fight"); W.Event("UNIT_AURA", "player", W.Hide(1)); W.Wait(1); assert(W.blocked == 0); W.Fight(false); W.Wait(0.6); assert(W.keys.F8 == "GoodHabitsGive", "and back"); W.units.mouseover = { name = "Passer", class = "WARRIOR", level = 40, hp = 10, hpMax = 100 }; for i = 1, 4 do W.units["nameplate" .. i] = nil end W.Wait(0.6); assert(btn.who == "Passer" and rows[1].who == "Passer"); W.units.mouseover = nil; W.Wait(1); assert(btn.who == "Passer" and rows[1].who == "Passer" and rows[1]:IsShown(), "stays a moment"); W.Wait(6); assert(not btn:IsShown() and not rows[1]:IsShown()); assert(A:Arrange(true, true)); W.Wait(0.2); A:Arrange(false, true); for _, k in ipairs({ "giveBuff", "buffBack", "heal", "thank" }) do A:Set("h." .. k, false) end W.Wait(0.3); assert(not btn:IsShown() and not rows[1]:IsShown() and A:Running() == 0)
--# the fishing button: rod, cast, then says how to reel in; the key stands right under the switch
W.keys = {}; W.known[7731] = true; W.spells[7731] = { name = "Fishing" }; ClearOverrideBindings = function() W.keys = {} end; SetOverrideBinding = function(_, _, k, a) W.keys[k] = a end; SetOverrideBindingClick = function(_, _, k, b) W.keys[k] = b end
--START
A:Set("fishBtn", true); A:Set("h.fish", true); W.Wait(0.3); assert(GoodHabitsFish:IsShown() and GoodHabitsFish:GetAttribute("type") == "spell" and GoodHabitsFish.t:GetText() == "Cast"); A:Set("fishKey", "F"); W.Wait(0.2); W.Event("UNIT_SPELLCAST_CHANNEL_START", "player", "x", 7731); assert(GoodHabitsFish.t:GetText() == "Reel in: F" and GoodHabitsFish:GetAttribute("type") == nil); W.Event("UNIT_SPELLCAST_CHANNEL_STOP", "player", "x", 7731); assert(GoodHabitsFish:GetAttribute("type") == "spell"); W.Fight(true); assert(not GoodHabitsFish:IsShown()); W.Fight(false); assert(GoodHabitsFish:IsShown()); A:Set("fishBtn", false); W.Wait(0.2); assert(not GoodHabitsFish:IsShown())
--# thanks: each person has a rest of five minutes of their own
do
  A:Set("on", true); A:Set("h.thank", true); W.units.nameplate1 = { name = "Tamsin", class = "MAGE", level = 40, hp = 100, hpMax = 100, player = true }; W.units.nameplate2 = { name = "Borin", class = "PRIEST", level = 40, hp = 100, hpMax = 100, player = true }; W.Wait(0.3)
  UnitInParty = function() return false end; UnitInRaid = function() return false end; C_ChatInfo = C_ChatInfo or {}; local n, real = {}, C_ChatInfo.PerformEmote or function() end; C_ChatInfo.PerformEmote = function(e, who) n[who] = (n[who] or 0) + 1; return real(e, who) end
  local function buff(u) W.Event("UNIT_AURA", "player", { isFullUpdate = false, addedAuras = { { isHelpful = true, duration = 1800, sourceUnit = u } } }); W.Wait(2.5) end
  buff("nameplate1"); buff("nameplate1"); buff("nameplate2"); assert(n.Tamsin == 1 and n.Borin == 1, "each once " .. tostring(n.Tamsin) .. tostring(n.Borin))
  W.Wait(280); buff("nameplate1"); assert(n.Tamsin == 1, "still resting"); W.Wait(20); buff("nameplate1"); assert(n.Tamsin == 2, "again after five minutes"); C_ChatInfo.PerformEmote = real
end
--# courtesies aim at both names, see people by themselves, and put the game's switch back
do
  W.player.class = "PRIEST"; W.player.level = 40; W.spells[1243] = { name = "Fortitude", rank = "Rank 1", lvl = 1 }; W.known[1243] = true; C_Spell.GetSpellLevelLearned = function(id) return W.spells[id] and W.spells[id].lvl or 0 end
  UnitIsPVP = function() return false end; UnitInParty = function() return false end; UnitInRaid = function() return false end; UnitCanAssist = function(_, u) return UnitIsFriend("player", u) end
  W.units.nameplate1 = { name = "Tamsin", second = "Greyhollow", class = "WARRIOR", level = 40, hp = 100, hpMax = 100 }; W.auras.nameplate1 = {}
  W.cvars.nameplateShowFriendlyPlayers = "0"; W.cvars.nameplateShowOnlyNameForFriendlyPlayerUnits = "0"
  A:Set("on", true); A:Set("h.giveBuff", true); W.Wait(1); local b = GoodHabitsGive
  assert(W.cvars.nameplateShowFriendlyPlayers == "1" and W.cvars.nameplateShowOnlyNameForFriendlyPlayerUnits == "1", "names on")
  assert(b.who == "Tamsin Greyhollow", tostring(b.who)); assert(b:GetAttribute("macrotext"):find("/targetexact Tamsin Greyhollow\n/cast [@target,help,nodead] Fortitude\n", 1, true), b:GetAttribute("macrotext")); assert(b.name:GetText() == "Tamsin")
  assert(A:Arrange(true)); W.Wait(0.2); assert(A.pieces.courtesy.box:IsShown(), "in layout mode"); assert(A.E.PanelOf(A.pieces.courtesy)); A:Arrange(false)
  A:Set("court.size", 60); W.Wait(0.3); assert(b:GetWidth() == 60)
  A:Set("h.giveBuff", false); W.Wait(0.5); assert(W.cvars.nameplateShowFriendlyPlayers == "0" and W.cvars.nameplateShowOnlyNameForFriendlyPlayerUnits == "0", "put back")
end
--# the courtesies have their own page with their own switches; the other choices are called QoL
A:ToggleWindow(); W.Wait(0.2); local P = A.window.body.collectivePage; local names = {}; for _, p in ipairs(A.cfg.pages) do names[p.name] = p end assert(names.QoL and names.Courtesies and not names.Choices); for _, o in ipairs(names.QoL) do assert(not tostring(o[2]):find("court") and o[2] ~= "healAt" and o[2] ~= "thankHow") end
P:OpenNamed("Courtesies"); W.Wait(0.1); for _, k in ipairs({ "giveBuff", "buffBack", "heal", "thank" }) do A:Set("h." .. k, true); W.Wait(0.2); assert(A.db.h[k]) end assert(#A.errs == 0)
--# whoever has it is left alone: seen once is enough, no second time when the game shows us nothing, a stronger one, two ways to see one person
W.player.class = "PRIEST"; W.player.level = 40; for id, x in pairs({ [1243] = { "Fortitude", "Rank 1", 1 }, [21562] = { "Prayer", "Rank 1", 48 }, [2061] = { "Flash Heal", "Rank 1", 20 } }) do W.spells[id] = { name = x[1], rank = x[2], lvl = x[3] }; if id ~= 21562 then W.known[id] = true end end
C_Spell.GetSpellLevelLearned = function(id) return W.spells[id] and W.spells[id].lvl or 0 end; UnitIsPVP = function() return false end; UnitInParty = function() return false end; UnitInRaid = function() return false end; UnitCanAssist = function(_, u) return UnitIsFriend("player", u) end; SPELL_FAILED_AURA_BOUNCED = "A more powerful spell is already active"
W.units.nameplate1 = { name = "Dohx", class = "WARRIOR", level = 40, hp = 100, hpMax = 100, guid = "Player-1-A" }; W.units.nameplate2 = { name = "Dohx", second = "Vale", class = "WARRIOR", level = 40, hp = 20, hpMax = 100, guid = "Player-1-A" }; W.units.nameplate3 = { name = "Dohx", second = "Reed", class = "WARRIOR", level = 40, hp = 20, hpMax = 100, guid = "Player-1-B" }
--START
local N = A.N; A:Set("h.giveBuff", true); W.Wait(0.6); local box, btn, rows = N.view(); assert(btn.id == "Player-1-A")
local function press(ok) local id = btn.id; W.Run(btn, "PostClick", "LeftButton", false); if ok then W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 1243) else W.Event("UI_ERROR_MESSAGE", 1, SPELL_FAILED_AURA_BOUNCED) end W.Wait(0.8); return id end
press(true); assert(btn.id == "Player-1-B", "the next one"); press(false); assert(not btn:IsShown()); W.Wait(400); assert(not btn:IsShown(), "the game shows us none of their buffs: not again all the same"); W.Wait(300); assert(btn.id == "Player-1-B"); W.auras.nameplate3 = { { name = "Fortitude", spellId = 1243 } }; W.Wait(0.6); assert(not btn:IsShown())
W.auras.nameplate1 = { { name = "Fortitude", spellId = 1243 } }; W.auras.nameplate2 = W.auras.nameplate1; W.Wait(0.6); W.auras.nameplate1, W.auras.nameplate2 = nil, nil; W.Wait(0.6); assert(btn.id == "Player-1-A", "we saw it on them and now it is gone")
A:Set("h.heal", true); W.Wait(0.2); for i = 1, 3 do W.Event("UNIT_HEALTH", "nameplate" .. i) end W.Wait(0.6); local n = 0; for _, r in ipairs(rows) do if r:IsShown() then n = n + 1 end end assert(n == 2, "one row for each person"); assert(rows[2].name:GetText() == "Dohx Reed", rows[2].name:GetText()); W.Wait(16); assert(not rows[1]:IsShown())
--# pointing at somebody: not offered again once they have it, a hurt one's row stays while the mouse goes there, and a cast by hand on another doesn't count
W.player.class = "PRIEST"; W.player.level = 40; for id, x in pairs({ [1243] = { "Fortitude", "Rank 1", 1 }, [1244] = { "Fortitude", "Rank 2", 12 }, [2061] = { "Flash Heal", "Rank 1", 20 } }) do W.spells[id] = { name = x[1], rank = x[2], lvl = x[3] }; W.known[id] = true end
C_Spell.GetSpellLevelLearned = function(id) return W.spells[id] and W.spells[id].lvl or 0 end; UnitIsPVP = function() return false end; UnitInParty = function() return false end; UnitInRaid = function() return false end; UnitCanAssist = function(_, u) return UnitIsFriend("player", u) end; SPELL_FAILED_AURA_BOUNCED = "stronger"
W.ann = { name = "Ann", class = "WARRIOR", level = 40, hp = 20, hpMax = 100, guid = "Player-1-Ann" }; W.units.nameplate1 = W.ann; W.units.mouseover = W.ann
--START
local N = A.N; A:Set("h.giveBuff", true); A:Set("h.heal", true); W.Wait(0.6); local box, btn, rows = N.view(); assert(btn.id == "Player-1-Ann" and rows[1].who == "Ann"); W.units.mouseover = nil; W.Wait(1); assert(rows[1].who == "Ann" and rows[1]:IsShown() and not rows[2]:IsShown(), "the row waits for the mouse")
W.Run(btn, "PostClick", "LeftButton", false); W.Event("UNIT_SPELLCAST_SENT", "player", "Annabel", "c2", 1244); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "c2", 1244); W.Wait(3.5); assert(btn.id == "Player-1-Ann", "that was Annabel")
W.units.mouseover = W.ann; W.Wait(0.5); W.Run(btn, "PostClick", "LeftButton", false); W.Event("UNIT_SPELLCAST_SENT", "player", "Ann", "c3", 1244); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "c3", 1244); W.units.mouseover = nil; W.auras.nameplate1 = { { name = "Fortitude", spellId = 1244 } }; W.Wait(0.6); assert(not btn:IsShown(), "she has it")
A:Set("giveBetter", true); W.auras.nameplate1 = { { name = "Fortitude", spellId = 1243 } }; W.Wait(0.6); assert(btn.why:GetText():find("lower rank")); W.Run(btn, "PostClick", "LeftButton", false); W.Event("UI_ERROR_MESSAGE", 1, "stronger"); W.Wait(5); assert(not btn:IsShown(), "a stronger one: left alone")
W.units.nameplate2 = { name = "Ann", second = "Vale", class = "WARRIOR", level = 40, hp = 20, hpMax = 100, guid = "Player-1-Ann" }; W.Event("UNIT_HEALTH", "nameplate2"); W.Wait(1); assert(rows[1].who == "Ann Vale" and not rows[2]:IsShown(), "one row, the full name")
--# the courtesy key can be set at the button itself, also to a button of the mouse
--START
A:Set("h.giveBuff", true); W.Wait(0.3); assert(A:Arrange(true)); W.Wait(0.2); local list = A.E.PanelOf(A.pieces.courtesy); local o; for _, l in ipairs(list) do if l[1] == "key" then o = l end end assert(o and o[3] == "Key")
A:Arrange(false); local r = CreateFrame("Frame", nil, UIParent); local b = o[2](r, 116); b:Read(); assert(b.text:GetText() == "Set a key"); W.Run(b, "OnMouseDown", "Button4"); assert(A.db.courtKey == "", "not asked yet")
b:GetScript("OnClick")(b); assert(b.text:GetText() == "Press a key"); W.Run(b, "OnMouseDown", "LeftButton"); assert(A.db.courtKey == ""); W.Run(b, "OnMouseDown", "Button4"); assert(A.db.courtKey == "BUTTON4" and b.text:GetText() == "Key: BUTTON4")
b:GetScript("OnClick")(b); W.Run(b, "OnKeyDown", "G"); assert(A.db.courtKey == "G"); b:GetScript("OnClick")(b); W.Run(b, "OnKeyDown", "ESCAPE"); assert(A.db.courtKey == "" and #A.errs == 0)
--# the courtesy key at the side of the Editor page: it is kept, and Undo gives the old one back
--START
A:Set("h.giveBuff", true); A:ToggleWindow(); W.Wait(0.2); A.window.body.collectivePage:OpenNamed("Editor"); W.Wait(0.3); local P = A.E.P; P.kind = "courtesy"; P.part = "*"; P:Side(); P:Read(); W.Wait(0.2)
local function find(f, text) for _, c in ipairs({ f:GetChildren() }) do if c:IsVisible() and c.text and c.text.GetText and c.text:GetText() == text then return c end local x = find(c, text); if x then return x end end end
local b = find(A.window, "Set a key"); assert(b, "the key stands at the side"); b:GetScript("OnClick")(b); W.Run(b, "OnMouseDown", "Button5"); W.Wait(0.2); assert(A.db.courtKey == "BUTTON5" and b.text:GetText() == "Key: BUTTON5", tostring(A.db.courtKey))
local u = find(A.window, "Undo") or find(A.window, "One step back"); assert(u, "undo"); u:GetScript("OnClick")(u); W.Wait(0.2); assert(A.db.courtKey == "" and b.text:GetText() == "Set a key" and #A.errs == 0)
