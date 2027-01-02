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
--# stealth vision: the measured distances, and what talents, gear and a low rank do to them
W.player.class = "ROGUE"; W.player.level = 4; W.known[1784] = true
--START
local S = A.S; local function yd(l, p) return math.floor(S.Sees(l, p) * 100 + 0.5) / 100 end
assert(yd(4) == 1.5 and yd(5) == 1.67 and yd(6) == 2.5 and yd(7) == 3.33, "a creature"); assert(yd(4, true) == 9 and yd(5, true) == 10.5 and yd(3, true) == 7.5, "a player"); assert(yd(8) == 7.5, "from four levels on it counts double"); assert(yd(60) == 30 and yd(-1) == yd(14), "at most 30, a skull is ten above")
A:Set("sight.extra", 3); assert(yd(7) == 1.5 and yd(4, true) == 4.5); A:Set("sight.extra", 0); W.known[13958] = true; C_Spell.GetSpellDescription = function(id) return id == 13958 and "As if you were 2 levels higher." or "" end; assert(S.Talents() == 2 and yd(7) == 1.67); W.known[13958] = nil
W.player.level = 30; W.known[1785] = nil; assert(S.Skill() == 19, "the first rank only grows to 19"); W.known[1785] = true; assert(S.Skill() == 30); A:Set("sight.more", 2); assert(yd(30) == 2.83); assert(#A.errs == 0)
--# stealth vision on the screen: who counts, ring, eyes, warning, and everything gone without stealth and in a fight
W.player.class = "ROGUE"; W.player.level = 33; W.known[1784] = true; W.known[1785] = true; CheckInteractDistance = function(u) return W.units[u].far <= 10 end
W.units.nameplate1 = { name = "Peasant", enemy = true, npc = true, level = 27, far = 4, guid = "C-1" }; W.units.nameplate2 = { name = "Captain", enemy = true, npc = true, level = 39, far = 27, guid = "C-2" }; W.units.nameplate3 = { name = "Friend", npc = true, level = 60, far = 3, guid = "C-3" }; W.units.nameplate4 = { name = "Boar", enemy = true, npc = true, level = 50, far = 3, guid = "C-4" }
local was = UnitReaction; UnitReaction = function(u) if u == "nameplate4" then return 4 end return was(u) end
--START
local S = A.S; local feet, warn, edge, map = S.view(); W.Wait(0.5); assert(not feet:IsShown() and A:Running() == 0, "nothing without stealth")
W.sounds = 0; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); assert(#S.list == 2, "friends and who is neutral don't count: " .. #S.list); assert(S.worst.u == "nameplate1" or S.worst.u == "nameplate2"); local m1, m2 = S.marks[W.plates.nameplate1], S.marks[W.plates.nameplate2]; assert(m1:IsShown() and m2:IsShown() and not S.marks[W.plates.nameplate3 or 0])
assert(m1.eye:GetTexture():find("seye2") and m2.eye:GetTexture():find("seye0")); A:Set("sight.tone", "sees"); W.Wait(0.5); assert(m1.eye:GetTexture():find("seye0") and m2.eye:GetTexture():find("seye2")); A:Set("sight.tone", "near"); W.Wait(0.5); assert(feet:IsShown() and not warn:IsShown() and W.sounds == 0)
W.units.nameplate2.far = 9; W.Wait(1); assert(S.worst.u == "nameplate2" and warn:IsShown() and edge:IsShown() and warn.name:GetText() == "Captain" and feet.name:GetText() == "Captain" and W.sounds == 1, "he is about to see you"); W.Wait(3); assert(W.sounds == 1, "once"); local w1 = feet.line:GetWidth(); W.zoom = 24; W.Wait(1); assert(feet.line:GetWidth() < w1 * 0.6, "further away is smaller")
W.units.target = W.units.nameplate2; UnitIsUnit = function(a, b) return W.units[a] ~= nil and W.units[a] == W.units[b] end; A:Set("sight.warn.target", false); W.Wait(0.5); assert(not warn:IsShown(), "not for the one you sneak up on"); A:Set("sight.warn.target", true); W.Wait(0.5); assert(warn:IsShown())
for _, k in ipairs({ "warn.edge", "warn.eye", "warn.text", "warn.red" }) do A:Set("sight." .. k, false) end W.Wait(0.5); assert(not warn:IsShown() and not edge:IsShown()); A:Set("sight.warn.on", false); A:Set("sight.ring.on", false); A:Set("sight.eye.on", false); W.Wait(0.5); assert(not feet:IsShown() and not m2.eye:IsShown() and m2.line:IsShown()); A:Set("sight.under.on", false); W.Wait(0.5); assert(not m2:IsShown())
for _, k in ipairs({ "warn.on", "warn.edge", "warn.text", "ring.on", "eye.on", "under.on" }) do A:Set("sight." .. k, true) end
A:Set("sight.eye.close", true); A:Set("sight.under.close", true); A:Set("sight.ring.close", true); W.units.nameplate2.far = 27; W.units.nameplate1.far = 27; W.Wait(1); assert(not m2:IsShown() and not m1:IsShown() and not feet:IsShown() and not warn:IsShown(), "silent until it matters"); W.units.nameplate2.far = 14; W.Wait(1); assert(m2:IsShown() and feet:IsShown() and not warn:IsShown(), "suspicious"); A:Set("sight.warn.when", "sus"); W.Wait(0.5); assert(warn:IsShown() and warn.say:GetText():find("suspicious"))
W.Fight(true); W.Wait(0.3); assert(not feet:IsShown() and not warn:IsShown() and not edge:IsShown() and not m2:IsShown() and select(5, S.view()) == nil, "gone in a fight"); assert(#A.sv.global.caught == 1 and A.sv.global.caught[1].level == 39); W.Fight(false); W.Wait(0.3); assert(feet:IsShown()); W.stealth = false; W.Event("UPDATE_STEALTH"); W.Wait(0.3); assert(not feet:IsShown() and A:Running() == 0)
S.Test(); W.Wait(0.5); assert(feet:IsShown() and warn:IsShown(), "a look at it without stealth"); S.Test(); W.Wait(0.3); assert(not feet:IsShown() and A:Running() == 0); S.Test(); W.Wait(0.3); W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(0.3); assert(not S.test, "the real thing takes over"); W.stealth = false; W.Event("UPDATE_STEALTH"); W.Wait(0.3); assert(#A.errs == 0 and W.blocked == 0)
--# stealth vision: names and distances the game hides, no name bars, and a class without stealth
W.player.class = "ROGUE"; W.player.level = 33; W.known[1784] = true; W.known[1785] = true; CheckInteractDistance = function() return W.Hide(true) end
W.units.nameplate1 = { name = "Boss", enemy = true, npc = true, level = 39, far = 9, guid = "C-1" }; local n = UnitName; UnitName = function(u) if u == "nameplate1" then return W.Hide("Boss") end return n(u) end; UnitGUID = function(u) if u == "nameplate1" then return W.Hide("C-1") end return "P" end
--START
local S = A.S; local feet, warn = S.view(); W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); assert(warn:IsShown() and W.Peek(warn.name:GetText()) == "Boss"); local r = C_Item.IsItemInRange; local k = C_Spell.IsSpellInRange; C_Item.IsItemInRange = function() return W.Hide(true) end; C_Spell.IsSpellInRange = C_Item.IsItemInRange; W.Wait(1); assert(not warn:IsShown() and S.list[1].far == 45, "no ruler, no alarm"); C_Item.IsItemInRange = r; C_Spell.IsSpellInRange = k
local l = UnitLevel; UnitLevel = function(u) if u == "nameplate1" then return W.Hide(39) end return l(u) end; W.Wait(1); assert(#S.list == 0, "no level, no guess"); UnitLevel = l; W.player.class = "WARRIOR"; W.Event("UPDATE_STEALTH"); W.Wait(0.3); assert(not feet:IsShown()); assert(#A.errs == 0)
--# stealth vision on the minimap: spots and patrols of enemies near you, turned with the map; name bars at the feet come back
W.player.class = "ROGUE"; W.player.level = 33; W.known[1784] = true; W.known[1785] = true; W.pos = { 1000, 500, 0 }; W.view = 200
ForeverDB = { npc = { [1] = { "Guard", nil, 39, 39, 0 }, [2] = { "Our guard", nil, 55, 55, 0 }, [3] = { "Weakling", nil, 20, 20, 0 }, [4] = { "Rabbit", nil, 1, 1, 0 } }, nfac = { [1] = "A", [2] = "H" }, spw = { c1 = { { 0, 1100, 500, 1000, 400, 9000, 9000 }, { 1, 1000, 500 } }, c2 = { { 0, 1010, 500 } }, c3 = { { 0, 1000, 520 } }, c4 = { { 0, 1000, 530 } }, o9 = { { 0, 1000, 500 } } }, wpath = { c1 = { { 0, 0, 900, 500, 10, 1100, 500, 10 }, { 1, 1, 900, 500, 1, 901, 500, 1 } } } }
--START
local S = A.S; local _, _, _, map = S.view(); assert(A.db.sight.map.weak, "everybody, at first"); A:Set("sight.map.weak", false); A:Set("sight.map.reach", 200); W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); local function shown(l) local n = 0; for _, x in ipairs(l) do if (x[1] or x):IsShown() then n = n + 1 end end return n end
assert(S.Sorted() and map:IsShown() and shown(map.p) == 2 and S.says:find("2 usual spots") and S.says:find("and a patrol"), "two of them: " .. shown(map.p)); local ups, rights = 0, 0; for _, p in ipairs(map.p) do local _, _, _, x, y = p[1]:GetPoint(1); if math.abs(x) < 0.01 and math.abs(y - 35) < 0.01 then ups = ups + 1 elseif math.abs(x - 35) < 0.01 and math.abs(y) < 0.01 then rights = rights + 1 end end assert(ups == 1 and rights == 1, "north is up, east is right"); assert(shown(map.d) > 8)
A:Set("sight.map.weak", true); W.Wait(0.6); assert(shown(map.p) == 3, "no rabbits"); A:Set("sight.map.walks", false); W.Wait(0.6); assert(shown(map.d) == 0 and S.says:find("switched off")); A:Set("sight.map.spots", false); W.Wait(0.6); assert(shown(map.p) == 0); W.pos = nil; W.Wait(0.6); assert(not map:IsShown(), "inside")
W.cvars.nameplateOtherAtBase = "0"; A:Set("sight.under.feet", true); W.Wait(0.3); assert(W.cvars.nameplateOtherAtBase == "2" and next(A.sv.global.bars) ~= nil and select(2, next(A.sv.global.bars)) == "0"); W.Fight(true); W.Wait(0.2); W.stealth = false; W.Event("UPDATE_STEALTH"); W.Wait(0.2); assert(W.cvars.nameplateOtherAtBase == "2", "not in a fight"); W.Fight(false); W.Wait(0.2); assert(W.cvars.nameplateOtherAtBase == "0" and next(A.sv.global.bars) == nil); W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(0.3); assert(W.cvars.nameplateOtherAtBase == "2"); W.Event("PLAYER_LOGOUT"); assert(W.cvars.nameplateOtherAtBase == "0", "back at logout"); W.stealth = false; W.Event("UPDATE_STEALTH"); W.Wait(0.3); W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(0.3); W.Fight(true); A.db.on = false; A:Switch(); W.Wait(0.2); assert(W.cvars.nameplateOtherAtBase == "2"); W.Fight(false); W.Wait(0.3); assert(W.cvars.nameplateOtherAtBase == "0", "switched off in a fight"); ForeverDB = nil; assert(#A.errs == 0)
--# stealth vision: the colour and the eye follow how close you are; the ring under him sinks to his feet near and far (his pictures of 2027-01-01: 259 and 136 down)
W.known[1752] = true; W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.known[1785] = true; CheckInteractDistance = function(u) return W.units[u].far <= 10 end; W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 20, far = 25, guid = "C-1" }
--START
A.sv.global.strike = true; local S = A.S; W.zoom = 9.05; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); local m = S.marks[W.plates.nameplate1]; local hue = A.db.sight; local function is(k, eye) W.Wait(2.5); local r, g = m.line:GetVertexColor(); local a, b = A.UI.Hex(hue[k]); return math.abs(r - a) < 0.01 and math.abs(g - b) < 0.01 and m.eye:GetTexture():find(eye) ~= nil end
assert(is("low", "seye0")); W.units.nameplate1.far = 7; W.Wait(3); assert(is("mid", "seye1"), "5 to 8 yards"); W.units.nameplate1.far = 3; assert(is("high", "seye2"), "under 5")
A:Set("sight.tone", "sees"); assert(is("low", "seye0"), "by how well he sees"); W.units.nameplate1.far = 60; A:Set("sight.tone", "near"); assert(is("low", "seye0")); assert(#A.errs == 0)
--# stealth vision: a harmless one beside you does not take the ring at your feet from a dangerous one a bit further off
W.player.class = "ROGUE"; W.player.level = 33; W.known[1784] = true; W.known[1785] = true; CheckInteractDistance = function(u) return W.units[u].far <= 10 end
W.units.nameplate1 = { name = "Peasant", enemy = true, npc = true, level = 27, far = 4, guid = "C-1" }; W.units.nameplate2 = { name = "Captain", enemy = true, npc = true, level = 39, far = 13, guid = "C-2" }
--START
W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); assert(A.S.worst.u == "nameplate2", A.S.worst.u); W.units.nameplate2.far = 9; W.Wait(1); assert(A.S.worst.u == "nameplate2")
--# stealth vision: shut eye while safe, even with good eyes; no glide from before; no ruler = colour by how well he sees
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.known[1785] = true; CheckInteractDistance = function(u) return W.units[u].far <= 10 end
W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 30, far = 27, guid = "C-1" }
--START
local S = A.S; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); local m = S.marks[W.plates.nameplate1]; assert(m.eye:GetTexture():find("seye0"), m.eye:GetTexture()); W.stealth = false; W.Event("UPDATE_STEALTH"); W.Wait(0.3); assert(not m:IsShown())
W.units.nameplate1.far = 3; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(0.05); assert(math.abs(m.far - 5.2) < 0.6, tostring(m.far)); S.Far = function() return 0, nil end; W.Wait(1); assert(m.eye:GetTexture():find("seye2")); local r1 = m.line:GetVertexColor(); assert(math.abs(r1 - A.UI.Hex(A.db.sight.high)) < 0.01); assert(#A.errs == 0)

--# stealth vision: the inner circle and the colour inside go off separately, yours and theirs
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.known[1785] = true; CheckInteractDistance = function(u) return W.units[u].far <= 10 end
W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 27, far = 7, guid = "C-1" }
--START
local S = A.S; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); local feet = S.view(); local m = S.marks[W.plates.nameplate1]
local function is(a, b, c, x, y) W.Wait(0.5); assert(feet:IsShown() and m:IsShown()); local t = { feet.line, feet.disc, feet.sus, m.line, m.disc }; for i, want in ipairs({ a, b, c, x, y }) do assert(t[i]:IsShown() == want, i .. " is " .. tostring(t[i]:IsShown())) end end
is(true, true, true, true, true); A:Set("sight.ring.inner", false); is(false, false, true, true, true); assert(feet.name:IsShown() and not feet.say:IsShown()); A:Set("sight.ring.inner", true); A:Set("sight.ring.fill", false); is(true, false, true, true, true)
A:Set("sight.under.fill", false); is(true, false, true, true, false); A:Set("sight.under.line", false); is(true, false, true, false, false); assert(m.eye:IsShown()); A:Set("sight.ring.fill", true); A:Set("sight.under.line", true); is(true, true, true, true, false); assert(#A.errs == 0)
--# stealth vision: Test says once what the minimap shows, and only when the spots are sorted
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.pos = { 1000, 500, 0 }; W.view = 200; local many = { 0 }; for i = 1, 3000 do many[#many + 1] = 5000 + i; many[#many + 1] = 5000 end
ForeverDB = { npc = { [1] = { "Guard", nil, 20, 20, 0 } }, nfac = {}, spw = { c1 = { { 0, 1100, 500 }, many } }, wpath = {} }
--START
local S, said = A.S, {}; A:Set("sight.map.reach", 200); A.Print = function(_, t) said[#said + 1] = t end; S.Test(); S.Test(); S.Test(); W.Wait(5); assert(#said == 1 and said[1]:find("1 usual spots, no patrol"), #said .. " " .. tostring(said[1])); A:Set("sight.map.spots", false); W.Wait(0.6); assert(S.says:find("spots are switched off")); S.Test(); ForeverDB = nil; assert(#A.errs == 0)

--# stealth vision: true yards from middle to middle; a strike counts as 5; only spots near you; the trial for real places is noted once per creature
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.known[1752] = true; W.pos = { 1000, 500, 0 }; W.view = 200; CheckInteractDistance = function(u) return W.units[u].far <= 10 end
ForeverDB = { npc = { [1] = { "Guard", nil, 20, 20, 0 } }, nfac = {}, spw = { c1 = { { 0, 1030, 500, 1060, 500, 1100, 500 } } }, wpath = {} }
W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 20, far = 4, guid = "Creature-0-1-2-3-2261-0000AA" }; W.asked = 0; ClosestUnitPosition = function(id) W.asked = W.asked + 1; assert(id == 2261); return W.Hide(1), W.Hide(2), W.Hide(3) end
--START
local S = A.S; W.units.nameplate1.far = 7; local lo, hi = S.Far("nameplate1"); assert(lo == 0 and hi == 8 and not A.sv.global.strike, "a no before any yes says nothing"); for _, t in ipairs({ { 4, 0, 5 }, { 6, 5, 8 }, { 9, 8, 10 }, { 12, 10, 13 }, { 16, 13, 18 }, { 21, 18, 23 }, { 27, 23, 28 }, { 32, 28, 33 } }) do W.units.nameplate1.far = t[1]; local lo, hi = S.Far("nameplate1"); assert(lo == t[2] and hi == t[3], t[1] .. ": " .. tostring(lo) .. " " .. tostring(hi)) end
W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); assert(S.says:find("1 usual spots"), S.says); A:Set("sight.map.reach", 70); W.Wait(0.6); assert(S.says:find("2 usual spots")); local g = A.sv.global.near; assert(W.asked == 1 and #g == 1 and g[1].id == 2261 and g[1].n == 3 and g[1].hidden == true and g[1].ok == true)
ClosestUnitPosition = nil; ForeverDB = nil; W.known[1752] = nil; assert(#A.errs == 0)

--# stealth vision: the warning is not late at the far end of a step (8 levels above: 14.2 yards, he stands at 13.5)
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.known[1785] = true; W.units.nameplate1 = { name = "Ogre", enemy = true, npc = true, level = 32, far = 13.5, guid = "C-1" }; CheckInteractDistance = function(u) return W.units[u].far <= 10 end
--START
local S = A.S; local _, warn = S.view(); W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); assert(warn:IsShown()); W.units.nameplate1.far = 19; W.Wait(1); assert(not warn:IsShown()); assert(#A.errs == 0)

--# stealth vision: the ring lies at the feet in his pictures of 2027-01-01 (dots of his screen; the camera's angle worked out from the game's own red ring), and follows the camera
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.known[1785] = true; W.known[1752] = true; CheckInteractDistance = function(u) return W.units[u].far <= 10 end
W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 20, far = 7, guid = "Creature-0-1-2-3-2261-0000AA" }
--START
A.sv.global.strike = true; local S = A.S; W.zoom = 9.05; W.pitch = 24.3; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(2); local u = 1213 / (UIParent:GetWidth() / 2); local function near(what, v, want, by) assert(math.abs(v * u - want) <= by, what .. ": " .. v * u .. " for " .. want) end
local d, w, h = S.Under(4.33, 0.89); near("down", d, 263, 6); near("wide", w, 78, 2); near("high", h, 34, 2); local y = S.Ground(0, 1.5); near("your own", y, -245, 14)
W.pitch = 23.7; W.Wait(1.5); d, w, h = S.Under(20.9, 0.89); near("down", d, 138, 8)
local m = S.marks[W.plates.nameplate1]; local _, _, _, _, y1 = m.line:GetPoint(1); W.pitch = 60; W.Wait(1.5); local _, _, _, _, y2 = m.line:GetPoint(1); assert(y2 ~= y1 and m.line:GetHeight() > m.line:GetWidth() * 0.7, "from above: rounder"); assert(m.line:GetTexture():find("sgline") and m.disc:GetTexture():find("sgfill"))
assert(W.saves[4] > 3 and not W.saves[5] and not W.saves[3] and W.cvars.cameraView == "2"); A:Set("sight.under.form", "sees"); W.Wait(0.5); assert(m.line:GetTexture():find("sring")); W.stealth = false; W.Event("UPDATE_STEALTH"); W.Wait(0.3); assert(W.cvars.cameraPitchD == "10" and next(A.sv.global.cams) == nil, "slot put back"); assert(#A.errs == 0)
--# stealth vision: no answer about the camera, or the game switches to the saved view: off for good, slot put back, rings by the setting
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 20, far = 7, guid = "C-1" }; W.cvars.cameraPitchD = "33"; local s = SaveView; SaveView = function(i) s(i); W.cvars.cameraView = tostring(i) end
--START
local S = A.S; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(3); assert(S.cam.off == "the view changed" and A.sv.global.cam.never and W.saves[3] == 1 and not W.saves[4], "his own view in slot 4 stays"); assert(W.cvars.cameraView == "2" and W.cvars.cameraPitchC == "10" and W.cvars.cameraPitchD == "33"); assert(S.marks[W.plates.nameplate1].line:IsShown() and not S.Follows()); local w, h = S.marks[W.plates.nameplate1].line:GetSize(); assert(h < w * 0.6); assert(#A.errs == 0)
--# stealth vision: a wolf is lower than a man, by its model; a missing model changes nothing
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.units.nameplate1 = { name = "Wolf", enemy = true, npc = true, level = 20, far = 7, guid = "Creature-0-1-2-3-77-0000AA" }; UnitCreatureType = function() return "Beast", 1 end
local make = CreateFrame; CreateFrame = function(k, ...) if k ~= "ModelScene" then return make(k, ...) end local f = make("Frame", nil, UIParent); f.CreateActor = function() return { SetModelByUnit = function() end, GetMaxBoundingBox = function() return -1, -1, 0, 1, 1, 1.2 end, GetActiveBoundingBox = function() return -1, -1, 0, 1, 1, 1 end, ClearModel = function() end } end return f end
--START
local S = A.S; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(2); local m = S.marks[W.plates.nameplate1]; assert(A.sv.global.tall[77] == 1.2 and A.sv.global.still[77] == 1 and math.abs(m.tall - 1.8) < 0.001); assert(S.Under(7, 0.9, 1.8) < S.Under(7, 0.9) * 0.85); assert(#A.errs == 0)
--# stealth vision: a saved view of his own is never touched (pitch as it came, distance his), a slot left from a crash is put back at login, a wall behind you does not end it
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 20, far = 7, guid = "C-1" }; W.cvars.cameraDistanceD = "20"; C_CVar.GetCVarDefault = function(k) return k:find("^cameraPitch") and "10" or k:find("^cameraDistance") and "5.55" or nil end
--START
local S = A.S; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); assert(W.saves[3] and not W.saves[4] and W.cvars.cameraDistanceD == "20" and S.Follows()); local z = GetCameraZoom; GetCameraZoom = function() return 3 end; W.Wait(7); assert(S.Follows(), "wall"); GetCameraZoom = z
S.cam.slot = nil; W.cvars.cameraPitchC = "50"; W.stealth = false; A.db.on = false; W.Event("PLAYER_ENTERING_WORLD"); assert(W.cvars.cameraPitchC == "10" and next(A.sv.global.cams) == nil); A.db.on = true; assert(#A.errs == 0)
for _, p in ipairs({ -88, 0, 45, 88 }) do for _, zoomed in ipairs({ 0, 2, 9, 28 }) do W.pitch, W.zoom = p, zoomed; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(1); for _, r in ipairs({ 0.9, 6, 20, 35 }) do local y, w, h = S.Ground(0, r); assert(y == y and w == w and h == h and w > 0 and h >= 1 and w < 1e6 and math.abs(y) < 1e6, p .. " " .. zoomed .. " " .. r) end end end assert(#A.errs == 0)

--# stealth vision: a SaveView that does nothing is noticed, even when the distance happens to fit
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.zoom = 5.6; SaveView = function() end; W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 20, far = 7, guid = "C-1" }
--START
local S = A.S; W.stealth = true; W.Event("UPDATE_STEALTH"); W.Wait(3); assert(S.cam.p == nil and S.marks[W.plates.nameplate1].line:IsShown()); W.Wait(19); assert(S.cam.off == "no answer" and not S.Follows() and next(A.sv.global.cams) == nil); assert(#A.errs == 0)

--# stealth vision: a client without entries for saved views (as on Forever): the slot counts as free, is used again the next time, and a view he saves there later is left alone
W.player.class = "ROGUE"; W.player.level = 24; W.known[1784] = true; W.units.nameplate1 = { name = "Watchman", enemy = true, npc = true, level = 20, far = 7, guid = "C-1" }; for _, l in ipairs({ "A", "B", "C", "D", "E" }) do W.cvars["cameraPitch" .. l] = nil; W.cvars["cameraDistance" .. l] = nil end C_CVar.GetCVarDefault = function() end
UnitIsUnit = function(a, b) return a == "nameplate1" and b == "target" end
--START
local S = A.S; local function sneak(on) W.stealth = on; W.Event("UPDATE_STEALTH"); W.Wait(1) end sneak(true); assert(S.cam.p and S.cam.slot == 4 and S.Follows()); local l = A.sv.global.last; assert(l.read == true and l.lo and l.zoom and math.abs(l.pitch - 24.3) < 3, "noted for his target"); sneak(false); local n = W.saves[4]; sneak(true); assert(S.cam.slot == 4 and W.saves[4] > n, "again"); sneak(false)
W.cvars.cameraPitchD = "40"; sneak(true); assert(S.cam.slot == 3 and W.cvars.cameraPitchD == "40", "his own now"); assert(#A.errs == 0)
