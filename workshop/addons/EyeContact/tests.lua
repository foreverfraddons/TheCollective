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
--# three looks with curves: every frame draws, fights change nothing, only the words take a click, the small bars go along and come back
A:Set("on", true); W.Wait(0.3)
for _, id in ipairs({ "arcs", "close", "crown" }) do
  assert(A:UseLook(id)); W.Wait(0.3); assert(A.db.look == id and A.db.style == id and A.db.res.look == "arcs", id .. A.db.look .. A.db.res.look)
  local f = A.frames.player; assert(f.b.hp.curve and f.b.hits, id .. ": curve"); assert(not f.b.hpLine.t:IsShown() and f.b.hp.shade:IsShown() and not f.b.hp.back:IsShown())
  assert(not A.frames.focus.b.hp.curve and A.frames.focus.b.style == "quiet"); A.F.All(f.b); A.E.Put("player", "hp", "to", "down"); A:Changed("ed"); W.Wait(0.2); assert(f.b.hp.way == "down"); A.E.Put("player", "hp", "to", "left"); A:Changed("ed"); W.Wait(0.2); assert(f.b.hp.way == "up", "a standing curve can't lie"); A.db.ed = {}
  assert(A:Arrange(true)); W.Wait(0.2); for _, k in ipairs({ "player", "target" }) do local x, y, w, h = A.Seen(A.pieces[k]); assert(x and w > 40 and h > 40, id .. " " .. k) end A:Arrange(false)
  W.Fight(true); W.Wait(0.5); assert(W.blocked == 0); W.Fight(false); W.Wait(0.2)
end
assert(A:UseLook("side")); W.Wait(0.3); local b = A.frames.player.b; assert(not b.hp.curve and b.hp.back:IsShown() and b.hpLine.t:IsShown() and A.db.res.look == "stack" and A.db.look == "side"); assert(A.frames.player:GetHeight() == 62, "its size")
--# health and power fill the way you want, and what hangs on them goes along
for _, way in ipairs({ "left", "up", "down", "right" }) do for _, look in ipairs({ "side", "face", "quiet" }) do
  A.db.ed = {}; A:UseLook(look); A.E.Put("player", "hp", "to", way); A.E.Put("player", "pp", "to", way); A:Changed("ed"); W.Wait(0.2); local b = A.frames.player.b
  assert(b.hp.way == way and b.pp.way == way and b.heal.way == way and b.wall.way == way, way); local tall = way == "up" or way == "down"; assert(b.hp:GetOrientation() == (tall and "VERTICAL" or "HORIZONTAL"))
end
  for _, key in ipairs({ "power", "swing", "cast", "points" }) do A.db.res.parts[key].show = true; A.E.Put(key, "bar", "to", way) end A:Changed("res"); W.Wait(0.2); assert(A.parts.power.way == way and A.parts.points.full.way == way); A.R.Marks(A.parts.power, { price = function() return { 25 } end, maxPower = function() return 100 end })
end
A.db.ed = {}; A:Changed("ed"); W.Wait(0.2)
--# what a text says, and names cut after some letters
A:UseLook("side"); A.E.Put("player", "pct", "say", "max"); A.E.Put("player", "num", "say", "miss"); A.E.Put("player", "name", "cut", 3); A:Changed("ed"); W.Wait(0.2); local b = A.frames.player.b; W.player.name = "Vênding"; A.F.All(b)
assert(b.name:GetText() == "Vên.", b.name:GetText()); assert(b.pct:GetText():find(" / "), b.pct:GetText()); assert(b.num:GetText():find("^%-"), b.num:GetText()); A.E.Put("player", "name", "cut", 20); A.F.Name(b); assert(b.name:GetText() == "Vênding"); A.db.ed = {}

--# your own arrangement of the small bars survives a visit to the curves, also with a layout you saved
A:UseLook("side"); A.Y.Look("rail"); A:Set("res.parts.gcd.w", 111); A.db.pos.gcd = { 7, 8 }; assert(A:KeepLayout("home")); assert(A:UseLook("arcs")); A:UseLook("crown"); assert(A.db.res.look == "arcs" and A.db.res.parts.gcd.shape == "arc")
A:UseLook("side"); assert(A.db.res.look == "rail" and A.db.res.parts.gcd.w == 111 and A.db.pos.gcd[1] == 7 and A.db.res.keep == nil, A.db.res.look .. A.db.res.parts.gcd.w)
A:UseLook("close"); assert(A:UseLook("home")); assert(A.db.look == "home" and A.db.style == "side" and A.db.res.look == "rail" and A.db.res.parts.mana.shape == "bar" and A.db.pos.gcd[1] == 7, tostring(A.db.res.look))
local d = A.Copy(A.db); d.res.keep = { look = 5, parts = "x" }; A.Y.Check(d); assert(d.res.keep == nil); A:DropLayout("home")
--# a bar gets its colour back, and the glow follows the target
A:UseLook("side"); W.Wait(0.2); local off = A.parts.swing.off; local r0 = off:GetStatusBarColor(); A.E.Put("swing", "off", "col", "ff0000"); A:Changed("ed"); W.Wait(0.2); assert(off:GetStatusBarColor() == 1); A.db.ed = {}; A:Changed("ed"); W.Wait(0.2); assert(off:GetStatusBarColor() == r0, "its own colour again")

