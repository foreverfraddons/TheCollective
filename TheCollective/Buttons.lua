-- The game's menu buttons and bags: one place to choose what becomes of them. Three choices belong to other addons of ours (Fresh Paint, Tidbits, Shelf Life); the round button and "gone" live here.
local _, A = ...
local U, S, M, hub = A.UI, A.S, A.M, A.hub
local P = A.Plain
local N = {}
S.N = N
-- id, name, whose, what it does for the buttons, and for the bags
N.PLACES = {
  { "game", "The game's own", nil, "As the game has them, nothing changed.", "As the game has them, nothing changed." },
  { "row", "Slim row", "freshpaint", "The same buttons in our look, in a row, two rows or upright. Move it in the Layout Editor.", "One bag with its free places, the four bags and the key ring, as a piece you can move in the Layout Editor." },
  { "bar", "In the data bar", "tidbits", "A small word, Menu, on your data bar. Click it and all of them open, with their keys.", "Your free places stand on the data bar. A click opens your bags." },
  { "dock", "In the dock", "shelflife", "The ones you use stand in the dock and grow under the mouse. The others are behind the last icon.", "A bag with its free places stands in the dock." },
  { "round", "One round button", nil, "One button, anywhere you like. Point at it and all of them fan out around it, also in a fight.", "Your bags fan out around the button too, and a right-click on it opens your backpack." },
  { "gone", "Gone", nil, "Nothing on your screen. Every key still opens what it did.", "Nothing on your screen. Your bag key still opens them." },
  { "edge", "Until I need them", nil, "Gone, until you push the mouse against the bottom of the screen.", "Gone, until you push the mouse against the bottom of the screen." },
}
local by = {}
for _, p in ipairs(N.PLACES) do by[p[1]] = p end
function N.Owner(id) local s = by[id] and by[id][3]; return s and hub.addons[s] or nil, s end
function N.Can(id) local a, s = N.Owner(id); return s == nil or a ~= nil and a.db ~= nil and a:Live() end
-- what is true now: a choice whose addon is off counts as the game's own, until it is on again
function N.Now(which) local id = A.db.buttons[which]; if not by[id] then id = "game" end return A:Live() and N.Can(id) and id or "game" end

