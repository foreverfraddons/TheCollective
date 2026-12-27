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
--LOAD RunningOnEmpty
--LOAD ShelfLife
--LOAD StageName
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
--LOAD RunningOnEmpty
--LOAD ShelfLife
--LOAD StageName
--LOAD Tidbits
--START
local S, h = A.S, A.hub; local before = h.addons.eyecontact.db.style; h.addons.eyecontact:MoveTo("player", 11, 22)
for _, l in ipairs(S.LAYOUTS) do assert(S.UseLayout(l.id)); W.Wait(0.2); for slug, o in pairs(l.set) do local a = assert(h.addons[slug], slug); assert(a:Look(o[1]), slug .. o[1]); for k, at in pairs(o[2] or {}) do assert(a.pieces[k], slug .. " " .. k); assert(a.db.pos[k][1] == at[1], slug .. k) end for p, v in pairs(o.v or {}) do assert(a:Get(p) == v, slug .. p) end end end
assert(#S.Copies() == 5); h.addons.eyecontact:Set("low", 45); assert(S.Back(5) and #S.Copies() == 5 and h.addons.eyecontact.db.low == 45); W.Wait(0.2); assert(h.addons.eyecontact.db.pos.player[1] == 11 and h.addons.eyecontact.db.style == before)
assert(S.KeepLayout("Mine")); S.UseLayout("quiet" and "close"); W.Wait(0.1); assert(h.addons.eyecontact.db.style == "quiet"); assert(S.UseLayout("Mine")); W.Wait(0.1); assert(h.addons.eyecontact.db.style == before and h.addons.eyecontact.db.pos.player[1] == 11); W.Fight(true); assert(S.UseLayout("side") == false); W.Fight(false)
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
--LOAD RunningOnEmpty
--LOAD ShelfLife
--LOAD StageName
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
--LOAD RunningOnEmpty
--LOAD ShelfLife
--LOAD StageName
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
--LOAD RunningOnEmpty
--LOAD ShelfLife
--LOAD StageName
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
--LOAD RunningOnEmpty
--LOAD ShelfLife
--LOAD StageName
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
  for _, w in ipairs({ "You", "Your target", "Your group", "Health and mana", "Cooldowns", "Action bars", "Map", "Shortcuts" }) do assert(words[w], l.id .. " " .. w) end assert(not seen[key] and l.short and l.about); seen[key] = true end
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
