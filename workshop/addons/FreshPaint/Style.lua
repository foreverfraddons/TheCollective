-- What you changed on a part of the windows: for all of them, or for one. Kept in db.ed["w:*"] and db.ed["w:<window>"]; what one window has wins.
-- The same rules dress the game's real windows (Paint.lua) and the drawings in the editor (Sketch.lua), so both look alike.
local _, A = ...
local U, B = A.UI, A.B
local S = {}
B.S = S
function S.Get(id, part, key)
  local e = A.db.ed; if not e then return end
  local v = e["w:" .. id]; v = v and v[part]; if v and v[key] ~= nil then if v[key] == "-" then return nil end return v[key] end          -- ("-": this window as it came, whatever all the others have)
  v = e["w:*"]; v = v and v[part]; return v and v[key]
end
local get = S.Get
-- saved or shared values: only what these parts know, in the shapes they know
local HEX, NUM = { col = 1, ec = 1, lc = 1, con = 1, hl = 1 }, { ew = { 0, 3, 1 }, rnd = { 0, 12, 1 }, o = { 0, 1 }, h = { 10, 40, 1 }, w = { 2, 12, 1 }, s = { 0.6, 1.8 }, glow = { 0, 1 } }
local WORD = { light = { [false] = 1 }, hide = { [true] = 1 }, shade = { [true] = 1 }, mode = { own = 1 }, line = { none = 1, thin = 1, thick = 1 }, side = { LEFT = 1, CENTER = 1, RIGHT = 1 } }
function S.Check(kind, _, v)
  if type(kind) ~= "string" or not kind:find("^w:") then return false end
  for k, x in pairs(v) do
    if x == "-" and kind ~= "w:*" and (HEX[k] or NUM[k] or WORD[k] or k == "tex" or k == "face") then          -- (as it came)
    elseif HEX[k] then if type(x) ~= "string" or not x:find("^%x%x%x%x%x%x$") then v[k] = nil end
    elseif NUM[k] then local n = NUM[k]; if type(x) ~= "number" or x ~= x then v[k] = nil else x = A.Clamp(x, n[1], n[2]); v[k] = n[3] and math.floor(x + 0.5) or x end
    elseif WORD[k] then if WORD[k][x] == nil then v[k] = nil end
    elseif k == "tex" or k == "face" then if type(x) ~= "string" or #x > 100 or x == "own" or not (x:find("^%l+$") or x:find("^sm:[^|%c]+$")) then v[k] = nil end
    else v[k] = nil end
  end
  return true
end
-- how a filled box with a line looks. part: "tab", "button", "close", "field", "slot"; on: chosen; base: which of the look's fills it starts from
function S.Face(id, part, on, base)
  local s = B.Skin(); local f = {}
  local c = on and get(id, part, "con") or not on and get(id, part, "col") or nil
  if base == "edit" then f.c, f.a = A.db.skin == "glass" and "text" or "foot", A.db.skin == "glass" and 0.08 or 0.8; f.l, f.la = s.line, s.lineA
  elseif base == "inset" then f.c, f.a, f.l, f.la = s.box, s.boxA, s.line, s.lineA * 0.7
  elseif base == "slot" then f.c, f.a, f.l, f.la = "foot", 0.7, s.line, math.max(s.lineA, 0.25)
  else f.c, f.a, f.l, f.la = on and "chosen" or s.press, on and 1 or s.pressA, on and "accent" or s.line, on and 1 or s.lineA end
  if c then f.c, f.a = c, 1 end
  f.a = f.a * (get(id, part, "o") or 1)
  local ec = get(id, part, "ec"); if ec then f.l, f.la = ec, 1 end
  f.w = get(id, part, "ew") or 1; if f.w > 0 and get(id, part, "ew") and f.la == 0 then f.la = 1 end
  f.r = get(id, part, "rnd"); f.light = get(id, part, "light") ~= false
  return f
