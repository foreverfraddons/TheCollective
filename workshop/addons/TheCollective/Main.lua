-- The Collective: its own settings, and the start.
local _, A = ...
local U, S, hub = A.UI, A.S, A.hub
hub.collective = true          -- (the addons keep their minimap buttons away: they are all in one window now)
local defaults = { colour = "copper", ownAccent = false, accent = "e0a87f", layout = "", window = "middle", windowSize = 1, stream = false, hideXP = true, hideRaid = true, menu = true, roundAll = true, round = 5,
  buttons = { menu = "game", bags = "game", size = 44, item = 34, gap = 9, rest = 1, anim = true, took = false },
  map = { on = true, anyway = false, style = "five", r = { five = 0, framed = 0, bare = 0, rail = 0, round = 10 }, accent = false, anim = true, shut = false, night = true, track = true, zone = true, coords = true, clock = true, h24 = true, wheel = true, back = 15 }, flight = { on = true, rest = true } }
local pages = { { name = "Window and menu", { "slider", "round", "Roundness of every corner", 0, 12, 1, function(v) return v == 0 and "Square" or tostring(v) end, hint = "Bars, icons, boxes and buttons, in every look." }, { "toggle", "roundAll", "The same roundness in all addons", hint = "Off: each addon has its own, on its Looks page." }, { "toggle", "hideXP", "Hide the game's experience bar", hint = "Your action bars and your data bar can show it instead." }, { "toggle", "hideRaid", "Hide the game's raid panel", hint = "The tab at the left edge of the screen while you are in a group. Leave the group, or make it a raid, with a right-click on your own frame." }, unpack(S.WINDOW) }, { name = "Minimap", unpack(S.MAP) }, { name = "Menu and bags", unpack(S.BUTTONS) }, { name = "Flight timer", unpack(S.FLIGHT) } }
local function globals() local g = A.sv.global; for _, k in ipairs({ "copies", "layouts", "moments", "base", "flights" }) do if type(g[k]) ~= "table" then g[k] = {} end end return g end
local editor = { kinds = { { "round", "Menu button" } }, parts = {}, part = function() return S.N.PANEL end, rows = function() return S.N.PANEL end, size = function() return A.db.buttons.size, A.db.buttons.size end, grip = function(_, id) return id == "*" and { w = "buttons.size", h = "buttons.size" } or nil end,
  make = function(h) local b = A.M.New(h, nil, true); b:SetPoint("CENTER"); A.M.Sign(b.v.pic, "menu"); U.Wear(b.v.pic, "accent", 1, "tint"); b.v.b = b; b.v.bg:Hide(); b.v.edge:Hide(); local o = U.Pic(b.v, "dot", 44, "bg", "BACKGROUND"); o:SetAllPoints(); local r = U.Pic(b.v, "ring", 44, "accent", "BORDER"); r:SetAllPoints(); return b.v end, draw = function(v) A.M.Size(v.b, A.db.buttons.size, A.db.buttons.size, 0.5); v.n:SetText("23"); A:Fit(v, "round") end }
A:Setup({ editor = editor, name = "The Collective", slug = "thecollective", rev = 23, version = "0.5.8", slash = { "tc", "collective" }, words = "layout (and its name), profile (and its name), back, setup", defaults = defaults, looks = {}, pages = pages,
  command = function(w, rest)
    if w == "layout" then for _, l in ipairs(S.LAYOUTS) do if l.name:lower() == rest:lower() or l.id == rest:lower() then return S.UseLayout(l.id) end end for n in pairs(A.sv.global.layouts) do if n:lower() == rest:lower() then return S.UseLayout(n) end end S.Open("layouts") return true
    elseif w == "profile" then for _, n in ipairs(A:Profiles()) do if n:lower() == rest:lower() then return S.Choose(n) end end S.Open("profiles") return true
    elseif w == "back" then if S.Back() then A:Print("one step back.") else A:Print("nothing to go back to.") end return true
    elseif w == "setup" then S.Setup(true) return true end
  end,
  start = function() local g = globals(); S.CatToy(); S.Paint(); S.GameMenu(); S.GameXP(); S.GameRaid(); S.N.Start(); if not g.streamSet then g.streamSet = true; local s = hub.addons.stagename; if s and s.db then if s.sv.global.used then A.db.stream = s.db.live or s.db.login == "always" elseif not A.db.stream then s:Set("login", "never"); s:Set("live", false) end end end A.Flight.Start(); C_Timer.After(3, function() S.Paint(); S.Moment(); if not A.sv.global.done and not InCombatLockdown() then S.Setup(true) end end) end })
