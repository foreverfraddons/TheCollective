--# rogue: Riposte lights up in the middle, on the bar and beside you, with its sound once; off again when it is gone
W.player.class = "ROGUE"; W.spells[14251] = { name = "Riposte" }; W.spells[1752] = { name = "Sinister Strike" }; W.known[14251] = true; W.known[1752] = true
W.can = {}; C_Spell.IsSpellUsable = function(id) return W.can[id] == true, false end; W.slots[3] = { "spell", 14251 }; W.slots[4] = { "macro", 14251, sub = "spell" }; for i = 1, 12 do local b = CreateFrame("CheckButton", "ActionButton" .. i, UIParent); b.action = i; b:SetSize(36, 36); b:SetPoint("CENTER", i * 40, -300) end
--START
local mid, side = A.frames(); assert(not mid:IsShown() and not side:IsShown()); A.R.Change(function(l) l[1].snd = "bell" end); W.Wait(0.1); W.sounds = 0
W.Fight(true); W.Wait(0.5); assert(not mid:IsShown()); W.can[14251] = true; W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.1)
assert(mid:IsShown() and mid.word:GetText() == "Riposte" and side:IsShown() and side.r[1].word:GetText() == "Riposte"); local m3, m4 = A.marks[ActionButton3], A.marks[ActionButton4]; assert(m3:IsShown() and m4:IsShown() and not A.marks[ActionButton5]); W.Wait(1); assert(W.sounds == 1, W.sounds); W.cds[14251] = { W.now, 1.5 }; W.Wait(0.6); assert(mid:IsShown(), "the short wait is no cooldown"); W.cds[14251] = nil
W.cds[14251] = { W.now, 6 }; W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.5); assert(not mid:IsShown(), "used: it comes back later"); W.cds[14251] = nil; W.Wait(0.3); assert(mid:IsShown()); W.can[14251] = nil; W.Wait(0.4); assert(not mid:IsShown() and not side:IsShown() and not m3:IsShown() and not m4:IsShown())
W.Fight(false); W.Wait(0.3); assert(A:Running() == 0); assert(W.blocked == 0)
--# each way on its own, and each ability with its own
W.player.class = "WARRIOR"; for id, n in pairs({ [7384] = "Overpower", [6572] = "Revenge" }) do W.spells[id] = { name = n }; W.known[id] = true end C_Spell.IsSpellUsable = function(id) return true, false end
--START
local mid, side = A.frames(); W.Wait(0.3); assert(mid.word:GetText() == "Overpower" and side.r[2]:IsShown())
A.R.Change(function(l) l[1].mid = false; l[2].side = false end); W.Wait(0.2); assert(mid.word:GetText() == "Revenge" and side.r[1].word:GetText() == "Overpower" and not side.r[2]:IsShown())
for _, q in ipairs({ { "mid", true, false }, { "side", false, true }, { "bars", false, false }, { "all", true, true } }) do A:UseLook(q[1]); W.Wait(0.2); assert(mid:IsShown() == q[2] and side:IsShown() == q[3], q[1]) end
A.R.Change(function(l) l[1], l[2] = l[2], l[1] end); W.Wait(0.1); assert(A.R.List()[1].id == 6572); A.R.Reset(); W.Wait(0.1); assert(A.R.List()[1].id == 7384 and #A.R.List() == 4)
--# the game hides whether it can be used: the swings tell, for five seconds, and a cast ends it
W.player.class = "WARRIOR"; W.units.target = { name = "Raider", enemy = true, npc = true, class = "WARRIOR" }; for id, n in pairs({ [7384] = "Overpower", [6572] = "Revenge" }) do W.spells[id] = { name = n }; W.known[id] = true end C_Spell.IsSpellUsable = function(id) return W.Hide(false), W.Hide(false) end
--START
local mid = A.frames(); W.Fight(true); W.Event("UNIT_COMBAT", "target", "WOUND", "", W.Hide(5), 1); W.Wait(0.2); assert(not mid:IsShown())
W.Event("UNIT_COMBAT", "target", "DODGE", "", W.Hide(0), 1); W.Wait(0.2); assert(mid:IsShown() and mid.word:GetText() == "Overpower"); W.Wait(5.3); assert(not mid:IsShown(), "over")
W.Event("UNIT_COMBAT", "player", "BLOCK", "", W.Hide(0), 1); W.Wait(0.2); assert(mid.word:GetText() == "Revenge" and mid:IsShown()); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 6572); W.Wait(0.3); assert(not mid:IsShown())
W.Event("UNIT_COMBAT", "target", "DODGE", "", W.Hide(0), 1); W.Event("PLAYER_TARGET_CHANGED"); W.Wait(0.2); assert(not mid:IsShown(), "another target")
--# what the game itself lights up; dead shows nothing
W.player.class = "MAGE"; W.spells[12536] = { name = "Clearcasting" }
--START
local mid, side = A.frames(); W.Event("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", 12536); W.Wait(0.2); assert(mid:IsShown() and mid.word:GetText() == "Clearcasting" and side:IsShown()); A:Set("game", false); W.Wait(0.2); assert(not mid:IsShown()); A:Set("game", true); W.Wait(0.2)
W.Event("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", 12536); W.Wait(0.2); assert(not mid:IsShown()); assert(A.K.text == "", "no key for a class without answers"); A:Set("key", "F"); W.Wait(0.2); assert(not W.keys.F, "the key keeps its normal job")
--# the key: your order, then the filler; not while fighting; a list too long for the game is cut, the filler stays
W.player.class = "ROGUE"; W.spells[14251] = { name = "Riposte" }; W.spells[1752] = { name = "Sinister Strike" }; W.spells[53] = { name = "Backstab" }; for i = 1, 10 do W.spells[900 + i] = { name = ("A spell with a long name %02d"):format(i) }; W.known[900 + i] = true end W.known[14251] = true; W.known[1752] = true; W.known[53] = true
--START
A:Set("key", "SHIFT-F"); W.Wait(0.2); local key, top = A.K.view(); assert(W.keys["SHIFT-F"] == "SecondNatureKey"); assert(key:GetAttribute("type") == "macro" and key:GetAttribute("macrotext") == "/cast Riposte\n/cast Sinister Strike", key:GetAttribute("macrotext"))
assert(not A.R.Add("Nonsense")); assert(A.R.Add("Backstab")); A.db.fill.ROGUE = 0; A:Changed("fill"); W.Wait(0.2); assert(key:GetAttribute("macrotext") == "/cast Riposte\n/cast Backstab")
W.Fight(true); A.R.Change(function(l) l[1], l[2] = l[2], l[1] end); W.Wait(0.3); assert(key:GetAttribute("macrotext") == "/cast Riposte\n/cast Backstab" and W.blocked == 0); W.Fight(false); W.Wait(0.2); assert(key:GetAttribute("macrotext") == "/cast Backstab\n/cast Riposte")
A.db.fill.ROGUE = nil; for i = 1, 10 do A.R.Add(("A spell with a long name %02d"):format(i)) end W.Wait(0.2); local t = key:GetAttribute("macrotext"); assert(#t <= 255 and t:find("Sinister Strike$"), t)
A:Set("on", false); W.Wait(0.2); assert(not W.keys["SHIFT-F"]); A:Set("on", true); W.Wait(0.2); assert(W.keys["SHIFT-F"])
--# the big one can be clicked: only in a fight, right where it stands, never while you arrange
W.player.class = "ROGUE"; W.spells[14251] = { name = "Riposte" }; W.known[14251] = true
--START
local key, top = A.K.view(); assert(not top._drivers or not top._drivers.visibility); A:Set("mid.click", true); W.Wait(0.2); assert(top._drivers.visibility == "[combat]show;hide")
A:MoveTo("mid", 200, 100); W.Wait(0.2); local x, y = A.Spot(top); assert(math.abs(x - 200) < 1 and math.abs(y - 100) < 1, x .. " " .. y); A:Arrange(true); W.Wait(0.1); assert(not top._drivers.visibility); A:Arrange(false); W.Wait(0.1); assert(top._drivers.visibility)
A:Set("show.mid", false); W.Wait(0.2); assert(not top._drivers.visibility)
--# lockboxes: easiest first, the next one after it, too hard and used ones are left alone
W.player.class = "ROGUE"; W.spells[1804] = { name = "Pick Lock" }; W.known[1804] = true; W.items = { [4633] = { id = 4633, name = "Heavy Bronze Lockbox", class = 15 }, [4636] = { id = 4636, name = "Strong Iron Lockbox", class = 15 }, [5] = { id = 5, name = "Box, open", class = 15 } }
W.lock = { [4633] = { 25, true }, [4636] = { 125, false } }; C_SkillInfo = { GetSkillLineInfoByID = function(id) return id == 633 and { name = "Lockpicking", rank = W.rank or 100, tempPoints = 0, modifier = 5 } or nil end }; LOCKED = "Locked"
C_TooltipInfo = {}; C_TooltipInfo.GetBagItem = function(b, s) local i = W.bags[b] and W.bags[b][s]; local l = i and W.lock[i.itemID]; if not l or i.open then return { lines = { { leftText = "x" } } } end return { lines = { { leftText = "x" }, { leftText = "Locked" }, { leftText = "Requires Lockpicking (" .. l[1] .. ")", leftColor = l[2] and { r = 1, g = 1, b = 1 } or { r = 1, g = 0.12, b = 0.12 } } } } end
W.bags[0] = { { itemID = 4636, stackCount = 1 }, { itemID = 5, stackCount = 1 }, { itemID = 4633, stackCount = 1 }, { itemID = 4633, stackCount = 1 } }
--START
A:Set("lock.key", "F9"); W.Wait(0.4); local box, btn = A.L.view(); assert(btn:IsShown() and btn.n:GetText() == "2" and btn.why:GetText():find("2 to pick, 1 too hard", 1, true), btn.why:GetText()); assert(btn:GetAttribute("spell") == "Pick Lock" and btn:GetAttribute("target-bag") == 0 and btn:GetAttribute("target-slot") == 3 and W.keys.F9 == "SecondNaturePick")
assert(box._drivers.visibility == "[combat]hide;show"); W.casts = { player = { name = "x", s = W.now, d = 5 } }; btn:GetScript("PreClick")(btn); assert(btn:GetAttribute("type") == nil, "hands full"); W.casts = nil
W.bags[0][3].open = true; W.Event("BAG_UPDATE_DELAYED"); W.Wait(0.4); assert(btn:GetAttribute("target-slot") == 4 and btn.why:GetText():find("^1 to pick"), tostring(btn:GetAttribute("target-slot")) .. btn.why:GetText()); W.bags[0][2], W.bags[0][4] = W.bags[0][4], W.bags[0][2]; btn:GetScript("PreClick")(btn); assert(btn:GetAttribute("target-slot") == 2, "it moved: the click follows")
W.bags[0][2] = nil; W.Fight(true); W.Event("BAG_UPDATE_DELAYED"); W.Wait(0.4); assert(W.blocked == 0); W.Fight(false); W.Wait(0.4); assert(not btn:IsShown() and not W.keys.F9 and btn:GetAttribute("type") == nil)
A:Set("lock.hard", true); W.Wait(0.3); assert(A.L.skill == 105); assert(btn:IsShown() and btn.why:GetText() == "Needs 125" and btn:GetAttribute("type") == nil and not W.keys.F9)
--# damaged lists are mended
A.db.list = { ROGUE = { 5, { id = "x" }, { id = 14251, snd = "zz", key = 1 } }, [3] = 1 }; A.db.fill = { ROGUE = "x" }; A.cfg.check(A.db); assert(#A.db.list.ROGUE == 1 and A.db.list.ROGUE[1].snd == "none" and A.db.list[3] == nil and A.db.fill.ROGUE == nil)
--# steps back while Any Second has the reactions, and is back when it doesn't
W.player.class = "ROGUE"; W.spells[14251] = { name = "Riposte" }; W.known[14251] = true; W.can = { [14251] = true }; C_Spell.IsSpellUsable = function(id) return W.can[id] == true, false end
--START
local mid, side = A.frames(); A:Set("key", "F"); W.Wait(0.3); assert(mid:IsShown() and W.keys.F); local o = { db = { k = { on = true, key = "F" } }, Live = function() return true end }; A.hub.addons.anysecond = o; A:Changed("key"); W.Wait(0.3); assert(not mid:IsShown() and not side:IsShown() and not W.keys.F)
W.Fight(true); W.Wait(0.5); assert(not mid:IsShown() and A:Running() == 0); W.Fight(false); o.db.k.on = false; A:Changed("key"); W.Wait(0.3); assert(mid:IsShown() and W.keys.F and W.blocked == 0); o.db.k.on = true; o.db.k.key = ""; A:Changed("key"); W.Wait(0.3); assert(not mid:IsShown() and W.keys.F, "without a key there, this one keeps its own")