end
-- q: { a = fill, e = line, new = function() -> one more line texture (for thick ones) }. Lines lie inside each other, so nothing grows
function S.Lines(q, key, alpha, w, r)
  local n = math.max(1, w or 1); local all = r or U.Roundness(); q.x = q.x or {}
  U.Wear(q.e, key, (w == 0) and 0 or alpha, "tint"); U.RoundOf(q.e, r)
  for i = 1, math.max(n - 1, #q.x) do
    local t = q.x[i]
    if not t then t = q.new(); q.x[i] = t; for p = 1, q.e:GetNumPoints() do local a, to, b, x, y = q.e:GetPoint(p); t:SetPoint(a, to, b, (x or 0) + (a:find("RIGHT") and -i or i), (y or 0) + (a:find("TOP") and -i or i)) end U.Shape(t, "e") end
    U.Wear(t, key, i < n and w ~= 0 and alpha or 0, "tint"); U.RoundOf(t, math.max(0, all - i))
  end
end
function S.Wear(q, f, key, alpha)          -- key, alpha: a line that has its own colour (the quality of an item)
  if q.a then U.Wear(q.a, f.c, f.a, "tint"); U.RoundOf(q.a, f.r) end
  S.Lines(q, key or f.l, alpha or f.la, f.w, f.r)
  if q.h then U.Wear(q.h, "accent", f.light and 0.16 or 0, "tint"); U.Wear(q.hl, "accent", f.light and 1 or 0, "tint"); U.RoundOf(q.h, f.r); U.RoundOf(q.hl, f.r) end
end
-- letters. store: where the way they were is kept; own: the colour they have from us without a choice of yours; off: a button that can't be pressed now
local KEYS = { "lc", "face", "s", "shade", "side", "line" }
-- a button has other letters when it can't be pressed: which ones it should have now, from the button itself
local function font(b) if not b or not b.GetNormalFontObject then return end local no = b.IsEnabled and A.Plain(b:IsEnabled()) == false; local o = no and b.GetDisabledFontObject and b:GetDisabledFontObject() or b:GetNormalFontObject(); return type(o) == "table" and o or nil end
local function ink(fs, was) local o = font(was.b); local r, g, b if o and o.GetTextColor then r, g, b = o:GetTextColor(); r, g, b = A.Plain(r), A.Plain(g), A.Plain(b) end if r and g and b then fs:SetTextColor(r, g, b) else fs:SetTextColor(was[4], was[5], was[6]) end end
function S.Letters(store, fs, id, part, own, off, button)
  if type(fs) ~= "table" or not fs.SetFont then return end
  local any; for _, k in ipairs(KEYS) do if get(id, part, k) ~= nil then any = true end end
  local was = store[fs]
  if not any then if was then S.LettersBack(store, fs); if own then fs:SetTextColor(U.Hex(U.c[own] or own)) end end return end
  if not was then
    local f, z, fl = fs:GetFont(); f, z = A.Plain(f), A.Plain(z); if not f or not z then return end
    local r, g, b = fs:GetTextColor(); local x, y = fs:GetShadowOffset(); was = { f, z, fl or "", A.Plain(r, 1), A.Plain(g, 1), A.Plain(b, 1), A.Plain(x, 0) or 0, A.Plain(y, 0) or 0, fs:GetJustifyH(), fs.GetFontObject and fs:GetFontObject() or nil }; was.b = button; store[fs] = was
  end
  local face, line = get(id, part, "face"), get(id, part, "line"); local wf, wz, wl = face and U.FontFile(face) or was[1], math.max(6, was[2] * (get(id, part, "s") or 1)), line and A.E.OUTLINES[line] or was[3]
  local f, z, fl = fs:GetFont(); if f ~= wf or not z or math.abs(z - wz) > 0.05 or (fl or "") ~= wl then if not fs:SetFont(wf, wz, wl) then fs:SetFont(was[1], wz, wl) end end
  local c = get(id, part, "lc") or own; if c then local r, g, b = U.Hex(U.c[c] or c); local k = off and 0.5 or 1; fs:SetTextColor(r * k, g * k, b * k) elseif was.c then ink(fs, was) end was.c = c
  if get(id, part, "shade") then fs:SetShadowOffset(1.5, -1.5); fs:SetShadowColor(0, 0, 0, 0.9) else fs:SetShadowOffset(was[7], was[8]) end
  fs:SetJustifyH(get(id, part, "side") or was[9])
end
function S.LettersBack(store, fs)
  local w = store[fs]; if not w then return end store[fs] = nil
  local o = font(w.b) or w[10]; if o and fs.SetFontObject then fs:SetFontObject(o) end fs:SetFont(w[1], w[2], w[3]); ink(fs, w); fs:SetShadowOffset(w[7], w[8]); fs:SetJustifyH(w[9])
end
-- the ground of a window: its fill, the strip, the line round it. c: the frame that holds them
function S.NewCoat(c)
  c.glow = c:CreateTexture(nil, "BACKGROUND", nil, -8); c.glow:SetTexture(A.MEDIA .. "Bars\\soft"); if c.glow.SetTextureSliceMargins then c.glow:SetTextureSliceMargins(26, 26, 26, 26) end c.glow:SetPoint("TOPLEFT", -13, 13); c.glow:SetPoint("BOTTOMRIGHT", 13, -13); c.glow:Hide()
  c.bg = U.Round(c, "bg", 1, "BACKGROUND"); c.bg:SetAllPoints(); c.tex = c:CreateTexture(nil, "BACKGROUND", nil, 2); c.tex:SetAllPoints(); c.tex:Hide()
  c.edge = U.Round(c, "line", 1, "BORDER", "edge"); c.edge:SetPoint("TOPLEFT"); c.edge:SetPoint("BOTTOMRIGHT")
  c.head = U.Flat(c, "head", 1, "BORDER"); c.head:SetPoint("TOPLEFT", 1, -1); c.head:SetPoint("TOPRIGHT", -1, -1); c.head:SetHeight(22); U.Clip(c.head, c)
  c.two = U.Round(c, "line", 0, "BORDER", "edge"); c.two:SetPoint("TOPLEFT", 3, -3); c.two:SetPoint("BOTTOMRIGHT", -3, 3)
  c.q = { e = c.edge, new = function() return c:CreateTexture(nil, "BORDER") end }
end
function S.Coat(c, id, tip)
  local s, all = B.Skin(), get(id, "whole", "o") or 1
  local r = get(id, "back", "rnd"); local col = get(id, "back", "col") or "bg"; local a = (get(id, "back", "o") or A.db.back * s.back) * all; local tex = get(id, "back", "tex")
  U.RoundOf(c.bg, r); U.RoundOf(c.two, r)
  -- (the corners of the strip and of a texture are cut by the same roundness)
  local w, h = c:GetSize(); local m = math.min(A.Plain(w, 0) or 0, A.Plain(h, 0) or 0); U.OwnRound(c, r and (r == 0 and 0 or m > 0 and A.Clamp(math.floor(r / (m / 2) * 8 + 0.5), 1, 8) or 1) or nil)
  U.Wear(c.bg, col, tex and 0 or a, "tint")
  if tex then local f = U.BarFile(tex); if c.texIs ~= f then c.texIs = f; c.tex:SetTexture(f); U.Clip(c.tex, c) end U.Wear(c.tex, get(id, "back", "col") or "line", a, "tint"); c.tex:Show() else c.tex:Hide() end
  local ec = get(id, "edge", "ec"); local ew = get(id, "edge", "ew")
  S.Lines(c.q, ec or A.db.accent and not tip and "accent" or s.line, (ec or ew or A.db.accent) and 1 or s.lineA, ew or 1, r)
  U.Wear(c.two, ec or s.line, s.twice and ew ~= 0 and 0.45 or 0)
  local g = get(id, "edge", "glow") or 0; c.glow:SetShown(g > 0); if g > 0 then c.glow:SetVertexColor(U.Hex(U.c[ec or "gold"] or ec)); c.glow:SetAlpha(g) end
  c.head:SetShown(not tip and A.db.head and not get(id, "head", "hide")); c.head:SetHeight(get(id, "head", "h") or 22); U.Wear(c.head, get(id, "head", "col") or "head", (get(id, "head", "o") or s.head) * all, "flat")
end