local arrange = A.Arrange
function A:Arrange(on, quiet) if quiet then return arrange(A, on, true) end return S.Edit(on) end          -- (/tc move moves everything)
function A.OnRefresh() globals(); A.Map.Refresh(); if S.window then S.window:SetScale(A.db.windowSize) end if not A.db.flight.on then A.Flight.Stop() end S.Moment(); S.GameXP(); S.GameRaid(); S.N.Refresh() end
function A.OnOff() S.GameXP(); S.GameRaid(); S.N.Refresh(); A.Map.Refresh(); A.Flight.Stop() end
function A.OnArrange(on) A.Flight.Example(on); S.N.Refresh() end
A:Listen("PROFILE", function() S.Paint(); S.GameXP(); S.GameRaid(); S.N.Refresh() end)
-- the game's experience bar: one switch for all, here. (The action bars had it before: what you chose there comes along once.)
local shelf, home
function S.GameXP()
  local k, g = hub.addons.keyline, A.sv.global
  if k and k.db then if not g.xpTook then g.xpTook = true; A.db.hideXP = k.db.hideXP ~= false end k.db.hideXP = A.db.hideXP end
  A:Safe("gamexp", function()
    local f = rawget(_G, "StatusTrackingBarManager"); if type(f) ~= "table" or not f.SetParent then return end
    shelf = shelf or CreateFrame("Frame", nil, UIParent); shelf:Hide()
    if A:Live() and A.db.hideXP then if f:GetParent() ~= shelf then home = home or (f:GetParent() and f:GetParent():IsShown() and f:GetParent()) or UIParent; f:SetParent(shelf) end elseif f:GetParent() == shelf then f:SetParent(home or UIParent) end
  end)
end
-- the game's raid panel (the tab at the left edge): LeaderLockbox and our group frames have what it does. While the UI is here, this switch decides, also for them.
local shut
function S.GameRaid()
  A:Safe("gameraid", function()
    local f = rawget(_G, "CompactRaidFrameManager"); if type(f) ~= "table" or not f.SetParent then return end
    shelf = shelf or CreateFrame("Frame", nil, UIParent); shelf:Hide()
    if A:Live() and A.db.hideRaid then if f:GetParent() ~= shelf then f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -200, -140); f:SetParent(shelf) end shut = true          -- (folded in first: the game hangs its raid frames on the panel's side)
    elseif shut then shut = nil; f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", f.collapsed == false and 0 or -200, -140); f:SetParent(UIParent) end
  end)
end
A:Listen("SETTING", function(p)
  if p == "accent" or p == "ownAccent" or p == "round" or p == "roundAll" then S.Paint() end
  if p == "hideXP" then S.GameXP() end
  if p == "hideRaid" then S.GameRaid() end
  if p == "stream" then local s = hub.addons.stagename; if s and s.db then s:Set("login", A.db.stream and "always" or "never"); if s.GoLive then s.GoLive(A.db.stream) end end end
end)
for _, e in ipairs({ "GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD", "PLAYER_UPDATE_RESTING", "ZONE_CHANGED_NEW_AREA" }) do A:On(e, function() C_Timer.After(0.5, function() if A:Live() then S.Moment() end end) end) end
