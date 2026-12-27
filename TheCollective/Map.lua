-- The minimap: the game's own map, in one of six looks. Name, numbers, mail, tracking and day or night have a fixed place;
-- the buttons of all addons are in a drawer that slides or fans open. The drawer is filled from Junk Drawer, and by its order.
local _, A = ...
local U = A.UI
local P = A.Plain
local M = {}
A.Map = M
local edge, holder, on, clock, back                       -- edge: our frame over the map
local top, foot, zoneF, zone, xy, clk, night, mail, find, pull   -- what stands round it
local D, tiles, quick = nil, {}, {}                       -- the drawer, its buttons, the five that are always there
local items, slots, way = {}, {}, nil
M.STYLES = { { "five", "Your five" }, { "framed", "Framed" }, { "bare", "Just the map" }, { "round", "Round" }, { "rail", "Side strip" }, { "corner", "In the corner" } }
M.ABOUT = { five = "The five buttons you use most stand in a row under the map. The drawer holds the rest.", framed = "The name on top, the numbers below, nothing on the map. The drawer opens underneath.", bare = "Only the map. Put your mouse on it, and the name, the numbers and the drawer come out.",
  round = "A round map with one name plate. The buttons fan out around it.", rail = "The small buttons stand in a strip beside the map, and the drawer slides out sideways.", corner = "No frame: the map sits in the corner of your screen and fades out. The drawer is a list with names." }
