--# bars, keys and pages are set between fights only; paint works with hidden values in one
local b = KeylineButton1_1
assert(b.slot == 1 and b:IsVisible()); assert(KeylineButton2_1.slot == 61)
assert(W.keys["1"] == "KeylineButton1_1", tostring(W.keys["1"])); assert(b.keyText:GetText() == "1"); assert(KeylineBar1._drivers.page:find("bonusbar:1%]7"))
W.Fight(true)
W.Event("ACTIONBAR_SLOT_CHANGED", 1); W.Event("ACTIONBAR_UPDATE_COOLDOWN"); W.Event("ACTIONBAR_UPDATE_USABLE"); W.Event("ACTIONBAR_UPDATE_STATE"); assert(b.cd._cd)
W.Event("ACTION_RANGE_CHECK_UPDATE", 1, false, true); assert(b.far); W.Event("ACTION_RANGE_CHECK_UPDATE", 1, true, true); assert(not b.far)
W.Event("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", 10); assert(b.lit and b.halo:IsShown()); W.Event("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", 10); assert(not b.lit)
W.gameDoesIt = true; b:SetAttribute("action", 73); W.gameDoesIt = false; assert(b.slot == 73);
A:Set("bars.1.size", 60); W.Wait(0.2); assert(b.icon:GetWidth() == 46); W.Fight(false); W.Wait(0.2); assert(b.icon:GetWidth() == 60)
--# setting keys: take over, say so, undo, escape, not in a fight
local K = A.K
K.Binding(true); assert(K.binding); K.at = KeylineButton1_5; K.Pressed("2"); assert(W.keys["2"] == "KeylineButton1_5"); K.Undo(); assert(W.keys["2"] == "KeylineButton1_2")
W.shift = true; K.Pressed("R"); W.shift = false; assert(W.keys["SHIFT-R"] == "KeylineButton1_5"); K.Pressed("LSHIFT"); K.Pressed("ESCAPE"); assert(W.keys["SHIFT-R"] == nil); K.at = nil
W.Fight(true); assert(not K.binding); W.Fight(false)
assert(K.KeyName("SHIFT-2", 60) == "Shift 2" and K.KeyName("SHIFT-2", 44) == "Sh 2" and K.KeyName("SHIFT-2", 30) == "S2")
--# off gives the keys back
A:Set("on", false); W.Wait(0.2); assert(next(W.keys) == nil); assert(not KeylineBar1:IsShown())
--# stances and pet
W.forms = { { 1, true, true, 501 }, { 2, false, true, 502 } }
W.petbar = { { "Attack", "PET_ATTACK_TEXTURE", true, true, false, false }, { "Growl", 9, false, false, true, true } }; W.maybe.PET_ATTACK_TEXTURE = 1
--START
W.Event("UPDATE_SHAPESHIFT_FORMS"); W.Event("PET_BAR_UPDATE"); W.Wait(0.2); assert(KeylineStanceButton1.on and not KeylineStanceButton2.on and KeylineStance.used); assert(KeylinePetButton2.auto:IsShown())
--# a higher rank gets a star and can be put on the bar
W.spells[10] = { name = "Bolt", rank = "Rank 1" }; W.spells[11] = { name = "Bolt", rank = "Rank 2" }; W.known[10] = true; W.known[11] = true
--START
W.Event("SPELLS_CHANGED"); assert(KeylineButton1_1.up:IsShown()); assert(A.K.UpgradeRanks() == 24); W.Event("SPELLS_CHANGED"); assert(not KeylineButton1_1.up:IsShown())
--# damaged bars are mended, every shape and key style paints
A.db.bars = { 5, { size = 4000, when = "x" } }; A.cfg.check(A.db); assert(A.db.bars[2].size == 90 and A.db.bars[12].on)
for _, s in ipairs({ "key", "square", "circle", "six", "cut" }) do A:Set("shape", s); W.Wait(0.1) end
for _, s in ipairs({ "corner", "none", "line" }) do A:Set("keys", s); W.Wait(0.1) end
--# the range check is asked for once per slot and given back once; drawing again asks nothing
assert(next(W.ranges)); local n = W.rangeCalls; W.Event("ACTIONBAR_SLOT_CHANGED", 0); W.Event("ACTIONBAR_SLOT_CHANGED", 1); W.Event("PLAYER_ENTERING_WORLD"); assert(W.rangeCalls == n and not W.rangeBad)
KeylineButton1_1:SetAttribute("action", 73); KeylineButton1_1:SetAttribute("action", 1); A:Set("range", false); W.Wait(0.2); assert(next(W.ranges) == nil); A:Set("range", true); W.Wait(0.2); assert(next(W.ranges))
A:Set("on", false); W.Wait(0.2); assert(next(W.ranges) == nil and not W.rangeBad); A:Set("on", true); W.Wait(0.2); assert(next(W.ranges) and not W.rangeBad)
--# beside another action bar addon it never touches the range check, until it is told to be used all the same
W.loaded = W.loaded or {}; W.loaded.EllesmereUIActionBars = true; W.rangeCalls = 0; W.ranges = {}
--START
assert(A.held == "EllesmereUIActionBars" and not A:Live()); W.Event("ACTIONBAR_SLOT_CHANGED", 0); KeylineButton1_1:SetAttribute("action", 73); A.K.Paint(KeylineButton1_1); assert(W.rangeCalls == 0)
A.db.anyway = true; A:Switch(); assert(A:Live() and next(W.ranges) and not W.rangeBad); A.db.anyway = false; A:Switch(); assert(next(W.ranges) == nil and not W.rangeBad)
--# each bar: rows, upright, corners, strength in and outside fights, fading with time; adding and taking away; quick keys
local B, K = A.B, A.K; local f = B.Set(1)
A:Set("bars.1.per", 6); W.Wait(0.2); local w, h = f:GetSize(); assert(w > h * 2); A:Set("bars.1.tall", true); W.Wait(0.2); local w2, h2 = f:GetSize(); assert(h2 > w2 * 2, w2 .. " " .. h2); local x1, y1 = f.b[1]:GetCenter(); local x2, y2 = f.b[2]:GetCenter(); assert(math.abs(x1 - x2) < 1 and y2 < y1); A:Set("bars.1.from", "br"); W.Wait(0.2); local x3, y3 = f.b[1]:GetCenter(); assert(x3 > x1 and y3 < y1)
A:Set("bars.1.calm", 40); W.Wait(0.5); assert(math.abs(f:GetAlpha() - 0.4) < 0.01, f:GetAlpha()); W.Fight(true); W.Wait(0.6); assert(f:GetAlpha() == 1); W.Fight(false); W.Wait(0.1); assert(f:GetAlpha() < 1 and f:GetAlpha() > 0.4, "slowly"); W.Wait(0.6); assert(math.abs(f:GetAlpha() - 0.4) < 0.01)
A:Set("bars.1.fade", true); A:Set("bars.1.rest", 0); W.Wait(0.5); assert(f:GetAlpha() == 0); W.Run(f.b[1], "OnEnter"); W.Wait(0.3); assert(f:GetAlpha() >= 0.9); W.Run(f.b[1], "OnLeave"); W.Wait(1); assert(f:GetAlpha() == 0); assert(A:Running() == 0, "nothing left running")
A:Set("bars.1.mount", true); W.Wait(0.2)
assert(A:Arrange(true, true)); W.Wait(0.2); assert(f:GetAlpha() == 1, "seen while you move it"); local p = A.pieces.bar1; A:PickBox(p); W.Wait(0.1); local list = A.E.PanelOf(p); assert(#list > 20); for i = 1, 12 do A:PickBox(A.pieces[i <= 10 and "bar" .. i or i == 11 and "stance" or "pet"]); W.Wait(0.05) end
local i = A.AddBar(); W.Wait(0.4); assert(i and B.Set(i).used and A.hub.picked == A.pieces["bar" .. i], "a new bar, chosen"); K.Quick(); W.Wait(0.5); assert(K.binding and not A.arranging and f:GetFrameStrata() == "FULLSCREEN" and B.Set(1):GetAlpha() == 1); K.at = f.b[2]; K.Pressed("G"); assert(K.Store().G == "1:2"); K.Binding(false); W.Wait(0.5); assert(A.arranging and f:GetFrameStrata() == "LOW", "back to moving"); A:Arrange(false, true); W.Wait(0.2); assert(f:GetAlpha() == 0)
A.hub.startArrange = nil; K.Quick(); W.Wait(0.2); W.Fight(true); W.Wait(0.2); assert(not K.binding and W.blocked == 0); W.Fight(false); W.Wait(0.3); assert(f:GetFrameStrata() == "LOW")
--# a look and your own layouts know the new options too
A:Set("bars.1.tall", true); A:Set("bars.1.fade", true); W.Wait(0.2); assert(A:KeepLayout("mine")); A:UseLook("base"); W.Wait(0.2); assert(A.db.bars[1].tall == false and A.db.bars[1].fade == false); A:UseLook("mine"); assert(A.db.bars[1].tall and A.db.bars[1].fade)
--# holding a spell: every place lights up, empty and faded and hidden bars too; gone when it is dropped or a fight starts
local K, B = A.K, A.B; A.db.bars[2].on = true; A.db.bars[2].when = "fight"; A.db.bars[1].fade = true; A.db.bars[1].rest = 0; A:Changed("bars"); W.Wait(0.5)
local e = B.bars[1].b[3]; W.slots[e.slot] = nil; K.Paint(e); assert(e, "an empty one"); assert(e:GetAlpha() == 0, "alpha"); assert(B.bars[1]:GetAlpha() < 0.1, "bar " .. B.bars[1]:GetAlpha() .. tostring(B.bars[1].used))
W.held = { "spell", 1, "spell", 403 }; W.Event("CURSOR_CHANGED"); W.Wait(1); assert(K.holding and e:GetAlpha() == 1 and e.free:IsShown() and e.freeEdge:IsShown()); assert(B.bars[1]:GetAlpha() == 1, B.bars[1]:GetAlpha())
W.held = nil; W.Event("CURSOR_CHANGED"); W.Wait(3); assert(not K.holding and e:GetAlpha() == 0 and not e.free:IsShown() and B.bars[1]:GetAlpha() < 0.1)
W.held = { "money", 5 }; W.Event("CURSOR_CHANGED"); assert(not K.holding, "money can not"); W.held = { "macro", 1 }; W.Event("ACTIONBAR_SHOWGRID"); assert(K.holding, "grid"); W.Fight(true); assert(not K.holding, "fight"); assert(W.blocked == 0, "blocked"); W.Event("CURSOR_CHANGED"); assert(not K.holding); W.Fight(false); W.Wait(0.1); assert(K.holding, "again"); A:Set("on", false); W.Wait(0.2); assert(not K.holding, "off"); W.held = nil

--# the pictures of the stance bar and the pet bar show what is really on them
W.forms = { { 132349, true, true, 2457 }, { 132341, false, true, 71 } }; A:ToggleWindow(); W.Wait(0.3); local page = A.window.body.collectivePage
local function shown() local n, pics = 0, {}; local function walk(f) for _, k in ipairs({ f:GetChildren() }) do if k.icon and k.up and k:IsVisible() then n = n + 1; pics[n] = k.icon:GetTexture() end walk(k) end end walk(A.window); return n, pics end
for i, t in ipairs(page.tabs) do page:Open(i); W.Wait(0.1); if A.window:IsShown() then A.db.now = 11; A:Changed("now"); W.Wait(0.3); local n, p = shown(); if n > 0 and n ~= 1 then assert(n == 2 and p[1] == 132349, "stances " .. n .. " " .. tostring(p[1])); A.db.now = 12; A:Changed("now"); W.Wait(0.3); assert(shown() == 0, "no pet, no pet bar"); A.db.now = 1; A:Changed("now"); W.Wait(0.2); break end end end
A:ToggleWindow()
--# the picture of the stance bar for a class without stances: no error, and the next bar shows again
W.forms = { { 132349, true, true, 2457 }, { 132341, false, true, 71 } }; A:ToggleWindow(); W.Wait(0.3); local page = A.window.body.collectivePage
local function shown() local n, pics = 0, {}; local function walk(f) for _, k in ipairs({ f:GetChildren() }) do if k.icon and k.up and k:IsVisible() then n = n + 1; pics[n] = k.icon:GetTexture() end walk(k) end end walk(A.window); return n, pics end
GetNumShapeshiftForms = function() return 0 end
local seen; for i in ipairs(page.tabs) do page:Open(i); W.Wait(0.1); A.db.now = 1; A:Changed("now"); W.Wait(0.2); if shown() > 1 then seen = true; A.db.now = 11; A:Changed("now"); W.Wait(0.2); assert(shown() == 0, "none"); A.db.now = 1; A:Changed("now"); W.Wait(0.2); assert(shown() > 1, "back"); break end end assert(seen); assert(#W.errors == 0)
