-- Eye Contact: which frames, where, the looks and settings.
local _, A = ...
local U, F, Y = A.UI, A.F, A.Y
local P = A.Plain
local LIST = { { "player", "You" }, { "target", "Target" }, { "targettarget", "Its target" }, { "focus", "Focus" }, { "pet", "Pet" }, { "boss", "Bosses" } }
local function size(w, h, pw, font, pic, o) local c = { on = true, w = w, h = h, pw = pw, font = font, pic = pic, cast = true, castH = 16, aura = 0, auraMax = 8, mine = false, num = true }; for k, v in pairs(o or {}) do c[k] = v end return c end
local defaults = { style = "side", mirror = false, dark = false, turn = true, numbers = true, heals = true, low = 35, last = 20, beat = true, threat = true, eye = true, points = true, tip = true, idle = false, idleTo = 0.35, hide = true, now = "player", res = Y.defaults,
  s = { player = size(290, 62, 14, 14, "3d", { cast = true }), target = size(290, 62, 14, 14, "3d", { aura = 22 }), targettarget = size(130, 28, 5, 11, "none", { cast = false }), focus = size(180, 36, 7, 12, "flat", { aura = 16, auraMax = 6, castH = 14 }), pet = size(130, 28, 5, 11, "none", { cast = false }), boss = size(190, 38, 7, 12, "none", { castH = 13 }) } }
local function look(id, name, about, style, t, pos)
  local v = { style = style, pos = pos }
  for k, c in pairs(t) do v["s." .. k .. ".w"], v["s." .. k .. ".h"], v["s." .. k .. ".pw"], v["s." .. k .. ".font"], v["s." .. k .. ".pic"] = c[1], c[2], c[3], c[4], c[5] end
  return { id = id, name = name, about = about, values = v }
