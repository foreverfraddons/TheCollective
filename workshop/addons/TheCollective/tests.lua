--# every addon has a page in the one window, none keeps its own minimap button; every page opens
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
local S = A.S; for _, id in ipairs({ "home", "layouts", "look", "moments", "profiles", "map", "flight" }) do S.Open(id); W.Wait(0.1) end
local n = 0; for slug, a in pairs(A.hub.addons) do if a ~= A then n = n + 1; assert(S.ABOUT[slug], slug); S.Open(slug); W.Wait(0.1); local w, f = S.view(); assert(f[slug]:IsShown() and f[slug].collectivePage); assert(not a.mini or not a.mini:IsShown(), slug) end end assert(n == 17, n)
A:ToggleWindow(); assert(not S.view():IsShown())
--# layouts put every piece where they say, go back brings everything back, own layouts
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
local S, h = A.S, A.hub; local before = h.addons.eyecontact.db.style; h.addons.eyecontact:MoveTo("player", 11, 22)
for _, l in ipairs(S.LAYOUTS) do assert(S.UseLayout(l.id)); W.Wait(0.2); for slug, o in pairs(l.set) do if slug ~= "runningonempty" then local a = assert(h.addons[slug], slug); assert(a:Look(o[1]), slug .. o[1]); for k, at in pairs(o[2] or {}) do assert(a.pieces[k], slug .. " " .. k); assert(a.db.pos[k][1] == at[1], slug .. k) end for p, v in pairs(o.v or {}) do assert(a:Get(p) == v, slug .. p) end end end end
assert(#S.Copies() == 5); h.addons.eyecontact:Set("low", 45); assert(S.Back(5) and #S.Copies() == 5 and h.addons.eyecontact.db.low == 45); W.Wait(0.2); assert(h.addons.eyecontact.db.pos.player[1] == 11 and h.addons.eyecontact.db.style == before)
assert(S.KeepLayout("Mine")); S.UseLayout("quiet" and "close"); W.Wait(0.1); assert(h.addons.eyecontact.db.style == "arcs"); assert(S.UseLayout("Mine")); W.Wait(0.1); assert(h.addons.eyecontact.db.style == before and h.addons.eyecontact.db.pos.player[1] == 11); W.Fight(true); assert(S.UseLayout("side") == false); W.Fight(false)
--# colours reach every addon
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
A:Set("colour", "slate"); A.S.Paint(); assert(A.hub.addons.keyline.UI.c.accent == "8fb8dc"); A:Set("ownAccent", true); A:Set("accent", "112233"); W.Wait(0.1); assert(A.hub.addons.tidbits.UI.c.accent == "112233"); A:Set("colour", "copper"); A:Set("ownAccent", false); A.S.Paint(); assert(A.hub.addons.tidbits.UI.c.accent == "e0a87f")
--# moving everything: one bar, one step back per drag, ends with a fight
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
local S, h = A.S, A.hub; assert(S.Edit(true)); W.Wait(0.2); local e = h.addons.eyecontact; assert(e.arranging and h.addons.keyline.arranging and not (e.arrangeBar and e.arrangeBar:IsShown())); local x = e.pieces.player.nowx; e:MoveTo("player", 100, 0); e:MoveTo("player", 120, 0); W.Wait(1); e:MoveTo("player", 300, 0)
h.onPick(e.pieces.player); e:PickBox(e.pieces.player); assert(h.picked == e.pieces.player); W.Fight(true); assert(not S.editing and not e.arranging and h.endArrange == nil)
--# one profile and one code for all, only the chosen parts, bad codes refused
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
local S, h = A.S, A.hub; h.addons.tidbits:Set("clock24", false); h.addons.eyecontact:Set("low", 50); local code = S.Code(); assert(S.Profile("Raid")); assert(h.addons.keyline:Profile() == "Raid" and h.addons.eyecontact.db.low == 50); h.addons.tidbits:Set("clock24", true); h.addons.eyecontact:Set("low", 10)
local t = assert(S.ReadCode(code)); local ok, n = S.TakeCode(t, { tidbits = false }, "Theirs"); assert(ok and n == "Theirs" and h.addons.eyecontact.db.low == 50 and h.addons.tidbits.db.clock24 == true); assert(not S.ReadCode(code:sub(1, -9)) and not S.ReadCode("print(1)")); S.Profile("Default"); assert(h.addons.tidbits.db.clock24 == false); assert(S.DropProfile("Theirs") and not h.addons.keyline.sv.profiles.Theirs)
--# moments: the profile comes and goes, never in a fight, only when used
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
local S, h = A.S, A.hub; S.Profile("Town"); S.Profile("Default"); A.sv.global.moments.town = "Town"; W.resting = true; W.Event("PLAYER_UPDATE_RESTING"); W.Wait(1); assert(A:Profile() == "Default"); A.sv.global.momentsOn = true; S.Moment(); W.Wait(1); assert(A:Profile() == "Town" and h.addons.keyline:Profile() == "Town", A:Profile()); W.resting = false; W.Fight(true); W.Event("PLAYER_UPDATE_RESTING"); W.Wait(1); assert(h.addons.keyline:Profile() == "Town"); W.Fight(false); W.Wait(1); assert(h.addons.keyline:Profile() == "Default" and A:Profile() == "Default")
--# flights: counted, learned after one, rests on request; the minimap takes and gives back
--START
W.taxi[1][3], W.taxi[2][3] = 0, 1; TakeTaxiNode(2); W.flying = true; W.Wait(1); local bar, now = A.Flight.view(); assert(bar:IsShown() and now.secs == nil); W.Wait(60); W.flying = false; W.Wait(1); assert(not bar:IsShown()); local k = "Menethil Harbor, Wetlands>Ironforge, Dun Morogh"; assert(math.abs(A.sv.global.flights[k] - 61) <= 1, tostring(A.sv.global.flights[k])); TakeTaxiNode(2); W.flying = true; W.Wait(1); assert(bar.n:GetText() == "1:00" or bar.n:GetText() == "59", bar.n:GetText()); W.flying = false; W.Wait(1); local _, x = A.Flight.view(); assert(x == nil)
local e, z, i, on = A.Map.view(); assert(on and GetMinimapShape() == "SQUARE"); A:Set("map.on", false); W.Wait(0.2); local _, _, _, off = A.Map.view(); assert(off == false and GetMinimapShape() == "ROUND"); assert(A.db.pos.map == nil); A:Set("map.on", true); W.Wait(0.2); A:MoveTo("map", 700, 300); W.Wait(0.1); local x2 = A.Spot(Minimap); assert(math.abs(x2 - 700) <= 90, x2)
--# another addon at the same job: it rests, says so, and can be told to work all the same
--LOAD EyeContact
--START
W.loaded = { EllesmereUIUnitFrames = true }; local e = A.hub.addons.eyecontact; e:Switch(); assert(e.held == "EllesmereUIUnitFrames" and not e:Live()); A.S.Open("eyecontact"); W.Wait(0.1); e:Set("anyway", true); W.Wait(0.1); assert(e:Live())
--# the questions come once, streaming is only on when asked for
--LOAD StageName
--START
A.sv.global.done = nil; A.S.Setup(true); local _, _, ask = A.S.view(); assert(ask:IsShown()); ask.next:Click(); ask.next:Click(); W.Wait(0.1); A:Set("stream", true); assert(A.hub.addons.stagename.db.live == true); A:Set("stream", false); assert(A.hub.addons.stagename.db.live == false); ask.next:Click(); assert(not ask:IsShown() and A.sv.global.done)
--# after the review: a moment that ends before the fight does, choosing during one, the map comes back
--LOAD Keyline
--START
local S, h = A.S, A.hub; local k = h.addons.keyline; S.Profile("Town"); S.Profile("Default"); A.sv.global.moments.town = "Town"; A.sv.global.momentsOn = true; W.Fight(true); W.resting = true; W.Event("PLAYER_UPDATE_RESTING"); W.Wait(1); W.resting = false; W.Event("PLAYER_UPDATE_RESTING"); W.Wait(1); W.Fight(false); W.Wait(1); assert(A:Profile() == "Default" and k:Profile() == "Default" and not A.sv.global.base[A.char])
W.resting = true; W.Event("PLAYER_UPDATE_RESTING"); W.Wait(1); assert(A:Profile() == "Town"); assert(S.Choose("New")); W.Wait(1); assert(A:Profile() == "Town"); W.resting = false; W.Event("PLAYER_UPDATE_RESTING"); W.Wait(1); assert(A:Profile() == "New" and k:Profile() == "New")
local x0 = A.Spot(Minimap); A:MoveTo("map", 100, 100); W.Wait(0.1); assert(math.abs(A.Spot(Minimap) - 100) < 1); A:ResetPlace("map"); W.Wait(0.1); assert(math.abs(A.Spot(Minimap) - x0) < 1, A.Spot(Minimap)); A:MoveTo("map", 100, 100); A:Set("map.on", false); W.Wait(0.2); assert(math.abs(A.Spot(Minimap) - x0) < 1)
--# /tc back goes further back each time
--LOAD EyeContact
--START
local S = A.S; local e = A.hub.addons.eyecontact; e:MoveTo("player", 1, 1); S.UseLayout("side"); W.Wait(0.1); S.UseLayout("close"); W.Wait(0.1); assert(S.Back() and e.db.style == "side"); W.Wait(0.1); assert(S.Back() and e.db.pos.player[1] == 1); assert(not S.Back())
--# Cat Toy joins in: profiles, codes, copies, own layouts, switch; its own file keeps only what is in use
--LOAD CatToy
--LOAD Keyline
--START
local S, T = A.S, CatToy; local c = A.hub.addons.cattoy; assert(c and c:Live()); T.Set("size", 80); assert(S.Profile("Raid") and T.db.size == 80); T.Set("size", 40); T.Set("look", "yarn"); S.Profile("Default"); assert(T.db.size == 80 and T.db.look == "plain"); S.Profile("Raid"); assert(T.db.size == 40 and T.db.look == "yarn")
local code = S.Code(); T.Set("size", 60); local ok, n = S.TakeCode(assert(S.ReadCode(code)), nil, "Got"); assert(ok and T.db.size == 40 and c:Profile() == n); assert(S.KeepLayout("Mine")); T.Set("size", 90); T.Set("mini", false); assert(S.UseLayout("Mine") and T.db.size == 40 and T.db.mini == false); assert(S.Back() and T.db.size == 90)
S.Open("cattoy"); W.Wait(0.1); c:Set("on", false); assert(not T.db.on and not c:Live()); assert(T.db.pos == nil); assert(S.DropProfile("Raid")); c:UseLook("feather"); assert(T.db.look == "feather")
local bad = A.Copy(c.db); bad.size = "x"; bad.look = "nope"; assert(c:Import(A.Encode("cattoy", bad), "Odd") and type(T.db.size) == "number" and T.db.look == "plain")
--# Cat Toy: another character on Default gets Default back, a layout never changes what it does, words find it, its shelf icon opens it
--LOAD CatToy
--START
local S, T = A.S, CatToy; local c, g = A.hub.addons.cattoy, A.sv.global
T.Set("size", 80); assert(S.Profile("Raid")); T.Set("size", 40); c:Set("on", false); c.Keep()
A.hub.addons.cattoy = nil; g.cattoy.last = "Somebody - Else"; g.cattoy.chars[A.char] = nil; g.cattoy.profiles.Default.fightColor = nil; T.db.fightColor = not T.DEF.fightColor
c = S.CatToy(); assert(c:Profile() == "Default" and T.db.size == 80 and T.db.on == true and T.db.fightColor == T.DEF.fightColor, "Default is back"); c.Keep(); assert(g.cattoy.profiles.Default.size == 80)
T.Set("calm", false); assert(S.KeepLayout("M")); T.Set("calm", true); T.Set("cast", false); T.Set("size", 100); assert(S.UseLayout("M") and T.db.size == 80 and T.db.calm == true and T.db.cast == false)
c:ToggleWindow(); W.Wait(0.1)
--# the picture of a layout: every layout has its own, all parts are named, damaged own ones still draw, texts are never left empty
--LOAD EyeContact
--LOAD EverybodyIn
--START
local S = A.S; local seen = {}
for _, l in ipairs(S.LAYOUTS) do local words, key = {}, ""; for _, e in ipairs(S.Plan(l.id)) do if e[1] == "text" then words[e[4]] = true end key = key .. e[1] .. e[2] .. "," .. e[3] .. ";" end
  for _, w in ipairs({ "You", "Your target", "Your group", "Cooldowns", "Action bars", "Map", "Shortcuts" }) do assert(words[w], l.id .. " " .. w) end assert(not seen[key] and l.short and l.about); seen[key] = true end
A.sv.global.layouts.Bad = { eyecontact = 5, everybodyin = { look = {}, pos = "x" }, keyline = { pos = { bar1 = { "a" } } } }; assert(#S.Plan("Bad") > 40); assert(#S.Plan("nothing there") > 40)
S.Setup(true); W.Wait(0.2); local _, _, ask = S.view(); assert(ask:IsShown())
local empty = 0; local function walk(f) for _, t in ipairs({ f:GetRegions() }) do if t:GetObjectType() == "FontString" and t:GetText() == "Side by side" then empty = empty + 1 end end for _, c in ipairs({ f:GetChildren() }) do walk(c) end end walk(ask); assert(empty >= 2)
S.Open("layouts"); W.Wait(0.2)
--# the button in the game menu: above AddOns, the rest moves down once per layout, opens the window, can be switched off
W.window("GameMenuFrame"); W.maybe.ADDONS = 1; ADDONS = "AddOns"; HideUIPanel = function(f) f:Hide() end
local f, list = GameMenuFrame, {}
f.buttonPool = { EnumerateActive = function() return pairs(list) end }
for i, n in ipairs({ "Options", "Shop", "AddOns", "Edit Mode", "Log Out" }) do local b = CreateFrame("Button", nil, f); b:SetSize(200, 36); b.t = n; function b:GetText() return b.t end b.layoutIndex = i; if i == 3 or i == 5 then b.topPadding = 20 end b.i = i; list[b] = true end
function f:Layout() for b in pairs(list) do b:ClearAllPoints(); b:SetPoint("TOPLEFT", f, "TOPLEFT", 28, -48 - (b.i - 1) * 36 - (b.i >= 3 and 20 or 0) - (b.i >= 5 and 20 or 0)) end f:SetSize(256, 300) end
--START
local f = GameMenuFrame; f:Show(); f:Layout(); f:Layout(); local m = TheCollectiveMenuButton; assert(m:IsShown()); local function y(b) local _, _, _, _, v = b:GetPoint(1) return v end
local by = {}; for b in f.buttonPool.EnumerateActive() do by[b:GetText()] = y(b) end
assert(y(m) == -140 and by.AddOns == -176 and by["Edit Mode"] == -212 and by["Log Out"] == -268 and by.Shop == -84 and f:GetHeight() == 336, table.concat({ y(m), by.AddOns, by["Edit Mode"], by["Log Out"], by.Shop, f:GetHeight() }, " "))
m:Click(); assert(not f:IsShown(), "menu closed"); assert((A.S.view()):IsShown(), "window"); A:Set("menu", false); f:Show(); f:Layout(); assert(not m:IsShown() and f:GetHeight() == 300, "off " .. f:GetHeight())
for b in f.buttonPool.EnumerateActive() do if b.t == "AddOns" then b.t = "Other" end end A:Set("menu", true); f:Layout(); assert(m:IsShown(), "back"); assert(y(m) == -140, tostring(y(m)))
--# the minimap: six looks, the drawer fills from Junk Drawer, opens and shuts in steps, nothing leaves the screen
Minimap:SetSize(198, 198); W.J = W.junk(12)
--START
local M, J = A.Map, W.J; W.Wait(1.5); assert(not J.adds); W.Wait(7); local C = MinimapCluster
assert(#J.db.global.box.keys == 12 and not J.MinimapButton:IsShown()); assert(C.DielFrame:GetAlpha() == 0 and C.MinimapContainer.PlayerCoords:GetAlpha() == 0 and C.Tracking:GetAlpha() == 0 and not C.Tracking.Button:IsMouseEnabled())
local function on(f, l) local x, y, w, h = A.Spot(f); assert(x and math.abs(x) + w / 2 <= UIParent:GetWidth() / 2 + 1 and math.abs(y) + h / 2 <= UIParent:GetHeight() / 2 + 1, l) end
for _, s in ipairs(M.STYLES) do for _, pos in ipairs({ { 860, 440 }, { -860, -400 }, { 0, 0 } }) do
  A:MoveTo("map", pos[1], pos[2]); A:Set("map.style", s[1]); W.Wait(0.3); local v = select(5, M.view()); assert(not v.D:IsShown(), s[1] .. " shown before " .. v.p)
  M.Open(true); W.Wait(0.05); v = select(5, M.view()); assert(v.p > 0 and v.p < 1, s[1] .. " moving " .. v.p .. " " .. pos[1]); assert(v.D:IsShown()); if s[1] == "bare" then M.Open(true, true) else W.Wait(1) end v = select(5, M.view()); assert(v.p == 1, s[1])
  local n, seen = 0, {}; for i, b in ipairs(v.tiles) do if b:IsShown() and b.it then n = n + 1; on(b, s[1] .. " " .. pos[1] .. " " .. i); assert(b:GetAlpha() == 1); local x, y = A.Spot(b); local k = math.floor(x + 0.5) .. ":" .. math.floor(y + 0.5); assert(not seen[k], s[1]); seen[k] = true end end
  assert(n == (s[1] == "five" and 7 or 12), s[1] .. n); if s[1] == "round" then assert(GetMinimapShape() == "ROUND"); for _, b in ipairs(v.tiles) do if b.it then local x, y = A.Spot(b); local mx, my = A.Spot(Minimap); assert(math.sqrt((x - mx) ^ 2 + (y - my) ^ 2) > 99 + 10) end end else assert(GetMinimapShape() == "SQUARE") end
  if s[1] == "bare" then M.Open(false) else v.pull:Click("LeftButton") end W.Wait(0.05); assert(v.D:IsShown()); W.Wait(1); assert(not v.D:IsShown() and v.D:GetScript("OnUpdate") == nil, s[1])
end end
A:Set("map.style", "five"); W.Wait(0.2); local v = select(5, M.view()); v.quick[2]:Click("LeftButton"); assert(J.clicks[1] == "Questicus:LeftButton"); M.Open(true, true); v.tiles[3]:Click("RightButton"); assert(J.clicks[2] == "Welcome Mat:RightButton"); M.Open(false, true)
-- taken out of Junk Drawer = gone here, and not put back; a group is opened up
table.remove(J.db.global.box.keys, 12); J.groups = { g1 = { keys = { "plug:ldb:Psst!", "plug:ldb:Nudge" } } }; J.db.global.box.keys = { "group:g1", "plug:ldb:Tally" }; M.Collect(); assert(#v.items == 3 and v.items[2].label == "Nudge" and v.items[3].label == "Tally", #v.items)
W.mail = true; W.Event("UPDATE_PENDING_MAIL"); assert(v.mail:IsShown()); W.mail = false; W.Event("UPDATE_PENDING_MAIL"); assert(not v.mail:IsShown()); v.find:Click(); assert(A.UI.MenuOpen()); A.UI.CloseMenu()
A:Set("map.on", false); W.Wait(0.2); assert(C.DielFrame:GetAlpha() == 1 and C.Tracking.Button:IsMouseEnabled() and J.MinimapButton:IsShown())
--# the minimap: in the corner it goes to the corner and back, forty buttons still fit, no Junk Drawer, no movement when switched off
Minimap:SetSize(198, 198); W.J = W.junk(40)
--START
local M = A.Map; W.Wait(8); local x0, y0 = A.Spot(Minimap); A:Set("map.style", "corner"); W.Wait(0.2); local x, y, w, h = A.Spot(Minimap); assert(math.abs(x + w / 2 - UIParent:GetWidth() / 2) < 1 and math.abs(y + h / 2 - UIParent:GetHeight() / 2) < 1, x .. " " .. y); A:PlaceAll(); W.Wait(0.1); local x3 = A.Spot(Minimap); assert(math.abs(x3 - x) < 0.5, x3); A:Set("map.style", "round"); W.Wait(0.2); local x1, y1 = A.Spot(Minimap); assert(math.abs(x1 - x0) < 1 and math.abs(y1 - y0) < 1)
A:Set("map.anim", false); W.Wait(0.1); M.Open(true); local v = select(5, M.view()); assert(v.p == 1); local n = 0; for _, b in ipairs(v.tiles) do if b:IsShown() and b.it then n = n + 1; local X, Y, W2 = A.Spot(b); assert(math.abs(X) + W2 / 2 <= UIParent:GetWidth() / 2 + 1) end end assert(n == 40, n); M.Open(false)
CCButtonBox = nil; for _, s in ipairs(M.STYLES) do A:Set("map.style", s[1]); W.Wait(0.2); M.Open(true); v = select(5, M.view()); assert(#v.items == 0); M.Open(false) end
A:Set("map.style", "nonsense"); W.Wait(0.1); assert(A.db.map.style == "five")
A:Set("map.anim", true); A:Set("map.style", "bare"); W.Wait(0.2); Minimap._over = true; W.Wait(1); assert(M.IsOpen()); v.pull:Click("LeftButton"); W.Wait(1); assert(not M.IsOpen()); Minimap._over = nil; W.Wait(0.3); Minimap._over = true; W.Wait(1); assert(M.IsOpen()); Minimap._over = nil; W.Wait(2); assert(not M.IsOpen() and not v.D:IsShown())
A:Set("map.style", "framed"); W.Wait(0.2); M.Open(true, true); assert(v.D:GetHeight() >= 40); A.db.map.shape = "round"; A.db.map.style = "five"; A.OnRefresh(); assert(A.db.map.style == "round" and A.db.map.shape == nil)
--# the minimap: without Junk Drawer the drawer gathers the buttons itself, and gives them back; roundness
Minimap:SetSize(198, 198); C_AddOns.GetAddOnMetadata = function(n, k) return k == "Title" and n == "AltOrders" and "|cffff0000Alt|r Orders" or nil end
W.hit = {}
local function mk(n, tex, border) local b = CreateFrame("Button", n, Minimap); b:SetSize(31, 31); b:SetPoint("CENTER", 80, 0); if tex then local t = b:CreateTexture(); t:SetTexture(tex) end if border then local t = b:CreateTexture(); t:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder") end b:SetScript("OnClick", function(self, m) W.hit[#W.hit + 1] = n .. ":" .. m .. ":" .. tostring(self == b) end) return b end
W.B = { mk("AltOrdersMinimapButton", "a.tga", true), mk("LibDBIcon10_Bug", "b.tga", true), mk("CC_PlatesMinimapButton", "c.tga", true), mk("PsstMessenger_MinimapButton", "d.tga", true), mk("QuestieFrame12", "pin", false), mk("QuestieFrame13", "pin", false), mk("MiniMapThing", "x", true), mk("OddOne", "o.tga", true) }
local h = mk("HiddenMinimapButton", "h.tga", true); h:Hide(); W.B.hidden = h
--START
local M, B = A.Map, W.B; W.Wait(8); local function names() M.Collect(); local o = {}; for i, it in ipairs(select(5, M.view()).items) do o[i] = it.label end return table.concat(o, ",") end
assert(names() == "Alt Orders,Bug,OddOne,Psst!,Toque", names()); for _, i in ipairs({ 1, 2, 3, 4, 8 }) do assert(not B[i]:IsShown(), i) end for _, i in ipairs({ 5, 6, 7 }) do assert(B[i]:IsShown(), i) end
A:Set("map.style", "framed"); W.Wait(0.2); M.Open(true, true); local v = select(5, M.view()); assert(v.tiles[1].pic:GetTexture() == "a.tga", tostring(v.tiles[1].pic:GetTexture())); v.tiles[4]:Click("RightButton"); assert(W.hit[1] == "PsstMessenger_MinimapButton:RightButton:true", W.hit[1])
B[1]:Show(); assert(not B[1]:IsShown(), "back"); B[1]:Hide(); assert(names() == "Bug,OddOne,Psst!,Toque", names()); B[1]:SetShown(true); assert(names() == "Alt Orders,Bug,OddOne,Psst!,Toque" and not B[1]:IsShown(), names()); B.hidden:Show(); assert(names():find("Hidden"), names()); assert(not B.hidden:IsShown(), "hidden shows")
-- with Junk Drawer on: its order first, nothing twice
CCButtonBox = nil; local J = W.junk(0); J.all = { { key = "plug:btn:PsstMessenger_MinimapButton", label = "Psst", click = function() end } }; J.db.global.box.keys = { "plug:btn:PsstMessenger_MinimapButton" }; assert(names() == "Psst,Alt Orders,Bug,Hidden,OddOne,Toque", names()); CCButtonBox = nil
for _, r in ipairs({ 0, 1, 5, 10 }) do A:Set("map.r.round", r); A:Set("map.style", "round"); W.Wait(0.2); M.Open(true, true); assert(GetMinimapShape() == (r >= 7 and "ROUND" or "SQUARE"), r .. GetMinimapShape() .. tostring(A.db.map.r.round) .. M.Round() .. A.db.map.style); v = select(5, M.view()); local mx, my = A.Spot(Minimap); for i, b in ipairs(v.tiles) do if b.it then local x, y = A.Spot(b); assert(math.max(math.abs(x - mx), math.abs(y - my)) > (r == 10 and 80 or 99), r .. " " .. i) for q, c in ipairs(v.tiles) do if q > i and c.it then local X, Y = A.Spot(c); assert(math.max(math.abs(X - x), math.abs(Y - y)) >= 22, r .. " touch " .. i) end end end end end
A:Set("map.style", "framed"); A:Set("map.r.framed", 6); W.Wait(0.2); assert(M.Shell() == 6 and M.Turn() == 0 and M.back:IsShown() and GetMinimapShape() == "SQUARE", "the outside is round, not the map"); A.db.map.r.framed = "x"; A.OnRefresh(); assert(M.Round() == 0, "text")
A:Set("map.on", false); W.Wait(0.2); for _, i in ipairs({ 1, 2, 3, 4, 8 }) do assert(B[i]:IsShown(), i) end
--# the minimap: a clicked button is really there for its menu, an icon in a folder with "ring" in its name counts, one addon is one button
Minimap:SetSize(198, 198); W.vis = {}
local function mk(n, tex) local b = CreateFrame("Button", n, Minimap); b:SetSize(31, 31); b:SetPoint("CENTER", 80, 0); local t = b:CreateTexture(nil, "BACKGROUND"); t:SetTexture("Interface\\AddOns\\SpringCleaner\\soft"); t = b:CreateTexture(nil, "ARTWORK"); t:SetTexture(tex); t = b:CreateTexture(nil, "OVERLAY"); t:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); b:SetScript("OnClick", function(self) W.vis[#W.vis + 1] = self:IsVisible() end) return b end
W.B = { mk("SpringMinimapButton", "Interface\\AddOns\\SpringCleaner\\icon"), mk("LibDBIcon10_FooIcon", "f.tga") }; W.obj = {}; W.B[2].dataObject = W.obj
LibStub = function() return { GetDataObjectByName = function(_, n) return n == "Foo" and W.obj or nil end } end
--START
local M, B = A.Map, W.B; W.Wait(8); A:Set("map.style", "framed"); W.Wait(0.2); M.Open(true, true); local v = select(5, M.view()); local i = v.items[1].label:find("Spring") and 1 or 2
assert(v.tiles[i].pic:GetTexture() == "Interface\\AddOns\\SpringCleaner\\icon", tostring(v.tiles[i].pic:GetTexture())); v.tiles[i]:Click("RightButton"); assert(W.vis[1] == true, "seen by the game"); assert(B[1]:IsShown() and B[1]:GetAlpha() == 0); M.Collect(); assert(B[1]:IsShown(), "left alone while its menu may be open"); W.Wait(25); assert(not B[1]:IsShown() and B[1]:GetAlpha() == 1); local p, r, _, x = B[1]:GetPoint(1); assert(p == "CENTER" and x == 80, "where it was")
local J = W.junk(0); J.all = { { key = "plug:ldb:Foo", label = "Foo", owner = "Foo", click = function() end } }; J.db.global.box.keys = { "plug:ldb:Foo" }; M.Collect(); local n = 0; for _, it in ipairs(select(5, M.view()).items) do if it.label:find("Foo") then n = n + 1 end end assert(n == 1, "once " .. n)
--# the list says what each addon does, with its own name and use under the one you click
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
local S, h = A.S, A.hub
for _, g in ipairs(S.GROUPS) do for _, x in ipairs(g[2]) do assert(S.ROLES[type(x) == "string" and x or x[1]], "no role: " .. tostring(type(x) == "string" and x or x[1])) end end
S.Open("badidea"); W.Wait(0.2); local win = S.window; local found; for _, b in ipairs({ win.nav.child:GetChildren() }) do if b.id == "badidea" then found = b end end; assert(found and found.t:GetText() == "Threat meter" and found.s:IsShown() and found.s:GetText():find("Bad Idea") and found:GetHeight() > 35)
--# an addon outside the shared base (Psst!): its drag is one step back too
local hub = A.hub; local n = 0; local ad = { db = { pos = { heads = { 10, 20 } }, ties = {} }, PlaceAll = function() n = n + 1 end, FitBoxes = function() end, Place = function() end }
local holder = CreateFrame("Frame", nil, UIParent); holder:SetSize(50, 50); holder:SetPoint("CENTER"); assert(hub.Moved == nil); local bx = CreateFrame("Frame", nil, holder); bx.Fit = function() end; bx.edge = { Key = function() end }; hub.movers["psst:heads"] = { addon = ad, key = "heads", id = "psst:heads", name = "Heads", holder = holder, f = holder, box = bx, o = {} }
A.S.Edit(true); W.Wait(0.3); assert(type(hub.Moved) == "function"); ad.db.pos.heads = { 90, 90 }; hub.Moved("psst:heads"); W.Wait(1); TheCollectiveLayoutEditor.undo:Click(); W.Wait(0.2); assert(ad.db.pos.heads[1] == 10 and n > 0, "undone")
A.S.Edit(false); assert(hub.Moved == nil); hub.movers["psst:heads"] = nil
--# the Layout Editor: grid, snapping, sizes, undo, reset, closed categories
--LOAD AnySecond
--LOAD BadIdea
--LOAD Baseline
--LOAD BlahBlah
--LOAD BuddySystem
--LOAD CatToy
--LOAD Convene
--LOAD EverybodyIn
--LOAD EyeContact
--LOAD FreshPaint
--LOAD GoodHabits
--LOAD HappyDance
--LOAD Keyline
--LOAD ShelfLife
--LOAD StageName
--LOAD Tally
--LOAD Tidbits
--START
local S, h = A.S, A.hub; assert(S.Edit(true)); W.Wait(5); assert(TheCollectiveLayoutEditor:IsShown() and TheCollectiveLayoutEditor:GetAlpha() == 1 and h.gridSnap == nil)
A.sv.global.layoutGrid.snap = true; S.Edit(false); S.Edit(true); W.Wait(5); assert(h.gridSnap == 32); local e = h.addons.eyecontact; local p = e.pieces.player; local x = e:Snap(p, 5, 5); local _, _, w = e.Spot(p.frame); assert(x == 0 or math.abs((x - w / 2) % 32) < 0.01 or math.abs((x + w / 2) % 32) < 0.01 or math.abs(x % 32) < 0.01, x)
local v, d = e:SizeOf(p); e:SizeTo(p, v + 40); W.Wait(1); assert(e:SizeOf(p) == v + 40); e:MoveTo("player", 11, 12); W.Wait(1); assert(S.ResetPlaces()); W.Wait(0.2); assert(e:SizeOf(p) == d and (e.db.pos.player or {})[1] ~= 11)
TheCollectiveLayoutEditor.undo:Click(); W.Wait(0.2); assert(e:SizeOf(p) == v + 40 and e.db.pos.player[1] == 11, "undone")
TheCollectiveLayoutEditor:Hide(); assert(not S.editing and h.gridSnap == nil, "Escape leaves"); W.Wait(1); A.sv.global.layoutGrid.snap = false
W.Wait(1); S.UseLayout("healer"); W.Wait(0.5); assert(S.Edit(true)); W.Wait(1); local was = A.Copy(e.db.pos); local w0 = e:SizeOf(p); e:MoveTo("power", 5, 5); e:MoveTo("player", 6, 6); W.Wait(1); S.ResetPlaces(); W.Wait(0.2)
for _, k in ipairs({ "power", "health", "player", "target" }) do assert(e.db.pos[k][1] == was[k][1] and e.db.pos[k][2] == was[k][2], "healer: " .. k) end S.UseLayout("face"); W.Wait(0.3); w0 = e:SizeOf(p); e:SizeTo(p, w0 - 60); W.Wait(0.3); S.ResetPlaces(); W.Wait(0.2); assert(e:SizeOf(p) == w0, "face to face keeps its width")
e:MoveTo("player", 100, 50); S.KeepLayout("mine"); e:MoveTo("player", 1, 1); S.ResetPlaces(); assert(e.db.pos.player[1] == 100 and e.db.pos.player[2] == 50, "your own layout"); S.Edit(false)
-- a click opens the panel on every piece, also when the mouse slipped a little, and also from an addon's own button
S.Edit(false); W.Wait(1); assert(h.addons.goodhabits == nil or true); h.addons.keyline:Arrange(true); assert(S.editing, "one editor for all"); W.Wait(3); local side; for _, f in ipairs({ UIParent:GetChildren() }) do if f.ph and f.pb then side = f end end
local n = 0; for id, m in pairs(h.movers) do local b = m.box; if b and b:IsVisible() then n = n + 1; h.addons.keyline:PickBox(nil); W.cursor = { 500, 500 }; b:GetScript("OnMouseDown")(b, "LeftButton"); if n % 2 == 0 then W.cursor = { 506, 500 } end W.Wait(0.1); b:GetScript("OnMouseUp")(b, "LeftButton"); b:GetScript("OnClick")(b, "LeftButton"); assert(side:IsVisible() and h.picked == m, id) end end; assert(n > 8, n); S.Edit(false)
local k = h.addons.keyline; local f = k.SizeOf; k.SizeOf = nil; assert(S.Edit(true)); S.ResetPlaces(); S.Edit(false); k.SizeOf = f

--# the game's experience bar has one switch, here, and it works at once
local f = rawget(_G, "StatusTrackingBarManager"); if not f then f = CreateFrame("Frame", "StatusTrackingBarManager", UIParent) end
A.S.GameXP(); A:Set("hideXP", false); W.Wait(0.2); assert(f:IsVisible(), "seen"); A:Set("hideXP", true); W.Wait(0.2); assert(not f:IsVisible(), "gone"); A:Set("on", false); W.Wait(0.2); assert(f:IsVisible(), "off: the game's own again"); A:Set("on", true)
--# menu buttons and bags: one choice for all of them, each choice does what it says and gives back what was there
--LOAD FreshPaint
--LOAD Keyline
--LOAD ShelfLife
--LOAD Tidbits
W.Micro()
--START
W.Wait(3); local N, h = A.S.N, A.hub.addons; local m, b = MicroMenuContainer, BagsBar; assert(m:IsVisible() and b:IsVisible(), "nothing changed by itself")
local function seen(a, c, why) W.Wait(0.4); assert(m:IsVisible() == a, why .. " buttons"); assert(b:IsVisible() == c, why .. " bags") end
A.S.Open("buttons"); W.Wait(0.2)
assert(N.Choose("menu", "row")); seen(false, true, "row"); assert(h.freshpaint.R.view():IsVisible()); assert(N.Choose("bags", "row")); seen(false, false, "row")
N.Choose("menu", "bar"); seen(false, false, "bar"); assert(not h.freshpaint.R.view():IsShown() and h.tidbits.db.put.menu); local on; for _, x in ipairs(h.tidbits.db.bars) do for _, g in ipairs({ "left", "mid", "right" }) do for _, id in ipairs(x[g]) do if id == "menu" then on = true end end end end assert(on)
N.Choose("menu", "dock"); seen(false, false, "dock"); on = nil; for _, e in ipairs(h.shelflife.db.list) do if e.id == "rest" then on = true end end assert(on and not h.tidbits.db.put.menu)
h.shelflife:Set("on", false); W.Wait(0.5); assert(N.Now("menu") == "game"); seen(true, false, "dock is off"); assert(not N.Choose("bags", "dock")); h.shelflife:Set("on", true); seen(false, false, "dock is back")
N.Choose("menu", "gone"); N.Choose("bags", "game"); seen(false, true, "gone"); N.Choose("bags", "gone"); seen(false, false, "gone")
W.cursor = { 500, 500 }; N.Choose("menu", "edge"); N.Choose("bags", "edge"); W.Wait(1.2); assert(m:IsVisible() and m:GetAlpha() == 0 and b:GetAlpha() == 0); W.Fight(true); W.cursor = { 500, 0 }; W.Wait(0.3); assert(m:GetAlpha() == 1 and b:GetAlpha() == 1); W.cursor = { 500, 500 }; W.Wait(1.2); assert(m:GetAlpha() == 0); W.Fight(false)
A:Set("on", false); W.Wait(0.4); assert(m:IsVisible() and m:GetAlpha() == 1 and b:GetAlpha() == 1); A:Set("on", true); N.Choose("menu", "game"); N.Choose("bags", "game"); seen(true, true, "game"); assert(m:GetAlpha() == 1 and b:GetAlpha() == 1)
--# the round button: everything fans out on the screen, wherever it stands, in a fight too; clicks reach the real buttons
W.Micro()
--START
W.Wait(3); local N = A.S.N; N.Choose("menu", "round"); N.Choose("bags", "round"); W.Wait(0.4); local hold, btn, ring, fan, air = N.view(); assert(hold:IsVisible() and not ring:IsShown() and not MicroMenuContainer:IsVisible() and not BagsBar:IsVisible()); assert(#fan.now == 17, #fan.now)
local sw, sh = UIParent:GetWidth() / 2, UIParent:GetHeight() / 2
for _, at in ipairs({ { 0, 0 }, { sw - 22, -sh + 22 }, { -sw + 22, sh - 22 }, { 0, -sh + 22 }, { sw - 22, 0 } }) do
  A:MoveTo("round", at[1], at[2]); W.Wait(0.3); assert(#fan.now == 17); local cx, cy = A.Spot(hold)
  for i, x in ipairs(fan.now) do local s = x.spot; assert(math.abs(cx + s[1]) <= sw - 17 and math.abs(cy + s[2]) <= sh - 17, "on the screen " .. i); assert(math.sqrt(s[1] ^ 2 + s[2] ^ 2) > 22 + 17, "not over the button"); for j = 1, i - 1 do local q = fan.now[j].spot; local d = math.sqrt((s[1] - q[1]) ^ 2 + (s[2] - q[2]) ^ 2); assert(d >= 34 * 1.05, i .. " and " .. j .. ": " .. d) end end
end
ring:Show(); N.Fan(); W.Wait(0.5); assert(air:IsShown() and fan.char.v:GetAlpha() == 1); W.Press(fan.char); assert(W.opened[1] == "Character"); W.Press(fan[0]); assert(W.opened[2] == "MainMenuBarBackpackButton"); ring:Hide(); W.Wait(0.5); assert(not air:IsShown())
GameMenuFrame = rawget(_G, "GameMenuFrame") or CreateFrame("Frame", "GameMenuFrame", UIParent); local g = GameMenuFrame; g:Hide(); W.Press(btn); assert(g:IsShown(), "the game menu"); W.Press(btn); assert(not g:IsShown()); W.Press(fan.menu); assert(g:IsShown()); g:Hide(); W.Press(btn, "RightButton"); assert(W.opened[3] == "MainMenuBarBackpackButton" and not g:IsShown()); assert(btn:GetAttribute("_onenter"):find("RegisterAutoHide"))
W.Fight(true); A:Set("buttons.size", 60); W.Event("BAG_UPDATE_DELAYED"); btn._hooks.OnEnter[1](btn); W.Wait(0.3); assert(hold:GetWidth() == 44); W.Fight(false); W.Wait(0.3); assert(hold:GetWidth() == 60)
A:Set("buttons.anim", false); ring:Show(); assert(fan.char.v:GetAlpha() == 1); ring:Hide(); N.Choose("menu", "game"); W.Wait(0.3); assert(hold:IsShown() and #fan.now == 6 and MicroMenuContainer:IsVisible()); N.Choose("bags", "game"); W.Wait(0.3); assert(not hold:IsShown() and BagsBar:IsVisible())
--# what the action bars hid before comes along
--LOAD Keyline
W.Micro()
--START
W.Wait(3); local k = A.hub.addons.keyline; assert(MicroMenuContainer:GetParent() == UIParent); k.db.hideMenu = true; k.db.on = false; A.db.buttons.took = false; A.S.N.Start(); W.Wait(0.5); assert(A.db.buttons.menu == "game", "action bars are off"); k.db.on = true; A.db.buttons.took = false; A.S.N.Start(); W.Wait(0.5); assert(A.hub.attic:GetParent() == UIParent); assert(A.db.buttons.menu == "gone" and A.db.buttons.bags == "gone" and not MicroMenuContainer:IsVisible())

--# an addon's own choice comes along; a layout without the word on the bar gets it back; switched off = their own switches again
--LOAD FreshPaint
--LOAD Tidbits
W.Micro()
--START
W.Wait(3); local N, h = A.S.N, A.hub.addons; A.db.buttons.took = false; A.db.buttons.menu = "game"; h.freshpaint.db.row.menu = true; N.Start(); W.Wait(0.5); assert(A.db.buttons.menu == "row" and h.freshpaint.db.row.menu)
N.Choose("menu", "bar"); W.Wait(0.4); local t = h.tidbits; local function word() for _, b in ipairs(t.db.bars) do for _, g in ipairs({ "left", "mid", "right" }) do for i, id in ipairs(b[g]) do if id == "menu" then return b[g], i end end end end end
local g, i = word(); assert(g); table.remove(g, i); t:Changed("bars"); W.Wait(0.4); assert(not word()); A:Fire("SCREEN"); W.Wait(0.6); assert(word(), "back")
assert(t.M.Ruled()); A:Set("on", false); W.Wait(0.3); assert(not t.M.Ruled() and not h.freshpaint.M.Ruled())

--# the experience bar is gone right after the login too; the panel of a bar has its buttons open at the top; own layouts keep the chat's place and size
--LOAD Keyline
--LOAD BlahBlah
CreateFrame("Frame", "StatusTrackingBarManager", UIParent)
--START
W.Wait(0.5); assert(A.db.hideXP and not StatusTrackingBarManager:IsVisible(), "hidden at login")
W.Wait(3); local S, h = A.S, A.hub; local b = h.addons.blahblah; assert(S.Edit(true)); local k = h.movers["keyline:bar1"]; h.addons.keyline:PickBox(k); W.Wait(0.2)
local side; for _, f in ipairs({ UIParent:GetChildren() }) do if f.ph and f.pb then side = f end end assert(side:IsVisible() and side.up:IsVisible() and side.hasUp); local n = 0; for _, r in ipairs(side.lu.now) do if r:IsShown() then n = n + 1; assert(r.o[1] == "button") end end assert(n == 2, n); for _, r in ipairs(side.l.now) do assert(r.o[2] ~= "Settings") end
local _, _, _, _, y1 = side.up:GetPoint(1); local _, _, _, _, y2 = side.ph:GetPoint(1); assert(y1 > y2, "above Place"); h.addons.keyline:PickBox(h.movers["blahblah:box"]); W.Wait(0.2); assert(not side.up:IsShown())
b:MoveTo("box", 100, 100); b:Set("h", 333); W.Wait(1); S.KeepLayout("mine"); b:MoveTo("box", -50, 0); b:Set("h", 200); W.Wait(0.3); S.ResetPlaces(); W.Wait(0.3); assert(b.db.pos.box[1] == 100 and b.db.h == 333, b.db.h); S.Edit(false); b:Set("follow", true); W.Wait(0.2); S.UseLayout("mine"); W.Wait(0.3); assert(not b.db.follow and b.db.h == 333 and b.db.pos.box[1] == 100)

--# the game's raid panel is gone from the login on, one switch brings it back, a fight waits, and the group frames leave it to the UI
--LOAD EverybodyIn
CreateFrame("Frame", "CompactRaidFrameManager", UIParent); CompactRaidFrameManager:SetSize(200, 200); CompactRaidFrameManager:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, -140); CompactRaidFrameManager.collapsed = false
--START
W.Wait(1); local f = CompactRaidFrameManager; assert(A.db.hideRaid and not f:IsVisible(), "gone at login"); local _, _, _, x = f:GetPoint(1); assert(x == -200, "folded in, so the raid frames stand where they stood")
f:Hide(); f:Show(); assert(not f:IsVisible(), "the game shows it for a group: still gone")
A:Set("hideRaid", false); W.Wait(0.2); assert(f:IsVisible() and f:GetParent() == UIParent, "back at once"); _, _, _, x = f:GetPoint(1); assert(x == 0, "open, as it was")
W.Fight(true); A:Set("hideRaid", true); W.Wait(0.2); assert(f:IsVisible(), "never in a fight"); W.Fight(false); W.Wait(0.5); assert(not f:IsVisible(), "after it")
A:Set("on", false); W.Wait(0.2); assert(f:IsVisible(), "UI off: the game's own"); A:Set("on", true); W.Wait(0.2); assert(not f:IsVisible())
--# a flight EverArrow shows itself is left to it, also when its ring comes later; ours is back when the ring goes
--START
EverArrow = { Guide = { Flight = function() return W.theirs end } }; EverArrowPanelDial = CreateFrame("Frame", nil, UIParent); EverArrowPanelDial:Hide()
W.taxi[1][3], W.taxi[2][3] = 0, 1; TakeTaxiNode(2); W.flying = true; W.Wait(1); local bar, now = A.Flight.view(); assert(bar:IsShown(), "it shows nothing yet")
W.theirs = { name = "Ironforge", start = GetTime(), secs = 60 }; EverArrowPanelDial:Show(); W.Wait(1); assert(not bar:IsShown(), "theirs"); A:Set("flight.rest", false); W.Wait(1); assert(bar:IsShown(), "both when he wants"); A:Set("flight.rest", true); W.Wait(1); assert(not bar:IsShown()); EverArrowPanelDial:Hide(); W.Wait(1); assert(bar:IsShown(), "back")
EverArrowPanelDial:Show(); W.theirs = nil; W.Wait(1); assert(bar:IsShown(), "a ring without the flight's time doesn't count"); W.flying = false; W.Wait(1); assert(not bar:IsShown() and #A.errs == 0)
--# the game puts the minimap's frame back or makes it bigger: the map returns to your spot; the box stands where the map stands
Minimap:SetSize(198, 198); MinimapCluster:SetClampedToScreen(true); MinimapCluster.ApplySystemAnchor = function(c) c:ClearAllPoints(); c:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -5, 0) end
--START
local C, M = MinimapCluster, A.Map; M.cl0 = true; W.Wait(2); local function off(x, y) local a, b = A.Spot(Minimap); return math.abs(a - x) + math.abs(b - y) end
A:MoveTo("map", 300, 200); W.Wait(0.6); assert(off(300, 200) < 1); assert(not A.sv.global.mapSlip)
C:ApplySystemAnchor(); W.Wait(0.05); assert(off(300, 200) < 1, "at once"); A.sv.global.mapSlip = nil
C:ClearAllPoints(); C:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, 0); C:SetClampedToScreen(true); assert(off(300, 200) > 50); W.Wait(0.6); assert(off(300, 200) < 1 and not C:IsClampedToScreen(), "back"); assert(A.sv.global.mapSlip.n == 1)
Minimap:ClearAllPoints(); Minimap:SetPoint("TOP", C); C:SetSize(200, 300); assert(off(300, 200) > 10); W.Wait(0.6); assert(off(300, 200) < 1, "another size")
W.Fight(true); C:ClearAllPoints(); C:SetPoint("CENTER"); W.Wait(1); assert(off(300, 200) > 50, "not in a fight"); W.Fight(false); W.Wait(0.6); assert(off(300, 200) < 1)
EditModeManagerFrame = rawget(_G, "EditModeManagerFrame") or CreateFrame("Frame", "EditModeManagerFrame", UIParent); EditModeManagerFrame:Show(); C:ClearAllPoints(); C:SetPoint("CENTER"); W.Wait(1); assert(off(300, 200) > 50, "not while the game's edit mode is open"); EditModeManagerFrame:Hide(); W.Wait(0.6); assert(off(300, 200) < 1)
C:SetClampedToScreen(false); C:ClearAllPoints(); C:SetPoint("LEFT", UIParent, "LEFT", 7, 0); W.Event("EDIT_MODE_LAYOUTS_UPDATED"); W.Wait(0.9); assert(off(300, 200) < 1)
A:ResetPlace("map"); local pt, _, _, px = C:GetPoint(1); assert(pt == "LEFT" and px == 7, "the game's newest place " .. tostring(pt)); assert(C:IsClampedToScreen() == A.Map.cl0, "clamped as it was"); W.Wait(0.6); local x, y = A.Spot(Minimap); local hx, hy = A.Spot(A.pieces.map.frame); assert(math.abs(x - hx) < 1 and math.abs(y - hy) < 1, "box and map together " .. x .. " " .. hx)
C:ClearAllPoints(); C:SetPoint("LEFT"); W.Wait(0.6); x, y = A.Spot(Minimap); hx, hy = A.Spot(A.pieces.map.frame); assert(math.abs(x - hx) < 1 and math.abs(y - hy) < 1, "the box goes along")
A:Set("map.on", false); W.Wait(0.6); C:ClearAllPoints(); C:SetPoint("RIGHT"); local z = A.Spot(Minimap); W.Wait(1); assert(A.Spot(Minimap) == z, "off: hands off")
