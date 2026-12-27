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
