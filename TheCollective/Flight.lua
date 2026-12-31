-- The flight timer: every flight, with the time that is left. Times come from flights you took and from ForeverDB, when it is there.
local _, A = ...
local U = A.UI
local P = A.Plain
local T = {}
A.Flight = T
local bar, job, now, from
local function build()
  bar = U.Panel(UIParent, "bg", "line", 0.9); bar:SetSize(300, 44); bar:SetFrameStrata("MEDIUM"); bar.t = U.Text(bar, 13, "accent", true); bar.t:SetPoint("TOPLEFT", 12, -8); bar.t:SetPoint("RIGHT", -70, 0); bar.t:SetWordWrap(false); bar.n = U.Text(bar, 14, "text", true); bar.n:SetPoint("TOPRIGHT", -12, -7)
  bar.b = U.Bar(bar, "accent", 0.6); bar.b:SetPoint("BOTTOMLEFT", 12, 9); bar.b:SetPoint("BOTTOMRIGHT", -12, 9); bar.b:SetHeight(6); bar:Hide()
  A:Piece("flight", bar, "Flight timer", 0, 400, { on = function() return A.db.flight.on end })
end
local function short(n) return type(n) == "string" and (n:match("^(.-),") or n) or "?" end
-- where each stop is called what: name and number
local function nodes()
  local o = {}
  local id = GetTaxiMapID and P(GetTaxiMapID())
  local list = id and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes(id) or {}
  for _, n in ipairs(list) do if n.slotIndex and P(n.name) then o[n.slotIndex] = { name = n.name, id = n.nodeID, here = n.state == 0 } end end
  if not next(o) then for i = 1, NumTaxiNodes() do local n = P(TaxiNodeName(i)); if n then o[i] = { name = n, here = P(TaxiNodeGetType(i)) == "CURRENT" } end end end
  return o
end
function T.Time(a, b)
  local own = A.sv.global.flights[a.name .. ">" .. b.name]
  if tonumber(own) then return own, true end
  local db = rawget(_G, "ForeverDB"); local k = a.id and b.id and a.id .. ">" .. b.id
  if type(db) == "table" and k then
    local m = type(db.ftime) == "table" and db.ftime[k]; if type(m) == "number" and m > 0 then return m, true end
    m = type(db.ftimeEst) == "table" and db.ftimeEst[k]; if type(m) == "number" and m > 0 then return m, false end
  end
end
local function draw()
  local t = GetTime() - now.start
  if now.secs then
    local left = now.secs - t
    bar.b:SetValue(A.Clamp(t / now.secs, 0, 1)); bar.n:SetText(left > 0 and (now.exact and "" or "about ") .. U.Time(left) or "landing")
  else bar.b:SetValue(1); bar.n:SetText(U.Time(t)) end
end
local function land(took)
  if took and now.from and now.air and took >= 5 and took <= 1800 and not now.early then
    A.sv.global.flights[now.from.name .. ">" .. now.to.name] = A.Round(took)
  end
  now = nil; job = A:Stop(job); if bar then bar:Hide() end
end
local function step()
  local up = UnitOnTaxi("player")
  if up then now.air = true elseif now.air then land(GetTime() - now.start) return elseif GetTime() - now.start > 8 then land() return end
  -- (asked every time: its ring can come and go in the air. We go on timing the flight either way)
  if up and not A.arranging then bar:SetShown(not (A.db.flight.rest and T.ArrowShows())) end
  if bar:IsShown() then draw() end
end
-- is EverArrow showing this flight with its time right now? (its bar, its ring or its card, whichever is picked there)
local THEIRS = { "EverArrowPanelBar", "EverArrowPanelDial" }
function T.ArrowShows()
  local e = rawget(_G, "EverArrow"); local g = type(e) == "table" and e.Guide
  local f = type(g) == "table" and type(g.Flight) == "function" and A.Try(g.Flight)
  if type(f) ~= "table" or not f.start then return false end
  for _, n in ipairs(THEIRS) do local w = rawget(_G, n); if type(w) == "table" and w.IsVisible and w:IsVisible() then return true end end
  local card = rawget(_G, "EverArrowGuide"); local b = type(card) == "table" and card.bar
  return type(b) == "table" and b.IsVisible ~= nil and b:IsVisible() and true or false
end
function T.Off(slot)
  if not A:Live() or not A.db.flight.on then return end
  local l = nodes(); local to = l[slot]
  if not to then return end
  for _, n in pairs(l) do if n.here then from = n end end
  now = { to = to, from = from, start = GetTime() }
  if from then now.secs, now.exact = T.Time(from, to) end
  bar.t:SetText("To " .. short(to.name)); job = job or A:Every(0.25, step)
end
function T.Start() build(); if TakeTaxiNode then hooksecurefunc("TakeTaxiNode", function(slot) A.Try(T.Off, slot) end) end if TaxiRequestEarlyLanding then hooksecurefunc("TaxiRequestEarlyLanding", function() if now then now.early = true end end) end end
function T.Example(on) if on and A.db.flight.on then bar.t:SetText("To Menethil Harbor"); bar.n:SetText("2:41"); bar.b:SetValue(0.4); bar:Show() elseif not now then bar:Hide() else bar.t:SetText("To " .. short(now.to.name)); draw() end end
function T.Stop() now = nil; job = A:Stop(job); if bar then bar:Hide() end end
T.view = function() return bar, now end
