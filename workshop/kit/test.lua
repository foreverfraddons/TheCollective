--# starts, opens its window, every page builds
A:ToggleWindow(); W.Wait(0.2)
local P = A.window.body.collectivePage
A.sv.global.adv = true
for i = 1, #P.tabs do P:Open(i); W.Wait(0.1) end
A.sv.global.adv = nil; P:Open(1)
assert(A.window:IsShown()); A:ToggleWindow(); assert(not A.window:IsShown())
--# off means off: no events, no clocks
A:Set("on", false); W.Wait(0.3)
assert(not A:Live()); assert(A:EventCount() == 0, "events left: " .. A:EventCount()); assert(A:Running() == 0, "clocks left: " .. A:Running())
A:Set("on", true); W.Wait(0.3); assert(A:Live())
--# every look can be used, and a change makes it your own
for _, l in ipairs(A.cfg.looks) do assert(A:UseLook(l.id)); W.Wait(0.1); assert(A.db.look == l.id) end
assert(A:KeepLayout("Mine")); assert(A.db.look == "Mine")
if A.cfg.looks[1] then A:UseLook(A.cfg.looks[1].id); assert(A:UseLook("Mine")) end
assert(A:DropLayout("Mine")); assert(A.db.look == "custom")
--# profiles: new, back, delete
assert(A:UseProfile("Raid", "Default")); assert(A:Profile() == "Raid"); W.Wait(0.1)
assert(A:UseProfile("Default")); assert(A:DropProfile("Raid")); assert(not A:DropProfile("Default"))
--# share code goes round, and broken codes are refused
local code = A:Share()
local ok, name = A:Import(code); assert(ok, name); assert(A:Profile() == name); W.Wait(0.1)
assert(not A:Import(code:sub(1, -4))); assert(not A:Import("hello")); assert(not A:Import("TC1.other.1.AAAA")); assert(not A:Import(""))
--# odd saved values are mended
local d = A.db; d.look = 5; d.pos = "x"; d.on = "yes"
A:UseProfile("Default"); assert(A.db.on == A.cfg.defaults.on); assert(type(A.db.pos) == "table")
--# arrange: move, snap, put back, not in a fight
if #A.pieceOrder == 0 then return end
assert(A:Arrange(true)); W.Wait(0.1)
local k; for _, q in ipairs(A.pieceOrder) do local o = A.pieces[q].o; if not k and not (o.docked and o.docked()) then k = q end end if not k then A:Arrange(false) return end
A:MoveTo(k, 100, 50); local x, y = A.Spot(A.pieces[k].frame); assert(math.abs(x - 100) < 1 and math.abs(y - 50) < 1, x .. "," .. y)
local sx = A:Snap(A.pieces[k], 4, 50); assert(sx == 0, "snap " .. tostring(sx))
A:ResetPlace(k); A:PickBox(A.pieces[k])
W.Fight(true); assert(not A.arranging); assert(not A:Arrange(true)); W.Fight(false)
--# a whole fight without a blocked action
W.Fight(true); W.Wait(1.5); A:Changed("x"); W.Wait(0.2); W.Fight(false); W.Wait(0.5); assert(W.blocked == 0)
--# slash commands answer
for _, c in ipairs({ "", "", "off", "on", "debug", "nonsense", "move", "move", "reset" }) do SlashCmdList[A.cfg.slug:upper()](c); W.Wait(0.1) end
--# off: the game sends it nothing any more
A:Set("on", false); W.Wait(0.2)
local left = 0
for e, l in pairs(W.events) do if e ~= "PLAYER_REGEN_ENABLED" and e ~= "PLAYER_REGEN_DISABLED" and e ~= "ADDON_LOADED" and e ~= "PLAYER_LOGIN" and not (A.cfg.quiet and A.cfg.quiet[e]) then for _ in pairs(l) do left = left + 1; rawset(_G, "what", e) end end end
assert(left == 0, "still listens to " .. tostring(rawget(_G, "what")))
--# hostile codes: odd places, ties, colours and numbers do no harm; big numbers survive
local d = A.Copy(A.db); d.ties = { x = true, y = { to = 5 } }; d.pos = { x = "a", y = { 1 }, z = { 1e9, 0 } }; for p in pairs(A.colours) do if not p:find("%.") then d[p] = "x" end end
assert(A:Import(A.Encode(A.cfg.slug, d), "odd")); assert(next(A.db.ties) == nil and next(A.db.pos) == nil); for p in pairs(A.colours) do assert(A:Get(p):match("^%x%x%x%x%x%x$"), p) end A:PlaceAll()
local t = A.Decode("n", A.Encode("n", { a = 1234567, b = 0.123456789, [7654321] = 1 })); assert(t.a == 1234567 and t.b == 0.123456789 and t[7654321] == 1); assert(not A.Decode("n", "TC1.n.1.bm5hbjs"))
