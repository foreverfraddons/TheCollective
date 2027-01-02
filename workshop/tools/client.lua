-- A stand-in for the game client, strict on purpose. Frames have a real layout, so windows can be drawn (tools/shot.py).
-- W = control panel for tests. Unknown globals raise an error, unknown methods too.
W = { frames = {}, now = 100, combat = false, chat = {}, errors = {}, timers = {}, cursor = { 960, 540 }, blocked = 0, files = {}, cvars = {}, events = {} }
local W = W
local SECRET = setmetatable({}, { __mode = "k" })
local function no(what) return function() error("a hidden value was " .. what, 2) end end
local smeta = { __add = no("added"), __sub = no("subtracted"), __mul = no("multiplied"), __div = no("divided"), __unm = no("negated"), __mod = no("counted with"),
  __lt = no("compared"), __le = no("compared"), __concat = no("joined to a text"), __index = no("opened"), __len = no("counted"), __eq = no("compared") }
function W.Hide(v) local s = setmetatable({}, smeta); SECRET[s] = { v }; return s end
function W.Peek(v) local s = SECRET[v]; if s then return s[1] end return v end
function issecretvalue(v) return SECRET[v] ~= nil end
local peek = W.Peek
local rawtype, rawtostring = type, tostring
local realmeta = getmetatable
function getmetatable(o) return realmeta(o) end
function type(v) local s = SECRET[v]; if s then return rawtype(s[1]) end return rawtype(v) end
function tostring(v) if SECRET[v] then return "<hidden>" end return rawtostring(v) end

-- ------------------------------------------------------------ regions and frames
local Region, Frame, Texture, FontString, StatusBar, Button, EditBox, Slider, ScrollFrame, Cooldown, Model, AnimGroup, Anim = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
local function inherit(c, ...) for _, p in ipairs({ ... }) do for k, v in pairs(p) do if c[k] == nil then c[k] = v end end end end
local serial = 0
local function new(class, kind, parent)
  serial = serial + 1
  local o = setmetatable({ _id = serial, _kind = kind, _parent = parent, _pts = {}, _w = 0, _h = 0, _shown = true, _alpha = 1, _scale = 1, _scripts = {}, _kids = {}, _regions = {}, _events = {}, _attr = {} },
    { __index = class })
  return o
end
local function guard(o, what)
  local f = o
  if W.combat and not W.gameDoesIt and f._protected then W.blocked = W.blocked + 1; error("blocked in a fight: " .. what .. " on " .. tostring(f._name or f._kind), 3) end
