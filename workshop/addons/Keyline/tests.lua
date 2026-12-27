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
