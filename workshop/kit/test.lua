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
--# the editor: every kind draws, a part can be dragged, sized, coloured, hidden and brought back; roundness from square to round
--START
if A.cfg.editor then
  A:ToggleWindow(); W.Wait(0.3); local P = A.E.P; assert(P and A.window.body.collectivePage.now == 1, "opens on the editor")
  for _, k in ipairs(A.cfg.editor.sample or A.cfg.editor.kinds) do
    P.kind = k[1]; P.fitNow = true; P:Read(); W.Wait(0.1); local o = P.obj(); assert(o and #o.parts > 0, k[1] .. ": parts"); local seen = 0; for _, h in ipairs(P.hits) do if h:IsShown() then seen = seen + 1 end end assert(seen > 0, k[1] .. ": nothing to click")
    local box; for _, h in ipairs(P.hits) do if h:IsShown() and not h.p.o.noMove and h.p.o.text then box = h end end
    if box then
      local id, r = box.p.id, box.p.r; local x0, y0 = A.E.Rect(r); W.cursor = { 500, 500 }; IsShiftKeyDown = function() return true end; box:GetScript("OnMouseDown")(box, "LeftButton"); W.cursor = { 500 + 20 * P.zoom, 500 }; W.Wait(0.1); box:GetScript("OnMouseUp")(box); IsShiftKeyDown = function() return false end; W.Wait(0.1)
      local z = o.edK or 1; assert(math.abs(A.E.Get(k[1], id, "x") - 20 / z) <= 1, k[1] .. "/" .. id .. " x " .. tostring(A.E.Get(k[1], id, "x"))); local x1 = A.E.Rect(r); assert(math.abs(x1 - x0 - 20 * P.zoom) <= P.zoom * 1.5, k[1] .. "/" .. id .. " moved " .. (x1 - x0)); P:Draw(); P:Draw(); local x2 = A.E.Rect(r); assert(math.abs(x2 - x1) < 0.5, "stands still when drawn again")
      local _, f0 = r:GetFont(); A.E.Put(k[1], id, "s", 2); A.E.Put(k[1], id, "col", "ff0000"); P:Draw(); local _, f1 = r:GetFont(); assert(math.abs(f1 - f0 * 2) < 1.1, "letters twice as big " .. f0 .. " " .. f1); P:Draw(); assert(select(2, r:GetFont()) == f1); r:SetTextColor(0, 1, 0); assert(r._color[1] == 1, "keeps its colour")
      A.E.Put(k[1], id, "hide", true); P:Draw(); assert(r:GetAlpha() == 0); r:SetAlpha(1); assert(r:GetAlpha() == 0, "stays hidden"); A.db.ed = {}; P:Draw(); local x3 = A.E.Rect(r); assert(r:GetAlpha() == 1 and math.abs(x3 - x0) < 0.5 and select(2, r:GetFont()) == f0, k[1] .. "/" .. id .. " back as it came " .. x3 .. " " .. x0)
    end
  end
  A.E.Put(A.cfg.editor.kinds[1][1], P.obj().parts[1].id, "x", 5); local name = A:KeepLayout("mine"); assert(name); A.db.ed = {}; A:UseLook("mine"); assert(next(A.db.ed), "your layout keeps it")
end
if A.cfg.editor then          -- every part and the whole thing: the side fills, each setting there can be read, one step back brings a setting back
  A.window:Show(); local P = A.E.P
  for _, k in ipairs(A.cfg.editor.sample or A.cfg.editor.kinds) do P.kind = k[1]; P.part = A.E.ALL; P:Read(); W.Wait(0.05); assert(#A.E.RowsFor(k[1], A.E.ALL) > 0, k[1] .. ": nothing for the whole"); for _, q in ipairs(P.obj().parts) do P.part = q.id; P:Draw(); assert(P.S.t:GetText() == q.label, q.label); for _, path in ipairs((A.E.PartsOf(k[1]))[q.id] or {}) do local there; for _, o in ipairs(A.E.RowsFor(k[1], q.id)) do if o[2] == path then there = true end end assert(there, k[1] .. "/" .. q.id .. ": no setting " .. path) end end end
end
if A.cfg.editor and A.cfg.editor.grip then          -- the frame itself can be chosen and pulled bigger in the picture; one step back
  local P = A.E.P
  for _, k in ipairs(A.cfg.editor.sample or A.cfg.editor.kinds) do local g = A.cfg.editor.grip(k[1], A.E.ALL); if g then
    P.kind, P.part = k[1], A.E.ALL; P.fitNow = true; P:Read(); W.Wait(0.1); assert(P.ring:IsShown(), k[1] .. ": the frame has a box")
    local at = g.w and 1 or 4; local b = P.pulls[at]; assert(b and b:IsShown(), k[1] .. ": a handle"); local way = g.w or g.h
    local function get() if type(way) == "table" then return way[1]() end return A:Get(way) end
    local v0 = get(); W.cursor = { 500, 500 }; b:GetScript("OnMouseDown")(b); W.cursor = at == 1 and { 512, 500 } or { 500, 488 }; W.Wait(0.1); b:GetScript("OnMouseUp")(b); W.Wait(0.1); assert(get() > v0, k[1] .. ": bigger " .. v0 .. " " .. get())
    P.undoB:Click(); W.Wait(0.1); assert(get() == v0, k[1] .. ": back " .. v0 .. " " .. get())
  end end
end
for _, r in ipairs({ 0, 3, 12 }) do A:Set("round", r); W.Wait(0.2) end
for _, r in ipairs({ 0, 3, 12 }) do A:Set("round", r); W.Wait(0.2) end
--# a box of another addon that knows less than ours does not stop a click in the layout
if #A.pieceOrder == 0 then return end
local b = CreateFrame("Button", nil, UIParent); b.edge = { Key = function() end }; function b:Fit() end
A.hub.movers["other:one"] = { id = "other:one", key = "one", label = "Other", box = b, frame = b, o = {}, addon = A }
assert(A:Arrange(true)); local k = A.pieceOrder[1]; local picked; A.hub.onPick = function(p) picked = p end; A:PickBox(A.pieces[k]); assert(picked == A.pieces[k], "the panel hears of the click"); A.hub.onPick = nil; A:Arrange(false)
--# every bar and every text takes the new options, and gives them back
if not A.cfg.editor then return end
A:ToggleWindow(); W.Wait(0.3); local P, E = A.E.P, A.E
for _, k in ipairs(A.cfg.editor.sample or A.cfg.editor.kinds) do P.kind = k[1]; P.part = E.ALL; P:Read(); W.Wait(0.05)
  for _, p in ipairs(P.obj().parts) do
    P.part = p.id; P:Draw()
    if p.o.bar and not p.r.curve then
      local t = p.r:GetStatusBarTexture(); local was, way = t:GetTexture(), p.r:GetOrientation()
      for key, v in pairs({ rnd = 8, tex = "glass", edge = 3, ec = "ff0000", glow = 0.6, back = 0.2, bc = "00ff00", col = "0000ff", to = p.o.to ~= false and "up" or nil }) do E.Put(k[1], p.id, key, v) end
      P:Draw(); assert(tostring(t:GetTexture()):find("glass"), p.id .. ": texture " .. tostring(t:GetTexture())); local r, g, b = p.r:GetStatusBarColor(); assert(b == 1 and r == 0, p.id .. ": colour"); if p.o.to ~= false then assert(p.r:GetOrientation() == "VERTICAL", p.id .. ": upwards") end
      assert(p.r.shine and p.r.shine:IsShown()); for _, r2 in ipairs({ 0, 3 }) do E.Put(k[1], p.id, "rnd", r2); P:Draw() end
      A.db.ed = {}; P:Draw(); assert(t:GetTexture() == was, p.id .. ": the texture comes back " .. tostring(was) .. " " .. tostring(t:GetTexture())); assert(p.r:GetOrientation() == way, p.id .. ": and the way"); assert(not p.r.shine:IsShown())
    elseif p.o.text then
      local f0 = p.r:GetFont(); for key, v in pairs({ face = "narrow", shade = true, side = "RIGHT", col = "00ff00", cut = 3 }) do E.Put(k[1], p.id, key, v) end
      for _, s in ipairs(p.o.say or {}) do E.Put(k[1], p.id, "say", s[1]); P:Draw() end P:Draw(); assert(p.r:GetFont():find("ARIALN"), p.id .. ": letters"); A.db.ed = {}; P:Draw(); assert(p.r:GetFont() == f0, p.id .. ": and back")
    end
    for _, r in ipairs(P.S.lines.now) do if r.b then P.S.lines.opened[r] = true end end P.S.placeOpen = true; P:Side(); P.S.lines.opened = {}; P.S.placeOpen = nil; P:Side()
  end
end
A.db.ed = {}; A:ToggleWindow()
--# odd values for the new options are thrown out
local d = A.Copy(A.db); d.ed = { x = { y = { rnd = 99, tex = 5, face = "../x", edge = "a", ec = {}, glow = -3, back = 9, bc = "class", to = "sideways", side = "x", say = 7, cut = 400, shade = "yes", col = "class" }, z = { tex = "sm:My Bar", face = "sm:A|B" } } }
A.Tidy(d); local v = d.ed.x.y; assert(v.rnd == 8 and v.tex == nil and v.face == nil and v.edge == nil and v.ec == nil and v.glow == 0 and v.back == 1 and v.bc == nil and v.to == nil and v.side == nil and v.say == nil and v.cut == 24 and v.shade == nil and v.col == "class"); assert(d.ed.x.z.tex == "sm:My Bar" and d.ed.x.z.face == nil)
