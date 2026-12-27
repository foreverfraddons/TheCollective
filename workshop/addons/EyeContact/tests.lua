--# target: bars, words, elite, eye open while it looks at me, all with hidden numbers in a fight
W.units.target = { name = "Ashmaw", class = "WARRIOR", level = 44, npc = true, enemy = true, hp = 40, hpMax = 100, kind = "elite" }; W.units.targettarget = W.player
--START
local fr = A.view(); local b = fr.target.b; W.Fight(true); W.Event("PLAYER_TARGET_CHANGED"); assert(fr.target:IsShown() and W.Peek(b.name:GetText()) == "Ashmaw" and b.word:GetText() == "Elite" and b.eye:GetAlpha() == 1); assert(W.Peek(b.low:GetAlpha()) == 0)
W.units.target.hp = 15; W.Event("UNIT_HEALTH", "target"); assert(W.Peek(b.low:GetAlpha()) == 1, "almost dead"); W.units.targettarget = { name = "Borin", class = "WARRIOR" }; W.Event("UNIT_TARGET", "target"); assert(b.eye:GetAlpha() == 0); W.Wait(0.3); assert(W.Peek(fr.targettarget.b.name:GetText()) == "Borin")
W.units.target, W.units.targettarget = nil, nil; W.Event("PLAYER_TARGET_CHANGED"); W.Wait(0.3); assert(A:Running() == 0, A:Running())
--# casts: gold, grey, interrupted, hidden times; own cast bar steps back for Running on Empty
W.units.target = { name = "Hexer", class = "MAGE", npc = true, enemy = true }
--START
local fr = A.view(); local c = fr.target.b.cast; W.casts = { target = { name = "Rite", s = GetTime(), d = 2, no = true } }; W.Event("UNIT_SPELLCAST_START", "target"); W.Wait(0.5); assert(c:IsShown() and c.no:IsShown() and c.time:GetText() == "1.5", tostring(c.time:GetText())); W.casts = {}; W.Event("UNIT_SPELLCAST_INTERRUPTED", "target"); assert(c.t:GetText() == "Interrupted"); W.Wait(1); assert(not c:IsShown())
W.Fight(true); W.casts = { target = { name = "Rite", s = GetTime(), d = 2, no = false, hide = true } }; W.Event("UNIT_SPELLCAST_START", "target"); W.Wait(0.2); assert(c:IsShown() and W.Peek(c.no:GetAlpha()) == 0); W.casts = {}; W.Event("UNIT_SPELLCAST_STOP", "target"); assert(not c:IsShown()); W.Fight(false)
A.hub.addons.runningonempty = { Live = function() return true end, db = { parts = { cast = { show = true } } } }; W.casts = { player = { name = "Bolt", s = GetTime(), d = 2 } }; W.Event("UNIT_SPELLCAST_START", "player"); assert(not fr.player.b.cast:IsShown()); A.hub.addons.runningonempty = nil; W.Event("UNIT_SPELLCAST_START", "player"); assert(fr.player.b.cast:IsShown())
--# rests next to Command Center's frames, draws when told so
W.loaded = { CommandCenter = true }; W.maybe.CommandCenterDB = 1; CommandCenterDB = { global = { unitFrames = { on = true } } }
--START
local fr = A.view(); assert(not fr.player:IsShown() and A.away == nil); A:Set("anyway", true); W.Wait(0.1); assert(fr.player:IsShown())
--# every look, moving mode, idle, combo points
W.player.class = "ROGUE"; W.units.target = { name = "Hexer", class = "MAGE", npc = true, enemy = true }; W.combo = 3
--START
local fr, ex = A.view(); W.Wait(0.1); assert(fr.target.b.pts[3]:IsShown() and fr.target.b.pts[3]:GetValue() == 3); for _, l in ipairs(A.cfg.looks) do A:UseLook(l.id); W.Wait(0.1); assert(A:Arrange(true, true)); W.Wait(0.1); local _, e = A.view(); assert(e.boss1:IsShown() and not fr.player:IsShown()); A:Arrange(false, true); W.Wait(0.1); assert(fr.player:IsShown() and not e.boss1:IsShown()) end
W.units.target = nil; A:Set("idle", true); W.Wait(0.1); W.player.hp = W.player.hpMax; W.Event("UNIT_HEALTH", "player"); assert(W.Peek(fr.player.b:GetAlpha()) < 0.5, tostring(W.Peek(fr.player.b:GetAlpha())) .. tostring(fr.player:IsShown()) .. tostring(A.arranging)); W.Fight(true); assert(fr.player.b:GetAlpha() == 1)