--# the power bar is pulled longer and shorter by its side, in every look, and one step back
A:ToggleWindow(); W.Wait(0.3); local P = A.E.P
for _, look in ipairs({ "side", "face", "quiet" }) do A.db.ed = {}; A:UseLook(look); W.Wait(0.2); P.kind = "player"; P.part = "pp"; P.fitNow = true; P:Read(); W.Wait(0.1); local r = P.obj().parts.pp.r; local w0 = r:GetWidth(); local b = P.pulls[2]
  if not (b and b:IsShown()) then b = P.pulls[1] end assert(b:IsShown(), look .. ": a handle"); W.cursor = { 500, 500 }; b:GetScript("OnMouseDown")(b); W.cursor = { 500 - b.hx * 60, 500 }; W.Wait(0.1); b:GetScript("OnMouseUp")(b); W.Wait(0.2)
  assert(r:GetWidth() < w0 - 10, look .. ": shorter " .. w0 .. " " .. r:GetWidth()); assert(math.abs(A.frames.player.b.pp:GetWidth() - A.E.Get("player", "pp", "len") * A.frames.player.b.ppLong) < 1, "the real one too"); P.undoB:Click(); W.Wait(0.2); assert(math.abs(r:GetWidth() - w0) < 1, look .. ": back") end
A:ToggleWindow()
--# the direction stands open at the top, for the bar and for the whole frame, and one click turns it on the screen too
A:UseLook("face"); A:ToggleWindow(); W.Wait(0.3); local P = A.E.P
local function press(part, words, way) P.kind = "player"; P.part = part; P:Read(); W.Wait(0.1); for _, r in ipairs(P.S.lines.now) do if r.o[1] == "ways" and r.o[3]:find(words) then assert(r:IsShown(), "open"); for _, b in ipairs(r.c.b) do if b.way == way then b:Click(); W.Wait(0.2); assert(P.obj()[words:find("Power") and "pp" or "hp"].way == way); return true end end end end end
local b = A.frames.player.b; assert(b.hp.way == "left"); for _, w in ipairs({ "right", "up", "down", "left", "right" }) do assert(press("hp", "Grows", w)); assert(b.hp.way == w and b.pp.way == "left", w) end
assert(press(A.E.ALL, "Power", "right") and b.pp.way == "right"); assert(press(A.E.ALL, "Health", "left") and b.hp.way == "left"); P.undoB:Click(); W.Wait(0.2); assert(b.hp.way == "right", "undo")
A.db.ed = {}; A:Changed("ed"); assert(press("hp", "Grows", "right")); P.undoB:Click(); W.Wait(0.2); assert(A.E.Get("player", "hp", "to") == nil and b.hp.way == "left", "undo gives it back to the look"); assert(press("hp", "Grows", "up")); P:Read(); for _, r in ipairs(P.S.lines.now) do if r.o[1] == "ways" then for _, q in ipairs(r.c.b) do if q.way == "up" then q:Click() end end end end W.Wait(0.2); assert(A.E.Get("player", "hp", "to") == nil and b.hp.way == "left", "a click on the lit one too")
--# the look Solid: one box, matte, mana with its percent; your places stay, except from the arcs; the next look takes it off
A:MoveTo("player", -400, 100); A:UseLook("solid"); W.Wait(0.3); local b = A.frames.player.b; assert(A.db.pos.player and math.abs(A.db.pos.player[1] + 400) < 1, "stays"); assert(b.solid and b.body.e.t:IsShown() and not b.hpLine.t:IsShown() and b.pow:GetText():find(" || ", 1, true) and b.pow:IsShown() and not b.lvl:IsShown())
assert(tostring(b.hp:GetStatusBarTexture():GetTexture()):find("matte") and b.name:GetFont():find("Bold")); W.Fight(true); W.Wait(0.5); A.F.All(b); W.Fight(false); assert(W.blocked == 0)
A:Set("s.player.pic", "3d"); W.Wait(0.2); assert(b.pic:IsShown() and b.body:GetWidth() < 210 - 70); A:Set("s.player.pw", 0); W.Wait(0.2); assert(not b.pp:IsShown())
for _, l in ipairs({ "side", "arcs", "quiet", "face" }) do A:UseLook(l); W.Wait(0.3); assert(not b.solid and not b.body.e.t:IsShown() and not tostring(b.hp:GetStatusBarTexture():GetTexture()):find("matte") and tostring(b.lead:GetTexture()):find("star"), l); assert(({ b.name:GetShadowOffset() })[1] == 0) end
A:UseLook("arcs"); W.Wait(0.2); A:UseLook("solid"); W.Wait(0.3); assert(next(A.db.pos) == nil and math.abs(A.Spot(A.frames.player)) > 200, "not round your character any more"); assert(tostring(b.hp:GetStatusBarTexture():GetTexture()):find("matte") and not b.hp.curve)
A:UseLook("side"); W.Wait(0.2); A:MoveTo("player", -300, 50); for _, p in ipairs(A.cfg.pages) do for _, o in ipairs(p) do if o[3] == "Arrangement" then o[2][2]("solid"); W.Wait(0.2); assert(A.db.s.player.pic == "none"); o[2][2]("side"); W.Wait(0.2); assert(A.db.style == "side" and A.db.s.player.pic == "3d" and A.db.s.player.w == 290 and math.abs(A.db.pos.player[1] + 300) < 1) end end end
W.units.pet = { name = "Bramble", npc = true, class = "WARRIOR", dead = true, level = 4 }; A:UseLook("solid"); W.Wait(0.3); A.F.All(A.frames.pet.b); assert(A.frames.pet.b.word:GetText() == "Dead"); W.units.pet.dead = nil; A.F.All(A.frames.pet.b); assert(A.frames.pet.b.word:GetText() == "")
