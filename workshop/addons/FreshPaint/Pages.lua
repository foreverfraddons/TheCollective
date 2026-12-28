-- The six buttons that open the pages of the character window: where they are and how they look.
-- They stay the game's own buttons, so a click is still the game's click. We only put them somewhere else and draw on them.
local _, A = ...
local U, B = A.UI, A.B
local G = { STYLES = { { "beside", "Beside the window" }, { "tuck", "Tucked under the window" }, { "rail", "A rail in the frame" }, { "bar", "In the title bar" }, { "list", "Menu at the top right" }, { "tiles", "Menu with tiles" } } }
A.G = G
local PARTS = { "Background", "SelectedTexture", "TabGlow", "HighlightTexture", "Icon" }
local MENU = { list = true, tiles = true }
local SIDES = { beside = true, tuck = true, rail = true }
G.MENU, G.SIDES = MENU, SIDES
local LOOSE = { beside = true, tuck = true }          -- (these two can be dragged to any place; the others belong to the frame of the window)
local O = {}; O.__index = O
local function set(t, on) t:SetShown(on and true or false) end

-- host: the window. tabs: its buttons. o.coat: our background of that window, which grows with the rail. o.demo: the small one on the settings page
function G.New(host, tabs, o)
  o = setmetatable(o or {}, O); o.host, o.tabs, o.skins, o.fonts = host, tabs, {}, {}
  o.box = CreateFrame("Frame", nil, host); o.box:SetSize(1, 1); o.box:SetPoint("TOPLEFT", host); o.box:Hide()
  o.clip = CreateFrame("Frame", nil, o.box); o.clip:SetClipsChildren(true)
  o.rail = CreateFrame("Frame", nil, o.box); o.rail.bg = U.Flat(o.rail, "foot", 1, "BACKGROUND"); o.rail.bg:SetAllPoints(); o.rail.line = U.Flat(o.rail, "line", 1, "BORDER"); o.rail.line:SetWidth(1)
  o.menu = U.Panel(o.box, "head", "accent"); o.menu:EnableMouse(true); o.menu:Hide()
  local b = U.Button(o.box, "", 80, function() o:Open(not o.menu:IsShown()) end, 18); o.button = b
  b.text:ClearAllPoints(); b.text:SetPoint("LEFT", 8, 0); b.text:SetFont(STANDARD_TEXT_FONT, 12, ""); b.arrow = U.Pic(b, "down", 9, "button"); b.arrow:SetPoint("RIGHT", -7, 0)
  -- (a click anywhere else closes the menu, and still does what it was meant to do)
  o.menu:SetScript("OnEvent", function() if not o.menu:IsMouseOver() and not b:IsMouseOver() then o:Open(false) end end)
  o.menu:SetScript("OnShow", function() if not o.demo then o.menu:RegisterEvent("GLOBAL_MOUSE_DOWN") end end)
  o.menu:SetScript("OnHide", function() o.menu:UnregisterAllEvents(); b:Mark(false) end)
  host:HookScript("OnHide", function() if not o.demo then o.menu:Hide() end o.hover = nil end)
  return o
