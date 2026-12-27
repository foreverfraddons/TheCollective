-- The minimap: the game's own, in our shape and with a little text. Its buttons stay the game's.
local _, A = ...
local U = A.UI
local P = A.Plain
local M = {}
A.Map = M
local edge, zone, info, holder, clock, back, on
local ART = { "MinimapBorder", "MinimapBorderTop", "MinimapCompassTexture", "MinimapNorthTag", "MinimapZoneTextButton", "MinimapZoomIn", "MinimapZoomOut" }
function M.Rival() if C_AddOns.IsAddOnLoaded("EllesmereUIMinimap") then return "EllesmereUI" end if A.CC("mmSkin.on") then return "Command Center" end end
function M.Rests() return not A.db.map.anyway and M.Rival() or nil end
local function parts() local o = {}; local c = rawget(_G, "MinimapCluster"); if type(c) == "table" then for _, k in ipairs({ "BorderTop", "ZoneTextButton" }) do if type(c[k]) == "table" then o[#o + 1] = c[k] end end end for _, k in ipairs({ "ZoomIn", "ZoomOut" }) do if type(Minimap[k]) == "table" then o[#o + 1] = Minimap[k] end end return o end
local function hide(want) A.Veil(ART, want); A.Veil(parts(), want) end
local function words()
  local m = A.db.map
  zone:SetText(m.zone and (P(GetMinimapZoneText()) or "") or "")
  local pvp = C_PvP and C_PvP.GetZonePVPInfo and P(C_PvP.GetZonePVPInfo()); U.Wear(zone, pvp == "hostile" and "bad" or pvp == "friendly" and "good" or pvp == "contested" and "gold" or "text")
end
local function tick()
  local m, t = A.db.map, {}
  if m.coords then local id = C_Map.GetBestMapForUnit("player"); local p = id and C_Map.GetPlayerMapPosition(id, "player"); if p then local x, y = p:GetXY(); if not A.Secret(x) and x then t[1] = ("%.1f, %.1f"):format(x * 100, y * 100) end end end
  if m.clock then t[#t + 1] = date(m.h24 and "%H:%M" or "%I:%M") end
  info:SetText(table.concat(t, "    "))
  if back and GetTime() > back then back = nil; Minimap:SetZoom(0) end
end
-- moved only if you moved it (or tied it): otherwise the game's own edit mode has the say. Its own anchor is kept, to go back to.
local first
local function place(x, y, mine)
  if not holder then return end
  mine = mine and on == true
  if not mine and not first then return end
  A:Safe("map", function()
    local c = rawget(_G, "MinimapCluster"); if type(c) ~= "table" then c = Minimap end
    -- (the edit mode wraps these two and would take note of us: the plain ones are underneath)
    local clear, set = c.ClearAllPointsBase or c.ClearAllPoints, c.SetPointBase or c.SetPoint
    if not mine then clear(c); set(c, unpack(first)); first = nil return end
    if not first then local p = { c:GetPoint(1) }; first = p[1] and p or { "TOPRIGHT", UIParent, "TOPRIGHT", 0, 0 } end
    local mx, my = A.Spot(Minimap); local cx, cy = A.Spot(c); if not (mx and cx) then return end
    local s = (c:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
    clear(c); set(c, "CENTER", UIParent, "CENTER", (x + cx - mx) / s, (y + cy - my) / s)
  end)
end
local function again() if holder then if not A.db.pos.map and not A.db.ties.map then place(nil, nil, false); local x, y = A.Spot(Minimap); if x then A.pieces.map.x, A.pieces.map.y = x, y end end A:Place("map") end end
function M.Refresh()
  local m = A.db.map
  local want = A:Live() and m.on and M.Rests() == nil
  if not want then if on then on = false; hide(false); edge:Hide(); clock = A:Stop(clock); Minimap:SetMaskTexture("Textures\\MinimapMask"); if not M.gameWheel then Minimap:EnableMouseWheel(false) end place(nil, nil, false) end return end
  if not edge then
    edge = CreateFrame("Frame", nil, Minimap); edge:SetAllPoints(); edge:SetFrameLevel(Minimap:GetFrameLevel() + 3); edge.sq = U.Edge(edge, "line", 2); edge.ring = U.Pic(edge, "ring", 10, "line", "OVERLAY"); edge.ring:SetPoint("TOPLEFT", -4, 4); edge.ring:SetPoint("BOTTOMRIGHT", 4, -4)
    zone = U.WorldText(edge, 12, "text", true); info = U.WorldText(edge, 11, "text")
    holder = CreateFrame("Frame", nil, UIParent); holder:SetSize(140, 140); local x, y = A.Spot(Minimap); A:Piece("map", holder, "Minimap", x or 860, y or 440, { on = function() return on == true end, placed = function(px, py, mine) if edge then place(px, py, mine) end end })
    local old = rawget(_G, "GetMinimapShape"); function GetMinimapShape() if on and A.db.map.shape == "square" then return "SQUARE" end return old and old() or "ROUND" end
    M.gameWheel = Minimap:GetScript("OnMouseWheel") ~= nil          -- (the game zooms by itself: then we only zoom back)
    local function wheel(_, d) if not (on and A.db.map.wheel) then return end if not M.gameWheel then Minimap:SetZoom(A.Clamp((Minimap:GetZoom() or 0) + (d > 0 and 1 or -1), 0, (Minimap:GetZoomLevels() or 6) - 1)) end back = A.db.map.back > 0 and GetTime() + A.db.map.back or nil end
    if M.gameWheel then Minimap:HookScript("OnMouseWheel", wheel) else Minimap:SetScript("OnMouseWheel", wheel) end
  end
  on = true
  local sq = m.shape == "square"
  Minimap:SetMaskTexture(sq and "Interface\\Buttons\\WHITE8X8" or "Textures\\MinimapMask"); if not M.gameWheel then Minimap:EnableMouseWheel(m.wheel) end
  for i = 1, 4 do edge.sq[i]:SetShown(sq) end edge.ring:SetShown(not sq); edge.sq:Key(m.accent and "accent" or "line"); U.Wear(edge.ring, m.accent and "accent" or "line"); edge:Show()
  zone:ClearAllPoints(); info:ClearAllPoints()
  if m.words == "in" then zone:SetPoint("TOP", 0, -5); info:SetPoint("BOTTOM", 0, 5) else zone:SetPoint("BOTTOM", edge, "TOP", 0, 5); info:SetPoint("TOP", edge, "BOTTOM", 0, -5) end
  zone:SetWidth((Minimap:GetWidth() or 140) + 30); zone:SetWordWrap(false)
  hide(m.plain); holder:SetSize(Minimap:GetWidth() or 140, Minimap:GetHeight() or 140);
  words(); if m.coords or m.clock or m.wheel then clock = clock or A:Every(0.5, tick); tick() else clock = A:Stop(clock); info:SetText("") end
  again()
end
for _, e in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA" }) do A:On(e, function() if on then words() end end) end
A:On("EDIT_MODE_LAYOUTS_UPDATED", function() C_Timer.After(0.2, function() if on then first = nil; again() end end) end)
A:On("PLAYER_ENTERING_WORLD", function() C_Timer.After(1, function() if on then again(); words() end end) end)
M.view = function() return edge, zone, info, on end
