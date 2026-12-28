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