end
function O:Open(on) set(self.menu, on); self.button:Mark(on and true or false) end
local function selected(t) return t.SelectedTexture ~= nil and t.SelectedTexture:IsShown() end
function O:Shown() local l = {}; for i, t in ipairs(self.tabs) do if t:IsShown() then l[#l + 1] = { t = t, i = i } end end return l end
local function skin(o, t, i)
  local k = o.skins[t]
  if k then return k end
  k = CreateFrame("Frame", nil, t); k:SetAllPoints(); k:EnableMouse(false); o.skins[t] = k
  k.bg = U.Round(k, "bg"); k.bg:SetAllPoints(); k.edge = U.Round(k, "line", 1, "BORDER", "edge"); k.edge:SetAllPoints()
  k.cut = U.Flat(k, "bg", 1, "BACKGROUND"); k.cut:SetAllPoints(); k.mark = U.Flat(k, "accent", 1, "OVERLAY")
  k.over = U.Round(k, "accent", 0.16, "BORDER"); k.over:SetAllPoints(); k.over:Hide()
  k.pic = U.Icon(k, 32); k.icon = k:CreateTexture(nil, "ARTWORK"); k.icon:SetTexture(A.MEDIA .. "page" .. i); U.Wear(k.icon, "soft", 1, "tint")
  k.name = U.NameText(k, 13); k.name:SetWordWrap(false)
  t:HookScript("OnEnter", function() if o.on then o.hover = t; o:Looks() end end)
  t:HookScript("OnLeave", function() if o.hover == t then o.hover = nil; if o.on then o:Looks() end end end)
  if not o.demo then t:RegisterForDrag("LeftButton"); t:HookScript("OnDragStart", function() if o.on then o:Drag() end end) end
  t:HookScript("OnMouseUp", function(_, b, inside) if o.on and not o.demo and b == "RightButton" and IsShiftKeyDown() and LOOSE[o.style] then A:Set("pageAt", {}) return end if o.on and b == "LeftButton" and inside ~= false then if MENU[o.style] and not o.demo then o:Open(false) end o:Looks() end end)
  return k
end
-- which side has more room: the one towards the middle of the screen. Near the middle it stays where it is
function O:Side()
  local at = self:At(); if at then return at.side end
  if self.demo or not A.db.pageSwap then return "right" end
  local x = A.Spot(self.host); x = A.Plain(x)
  if not x then return self.side or "right" end
  if self.side and math.abs(x) < 25 then return self.side end
  return x > 0 and "left" or "right"
end
-- where you dragged them: the side they open to, and how far from their own place at that side
function O:At()
  local at = not self.demo and LOOSE[A.db.pageStyle] and A.db.pageAt; if at and (at.side == "left" or at.side == "right") and tonumber(at.x) and tonumber(at.y) then return at end
end
function O:Put()          -- (the two that can stand anywhere: only their place)
  local L = self.side == "left"; local near, far = L and "RIGHT" or "LEFT", L and "LEFT" or "RIGHT"; local at = self.drag or self:At(); local x, y = at and at.x or 0, at and at.y or 0
  if self.style == "tuck" then self.clip:ClearAllPoints(); self.clip:SetPoint("TOP" .. near, self.host, "TOP" .. far, x, y - 34 * self:Small())
  elseif self.style == "beside" then for i, q in ipairs(self.list or {}) do local w = q.t:GetWidth(); local gap = 6 * self:Small(); q.t:ClearAllPoints(); q.t:SetPoint("TOP" .. near, self.host, "TOP" .. far, x + (L and -gap or gap), y - (i - 1) * (w + gap)) end end
end
-- drag one and all of them come along. While they hang on the mouse nothing of them can be hit, so letting go is never a click on a page
function O:Drag()
  if self.drag or not LOOSE[self.style] or not self.free() then return end
  local at = self:At(); local function mouse() local s = self.host:GetEffectiveScale(); local x, y = GetCursorPosition(); return x / s, y / s end
  local mx, my = mouse(); local bx, by = at and at.x or 0, at and at.y or 0
  self.drag = { x = bx, y = by, side = self.side }
  for _, q in ipairs(self.list) do q.t:SetHitRectInsets(9999, 9999, 9999, 9999) end
  self.clip:SetScript("OnUpdate", nil); self:Raise()
  self.box:SetScript("OnUpdate", function()
    if not self.on or not self.free() then self:Drop(true) return end
    if not IsMouseButtonDown("LeftButton") then self:Drop() return end
    local x, y = mouse(); self.drag.x, self.drag.y = bx + x - mx, by + y - my; self:Put()
  end)
end
function O:Drop(no)
  local d = self.drag; self.drag, self.hover = nil, nil; self.box:SetScript("OnUpdate", nil)
  if not d then return end
  self.sign = nil
  if no or not self.on then if self.on then A:Safe("pages", G.Refresh) end return end
  -- they open away from the middle of the window; that can be the other side now
  local w, e = A.Plain(self.host:GetWidth(), 0) or 0, self.style == "tuck" and self.peek or self.list[1] and self.list[1].t:GetWidth() + 12 or 0
  local near = d.side == "left" and d.x or w + d.x          -- (their end at the window, from the window's left)
  local side = near + (d.side == "left" and -e or e) / 2 < w / 2 and "left" or "right"
  if side ~= d.side then near = near + (d.side == "left" and -e or e) end
  local at = { side = side, x = A.Round(A.Clamp(side == "left" and near or near - w, -4000, 4000)), y = A.Round(A.Clamp(d.y, -4000, 4000)) }
  if math.abs(at.x) < 12 then at.x = 0 end          -- (close to the edge: back on it; and at their own place: as they came)
  if at.x == 0 and math.abs(at.y) < 12 then A.db.pageAt = {}; if self:Side() ~= side then A.db.pageAt = { side = side, x = 0, y = 0 } end else A.db.pageAt = at end
  self:Refresh(); A:Changed("pageAt")
end
-- over the window's own parts when they stand somewhere on it
function O:Raise()
  if self.style ~= "tuck" and self.style ~= "beside" then return end
  local top = (self.drag or self:At()) and math.min((self.host:GetFrameLevel() or 1) + 520, 9000)
  for _, q in ipairs(self.list or {}) do q.t:SetFrameLevel(top or (q.t:GetParent():GetFrameLevel() or 1) + 2); q.k:SetFrameLevel(q.t:GetFrameLevel() + 1) end
end
local function title(o)          -- the window's name in the middle of its top edge: { left end, right end } from the window's left
  local t = o.titleText; local w = A.Plain(o.host:GetWidth(), 0) or 0; local n = t and A.Plain(t.GetUnboundedStringWidth and t:GetUnboundedStringWidth() or t:GetStringWidth(), 0) or 0
  local mid = w / 2 + (o.demo and 0 or 17); return mid - n / 2, mid + n / 2, w
end
function O:Small() return self.demo and (self.small or 0.62) or 1 end
-- what you chose for the part "Tabs" of the character window in the editor
local function mine(key) return B.S.Get("character", "tab", key) end
function O:Font(k, size) B.S.LettersBack(self.fonts, k.name); k.name:SetFont(STANDARD_TEXT_FONT, size, ""); B.S.Letters(self.fonts, k.name, "character", "tab", "soft") end
function O:Page() for _, q in ipairs(self.list or {}) do if selected(q.t) then return q end end end
local function face(k, colour, size, point, to, rel, x, y)          -- the picture or the plain icon
  set(k.pic, colour); set(k.icon, not colour); local q = colour and k.pic or k.icon
  q:SetSize(size, size); q:ClearAllPoints(); q:SetPoint(point, to, rel, x, y)
  if colour then U.Clip(k.pic, nil, size) end
end
local function picture(o, k, t, i)
  if o.demo then k.pic:SetTexture(o.pictures[i]) elseif i == 1 then SetPortraitTexture(k.pic, "player") else local f = t.Icon and A.Plain(t.Icon:GetTexture()); if f then k.pic:SetTexture(f) end end
end
-- puts everything in its place. Only when something about it has changed
function O:Layout()
  local d, l = A.db, self:Shown(); local s, z, colour = d.pageStyle, d.pageSize / 100 * self:Small(), d.pageColour and d.pageStyle ~= "rail" and d.pageStyle ~= "bar"
  local side = self:Side(); local L = side == "left"; self.side, self.style = side, s
  local near, far = L and "RIGHT" or "LEFT", L and "LEFT" or "RIGHT"          -- (of a button: the end at the window, the end away from it)
  set(self.clip, s == "tuck"); set(self.rail, s == "rail"); set(self.button, MENU[s]); if not MENU[s] then self.menu:Hide() end
  local wide, high = 0, A.Plain(self.host:GetHeight(), 400) or 400
  for _, q in ipairs(l) do
    local t = q.t; local k = skin(self, t, q.i); q.k = k
    if not t.pageOurs and not self.was[t] then self.was[t] = { size = { t:GetSize() }, parent = t:GetParent(), level = (t:GetFrameLevel() or 1) - (t:GetParent():GetFrameLevel() or 1), alpha = {} }; for _, p in ipairs(PARTS) do if type(t[p]) == "table" then self.was[t].alpha[p] = A.Plain(t[p]:GetAlpha(), 1) end end end
    for _, p in ipairs(PARTS) do if type(t[p]) == "table" then t[p]:SetAlpha(0) end end
    k:Show(); k.label = tostring(t.tooltipText or ""); self:Font(k, A.Round((s == "tiles" and 11 or 13) * z)); k.name:SetText(k.label); wide = math.max(wide, A.Plain(k.name:GetStringWidth(), 0) or 0); picture(self, k, t, q.i)
    k.name:ClearAllPoints(); k.name:SetJustifyH(s == "tiles" and "CENTER" or "LEFT"); k.mark:ClearAllPoints(); t:ClearAllPoints(); t:SetHitRectInsets(0, 0, 0, 0)
  end
  local n = math.max(#l, 1)
  if s == "beside" then
    local w = A.Round(42 * z)
    for i, q in ipairs(l) do q.t:SetParent(self.box); q.t:SetSize(w, w); face(q.k, colour, colour and w - 4 or A.Round(w * 0.55), "CENTER", q.k, "CENTER", 0, 0) end
  elseif s == "tuck" then
    local h, w = A.Round(32 * z), A.Round(wide + 52 * z); self.peek, self.full, self.wide = A.Round(34 * z), w - 8, w
    self.clip:SetSize(w, n * (h + 5)); local gap = 5 * self:Small()
    for i, q in ipairs(l) do q.t:SetParent(self.clip); q.t:SetSize(w, h); q.y = -(i - 1) * (h + gap); face(q.k, colour, A.Round((colour and 22 or 19) * z), far, q.k, far, (L and 8 or -8) * z, 0); q.k.name:SetPoint(far, q.k, far, (L and 37 or -37) * z, 0) end
  elseif s == "rail" then
    local w = A.Round(38 * z); local h = (high - 2) / n
    self.rail:ClearAllPoints(); self.rail:SetPoint("TOP" .. near, self.host, "TOP" .. far, 0, -1); self.rail:SetSize(w - 1, high - 2); self.rail.line:ClearAllPoints(); self.rail.line:SetPoint("TOP" .. near); self.rail.line:SetPoint("BOTTOM" .. near)
    for i, q in ipairs(l) do q.t:SetParent(self.rail); q.t:SetSize(w - 1, h); q.t:SetPoint("TOPLEFT", self.rail, 0, -(i - 1) * h); face(q.k, false, A.Round(20 * z), "CENTER", q.k, "CENTER", 0, 0); q.k.mark:SetPoint("TOP" .. far); q.k.mark:SetPoint("BOTTOM" .. far); q.k.mark:SetWidth(3) end
  elseif s == "bar" then
    for _, q in ipairs(l) do q.t:SetParent(self.box); face(q.k, false, 15 * self:Small(), "LEFT", q.k, "LEFT", 5 * self:Small(), 0); self:Font(q.k, 12); q.k.name:SetPoint("LEFT", 25, 0); q.k.mark:SetPoint("TOPLEFT"); q.k.mark:SetPoint("TOPRIGHT"); q.k.mark:SetHeight(2) end
  else
    local tile, p = s == "tiles", 5
    local w = tile and A.Round(math.max(wide + 14, 60 * z)) or A.Round(math.max(wide + 58 * z, 130 * z)); local h = A.Round((tile and 54 or 30) * z); local per = tile and 3 or 1; local gap = tile and 5 or 0
    self.menu:SetSize(per * w + (per - 1) * gap + p * 2, math.ceil(n / per) * (h + gap) - gap + p * 2)
    self.menu:ClearAllPoints(); self.menu:SetPoint("TOPRIGHT", self.button, "BOTTOMRIGHT", 0, -2)
    for i, q in ipairs(l) do
      q.t:SetParent(self.menu); q.t:SetSize(w, h); q.t:SetPoint("TOPLEFT", self.menu, p + (i - 1) % per * (w + gap), -p - math.floor((i - 1) / per) * (h + gap))
      if tile then face(q.k, colour, A.Round((colour and 26 or 21) * z), "TOP", q.k, "TOP", 0, -7 * z); q.k.name:SetPoint("BOTTOM", 0, 6 * z) else face(q.k, colour, A.Round((colour and 22 or 18) * z), "LEFT", q.k, "LEFT", 8 * z, 0); q.k.name:SetPoint("LEFT", 38 * z, 0) end
    end
    self.button:ClearAllPoints(); self.button:SetPoint("TOPRIGHT", self.host, self.demo and -4 or -28, self.demo and -4 or -2)
  end
  -- levels: above the strip you drag the window by, and the menu above everything in the window
  local top = math.min((self.host:GetFrameLevel() or 1) + (self.still and 20 or 520), 9000); self.button:SetFrameLevel(top); self.menu:SetFrameStrata(self.demo and self.host:GetFrameStrata() or "DIALOG"); if self.demo then self.menu:SetFrameLevel(top) end
  for _, q in ipairs(l) do local par = q.t:GetParent(); q.t:SetFrameLevel(s == "bar" and top or (par:GetFrameLevel() or 1) + 2); q.k:SetFrameLevel(q.t:GetFrameLevel() + 1) end
  -- our background of the window takes the rail in, so both have one outline
  if self.coat then local w = s == "rail" and A.Round(38 * z) or 0; self.coat:ClearAllPoints(); self.coat:SetPoint("TOPLEFT", self.host, L and -w or 0, 0); self.coat:SetPoint("BOTTOMRIGHT", self.host, L and 0 or w, 0); if w > 0 then U.Clip(self.rail.bg, self.coat) end for _, q in ipairs(l) do for _, t in ipairs({ q.k.cut, q.k.mark }) do if w > 0 then U.Clip(t, self.coat) end U.NoClip(t, w == 0) end end end
  self.list = l; self:Put(); self:Raise(); self.box:Show(); self:Looks(true)
end
-- colours, names and the slide: on every change of the page or under the mouse
function O:Looks(now)
  local s, d, l = self.style, A.db, self.list
  if not l then return end
  local glass = B.Skin().back < 1; local colour = d.pageColour and s ~= "rail" and s ~= "bar"
  local o, ew, rnd, light = mine("o") or 1, mine("ew"), mine("rnd"), mine("light") ~= false
  for _, q in ipairs(l) do
    local k, on, over = q.k, selected(q.t), self.hover == q.t; local lit = over and light; local flat = s == "rail" or s == "bar"
    set(k.bg, not flat); k.edge:Show(); set(k.cut, flat and (on or lit)); set(k.mark, flat and on)
    U.Wear(k.bg, on and "chosen" or lit and "hover" or "bg", ((s == "list" and not on and not lit) and 0 or glass and 0.8 or 1) * o); U.RoundOf(k.bg, rnd); U.Wear(k.cut, on and "bg" or "hover", o)
    local c, e = mine(on and "con" or "col"), mine("ec"); if c then U.Wear(flat and k.cut or k.bg, c, o); if flat then set(k.cut, true) end end set(k.over, c and lit and not on); U.RoundOf(k.over, flat and 0 or rnd)
    k.q = k.q or { e = k.edge, new = function() return k:CreateTexture(nil, "BORDER") end }; B.S.Lines(k.q, e or (on or lit) and "accent" or "line", (flat or s == "list" and not (ew and ew > 0)) and 0 or 1, ew, rnd)
    U.Wear(k.icon, (on or lit) and "accent" or "soft"); U.Wear(k.name, mine("lc") or (on or lit) and "text" or "soft"); k.pic:SetAlpha((on or lit) and 1 or 0.85)
    if s ~= "tuck" then set(k.name, s == "list" or s == "tiles") end
    q.want = over and self.full or self.peek          -- (the page you are on stays tucked in too: its colours say which it is)
  end
  if s == "bar" then self:Bar() elseif s == "tuck" then self:Slide(now) elseif MENU[s] then
    local q = self:Page(); local t = q and q.k.label or ""; local b = self.button; b.text:SetText(t); local w = math.max(A.Plain(b.text:GetStringWidth(), 0) or 0, 10) + 32; local _, right, all = title(self)
    if all - 30 - w < right + 4 then b.text:SetText(""); w = 24 end b:SetWidth(w)          -- (a long name in a narrow window: only the arrow)
  end
end
function O:Bar()
  local left, _ = title(self); local x, sum, one = self.demo and 2 or 3, 0, 25 * self:Small()
  for _, q in ipairs(self.list) do sum = sum + (selected(q.t) and (A.Plain(q.k.name:GetStringWidth(), 0) or 0) + 33 or one) end
  local word = x + sum < left - 6
  if not word then one = A.Clamp((left - 6 - x) / math.max(#self.list, 1), 17 * self:Small(), one) end          -- (a long name in a narrow window: closer together)
  for _, q in ipairs(self.list) do local on = selected(q.t); local w = on and word and (A.Plain(q.k.name:GetStringWidth(), 0) or 0) + 33 or one; q.k.icon:SetPoint("LEFT", q.k, "LEFT", math.max(1, (one - 15 * self:Small()) / 2), 0); set(q.k.name, on and word); q.t:SetSize(w, 21); q.t:ClearAllPoints(); q.t:SetPoint("TOPLEFT", self.host, x, -1); x = x + w end
end
local function out(o, q, v)
  local L = o.side == "left"; q.at = v; set(q.k.name, v > o.peek + 6); q.t:ClearAllPoints(); q.t:SetPoint(L and "TOPRIGHT" or "TOPLEFT", o.clip, L and "TOPRIGHT" or "TOPLEFT", (L and 1 or -1) * (o.wide - v), q.y)
  if not o.drag then q.t:SetHitRectInsets(L and 0 or o.wide - v, L and o.wide - v or 0, 0, 0) end          -- (the part under the window doesn't take clicks)
end
function O:Slide(now)
  if self.drag then return end          -- (they hang on the mouse: nothing slides)
  if now then for _, q in ipairs(self.list) do out(self, q, q.want) end return end
  self.clip:SetScript("OnUpdate", function(c, dt)
    local busy
    for _, q in ipairs(self.list) do local far = q.want - (q.at or q.want); if math.abs(far) > 0.5 then busy = true; out(self, q, q.at + far * math.min(1, dt * 16)) elseif q.at ~= q.want then out(self, q, q.want) end end
    if not busy then c:SetScript("OnUpdate", nil) end
  end)
end
function O:Sign() local d = A.db; local ids = ""; for i, t in ipairs(self.tabs) do if t:IsShown() then ids = ids .. i end end return table.concat({ tostring(mine("s")), tostring(mine("face")), tostring(mine("line")), tostring(mine("shade")), tostring(mine("side")), d.pageStyle, tostring(d.pageColour), d.pageSize, self:Side(), self:At() and self:At().x or "", self:At() and self:At().y or "", ids, A.Round(A.Plain(self.host:GetWidth(), 0) or 0), A.Round(A.Plain(self.host:GetHeight(), 0) or 0) }, "|") end
function O:Refresh()
  if self.drag then return end
  self.was = self.was or {}; self.on = true
  local s = self:Sign(); if s ~= self.sign then self.sign = s; self:Layout() else self:Looks() end
end
-- back to the game: its parents, sizes, places and pictures
function O:Give()
  if not self.on then return end
  self:Drop(true); self.on, self.sign, self.hover, self.list = nil, nil, nil, nil; self.menu:Hide(); self.box:Hide(); self.clip:SetScript("OnUpdate", nil)
  local prev
  for _, t in ipairs(self.tabs) do
    local w = self.was[t]
    if w then
      t:SetParent(w.parent); t:SetSize(unpack(w.size)); t:SetFrameLevel(math.max(1, (w.parent:GetFrameLevel() or 1) + w.level)); t:SetHitRectInsets(0, 0, 0, 0); for p, a in pairs(w.alpha) do t[p]:SetAlpha(a) end
      self.skins[t]:Hide(); t:ClearAllPoints(); if t:IsShown() then if prev then t:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -2) else t:SetPoint("TOPLEFT", w.parent, "TOPLEFT") end prev = t end
    end
  end
  wipe(self.was); if self.coat then self.coat:ClearAllPoints(); self.coat:SetAllPoints(self.host) end
end

-- ---------------------------------------------------------------- the lines to choose with: on their own page, and in the editor under "Tabs" of the character window
G.LINES = { { "choice", "pageStyle", "Where the buttons are", G.STYLES }, { "slider", "pageSize", "Size of the buttons", 80, 140, 5, function(v) return v .. "%" end, show = function() return A.db.pageStyle ~= "bar" end }, { "toggle", "pageSwap", "Swap sides by themselves", hint = "They stand on the side towards the middle of the screen. Off: always on the right.", show = function() return SIDES[A.db.pageStyle] end }, { "toggle", "pageColour", "Icons in colour", hint = "The game's own pictures. Off: plain icons that match the window.", show = function() return A.db.pageStyle ~= "rail" and A.db.pageStyle ~= "bar" end } }
local BACK = { "button", function() A:Set("pageAt", {}) end, "Back to their own place", "Put back", hint = "Drag one of the buttons and all of them come along. Shift and right-click one also puts them back.", show = function() return LOOSE[A.db.pageStyle] end }
table.insert(G.LINES, BACK)
G.PAGE = { name = "Character pages", { "text", "The buttons for Character, Reputation, Skills, PvP, Currency and Statistics. They work in every one of these places. You find the same in the editor: Character, then Tabs." }, unpack(G.LINES) }
-- (in the editor all six are in sight at once; a second click on one puts them beside the window again)
local SHORT = { beside = "Beside", tuck = "Tucked under", rail = "Rail", bar = "Title bar", list = "Menu", tiles = "Menu, tiles" }
local six = {}; for i, s in ipairs(G.STYLES) do six[i] = { s[1], SHORT[s[1]], STANDARD_TEXT_FONT } end
G.EDIT = { { "tiles", { function() return A.db.pageStyle end, function(v) A:Set("pageStyle", v == "own" and "beside" or v) end }, "font", six, alone = true }, G.LINES[2], G.LINES[3], G.LINES[4], BACK }
local KEYS = { "pageStyle", "pageSize", "pageSwap", "pageColour", "pageAt" }
function G.Now() local o = {}; for i, k in ipairs(KEYS) do o[i] = { k, A.db[k] } end return o end
function G.Wipe() for _, k in ipairs(KEYS) do A.db[k] = A.Copy(A.cfg.defaults[k]) end A:Changed("pageStyle") end
-- a drawn window with the six buttons, to look at
local NAMES = { "Character", "Reputation", "Skills", "PvP", "Currency", "Statistics" }
local ART = { "INV_Misc_Head_Orc_01", "INV_SideTab_Reputation2_c60", "Ability_Racial_JackofAllTrades", "INV_SideTab_Honor_Horde_c60", "INV_SideTab_Currency_c60", "INV_SideTab_Stats_c60" }
function G.Example(host, o)
  local tabs = {}; o.demo, o.pictures = true, {}
  for i = 1, 6 do
    local t = CreateFrame("Button", nil, host); t:SetSize(40, 40); t.tooltipText = NAMES[i]; t.SelectedTexture = t:CreateTexture(); t.SelectedTexture:SetAlpha(0); t.SelectedTexture:SetShown(i == 1); o.pictures[i] = "Interface\\ICONS\\" .. ART[i]
    if o.still then t:EnableMouse(false) else t:SetScript("OnMouseUp", function() for j, q in ipairs(tabs) do q.SelectedTexture:SetShown(j == i) end end) end tabs[i] = t
  end
  o = G.New(host, tabs, o); if o.still then o.button:EnableMouse(false); o.menu:EnableMouse(false) end
  return o
end

-- ---------------------------------------------------------------- the real window
local real
local function free() if InCombatLockdown() then for _, t in ipairs(real.tabs) do if t:IsProtected() then return false end end end return true end
-- called while the window gets its paint, before the brush goes through its parts
function G.Take(f, st)
  local m = f.ModeTabs; local tabs = type(m) == "table" and m.Tabs
  if type(tabs) ~= "table" or not tabs[1] then return end
  if not real then
    real = G.New(f, tabs, { coat = st.coat, titleText = f.TitleContainer and f.TitleContainer.TitleText, free = free }); G.real = real
    -- the game lines its buttons up anew when one of them comes or goes, and marks the page you are on
    if f.UpdateTabLayout then hooksecurefunc(f, "UpdateTabLayout", function() if real.on then real.sign = nil; if free() then A.Try(real.Refresh, real) else A:Safe("pages", G.Refresh) end end end) end
    if f.SetSelectedModeTabByFrame then hooksecurefunc(f, "SetSelectedModeTabByFrame", function() if real.on then A.Try(real.Looks, real) end end) end
  end
  st.mine = st.mine or {}; st.mine[real.box] = true; real.coat = st.coat; real:Refresh()
end
function G.Refresh() if real and real.on and free() then real:Refresh() end end
function G.Give() if real then real:Give() end end
A:Listen("MOVED", G.Refresh)
local function portrait() if real and real.on and real.host:IsShown() and real.skins[real.tabs[1]] then SetPortraitTexture(real.skins[real.tabs[1]].pic, "player") end end
A:OnUnit("UNIT_PORTRAIT_UPDATE", "player", portrait); A:On("PORTRAITS_UPDATED", portrait)
A:Listen("SHOWN", function(id, f) if id == "character" and real and f == real.host then portrait() end end)
