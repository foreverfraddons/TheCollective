--# a party: names, hidden health, dead, far, summoned, aggro, a join during a fight
W.group = 3; W.units.party1 = { name = "Borin", class = "WARRIOR", role = "TANK" }; W.units.party2 = { name = "Tamsin", class = "MAGE", dead = true }
--START
local h = A.head(); assert(h:IsShown())
local by = {}; for _, b in ipairs(A.F.all) do if b.unit and b:IsVisible() then by[b.unit] = b end end
assert(by.party1.name:GetText() == "Borin" and by.party2.state:GetText() == "Dead" and by.player, "names"); W.Fight(true)
W.Event("UNIT_HEALTH", "party1"); W.threat = {}; UnitThreatSituation = function() return 3 end; W.Event("UNIT_THREAT_SITUATION_UPDATE", "party1"); assert(by.party1.red:IsShown())
UnitInRange = function() return W.Hide(false), W.Hide(true) end; W.Event("UNIT_IN_RANGE_UPDATE", "party1"); assert(by.party1:GetAlpha() < 0.5)
C_IncomingSummon.IncomingSummonStatus = function() return 1 end; W.Event("INCOMING_SUMMON_CHANGED", "party1"); assert(by.party1.state:GetText() == "Summoned")
W.units.party3 = { name = "Oswin", class = "HUNTER" }; W.group = 4; W.Refill(); W.Event("GROUP_ROSTER_UPDATE"); W.Wait(0.2)
local ok; for _, b in ipairs(A.F.all) do if b.unit == "party3" and b.name:GetText() == "Oswin" then ok = true end end assert(ok, "a join in a fight shows"); W.Fight(false)
--# every size has its own layout and switches by itself, not during a fight
W.group = 25; W.raid = true; for i = 1, 40 do W.units["raid" .. i] = { name = "R" .. i, class = "ROGUE" } end
--START
assert(A.Which() == "r40"); local h = A.head(); assert(h:GetAttribute("w") == 64); W.Fight(true); W.group = 9; W.Event("GROUP_ROSTER_UPDATE"); W.Wait(0.2); assert(h:GetAttribute("w") == 64); W.Fight(false); W.Wait(0.2); assert(h:GetAttribute("w") == 150)
--# clicks: plain target direct, the rest through helpers, spells by name
W.group = 2; W.units.party1 = { name = "Borin", class = "WARRIOR" }
--START
local b; for _, x in ipairs(A.F.all) do if x.unit == "party1" and x:IsVisible() then b = x end end
assert(b:GetAttribute("type1") == "target" and b:GetAttribute("type2") == "macro" and b:GetAttribute("macrotext2"):find("^/click EverybodyInHelper"))
A.db.clicks[4] = "spell"; A.db.spells[4] = "Healing Wave"; A:Changed("clicks"); W.Wait(0.2); assert(b:GetAttribute("shift-type1") == "spell" and b:GetAttribute("shift-spell1") == "Healing Wave")
--# ready check bar, pretend groups at all sizes, five favourites
W.group = 2; W.units.party1 = { name = "Borin", class = "WARRIOR" }; W.ready = { player = "ready", party1 = "notready" }
--START
W.Event("READY_CHECK", "Borin", 30); local _, fav, _, bar, fakes = A.head(); assert(bar:IsShown() and bar.n:GetText():find("1 ready") and bar.n:GetText():find("1 no")); W.Event("READY_CHECK_FINISHED"); W.Wait(4.5); assert(not bar:IsShown())
for _, k in ipairs({ "party", "r10", "r20", "r40" }) do A.SetPretend(k); W.Wait(0.2) end; assert(#fakes == 40 and fakes[40]:IsShown()); A.SetPretend("r40"); W.Wait(0.2); assert(not fakes[1]:IsShown())
A.db.fav = { "Borin" }; A:Set("favOn", true); W.Wait(0.2); assert(fav:IsShown() and fav:GetAttribute("nameList") == "Borin")
--# the game's own role icons, white, and none for somebody without a role
--START
local t = UIParent:CreateTexture(); for r, n in pairs({ TANK = "Tank", HEALER = "Healer", DAMAGER = "DPS" }) do assert(A.F.Role(t, r) and t._atlas == "UI-LFG-RoleIcon-" .. n .. "-Micro-GroupFinder", tostring(t._atlas)) end assert(t._color[1] == 1 and not A.F.Role(t, "NONE"))
--# the look Solid: level and name, no percent, matte bars, the game's crown; another look takes it all off again
W.group = 3; W.units.party1 = { name = "Borin", class = "WARRIOR", role = "TANK", level = 44 }; W.units.party2 = { name = "\208\162\208\176\208\188", class = "MAGE", level = 12 }
--START
local by = {}; local function find() for _, b in ipairs(A.F.all) do if b.unit and b:IsVisible() then by[b.unit] = b end end end
A:UseLook("solid"); W.Wait(0.3); find(); local b = by.party1; assert(b.name:GetText() == "44 Borin" and b.pct:GetText() == "" and tostring(b.hp:GetStatusBarTexture():GetTexture()):find("matte")); assert(b.name:GetFont():find("Bold"))
assert(tostring(b.lead:GetTexture()):find("LeaderIcon")); A:Set("s.party.pct", true); W.Wait(0.3); assert(b.pct:GetText():find("%%"))
W.Fight(true); UnitName = function() return W.Hide("Borin"), W.Hide("") end; W.Event("UNIT_NAME_UPDATE", "party1"); W.Event("UNIT_HEALTH", "party1"); W.Wait(0.2); W.Fight(false); assert(W.blocked == 0)
for _, k in ipairs({ "r10", "r20", "r40", "party" }) do A.SetPretend(k); W.Wait(0.2) end A.SetPretend("party")
A:UseLook("bars"); W.Wait(0.3); assert(not tostring(b.hp:GetStatusBarTexture():GetTexture()):find("matte") and b.name:GetFont() == STANDARD_TEXT_FONT and tostring(b.lead:GetTexture()):find("star") and not b.solid and b.name:GetText() == "Borin", tostring(b.name:GetText()))
A.E.Put("party", "hp", "tex", "glass"); A:UseLook("solid"); W.Wait(0.3); assert(tostring(b.hp:GetStatusBarTexture():GetTexture()):find("glass"), "your own texture stays")
A:UseLook("bars"); A:KeepLayout("Old"); local l = A.sv.layouts.Old; for k in pairs(l) do if k:find("%.pct$") or k:find("%.lvl$") then l[k] = nil end end A:UseLook("solid"); A:UseLook("Old"); W.Wait(0.2); assert(A.db.s.party.pct == true and A.db.s.party.lvl == false, "a layout from before")
