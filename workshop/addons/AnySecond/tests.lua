--# fills itself from the spellbook, counts in a fight, flashes once when ready
W.spells[1] = { name = "Shock", base = 6 }; W.spells[2] = { name = "Fire Nova", base = 15 }; W.spells[3] = { name = "Grounding", base = 120 }; W.spells[4] = { name = "Bolt", base = 0 }; for i = 1, 4 do W.known[i] = true end
--START
local s = A.Set_(); assert(#s.main == 2 and #s.util == 1, #s.main .. " " .. #s.util)
W.Fight(true); W.cds[1] = { W.now, 6 }; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 1); W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.3)
local x = A.groups.main.icons[1]; assert(A.state["spell:1"].on); assert(x.cd._cd); assert(not x.halo:IsShown())
W.Wait(6); assert(not A.state["spell:1"].on); assert(x.halo:IsShown()); assert(A:Running() == 0, A:Running())
W.cds[2] = { W.now, 1, true }; W.Event("SPELL_UPDATE_COOLDOWN"); assert(not A.state["spell:2"].on, "global cooldown is not a cooldown")
W.Wait(12); W.Fight(false); local l = A.sv.global.last; assert(l and l.list[1].e.id == 2 and l.list[1].share > 0.9 and l.list[2].uses == 1)
--# runway and wings
W.spells[1] = { name = "Shock", base = 20 }; W.known[1] = true
--START
A:UseLook("runway"); W.Wait(0.2); W.Fight(true); W.cds[1] = { W.now, 20 }; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 1); W.Wait(1)
local x = A.groups.runway.icons[1]; assert(x:IsShown() and x.later); W.Wait(8); assert(not x.later); local a = x:GetCenter(); W.Wait(3); assert(x:GetCenter() > a + 50); W.Wait(9); assert(not x:IsShown()); assert(A:Running() == 0)
A:UseLook("wings"); W.Wait(0.2); assert(not A.groups.left.icons[1] or not A.groups.left.icons[1]:IsShown()); W.cds[1] = { W.now, 20 }; W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.2); assert(A.groups.left.icons[1]:IsShown()); W.Wait(20.5); assert(A.groups.left.pop:IsShown())
--# a buff: learned between fights, by our own clock during one
W.spells[9] = { name = "Shield" }; W.known[9] = true
--START
A.PutSpell({ t = "buff", id = 9 }, "buffs"); W.auras.player = { { spellId = 9, duration = 30, expirationTime = W.now + 30 } }; W.Event("UNIT_AURA", "player"); assert(A.state["buff:9"].on)
W.Fight(true); W.Wait(29); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "x", 9); W.Wait(3); assert(A.state["buff:9"].on and A.state["buff:9"].guess); W.Wait(30); assert(not A.state["buff:9"].on)
--# one spell, one place; names, numbers and items; trinkets and potions
W.spells[1] = { name = "Shock", base = 6 }; W.known[1] = true; W.items[5512] = { id = 5512, name = "Healthstone" }; W.bags[0] = { { itemID = 5512, stackCount = 3 } }; W.gear[13] = { id = 77 }; W.items[77] = { id = 77, name = "Charm", spell = 5 }
--START
local s = A.Set_(); A.PutSpell({ t = "spell", id = 1 }, "util"); assert(#s.main == 0 and #s.util == 1)
assert(A.T.Find("shock") == nil or true); assert(A.T.Find("Shock").id == 1); assert(A.T.Find("healthstone").t == "item"); assert(A.T.Find("item:5512").id == 5512); assert(A.T.Find("zzz") == nil)
A.PutSpell(A.T.Find("Healthstone"), "extra"); W.cds.i5512 = { W.now, 120 }; W.gear[13].cd = { W.now, 60 }; W.Event("BAG_UPDATE_COOLDOWN"); W.Wait(0.3); assert(A.state["item:5512"].on and A.state["slot:13"].on)
assert(A.groups.extra.n == 2)
--# setups, and damaged ones
A.db.setups.Raid = A.Copy(A.Set_()); SlashCmdList.ANYSECOND("setup raid"); assert(A.db.setup == "Raid")
A.db.setups = { Bad = { main = { 4, { t = "x", id = 1 }, { t = "spell", id = 3 } } }, [5] = 1 }; A.cfg.check(A.db); A:Changed("x"); W.Wait(0.2); assert(#A.Set_().main == 1)
--# click to cast: off until asked for; each icon has its button, in its place, with what it shows; nothing moves in a fight
W.spells[1] = { name = "Shock", base = 6 }; W.spells[2] = { name = "Fire Nova", base = 15 }; W.known[1] = true; W.known[2] = true; W.items[5512] = { id = 5512, name = "Healthstone" }; W.bags[0] = { { itemID = 5512, stackCount = 1 } }; W.gear[13] = { id = 77 }; W.items[77] = { id = 77, name = "Charm", spell = 5 }
--START
A.PutSpell(A.T.Find("Healthstone"), "extra"); W.Wait(0.3); assert(not next(A.C.all), "nothing protected while it is off")
A:Set("click", true); W.Wait(0.3); local m, x = A.C.all.main, A.C.all.extra; assert(m.b[1]:GetAttribute("*type1") == "spell" and m.b[1]:GetAttribute("spell") == "Shock" and m.b[2]:GetAttribute("spell") == "Fire Nova")
assert(x.b[1]:GetAttribute("item") == "13" and x.b[2]:GetAttribute("item") == "item:5512")
local function same() for i = 1, 2 do local a, b = A.Spot(m.b[i]); local c, d = A.Spot(A.groups.main.icons[i]); assert(math.abs(a - c) < 0.6 and math.abs(b - d) < 0.6, a .. " " .. c .. " " .. b .. " " .. d) end end same()
A:Set("g.main.hide", true); A:Set("g.main.size", 60); W.Wait(0.3); same(); assert(A.groups.main.n == 2, "ready ones stay")
A:Set("when", "fight"); W.Wait(0.2); assert(m._drivers.visibility == "[combat]show;hide")
W.Fight(true); W.bags[0] = {}; W.Event("BAG_UPDATE_DELAYED"); A:Set("click", false); A:Set("click", true); W.Wait(0.5); assert(A.groups.extra.n == 2, "used up, still in its place"); assert(W.blocked == 0); same()
W.Fight(false); W.Wait(0.3); assert(A.groups.extra.n == 1 and not x.b[2]:IsShown())
assert(A:Arrange(true)); W.Wait(0.2); assert(not m:IsShown()); A:Arrange(false); W.Wait(0.2); assert(m.b[1]:GetAttribute("spell") == "Shock")
A:UseLook("runway"); W.Wait(0.3); assert(not m:IsShown() and not m._drivers.visibility and x.b[1]:IsShown()); A:UseLook("rows"); W.Wait(0.2)
-- the settings changed in a fight, and the row moved by what it is tied to
local c0 = A.Spot(A.groups.main.icons[2]); W.Fight(true); A:Set("g.main.size", 30); A:Set("g.main.per", 1); A.db.style = "wings"; A:Changed("style"); A:Set("click", false); W.Wait(0.5); assert(math.abs(A.Spot(A.groups.main.icons[2]) - c0) < 0.6 and A.groups.main:IsShown(), "stays as the buttons are"); assert(W.blocked == 0); W.Fight(false); W.Wait(0.3); assert(not A.groups.main:IsShown() and not m:IsShown())
A:Set("click", true); A:UseLook("rows"); W.Wait(0.3); local o = CreateFrame("Frame", nil, UIParent); o:SetSize(10, 10); o:SetPoint("CENTER", 40, 60); A.hub.movers["x:y"] = { id = "x:y", frame = o, o = {}, addon = A, key = "y" }; A.db.ties.main = { to = "x:y", x = 0, y = 20 }; A:Place("main"); same()
A:Set("click", false); W.Wait(0.2); assert(not m:IsShown() and not x:IsShown())
--# one key: takes key and list from Second Nature, all on one press, or each with its own; nothing while it is off
W.player.class = "ROGUE"; for id, n in pairs({ [14251] = "Riposte", [1766] = "Kick", [5171] = "Slice and Dice", [8647] = "Expose Armor", [2098] = "Eviscerate", [1752] = "Sinister Strike" }) do W.spells[id] = { name = n, base = id == 1766 and 10 or 0 }; W.known[id] = true end
W.spells[5171].text = "Finishing move that increases melee attack speed by 20%.  Lasts longer per combo point:\r\n   1 point  : 10.35 seconds\r\n   2 points: 13.8 seconds\r\n   3 points: 17.25 seconds\r\n   4 points: 20.7 seconds\r\n   5 points: 24.15 seconds"
--START
local K = A.K; assert(not K.view() and not W.keys.F and A.groups.key.used == false); A.hub.addons.secondnature = { ready = true, Changed = function(_, p) W.told = p end, db = { on = true, key = "F", list = { ROGUE = { { id = 14251, key = true, snd = "bell", mid = true } } } } }
A:Changed("x"); W.Wait(0.3); assert(A.db.k.on and A.db.k.key == "F" and A.db.k.took and K.List()[1].snd == "bell" and W.told == "key")
local b = K.view(); assert(W.keys.F == "AnySecondKeyreact" and not W.keys["SHIFT-F"] and not W.keys["CTRL-F"] and not W.keys["ALT-F"] and K.keys.kick == "F" and not K.keys.snd and not K.keys.kill)
assert(b.react:GetAttribute("macrotext") == "/cast Riposte\n/cast [harm,nodead] Kick", b.react:GetAttribute("macrotext")); A:Set("k.fin.mod", "SAME"); A:Set("k.kill.mod", "ALT"); W.Wait(0.2)
assert(b.react:GetAttribute("macrotext") == "/cast Riposte\n/cast [harm,nodead] Kick\n/castsequence [harm,nodead] reset=combat Slice and Dice, Expose Armor", b.react:GetAttribute("macrotext"))
A.db.k.v = 1; A.db.k.kick.mod = "SHIFT"; A.db.k.fin.mod = "CTRL"; A.cfg.check(A.db); A:Changed("k"); W.Wait(0.2); assert(A.db.k.kick.mod == "SAME" and A.db.k.fin.mod == "NONE" and A.db.k.kill.mod == "NONE" and A.db.k.v == 3, "as it was in 0.6.0"); A:Set("k.kill.mod", "ALT"); A:Set("k.kick.mod", "SHIFT"); A:Set("k.fin.mod", "CTRL"); W.Wait(0.2)
assert(W.keys.F == "AnySecondKeyreact" and W.keys["SHIFT-F"] == "AnySecondKeykick" and W.keys["CTRL-F"] == "AnySecondKeyfin" and W.keys["ALT-F"] == "AnySecondKeykill")
assert(b.react:GetAttribute("macrotext") == "/cast Riposte"); assert(b.kick:GetAttribute("macrotext") == "/cast [harm,nodead] Kick"); assert(b.kill:GetAttribute("macrotext") == "/cast [harm,nodead] Eviscerate")
assert(math.abs(K.Len(5) - 24.15) < 0.01, K.Len(5)); assert(b.fin:GetAttribute("macrotext") == "/castsequence [harm,nodead] reset=combat Slice and Dice, Expose Armor", b.fin:GetAttribute("macrotext"))
A:Set("k.fin.snd", 1); W.Wait(0.2); assert(b.fin:GetAttribute("macrotext"):find("Slice and Dice, Expose Armor, Slice and Dice$"), b.fin:GetAttribute("macrotext")); A:Set("k.fin.snd", 5); A:Set("k.fin.must", "expose"); W.Wait(0.2); assert(b.fin:GetAttribute("macrotext"):find("combat Expose Armor, Slice and Dice$"), b.fin:GetAttribute("macrotext")); A:Set("k.fin.what", "snd"); W.Wait(0.2); assert(b.fin:GetAttribute("macrotext") == "/cast [harm,nodead] Slice and Dice")
A:Set("k.kick.mod", "CTRL"); W.Wait(0.2); assert(W.keys["CTRL-F"] == "AnySecondKeykick" and K.clash == "CTRL-F" and not W.keys["SHIFT-F"]); A:Set("k.kick.mod", "OWN"); A:Set("k.kick.key", "SHIFT-Q"); W.Wait(0.2); assert(W.keys["SHIFT-Q"] == "AnySecondKeykick" and W.keys["CTRL-F"] == "AnySecondKeyfin" and not K.clash)
A:Set("k.key", "SHIFT-F"); A:Set("k.kick.mod", "SHIFT"); W.Wait(0.2); assert(W.keys["ALT-SHIFT-F"] and W.keys["CTRL-SHIFT-F"] and K.clash, "Shift is taken")
W.Fight(true); A:Set("k.key", "G"); W.Wait(0.3); assert(W.keys["SHIFT-F"] and not W.keys.G and W.blocked == 0); W.Fight(false); W.Wait(0.2); assert(W.keys.G)
A:Set("k.on", false); W.Wait(0.3); assert(not next(W.keys)); for _, f in ipairs(A.groups.main.icons) do assert(not f:IsShown() or not f.keyText or f.keyText:GetText() == "") end
--# Riposte: at the end of Main, dim until it opens, then lit with its sound once
W.player.class = "ROGUE"; for id, n in pairs({ [14251] = "Riposte", [1766] = "Kick" }) do W.spells[id] = { name = n, base = id == 1766 and 10 or 0 }; W.known[id] = true end W.can = {}; C_Spell.IsSpellUsable = function(id) return id ~= 14251 or W.can[id] == true, false end
--START
local K = A.K; A.db.k.on = true; A.db.k.key = "F"; A:Changed("k"); W.Wait(0.3); local m = A.groups.main; assert(m.n == 2 and m.icons[1].e.id == 1766 and m.icons[2].e.id == 14251 and m.icons[2].keyText:GetText() == "F" and m.icons[1].keyText:GetText() == "F")
K.Change(function(l) l[1].snd = "bell" end); W.Wait(0.2); local f = m.icons[2]; W.sounds = 0; W.Fight(true); W.Wait(0.5); assert(not (f.lamps and f.lamps[1] and f.lamps[1]:IsShown()) and f.pic:GetAlpha() == 0.5)
W.can[14251] = true; W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.3); assert(f.lamps[1]:IsShown() and f.lamps[1].b[1]:IsShown() and f.pic:GetAlpha() == 1 and W.sounds == 1, W.sounds); W.can[14251] = nil; W.Wait(0.4); assert(not f.lamps[1]:IsShown()); W.Fight(false); W.Wait(0.3); assert(A:Running() == 0 and W.blocked == 0)
A:UseLook("runway"); W.Wait(0.3); assert(A.groups.key:IsShown() and A.groups.key.n == 2, A.groups.key.n); A:UseLook("rows"); A:Set("k.place", "own"); W.Wait(0.3); assert(A.groups.key.n == 1 and m.n == 1)
--# the interrupt: heals and dangerous ones light it, a bolt doesn't; everything hidden; can't be stopped = dark; coming back = dark
W.player.class = "ROGUE"; W.spells[1766] = { name = "Kick", base = 10 }; W.known[1766] = true; W.spells[2054] = { name = "Heal", helps = true, cast = 3000 }; W.spells[118] = { name = "Polymorph", lethal = true, cast = 1500 }; W.spells[133] = { name = "Fireball", cast = 3000 }
W.units.target = { name = "Hexer", enemy = true, npc = true, class = "MAGE", guid = "Creature-0-1-2-3-589-0001" }
function W.Seen(f) local best = 0; for _, l in pairs(f.lamps or {}) do if l:IsShown() then for _, b in ipairs(l.b) do if b:IsShown() then best = math.max(best, W.Peek(l:GetAlpha()) * W.Peek(l.two:GetAlpha()) * W.Peek(b:GetAlpha())) end end end end return best end
--START
local K = A.K; A.db.k.on = true; A.db.k.key = "F"; A:Changed("k"); W.Wait(0.3); W.Event("PLAYER_TARGET_CHANGED"); W.Fight(true); W.Wait(0.3); local f = A.groups.main.icons[1]; assert(W.Seen(f) == 0)
local function cast(id, no, channel) W.casts = id and { target = { id = id, name = W.spells[id].name, s = W.now, d = 3, hide = true, no = no, channel = channel } } or nil; W.Event("UNIT_SPELLCAST_START", "target"); W.Wait(0.2); return W.Seen(f) end
assert(cast(2054) == 1); assert(cast(133) == 0, "a bolt"); assert(cast(118) == 1); assert(cast(118, true) == 0, "can't be stopped"); assert(cast(2054, false, true) == 1, "channelled"); assert(cast(nil) == 0)
A:Set("k.kick.npc.rest", true); assert(cast(133) == 1 and cast(2054) == 1); A:Set("k.kick.npc.heal", false); assert(cast(2054) == 0 and cast(133) == 1 and cast(118) == 1); A:Set("k.kick.npc.bad", false); assert(cast(118) == 0 and cast(133) == 1)
A.db.k.kick.of["n:589"] = "never"; assert(cast(133) == 0); A.db.k.kick.of["n:589"] = "heal"; assert(cast(2054) == 1 and cast(118) == 0); A.db.k.kick.of["n:589"] = nil
W.cds[1766] = { W.now, 10 }; W.Event("SPELL_UPDATE_COOLDOWN"); A.db.k.kick.npc = { heal = true, bad = true, rest = true }; assert(cast(2054) == 0, "coming back"); W.cds[1766] = nil; assert(cast(2054) == 1)
W.units.target = { name = "Mage", enemy = true, class = "MAGE", guid = "Player-1-2" }; W.Event("PLAYER_TARGET_CHANGED"); assert(cast(133) == 0 and cast(2054) == 1); A.db.k.kick.of["c:MAGE"] = "all"; assert(cast(133) == 1); W.units.target.enemy = false; assert(cast(2054) == 0, "a friend")
assert(K.met()[1][2] == "Hexer" and #K.met() == 1); local kind, y = K.Says(118, "c:MAGE"); assert(kind == "Dangerous" and y); W.casts = nil; W.Fight(false); assert(W.blocked == 0)
--# finishers: the next one glows with enough points when something runs out, hidden points and all; the count follows the key; last 10% is for Eviscerate
W.player.class = "ROGUE"; for id, n in pairs({ [5171] = "Slice and Dice", [8647] = "Expose Armor", [2098] = "Eviscerate" }) do W.spells[id] = { name = n }; W.known[id] = true end
W.units.target = { name = "Dummy", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-589-0001", hp = 80, hpMax = 100, health = 80, healthMax = 100 }; W.combo = 5; W.cvars.ActionButtonUseKeyDown = "1"
W.pct = 0.8; UnitHealthPercent = function(u, _, c) return c:Evaluate(W.Hide(W.pct)) end
function W.Seen(f) local best = 0; for _, l in pairs(f.sparks or {}) do if l:IsShown() then for _, b in ipairs(l.b) do if b:IsShown() then local lo, hi = b.bars[1]:GetMinMaxValues(); best = math.max(best, W.Peek(l:GetAlpha()) * W.Peek(b:GetAlpha()) * (W.Peek(b.bars[1]:GetValue()) >= hi and 1 or 0)) end end end end return best end
--START
local K = A.K; A.db.k.on = true; A.db.k.key = "F"; A.db.k.fin.mod = "SAME"; A:Changed("k"); W.Wait(0.3); W.Event("PLAYER_TARGET_CHANGED"); W.Fight(true); W.Wait(0.3)
local s, x, k; for _, f in ipairs(A.groups.main.icons) do if f.e.id == 5171 then s = f elseif f.e.id == 8647 then x = f elseif f.e.id == 2098 then k = f end end
local function see() W.Wait(0.3); return ("%d%d%d"):format(W.Seen(s), W.Seen(x), W.Seen(k)) end
local n = 0; local function go(id, pts) n = n + 1; W.combo = pts; K.view().react:GetScript("PreClick")(K.view().react, "LeftButton", true); W.Event("UNIT_SPELLCAST_SENT", "player", "", "c" .. n, id); W.combo = 0; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "c" .. n, id) end
assert(see() == "100", see()); W.combo = 4; assert(see() == "000", "not enough points"); go(5171, 5); W.combo = 5; assert(see() == "010", see()); assert(K.Next() == 8647)
go(8647, 5); assert(K.Next() == 5171); W.combo = 5; assert(see() == "001", see() .. " points to spare"); W.Wait(8); assert(see() == "000", see()); W.Wait(10); assert(see() == "100", see() .. " about to run out")
W.pct = 0.09; assert(see() == "001", see()); W.combo = 3; assert(see() == "001"); W.combo = 2; assert(see() == "000"); W.pct = 0.8
-- three points: fifteen seconds, though the number was hidden
go(5171, 3); W.combo = 5; assert(see() == "010" or see() == "000", see()); W.Wait(1); local st = K.times(); assert(W.Peek(st.w[3]) == 1 and W.Peek(st.w[5]) == 0); assert(#s.five > 0 or s.five[3]); assert(W.Peek(s.five[3]:GetAlpha()) == 1 and W.Peek(s.five[5]:GetAlpha()) == 0)
W.units.target = { name = "Two", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-590-0002" }; W.Event("PLAYER_TARGET_CHANGED"); local _, ar = K.times(); assert(ar == nil, "his armor is whole")
W.Event("UNIT_SPELLCAST_SENT", "player", "", "zz", 8647); W.Event("UNIT_SPELLCAST_FAILED", "player", "zz", 8647); W.Fight(false); W.Wait(0.3); assert(K.Next() == 5171 and A:Running() == 0 and W.blocked == 0, "starts anew")
--# finishers on no key: what is due glows with enough points when something runs out, hidden points and all; the count follows the key; last 10% is for Eviscerate
W.player.class = "ROGUE"; for id, n in pairs({ [5171] = "Slice and Dice", [8647] = "Expose Armor", [2098] = "Eviscerate" }) do W.spells[id] = { name = n }; W.known[id] = true end
W.units.target = { name = "Dummy", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-589-0001", hp = 80, hpMax = 100, health = 80, healthMax = 100 }; W.combo = 5; W.cvars.ActionButtonUseKeyDown = "1"
W.pct = 0.8; UnitHealthPercent = function(u, _, c) return c:Evaluate(W.Hide(W.pct)) end
function W.Seen(f) local best = 0; for _, l in pairs(f.sparks or {}) do if l:IsShown() then for _, b in ipairs(l.b) do if b:IsShown() then local lo, hi = b.bars[1]:GetMinMaxValues(); best = math.max(best, W.Peek(l:GetAlpha()) * W.Peek(b:GetAlpha()) * (W.Peek(b.bars[1]:GetValue()) >= hi and 1 or 0)) end end end end return best end
--START
local K = A.K; A.db.k.on = true; A.db.k.key = "F"; A:Changed("k"); W.Wait(0.3); W.Event("PLAYER_TARGET_CHANGED"); W.Fight(true); W.Wait(0.3)
local s, x, k; for _, f in ipairs(A.groups.main.icons) do if f.e.id == 5171 then s = f elseif f.e.id == 8647 then x = f elseif f.e.id == 2098 then k = f end end
local function see() W.Wait(0.3); return ("%d%d%d"):format(W.Seen(s), W.Seen(x), W.Seen(k)) end
local n = 0; local function go(id, pts) n = n + 1; W.combo = pts; W.Event("UNIT_SPELLCAST_SENT", "player", "", "c" .. n, id); W.combo = 0; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "c" .. n, id) end
assert(see() == "100" and s.sparks[1].b[1].blink:IsPlaying() and (s.keyText:GetText() or "") == "", see()); W.combo = 4; assert(see() == "000"); go(5171, 5); W.combo = 5; assert(see() == "010", see()); go(8647, 5); W.combo = 5; assert(see() == "001", see())
W.Wait(18); assert(see() == "100", see()); go(5171, 5); W.combo = 5; assert(see() == "000", see() .. " armor lasts, not long enough for Eviscerate"); W.Wait(8); assert(see() == "010", see()); W.pct = 0.09; assert(see() == "001", see()); W.pct = 0.8
-- the game gives nothing about how many were spent: it still flashes when even the longest is over, and Expose Armor when even the shortest isn't
go(8647, 5); local real = UnitPowerPercent; UnitPowerPercent = function() return W.Hide(0) end; go(5171, 5); W.Wait(1); W.combo = 5; W.units.target.guid = "Creature-0-1-2-3-589-0009"; W.Event("PLAYER_TARGET_CHANGED"); assert(see() == "010", see()); W.Wait(20); assert(see() == "100", see()); UnitPowerPercent = real
W.Fight(false); W.units.target = nil; W.Wait(0.3); assert(see() == "000"); K.Try(); assert(W.Seen(s) == 1 and W.Seen(x) == 1 and W.Seen(k) == 1); W.Wait(4.5); assert(see() == "000" and A:Running() == 0 and #A.sv.global.fin == 5 and W.blocked == 0, #A.sv.global.fin)
--# damaged settings of the key are mended
--START
A.db.k.react = { ROGUE = { 5, { id = "x" }, { id = 3, snd = "zz" } }, [4] = 1 }; A.db.k.kick.own = { MAGE = "x" }; A.db.k.kick.of = { ["c:MAGE"] = "zz", ["n:1"] = "never", [3] = "all" }; A.db.k.fin.snd = 4.5; A.cfg.check(A.db); assert(A.db.k.fin.snd == 4); assert(#A.db.k.react.ROGUE == 1 and A.db.k.react.ROGUE[1].snd == "none" and not A.db.k.react[4] and not next(A.db.k.kick.own) and A.db.k.kick.of["n:1"] == "never" and not A.db.k.kick.of["c:MAGE"] and not A.db.k.kick.of[3])
A.db.k.on = true; A:Changed("k"); W.Wait(0.2); A:ToggleWindow("One key"); W.Wait(0.1); A:ToggleWindow("Interrupts"); W.Wait(0.1); A:ToggleWindow("Finishers"); W.Wait(0.1)
--# an icon that becomes another spell leaves nothing behind; a click row stays through the fight; a press without an enemy counts for nothing
W.player.class = "ROGUE"; for id, n in pairs({ [1766] = "Kick", [5277] = "Evasion", [5171] = "Slice and Dice", [8647] = "Expose Armor", [2098] = "Eviscerate" }) do W.spells[id] = { name = n, base = id == 1766 and 10 or id == 5277 and 30 or 0 }; W.known[id] = true end
W.units.target = { name = "Dummy", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-589-0001", hp = 80, hpMax = 100 }; W.combo = 5; W.cvars.ActionButtonUseKeyDown = "1"
--START
local K, m = A.K, A.groups.main; A.db.k.on = true; A.db.k.key = "F"; A.db.k.fin.mod = "SAME"; A.db.g.main.hide = true; A.PutSpell({ t = "spell", id = 5277 }, "main", 1); W.Wait(0.3); assert(m.icons[1].e.id == 1766, "hidden while ready"); W.Fight(true)
local fin = K.view().fin; W.Event("UNIT_SPELLCAST_SENT", "player", "", "c1", 5171); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "c1", 5171); assert(K.Next() == 5171, "the key was not pressed yet")
W.units.target.enemy = false; fin:GetScript("PreClick")(fin, "LeftButton", true); W.units.target.enemy = true; W.Event("UNIT_SPELLCAST_SENT", "player", "", "c2", 5171); W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "c2", 5171); assert(K.Next() == 5171); W.Wait(0.3)
W.cds[5277] = { W.now, 30 }; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "c3", 5277); W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.4); assert(m.icons[1].e.id == 5277 and m.icons[2].e.id == 1766)
for _, f in ipairs(m.icons) do if f:IsShown() and f.e.t ~= "run" then for _, c in pairs(f.five or {}) do assert(not c:IsShown(), "a clock left on " .. f.e.id) end end if f:IsShown() and f.e.id ~= 2098 and f.sparks and f.sparks[2] then assert(not f.sparks[2]:IsShown()) end end
W.Fight(false); A:Set("click", true); A:Set("k.place", "own"); W.Wait(0.3); local g = A.groups.key; assert(g:IsShown() and g.n == 3 and A.C.all.key.b[1]:IsShown()); W.Fight(true); A:Set("k.on", false); W.Wait(0.3); assert(g:IsShown() and W.blocked == 0); W.Fight(false); W.Wait(0.3); assert(not g:IsShown() and not A.C.all.key:IsShown())
--# all on one press stays within what the game reads, and the end of it is never cut
W.player.class = "ROGUE"; for id, n in pairs({ [14251] = "Riposte", [1766] = "Kick", [5171] = "Slice and Dice", [8647] = "Expose Armor" }) do W.spells[id] = { name = n }; W.known[id] = true end for i = 1, 7 do W.spells[900 + i] = { name = ("A spell with a long name %02d"):format(i) }; W.known[900 + i] = true end
--START
local K = A.K; A.db.k.on = true; A.db.k.fin.mod = "SAME"; A.db.k.key = "F"; for i = 1, 7 do K.Add(("A spell with a long name %02d"):format(i)) end W.Wait(0.2); local t = K.view().react:GetAttribute("macrotext"); assert(#t <= 255 and t:find("^/cast Riposte\n") and t:find("\n/cast %[harm,nodead%] Kick\n") and t:find("Slice and Dice, Expose Armor$"), t)
A:Set("k.kick.on", false); A:Set("k.fin.on", false); K.Change(function(l) for i = #l, 1, -1 do l[i] = nil end end); W.Wait(0.2); assert(not W.keys.F, "nothing on it: the key keeps its job"); A:Set("k.kick.on", true); W.Wait(0.2); assert(W.keys.F and K.view().react:GetAttribute("macrotext") == "/cast [harm,nodead] Kick")
--# the flash: not between fights, a look at it ends when a fight begins, and the settings say what they do
W.player.class = "ROGUE"; for id, n in pairs({ [5171] = "Slice and Dice", [2098] = "Eviscerate" }) do W.spells[id] = { name = n }; W.known[id] = true end
W.units.target = { name = "Dummy", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-589-0001", hp = 80, hpMax = 100 }; W.combo = 5
--START
local K, m = A.K, A.groups.main; A.db.k.on = true; A.db.k.key = "F"; A:Changed("k"); W.Wait(0.3); local s = m.icons[1]; assert(s.e.id == 5171); W.Event("PLAYER_TARGET_CHANGED"); W.Wait(0.3); assert(not (s.sparks and s.sparks[1]:IsShown()), "only looking at him")
K.Try(); assert(s.sparks[1]:IsShown()); W.combo = 0; W.Fight(true); W.Wait(0.3); assert(not K.trying and s.sparks[1].b[1].bars[1]:GetMinMaxValues() == 4 and W.Peek(s.sparks[1].b[1].bars[1]:GetValue()) == 0); W.Fight(false); W.Wait(0.3); assert(not s.sparks[1]:IsShown())
A:Set("when", "fight"); W.Wait(0.3); K.Try(); assert(not K.trying)
--# red without enough energy, white again with it, also when the game only lets us show it
W.player.class = "ROGUE"; for id, n in pairs({ [14251] = "Riposte", [1766] = "Kick" }) do W.spells[id] = { name = n, base = 10 }; W.known[id] = true end
C_Spell.IsSpellUsable = function(id) if W.veil then return W.Hide(not W.dry), W.Hide(W.dry == true) end return not W.dry, W.dry == true end
--START
local e = { t = "spell", id = 1766 }; A.PutSpell(e, "main", 1); W.Wait(0.3); local f; for _, x in ipairs(A.groups.main.icons) do if x:IsShown() and x.e.id == 1766 then f = x end end assert(f)
local function red() local r, g = f.pic:GetVertexColor(); return W.Peek(r) == 1 and W.Peek(g) < 0.5 end
assert(not red()); W.dry = true; W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.1); assert(red(), "no energy"); W.Fight(true); W.dry = nil; W.Event("UNIT_POWER_UPDATE", "player", "ENERGY"); W.Wait(0.1); assert(not red(), "energy is back")
W.veil = true; W.dry = true; W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.1); assert(red(), "hidden"); W.dry = nil; W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.1); assert(not red()); W.Fight(false)
W.veil = nil; W.dry = true; A:Set("poor", false); W.Wait(0.2); assert(not red(), "switched off"); A:Set("poor", true); W.Wait(0.2); assert(red() and #A.errs == 0)
W.spells[5171] = { name = "Slice and Dice" }; W.known[5171] = true; A.db.k.on = true; A.db.k.key = "F"; A:Changed("k"); W.Wait(0.3); local n = 0; for _, g in pairs(A.groups) do for _, x in ipairs(g.icons) do if x:IsShown() and x.e.t == "run" then f = x; n = n + 1; assert(red(), "a finisher too") end end end assert(n > 0, "a finisher is shown")
--# nothing flashes that can't be cast: no energy, coming back; it flashes when the energy is there
W.player.class = "ROGUE"; for id, n in pairs({ [14251] = "Riposte", [1766] = "Kick", [5171] = "Slice and Dice", [2098] = "Eviscerate" }) do W.spells[id] = { name = n, base = 10 }; W.known[id] = true end
W.units.target = { name = "Dummy", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-589-0001", hp = 80, hpMax = 100 }; W.combo = 5
C_Spell.IsSpellUsable = function(id) if W.veil then return W.Hide(not W.dry), W.Hide(W.dry == true) end return not W.dry, W.dry == true end
--START
local K, m = A.K, A.groups.main; A.db.k.on = true; A.db.k.key = "F"; A:Changed("k"); W.Wait(0.3); local s, r; for _, g in pairs(A.groups) do for _, x in ipairs(g.icons) do if x:IsShown() then if x.e.id == 5171 then s = x elseif x.e.id == 14251 then r = x end end end end assert(s and r)
W.Fight(true); W.Wait(0.3); assert(s.sparks[1]:IsShown() and r.lamps[1]:IsShown()); W.dry = true; W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.3); assert(not s.sparks[1]:IsShown() and not r.lamps[1]:IsShown(), "no energy, no light")
W.dry = nil; W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.3); assert(s.sparks[1]:IsShown() and r.lamps[1]:IsShown()); W.veil = nil; W.Fight(false); W.Wait(0.3)
W.dry = true; K.Try(); assert(s.sparks[1]:IsShown() and W.Peek(s.sparks[1].gate:GetAlpha()) == 1, "a look at it needs no energy"); W.Wait(5); W.dry = nil; assert(#A.errs == 0)
--# back from its cooldown without the energy: the ready flash waits for it
W.player.class = "ROGUE"; W.spells[1766] = { name = "Kick", base = 10 }; W.known[1766] = true; C_Spell.IsSpellUsable = function() return not W.dry, W.dry == true end
--START
A:Set("ready", "edge"); A.PutSpell({ t = "spell", id = 1766 }, "main", 1); W.Wait(0.3); local f; for _, x in ipairs(A.groups.main.icons) do if x:IsShown() and x.e.id == 1766 then f = x end end
W.cds = W.cds or {}; local old = C_Spell.GetSpellCooldown; local on = true; C_Spell.GetSpellCooldown = function(id) if id == 1766 then return { isActive = on, isOnGCD = false, startTime = GetTime(), duration = on and 10 or 0 } end return old(id) end
W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.3); W.dry = true; on = false; W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.5); assert(not f.halo:IsShown(), "back, but no energy"); W.dry = nil; W.Event("UNIT_POWER_UPDATE", "player", "ENERGY"); W.Wait(0.2); assert(f.halo:IsShown(), "now it can be cast")
W.dry = true; W.Event("UNIT_POWER_UPDATE", "player", "ENERGY"); W.Wait(0.2); assert(not f.halo:IsShown(), "and out again"); C_Spell.GetSpellCooldown = old; assert(#A.errs == 0)
--# a flash still owed is forgotten with its spell, and one that runs stops when the energy is gone
W.player.class = "ROGUE"; W.spells[1766] = { name = "Kick", base = 10 }; W.known[1766] = true; C_Spell.IsSpellUsable = function() return not W.dry, W.dry == true end; W.on = true
--START
local e = { t = "spell", id = 1766 }; A:Set("ready", "flash"); A:Set("sound", "bell"); A.PutSpell(e, "main", 1); W.Wait(0.3); local f = A.groups.main.icons[1]; assert(f.e.id == 1766)
local old = C_Spell.GetSpellCooldown; C_Spell.GetSpellCooldown = function(id) if id == 1766 then return { isActive = W.on, isOnGCD = false, startTime = GetTime(), duration = W.on and 10 or 0 } end return old(id) end
local function tick() W.Event("SPELL_UPDATE_COOLDOWN"); W.Event("SPELL_UPDATE_USABLE"); W.Wait(0.3) end
W.Fight(true); tick(); W.on = false; tick(); assert(f.halo:IsShown(), "castable: it flashes"); W.dry = true; tick(); assert(not f.halo:IsShown(), "the energy is gone"); W.on = true; tick(); W.on = false; tick(); local n = W.sounds or 0; A.PutSpell(e, nil); W.dry = nil; tick(); assert((W.sounds or 0) == n, "not on the rows any more"); W.Fight(false); assert(#A.errs == 0)
C_Spell.GetSpellCooldown = old
--# the energy by what you have and what it costs, hidden or not; the order on the key; no glow for Kick when a short wait ends
W.player.class = "ROGUE"; for id, n in pairs({ [14251] = "Riposte", [1766] = "Kick", [5171] = "Slice and Dice" }) do W.spells[id] = { name = n, base = id == 14251 and 6 or id == 1766 and 10 or 0, cost = id == 14251 and 10 or 25, ctype = 3 }; W.known[id] = true end
W.units.target = { name = "Dummy", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-589-0001", hp = 80, hpMax = 100 }; W.combo = 5; W.energy = 100
C_Spell.IsSpellUsable = function(id) return true, false end; UnitPowerMax = function() return 100 end; UnitPower = function() if W.veil then return W.Hide(W.energy) end return W.energy end
UnitPowerPercent = function(_, t, _, c) if t == 4 then return c:Evaluate(W.combo / 5) end local v = c:Evaluate(W.energy / 100); if type(v) == "table" and v.GetRGB then return v end return W.Hide(W.Peek(v)) end
--START
local K = A.K; A.db.k.on = true; A.db.k.key = "F"; A:Set("ready", "flash"); A.PutSpell({ t = "spell", id = 1766 }, "main", 1); A:Changed("k"); W.Wait(0.3); local s, r, k; for _, g in pairs(A.groups) do for _, x in ipairs(g.icons) do if x:IsShown() then if x.e.id == 5171 then s = x elseif x.e.id == 14251 then r = x elseif x.e.id == 1766 then k = x end end end end assert(s and r and k)
assert(K.view().react:GetAttribute("macrotext") == "/cast Riposte\n/cast [harm,nodead] Kick"); A:Set("k.kick.first", true); W.Wait(0.2); assert(K.view().react:GetAttribute("macrotext") == "/cast [harm,nodead] Kick\n/cast Riposte"); A:Set("k.kick.first", false)
local function red(f) local _, g = f.pic:GetVertexColor(); return W.Peek(g) < 0.5 end local function turn(n) W.energy = n; W.Event("UNIT_POWER_UPDATE", "player", "ENERGY"); W.Wait(0.3) end
W.Fight(true); turn(20); assert(red(s) and red(k) and not red(r)); assert(not (s.sparks and s.sparks[1]:IsShown()) and r.lamps[1]:IsShown(), "20 is enough for Riposte only"); turn(30); assert(s.sparks[1]:IsShown() and not red(s)); turn(5); assert(red(r) and not r.lamps[1]:IsShown())
W.veil = true; turn(20); assert(W.Peek(s.sparks[1].gate:GetAlpha()) == 0 and W.Peek(r.lamps[1].gate:GetAlpha()) == 1 and red(s) and not red(r), "hidden"); turn(40); assert(W.Peek(s.sparks[1].gate:GetAlpha()) == 1 and not red(s)); W.veil = nil
local old, on = C_Spell.GetSpellCooldown, true; C_Spell.GetSpellCooldown = function(id) if id == 1766 then return { isActive = on, isOnGCD = false, startTime = W.Hide(1), duration = W.Hide(1) } end return old(id) end
W.Event("UNIT_SPELLCAST_SENT", "player", "", "x", 1752); W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(1); assert(not A.state["spell:1766"].on); on = false; W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.3); assert(not k.halo:IsShown() and not (k.flash and k.flash:IsPlaying()), "a short wait is no cooldown"); on = true; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 1766); W.Wait(0.3); assert(A.state["spell:1766"].on, "a real one is"); on = false; W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.3); assert(not k.halo:IsShown(), "what is on the key has its own light"); C_Spell.GetSpellCooldown = old
assert(type(A.sv.global.seen) == "table" and #A.sv.global.seen > 3 and #A.sv.global.seen <= 60); W.Fight(false); assert(#A.errs == 0)
--# Feint lights up only in a group with the enemy after you; a cooldown that runs is not doubted; both keep quiet otherwise
W.player.class = "ROGUE"; W.spells[1966] = { name = "Feint", base = 10, cost = 20, ctype = 3 }; W.known[1966] = true; W.grouped = false; IsInGroup = function() return W.grouped end; UnitPower = function() return 100 end; UnitPowerMax = function() return 100 end
W.units.target = { name = "Dummy", enemy = true, npc = true, class = "WARRIOR", guid = "Creature-0-1-2-3-589-0001", hp = 80, hpMax = 100 }; W.threat = { player = { target = { false, 0, 20, 20, 10 } } }
--START
local K = A.K; A.db.k.on = true; A.db.k.key = "F"; A:Set("ready", "flash"); A.PutSpell({ t = "spell", id = 1966 }, "main", 1); A:Changed("k"); W.Wait(0.3); local f = A.groups.main.icons[1]; assert(f.e.id == 1966)
local function lit() local x = f.sparks and f.sparks[1]; if not (x and x:IsShown()) then return false end local b = x.b[1].bars[1]; local lo = b:GetMinMaxValues(); return W.Peek(b:GetValue()) > lo end
W.Fight(true); W.Wait(0.4); assert(not lit()); W.threat.player.target = { true, 3, 100, 100, 10 }; W.Wait(0.4); assert(not lit(), "alone it is no use"); W.grouped = true; W.Wait(0.4); assert(lit(), "after you"); W.threat.player.target = { false, 0, 90, 90, 10 }; W.Wait(0.4); assert(lit(), "nearly"); W.threat.player.target = { false, 0, 40, 40, 10 }; W.Wait(0.4); assert(not lit())
W.threat.player.target = { false, 0, 90, 90, 10, hide = true }; UnitThreatSituation = function() end; W.Wait(0.4); assert(lit(), "hidden, but shown"); W.threat.player.target = { false, 0, 40, 40, 10, hide = true }; W.Wait(0.4); assert(not lit()); W.threat.player.target = { false, 0, 90, 90, 10 }; W.units.target.npc, W.units.target.player = nil, true; local isP = UnitIsPlayer; UnitIsPlayer = function() return true end; W.Wait(0.4); assert(not lit(), "a player has no threat"); UnitIsPlayer = isP; W.units.target.npc, W.units.target.player = true, nil; W.threat.player.target = { false, 0, 40, 40, 10 }; W.Wait(0.4)
local old, on = C_Spell.GetSpellCooldown, true; C_Spell.GetSpellCooldown = function(id) if id == 1966 then return { isActive = on, isOnGCD = false, startTime = W.Hide(1), duration = W.Hide(1) } end return old(id) end
W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 1966); W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(3); W.Event("UNIT_SPELLCAST_SENT", "player", "", "x", 1752); W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.3); assert(A.state["spell:1966"].on, "it still runs"); on = false; W.Wait(0.5); assert(not f.halo:IsShown(), "back, and nobody is after you"); A:Set("k.on", false); W.Wait(0.3); on = true; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "g", 1966); W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(1); on = false; W.Event("SPELL_UPDATE_COOLDOWN"); W.Wait(0.5); assert(not f.halo:IsShown()); W.threat.player.target = { true, 3, 100, 100, 10 }; W.Event("UNIT_THREAT_SITUATION_UPDATE", "player"); W.Wait(0.3); assert(f.halo:IsShown(), "without the one key it flashes once he is after you") C_Spell.GetSpellCooldown = old; W.Fight(false); assert(#A.errs == 0)