--# your own bars: nothing twice at first, and all of Running on Empty in here
assert(A.parts.power and not A.Used("power") and not A.Used("cast") and A.Used("gcd")); A:Set("res.parts.cast.show", true); W.Wait(0.2); assert(not A.OwnCast()); A:Set("res.parts.cast.show", false); W.Wait(0.2); assert(A.OwnCast()); for _, l in ipairs({ "arcs", "rail", "stack" }) do assert(A.Y.Look(l)); W.Wait(0.2) end; A.db.pos.power = { 5, 5 }; A:UseLook("face"); assert(A.db.pos.power and A.db.pos.power[1] == 5, "the bars stay")
--# settings of the old addon come along, once
RunningOnEmptyDB = { profiles = { Default = { on = true, rest = 40, parts = { points = { show = true, w = 200, h = 14, font = 11, shape = "bar", text = "none" }, health = { show = true, w = 99, h = 9 } }, pos = { points = { 7, -99 } } } } }; W.maybe.RunningOnEmptyDB = 1
--START
assert(A.db.res.rest == 40 and A.db.res.parts.points.w == 200 and A.db.pos.points[2] == -99 and A.db.res.parts.health.show == false and A.db.res.parts.health.w == 99 and A.db.res.parts.power.w == 240)
--# hidden mana, a cast with its price, five seconds, totems (shaman)
for _, k in ipairs({ "health", "power", "cast" }) do A:Set("res.parts." .. k .. ".show", true) end W.Wait(0.2)
W.spells[403] = { name = "Lightning Bolt", cost = 200, rank = "Rank 3" }
W.Fight(true)
W.Event("UNIT_HEALTH", "player"); W.Event("UNIT_POWER_FREQUENT", "player", "MANA")
assert(A.parts.power:IsShown() and A.parts.power:GetAlpha() == 1)
assert(A.parts.power.bar:GetValue() == 1500)
W.cast = { name = "Lightning Bolt", id = 403, s = W.now, d = 2.5 }
W.Event("UNIT_SPELLCAST_START", "player", "id", 403); W.Wait(0.3)
assert(A.parts.cast:IsShown()); assert(A.parts.power.cost:IsShown() and A.parts.power.cost:GetValue() == 200)
W.cast = nil; W.Event("UNIT_SPELLCAST_SUCCEEDED", "player", "id", 403); W.Event("UNIT_SPELLCAST_STOP", "player"); W.Wait(0.2)
assert(not A.parts.cast:IsShown()); assert(A.parts.five:IsShown()); W.Wait(5.2); assert(not A.parts.five:IsShown(), "five seconds over")
W.totems = { { "Searing Totem", W.now, 30 } }; W.Event("PLAYER_TOTEM_UPDATE", 1); W.Wait(0.5)
assert(A.parts.totems:IsShown()); W.totems = {}; W.Event("PLAYER_TOTEM_UPDATE", 1); W.Wait(0.5); assert(not A.parts.totems:IsShown())
W.Fight(false); assert(A.parts.power:GetAlpha() == 0);
--# rogue: hidden combo points, swings with both hands, global cooldown
W.player.class, W.player.ptype = "ROGUE", 3; W.player.power[3], W.player.powerMax[3] = 60, 100
W.spells[1752] = { name = "Sinister Strike", cost = 45, ctype = 3 }
--START
for _, k in ipairs({ "health", "power", "cast" }) do A:Set("res.parts." .. k .. ".show", true) end W.Wait(0.2)
W.Fight(true); W.combo = 5; W.Event("UNIT_POWER_FREQUENT", "player", "COMBO_POINTS"); assert(A.parts.points:IsShown()); assert(A.parts.points.full:GetValue() == 5)
W.Event("PLAYER_SWING", 2.4, 0); W.Event("PLAYER_SWING", 1.8, 1); W.Wait(0.5); assert(A.parts.swing:IsShown() and A.parts.swing.off:IsShown())
W.Event("PLAYER_SWING", W.Hide(2.4), 0); W.Wait(3); assert(not A.parts.swing:IsShown())
W.cds[29515] = { W.now, 1, true }; W.Event("SPELL_UPDATE_COOLDOWN"); assert(A.parts.gcd:IsShown()); W.Wait(1.3); assert(not A.parts.gcd:IsShown())
assert(#A.Prices() == 1); assert(not A.Used("totems") and not A.Used("five"))
--# off in the middle of a cast leaves nothing running
for _, k in ipairs({ "health", "power", "cast" }) do A:Set("res.parts." .. k .. ".show", true) end W.Wait(0.2)
W.Fight(true); W.spells[403] = { name = "Lightning Bolt", cost = 200 }
W.cast = { name = "Lightning Bolt", id = 403, s = W.now, d = 2.5 }; W.Event("UNIT_SPELLCAST_START", "player"); W.Event("PLAYER_SWING", 2, 0); W.Wait(0.2)
A:Set("on", false); W.Wait(0.3); for _, f in pairs(A.parts) do assert(not f:IsShown()) end
--# a rival holds the frames: the old addon with the bars stays on
W.loaded = { CommandCenter = true }; W.maybe.CommandCenterDB = 1; CommandCenterDB = { global = { unitFrames = { on = true } } }; RunningOnEmptyDB = { profiles = { Default = { on = true } } }; W.maybe.RunningOnEmptyDB = 1
TheCollectiveHub = { addons = { runningonempty = { db = { on = true }, Set = function(o, k, v) o.db[k] = v end, Live = function(o) return o.db.on end } } }
--START
assert(not A:Live() and A.hub.addons.runningonempty.db.on == true and not A.db.res.from); A:Set("anyway", true); W.Wait(0.3); assert(A.hub.addons.runningonempty.db.on == false and A.db.res.from == "Default")
--# the editor: a frame made bigger stays where it is and moves as far as the mouse; the eye still opens and closes when made weaker
local E = A.E; local o = CreateFrame("Frame", nil, UIParent); o:SetSize(290, 62); o:SetPoint("CENTER"); local b = A.F.New(o, "target"); local function draw() A.F.Shape(b, A.db.s.target, "side", true) end draw(); local x0 = A.Spot(b.eye)
E.Put("target", "eye", "x", 40); draw(); local x1 = A.Spot(b.eye); assert(math.abs(x1 - x0 - 40) < 0.5); E.Put("target", "eye", "s", 2); draw(); draw(); local x2 = A.Spot(b.eye); assert(math.abs(x2 - x1) < 0.5, x2 - x1); E.Put("target", "eye", "o", 0.5); draw(); b.eye:SetAlpha(1); assert(b.eye:GetAlpha() == 0.5); b.eye:SetAlpha(0); assert(b.eye:GetAlpha() == 0); A.db.ed = {}; draw(); assert(math.abs(A.Spot(b.eye) - x0) < 0.5 and b.eye:GetScale() == 1); b.eye:SetAlpha(1); assert(b.eye:GetAlpha() == 1)
--# the editor: a hidden picture leaves no figure behind, a switch can be taken back with its value
A:ToggleWindow(); W.Wait(0.3); local P = A.E.P; local fr = A.view(); assert(fr.player.b.model:IsShown()); P.kind = "player"; P.part = "pic"; P:Read(); W.Wait(0.1); P.S.show:Click(); W.Wait(0.3); assert(not fr.player.b.model:IsShown() and not P.obj().model:IsShown() and fr.player.b.pic:GetAlpha() == 0, "all of it"); P.S.show:Click(); W.Wait(0.3); assert(fr.player.b.model:IsShown() and P.obj().model:IsShown())
A.E.Put("player", "pic", "o", 0.4); A:Changed("ed"); W.Wait(0.2); assert(math.abs(fr.player.b.model._SetModelAlpha - 0.4) < 0.01)
A:Set("s.target.aura", 33); P.kind = "target"; P.part = "auras"; P:Read(); W.Wait(0.1); P.S.show:Click(); assert(A.db.s.target.aura == 0); P.undoB:Click(); assert(A.db.s.target.aura == 33); P.S.show:Click(); P.S.show:Click(); assert(A.db.s.target.aura == 33, "keeps its size")
P.kind = "pet"; P.part = "low"; P:Read(); W.Wait(0.1); P.S.show:Click(); assert(A.db.low == 35, "only on the pet")
--# the layout box is as big as what shows: without the picture it is narrower, on both sides, and so is the place you can click
A:UseLook("face"); W.Wait(0.2); assert(A:Arrange(true, true)); W.Wait(0.2); local p = A.pieces.player; local x, _, w = A.Spot(p.box); local w0, x0 = w, x; assert(w0 >= 339, "with the picture " .. w0); A:Arrange(false, true)
A.E.Put("player", "pic", "hide", true); A:Changed("ed"); W.Wait(0.2); assert(A:Arrange(true, true)); W.Wait(0.2); A:FitBoxes(); x, _, w = A.Spot(p.box); assert(w < w0 - 90 and math.abs(x - x0) > 40, "without it " .. w); local fx = A.Spot(p.frame); assert(math.abs(fx - x0) < 1, "the frame itself stays")
local _, _, vw, _, dx = A.Seen(p); local sx = A:Snap(p, -dx + 4, 300); assert(math.abs(sx + dx) < 0.01, "what shows goes to the middle " .. sx .. " " .. dx); A:Arrange(false, true); W.Wait(0.2); W.Fight(true); W.Wait(0.3); assert(W.blocked == 0); W.Fight(false)
A.E.Put("player", "hp", "x", 250); A.E.Put("player", "pp", "x", 250); A:Changed("ed"); W.Wait(0.2); local f = A.view().player; A.db.ed = {}; A:Changed("ed"); A:UseLook("side"); W.Wait(0.2); A.E.Put("player", "pic", "hide", true); A.E.Put("player", "cast", "hide", true); A:Changed("ed"); W.Wait(0.2); assert(A:Arrange(true, true)); W.Wait(0.2); A:FitBoxes(); x, _, w = A.Spot(p.box); assert(w < 240, "side by side, no picture and no cast bar " .. w); A:Arrange(false, true)
--# a moved number moves on the real frame too, although the game hides its place
W.exists = W.exists; A:Set("on", true); W.Wait(0.3)
do
  local f = A.frames.player; local b = f.b; A.F.All(b); assert(issecretvalue((b.pct:GetPoint(1))), "the client hides the place")
  local before = b.pct._pts[1][4]; A.E.Put("player", "pct", "x", 37); A.E.Put("player", "num", "x", -21); local n0 = b.num._pts[1][4]; A:Changed("ed"); W.Wait(0.3); A.F.All(b)
  assert(b.pct._pts[1][4] == before + 37, "percent " .. before .. " " .. b.pct._pts[1][4]); assert(b.num._pts[1][4] == n0 - 21, "number")
  A.db.ed = {}; A:Changed("ed"); W.Wait(0.3); assert(b.pct._pts[1][4] == before)
end