end
local looks = {
  look("side", "Side by side", "Pictures on the outside, everything inside the bars.", "side", { player = { 290, 62, 14, 14, "3d" }, target = { 290, 62, 14, 14, "3d" }, targettarget = { 130, 28, 5, 11, "none" }, focus = { 180, 36, 7, 12, "flat" }, pet = { 130, 28, 5, 11, "none" }, boss = { 190, 38, 7, 12, "none" } }, {}),
  look("face", "Face to face", "Big pictures next to each other in the middle, bars run outwards.", "face", { player = { 340, 108, 12, 14, "3d" }, target = { 340, 108, 12, 14, "3d" }, targettarget = { 130, 28, 5, 11, "none" }, focus = { 210, 54, 6, 12, "flat" }, pet = { 130, 28, 5, 11, "none" }, boss = { 200, 48, 6, 12, "flat" } }, { player = { -174, -215 }, target = { 174, -215 }, targettarget = { 420, -150 }, pet = { -420, -150 } }),
  look("solid", "Solid", "One box in deep, dull colours, bold white letters, power along the bottom. Your places stay.", "solid", { player = { 210, 80, 18, 15, "none" }, target = { 210, 80, 18, 15, "none" }, targettarget = { 130, 34, 5, 12, "none" }, focus = { 170, 56, 13, 13, "none" }, pet = { 130, 34, 5, 12, "none" }, boss = { 190, 42, 11, 12, "none" } }),
  look("quiet", "Quiet", "A big percent over thin lines. No box, no picture.", "quiet", { player = { 240, 58, 6, 14, "none" }, target = { 240, 58, 6, 14, "none" }, targettarget = { 120, 42, 4, 11, "none" }, focus = { 170, 48, 4, 12, "none" }, pet = { 120, 42, 4, 11, "none" }, boss = { 180, 50, 4, 12, "none" } }, {}),
}
-- three ways to have curves beside your character; the others stay small and thin
local function curves(id, name, about, you, it, at) looks[#looks + 1] = look(id, name, about, id, { player = you, target = it, targettarget = { 120, 42, 4, 11, "none" }, focus = { 170, 48, 4, 12, "none" }, pet = { 120, 42, 4, 11, "none" }, boss = { 180, 50, 4, 12, "none" } }, at) end
curves("arcs", "Arcs, face to face", "You curve at the left, your target at the right: health outside, power inside.", { 170, 306, 14, 14, "none" }, { 170, 306, 14, 14, "none" }, { player = { -164, -45 }, target = { 164, -45 }, targettarget = { 340, -150 }, pet = { -340, -150 } })
curves("close", "Arcs, target around yours", "Your health left and power right of you. The target's thinner curves lie around them, its name above your head.", { 324, 306, 14, 14, "none" }, { 430, 374, 14, 14, "none" }, { player = { 0, -45 }, target = { 0, 17 }, targettarget = { 310, 120 }, pet = { -300, -170 } })
curves("crown", "Arcs, target as a crown", "Your health left and power right of you, the target's health in a curve above your head.", { 324, 306, 14, 14, "none" }, { 290, 124, 14, 14, "none" }, { player = { 0, -45 }, target = { 0, 170 }, targettarget = { 250, 180 }, pet = { -300, -170 } })
-- Solid leaves everything where you put it; only from the arcs, which stand round your character, the frames go back beside it
local use = A.UseLook
function A:UseLook(id) local was = A.db.style; local ok = use(A, id); if ok and id == "solid" and F.CURVES[was] then A.db.pos, A.db.ties = {}, {}; A:PlaceAll(); A:Changed("pos") end return ok end
-- from Solid back to another arrangement: with the sizes and pictures that belong to it, in the places you have
function A.Leave(v) for path, x in pairs(A:Look(v).values) do if path ~= "pos" then A:Set(path, A.Copy(x)) end end end
local frames, order, spots, tot = {}, {}, {}, nil
local examples, shown = {}, nil
A.frames = frames
local function cfgOf(key) return A.db.s[key:find("^boss") and "boss" or key] end
local function mirrored(key) return key ~= "player" and key ~= "pet" end

function A.OwnCast() local r = A.hub.addons.runningonempty; return not (r and r:Live() and r.db.parts.cast.show) and not A.Used("cast") end

local function build()
  for i, d in ipairs({ { "player", "You", -330, -215 }, { "target", "Target", 330, -215 }, { "targettarget", "Its target", 545, -170 }, { "focus", "Focus", -545, -60 }, { "pet", "Pet", -545, -170 }, { "boss1", "Bosses", 640, 150 }, { "boss2" }, { "boss3" }, { "boss4" }, { "boss5" } }) do
    local key = d[1]
    local f = CreateFrame("Button", "EyeContactFrame" .. i, UIParent, "SecureUnitButtonTemplate")
    f:SetFrameStrata("LOW"); f:SetAttribute("unit", key); f:SetAttribute("*type1", "target"); f:SetAttribute("*type2", "togglemenu"); f:RegisterForClicks("AnyUp"); f:Hide()
    local b = F.New(f, key); b.unit = key; f.b = b; frames[key] = f; order[i] = key
    f:SetScript("OnEnter", function() if A.db.tip and not InCombatLockdown() then GameTooltip:SetOwner(f, "ANCHOR_RIGHT"); GameTooltip:SetUnit(key); GameTooltip:Show() end end); f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f:HookScript("OnShow", function() if A:Live() then F.All(b) end end)
    f:HookScript("OnHide", function() F.CastOff(b); F.Drop(b) end)
    ClickCastFrames = ClickCastFrames or {}; ClickCastFrames[f] = true
    local spot = CreateFrame("Frame", nil, UIParent); spots[key] = spot; spot:SetSize(200, 40)
    f:SetAllPoints(spot)
    if d[2] then local kind = key == "boss1" and "boss" or key; A:Piece(kind, spot, "Eye Contact: " .. d[2], d[3], d[4], { size = "s." .. kind .. ".w", on = function() return A.db.s[kind].on end, bounds = function() local e = A.arranging and examples[key]; if e and e:IsShown() then return shown(e.b, kind, true) end end }) else spot:SetPoint("TOP", spots["boss" .. (i - 6)], "BOTTOM", 0, -30) end
  end
end
-- what shows of a frame, from its middle: x, y, w, h. words: the names and numbers too (not on the real one, there they can be hidden)
function shown(b, kind, words)
  local cx, cy = b:GetCenter(); if not cx then return end
  local s0, l, r, lo, hi = b:GetEffectiveScale(), nil, nil, nil, nil
  cx, cy = cx * s0, cy * s0
  for _, id in ipairs({ "pic", "hp", "pp", "cast", "ci", "name", "pct", "num", "word", "lvl" }) do
    local p = b.parts[id]; local q = p and p.r; local text = p and p.o.text
    if q and (words or id == "pic" or id == "hp" or id == "pp") and q:IsShown() and (id ~= "ci" or b.cast:IsShown()) and not A.E.Get(kind, id, "hide") and not (id == "ci" and A.E.Get(kind, "cast", "hide")) then
      local x, y, w, h = q:GetRect(); x, y, w, h = P(x), P(y), P(w), P(h)
      if x and y and w and h and w > 0 then
        if text then local tw = math.min(w, P(q:GetStringWidth(), w)); local j = q:GetJustifyH(); if j == "RIGHT" then x = x + w - tw elseif j ~= "LEFT" then x = x + (w - tw) / 2 end w = tw end
        local s = q:GetEffectiveScale(); x, y, w, h = x * s, y * s, w * s, h * s
        if w > 0 then l, r, lo, hi = math.min(l or x, x), math.max(r or x + w, x + w), math.min(lo or y, y), math.max(hi or y + h, y + h) end
      end
    end
  end
  if not l then return end
  return ((l + r) / 2 - cx) / s0, ((lo + hi) / 2 - cy) / s0, (r - l) / s0, (hi - lo) / s0
end
A.Shown = shown
-- a picture you hid leaves no empty place that takes your clicks or keeps the frame away from the edge of the screen
local function trim(f, spot, c, kind)
  local l, r, cl, cr, cb = 0, 0, 0, 0, 0
  if f.b.hits then local q = f.b.hits; f:SetHitRectInsets(q[1], q[2], q[3], q[4]); spot:SetClampRectInsets(0, 0, 0, 0) return end          -- (curves lie over the world: only the words take your click)
  if A.E.Get(kind, "pic", "hide") and f.b.pic:IsShown() then
    local x, y, w, h = shown(f.b, kind)
    local most = c.h + 3          -- (never more than the picture took)
    if x then l, r = A.Clamp(c.w / 2 + x - w / 2, 0, most), A.Clamp(c.w / 2 - x - w / 2, 0, most); cl, cr, cb = l, r, A.Clamp(c.h / 2 + y - h / 2, 0, c.h / 2) end
    if c.cast and A.db.style ~= "face" and not A.E.Get(kind, "cast", "hide") then cl, cr, cb = 0, 0, 0 end          -- (the cast bar is under the whole width there)
  end
  f:SetHitRectInsets(l, r, 0, 0); spot:SetClampRectInsets(cl, -cr, 0, cb)
end
-- one cast bar of your own on the screen: ours, or the one of Running on Empty, never the game's as well
function A.OwnBar() local d = A.db; A.Veil({ "PlayerCastingBarFrame", "CastingBarFrame" }, A:Live() and (d.s.player.on and d.s.player.cast and A.OwnCast() or A.Used("cast"))) end
local function apply()
  local d, live = A.db, A:Live()
  for _, key in ipairs(order) do
    local f, c = frames[key], cfgOf(key)
    spots[key]:SetSize(c.w, c.h)
    F.Shape(f.b, c, d.style, mirrored(key))
    f.b.unit = key; trim(f, spots[key], c, key:find("^boss") and "boss" or key)
    local show = live and c.on
    if show and not A.arranging then RegisterUnitWatch(f); if UnitExists(key) then f:Show(); F.All(f.b) end else UnregisterUnitWatch(f); f:Hide() end
    local e = examples[key]
    if live and A.arranging and c.on then if not e then e = CreateFrame("Frame", nil, UIParent); e:SetFrameStrata("LOW"); e:SetAllPoints(spots[key]); e.b = F.New(e, key); examples[key] = e end F.Shape(e.b, c, d.style, mirrored(key)); F.Example(e.b); e:Show() elseif e then e:Hide() end
  end
  Y.Refresh(); A:PlaceAll()
  -- the game's own frames rest while ours are on. They are moved to a hidden place: back after /reload
  if live and d.hide and not A.away then
    A.away = CreateFrame("Frame"); A.away:Hide()
    for _, n in ipairs({ "PlayerFrame", "TargetFrame", "TargetFrameToT", "FocusFrame", "FocusFrameToT", "PetFrame", "ComboFrame", "BossTargetFrameContainer" }) do local g = rawget(_G, n); if type(g) == "table" and g.SetParent then g:SetParent(A.away) end end
  end
  A.OwnBar()
  A.Idle()
end
function A.OnRefresh() A:Safe("apply", apply); if InCombatLockdown() then Y.Refresh() end end
function A.OnArrange() A.OnRefresh() end
A.hub.castSwap = A.hub.castSwap or {}; A.hub.castSwap.eyecontact = function() if A:Live() then A.OwnBar() end end
function A.OnOff() Y.Off(); A.Veil({ "PlayerCastingBarFrame", "CastingBarFrame" }, false); F.StopAll(); tot = A:Stop(tot); A:Safe("apply", apply); if A.away then A:Print("off. The game's own frames come back after /reload.") end end
-- your own frame steps back while nothing happens
local fight = false
function A.Idle()
  local f = frames.player
  if not f then return end
  local rest = 1
  if A.db.idle and not A.arranging and not fight and not InCombatLockdown() and not UnitExists("target") then local c = C_CurveUtil.CreateCurve(); c:SetType(Enum.LuaCurveType.Step); c:AddPoint(0, 1); c:AddPoint(0.999, A.db.idleTo); local a = UnitHealthPercent("player", false, c); f.b:SetAlpha(a); rest = P(a, 1) else f.b:SetAlpha(1) end
  if f.b.restA ~= rest then f.b.restA = rest; F.Model(f.b) end          -- (the 3D figure does not fade by itself)
end
local function up(key) local f = frames[key]; if f and f:IsShown() and A:Live() then return f.b end end
local function some(fn, ...) for _, k in ipairs({ ... }) do local b = up(k); if b then fn(b) end end end
-- the target's target sends no word of its own: look four times a second, only while there is one to look at
local function watch()
  local want = A:Live() and A.db.s.targettarget.on and UnitExists("target")
  if want and not tot then tot = A:Every(0.25, function() local b = up("targettarget"); if b then F.Name(b); F.Colour(b); F.Health(b); F.Power(b); F.Signs(b) end end) elseif not want then tot = A:Stop(tot) end
end
local UNITS = { "player", "target", "focus", "pet", "boss1", "boss2", "boss3", "boss4", "boss5" }
local EV = { UNIT_HEALTH = function(b) F.Health(b); if b.key == "player" then A.Idle() end end, UNIT_MAXHEALTH = F.Health, UNIT_HEAL_PREDICTION = F.Health, UNIT_ABSORB_AMOUNT_CHANGED = F.Health, UNIT_POWER_UPDATE = F.Power, UNIT_MAXPOWER = F.Power, UNIT_DISPLAYPOWER = F.Power, UNIT_NAME_UPDATE = function(b) F.Name(b); F.Colour(b) end, UNIT_LEVEL = F.Colour, UNIT_FACTION = F.Colour, UNIT_FLAGS = F.Colour, UNIT_CONNECTION = F.Colour, UNIT_CLASSIFICATION_CHANGED = F.Colour, UNIT_PORTRAIT_UPDATE = F.Picture, UNIT_MODEL_CHANGED = F.Picture, UNIT_THREAT_SITUATION_UPDATE = F.Threat, UNIT_TARGET = F.Eye,
  UNIT_SPELLCAST_START = F.Cast, UNIT_SPELLCAST_CHANNEL_START = F.Cast, UNIT_SPELLCAST_DELAYED = F.Cast, UNIT_SPELLCAST_CHANNEL_UPDATE = F.Cast, UNIT_SPELLCAST_INTERRUPTIBLE = F.Cast, UNIT_SPELLCAST_NOT_INTERRUPTIBLE = F.Cast, UNIT_SPELLCAST_STOP = function(b) F.CastOff(b) end, UNIT_SPELLCAST_CHANNEL_STOP = function(b) F.CastOff(b) end, UNIT_SPELLCAST_INTERRUPTED = function(b) F.CastOff(b, "Interrupted") end }
for _, u in ipairs(UNITS) do for e, fn in pairs(EV) do A:OnUnit(e, u, function() local b = up(u); if b then fn(b) end end) end end
A:On("PLAYER_TARGET_CHANGED", function() some(function(b) F.CastOff(b); F.All(b) end, "target", "targettarget"); watch(); A.Idle() end)
A:On("PLAYER_FOCUS_CHANGED", function() some(function(b) F.CastOff(b); F.All(b) end, "focus") end)
A:On("INSTANCE_ENCOUNTER_ENGAGE_UNIT", function() some(F.All, "boss1", "boss2", "boss3", "boss4", "boss5") end)
A:On("RAID_TARGET_UPDATE", function() some(F.Signs, unpack(order)) end)
A:On("GROUP_ROSTER_UPDATE", function() some(F.Signs, "player", "target", "focus") end)
A:OnUnit("UNIT_TARGET", "target", function() some(F.All, "targettarget") end)
A:OnUnit("UNIT_PET", "player", function() some(F.All, "pet") end)
A:On("PLAYER_ENTERING_WORLD", function() some(F.All, unpack(order)); watch() end)
A:OnUnit("UNIT_POWER_FREQUENT", "player", function() some(F.Power, "player"); some(F.Points, "target") end)
A:On("PLAYER_REGEN_DISABLED", function() fight = true; A.Idle() end) A:On("PLAYER_REGEN_ENABLED", function() fight = false; A.Idle(); some(F.Threat, "player", "pet") end)
function A.OnOn() Y.On(); watch() end
A.view = function() return frames, examples, tot end

-- ---------------------------------------------------------------- settings
local function key(k) return "s." .. A.db.now .. "." .. k end
local function opt(kind, k, label, ...)
  local r = { ... }
  return { line = function(kind2) return { kind, "s." .. kind2 .. "." .. k, label, unpack(r) } end, "custom", 40, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(label); local function get() return A:Get(key(k)) end local function set(v) A:Set(key(k), v) end
    local c = kind == "toggle" and U.Check(row, get, set) or kind == "choice" and U.Choice(row, 210, r[1], get, set) or U.Slider(row, 250, r[1], r[2], r[3], get, set, r[4]); c:SetPoint("RIGHT", -14, 0); return c end }
end
local function pick(row) local r = { b = {} }; for i, s in ipairs(LIST) do local b = U.Button(row, s[2], 98, function() A.db.now = s[1]; A:Changed("now") end); b:SetPoint("LEFT", 14 + (i - 1) * 103, 0); r.b[i] = b end function r:Read() for i, b in ipairs(r.b) do b:Mark(LIST[i][1] == A.db.now) end end return r end
local function pc(v) return v == 0 and "off" or v .. "%" end
local function frameKind(k) return A.R.NAMES[k] == nil end
local function barKind(k) return not frameKind(k) end
local function never() return false end
local pages = {
  { name = "Each frame", covered = true, of = frameKind, { of = never, "text", function() return "Choose a frame, or click one in the picture above." end }, { "custom", 42, pick }, opt("toggle", "on", "Show this frame"), opt("slider", "w", "Width", 60, 500, 2), opt("slider", "h", "Height", 16, 420, 1), opt("slider", "pw", "Power line", 0, 30, 1, function(v) return v == 0 and "none" or v end), opt("slider", "font", "Letters", 8, 26, 1),
    opt("choice", "pic", "Picture", { { "3d", "Moving" }, { "flat", "Still" }, { "class", "Class" }, { "none", "None" } }), opt("toggle", "cast", "Cast bar"), opt("slider", "castH", "Height of the cast bar", 10, 34, 1), opt("slider", "aura", "Buffs and debuffs", 0, 40, 1, function(v) return v == 0 and "none" or v end), opt("slider", "auraMax", "How many at most", 2, 16, 1), opt("toggle", "mine", "Only debuffs of my own") },
  { name = "Bars and words", of = frameKind, { "choice", { function() return A.db.style end, function(v) if F.CURVES[v] or F.CURVES[A.db.style] or v == "solid" then A:UseLook(v) elseif A.db.style == "solid" then A.Leave(v) else A:Set("style", v) end end }, "Arrangement", { { "side", "Side by side" }, { "face", "Face to face" }, { "solid", "Solid" }, { "quiet", "Quiet" }, { "arcs", "Arcs, face to face" }, { "close", "Arcs, target around yours" }, { "crown", "Arcs, target as a crown" } }, hint = "Solid brings its own sizes, the arcs their places too." }, { "toggle", "numbers", "Numbers as well as percent" }, { "toggle", "heals", "Healing on its way, and shields" }, { "toggle", "dark", "Dark bars, names in colour" }, { "toggle", "mirror", "Target's bars run the other way" }, { "toggle", "turn", "Pictures turn towards each other" }, { "toggle", "points", "Combo points on the target" } },
  { name = "Warnings", { "toggle", "eye", "The eye: open while they look at me", hint = "On your target, focus and bosses." }, { "slider", "low", "Red edge on me and mine below", 0, 80, 5, pc }, { "slider", "last", "Red edge on the enemy below", 0, 50, 5, pc, hint = "Almost dead: time for your finishing spells." }, { "toggle", "beat", "The edge beats slowly" }, { "toggle", "threat", "Gold edge while something attacks me" } },
  { name = "Behaviour", of = frameKind, { "toggle", "idle", "My frame steps back while nothing happens" }, { "slider", "idleTo", "What stays of it", 0, 0.9, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end, show = function() return A.db.idle end }, { "toggle", "tip", "Tooltip when pointed at" }, { "toggle", "hide", "Put the game's own frames away", hint = "Counts after /reload." } },
}
local function preview(box)
  local b = {}
  for _, k in ipairs({ "player", "target", "targettarget", "focus", "pet", "boss" }) do local h = CreateFrame("Button", nil, box); h.b = F.New(h, k); h:SetScript("OnClick", function() A.db.now = k; A:Changed("now") end); h.sel = U.Edge(h, "accent", 2); b[k] = h end
  return function()
    local s = A.db.s
    local tw, W = s.player.w + s.target.w + 60, (box:GetWidth() or 700) - 30
    local z = math.min(1, W / math.max(tw, 1), 74 / s.player.h)
    local z2 = math.min(z, 0.85)
    local at = { player = { "RIGHT", -20 * z, 26 }, target = { "LEFT", 20 * z, 26 }, pet = { "RIGHT", -W * 0.36, -66 }, targettarget = { "LEFT", W * 0.36, -66 }, focus = { "RIGHT", -W * 0.1, -66 }, boss = { "LEFT", W * 0.08, -66 } }
    if A.db.style == "face" then at.player[2], at.target[2] = -4, 4 end
    local curvy = F.CURVES[A.db.style]
    if curvy then          -- (as they lie round your character)
      z = math.min(1, 184 / math.max(s.player.h, s.target.h + 60)); z2 = 0.85
      for _, k in ipairs({ "player", "target" }) do local q = A.db.pos[k] or { 0, 0 }; at[k] = { "CENTER", q[1] * z, (q[2] - (A.db.style == "crown" and 30 or 0) + 20) * z } end
      at.focus, at.boss = { "RIGHT", -W * 0.36, 20 }, { "LEFT", W * 0.36, 20 }
    end
    for k, h in pairs(b) do local q = (k == "player" or k == "target") and z or math.min(z2, 40 / s[k].h, W * 0.2 / s[k].w); h:SetSize(s[k].w * q, s[k].h * q); h:ClearAllPoints(); h:SetPoint(at[k][1], box, "CENTER", at[k][2], at[k][3]); F.Shape(h.b, s[k], A.db.style, mirrored(k), q); F.Example(h.b); if k ~= "player" and k ~= "target" then h.b.cast:Hide() end h.b:SetAlpha(s[k].on and 1 or 0.25); h.sel:Key("accent", A.db.now == k and 1 or 0) end
  end
end
local function check(db) Y.Check(db); for k, d in pairs(defaults.s) do local c = db.s[k]; for n, v in pairs(d) do if type(c[n]) ~= type(v) then c[n] = v end end c.w, c.h, c.pw, c.font, c.aura, c.auraMax, c.castH = A.Clamp(c.w, 60, 500), A.Clamp(c.h, 16, 420), A.Clamp(c.pw, 0, 30), A.Clamp(c.font, 8, 26), A.Clamp(c.aura, 0, 40), A.Clamp(c.auraMax, 2, 16), A.Clamp(c.castH, 10, 34); if not ({ ["3d"] = 1, flat = 1, class = 1, none = 1 })[c.pic] then c.pic = d.pic end end if not defaults.s[db.now] then db.now = "player" end end
local function whole(k) local q = "s." .. k .. "."; return { { "toggle", q .. "on", "Show this frame" }, { "slider", q .. "w", "Width", 60, 500, 2 }, { "slider", q .. "h", "Height", 16, 420, 1 }, { "slider", q .. "pw", "Power bar", 0, 30, 1 }, { "slider", q .. "font", "Letters", 8, 26, 1 }, { "choice", q .. "pic", "Picture", { { "3d", "Moving" }, { "flat", "Still" }, { "class", "Class" }, { "none", "None" } } }, { "toggle", q .. "cast", "Cast bar" }, { "slider", q .. "castH", "Height of the cast bar", 10, 34, 1 }, { "slider", q .. "aura", "Buffs and debuffs", 0, 40, 1 } } end
local kinds = {}; for _, l in ipairs({ LIST, Y.kinds }) do for _, k in ipairs(l) do kinds[#kinds + 1] = k end end
table.insert(pages, 2, Y.page); for _, o in ipairs(Y.warnings) do for _, p in ipairs(pages) do if p.name == "Warnings" then for _, q in ipairs(p) do q.of = q.of or frameKind end o.of = barKind; table.insert(p, o) end end end
local bar = barKind
-- what belongs to one part of a frame
local PICS = { { "3d", "Moving" }, { "flat", "Still" }, { "class", "Class" }, { "none", "None" } }
local function part(k, id)
  if bar(k) then return Y.part(k, id) end
  local q = "s." .. k .. "."
  local letters = { "slider", q .. "font", "Letters of this frame", 8, 26, 1 }
  local cast = { { "toggle", q .. "cast", "Cast bar" }, { "slider", q .. "castH", "Height of the cast bar", 10, 34, 1 } }
  return ({
    pic = { { "choice", q .. "pic", "Kind", PICS }, { "toggle", "turn", "Pictures turn towards each other", show = function() return A.db.s[k].pic == "3d" end }, { "text", "Switched off, its place stays free. With the kind None the bars take that place." }, { "text", "The arrangement Quiet has no pictures.", show = function() return A.db.style == "quiet" end }, { "slider", q .. "h", "Height of the frame (and the picture)", 16, 420, 1 } },
    hp = { { "slider", q .. "w", "Width of the frame", 60, 500, 2 }, { "slider", q .. "h", "Height of the frame", 16, 420, 1 }, { "toggle", "dark", "Dark bars, names in colour" }, { "toggle", "heals", "Healing on its way, and shields" }, { "toggle", "mirror", "Target's bars run the other way" } },
    pp = { { "slider", { function() return A.E.Get(k, "pp", "len") or 1 end, function(v) A.E.Put(k, "pp", "len", v ~= 1 and v or nil) end }, "Length", 0.1, 1.5, 0.01, function(v) return ("%d%%"):format(v * 100 + 0.5) end, show = function() return not (F.CURVES[A.db.style] and (k == "player" or k == "target")) end }, { "slider", q .. "pw", "Thickness", 0, 30, 1, function(v) return v == 0 and "none" or v end }, { "toggle", "numbers", "Numbers as well as percent" } },
    name = { letters, { "toggle", "dark", "Dark bars, names in colour" } }, pct = { letters }, num = { letters, { "toggle", "numbers", "Numbers as well as percent" }, { "text", "The look Solid shows no number here. Choose Percent and what it says, to have both.", show = function() return A.db.style == "solid" end } }, pow = { { "toggle", "numbers", "Numbers as well as percent" }, { "slider", q .. "pw", "Thickness of the bar", 0, 30, 1 }, { "text", "There is room for this from a thickness of 11." } }, word = { letters }, lvl = { letters, { "text", "The look Solid doesn't show the level.", show = function() return A.db.style == "solid" end } },
    eye = { { "toggle", "eye", "Open while they look at me" }, { "text", "On your target, focus and bosses." } }, cast = cast, ci = cast, ct = cast, ctime = cast,
    auras = { { "slider", q .. "aura", "Size", 0, 40, 1, function(v) return v == 0 and "none" or v end }, { "slider", q .. "auraMax", "How many at most", 2, 16, 1 }, { "toggle", q .. "mine", "Only debuffs of my own" } }, pts = { { "toggle", "points", "Combo points on the target" } },
    low = { (k == "target" or k == "boss") and { "slider", "last", "On the enemy below", 0, 50, 5, pc } or { "slider", "low", "On me and mine below", 0, 80, 5, pc }, { "toggle", "beat", "The edge beats slowly" } }, hit = { { "toggle", "threat", "Gold edge while something attacks me" } },
  })[id]
end
local editor = { grip = function(k, id)
    if bar(k) then return (id == "*" or id == "bar") and { w = "res.parts." .. k .. ".w", h = "res.parts." .. k .. ".h" } or nil end
    if id == "*" or id == "hp" then return { w = "s." .. k .. ".w", h = "s." .. k .. ".h", both = true } elseif id == "pp" then
      local long = frames[k == "boss" and "boss1" or k].b.ppLong or 200; local curve = F.CURVES[A.db.style] and (k == "player" or k == "target")
      return { w = not curve and { function() return (A.E.Get(k, "pp", "len") or 1) * long end, function(v) local q = A.Round(v / long * 100) / 100; A.E.Put(k, "pp", "len", q ~= 1 and q or nil); A:Changed("ed") end, long * 0.1, long * 1.5 } or nil, h = { function() return A.db.s[k].pw end, function(v) A:Set("s." .. k .. ".pw", v) end, 3, 30 } } end
  end, part = part, kinds = kinds, make = function(h, k) return bar(k) and Y.make(h, k) or F.New(h, k) end, size = function(k) if bar(k) then return Y.size(k) end return A.db.s[k].w, A.db.s[k].h end, rows = function(k) return bar(k) and Y.rows(k) or whole(k) end, draw = function(b, k) if bar(k) then return Y.draw(b, k) end F.Shape(b, A.db.s[k], A.db.style, mirrored(k)); F.Example(b) end }
A:Setup({ editor = editor, name = "Eye Contact", slug = "eyecontact", rev = 9, version = "0.6.0", rivals = { "EllesmereUIUnitFrames", "ForeverUnitFrames", "FabUnitFrames", "ShadowedUnitFrames", "MidnightSimpleUnitFrames", "ElvUI" }, rival = function() return A.CC("unitFrames.on") and "Command Center" end, slash = { "eye", "eyecontact", "empty" }, defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 200, check = check, start = function() Y.Start(); A:Safe("build", build) end })