local BAR, TILE = 22, 26
local ART = { "MinimapBorder", "MinimapBorderTop", "MinimapCompassTexture", "MinimapCompassTextureUnderlay", "MinimapNorthTag", "MinimapZoneTextButton", "MinimapZoomIn", "MinimapZoomOut", "GameTimeFrame", "AddonCompartmentFrame" }
function M.Rival() if C_AddOns.IsAddOnLoaded("EllesmereUIMinimap") then return "EllesmereUI" end if A.CC("mmSkin.on") then return "Command Center" end end
function M.Rests() return not A.db.map.anyway and M.Rival() or nil end
local function has(t, k) local v = type(t) == "table" and t[k]; return type(v) == "table" and v or nil end
-- the game's own pieces, see-through and deaf while ours are there. PlayerCoords is the game's own line of coordinates.
local function hide(want)
  local c = rawget(_G, "MinimapCluster")
  local list, ears = {}, { has(Minimap, "ZoomIn") or false, has(Minimap, "ZoomOut") or false, rawget(_G, "GameTimeFrame"), rawget(_G, "AddonCompartmentFrame") }
  for _, k in ipairs({ "BorderTop", "ZoneTextButton", "DielFrame", "IndicatorFrame", "Tracking" }) do list[#list + 1] = has(c, k) end
  list[#list + 1] = has(has(c, "MinimapContainer"), "PlayerCoords")
  for _, k in ipairs({ "ZoomIn", "ZoomOut" }) do list[#list + 1] = has(Minimap, k) end
  A.Veil(ART, want); A.Veil(list, want)
  for _, f in pairs({ has(c, "ZoneTextButton"), has(has(c, "Tracking"), "Button"), has(has(c, "IndicatorFrame"), "MailFrame") }) do ears[#ears + 1] = f end
  for _, f in pairs(ears) do if f and f.EnableMouse then f:EnableMouse(not want) end end
end
-- ---------------------------------------------------------------- what is in the drawer
local function junk() for _, n in ipairs({ "JunkDrawer", "CCButtonBox", "CommandCenter" }) do local j = rawget(_G, n); if type(j) == "table" and j.db and type(j.PluginItems) == "function" and type(j.ButtonBoxAddMany) == "function" and type(j.ButtonBoxHas) == "function" then return j end end end
M.Junk = junk
local function more()          -- addons that only the game's own list knows
  local f = rawget(_G, "AddonCompartmentFrame")
  local n = has(f, "registeredAddons") and #f.registeredAddons or 0
  if n > 0 and type(f.OpenMenu) == "function" then return { key = "more", label = "The game's list", pic = "dot", click = function() f:OpenMenu() end, tip = function(t) t:AddLine("The game's own addon list", 1, 0.82, 0); t:AddLine(n .. (n == 1 and " addon" or " addons"), 1, 1, 1) end } end
end
local settled          -- (right after the start other addons, and docks, are not ready: nothing is moved into Junk Drawer before that)
function M.Collect()
  wipe(items)
  local j, g = junk(), A.sv.global
  if j then
    if type(g.mapSeen) ~= "table" then g.mapSeen = {} end
    local byKey, new = {}, {}
    A.Try(function()
      local used = type(j.QuickBarKeysInUse) == "function" and j:QuickBarKeysInUse() or {}
      for _, it in ipairs(j:PluginItems(true)) do byKey[it.key] = it; local dock = has(j.db.global, "plugins") or {}; if settled and not (it.owner and dock[it.owner]) and not dock[it.pluginId or ""] and not g.mapSeen[it.key] and not used[it.key] and not j:ButtonBoxHas(it.key) then new[#new + 1] = it.key end end
      -- (each new button is offered once: what you take out of Junk Drawer stays out)
      if #new > 0 and not InCombatLockdown() then for _, k in ipairs(new) do g.mapSeen[k] = true end j:ButtonBoxAddMany(new) end
      if type(j.ButtonBoxCatalog) == "function" then for _, it in ipairs(j:ButtonBoxCatalog()) do if not byKey[it.key] and it.click and not it.secure then byKey[it.key] = it end end end
      local box = has(j.db.global, "box"); local groups = type(j.ButtonBoxGroups) == "function" and j:ButtonBoxGroups() or {}
      local function add(list, deep) for _, k in ipairs(list or {}) do local id = type(k) == "string" and k:match("^group:(.+)$"); if id and not deep then add(has(groups[id], "keys"), true) elseif byKey[k] then items[#items + 1] = byKey[k]; byKey[k] = nil end end end
      add(has(box, "keys"))
    end)
    local b = has(j, "MinimapButton"); if b and b:IsShown() then b:Hide(); M.jbutton = b end
  end
  items[#items + 1] = more()
  return items
end
local function used(it) local u = A.sv.global.mapUse; return type(u) == "table" and tonumber(u[it.key]) or 0 end
-- the five you use most; the same count = Junk Drawer's order
local five = {}
local function choose()
  wipe(five)
  local l = {}; for i, it in ipairs(items) do l[i] = { it, i, used(it) } end
  table.sort(l, function(a, b) if a[3] ~= b[3] then return a[3] > b[3] end return a[2] < b[2] end)
  for i = 1, math.min(5, #l) do five[i] = l[i][1].key end
end
local function split()
  local rest, first = {}, {}
  if A.db.map.style ~= "five" then return items, first end
  local by, isFive = {}, {}; for _, it in ipairs(items) do by[it.key] = it end
  for _, k in ipairs(five) do if by[k] then first[#first + 1] = by[k]; isFive[k] = true end end
  for _, it in ipairs(items) do if not isFive[it.key] then rest[#rest + 1] = it end end
  return rest, first
end
-- ---------------------------------------------------------------- one button
local function tile(parent)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(TILE, TILE); b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b.bg = U.Round(b, "bg"); b.bg:SetAllPoints()
  b.pic = b:CreateTexture(nil, "ARTWORK"); b.pic:SetPoint("TOPLEFT", 2, -2); b.pic:SetPoint("BOTTOMRIGHT", -2, 2)
  b.edge = U.Round(b, "line", 1, "OVERLAY", "edge"); b.edge:SetAllPoints()
  b.n = U.Text(b, 9, "text"); b.n:SetWordWrap(false)
  b:SetScript("OnClick", function(self, btn)
    local it = self.it; if not it then return end
    GameTooltip:Hide()
    if type(A.sv.global.mapUse) ~= "table" then A.sv.global.mapUse = {} end
    A.sv.global.mapUse[it.key] = used(it) + 1
    if it.click then A.Try(it.click, self, btn) end
    if A.db.map.shut and D and way ~= "hover" then M.Open(false) end
  end)
  b:SetScript("OnEnter", function(self)
    U.Wear(self.edge, "accent")
    local it = self.it; if not it then return end
    if it.enter then A.Try(it.enter, self) return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    if it.tip then A.Try(it.tip, GameTooltip) else GameTooltip:AddLine(it.label or "", 1, 0.82, 0) end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function(self) U.Wear(self.edge, "line"); local it = self.it; if it and it.leave then A.Try(it.leave, self) end GameTooltip:Hide() end)
  return b
end
local function wear(b, it)
  b.it = it
  local tex, co, atlas
  if it.pic then tex, co = U.M .. it.pic, { 0, 1, 0, 1 } elseif it.iconFn then local _; _, tex, co, atlas = pcall(it.iconFn) end
  b.pic:SetTexCoord(0, 1, 0, 1)
  if type(atlas) == "string" then b.pic:SetAtlas(atlas) else b.pic:SetTexture(tex or 134400); if type(co) == "table" and tonumber(co[1]) then b.pic:SetTexCoord(unpack(co)) else b.pic:SetTexCoord(0.08, 0.92, 0.08, 0.92) end end
  local c = it.color; if type(c) == "table" and tonumber(c[1]) then b.pic:SetVertexColor(c[1], c[2] or 1, c[3] or 1) else b.pic:SetVertexColor(1, 1, 1) end
  b.n:SetText(it.label or "")
end
-- ---------------------------------------------------------------- where everything goes
local function screen()          -- the map's middle on the screen, and the screen, both in the map's own units
  local x, y = A.Spot(Minimap); if not x then return 0, 0, 2000, 2000 end
  local s = (Minimap:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1); if s <= 0 then s = 1 end
  return x / s, y / s, (UIParent:GetWidth() or 1920) / s / 2, (UIParent:GetHeight() or 1080) / s / 2
end
local function ring(n)          -- round: as many circles as it takes, only where the screen is
  local cx, cy, sw, sh = screen()
  local r, left, o, i = (Minimap:GetWidth() or 198) / 2 + 24, n, {}, 0
  while left > 0 and i < 8 do
    i = i + 1
    local best, from = nil, nil
    local rim = math.floor(math.deg(math.acos(math.min(0.98, 92 / r))))          -- (free of the name plate)
    for a = 180 + rim, -rim - 1, -1 do
      local x, y = cx + r * math.cos(math.rad(a)), cy + r * math.sin(math.rad(a))
      local ok = a >= -rim and math.abs(x) <= sw - TILE / 2 - 1 and math.abs(y) <= sh - TILE / 2 - 1
      if ok and not from then from = a elseif not ok and from then if not best or from - a - 1 > best[1] - best[2] then best = { from, a + 1 } end from = nil end
    end
    if best then
      local arc = best[1] - best[2]
      local step = math.deg((TILE + 5) / r)
      local k = math.min(left, math.floor(arc / step) + 1)
      for q = 1, k do o[#o + 1] = { r = r, a = k == 1 and (best[1] + best[2]) / 2 or best[1] - arc * (q - 1) / (k - 1) } end
      left = left - k
    end
    r = r + TILE + 6
  end
  return o
end
local function grid(n, cols, cw, ch, px, py, side)          -- side: which corner the buttons hang on, so that they stand still while the drawer grows
  for i = 1, n do local c, r = (i - 1) % cols, math.floor((i - 1) / cols); slots[i] = { x = px + c * cw + (cw - TILE) / 2, y = py + r * ch, side = side } end
  return px * 2 + cols * cw, py * 2 + math.ceil(n / cols) * ch - 2
end
local W = 198
local full = { w = 0, h = 0 }
local function plan(list)
  local m, n = A.db.map, #list
  wipe(slots)
  D:ClearAllPoints()
  local cx, cy, sw, sh = screen()
  local s = m.style
  if s == "round" then way = "ring"; slots = ring(n); D:SetPoint("CENTER", Minimap); D:SetSize(W, W); D:SetClipsChildren(false); D.bg:Hide(); D.edge:Hide() return end
  D:SetClipsChildren(true); D.bg:Show(); D.edge:Show()
  if s == "bare" or s == "rail" then
    way = s == "bare" and "hover" or "side"
    local high = s == "bare" and W or W + BAR + 2
    local rows = math.max(1, math.floor((high - 8) / 41))
    local cols = math.max(s == "bare" and 2 or 3, math.ceil(n / rows)); if n < cols then cols = math.max(1, n) end
    local lead = s == "rail" and 28 or 0
    local wide = cols * 50 + 12
    local right = cx - W / 2 - lead - wide < -sw and cx + W / 2 + wide < sw
    full.w, full.h = grid(n, cols, 50, 41, 6, 7, right and "TOPLEFT" or "TOPRIGHT"); full.h = high
    if right then D:SetPoint("TOPLEFT", Minimap, "TOPRIGHT", 1, 0) else D:SetPoint("TOPRIGHT", Minimap, "TOPLEFT", -lead - 1, 0) end
  else
    way = "down"
    if s == "corner" then
      local cols = 2; full.w = W; full.h = math.ceil(n / cols) * 24 + 10
      for i = 1, n do slots[i] = { x = 6 + ((i - 1) % cols) * (W / 2 - 4), y = 6 + math.floor((i - 1) / cols) * 24, list = true } end
    else full.w, full.h = grid(n, 4, (W - 8) / 4, 41, 4, 8) end
    local below = foot:IsShown() and foot:GetHeight() or 0
    local up = cy - W / 2 - below - full.h < -sh and cy + W / 2 + BAR + full.h < sh
    for i = 1, n do slots[i].side = up and "BOTTOMLEFT" or "TOPLEFT"; if up then slots[i].y = full.h - slots[i].y - (slots[i].list and 20 or 39) end end
    if up then D:SetPoint("BOTTOMLEFT", s == "corner" and Minimap or top, "TOPLEFT", 0, 1) else D:SetPoint("TOPLEFT", foot, "BOTTOMLEFT", 0, -1) end
  end
end
-- ---------------------------------------------------------------- the movement: p goes from 0 (shut) to 1 (open)
local want = false
local function empty(row)          -- nothing for the drawer: a small note instead of a sliver
  D.none:SetText(not junk() and "The drawer needs our addon Junk Drawer." or row and "All your buttons are in the row." or "Nothing in here yet.")
  if way == "ring" then D.none:Hide(); if want then A:Print(D.none:GetText()) end return end
  D.none:Show(); full.w = way == "down" and W or 150; full.h = math.max(way == "down" and 0 or full.h, 40)
end
local p, dir = 0, 0
local over, off, held, mine = 0, 0, nil, nil          -- how long the mouse is on the map, and away from it
local function ease(v) v = 1 - A.Clamp(v, 0, 1); return 1 - v * v * v end
local function show(v)
  local n = #slots
  if way ~= "ring" then
    local e = ease(v)
    if way == "down" then D:SetSize(full.w, math.max(1, full.h * e)) else D:SetSize(math.max(1, full.w * e), full.h) end
    if way == "hover" then top:SetAlpha(e); foot:SetAlpha(e) end
  end
  for i = 1, n do
    local b, s = tiles[i], slots[i]
    -- (one after the other: the last one starts when the first is half way)
    local e = ease(v * 1.5 - 0.5 * (n > 1 and (i - 1) / (n - 1) or 0))
    b:ClearAllPoints(); b:SetAlpha(e)
    if way == "ring" then
      -- out from behind the name plate, then round the map to its place, each by the shorter way
      local from = s.a >= 90 and 270 or -90
      local a, r = math.rad(from + (s.a - from) * e), s.r * (0.72 + 0.28 * math.min(1, e * 1.8))
      local size = TILE * (0.45 + 0.55 * e)
      b:SetSize(size, size); b:SetPoint("CENTER", Minimap, "CENTER", r * math.cos(a), r * math.sin(a))
    else
      local size = s.list and 20 or TILE
      local slide = (1 - e) * 12
      b:SetSize(size, size)
      local fromRight, fromBottom = s.side == "TOPRIGHT", s.side == "BOTTOMLEFT"
      local x = s.x
      if fromRight then x = -(full.w - s.x - size) end
      b:SetPoint(s.side, D, s.side, x + (way ~= "down" and (fromRight and slide or -slide) or 0), fromBottom and s.y - slide or -s.y + (way == "down" and slide or 0))
    end
  end
end
local function step(_, dt)
  p = A.Clamp(p + dir * dt / (way == "ring" and 0.55 or 0.32), 0, 1)
  show(p)
  if dir > 0 and p >= 1 or dir < 0 and p <= 0 then D:SetScript("OnUpdate", nil); dir = 0; if p <= 0 then D:Hide() end end
end
local function fill()
  local rest, first = split()
  plan(rest)
  for i, it in ipairs(rest) do
    if slots[i] then
      local b = tiles[i]; if not b then b = tile(D); tiles[i] = b end
      wear(b, it); b.n:ClearAllPoints()
      if slots[i].list then b.n:SetFont(U.FONT, 11, ""); b.n:SetPoint("LEFT", b, "RIGHT", 5, 0); b.n:SetWidth(W / 2 - 34); b.n:SetJustifyH("LEFT"); b:SetHitRectInsets(0, -(W / 2 - 30), 0, 0) else b.n:SetFont(U.FONT, 9, ""); b.n:SetPoint("TOP", b, "BOTTOM", 0, -2); b.n:SetWidth(48); b.n:SetJustifyH("CENTER"); b:SetHitRectInsets(0, 0, 0, 0) end
      b.n:SetShown(way ~= "ring"); b:Show()
    end
  end
  for i = math.min(#rest, #slots) + 1, #tiles do tiles[i]:Hide(); tiles[i].it = nil end
  for i = #slots, #rest + 1, -1 do slots[i] = nil end
  for i = 1, 5 do local b = quick[i]; if first[i] then wear(b, first[i]); b.n:Hide(); b:Show() else b:Hide() end end
  if #rest == 0 then empty(#first > 0) else D.none:Hide() end
end
function M.Open(open, quick_)
  if not on then return end
  if open == nil then open = not want end
  want = open
  if not open and A.db.map.style == "bare" then held = true end          -- (shut by hand: stays shut until the mouse has left)
  if open then M.Collect(); fill(); D:Show(); off = -3 end          -- (opened from the settings: long enough to see it)
  U.Wear(pull.pic, open and "gold" or "accent")
  if quick_ or not A.db.map.anim then D:SetScript("OnUpdate", nil); dir = 0; p = open and 1 or 0; show(p); D:SetShown(open) return end
  dir = open and 1 or -1
  D:SetScript("OnUpdate", step)
end
function M.IsOpen() return want end
-- ---------------------------------------------------------------- the small pieces
local function small(pic, title, fn)
  local b = CreateFrame("Button", nil, edge); b:SetSize(16, 16); b:SetFrameLevel(edge:GetFrameLevel() + 6)
  b.pic = b:CreateTexture(nil, "ARTWORK"); b.pic:SetPoint("CENTER"); b.pic:SetSize(14, 14); b.pic:SetTexture(A.MEDIA .. pic); U.Wear(b.pic, "accent", 1, "tint")
  b:SetHitRectInsets(-3, -3, -3, -3)
  if title then U.Hint(b, title) end
  b:SetScript("OnClick", function(...) if fn then A.Try(fn, ...) end end)
  return b
end
local function tracking(self)          -- the same list as the game's magnifying glass
  local o, act = {}, {}
  local opt = has(rawget(_G, "MinimapConstants"), "OPTIONAL_FILTERS") or {}
  for i = 1, C_Minimap.GetNumTrackingTypes() do
    local f, t = C_Minimap.GetTrackingFilter(i), C_Minimap.GetTrackingInfo(i)
    if type(t) == "table" and type(f) == "table" and (f.spellID or opt[f.filterID]) and P(t.name) then act[i] = P(t.active) == true; o[#o + 1] = { i, (act[i] and "|cff40ff59On|r   " or "|cff7d766cOff|r  ") .. t.name } end
  end
  if #o == 0 then o[1] = { 0, "Nothing to track" } end
  mine = true
  U.Menu(self, o, nil, function(i) if i > 0 then C_Minimap.SetTracking(i, not act[i]) end end)
end
local function daytime() if not (C_DateAndTime and C_DateAndTime.IsDayTime) then night:Hide() return end local day = P(C_DateAndTime.IsDayTime()) == true; night.pic:SetTexture(A.MEDIA .. (day and "sun" or "moon")); U.Wear(night.pic, day and "ffd75e" or "b9c4ec", 1, "tint"); U.Hint(night, day and "Day" or "Night") end
local function post() mail:SetShown(on == true and HasNewMail() == true) end
local function words()
  local m = A.db.map
  zone:SetText(m.zone and (P(GetMinimapZoneText()) or "") or "")
  local pvp = C_PvP and C_PvP.GetZonePVPInfo and P(C_PvP.GetZonePVPInfo()); U.Wear(zone, pvp == "hostile" and "bad" or pvp == "friendly" and "good" or pvp == "contested" and "gold" or "text")
end
local function tick()
  local m, t = A.db.map, ""
  if m.coords then local id = C_Map.GetBestMapForUnit("player"); local q = id and C_Map.GetPlayerMapPosition(id, "player"); if q then local x, y = q:GetXY(); if not A.Secret(x) and x then t = ("%.1f, %.1f"):format(x * 100, y * 100) end end end
  xy:SetText(t); clk.t:SetText(m.clock and date(m.h24 and "%H:%M" or "%I:%M") or "")
  if back and GetTime() > back then back = nil; Minimap:SetZoom(0) end
end
local function hover()          -- "Just the map": everything comes with the mouse, and goes a moment after it
  if Minimap:IsMouseOver(4, -4, -4, 4) or D:IsShown() and D:IsMouseOver(4, -4, -4, 4) or mine and U.MenuOpen() then over = over + 0.1; off = math.min(off, 0); if over >= 0.2 and not want and not held then M.Open(true); off = 0 end
  else off = off + 0.1; over = 0; held = nil; mine = nil; if off >= 0.6 and want then M.Open(false) end end
end
-- ---------------------------------------------------------------- moved only if you moved it (or tied it), or in the corner: otherwise the game's own edit mode has the say. Its own anchor is kept, to go back to.
local first, clamped
local function place(x, y, mine)
  if not holder then return end
  mine = mine and on == true
  if not mine and not first then return end
  A:Safe("map", function()
    local c = rawget(_G, "MinimapCluster"); if type(c) ~= "table" then c = Minimap end
    -- (the edit mode wraps these two and would take note of us: the plain ones are underneath)
    local clear, set = c.ClearAllPointsBase or c.ClearAllPoints, c.SetPointBase or c.SetPoint
    if not mine then if not first then return end clear(c); set(c, unpack(first)); first = nil; if clamped ~= nil then c:SetClampedToScreen(clamped); clamped = nil end return end
    if not first then local q = { c:GetPoint(1) }; first = q[1] and q or { "TOPRIGHT", UIParent, "TOPRIGHT", 0, 0 }; if c.IsClampedToScreen then clamped = c:IsClampedToScreen() == true end end
    c:SetClampedToScreen(false)          -- (the game's frame is wider than the map: it would keep the map away from the edge)
    local mx, my = A.Spot(Minimap); local cx, cy = A.Spot(c); if not (mx and cx) then return end
    local s = (c:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
    clear(c); set(c, "CENTER", UIParent, "CENTER", (x + cx - mx) / s, (y + cy - my) / s)
  end)
end
function M.Corner() return on == true and A.db.map.style == "corner" and not A.db.pos.map and not A.db.ties.map end
local function again()
  if not holder then return end
  if not A.db.pos.map and not A.db.ties.map then
    if on and A.db.map.style == "corner" then local _, _, w, h = A.Spot(Minimap); if w then A.pieces.map.x, A.pieces.map.y = (UIParent:GetWidth() - w) / 2, (UIParent:GetHeight() - h) / 2; A:Place("map") return end end
    place(nil, nil, false); local x, y = A.Spot(Minimap); if x then A.pieces.map.x, A.pieces.map.y = x, y end
  end
  A:Place("map")
end
-- ---------------------------------------------------------------- one look
local function at(f, ...) f:ClearAllPoints(); f:SetPoint(...) end
local ROUND = "ui-hud-minimap-frame-generic-mask"          -- (the game's own round shape)
local function mask() local s = A.db.map.style; Minimap:SetMaskTexture(s == "round" and ROUND or s == "corner" and A.MEDIA .. "corner" or "Interface\\Buttons\\WHITE8X8") end
local function dress()
  local m = A.db.map
  local s = m.style
  W = Minimap:GetWidth() or 198
  local round, corner, bare, rail, fiveS = s == "round", s == "corner", s == "bare", s == "rail", s == "five"
  mask()
  edge.ring:SetShown(round); U.Wear(edge.ring, m.accent and "accent" or "line")
  for i = 1, 4 do edge.sq[i]:SetShown(not round and not corner) end edge.sq:Key(m.accent and "accent" or "line")
  top:SetAlpha(1); foot:SetAlpha(1); top:ClearAllPoints(); foot:ClearAllPoints()
  U.Wear(top.bg, "head", (corner or round) and 0 or bare and 0.82 or 1); U.Wear(foot.bg, "head", corner and 0 or bare and 0.82 or 1); foot.edge:SetShown(round); foot.line:SetShown(false)
  top:SetShown(not (round or corner)); top:SetHeight(BAR); foot:SetHeight(BAR)
  local lead = rail and 28 or 0
  if bare then top:SetPoint("TOPLEFT", edge); top:SetPoint("TOPRIGHT", edge); foot:SetPoint("BOTTOMLEFT", edge); foot:SetPoint("BOTTOMRIGHT", edge)
  elseif rail then top:SetPoint("TOPRIGHT", edge, "TOPLEFT"); top:SetSize(lead, W); foot:SetPoint("TOPLEFT", edge, "BOTTOMLEFT", -lead, 0); foot:SetPoint("TOPRIGHT", edge, "BOTTOMRIGHT")
  elseif round then foot:SetPoint("CENTER", edge, "BOTTOM", 0, 2); foot:SetSize(150, 38)
  else top:SetPoint("BOTTOMLEFT", edge, "TOPLEFT"); top:SetPoint("BOTTOMRIGHT", edge, "TOPRIGHT"); foot:SetPoint("TOPLEFT", edge, "BOTTOMLEFT"); foot:SetPoint("TOPRIGHT", edge, "BOTTOMRIGHT"); if corner then foot:SetHeight(42) elseif fiveS then foot:SetHeight(18 + TILE + 10) end end
  -- the line round everything
  for i = 1, 4 do edge.sq[i]:ClearAllPoints() end
  local a, b = (bare or rail or corner or round) and edge or top, (bare or corner or round) and edge or foot
  edge.sq[1]:SetPoint("BOTTOMLEFT", a, "TOPLEFT", -1 - (rail and lead or 0), 0); edge.sq[1]:SetPoint("TOPRIGHT", a, "TOPRIGHT", 1, 1)
  edge.sq[2]:SetPoint("TOPLEFT", b, "BOTTOMLEFT", -1, 0); edge.sq[2]:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 1, -1)
  edge.sq[3]:SetPoint("TOPRIGHT", a, "TOPLEFT", -(rail and lead or 0), 0); edge.sq[3]:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -1, 0)
  edge.sq[4]:SetPoint("TOPLEFT", a, "TOPRIGHT", 0, 0); edge.sq[4]:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 1, 0)
  -- the words
  for _, t in ipairs({ zone, xy, clk.t }) do t:SetFont(t == zone and U.BOLD or U.FONT, t == zone and (corner and 16 or 12) or 11, corner and "OUTLINE" or "") end
  zone:ClearAllPoints(); xy:ClearAllPoints(); clk:ClearAllPoints(); zone:SetWordWrap(false); zone:SetJustifyH("CENTER")
  for _, f in ipairs({ mail, find, night, pull, clk }) do f:SetParent(edge); f:SetFrameLevel(edge:GetFrameLevel() + 6) end
  zoneF:SetParent(bare and top or edge); zoneF:SetFrameLevel(edge:GetFrameLevel() + 6)
  if s == "framed" or bare then
    if bare then for _, f in ipairs({ mail, find, pull }) do f:SetParent(top) end for _, f in ipairs({ night, clk }) do f:SetParent(foot) end end
    at(find, "LEFT", top, 6, 0); at(mail, "LEFT", find, "RIGHT", 6, 0); at(pull, "RIGHT", top, -6, 0); zone:SetPoint("CENTER", top); zone:SetWidth(W - 92)
    xy:SetPoint("LEFT", foot, 7, 0); at(night, "RIGHT", foot, -6, 0); clk:SetPoint("RIGHT", night, "LEFT", -5, 0)
  elseif fiveS then
    zone:SetJustifyH("LEFT"); zone:SetPoint("LEFT", top, 7, 0); zone:SetWidth(W - 74); at(night, "RIGHT", top, -6, 0); at(find, "RIGHT", night, "LEFT", -5, 0); at(mail, "RIGHT", find, "LEFT", -5, 0)
    xy:SetPoint("LEFT", foot, "TOPLEFT", 7, -10); clk:SetPoint("RIGHT", foot, "TOPRIGHT", -7, -10)
    local gap = (W - 12 - 6 * TILE) / 5
    for i = 1, 5 do at(quick[i], "BOTTOMLEFT", foot, 6 + (i - 1) * (TILE + gap), 5) end
    at(pull, "BOTTOMRIGHT", foot, -6 - (TILE - 16) / 2, 5 + (TILE - 16) / 2)
  elseif round then
    zone:SetPoint("TOP", foot, 0, -5); zone:SetWidth(foot:GetWidth() - 54); at(night, "LEFT", foot, 6, 8); at(find, "LEFT", foot, 6, -8); at(mail, "RIGHT", foot, -6, 8); at(pull, "RIGHT", foot, -6, -8)
    xy:SetPoint("RIGHT", foot, "BOTTOM", 10, 11); clk:SetPoint("LEFT", xy, "RIGHT", 6, 0)
  elseif rail then
    at(night, "TOP", top, 0, -8); at(find, "TOP", night, "BOTTOM", 0, -12); at(mail, "TOP", find, "BOTTOM", 0, -12); at(pull, "BOTTOM", top, 0, 8)
    zone:SetJustifyH("LEFT"); zone:SetPoint("LEFT", foot, 7, 0); zone:SetWidth(W + lead - 112); clk:SetPoint("RIGHT", foot, -7, 0); xy:SetPoint("RIGHT", clk, "LEFT", -9, 0)
  else
    zone:SetJustifyH("RIGHT"); zone:SetPoint("TOPRIGHT", foot, -8, -2); zone:SetWidth(W)
    at(pull, "BOTTOMRIGHT", foot, -8, 4); at(night, "RIGHT", pull, "LEFT", -6, 0); at(find, "RIGHT", night, "LEFT", -6, 0); clk:SetPoint("RIGHT", find, "LEFT", -8, 0); xy:SetPoint("RIGHT", clk, "LEFT", -8, 0); at(mail, "RIGHT", xy, "LEFT", -8, 0)
  end
  for i = 1, 5 do quick[i]:SetShown(fiveS and quick[i].it ~= nil) end
  pull.box:SetShown(fiveS or rail); find:SetShown(m.track); night:SetShown(m.night)
  if m.night then daytime() end
end
local function build()
  edge = CreateFrame("Frame", nil, Minimap); edge:SetAllPoints(); edge:SetFrameLevel(Minimap:GetFrameLevel() + 3); edge.sq = U.Edge(edge, "line", 1); edge.ring = U.Pic(edge, "ring", 10, "line", "OVERLAY"); edge.ring:SetPoint("TOPLEFT", -4, 4); edge.ring:SetPoint("BOTTOMRIGHT", 4, -4)
  local function bar() local f = CreateFrame("Frame", nil, edge); f:SetFrameLevel(edge:GetFrameLevel() + 4); f.bg = U.Round(f, "head"); f.bg:SetAllPoints(); f.edge = U.Round(f, "accent", 1, "BORDER", "edge"); f.edge:SetAllPoints(); f.edge:Hide(); f.line = U.Flat(f, "line", 1, "BORDER"); f.words = CreateFrame("Frame", nil, f); f.words:SetAllPoints(); f.words:SetFrameLevel(f:GetFrameLevel() + 1) return f end
  top, foot = bar(), bar()
  zoneF = CreateFrame("Frame", nil, edge); zoneF:SetSize(1, 1); zoneF:SetPoint("CENTER"); zone = U.WorldText(zoneF, 12, "text", true); xy = U.Text(foot.words, 11, "text")
  clk = CreateFrame("Button", nil, edge); clk:SetSize(30, 14); clk.t = U.Text(clk, 11, "text"); clk.t:SetPoint("RIGHT"); U.Hint(clk, "Calendar"); clk:SetScript("OnClick", function() local f = rawget(_G, "ToggleCalendar"); if f and not InCombatLockdown() then f() end end)
  night = small("moon"); find = small("find", "Tracking", tracking)
  mail = small("mail"); U.Wear(mail.pic, "gold", 1, "tint"); mail:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:AddLine("You have mail", 1, 0.82, 0); for _, n in ipairs({ GetLatestThreeSenders() }) do if P(n) then GameTooltip:AddLine(n, 1, 1, 1) end end GameTooltip:Show() end); mail:SetScript("OnLeave", function() GameTooltip:Hide() end)
  pull = small("drawer", "Junk Drawer", function(_, b) local j = junk(); if b == "RightButton" and j and j.ShowButtonBox then j:ShowButtonBox() else M.Open() end end); pull:RegisterForClicks("LeftButtonUp", "RightButtonUp"); pull.hintB = "Click: open or shut. Right-click: sort the buttons and put them in groups."
  pull.box = U.Round(pull, "accent", 1, "BACKGROUND", "edge"); pull.box:SetPoint("CENTER"); pull.box:SetSize(TILE, TILE)
  for i = 1, 5 do quick[i] = tile(edge); quick[i]:SetFrameLevel(edge:GetFrameLevel() + 6); quick[i]:Hide() end
  D = CreateFrame("Frame", nil, edge); D:SetFrameStrata("HIGH"); D.bg = U.Round(D, "panel", 0.97); D.bg:SetAllPoints(); D.edge = U.Round(D, "accent", 1, "BORDER", "edge"); D.edge:SetAllPoints(); D:Hide()
  D.none = U.Text(D, 11, "soft"); D.none:SetPoint("TOPLEFT", 8, -8); D.none:SetWidth(120); D.none:SetWordWrap(true)
  holder = CreateFrame("Frame", nil, UIParent); holder:SetSize(140, 140); local x, y = A.Spot(Minimap); A:Piece("map", holder, "Minimap", x or 860, y or 440, { on = function() return on == true end, placed = function(px, py, mine) if edge then place(px, py, mine or M.Corner()) end end })
  local old = rawget(_G, "GetMinimapShape"); function GetMinimapShape() if on and A.db.map.style ~= "round" then return "SQUARE" end return old and old() or "ROUND" end
  M.gameWheel = Minimap:GetScript("OnMouseWheel") ~= nil          -- (the game zooms by itself: then we only zoom back)
  local function wheel(_, d) if not (on and A.db.map.wheel) then return end if not M.gameWheel then Minimap:SetZoom(A.Clamp((Minimap:GetZoom() or 0) + (d > 0 and 1 or -1), 0, (Minimap:GetZoomLevels() or 6) - 1)) end back = A.db.map.back > 0 and GetTime() + A.db.map.back or nil end
  if M.gameWheel then Minimap:HookScript("OnMouseWheel", wheel) else Minimap:SetScript("OnMouseWheel", wheel) end
  -- (the game gives the map its own shape again when "rotate the minimap" is switched)
  local c = rawget(_G, "MinimapCluster"); if type(c) == "table" and type(c.UpdateMinimapConfig) == "function" then hooksecurefunc(c, "UpdateMinimapConfig", function() if on then mask() end end) end
end
local watch
function M.Refresh()
  local m = A.db.map
  if m.shape then if m.shape == "round" and m.style == "five" then m.style = "round" end m.shape = nil end          -- (0.1.2 had only square and round)
  if not M.ABOUT[m.style] then m.style = "five" end
  local yes = A:Live() and m.on and M.Rests() == nil
  if not yes then
    if on then
      M.Open(false, true); on = false; hide(false); edge:Hide(); clock = A:Stop(clock); watch = A:Stop(watch)
      Minimap:SetMaskTexture(ROUND)
      if not M.gameWheel then Minimap:EnableMouseWheel(false) end place(nil, nil, false)
      local j = junk(); if M.jbutton then M.jbutton:SetShown(not (j and has(j.db.global, "minimap") and j.db.global.minimap.hide)); M.jbutton = nil end
    end
    return
  end
  if not edge then build() end
  local fresh = not on
  on = true
  if not M.gameWheel then Minimap:EnableMouseWheel(m.wheel) end
  if want then M.Open(false, true) end
  edge:Show(); hide(true); holder:SetSize(Minimap:GetWidth() or 140, Minimap:GetHeight() or 140)
  M.Collect(); if fresh then choose() end
  dress(); fill()
  if m.style == "bare" then p = 0; show(0); over, off, held, mine = 0, 0, nil, nil; watch = watch or A:Every(0.1, hover) else watch = A:Stop(watch) end
  words(); post(); clock = clock or A:Every(0.5, tick); tick()
  again()
end
for _, e in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA" }) do A:On(e, function() if on then words() end end) end
A:On("UPDATE_PENDING_MAIL", function() if on then post() end end)
A:On("DIEL_CYCLE_CHANGED", function() if on and A.db.map.night then daytime() end end)
A:On("EDIT_MODE_LAYOUTS_UPDATED", function() C_Timer.After(0.2, function() if on then first = nil; again() end end) end)
-- (addons make their buttons at different moments after the start)
A:On("PLAYER_ENTERING_WORLD", function() for _, s in ipairs({ 1, 7, 20 }) do C_Timer.After(s, function() if on then if s == 1 then again(); words() else settled = true end M.Collect(); if s > 1 then choose() end if not want then fill(); if A.db.map.style == "bare" then show(0) end end post() end end) end end)
M.view = function() return edge, zone, xy, on, { D = D, tiles = tiles, quick = quick, slots = slots, pull = pull, top = top, foot = foot, mail = mail, night = night, find = find, items = items, way = way, p = p, five = five, clk = clk } end