-- ---------------------------------------------------------------- the round button
local hold, btn, ring, air, watch
local fan, dir, p = {}, 0, 0
-- places for n buttons round the point cx, cy (from the middle of the screen): circle after circle, only where the screen is
local function spots(n, cx, cy, size, gap, first)
  local sw, sh = UIParent:GetWidth() / 2 - size / 2 - 2, UIParent:GetHeight() / 2 - size / 2 - 2
  local o, r, step = {}, first / 2 + gap + size / 2, size + gap
  for _ = 1, 12 do
    if #o >= n then break end
    local best, run
    for i = 0, 720 do
      local a = math.rad(90 - i); local x, y = r * math.cos(a), r * math.sin(a)
      if i < 720 and math.abs(cx + x) <= sw and math.abs(cy + y) <= sh then run = run or { i, i }; run[2] = i; if run[2] - run[1] >= 359 then best = { run[1], run[1] + 360, true } break end
      elseif run then if not best or run[2] - run[1] > best[2] - best[1] then best = run end run = nil end
    end
    if best then
      local need = math.deg(2 * math.asin(math.min(1, step / 2 / r))); local len = best[2] - best[1]
      local k = math.min(n - #o, best[3] and math.floor(360 / need) or math.floor(len / need) + 1)
      for q = 1, k do local at = best[3] and best[1] + 360 * (q - 1) / k or k == 1 and best[1] + len / 2 or best[1] + math.min(len, need * 1.25 * (k - 1)) * (q - 1) / (k - 1) + math.max(0, len - need * 1.25 * (k - 1)) / 2; local a = math.rad(90 - at); o[#o + 1] = { r * math.cos(a), r * math.sin(a) } end
    end
    r = r + step
  end
  return o
end
N.Spots = spots
local function show() local e = 1 - (1 - p) ^ 3; for _, b in ipairs(fan.now or {}) do local s = b.spot; b.v:ClearAllPoints(); b.v:SetPoint("CENTER", btn, "CENTER", s[1] * e, s[2] * e); b.v:SetAlpha(e) end air:SetShown(p > 0 or dir > 0) end
local function step(_, dt) p = A.Clamp(p + dir * dt / 0.22, 0, 1); show(); if p <= 0 or p >= 1 then dir = 0; air:SetScript("OnUpdate", nil); if p <= 0 then air:Hide() end end end
local function go(d) dir = d; if not A.db.buttons.anim then p = d > 0 and 1 or 0; show() return end air:Show(); air:SetScript("OnUpdate", step) end
local function say() if not btn then return end btn.v.n:SetText(N.Now("bags") == "round" and tostring(M.Free()) or "") end
local function build()
  if hold then return end
  hold = CreateFrame("Frame", "TheCollectiveMenuHold", UIParent, "SecureHandlerBaseTemplate"); hold:SetFrameStrata("MEDIUM"); hold:SetSize(44, 44); hold:EnableMouse(false)
  btn = M.New(hold, "TheCollectiveMenuButton", nil, "SecureHandlerEnterLeaveTemplate"); btn:SetPoint("CENTER"); btn.tipName = "Menu"; btn.tipMore = function() return N.Now("bags") == "round" and "Click for the game menu, right-click for your bags. " .. M.Free() .. " places free." or "Click for the game menu, right-click for your bags." end
  btn.v.bg:Hide(); btn.v.edge:Hide(); btn.v.disc = U.Pic(btn.v, "dot", 44, "bg", "BACKGROUND"); btn.v.disc:SetAllPoints(); btn.v.rim = U.Pic(btn.v, "ring", 44, "accent", "BORDER"); btn.v.rim:SetAllPoints(); for i = 1, 2 do U.Shape(btn.light[i], nil); btn.light[i]:SetTexture(U.M .. (i == 1 and "dot" or "ring")) end
  M.Sign(btn.v.pic, "menu"); U.Wear(btn.v.pic, "accent", 1, "tint")
  ring = CreateFrame("Frame", "TheCollectiveMenuRing", btn, "SecureHandlerBaseTemplate"); ring:SetFrameStrata("DIALOG"); ring:EnableMouse(false); ring:SetPoint("CENTER"); ring:Hide()
  btn:SetFrameRef("ring", ring)
  -- (runs on the game's side, so the buttons may come out in a fight too)
  btn:SetAttribute("_onenter", [[ local r = self:GetFrameRef("ring") r:Show() r:RegisterAutoHide(0.35) r:AddToAutoHide(self) ]])
  air = CreateFrame("Frame", nil, UIParent); air:SetFrameStrata("DIALOG"); air:SetFrameLevel(ring:GetFrameLevel() + 20); air:EnableMouse(false); air:SetAllPoints(UIParent); air:Hide()
  ring:SetScript("OnShow", function() go(1) end); ring:SetScript("OnHide", function() go(-1) end)
  A:Piece("round", hold, "Menu button", 900, -470, { size = "buttons.size", on = function() return N.Now("menu") == "round" or N.Now("bags") == "round" end, placed = function() if N.Fan then N.Fan() end end })
end
local function near() local a = (A.db.buttons.rest >= 1 or A.arranging or p > 0 or btn:IsMouseOver(8, -8, -8, 8)) and 1 or A.db.buttons.rest; if hold.a ~= a then hold.a = a; hold:SetAlpha(a) end end
local function fanButton(key, make) local b = fan[key]; if not b then b = make(); fan[key] = b; b.v:SetParent(air) end return b end
-- where they come out: known before, because nothing protected may move in a fight
function N.Fan()
  if not hold or InCombatLockdown() then return end
  local d, use = A.db.buttons, {}
  if N.Now("menu") == "round" then for _, x in ipairs(M.List()) do local b = fanButton(x.id, function() return M.New(ring, "TheCollectiveMenu_" .. x.id) end); M.Set(b, x); use[#use + 1] = b end end
  if N.Now("bags") == "round" then for _, k in ipairs({ 0, 1, 2, 3, 4, "key" }) do if k ~= "key" or rawget(_G, "KeyRingButton") and KeyRingButton:IsShown() then local b = fanButton(k, function() return M.Bag(ring, "TheCollectiveBag_" .. k, k) end); M.Press(b, b.global); use[#use + 1] = b end end end
  local cx, cy = A.Spot(hold); cx, cy = cx or 0, cy or 0
  local at, s = spots(#use, cx, cy, d.item, d.gap, d.size), d.item
  for k, b in pairs(fan) do if k ~= "now" then b:Hide(); b.v:Hide() end end
  local l, r, t, u = -d.size / 2, d.size / 2, d.size / 2, -d.size / 2
  for i = #use, 1, -1 do local b, q = use[i], at[i]; if q then b.spot = q; M.Size(b, s, s); b.v:SetSize(s, s); b:ClearAllPoints(); b:SetPoint("CENTER", btn, "CENTER", q[1], q[2]); b:Show(); b.v:Show(); l, r, t, u = math.min(l, q[1] - s / 2), math.max(r, q[1] + s / 2), math.max(t, q[2] + s / 2), math.min(u, q[2] - s / 2); M.Paint(b) else table.remove(use, i) end end
  ring:ClearAllPoints(); ring:SetPoint("BOTTOMLEFT", btn, "CENTER", l, u); ring:SetSize(r - l, t - u)          -- (as big as all of them together: leaving it folds them in)
  fan.now = use; show()
end
local function round(on)
  if on and not hold and InCombatLockdown() then A:Safe("round", N.Refresh) return end
  if on then build() elseif not hold then return end
  A:Safe("round", function()
    local d = A.db.buttons
    if on then
      hold:SetSize(d.size, d.size); M.Size(btn, d.size, d.size, 0.5); btn.v.n:SetFont(U.BOLD, math.max(9, math.floor(d.size * 0.27)), "OUTLINE")
      btn.gameMenu = true; btn:SetAttribute("type2", "click"); btn:SetAttribute("clickbutton2", rawget(_G, "MainMenuBarBackpackButton"))
      A:Place("round"); A:Fit(btn.v, "round")
    else ring:Hide() end
    hold:SetShown(on)
  end)
  say(); hold.a = nil
  if on and A.db.buttons.rest < 1 then watch = watch or A:Every(0.12, near) else watch = A:Stop(watch) end near()
end
A:On("BAG_UPDATE_DELAYED", say)
function N.view() return hold, btn, ring, fan, air end

-- ---------------------------------------------------------------- gone until the mouse is at the bottom of the screen: only see-through, so it works in a fight
local FRAMES = { menu = "MicroMenuContainer", bags = "BagsBar" }
local job, left, seen = nil, 0, {}
local function sees(on) for k, n in pairs(FRAMES) do local f = rawget(_G, n); if type(f) == "table" and f.SetAlpha then local mine = N.Now(k) == "edge"; if mine or seen[k] then local a = (on or not mine) and 1 or 0; if seen[k] ~= a then f:SetAlpha(a) end seen[k] = mine and a or nil end end end end
local function look(dt)
  local _, y = GetCursorPosition(); local ed = rawget(_G, "EditModeManagerFrame"); local on = y <= 4 or type(ed) == "table" and ed:IsShown()
  for k, n in pairs(FRAMES) do local f = rawget(_G, n); if N.Now(k) == "edge" and type(f) == "table" and f:IsVisible() and f:IsMouseOver() then on = true end end
  if on then left = 0.8 else left = left - (dt or 0.1) end
  sees(left > 0)
end

-- ---------------------------------------------------------------- the choice reaches everybody
local function tell(slug, path, v) local a = hub.addons[slug]; if a and a.db and a:Get(path) ~= v then a:Set(path, v) end end
-- chosen just now: it has to be there to be seen
function N.Bring(which)
  local id = N.Now(which); local a = N.Owner(id)
  if id == "bar" and a and a.PutBlock then
    local on; for _, b in ipairs(a.db.bars) do for _, g in ipairs({ "left", "mid", "right" }) do for _, x in ipairs(b[g] or {}) do if x == which then on = true end end end end
    if not on then a.PutBlock(which, "right") end
  elseif id == "dock" and a and a.Put then
    local have = {}; for _, e in ipairs(a.db.list) do if e.k == "game" then have[e.id] = true end end
    for _, k in ipairs(which == "bags" and { "bags" } or { "rest" }) do if not have[k] and not a.Put({ k = "game", id = k }) then return false end end
  end
end
-- another layout or profile may have come without the word on the bar or the icon in the dock: it goes back, or there would be no menu at all
function N.BringAll() A:Safe("bringall", function() for _, w in ipairs({ "menu", "bags" }) do if N.Bring(w) == false then A.db.buttons[w] = "game" end end N.Refresh() end) end
function N.Refresh()
  if not A.db then return end
  local m, b = N.Now("menu"), N.Now("bags")
  if A:Live() then
    tell("freshpaint", "row.menu", m == "row"); tell("freshpaint", "row.bags", b == "row")
    for slug, id in pairs({ tidbits = "bar", shelflife = "dock" }) do tell(slug, "put.menu", m == id); tell(slug, "put.bags", b == id) end
  end
  M.Quiet("menu", m == "round" or m == "gone"); M.Quiet("bags", b == "round" or b == "gone")
  round(m == "round" or b == "round")
  if m == "edge" or b == "edge" then left = 0; job = job or A:Every(0.1, look); look(0) else job = A:Stop(job); sees(true) end
end
local due
function N.Later() if due then return end due = true; C_Timer.After(0.05, function() due = nil; A.Try(N.Refresh) end) end
hub.onMenu = N.Later
function N.Choose(which, id)
  if not N.Can(id) then local _, s = N.Owner(id); A:Print("that needs " .. (S.OWN and S.OWN[s] or s) .. ", which is off or not installed."); return false end
  A:Set("buttons." .. which, id); N.Refresh(); A:Safe("bring" .. which, function() if N.Bring(which) == false then A:Set("buttons." .. which, "game"); N.Refresh() end end); return true
end
-- what one of our addons did on its own before, or the action bars hid, comes along once in every profile
function N.Adopt()
  local d = A.db.buttons; if d.took then return end d.took = true
  local function at(slug, path) local a = hub.addons[slug]; return a and a.db and a.db.on and not a.held and a:Get(path) or false end
  for _, w in ipairs({ "menu", "bags" }) do if d[w] == "game" then d[w] = at("freshpaint", "row." .. w) and "row" or at("tidbits", "put." .. w) and "bar" or at("shelflife", "put." .. w) and "dock" or at("keyline", "hideMenu") and "gone" or "game" end end
end
function N.Start()
  N.Adopt()
  N.Refresh(); C_Timer.After(2, N.Later)
end
for _, e in ipairs({ "SCREEN", "PROFILE" }) do A:Listen(e, function() if A.db and A:Live() then C_Timer.After(0.3, function() if A:Live() then N.Adopt(); N.BringAll() end end) end end) end
for _, e in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD" }) do A:On(e, function() C_Timer.After(1.5, function() if A:Live() then N.Refresh() end end) end) end

-- ---------------------------------------------------------------- settings: a small drawing for every choice
S.OWN = { freshpaint = "Fresh Paint", tidbits = "Tidbits", shelflife = "Shelf Life" }
local SIGNS = { "you", "book", "talent", "quest", "guild", "horse", "menu" }
local function drawn(row, which)
  local c = U.Button(row, "", 160, function() end, 74); c.text:Hide(); c.s = {}
  c.t = U.Text(c, 13); c.t:SetPoint("BOTTOMLEFT", 10, 8); c.t:SetPoint("RIGHT", -8, 0); c.t:SetWordWrap(false); c.box = CreateFrame("Frame", nil, c); c.box:SetPoint("TOPLEFT", 8, -7); c.box:SetPoint("TOPRIGHT", -8, -7); c.box:SetHeight(36); c.box:EnableMouse(false)
  c.back = U.Round(c.box, "bg", 1); c.back:SetAllPoints(); c.line = U.Flat(c.box, "head", 1, "BORDER"); c.big = U.Pic(c.box, "dot", 18, "chosen", "BORDER"); c.word = U.Text(c.box, 11, "gold"); c.arrow = U.Text(c.box, 11, "accent")
  local function sign(i, n, x, y, size, key, a) local t = c.s[i] or c.box:CreateTexture(nil, "ARTWORK"); c.s[i] = t; M.Sign(t, n); U.Wear(t, key, a or 1, "tint"); t:SetSize(size, size); t:ClearAllPoints(); t:SetPoint("CENTER", x, y); t:Show() end
  function c:Fill(q)
    local id, can = q[1], N.Can(q[1]); c.id = id
    for _, t in ipairs(c.s) do t:Hide() end c.line:Hide(); c.big:Hide(); c.word:Hide(); c.arrow:Hide()
    local n = which == "bags" and 4 or 7; local function what(i) return which == "bags" and "bag" or SIGNS[i] end
    if id == "game" then for i = 1, n do sign(i, what(i), (i - (n + 1) / 2) * 15, -6, 13, "f0c060") end
    elseif id == "row" then for i = 1, n do sign(i, what(i), (i - (n + 1) / 2) * 16, 0, 12, "cfc4b8") end
    elseif id == "bar" then c.line:Show(); c.line:ClearAllPoints(); c.line:SetPoint("BOTTOMLEFT", 2, 2); c.line:SetPoint("BOTTOMRIGHT", -2, 2); c.line:SetHeight(13); c.word:Show(); c.word:ClearAllPoints(); c.word:SetPoint("BOTTOMRIGHT", -7, 3); c.word:SetText(which == "bags" and "23 free" or "Menu"); if which == "bags" then sign(1, "bag", 14, -10, 10, "accent") else for i = 1, 4 do sign(i, SIGNS[i], 22 + (i - 1) % 2 * 16, i > 2 and 0 or 11, 9, "accent") end end
    elseif id == "dock" then c.line:Show(); c.line:ClearAllPoints(); c.line:SetPoint("BOTTOM", 0, 3); c.line:SetSize(100, 14); for i = 1, 5 do local big = ({ 13, 18, 24, 18, 13 })[i]; sign(i, which == "bags" and (i == 3 and "bag" or SIGNS[i]) or SIGNS[i], (i - 3) * 20, -12 + big / 2, big, i == 3 and "gold" or "cfc4b8", which == "bags" and i ~= 3 and 0.4 or 1) end
    elseif id == "round" then c.big:Show(); c.big:ClearAllPoints(); c.big:SetPoint("CENTER", 0, -9); sign(1, "menu", 0, -9, 9, "accent"); for i = 1, which == "bags" and 4 or 6 do local k = which == "bags" and 4 or 6; local a = math.rad(180 - (i - 1) * 180 / (k - 1)); sign(i + 1, what(i), math.cos(a) * 44, math.sin(a) * 20 - 8, 11, "cfc4b8") end
    elseif id == "gone" then for i = 1, n do sign(i, what(i), (i - (n + 1) / 2) * 15, -6, 13, "soft", 0.18) end
    else for i = 1, n do sign(i, what(i), (i - (n + 1) / 2) * 15, 4, 12, "cfc4b8", 0.55) end c.line:Show(); c.line:ClearAllPoints(); c.line:SetPoint("BOTTOMLEFT", 2, 1); c.line:SetPoint("BOTTOMRIGHT", -2, 1); c.line:SetHeight(2); U.Wear(c.line, "accent") end
    if id ~= "edge" then U.Wear(c.line, "head") end
    c:SetAlpha(can and 1 or 0.45); c.t:SetText(q[2]); local on = N.Now(which) == id; c:Mark(on); U.Wear(c.t, on and "gold" or "text"); U.Hint(c, q[2], (which == "bags" and q[5] or q[4]) .. (can and "" or " Needs " .. (S.OWN[q[3]] or "") .. ", which is off or not installed.")) end
  c:SetScript("OnClick", function() N.Choose(which, c.id); S.Read() end)
  return c
end
local function tiles(which) return function(row) return S.Grid(row, N.PLACES, 150, 74, function(r) return drawn(r, which) end) end end
local function about(which) return function() local q = by[N.Now(which)]; local w = A.db.buttons[which]; return (which == "bags" and q[5] or q[4]) .. (w ~= q[1] and by[w] and " |cfff0c060(You chose " .. by[w][2] .. ", but " .. (S.OWN[by[w][3]] or "its addon") .. " is off now.)|r" or "") end end
local function is(id) return function() return N.Now("menu") == id or N.Now("bags") == id end end
local ROUND = { { "slider", "buttons.size", "Size of the round button", 26, 90, 1, show = is("round") }, { "slider", "buttons.item", "Size of what comes out", 20, 60, 1, show = is("round") }, { "slider", "buttons.gap", "Space between", 2, 24, 1, show = is("round") }, { "slider", "buttons.rest", "Strength when the mouse is away", 0.05, 1, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end, show = is("round") }, { "toggle", "buttons.anim", "They slide out", hint = "Off: they are simply there.", show = is("round") } }
function N.Rows()
  local o = { { "text", "What becomes of the game's menu buttons and bags. You can change it any time, it works at once." }, { "head", "Menu buttons" }, { "custom", 170, tiles("menu") }, { "text", about("menu") }, { "head", "Bags" }, { "custom", 170, tiles("bags") }, { "text", about("bags") } }
  for _, id in ipairs({ "row", "bar", "dock" }) do o[#o + 1] = { "button", function() S.Open(by[id][3]) end, id == "row" and "Size, shape and which buttons are in the slim row" or id == "bar" and "The data bar" or "What stands in the dock", "Set it up", show = is(id) } end
  o[#o + 1] = { "head", "The round button", show = is("round") }; for _, r in ipairs(ROUND) do o[#o + 1] = r end
  return o
end
S.BUTTONS = N.Rows()
-- in the Layout Editor: what the panel at the side shows for it
N.PANEL = {}; for i, r in ipairs(ROUND) do N.PANEL[i] = { unpack(r) }; N.PANEL[i].hint = r.hint end