end
local function num(v, what) if rawtype(v) ~= "number" or v ~= v then error("needs a number: " .. what .. " got " .. tostring(v), 3) end return v end
function Region:SetSize(w, h) guard(self, "SetSize"); self._w, self._h = num(w, "SetSize"), num(h or w, "SetSize"); W.dirty(self) end
function Region:SetWidth(w) guard(self, "SetWidth"); self._w = num(w, "SetWidth"); W.dirty(self) end
function Region:SetHeight(h) guard(self, "SetHeight"); self._h = num(h, "SetHeight"); W.dirty(self) end
function Region:GetWidth() local l, b, w = W.rect(self); return w or 0 end
function Region:GetHeight() local l, b, w, h = W.rect(self); return h or 0 end
function Region:GetSize() return self:GetWidth(), self:GetHeight() end
local POINTS = { TOPLEFT = { 0, 1 }, TOP = { .5, 1 }, TOPRIGHT = { 1, 1 }, LEFT = { 0, .5 }, CENTER = { .5, .5 }, RIGHT = { 1, .5 }, BOTTOMLEFT = { 0, 0 }, BOTTOM = { .5, 0 }, BOTTOMRIGHT = { 1, 0 } }
function Region:SetPoint(p, a, b, c, d)
  guard(self, "SetPoint")
  if not POINTS[p] then error("bad point " .. tostring(p), 2) end
  local rel, rp, x, y
  if rawtype(a) == "number" then rel, rp, x, y = self._parent, p, a, b
  elseif a == nil then rel, rp, x, y = self._parent, p, 0, 0
  elseif rawtype(b) == "number" then rel, rp, x, y = a, p, b, c
  else rel, rp, x, y = a, b or p, c or 0, d or 0 end
  if rawtype(rel) == "string" then rel = _G[rel] end
  if not POINTS[rp] then error("bad point " .. tostring(rp), 2) end
  local q, n = rel, 0
  if rel == self then error("anchored to itself", 2) end
  if self._protected and rawtype(rel) == "table" and (rel._kind == "Texture" or rel._kind == "FontString") then error("Action[SetPoint] failed because[Cannot anchor protected frames to regions]", 2) end
  num(x or 0, "SetPoint x"); num(y or 0, "SetPoint y")
  for _, e in ipairs(self._pts) do if e[1] == p then e[2], e[3], e[4], e[5] = rel, rp, x or 0, y or 0; W.dirty(self); return end end
  self._pts[#self._pts + 1] = { p, rel, rp, x or 0, y or 0 }
  W.dirty(self)
end
function Region:SetAllPoints(o) guard(self, "SetAllPoints"); o = o or self._parent; self._pts = { { "TOPLEFT", o, "TOPLEFT", 0, 0 }, { "BOTTOMRIGHT", o, "BOTTOMRIGHT", 0, 0 } }; W.dirty(self) end
function Region:ClearAllPoints() guard(self, "ClearAllPoints"); self._pts = {}; W.dirty(self) end
function Region:GetNumPoints() return #self._pts end
-- (as in the game: a text that ever got a hidden value hides its own place and size, and the place of what hangs on it)
local function veiled(o, n) n = n or 0; if n > 6 or rawtype(o) ~= "table" or not o._pts then return false end if o._veil then return true end for _, e in ipairs(o._pts) do if e[2] ~= nil and e[2] ~= o and veiled(e[2], n + 1) then return true end end return false end
W.veiled = veiled
function Region:GetPoint(i) local e = self._pts[i or 1]; if e then return e[1], e[2], e[3], e[4], e[5] end end
function Region:GetParent() return self._parent end
function Region:SetParent(p) guard(self, "SetParent"); local old = self._parent; if old then for i, k in ipairs(old._kids) do if k == self then table.remove(old._kids, i) break end end end self._parent = p; if p then table.insert(p._kids, self) end end
function Region:GetEffectiveScale() local s, f = 1, self; while f do s = s * f._scale; f = f._parent end return s end
-- rect in own units: left, bottom, width, height; screen = 1920 x 1080 units
local function solve(self)
  if self._abs then return self._abs[1], self._abs[2], self._abs[3], self._abs[4] end
  if self._busy then error("anchors go in a circle at " .. tostring(self._name or self._kind)) end
  self._busy = true
  local s = self:GetEffectiveScale()
  local xs, ys = {}, {}
  for _, e in ipairs(self._pts) do
    local rel = e[2] or UIParent
    local l, b, w, h = solve(rel)
    if l then
      local rp, p = POINTS[e[3]], POINTS[e[1]]
      xs[#xs + 1] = { p[1], l + rp[1] * w + e[4] * s }
      ys[#ys + 1] = { p[2], b + rp[2] * h + e[5] * s }
    end
  end
  self._busy = nil
  if #xs == 0 then return end
  local function axis(list, size)       -- (two opposite edges give the size; an edge and a middle don't when a size was set)
    local lo, mid, hi
    for i = 1, #list do local e = list[i]; if e[1] == 0 then lo = lo or e[2] elseif e[1] == 1 then hi = hi or e[2] else mid = mid or e[2] end end
    if lo and hi then return lo, hi - lo end
    if size <= 0 and mid then if lo then return lo, (mid - lo) * 2 elseif hi then return hi - (hi - mid) * 2, (hi - mid) * 2 end end
    if lo then return lo, size elseif hi then return hi - size, size end
    return mid - size / 2, size
  end
  local w, h = self._w * s, self._h * s
  if self.autoSize then local aw, ah = self:autoSize(); if self._w == 0 then w = aw * s end if self._h == 0 then h = ah * s end end
  local l, rw = axis(xs, w)
  local b, rh
  if self.wrapHeight and self._h == 0 and self._wrap ~= false and (self._w > 0 or #self._pts > 1) then h = self:wrapHeight(rw / s) * s end
  b, rh = axis(ys, h)
  if self._kind == "Frame.scrollchild" then end
  return l, b, math.max(rw, 0), math.max(rh, 0)
end
W.solve = solve
function W.rect(o)
  local l, b, w, h = solve(o)
  if not l then
    local w2, h2 = o._w, o._h
    if o.autoSize then local aw, ah = o:autoSize(); if w2 == 0 then w2 = aw end if h2 == 0 then h2 = ah end end
    return nil, nil, w2, h2
  end
  local s = o:GetEffectiveScale()
  return l / s, b / s, w / s, h / s
end
-- size scripts run when a size really changed
local sized = {}
function W.dirty(o) W.changed = true end
function W.Sizes()
  if not W.changed then return end
  for n = 1, 4 do
    W.changed = nil
    for _, f in ipairs(sized) do
      local ok, l, b, w, h = pcall(W.rect, f)
      if ok and w and (w ~= f._lw or h ~= f._lh) then f._lw, f._lh = w, h; W.Run(f, "OnSizeChanged", w, h) end
    end
    if not W.changed then break end
  end
end
function Region:GetLeft() return (W.rect(self)) end
function Region:GetBottom() local _, b = W.rect(self); return b end
function Region:GetRight() local l, _, w = W.rect(self); return l and l + w end
function Region:GetTop() local _, b, _, h = W.rect(self); return b and b + h end
function Region:GetCenter() local l, b, w, h = W.rect(self); if l then return l + w / 2, b + h / 2 end end
function Region:GetRect() return W.rect(self) end
function Region:Show() guard(self, "Show"); if not self._shown then self._shown = true; W.dirty(self); if self:IsVisible() then W.ShowHide(self, "OnShow") end end end
function Region:Hide() guard(self, "Hide"); if self._shown then local v = self:IsVisible(); self._shown = false; if v then W.ShowHide(self, "OnHide") end end end
function W.ShowHide(f, what)
  if f._scripts[what] or (f._hooks and f._hooks[what]) then W.Run(f, what) end
  for _, k in ipairs(f._kids) do if k._shown then W.ShowHide(k, what) end end
end
function Region:SetShown(v) if SECRET[v] then error("SetShown can't take a hidden value", 2) end if v then self:Show() else self:Hide() end end
function Region:IsShown() return self._shown end
function Region:IsVisible() local f = self; while f do if not f._shown then return false end f = f._parent end return true end
function Region:SetAlpha(a) if rawtype(peek(a)) ~= "number" then error("SetAlpha needs a number", 2) end self._alpha = peek(a) end
function Region:GetAlpha() return self._alpha end
function Region:SetAlphaFromBoolean(v, a, b) if peek(v) then self._alpha = peek(a or 1) else self._alpha = peek(b or 0) end end
function Region:GetName() return self._name end
function Region:GetObjectType() return self._kind end
function Region:IsObjectType(t) return self._kind == t end
function Region:IsForbidden() return false end
function Region:IsProtected() return self._protected == true end
function Region:SetIgnoreParentAlpha() end
function Region:SetIgnoreParentScale() end
function Region:SetScale(s) guard(self, "SetScale"); if num(s, "SetScale") <= 0 then error("scale must be above 0", 2) end self._scale = s; W.dirty(self) end
function Region:GetScale() return self._scale end
function Region:IsMouseOver() return self._over == true end
function Region:CreateAnimationGroup() local g = new(AnimGroup, "AnimationGroup", self); g._anims = {}; return g end
function Region:StopAnimating() end
function Region:SetVertexColor(r, g, b, a) self._color = { num(peek(r), "color"), peek(g), peek(b), peek(a) or 1 } end
function Region:GetVertexColor() local c = self._color or { 1, 1, 1, 1 }; return c[1], c[2], c[3], c[4] end
function Region:SetDrawLayer(l) self._layer = l end function Region:GetDrawLayer() return self._layer end

function Texture:SetTexture(t) if rawtype(peek(t)) == "string" then W.files[t] = true end self._tex, self._flat = peek(t), nil end
function Texture:GetTexture() return self._tex end
function Texture:SetColorTexture(r, g, b, a) self._flat, self._tex = { num(peek(r), "color"), peek(g), peek(b), peek(a) or 1 }, nil end
function Texture:SetTexCoord(...) self._tc = { ... }; for _, v in ipairs(self._tc) do num(v, "SetTexCoord") end end
function Texture:GetTexCoord() local c = self._tc or { 0, 1, 0, 1 }; if #c == 8 then return unpack(c) end return c[1], c[3], c[1], c[4], c[2], c[3], c[2], c[4] end
function Texture:SetAtlas(a) self._atlas = a; if rawtype(a) == "string" then self._tex = "atlas:" .. a; self._flat = nil end end
function Texture:GetAtlas() return self._atlas end
function Texture:SetBlendMode(m) self._blend = m end
function Texture:SetDesaturated(v) self._grey = peek(v) and true or false end
function Texture:SetDesaturation(v) self._grey = peek(v) ~= 0 end
function Texture:SetTextureSliceMargins(l, t, r, b) self._slice = { l, t, r, b } end
function Texture:SetTextureSliceMode() end
function Region:AdjustPointsOffset(x, y) for _, p in ipairs(self._pts or {}) do p[4] = (p[4] or 0) + x; p[5] = (p[5] or 0) + y end if W.dirty then W.dirty(self) end end
function Texture:SetRotation(r) self._rot = num(r, "SetRotation") end
function Texture:SetGradient(dir, a, b) self._grad = { dir, a, b } end
function Texture:AddMaskTexture(m) if m == nil or m._kind ~= "MaskTexture" then error("AddMaskTexture needs a mask", 2) end self._masks = self._masks or {}; for _, q in ipairs(self._masks) do if q == m then error("mask twice", 2) end end self._masks[#self._masks + 1] = m end
function Texture:RemoveMaskTexture(m) for i, q in ipairs(self._masks or {}) do if q == m then table.remove(self._masks, i) return end end end
function Texture:SetPortraitToUnit() end
inherit(Texture, Region)

function FontString:SetFont(f, size, flags) if rawtype(f) ~= "string" then error("SetFont needs a file", 2) end num(size, "font size"); W.files[f] = true; self._font, self._size, self._flags = f, size, flags; return true end
function FontString:GetFont() return self._font, self._size, self._flags end
function FontString:SetFontObject(o) self._font, self._size = "Fonts\\FRIZQT__.TTF", 12 end
function FontString:SetText(t) if issecretvalue(t) then self._veil = true end if not self._font then error("text without a font", 2) end t = peek(t); if t ~= nil and rawtype(t) ~= "string" and rawtype(t) ~= "number" then error("SetText got a " .. rawtype(t), 2) end self._text = t and rawtostring(t) or nil; W.dirty(self) end
function FontString:SetFormattedText(f, ...) local a = { ... }; for i = 1, select("#", ...) do if issecretvalue(a[i]) then self._veil = true end a[i] = peek(a[i]) end self:SetText(f:format(unpack(a))) end
function FontString:GetText() return self._text end
function FontString:SetTextColor(r, g, b, a) self._color = { num(peek(r), "color"), peek(g), peek(b), peek(a) or 1 } end
function FontString:GetTextColor() local c = self._color or { 1, 0.82, 0, 1 }; return c[1], c[2], c[3], c[4] end
function FontString:SetJustifyH(j) self._jh = j end
function FontString:GetJustifyH() return self._jh or "CENTER" end
function FontString:SetJustifyV(j) self._jv = j end
function FontString:SetWordWrap(v) self._wrap = v end
function FontString:SetMaxLines(n) self._max = n end
function FontString:SetSpacing(n) self._sp = n end
function FontString:SetShadowOffset(x, y) self._shx, self._shy = x, y end function FontString:GetShadowOffset() return self._shx or 0, self._shy or 0 end
function FontString:SetShadowColor() end
function FontString:SetNonSpaceWrap() end
local function plain(t) return (t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "##") end
function FontString:GetStringWidth() return W.measure and W.measure(plain(self._text), self._size or 12, self._font) or #plain(self._text) * (self._size or 12) * 0.52 end
FontString.GetUnboundedStringWidth = FontString.GetStringWidth
function FontString:lineCount(w)
  if self._wrap == false or w <= 0 then return 1 end
  local lines = 0
  for part in (plain(self._text) .. "\n"):gmatch("(.-)\n") do
    local all = W.measure and W.measure(part, self._size or 12, self._font) or #part * (self._size or 12) * 0.52
    lines = lines + math.max(1, math.ceil(all * 1.04 / w))
  end
  if self._max and self._max > 0 then lines = math.min(lines, self._max) end
  return lines
end
function FontString:wrapHeight(w) return self:lineCount(w) * (self._size or 12) * 1.2 end
function FontString:autoSize() if (self._text or "") == "" then return 0, (self._size or 12) * 1.2 end return self:GetStringWidth(), (self._size or 12) * 1.2 end
function FontString:GetStringHeight() return self:wrapHeight(self._w > 0 and self._w or #self._pts > 1 and self:GetWidth() or 99999) end
inherit(FontString, Region)

function Anim:SetDuration(d) self._d = num(d, "duration") end function Anim:SetOrder() end function Anim:SetFromAlpha(v) num(v, "alpha") end function Anim:SetToAlpha(v) num(v, "alpha") end
function Anim:SetOffset(x, y) num(x, "x"); num(y, "y") end function Anim:SetDegrees(d) num(d, "deg") end function Anim:SetSmoothing() end function Anim:SetStartDelay(d) num(d, "delay") end function Anim:SetEndDelay() end
function Anim:SetScaleFrom(a, b) num(a, "s") end function Anim:SetScaleTo(a, b) num(a, "s") end function Anim:SetOrigin() end function Anim:SetTarget() end function Anim:SetChildKey() end
function Anim:SetScript(k, fn) self._scripts[k] = fn end
function AnimGroup:CreateAnimation(t) if not ({ Alpha = 1, Translation = 1, Scale = 1, Rotation = 1 })[t] then error("no animation " .. tostring(t), 2) end local a = new(Anim, t, self); self._anims[#self._anims + 1] = a; return a end
function AnimGroup:Play() self._playing = true; W.played = (W.played or 0) + 1 end function AnimGroup:Stop() self._playing = false end function AnimGroup:Finish() self._playing = false end function AnimGroup:IsPlaying() return self._playing == true end
function AnimGroup:SetLooping(m) self._loop = m end function AnimGroup:SetToFinalAlpha() end function AnimGroup:Restart() self._playing = true end
function AnimGroup:SetScript(k, fn) self._scripts[k] = fn end

function Frame:CreateTexture(name, layer, _, sub) local t = new(Texture, "Texture", self); t._layer, t._sub = layer or "ARTWORK", sub or 0; self._regions[#self._regions + 1] = t; return t end
function Frame:CreateMaskTexture() return new(Texture, "MaskTexture", self) end
function Frame:CreateFontString(name, layer, tmpl) local t = new(FontString, "FontString", self); t._layer = layer or "ARTWORK"; if tmpl then t:SetFontObject(tmpl) end self._regions[#self._regions + 1] = t; return t end
local SCRIPTS = {}
for s in ("OnShow OnHide OnUpdate OnEvent OnEnter OnLeave OnMouseDown OnMouseUp OnMouseWheel OnDragStart OnDragStop OnSizeChanged OnKeyDown OnKeyUp OnLoad OnAttributeChanged OnReceiveDrag"):gmatch("%S+") do SCRIPTS[s] = true end
local MORE = { Button = "OnClick PreClick PostClick OnDoubleClick", CheckButton = "OnClick PreClick PostClick OnDoubleClick", EditBox = "OnTextChanged OnEnterPressed OnEscapePressed OnEditFocusGained OnEditFocusLost OnTabPressed OnChar", Slider = "OnValueChanged", StatusBar = "OnValueChanged",
  Cooldown = "OnCooldownDone", PlayerModel = "OnModelLoaded", ScrollFrame = "OnVerticalScroll", ScrollingMessageFrame = "OnHyperlinkClick OnHyperlinkEnter OnHyperlinkLeave" }
local function script(f, s) if not (SCRIPTS[s] or (MORE[f._kind] and MORE[f._kind]:find(s, 1, true))) then error(f._kind .. " has no script " .. tostring(s), 3) end end
function Frame:SetScript(s, fn) script(self, s); self._scripts[s] = fn; if s == "OnUpdate" then W.updates = W.updates or {}; W.updates[self] = fn and true or nil elseif s == "OnSizeChanged" and fn then sized[#sized + 1] = self end end
function Frame:GetScript(s) return self._scripts[s] end
function Frame:HasScript(s) return SCRIPTS[s] == true end
function Frame:HookScript(s, fn) script(self, s); self._hooks = self._hooks or {}; self._hooks[s] = self._hooks[s] or {}; table.insert(self._hooks[s], fn) end
function W.Run(f, s, ...)
  if f._scripts[s] then W.call(f._scripts[s], f, ...) end
  if f._hooks and f._hooks[s] then for _, fn in ipairs(f._hooks[s]) do W.call(fn, f, ...) end end
end
W.badEvents = {}
function Frame:RegisterEvent(e) if W.badEvents[e] then error("unknown event " .. e, 2) end if e == "COMBAT_LOG_EVENT_UNFILTERED" then error("the combat log is forbidden", 2) end self._events[e] = true; W.events[e] = W.events[e] or {}; W.events[e][self] = true end
function Frame:RegisterUnitEvent(e, u, u2) self:RegisterEvent(e); self._events[e] = { [u] = true, [u2 or u] = true } end
function Frame:UnregisterEvent(e) self._events[e] = nil; if W.events[e] then W.events[e][self] = nil end end
function Frame:UnregisterAllEvents() for e in pairs(self._events) do if W.events[e] then W.events[e][self] = nil end end self._events = {} end
function Frame:IsEventRegistered(e) return self._events[e] ~= nil end
for m in ("SetFrameStrata SetFrameLevel EnableMouse SetToplevel SetClampedToScreen EnableMouseWheel EnableKeyboard SetMouseClickEnabled SetMouseMotionEnabled SetHitRectInsets SetClampRectInsets SetPropagateMouseClicks SetPropagateMouseMotion StartMoving StopMovingOrSizing SetUserPlaced SetResizeBounds SetClipsChildren SetFlattensRenderLayers RegisterForDrag SetDontSavePosition Raise Lower SetFixedFrameStrata SetFixedFrameLevel SetHyperlinksEnabled"):gmatch("%S+") do Frame[m] = function(self, v) self["_" .. m] = v end end
function Frame:SetHitRectInsets(...) self._hit = { ... } end function Frame:GetHitRectInsets() return unpack(self._hit or { 0, 0, 0, 0 }) end
function Frame:SetPropagateKeyboardInput(v) if W.combat then error("blocked in a fight: SetPropagateKeyboardInput", 2) end end
function Frame:EnableKeyboard(v) self._keyboard = v end
function Frame:GetFrameLevel() return self._SetFrameLevel or (self._parent and self._parent.GetFrameLevel and self._parent:GetFrameLevel() + 1 or 0) end
function Frame:GetFrameStrata() local f = self; while f do if f._SetFrameStrata then return f._SetFrameStrata end f = f._parent end return "MEDIUM" end
function Frame:SetMovable() end function Frame:SetResizable() end function Frame:IsMovable() return true end function Frame:IsMouseWheelEnabled() return self._EnableMouseWheel == true end function Frame:IsMouseEnabled() return self._EnableMouse == true end
function Frame:SetAttribute(k, v) guard(self, "SetAttribute"); self._attr[k] = v; if self._scripts.OnAttributeChanged then W.call(self._scripts.OnAttributeChanged, self, k, v) end end
function Frame:GetAttribute(k) return self._attr[k] end
function Frame:GetChildren() return unpack(self._kids) end function Frame:GetNumChildren() return #self._kids end function Frame:GetRegions() return unpack(self._regions) end
function Frame:Execute(code) guard(self, "Execute"); assert(loadstring(code)); self._ran = code end
function Frame:WrapScript(f, s, code, post) assert(loadstring(code)); f._wrapped = f._wrapped or {}; f._wrapped[s] = code end
function Frame:SetFrameRef(k, f) guard(self, "SetFrameRef"); self._attr["frameref-" .. k] = f end
inherit(Frame, Region)

function StatusBar:SetStatusBarTexture(t) if rawtype(t) == "string" then W.files[t] = true end self._bartex = self._bartex or new(Texture, "Texture", self); self._bartex._pts = {}; self._bartex._pts[1] = { "LEFT", self, "LEFT", 0, 0 }; self._bartex._tex = t end
function StatusBar:GetStatusBarTexture() return self._bartex end
function StatusBar:SetStatusBarColor(r, g, b, a) self._color = { num(peek(r), "color"), peek(g), peek(b), peek(a) or 1 } end
function StatusBar:GetStatusBarColor() local c = self._color or { 1, 1, 1, 1 } return c[1], c[2], c[3], c[4] end
function StatusBar:SetMinMaxValues(a, b) self._min, self._maxv = num(peek(a), "min"), num(peek(b), "max") end
function StatusBar:GetMinMaxValues() return self._min or 0, self._maxv or 1 end
function StatusBar:SetValue(v) self._value = num(peek(v), "value") end
function StatusBar:GetValue() return self._value end
function StatusBar:SetOrientation(o) self._orient = o end function StatusBar:SetReverseFill(v) self._rev = v end function StatusBar:SetFillStyle() end function StatusBar:SetRotatesTexture() end function StatusBar:GetOrientation() return self._orient or "HORIZONTAL" end function StatusBar:GetReverseFill() return self._rev and true or false end
function StatusBar:SetTimerDuration(d, _, dir) if rawtype(d) ~= "table" or not d.isDuration then error("SetTimerDuration needs a duration object", 2) end self._timer, self._dir = d, dir; self._min, self._maxv = 0, 1; self._value = .5 end
inherit(StatusBar, Frame)

function Button:RegisterForClicks(...) guard(self, "RegisterForClicks"); self._clicks = { ... } end
function Button:SetText(t) end function Button:SetEnabled(v) self._enabled = v end function Button:Enable() self._enabled = true end function Button:Disable() self._enabled = false end function Button:IsEnabled() return self._enabled ~= false end
function Button:SetNormalTexture(t) self._normal = self._normal or new(Texture, "Texture", self) end function Button:GetNormalTexture() return self._normal end
function Button:SetPushedTexture(t) self._pushed = self._pushed or new(Texture, "Texture", self) end function Button:GetPushedTexture() return self._pushed end
function Button:SetHighlightTexture(t) self._high = self._high or new(Texture, "Texture", self) end function Button:GetHighlightTexture() return self._high end
function Button:SetCheckedTexture() end function Button:SetChecked(v) self._checked = v end function Button:GetChecked() return self._checked end
function Button:LockHighlight() end function Button:UnlockHighlight() end function Button:SetButtonState() end function Button:SetPushedTextOffset() end
function Button:Click(btn, down) if self._enabled == false then return end if self._hooks and self._hooks.PreClick then for _, fn in ipairs(self._hooks.PreClick) do W.call(fn, self, btn or "LeftButton", down) end end W.Run(self, "OnClick", btn or "LeftButton", down or false) end
inherit(Button, Frame)
function EditBox:SetFont(f, s, fl) return FontString.SetFont(self, f, s, fl) end function EditBox:SetTextColor() end function EditBox:SetAutoFocus() end function EditBox:SetMaxLetters() end function EditBox:SetNumeric() end function EditBox:SetMultiLine() end function EditBox:SetTextInsets() end function EditBox:SetJustifyH() end
function EditBox:GetTextColor() return 1, 1, 1, 1 end
function EditBox:GetText() return self._text or "" end function EditBox:SetText(t) self._text = rawtostring(peek(t) or ""); W.Run(self, "OnTextChanged", false) end function EditBox:GetNumber() return tonumber(self._text) or 0 end
function EditBox:SetFocus() self._focus = true; W.Run(self, "OnEditFocusGained") end function EditBox:ClearFocus() self._focus = false; W.Run(self, "OnEditFocusLost") end function EditBox:HasFocus() return self._focus == true end function EditBox:HighlightText() end function EditBox:SetCursorPosition() end function EditBox:SetFontObject() self._font, self._size = "Fonts\\FRIZQT__.TTF", 12 end
inherit(EditBox, Frame)
function Slider:SetOrientation() end function Slider:SetMinMaxValues(a, b) self._min, self._maxv = num(a, "min"), num(b, "max") end function Slider:SetValueStep(s) num(s, "step") end function Slider:SetObeyStepOnDrag() end
function Slider:SetThumbTexture(t) self._thumb = t; t._pts = { { "CENTER", self, "LEFT", 0, 0 } } end function Slider:GetThumbTexture() return self._thumb end
function Slider:SetValue(v) v = math.min(math.max(num(v, "value"), self._min or 0), self._maxv or 1); local was = self._value; self._value = v
  if self._thumb then local s = self; local f = (v - self._min) / math.max(self._maxv - self._min, 1e-9); self._thumb._pts = { { "CENTER", self, "LEFT", 8 + f * math.max(self._w - 16, 0), 0 } } end
  if was ~= v then W.Run(self, "OnValueChanged", v, false) end end
function Slider:GetValue() return self._value or 0 end function Slider:GetMinMaxValues() return self._min, self._maxv end
inherit(Slider, Frame)
function ScrollFrame:SetScrollChild(c) self._child = c; c._scroll = self; c._pts = { { "TOPLEFT", self, "TOPLEFT", 0, 0 } } end function ScrollFrame:GetScrollChild() return self._child end
function ScrollFrame:SetVerticalScroll(v) self._v = num(v, "scroll"); self._child._pts = { { "TOPLEFT", self, "TOPLEFT", 0, v } }; W.dirty(self) end function ScrollFrame:GetVerticalScroll() return self._v or 0 end
function ScrollFrame:GetVerticalScrollRange() return math.max(self._child:GetHeight() - self:GetHeight(), 0) end function ScrollFrame:UpdateScrollChildRect() end function ScrollFrame:SetHorizontalScroll() end
inherit(ScrollFrame, Frame)
function Cooldown:SetCooldown(s, d) if SECRET[s] or SECRET[d] then error("SetCooldown refuses hidden numbers", 2) end num(s, "start"); num(d, "duration"); self._cd = d > 0 and { s, d } or nil end
function Cooldown:SetCooldownFromDurationObject(o) if rawtype(o) ~= "table" or not o.isDuration then error("needs a duration object", 2) end self._cd = { o.s, o.d } end
function Cooldown:Clear() self._cd = nil end function Cooldown:GetCooldownDuration() return self._cd and self._cd[2] * 1000 or 0 end
for m in ("SetDrawEdge SetDrawBling SetDrawSwipe SetSwipeColor SetSwipeTexture SetReverse SetHideCountdownNumbers SetCountdownAbbrevThreshold SetUseCircularEdge SetRotation SetEdgeTexture SetCountdownFont Pause Resume SetMinimumCountdownDuration"):gmatch("%S+") do Cooldown[m] = function(self, v) self["_" .. m] = v end end
function Cooldown:GetCountdownFontString() self._num = self._num or new(FontString, "FontString", self); return self._num end
inherit(Cooldown, Frame)
for m in ("SetUnit SetAnimation SetPortraitZoom SetPosition SetFacing SetCamDistanceScale ClearModel RefreshUnit SetModelAlpha SetAnimationBlendOperation"):gmatch("%S+") do Model[m] = function(self, v) self["_" .. m] = v end end
function Model:HasAnimation() return true end
inherit(Model, Frame)

local AC = {}
for m in ("SetUnit SetEnabled SetAuraGroupEnabled SetAuraGroupMaxFrameCount SetAuraGroupCandidateFilters SetFlowLayoutAnchorPoint SetFlowLayoutGrowthDirection SetIcon SetDurationCooldown SetApplicationCount AddDispelTypeTexture SetDispelTypeText"):gmatch("%S+") do AC[m] = function(self, v) self["_" .. m] = v end end
local function auraButton(c) if C_Secrets.ShouldAurasBeSecret() then error("aura buttons can't be made now") end return CreateFrame("AuraContainer", nil, c) end
function AC:AddAuraGroup(k, f, o) o.initializeFrame(auraButton(self)) end function AC:AddAuraSlot(k, f, o) o.initializeFrame(auraButton(self)) end
inherit(AC, Frame)
W.headers = {}
local SM = {}
for m in ("SetMaxLines SetJustifyH SetIndentedWordWrap SetFading SetTimeVisible SetFadeDuration SetSpacing SetShadowOffset"):gmatch("%S+") do SM[m] = function(self, v) self["_" .. m] = v end end
function SM:SetFont(f, s, fl) return FontString.SetFont(self, f, s, fl) end function SM:AddMessage(t) self._msg = self._msg or {}; self._msg[#self._msg + 1] = t end function SM:Clear() self._msg = {}; self._off = 0 end
function SM:ScrollUp() self._off = (self._off or 0) + 1 end function SM:ScrollDown() self._off = math.max((self._off or 0) - 1, 0) end function SM:ScrollToBottom() self._off = 0 end function SM:ScrollToTop() self._off = #(self._msg or {}) end function SM:GetScrollOffset() return self._off or 0 end function SM:SetScrollOffset(n) self._off = n end
inherit(SM, Frame)
local CLASSES = { ScrollingMessageFrame = SM, AuraContainer = AC, Frame = Frame, Button = Button, CheckButton = Button, StatusBar = StatusBar, EditBox = EditBox, Slider = Slider, ScrollFrame = ScrollFrame, Cooldown = Cooldown, PlayerModel = Model, GameTooltip = Frame }
local SECURE = { SecureActionButtonTemplate = 1, SecureUnitButtonTemplate = 1, SecureHandlerStateTemplate = 1, SecureHandlerBaseTemplate = 1, SecureGroupHeaderTemplate = 1, SecureHandlerAttributeTemplate = 1, SecureHandlerShowHideTemplate = 1, SecureHandlerEnterLeaveTemplate = 1, SecureHandlerMouseWheelTemplate = 1, SecureHandlerDragTemplate = 1, SecureHandlerClickTemplate = 1, SecureHandlerMouseUpDownTemplate = 1, MainMenuFrameButtonTemplate = 0, CooldownFrameTemplate = 0, CustomAuraContainerTemplate = 0, BackdropTemplate = 0, SecureGroupPetHeaderTemplate = 1, ActionButtonTemplate = 0, GameTooltipTemplate = 0 }
W.SECURE = SECURE
function CreateFrame(kind, name, parent, template)
  local class = CLASSES[kind] or error("no frame type " .. tostring(kind), 2)
  local f = new(class, kind, parent)
  f._name = name
  if name then _G[name] = f end
  if parent then parent._kids[#parent._kids + 1] = f end
  for t in (template or ""):gmatch("[^, ]+") do
    if SECURE[t] == nil then error("template doesn't exist on Forever (or isn't known here): " .. t, 2) end
    if SECURE[t] == 1 then if W.combat then error("a protected frame can't be made in a fight", 2) end f._protected = true; f._template = t end
  end
  local p = parent
  if f._protected then while p and p ~= UIParent do p._protected = true; p = p._parent end end      -- (frames that hold protected ones become protected)
  W.frames[#W.frames + 1] = f
  if f._template == "SecureGroupHeaderTemplate" or f._template == "SecureGroupPetHeaderTemplate" then
    f._shown = false; W.headers[#W.headers + 1] = f
    local show, set = f.Show, f.SetAttribute
    rawset(f, "Show", function(self) show(self); W.fill(self) end); rawset(f, "SetAttribute", function(self, k, v) set(self, k, v); if not k:find("^child") and self._shown then W.fill(self) end end)
  end
  return f
end
function W.call(fn, ...) local r = { pcall(fn, ...) }; if not r[1] then W.errors[#W.errors + 1] = r[2]; if W.loud then print("ERR", r[2]) end end return unpack(r, 2) end

UIParent = CreateFrame("Frame", "UIParent"); UIParent._abs = { 0, 0, 1920, 1080 }; UIParent._w, UIParent._h = 1920, 1080
WorldFrame = CreateFrame("Frame", "WorldFrame"); WorldFrame._abs = { 0, 0, 1920, 1080 }
Minimap = CreateFrame("Frame", "Minimap", UIParent); Minimap:SetSize(140, 140); Minimap:SetPoint("TOPRIGHT", -20, -20)
function Minimap:GetZoom() return 0 end function Minimap:SetZoom() end function Minimap:GetZoomLevels() return 6 end function Minimap:SetMaskTexture() end function Minimap:SetPlayerTexture() end function Minimap:PingLocation() end
GameTooltip = CreateFrame("GameTooltip", "GameTooltip", UIParent)
GameTooltip.lines = {}
function GameTooltip:SetOwner(o) self.owner, self.lines = o, {} end function GameTooltip:SetText(t) self.lines = { rawtostring(peek(t)) } end function GameTooltip:AddLine(t) self.lines[#self.lines + 1] = rawtostring(peek(t)) end function GameTooltip:AddDoubleLine(a, b) self.lines[#self.lines + 1] = rawtostring(peek(a)) .. "  " .. rawtostring(peek(b)) end
function GameTooltip:ClearLines() self.lines = {} end function GameTooltip:NumLines() return #self.lines end
for m in ("SetInventoryItem SetSpellByID SetItemByID SetHyperlink SetAction SetUnit SetBagItem SetPetAction SetShapeshift SetUnitAura SetTotem AddTexture SetMinimumWidth"):gmatch("%S+") do GameTooltip[m] = function(self, ...) self.what = { m, ... }; return true end end
DEFAULT_CHAT_FRAME = CreateFrame("Frame", "ChatFrame1", UIParent)
function DEFAULT_CHAT_FRAME:AddMessage(t) W.chat[#W.chat + 1] = plain(peek(t)) end
DEFAULT_CHAT_FRAME:SetSize(400, 180); DEFAULT_CHAT_FRAME:SetPoint("BOTTOMLEFT", 30, 60)
function W.chatTypes() W.maybe.ChatTypeInfo = 1; ChatTypeInfo = {}; for i, t in ipairs({ "SAY", "PARTY", "RAID", "GUILD", "WHISPER", "CHANNEL2", "LOOT", "MONEY", "SYSTEM" }) do ChatTypeInfo[t] = { id = i } end end
function W.gameChat(t, k) ChatFrame1:AddMessage(t, 1, 1, 1, ChatTypeInfo[k].id) end
UISpecialFrames, SlashCmdList, StaticPopupDialogs = {}, {}, {}
STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
RAID_CLASS_COLORS = {}
for c, h in pairs({ WARRIOR = "c69b6d", PALADIN = "f48cba", HUNTER = "aad372", ROGUE = "fff468", PRIEST = "ffffff", SHAMAN = "0070dd", MAGE = "3fc7eb", WARLOCK = "8788ee", DRUID = "ff7c0a" }) do
  RAID_CLASS_COLORS[c] = { r = tonumber(h:sub(1, 2), 16) / 255, g = tonumber(h:sub(3, 4), 16) / 255, b = tonumber(h:sub(5, 6), 16) / 255, colorStr = "ff" .. h } end

-- ------------------------------------------------------------ time and events
function GetTime() return W.now end
function time() return 1798337000 + math.floor(W.now) end
C_Timer = { After = function(d, fn) W.timers[#W.timers + 1] = { W.now + d, fn } end }
function C_Timer.NewTimer(d, fn) local t = { W.now + d, fn }; W.timers[#W.timers + 1] = t; return { Cancel = function() t.dead = true end } end
function W.Step(dt)
  W.now = W.now + dt
  local due = {}
  for i = #W.timers, 1, -1 do local t = W.timers[i]; if t[1] <= W.now + 1e-9 then table.remove(W.timers, i); if not t.dead then table.insert(due, 1, t[2]) end end end
  for _, fn in ipairs(due) do W.call(fn) end
  W.Sizes()
  local run = {}
  for f in pairs(W.updates or {}) do if f:IsVisible() then run[#run + 1] = f end end
  for _, f in ipairs(run) do W.Run(f, "OnUpdate", dt) end
end
function W.Wait(sec) local n = math.max(1, math.floor(sec / 0.1 + .5)); for _ = 1, n do W.Step(sec / n) end end
function W.Event(e, ...)
  local unit = ...
  local list = {}
  for f in pairs(W.events[e] or {}) do list[#list + 1] = f end
  table.sort(list, function(a, b) return a._id < b._id end)
  for _, f in ipairs(list) do local r = f._events[e]; if r == true or (r and r[unit]) then W.Run(f, "OnEvent", e, ...) end end
  W.Sizes()
end
function W.Fight(on) if on then W.Event("PLAYER_REGEN_DISABLED"); W.combat = true else W.combat = false; W.Event("PLAYER_REGEN_ENABLED") end end
function W.Listening(e) local n = 0; for _ in pairs(W.events[e] or {}) do n = n + 1 end return n end
function InCombatLockdown() return W.combat end
function geterrorhandler() return function(e) W.errors[#W.errors + 1] = e; if W.loud then print("ERR", e) end end end
function hooksecurefunc(t, name, fn) if rawtype(t) == "string" then t, name, fn = _G, t, name end local old = t[name] or error("nothing to hook: " .. tostring(name), 2); t[name] = function(...) local r = { old(...) }; W.call(fn, ...); return unpack(r) end end
function RegisterStateDriver(f, k, v) if W.combat then error("blocked in a fight: RegisterStateDriver", 2) end f._drivers = f._drivers or {}; f._drivers[k] = v end
function UnregisterStateDriver(f, k) if W.combat then error("blocked in a fight", 2) end if f._drivers then f._drivers[k] = nil end end
RegisterAttributeDriver, UnregisterAttributeDriver = RegisterStateDriver, UnregisterStateDriver
function RegisterUnitWatch(f) if W.combat then error("blocked in a fight", 2) end f._watched = true end function UnregisterUnitWatch(f) f._watched = nil end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
tinsert, tremove, strsplit = table.insert, table.remove, function(d, s) local o = {}; for p in (s .. d):gmatch("(.-)%" .. d) do o[#o + 1] = p end return unpack(o) end
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
date = os.date
function GetCursorPosition() return W.cursor[1], W.cursor[2] end
function IsShiftKeyDown() return W.shift == true end function IsControlKeyDown() return W.ctrl == true end function IsAltKeyDown() return W.alt == true end function IsModifierKeyDown() return W.shift or W.ctrl or W.alt or false end
function IsMouseButtonDown() return W.mouse == true end
C_CVar = { GetCVar = function(k) return W.cvars[k] end, SetCVar = function(k, v) W.cvars[k] = rawtostring(v); return true end, GetCVarBool = function(k) return W.cvars[k] == "1" end }
function PlaySound(id) W.sounds = (W.sounds or 0) + 1; W.lastSound = id; return true end function PlaySoundFile(f) if not f:find("Interface") then error("odd sound file") end W.files[f] = true; W.sounds = (W.sounds or 0) + 1; return true end
SOUNDKIT = setmetatable({}, { __index = function(_, k) return 1 end })
function GetFramerate() return 60 end function GetNetStats() return 0, 0, 32, 41 end
ColorPickerFrame = { SetupColorPickerAndShow = function(_, t) W.picker = t end, GetColorRGB = function() return 1, .5, 0 end }
C_AddOns = { IsAddOnLoaded = function(n) return W.loaded and W.loaded[n] or false end, GetAddOnMetadata = function() return "" end }
function W.Duration(s, d) return { isDuration = true, s = s, d = d, GetRemainingDuration = function() return W.combat and W.Hide(s + d - W.now) or s + d - W.now end, GetTotalDuration = function() return W.combat and W.Hide(d) or d end, IsZero = function() return d == 0 end } end
C_CurveUtil = { CreateColorCurve = function() local c = { pts = {} }; function c:AddPoint(x, col) c.pts[#c.pts + 1] = { x, col } end function c:SetType() end function c:Evaluate(x) local r = c.pts[1][2]; for _, p in ipairs(c.pts) do if peek(x) >= p[1] then r = p[2] end end return r end return c end,
  CreateCurve = function() local c = { pts = {} }; function c:AddPoint(x, y) c.pts[#c.pts + 1] = { x, y } end function c:SetType(t) c.t = t end function c:Evaluate(x) x = peek(x); local a = c.pts[1]; local r = a[2]
    for _, p in ipairs(c.pts) do if x >= p[1] then r = p[2]; a = p elseif c.t ~= 1 then r = a[2] + (p[2] - a[2]) * (x - a[1]) / (p[1] - a[1]); break end end return W.Hide(r) end return c end,
  EvaluateColorFromBoolean = function(v, a, b) if peek(v) then return a end return b end }
Enum = { SpellBookSpellBank = { Player = 0, Pet = 1 }, SpellBookItemType = { Spell = 1, FutureSpell = 2 }, LuaCurveType = { Linear = 0, Step = 1 }, StatusBarTimerDirection = { ElapsedTime = 0, RemainingTime = 1 }, StatusBarInterpolation = { Immediate = 0 }, ItemQuality = { Poor = 0, Common = 1, Uncommon = 2, Rare = 3, Epic = 4 }, PowerType = { Mana = 0, Rage = 1, Focus = 2, Energy = 3, ComboPoints = 4 } }
function CreateColor(r, g, b, a) return { r = r, g = g, b = b, a = a or 1, GetRGB = function() return r, g, b end, GetRGBA = function() return r, g, b, a or 1 end } end

-- ------------------------------------------------------------ the player
W.player = { name = "Fatedfr", realm = "Emberfall", class = "SHAMAN", level = 42, money = 1234567, hp = 1800, hpMax = 2400, power = { [0] = 1500 }, powerMax = { [0] = 3000 }, ptype = 0, ptoken = "MANA" }
W.units = {}
local function U(u) if u == "player" then return W.player end return W.units[u] end
function UnitName(u) local x = U(u); if x then return x.name, x.second or x.realm ~= W.player.realm and x.realm or nil end end
UnitNameUnmodified = UnitName
function GetRealmName() return W.player.realm end
function UnitExists(u) return U(u) ~= nil end
function UnitClass(u) local x = U(u); if x then return x.class:sub(1, 1) .. x.class:sub(2):lower(), x.class, 1 end end
function UnitLevel(u) local x = U(u); return x and x.level or 0 end
function UnitGUID(u) local x = U(u); return x and (x.guid or "Player-1-" .. x.name) end
function UnitIsUnit(a, b) return U(a) ~= nil and U(a) == U(b) end
function UnitIsPlayer(u) local x = U(u); return x ~= nil and not x.npc end
function UnitIsDeadOrGhost(u) local x = U(u); return x ~= nil and x.dead == true end UnitIsDead = UnitIsDeadOrGhost
function UnitIsConnected(u) local x = U(u); return x ~= nil and x.offline ~= true end
function UnitIsFriend(a, b) local x = U(b); return x ~= nil and not x.enemy end
function UnitCanAttack(a, b) local x = U(b); return x ~= nil and x.enemy == true end
function UnitAffectingCombat(u) if u == "player" then return W.combat end local x = U(u); return x and x.combat or false end
function UnitHealth(u) local x = U(u); return x and W.Hide(x.hp or 100) or 0 end
function UnitHealthMax(u) local x = U(u); return x and W.Hide(x.hpMax or 100) or 0 end
function UnitHealthPercent(u, _, curve) local x = U(u) or { hp = 0, hpMax = 1 }; local p = (x.hp or 100) / (x.hpMax or 100); if curve then return curve:Evaluate(p) end return W.Hide(p) end
function UnitPower(u, t) local x = U(u); return W.Hide(x and x.power and x.power[t or x.ptype or 0] or 0) end
function UnitPowerMax(u, t) local x = U(u); return W.Hide(x and x.powerMax and x.powerMax[t or x.ptype or 0] or 0) end
function UnitPowerPercent(u, t, _, curve) local x = U(u); if u == "player" and t == 4 and W.combo then return curve:Evaluate(W.combat and W.Hide(W.combo / 5) or W.combo / 5) end t = t or x.ptype or 0; local p = (x.power and x.power[t] or 0) / math.max(x.powerMax and x.powerMax[t] or 1, 1); if curve then return curve:Evaluate(p) end return W.Hide(p) end
function UnitPowerType(u) local x = U(u); return x and x.ptype or 0, x and x.ptoken or "MANA" end
function GetComboPoints() return W.combo and (W.combat and W.Hide(W.combo) or W.combo) or 0 end
function GetMoney() return W.player.money end
function UnitXP() return W.xp or 12000 end function UnitXPMax() return 48000 end function GetXPExhaustion() return W.rested end function GetMaxPlayerLevel() return 60 end function IsResting() return false end
function AbbreviateNumbers(v) v = peek(v); return v >= 10000 and ("%.0fK"):format(v / 1000) or ("%d"):format(v) end
C_StringUtil = { TruncateWhenZero = function(v) v = peek(v); return W.Hide(v == 0 and "" or rawtostring(v)) end }
function GetNumGroupMembers() return W.group or 0 end function IsInRaid() return W.raid == true end function IsInGroup() return (W.group or 0) > 0 end function IsInGuild() return W.guild ~= nil end
function IsInInstance() return W.inst ~= nil, W.inst or "none" end function GetInstanceInfo() return "Place", W.inst or "none" end
-- pictures, spells, items: filled by tests
W.spells, W.items, W.cds, W.bags, W.gear, W.known = {}, {}, {}, {}, {}, {}
C_Spell = { GetSpellName = function(id) local h = issecretvalue(id); local s = W.spells[W.Peek(id)]; if s and h then return W.Hide(s.name) end return s and s.name end, GetSpellTexture = function(id) local s = W.spells[id]; return s and (s.icon or 136000 + id % 90) end,
  GetSpellInfo = function(k) for id, s in pairs(W.spells) do if id == k or s.name == k then return { name = s.name, spellID = id, iconID = s.icon or 136000 + id % 90, castTime = s.cast or 0 } end end end,
  GetSpellCooldown = function(id) local c = W.cds[id]; local on = c ~= nil and c[1] + c[2] > W.now; return { startTime = W.combat and W.Hide(on and c[1] or 0) or (on and c[1] or 0), duration = W.combat and W.Hide(on and c[2] or 0) or (on and c[2] or 0), isActive = on, isOnGCD = on and c[3] == true, isEnabled = true, modRate = 1 } end,
  GetSpellCooldownDuration = function(id) local c = W.cds[id]; if c and c[1] + c[2] > W.now then return W.Duration(c[1], c[2]) end return W.Duration(0, 0) end,
  GetSpellPowerCost = function(id) local s = W.spells[id]; if s and s.cost then return { { type = s.ctype or 0, cost = s.cost } } end return {} end, GetSpellSubtext = function(id) local s = W.spells[id]; return s and s.rank or "" end,
  IsSpellHelpful = function(id) local s = W.spells[W.Peek(id)]; local v = s ~= nil and s.helps == true; if issecretvalue(id) then return W.Hide(v) end return v end, IsSpellImportant = function(id) local s = W.spells[W.Peek(id)]; local v = s ~= nil and s.lethal == true; if issecretvalue(id) then return W.Hide(v) end return v end,
  IsSpellUsable = function(id) return true, false end, IsSpellHarmful = function() return false end, DoesSpellExist = function(id) return W.spells[id] ~= nil end, RequestLoadSpellData = function() end, GetSpellCharges = function() end, IsSpellInRange = function(id, u) local x = W.units[u or "target"]; if x and x.far and (id == 1752 or id == 1082) then return x.far <= 5 end return true end, IsCurrentSpell = function(k) return W.current == k end, GetSpellDescription = function(id) local s = W.spells[id]; return s and s.text or "" end }
function IsPlayerSpell(id) return W.known[id] == true end
function W.Book() local o = {}; for id in pairs(W.known) do if W.spells[id] then o[#o + 1] = id end end table.sort(o) return o end
C_SpellBook = { IsSpellKnown = function(id) return W.known[id] == true end, GetNumSpellBookSkillLines = function() return 2 end, GetSpellBookSkillLineInfo = function(i) return { name = i == 1 and "General" or "Class", itemIndexOffset = 0, numSpellBookItems = i == 1 and 0 or #W.Book() } end,
  GetSpellBookItemInfo = function(i) local id = W.Book()[i]; return id and { spellID = id, name = W.spells[id].name, subName = W.spells[id].rank, isPassive = W.spells[id].passive or false, itemType = 1 } end, GetSpellBookItemName = function(i) local id = W.Book()[i]; return id and W.spells[id].name end, PickupSpellBookItem = function() end }
function GetSpellBaseCooldown(id) local s = W.spells[id]; return s and (s.base or 0) * 1000 or 0, 1500 end
C_Item = { GetItemInfo = function(k) local i = W.items[tonumber(k) or tonumber(rawtostring(k):match("item:(%d+)"))]; if i then return i.name, "|cffffffff|Hitem:" .. i.id .. "|h[" .. i.name .. "]|h|r", i.q or 1, i.ilvl or 10, i.req or 1, "Item", "Item", 20, i.loc or "", i.icon or 134000, i.price or 0 end end,
  GetItemInfoInstant = function(k) local id = tonumber(k) or tonumber(rawtostring(k):match("item:(%d+)")); local i = W.items[id]; if i then return id, "Item", "Item", i.loc or "", i.icon or 134000, i.class or 0, 0 end end,
  GetItemIconByID = function(id) local i = W.items[id]; return i and (i.icon or 134000) end, GetItemNameByID = function(id) local i = W.items[id]; return i and i.name end, GetItemCount = function(id) local n = 0; for _, b in pairs(W.bags) do for _, s in pairs(b) do if s.itemID == id then n = n + s.stackCount end end end return n end,
  GetItemQualityByID = function(id) local i = W.items[id]; return i and i.q or 1 end, RequestLoadItemDataByID = function() end, GetItemSpell = function(id) local i = W.items[id]; if i and i.spell then return "Use", i.spell end end }
C_Container = { ContainerIDToInventoryID = function(b) return 30 + b end, GetContainerNumSlots = function(b) return b == 0 and 16 or (b >= 1 and b <= 4 and (W.bagSize or 0)) or 0 end, GetContainerNumFreeSlots = function(b) local n = C_Container.GetContainerNumSlots(b); for _ in pairs(W.bags[b] or {}) do n = n - 1 end return n, 0 end,
  GetContainerItemInfo = function(b, s) return W.bags[b] and W.bags[b][s] end, GetContainerItemID = function(b, s) local i = W.bags[b] and W.bags[b][s]; return i and i.itemID end, GetContainerItemLink = function(b, s) local i = W.bags[b] and W.bags[b][s]; return i and "item:" .. i.itemID end,
  GetItemCooldown = function(id) local c = W.cds["i" .. id]; if c then return c[1], c[2], 1 end return 0, 0, 1 end, UseContainerItem = function() error("UseContainerItem is blocked for addons", 2) end }
function GetInventoryItemID(_, s) return W.gear[s] and W.gear[s].id end function GetInventoryItemLink(_, s) return W.gear[s] and "item:" .. W.gear[s].id end function GetInventoryItemTexture(_, s) return W.gear[s] and 135000 end function GetInventoryItemTexture(_, s) return W.gear[s] and 133633 or nil end function PutItemInBackpack() end function PutItemInBag() end function PickupBagFromSlot() end
function GetInventoryItemDurability(s) local g = W.gear[s]; if g then return g.cur, g.max end end function GetInventoryItemCooldown(_, s) local g = W.gear[s]; if g and g.cd then return g.cd[1], g.cd[2], 1 end return 0, 0, 1 end
function GetInventoryItemQuality(_, s) return W.gear[s] and W.gear[s].q or nil end function GetInventoryItemCount(_, s) return W.gear[s] and W.gear[s].n or 1 end function GetInventorySlotInfo(n) return ({ AmmoSlot = 0 })[n] or 1, 0 end
function UnitCastingInfo(u) local z = W.casts and W.casts[u]; if z and not z.channel then local h = z.hide and W.Hide or function(v) return v end; return h(z.name), h(z.name), 136000, h(z.s * 1000), h((z.s + z.d) * 1000), false, "id", h(z.no or false), h(z.id or 1), 1 end local c = W.cast; if u == "player" and c and not c.channel then return c.name, c.name, 136000, c.s * 1000, (c.s + c.d) * 1000, false, "id", false, c.id end end
function UnitChannelInfo(u) local z = W.casts and W.casts[u]; if z and z.channel then local h = z.hide and W.Hide or function(v) return v end; return h(z.name), h(z.name), 136000, h(z.s * 1000), h((z.s + z.d) * 1000), false, h(z.no or false), h(z.id or 1), 1 end local c = W.cast; if u == "player" and c and c.channel then return c.name, c.name, 136000, c.s * 1000, (c.s + c.d) * 1000, false, false, c.id end end
function UnitCastingDuration(u) local z = W.casts and W.casts[u]; if z and not z.channel then return W.Duration(z.s, z.d) end local c = W.cast; if u == "player" and c and not c.channel then return W.Duration(c.s, c.d) end end
function UnitChannelDuration(u) local z = W.casts and W.casts[u]; if z and z.channel then return W.Duration(z.s, z.d) end local c = W.cast; if u == "player" and c and c.channel then return W.Duration(c.s, c.d) end end
function GetTotemInfo(i) local t = W.totems and W.totems[i]; if t then return true, t[1], t[2], t[3], 136010 end return false, "", 0, 0, 0 end
function GetShapeshiftForm() return W.form or 0 end function UnitAttackSpeed() return 2.6, W.offhand end function UnitRangedDamage() return 2.8 end function IsMounted() return false end function UnitInVehicle() return false end
W.auras = {}
C_UnitAuras = { GetAuraDataByIndex = function(u, i) if W.combat then error("Auras cannot be accessed when secret", 2) end return W.auras[u] and W.auras[u][i] end, GetPlayerAuraBySpellID = function(id) if W.combat then error("Auras cannot be accessed when secret", 2) end for _, a in ipairs(W.auras.player or {}) do if a.spellId == id then return a end end end }
C_ChatInfo = { InChatMessagingLockdown = function() return W.lockdown == true end, RegisterAddonMessagePrefix = function() return true end, SendAddonMessage = function(...) W.sent = W.sent or {}; W.sent[#W.sent + 1] = { ... }; return 0 end }
C_Secrets = { ShouldAurasBeSecret = function() return W.combat end, ShouldUnitThreatStateBeSecret = function() return W.threatHidden == true end }
function GetRealZoneText() return "Wetlands" end GetZoneText = GetRealZoneText function GetSubZoneText() return "Menethil Harbor" end GetMinimapZoneText = GetSubZoneText
function StaticPopup_Show() end
C_Map = { GetMapInfo = function(id) return { name = ({ [1455] = 'Ironforge', [1453] = 'Stormwind City' })[id] or 'City' .. id } end, GetBestMapForUnit = function() return W.map end, GetPlayerMapPosition = function() if W.inst then return end return W.pos and { GetXY = function() return W.pos[1], W.pos[2] end, x = W.pos[1], y = W.pos[2] } end }
setmetatable(_G, { __index = function(_, k) if W.maybe[k] then return nil end error("unknown global: " .. rawtostring(k), 2) end })
-- the game's group header: fills its buttons with people when it shows or an attribute changes (out of a fight, or by the game itself)
function W.fill(h)
  if not h._shown then return end
  local units = {}
  local pet = h._template == "SecureGroupPetHeaderTemplate"
  if W.raid then for i = 1, W.group or 0 do units[i] = "raid" .. i end elseif (W.group or 0) > 0 then if h._attr.showPlayer then units[1] = "player" end for i = 1, W.group - 1 do units[#units + 1] = "party" .. i end end
  if pet then units = {} end
  if h._attr.nameList then local o = {}; for _, u in ipairs(units) do local n = UnitName(u); if n and (","  .. h._attr.nameList .. ","):find("," .. n .. ",", 1, true) then o[#o + 1] = u end end units = o end
  local start = h._attr.startingIndex or 1
  local most = math.min((h._attr.unitsPerColumn or 5) * (h._attr.maxColumns or 1), 40)
  local need = start < 1 and math.min(1 - start, 40) or math.min(#units, most)
  W.gameDoesIt = true
  for i = 1, need do
    if not h._attr["child" .. i] then
      local was = W.combat; W.combat = false
      local b = CreateFrame("Button", (h._name or "h") .. "UnitButton" .. i, h, h._attr.template); W.combat = was
      b:SetSize(h._attr.w or 80, h._attr.h or 36); h._attr["child" .. i] = b
      assert(loadstring("return function(self) " .. (h._attr.initialConfigFunction or "") .. " end"))()(b)
    end
  end
  local i, right = 1, h._attr.point == "LEFT"
  local per = h._attr.unitsPerColumn or 5
  while h._attr["child" .. i] do
    local b, u = h._attr["child" .. i], start >= 1 and i <= most and units[i] or nil
    b:ClearAllPoints(); local x, y = (i - 1) % per, math.floor((i - 1) / per); if not right then x, y = y, x end
    b:SetPoint("TOPLEFT", h, "TOPLEFT", x * ((h._attr.w or 80) + 3), -y * ((h._attr.h or 36) + 3))
    if b._attr.unit ~= u then b:SetAttribute("unit", u); if b._hooks and b._hooks.OnAttributeChanged then for _, fn in ipairs(b._hooks.OnAttributeChanged) do W.call(fn, b, "unit", u) end end end
    if u then b:Show() else b:Hide() end
    i = i + 1
  end
  W.gameDoesIt = false
end
function W.Refill() for _, h in ipairs(W.headers) do W.fill(h) end end
function CheckInteractDistance() return true end function GetRaidRosterInfo(i) return 'R' .. i, 0, math.ceil(i / 5), 40, 'x', 'ROGUE', 'Wetlands' end
C_IncomingSummon = { IncomingSummonStatus = function() return 0 end } ClickCastFrames = {}
function UnitHasIncomingResurrection() return false end function UnitIsGroupLeader(u) return u == "party1" end function GetRaidTargetIndex(u) return u == "party1" and 3 or nil end function UnitInRange() return true, true end function GetReadyCheckStatus(u) return W.ready and W.ready[u] end
W.threat = {}
C_PaperDollInfo = { GetTemporaryEnchantmentInfo = function(s) if s == 16 and W.wpn then return { remainingTimeMs = W.wpn, chargesRemaining = 0, enchantID = 1 } end end } function UnitOnTaxi() return false end function UnitIsVisible(u) return true end C_ChatInfo.SendChatMessage = function(...) W.said = { ... } end
function UnitDetailedThreatSituation(u, m) local t = W.threat[u] and W.threat[u][m]; if not t then return end if t.hide then return W.Hide(t[1]), W.Hide(t[2]), W.Hide(t[3]), W.Hide(t[3]), W.Hide(t[4] or 0) end return t[1], t[2], t[3], t[3], t[4] end
function UnitThreatSituation(u, m) local t = W.threat[u] and W.threat[u][m]; return t and t[2] end
function UnitGroupRolesAssigned(u) local x = u == "player" and W.player or W.units[u]; return x and x.role or "NONE" end
W.keys, W.slots = {}, {}
for i = 1, 24 do W.slots[i] = { "spell", 10, 136048 } end
C_ActionBar = { GetActionTexture = function(s) return W.slots[s] and W.slots[s][3] end, GetActionText = function() return "mac" end, GetActionDisplayCount = function(s) return W.combat and W.Hide("3") or "3" end, IsUsableAction = function() if W.combat then return W.Hide(false), W.Hide(true) end return true, false end,
  GetActionCooldown = function() return { startTime = W.combat and W.Hide(W.now) or W.now, duration = W.combat and W.Hide(9) or 9, isActive = true, isOnGCD = false } end, GetActionCooldownDuration = function() return W.Duration(W.now, 9) end, IsCurrentAction = function() return false end, IsAutoRepeatAction = function() return false end, EnableActionRangeCheck = function() end, HasAction = function(s) return W.slots[s] ~= nil end }
function GetActionInfo(s) local a = W.slots[s]; if a then return a[1], a[2], a.sub end end
C_Spell.PickupSpell = function(id) W.cur = id end function PlaceAction(s) if W.combat then error("blocked", 2) end if W.cur then W.slots[s] = { "spell", W.cur, 136048 } end end function PickupAction() if W.combat then error("blocked", 2) end end
function GetBindingKey(c) local n = c:match("^ACTIONBUTTON(%d+)$"); n = tonumber(n); if n then return ({ "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" })[n] end end function GetBindingAction() return "" end
function ClearOverrideBindings() if W.combat then error("blocked: ClearOverrideBindings", 2) end wipe(W.keys) end function SetOverrideBinding(_, _, k, a) if W.combat then error("blocked", 2) end W.keys[k] = a end function SetOverrideBindingClick(_, _, k, b) if W.combat then error("blocked", 2) end W.keys[k] = b end
function GetNumShapeshiftForms() return W.forms and #W.forms or 0 end function GetShapeshiftFormInfo(i) local f = W.forms and W.forms[i]; if f then return f[1], f[2], f[3], f[4] end end function GetShapeshiftFormCooldown() return 0, 0, 1 end
function GetPetActionInfo(i) local p = W.petbar and W.petbar[i]; if p then return unpack(p) end end function GetPetActionCooldown() return 0, 0, 1 end
function HasNewMail() return W.mail == true end function GetLatestThreeSenders() return "Tamsin" end function GetGameTime() return 21, 14 end function GetNumSavedInstances() return 0 end function GetUnitSpeed() return 7 end function GetNumGuildMembers() return 2, 1 end
function GetGuildRosterInfo(i) return i == 1 and "Tamsin-Emberfall" or "Borin", "Member", 2, 40, "Priest", "Wetlands", "", "", i == 1, 0, "PRIEST" end function CanMerchantRepair() return false end GameMenuFrame = CreateFrame("Frame", "GameMenuFrame", UIParent) GameMenuFrame:Hide()
function GetMacroInfo(i) if i == 1 or i == 'Mac' then return 'Mac', 136000, '/say hi' end end
function UnitIsAFK() return W.afk == true end
function W.window(n) local f = CreateFrame('Frame', n, UIParent); f:SetSize(340, 440); f:SetPoint('CENTER'); f:CreateTexture(nil, 'BACKGROUND'):SetAllPoints(); f:Hide() end
function GetMerchantNumItems() return 0 end
function UnitIsTapDenied() return false end function UnitIsGhost() return false end function UnitClassification(u) local x = W.units[u]; return x and x.kind or "normal" end function UnitReaction(u) local x = W.units[u]; return x and (x.enemy and 2 or 5) or 5 end
function UnitGetIncomingHeals() return W.Hide(100) end function UnitGetTotalAbsorbs() return W.Hide(50) end function SetPortraitTexture(t) t:SetTexture(135990) end function SetRaidTargetIconTexture() end
function IsModifiedClick() return false end function GetNumLootItems() return 0 end function LootSlot() end UIErrorsFrame = CreateFrame("Frame", "UIErrorsFrame", UIParent) function GetCursorInfo() if W.held then return unpack(W.held) end end function ClearCursor() W.held = nil end function Screenshot() W.shots = (W.shots or 0) + 1 end
function UnitFactionGroup() return "Horde", "Horde" end
C_Reputation = { GetNumFactions = function() return 0 end, GetFactionDataByIndex = function() end, GetWatchedFactionData = function() return W.watched end, GetFactionDataByID = function() end }
W.maybe = { CommandCenter = 1, NS = 1, A = 1, LibStub = 1, ChatTypeInfo = 1, GOLD_AMOUNT = 1, SILVER_AMOUNT = 1, COPPER_AMOUNT = 1, BlahBlahCopy = 1, SetItemRef = 1, WOW_PROJECT_ID = 1, LOCALIZED_CLASS_NAMES_MALE = 1, LOCALIZED_CLASS_NAMES_FEMALE = 1, GetGuildRosterLastOnline = 1, UNKNOWNOBJECT = 1, PsstMessenger = 1, C_GuildInfo = 1, ChatFrame_SendTell = 1, ChatFrame_SendBNetTell = 1, BuddySystemList = 1, C_PartyInfo = 1, CommandCenterDB = 1, CharacterMicroButton = 1, SpellbookMicroButton = 1, PlayerSpellsMicroButton = 1, TalentMicroButton = 1, QuestLogMicroButton = 1, GuildMicroButton = 1, ToggleQuestLog = 1,  C_SummonInfo = 1, ChatFrameUtil = 1, ChatFrame_AddMessageEventFilter = 1, EnumerateFrames = 1, UnitIsInMyGuild = 1, C_PlayerInfo = 1, StageName = 1, SetRaidTargetIconTexture = 1, CompactRaidFrameManager = 1, CompactRaidFrameContainer = 1, CompactPartyFrame = 1, PartyFrame = 1, AnchorUtil = 1, AuraContainerSortMethod = 1, ToggleAllBags = 1, ToggleCharacter = 1, ToggleFriendsFrame = 1, ToggleGuildFrame = 1, ToggleTimeManager = 1, ToggleWorldMap = 1, GetGuildRosterMOTD = 1, GetProfessions = 1, BNGetNumFriends = 1,  ZoneTextFrame = 1, SubZoneTextFrame = 1, IsGuildMember = 1, C_FriendList = 1, C_BattleNet = 1, StaticPopup_Hide = 1, CanGuildBankRepair = 1, QuestInfoRewardsFrame = 1, TheCollectiveHub = 1, AnimCreator = 1 }

for i = 2, 10 do W.maybe["ChatFrame" .. i] = 1 end for i = 1, 10 do W.maybe["ChatFrame" .. i .. "Tab"] = 1; W.maybe["ChatFrame" .. i .. "ButtonFrame"] = 1; W.maybe["ChatFrame" .. i .. "EditBox"] = 1 end W.maybe.GeneralDockManagerOverflowButton = 1

for n in ('AuctionFrame AuctionHouseFrame CharacterBackSlot CharacterChestSlot CharacterFeetSlot CharacterFinger0Slot CharacterFinger1Slot CharacterFrame CharacterHandsSlot CharacterHeadSlot CharacterLegsSlot CharacterMainHandSlot CharacterNeckSlot CharacterRangedSlot CharacterSecondaryHandSlot CharacterShoulderSlot CharacterTrinket0Slot CharacterTrinket1Slot CharacterWaistSlot CharacterWristSlot ClassTalentFrame ClassTrainerFrame CommunitiesFrame CraftFrame DressUpFrame FlightMapFrame FriendsFrame GossipFrame GuildFrame InboxFrame InsetFrame InspectFrame ItemRefTooltip ItemTextFrame LootFrame MailFrame MerchantFrame OpenMailFrame PaperDollFrame PlayerSpellsFrame PlayerTalentFrame ProfessionsFrame QuestFrame QuestFrameDetailPanel QuestFrameGreetingPanel QuestFrameProgressPanel QuestFrameRewardPanel ReputationFrame SendMailFrame ShoppingTooltip1 ShoppingTooltip2 SkillFrame SpellBookFrame StaticPopup1 StaticPopup2 StaticPopup3 StaticPopup4 TaxiFrame TradeFrame TradeSkillFrame FreshPaintYou MerchantFrame_Update MERCHANT_ITEMS_PER_PAGE MerchantItem1 MerchantItem2 MerchantItem3 MerchantItem4 MerchantItem5 MerchantItem6 MerchantItem7 MerchantItem8 MerchantItem9 MerchantItem10'):gmatch('%S+') do W.maybe[n] = 1 end

for n in ("PlayerFrame TargetFrame TargetFrameToT FocusFrame FocusFrameToT PetFrame ComboFrame BossTargetFrameContainer PlayerCastingBarFrame CastingBarFrame"):gmatch("%S+") do W.maybe[n] = 1 end

C_PvP = { GetZonePVPInfo = function() return "friendly" end }
W.taxi = { { "Menethil Harbor, Wetlands", 7, 0 }, { "Ironforge, Dun Morogh", 6, 1 } }
function GetTaxiMapID() return 1415 end C_TaxiMap = { GetAllTaxiNodes = function() local o = {}; for i, t in ipairs(W.taxi) do o[i] = { slotIndex = i, name = t[1], nodeID = t[2], state = t[3] } end return o end } function NumTaxiNodes() return #W.taxi end function TaxiNodeName(i) return W.taxi[i][1] end function TaxiNodeGetType() return "REACHABLE" end
function TakeTaxiNode() end function TaxiRequestEarlyLanding() end function UnitOnTaxi() return W.flying == true end function IsResting() return W.resting == true end
MinimapCluster = CreateFrame("Frame", "MinimapCluster", UIParent); MinimapCluster:SetSize(200, 200); MinimapCluster:SetPoint("TOPRIGHT"); Minimap:SetParent(MinimapCluster); Minimap:ClearAllPoints(); Minimap:SetPoint("CENTER", MinimapCluster)
W.maybe.GetMinimapShape = 1; W.maybe.ForeverDB = 1; W.maybe.EverArrow = 1
for n in ("MinimapBorder MinimapBorderTop MinimapCompassTexture MinimapNorthTag MinimapZoneTextButton MinimapZoomIn MinimapZoomOut CatToy"):gmatch("%S+") do W.maybe[n] = 1 end

function IsMouselooking() return false end function IsLoggedIn() return true end if not rawget(_G, "RAID_CLASS_COLORS") then RAID_CLASS_COLORS = {} end
for n in ("CatToyDB CatToyWindow CatToy CatToyMinimapButton CommandCenter SetDesaturation"):gmatch("%S+") do W.maybe[n] = 1 end

function Frame:CreateLine(n, l) local t = self:CreateTexture(n, l); t._line = true; return t end
function Texture:SetThickness(v) if not self._line then error("SetThickness needs a line") end self._thick = v end function Texture:SetStartPoint() end function Texture:SetEndPoint() end
function Texture:SetSnapToPixelGrid() end function Texture:SetTexelSnappingBias() end function Texture:SetTextureSliceMode() end

-- the game counts who watches a slot; one time too often (either way) and the real game crashes, so here it is an error
W.ranges, W.rangeCalls = {}, 0
C_ActionBar.EnableActionRangeCheck = function(slot, on)
  if type(slot) ~= "number" or type(on) ~= "boolean" then error("EnableActionRangeCheck: wrong values") end
  local n = (W.ranges[slot] or 0) + (on and 1 or -1); W.rangeCalls = W.rangeCalls + 1
  if n < 0 or n > 1 then W.rangeBad = slot; error("EnableActionRangeCheck: slot " .. slot .. " asked or given back twice") end
  W.ranges[slot] = n > 0 and n or nil
end
C_DateAndTime = { IsDayTime = function() return W.day == true end }
C_Minimap = { GetNumTrackingTypes = function() return 3 end, GetTrackingFilter = function(i) return i < 3 and { filterID = i, spellID = i == 1 and 2383 or nil } or nil end, GetTrackingInfo = function(i) return { name = "Track " .. i, active = W.track == i } end, SetTracking = function(i, on) W.track = on and i or nil end }
MinimapConstants = { OPTIONAL_FILTERS = {} }
for _, n in ipairs({ "JunkDrawer", "CCButtonBox", "AddonCompartmentFrame", "GameTimeFrame", "MinimapCompassTextureUnderlay", "ToggleCalendar", "UpdateMinimapConfig" }) do W.maybe[n] = 1 end
do local function kid(k, p) local f = CreateFrame("Frame", nil, p); p[k] = f; f:SetSize(20, 20); f:SetPoint("CENTER"); return f end
  kid("ZoneTextButton", MinimapCluster); kid("DielFrame", MinimapCluster); kid("Button", kid("Tracking", MinimapCluster)); kid("MailFrame", kid("IndicatorFrame", MinimapCluster)); kid("PlayerCoords", kid("MinimapContainer", MinimapCluster)) end
-- a stand-in for Junk Drawer, with the functions of the real one that we use
function W.junk(n)
  local J = { db = { global = { box = { keys = {} }, minimap = {} } }, clicks = {}, all = {} }; CCButtonBox = J
  local function where(k) for i, v in ipairs(J.db.global.box.keys) do if v == k then return i end end end
  local names = { "Psst!", "Questicus", "EverArrow", "EyeKneed", "AltOrders", "B.O.A.B.", "Radialz", "Welcome Mat", "MeFirst", "Tally", "Nudge", "Say Cheese" }
  for i = 1, n do local l = names[i] or "Addon " .. i; J.all[i] = { key = "plug:ldb:" .. l, label = l, iconFn = function() return "Interface\\Icons\\x" .. i end, click = function(_, b) J.clicks[#J.clicks + 1] = l .. ":" .. tostring(b) end } end
  function J:PluginItems() return J.all end function J:ButtonBoxHas(k) return where(k) ~= nil end
  function J:ButtonBoxAddMany(l) J.adds = (J.adds or 0) + 1; for _, k in ipairs(l) do if not where(k) then table.insert(J.db.global.box.keys, k) end end end
  function J:ButtonBoxGroups() return J.groups or {} end function J:ShowButtonBox() J.shown = true end
  J.MinimapButton = CreateFrame("Button", nil, Minimap)
  return J
end
do local function cover(c, names) for _, n in ipairs(names) do local real = c[n]; if real then c[n] = function(self, ...) if W.veiled(self) and not W.asTool then local r = { real(self, ...) }; for i = 1, 5 do if r[i] ~= nil then r[i] = W.Hide(r[i]) end end return unpack(r, 1, 5) end return real(self, ...) end end end end
  cover(FontString, { "GetPoint", "GetRect", "GetSize", "GetWidth", "GetHeight", "GetCenter", "GetLeft", "GetRight", "GetTop", "GetBottom", "GetStringWidth", "GetStringHeight" })
  for _, c in ipairs({ Texture, Frame, StatusBar, Button }) do cover(c, { "GetPoint", "GetRect", "GetSize", "GetCenter" }) end
end
function UnitHealthMissing(u) return W.Hide(28) end function UnitPowerMissing(u) return W.Hide(45) end

-- the game's menu buttons and bags, for tests that need them
function W.Micro()
  if rawget(_G, "MicroMenu") then return end
  CreateFrame("Frame", "MicroMenuContainer", UIParent); CreateFrame("Frame", "MicroMenu", MicroMenuContainer); MicroMenuContainer:SetSize(300, 40); MicroMenuContainer:SetPoint("BOTTOMRIGHT", -10, 10)
  W.opened = {}
  for _, n in ipairs({ "Character", "Profession", "Spellbook", "Talent", "Legacy", "QuestLog", "Guild", "LFD", "Collections", "Store", "MainMenu" }) do
    local b = CreateFrame("Button", n .. "MicroButton", MicroMenu); b.PushedBackground = CreateFrame("Frame", nil, b); b.PushedBackground:Hide(); b.FlashBorder = CreateFrame("Frame", nil, b); b.FlashBorder:Hide()
    b:SetScript("OnClick", function() if n == "MainMenu" and not b:IsMouseOver() then return end W.opened[#W.opened + 1] = n; b.PushedBackground:SetShown(not b.PushedBackground:IsShown()) end)
  end
  local h = CreateFrame("Button", "HelpMicroButton", MicroMenu); h:Hide()
  CreateFrame("Frame", "BagsBar", UIParent); BagsBar:SetSize(200, 45); BagsBar:SetPoint("BOTTOMRIGHT", -10, 60)
  for _, n in ipairs({ "MainMenuBarBackpackButton", "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot", "KeyRingButton" }) do local b = CreateFrame("Button", n, BagsBar); b:SetScript("OnClick", function() W.opened[#W.opened + 1] = n end) end
end
-- press one of our protected buttons the way the game does
function W.Press(b, btn)
  btn = btn or "LeftButton"; local s = btn == "RightButton" and "2" or "1"
  local pre, post = b:GetScript("PreClick"), b:GetScript("PostClick"); if pre then pre(b, btn) end
  local t = b:GetAttribute("type" .. s) or b:GetAttribute("type"); if t == "click" then local d = b:GetAttribute("clickbutton" .. s) or b:GetAttribute("clickbutton"); d:GetScript("OnClick")(d, btn) end
  if post then post(b, btn) end for _, fn in ipairs(b._hooks and b._hooks.PostClick or {}) do fn(b, btn) end
end

function GetLocale() return "enUS" end

-- the game's own damage meter: W.fights = { { id, name, sec, list = { { guid, name, class, amount, me = true, spells = { { id, amount, pet } } } } } }, the last one is the fight of now while W.combat
W.fights = {}
do
  local function hid(v) if W.combat then return W.Hide(v) end return v end
  local function session(f, k)
    local l, sum, most = {}, 0, 0
    for i, x in ipairs(f and f.list or {}) do sum = sum + x[4]; most = math.max(most, x[4]); l[i] = { sourceGUID = not x.me and hid(x[1]) or x[1], name = not x.me and hid(x[2]) or x[2], classFilename = x[3], specIconID = W.Hide(0), totalAmount = hid(x[4]), amountPerSecond = hid(x[4] / f[3]), isLocalPlayer = x.me == true, deathRecapID = x.recap or 0, deathTimeSeconds = hid(x.died or -1), classification = "", sourceDisplayType = 0 } end
    return { combatSources = l, maxAmount = hid(most), totalAmount = hid(sum), durationSeconds = f and hid(f[3]) }
  end
  local function get(id) for _, f in ipairs(W.fights) do if f[1] == id then return f end end end
  local function byType(t) local n = #W.fights; if t == 1 then return W.combat and W.fights[n] or nil elseif t == 2 then return W.fights[n] elseif t == 0 then return W.fights[n] and { 0, "All", 200, list = W.fights[n].list } end error("no such type", 2) end
  local function source(f, guid)
    if W.Peek(guid) ~= guid then error("a hidden value was handed over", 2) end
    local l, sum, most = {}, 0, 0; for _, x in ipairs(f and f.list or {}) do if x[1] == guid then for i, s in ipairs(x.spells or {}) do sum = sum + s[2]; most = math.max(most, s[2]); l[i] = { spellID = hid(s[1]), totalAmount = hid(s[2]), amountPerSecond = hid(s[2] / f[3]), creatureName = hid(s[3] or ""), combatSpellDetails = { unitName = hid(s.unit or ""), unitClassFilename = s.class or "" } } end end end
    return { combatSpells = l, maxAmount = hid(most), totalAmount = hid(sum) }
  end
  C_DamageMeter = { IsDamageMeterAvailable = function() return W.noMeter ~= true, "" end, GetAvailableCombatSessions = function() local o = {}; for i, f in ipairs(W.fights) do o[i] = { sessionID = f[1], name = f[2], durationSeconds = f[3] } end return o end,
    GetCombatSessionFromID = function(id, k) return session(get(id), k) end, GetCombatSessionFromType = function(t, k) return session(byType(t), k) end,
    GetCombatSessionSourceFromID = function(id, k, g) return source(get(id), g) end, GetCombatSessionSourceFromType = function(t, k, g) return source(byType(t), g) end, ResetAllCombatSessions = function() W.fights = {} end }
end
W.cvars.damageMeterEnabled = "1"

-- stealth, name bars, how far, and where you are (Second Nature's stealth vision)
function IsStealthed() return W.stealth == true end function GetCameraZoom() return W.zoom or 12 end
UnitCreatureType = function(u) local x = W.units[u]; if x then return "Humanoid", 7 end end W.pitch = 24.3; W.cvars.cameraView = "2"; for _, l in ipairs({ "A", "B", "C", "D", "E" }) do W.cvars["cameraPitch" .. l] = "10"; W.cvars["cameraDistance" .. l] = "5.55" end C_CVar.GetCVarDefault = function(k) return k:find("^cameraPitch") and "10" or k:find("^cameraDistance") and "5.55" or nil end
W.saves = {}; function SaveView(i) W.saves[i] = (W.saves[i] or 0) + 1; local l = ("ABCDE"):sub(i, i); W.cvars["cameraPitch" .. l] = tostring(W.pitch); W.cvars["cameraDistance" .. l] = tostring(GetCameraZoom()) end function ResetView(i) local l = ("ABCDE"):sub(i, i); W.cvars["cameraPitch" .. l] = "10"; W.cvars["cameraDistance" .. l] = "5.55" end function SetView() error("never") end
 function GetPlayerFacing() return W.facing or 0 end
W.plates = {}; C_NamePlate = rawget(_G, "C_NamePlate") or {}; C_NamePlate.GetNamePlateForUnit = function(u) if not W.units[u] then return end local p = W.plates[u]; if not p then p = CreateFrame("Frame", nil, UIParent); p:SetSize(110, 30); p:SetPoint("CENTER", 0, 100); W.plates[u] = p end return p end
W.ruler = { [8149] = 5, [17626] = 10, [4559] = 15, [10645] = 20, [13289] = 25, [835] = 30 }
C_Item.IsItemInRange = function(id, u) local x = W.units[u]; local r = W.ruler[id]; if not x or not x.far or not r then return end return x.far - 3 <= r end          -- (from body to body)
C_Item.RequestLoadItemDataByID = C_Item.RequestLoadItemDataByID or function() end
function UnitPosition() if W.pos then return W.pos[1], W.pos[2], 0, W.pos[3] or 0 end end
C_Minimap.GetViewRadius = function() return W.view or 200 end
