-- Second Nature: stealth vision. How near may you come before somebody sees you? A ring at your feet, a ring under every enemy, an eye on his name bar,
-- the usual spots and patrols on the minimap, and a warning when it gets tight. Every part has its own switch.
-- The distances are those measured in Classic with exact positions (the notes in the VMaNGOS server's source): a creature of your level sees you at 1.5 yards,
-- 5/6 yard more for each level it is above you, twice that from 4 levels on; a player at 9 yards, 1.5 for each level; at most 30. He grows suspicious 5 yards sooner.
-- The game tells an addon neither where a creature stands nor which way it looks: how far away it is comes from range checks, in steps, and the distances are those from the front.
local _, A = ...
local U, R = A.UI, A.R
local P = A.Plain
local S = { on = {}, list = {}, test = false }
A.S = S
local PIC = A.MEDIA
local floor, max, min, sqrt, cos, sin = math.floor, math.max, math.min, math.sqrt, math.cos, math.sin
local ALERT, TOUCH, FAR = 5, 1.5, 45          -- (suspicious that much sooner; that near everybody sees you; further than the longest ruler)
S.defaults = {
  on = true, players = true, extra = 0, more = 0, tone = "near", low = "56c763", mid = "ffd23f", high = "ff5446",
  ring = { on = true, close = false, inner = true, fill = true, sus = true, name = true, font = 13, strength = 0.85, fit = 1, tilt = 0.36, up = 0, cam = true },
  under = { on = true, close = false, line = true, fill = true, strength = 0.7, hang = 1, form = "game", feet = false },
  eye = { on = true, close = false, harmless = true, size = 26, up = 16 },
  map = { on = true, spots = true, walks = true, reach = 40, weak = true, size = 1, strength = 0.8 },
  warn = { on = true, when = "see", lead = 1, eye = true, text = true, size = 20, edge = true, red = true, target = true, snd = "bell" },
}
-- ---------------------------------------------------------------- how well somebody sees you
local RANKS = { { 1784, 19 }, { 1785, 39 }, { 1786, 59 }, { 1787, 79 }, { 5215, 39 }, { 6783, 59 }, { 9913, 79 } }          -- (the level up to which a rank of Stealth or Prowl grows)
local BETTER = { 13958, 16947 }          -- (Master of Deception, Feral Instinct: their own text says how many levels)
local function known(id) local ok, v = pcall(C_SpellBook.IsSpellKnown, id); if ok and P(v) == true then return true end local f = rawget(_G, "IsPlayerSpell"); if f then ok, v = pcall(f, id); return ok and P(v) == true end return false end
function S.Can() local c = R.Class(); return c == "ROGUE" or c == "DRUID" end
-- levels of stealth your talents add, as far as their text says it
function S.Talents()
  for _, id in ipairs(BETTER) do
    if known(id) then local ok, t = pcall(C_Spell.GetSpellDescription, id); t = ok and P(t); local n = type(t) == "string" and tonumber(t:match("%d+")); return n and n <= 3 and n or 3 end
  end
  return 0
end
function S.Skill()          -- in levels
  local me, top = P(UnitLevel("player"), 1), nil
  for _, r in ipairs(RANKS) do if known(r[1]) then top = max(top or 0, r[2]) end end
  return min(me, top or me) + S.Talents() + A.db.sight.extra
end
-- yards from which somebody of that level sees you from the front
function S.Sees(level, player, skill)
  local me = P(UnitLevel("player"), 1)
  if level <= 0 then level = me + 10 end          -- (a skull)
  local base, each = player and 9 or 5 / 6, player and 1.5 or 5 / 6
  if level - me > 3 then each = each * 2 end
  return max(TOUCH, min(30, max(0, base + (level - (skill or S.Skill())) * each)) + A.db.sight.more)
end
-- ---------------------------------------------------------------- how far away somebody is: the rulers the game has, short ones first
-- He sees you by the way from his middle to yours, but the range of an item counts from the edge of both bodies: about 1.5 yards each, so 3 more. A strike is 5 from middle to middle, a duel about 10. (Bigger creatures: a bit more.)
local BODY = 3
local STRIKE = { 1752, 1766, 53, 1082, 5221, 6807, 6603 }          -- (Sinister Strike, Kick, Backstab, Claw, Shred, Maul, Attack: the first one you know)
local RULER = { { 5, strike = true }, { 5 + BODY, 8149, 22432, 15826 }, { 10, duel = true }, { 10 + BODY, 17626, 17689, 10699 }, { 15 + BODY, 4559 }, { 20 + BODY, 10645, 4388, 1191 }, { 25 + BODY, 13289 }, { 30 + BODY, 835, 10716, 7734 } }
local asked
local function ask() if asked then return end asked = true; for _, r in ipairs(RULER) do for i = 2, #r do pcall(C_Item.RequestLoadItemDataByID, r[i]) end end end
local function within(r, u)
  if r.duel then local ok, v = pcall(CheckInteractDistance, u, 3); if ok then return P(v) end return end
  if r.strike then for _, id in ipairs(STRIKE) do if known(id) then local ok, v = pcall(C_Spell.IsSpellInRange, id, u); v = ok and P(v); if v == true then A.sv.global.strike = true; return true end if ok and v == false then if A.sv.global.strike then return false end return end end end return end          -- (a "no" only counts once a "yes" has been seen: nobody knows yet that the game answers in stealth)
  for i = 2, #r do local ok, v = pcall(C_Item.IsItemInRange, r[i], u); v = ok and P(v); if v == true or v == false and ok and v ~= nil then return v end end
end
function S.Far(u)          -- at least, at most (nil = further than all of them)
  local lo = 0
  for _, r in ipairs(RULER) do local v = within(r, u); if v == true then return lo, r[1] elseif v == false then lo = r[1] end end
  return lo, nil
end
-- ---------------------------------------------------------------- who is around
local UNITS = {}; for i = 1, 40 do UNITS[i] = "nameplate" .. i end
local function foe(u)
  if not UnitExists(u) or P(UnitCanAttack("player", u)) ~= true or P(UnitIsDeadOrGhost(u), false) then return end
  local pl = P(UnitIsPlayer(u), false)
  if pl then return A.db.sight.players and P(UnitIsEnemy("player", u), true) and "player" or nil end
  local r = P(UnitReaction(u, "player")); if r and r >= 4 then return end          -- (who is neutral leaves you alone)
  return "npc"
end
-- 1 = far enough, 2 = may get suspicious, 3 = may see you. By the near end of the step he is in: within your strike nobody can tell 1 yard from 4, so that is red
local function step(e) if e.blind then return 1 elseif e.lo < e.sees then return 3 elseif e.lo < e.sees + ALERT then return 2 end return 1 end
function S.Hue(e)
  local d = A.db.sight
  if d.tone == "near" and not e.blind then return e.step == 3 and d.high or e.step == 2 and d.mid or d.low end
  return e.sees < 3 and d.low or e.sees < 7.5 and d.mid or d.high
end
function S.Scan()
  local l, worst, skill = S.list, nil, S.Skill(); wipe(l)
  for _, u in ipairs(UNITS) do
    local kind = foe(u); local lv = kind and P(UnitLevel(u))
    if lv then
      local lo, hi = S.Far(u)
      local e = { u = u, sees = S.Sees(lv, kind == "player", skill), far = hi and (lo + hi) / 2 or FAR, lo = lo, hi = hi, level = lv, npc = kind == "npc", blind = not hi and lo <= 10 }          -- (blind: no ruler answered, so only how well he sees is known)
      if kind == "npc" and not S.test then S.Try(u) end
      e.mine = P(UnitIsUnit(u, "target"), false) == true; e.step = step(e); e.hue = S.Hue(e); l[#l + 1] = e
      local sure = e.far <= e.sees and 3 or e.far <= e.sees + ALERT and 2 or 1; e.score = sure * 100 + (e.step == 3 and e.sees >= 3 and 50 or 0) + (e.step > 1 and e.sees or e.sees - e.far)          -- (who can notice you comes first, and of those the one with the best eyes)
      if hi and (not worst or e.score > worst.score) then worst = e end
    end
  end
  S.worst = worst
  return l, worst
end
-- ---------------------------------------------------------------- yards on the screen
local function zoom() local f = rawget(_G, "GetCameraZoom"); return max(f and P(f()) or 10, 0) end
local function lens() local f = tonumber(P(C_CVar.GetCVar("cameraFov"))) or 90; f = max(50, min(f, 110)); local w, h = UIParent:GetWidth(), UIParent:GetHeight(); return h / 2 / (math.tan(math.rad(f / 2)) * h / max(w, 1)) * A.db.sight.ring.fit end
-- How steeply the camera looks down. The game only says so about a SAVED view: so the view is saved to a slot nobody uses, and read back. Never SetView: a saved view that is switched to stops following you (Welcome Mat learned that).
-- Any sign that it does not work, or that the game now thinks we are IN that view, and it is off for good, with the slot put back
local LETTER = { "A", "B", "C", "D", "E" }
local PARTS = { "cameraPitch", "cameraDistance", "cameraYaw" }
local cam = { t = -9, bad = 0 }
S.cam = cam
local function var(k) local ok, v = pcall(C_CVar.GetCVar, k); return ok and P(v) or nil end
local function me() return tostring(P(UnitGUID("player")) or "me") end
-- (views belong to each character: so does the note which slot we are in)
local function mine() local g = A.sv.global; g.cams = type(g.cams) == "table" and g.cams or {}; return g.cams end
local function look3(i) local t = {}; for n, k in ipairs(PARTS) do local v = tonumber(var(k .. LETTER[i])); t[n] = v and ("%.1f"):format(v) or "nil" end return table.concat(t, " ") end
local EMPTY = "nil nil nil"          -- (the client makes these entries when a view is saved for the first time)
local function clean(i, put) local g = A.sv.global; g.clean = type(g.clean) == "table" and g.clean or {}; local k = me() .. " " .. i; if put then g.clean[k] = look3(i) end return g.clean[k] end
local function slot()
  local kept, at = mine()[me()], tonumber(var("cameraView"))
  for _, i in ipairs({ 4, 3 }) do
    local free = at ~= i and not GetBindingKey("SETVIEW" .. i) and not GetBindingKey("SAVEVIEW" .. i)
    if free and kept ~= i and look3(i) ~= EMPTY and look3(i) ~= clean(i) then for _, k in ipairs(PARTS) do local v = tonumber(var(k .. LETTER[i])); local ok, d = pcall(C_CVar.GetCVarDefault, k .. LETTER[i]); d = ok and tonumber(P(d)); if v and not (d and math.abs(v - d) < 0.01) then free = false end end end
    if free then return i end
  end
end
function S.DropCam() local i = cam.slot or A.sv and mine()[me()]; if i then pcall(ResetView, i); clean(i, true); C_Timer.After(0.5, function() if not cam.slot then clean(i, true) end end); cam.slot = nil; mine()[me()] = nil end cam.p = nil end
local function canCam() return rawget(_G, "SaveView") ~= nil and rawget(_G, "ResetView") ~= nil and not cam.off and not (A.sv.global.cam and A.sv.global.cam.never) end
local function readCam()
  if not canCam() or not A.db.sight.ring.cam then if cam.slot then S.DropCam() end return end
  local t, held = GetTime(), rawget(_G, "IsMouseButtonDown") and P(IsMouseButtonDown()) == true; if t - cam.t < (held and 0.06 or 0.4) then return end cam.t = t
  if not cam.slot then cam.slot = slot(); if not cam.slot then cam.off = "no free slot"; A.sv.global.cam = { off = cam.off } return end mine()[me()] = cam.slot; A.sv.global.cam = {}; cam.first = t; cam.before = tostring(var("cameraPitch" .. LETTER[cam.slot])) .. tostring(var("cameraDistance" .. LETTER[cam.slot])) end
  local was = var("cameraView"); local ok = pcall(SaveView, cam.slot); local c = LETTER[cam.slot]
  local p, far = tonumber(var("cameraPitch" .. c)), tonumber(var("cameraDistance" .. c)); local log = A.sv.global.cam
  if var("cameraView") ~= was then cam.off = "the view changed"; S.DropCam(); pcall(C_CVar.SetCVar, "cameraView", was); log.off, log.never = cam.off, true return end
  log.p, log.far, log.zoom = p, far, zoom()
  -- (the distance that comes with it proves once that it is the view of now; later a wall may push the camera closer)
  if ok and p and far and math.abs(far - zoom()) < 1.5 and tostring(var("cameraPitch" .. c)) .. tostring(var("cameraDistance" .. c)) ~= cam.before then cam.sure = true end
  if ok and p and cam.sure then cam.p = math.rad(max(-88, min(p, 88)))
  elseif t - cam.first > 20 then cam.off = "no answer"; S.DropCam(); log.off = cam.off end
end
-- (without an answer: the setting. 0.36 is about 21 degrees)
local pitch, L
local function aimCam() L = lens(); local p = cam.p or math.asin(max(0, min(A.db.sight.ring.tilt, 0.98))); pitch = pitch and pitch + (p - pitch) * 0.5 or p end
-- The camera turns round a point about EYE yards above your feet. A name bar hangs on a point ANCHOR yards above the feet of a human, and a fixed bit higher on the screen (LIFT, in parts of the lens). BODYRING = the game's own ring.
-- All four measured in his pictures of 2027-01-01: one camera (24 degrees) explains feet, head, name bar and red ring in them to a few dots
local EYE, ANCHOR, LIFT, BODYRING = 2.13, 2.7, 0.0193, 0.89
-- a point so many yards in front of you and so high above that point: how far over the middle of the screen
local function spot(away, y) local si, co = sin(pitch), cos(pitch); return (away * si + y * co) / max(zoom() + away * co - y * si, 1.5) * L end
-- a ring on the ground: its middle on the screen, half its width, half its height. (One that reaches behind the camera is cut short, or its line would get as thick as a tree)
function S.Ground(away, r)
  if not pitch then aimCam() end
  local si, co = sin(pitch), cos(pitch); local f = max(zoom() + away * co + EYE * si, 1.5); local k = min(r * co, f * 0.75); local near = min(r, k / max(co, 0.01))
  local top, low = ((away + r) * si - EYE * co) / (f + r * co), ((away - near) * si - EYE * co) / (f - k); local z = L
  return (top + low) / 2 * z, r / sqrt(f * f - k * k) * z, max((top - low) / 2 * z, 1)
end
-- how far under a name bar his ring lies, and its half sizes
function S.Under(away, r, tall) local y, w, h = S.Ground(away, r); return spot(away, (tall or ANCHOR) - EYE) + LIFT * L - y, w, h end
-- how tall a creature is, from its model. People keep the measured height
local scene
local function box(f) local ok, a, b, c, d, e, g = pcall(f, scene); if not ok or a == nil then return end if type(a) == "table" then return type(b) == "table" and P(b.z) or nil end return P(g) end          -- (the client's own code takes six numbers, its papers say two points)
local load, none = nil, {}          -- (none = no answer, until the next reload)
local function tall(u)
  local okK, _, kind = pcall(UnitCreatureType, u); kind = okK and P(kind); if not kind then return end
  local ok, id = pcall(UnitGUID, u); id = ok and P(id); id = type(id) == "string" and tonumber(id:match("^Creature%-.-%-.-%-.-%-.-%-(%d+)")); if not id then return end
  local g = A.sv.global; g.tall = type(g.tall) == "table" and g.tall or {}
  if g.tall[id] == nil and not none[id] then
    if scene == nil then local o, f = pcall(CreateFrame, "ModelScene", nil, UIParent); scene = false; if o and f then f:SetSize(1, 1); f:SetPoint("TOPLEFT"); f:SetAlpha(0.01); f:EnableMouse(false); local o2, act = pcall(f.CreateActor, f); scene = o2 and act or false end end
    if scene and not load then load = { id = id, t = GetTime() }; pcall(scene.ClearModel, scene); pcall(scene.SetModelByUnit, scene, u)          -- (one at a time)
    elseif scene and load.id == id then
      local z = box(scene.GetMaxBoundingBox)
      if type(z) == "number" and z > 0.1 then local n = 0; for _ in pairs(g.tall) do n = n + 1 end if n >= 400 then wipe(g.tall); g.still = nil end g.tall[id] = floor(z * 100 + 0.5) / 100; local now = scene.GetActiveBoundingBox and box(scene.GetActiveBoundingBox); g.still = type(g.still) == "table" and g.still or {}; g.still[id] = type(now) == "number" and floor(now * 100 + 0.5) / 100 or nil          -- (the second only to compare)
      elseif GetTime() - load.t > (kind == 7 and 1.5 or 6) then none[id] = true; load = nil; pcall(scene.ClearModel, scene) end
      if g.tall[id] then load = nil; pcall(scene.ClearModel, scene) end
    elseif scene and GetTime() - load.t > 8 then load = nil end          -- (he went away)
  end
  if kind == 7 then return end          -- (people: noted, but the measured height is used)
  local z = g.tall[id]; return z and max(0.8, min(z + 0.6, 12)) or nil
end
-- ---------------------------------------------------------------- the ring at your feet
local feet
local function ringOn(f, layer, file, sub) local t = f:CreateTexture(nil, layer, nil, sub or 0); t:SetTexture(PIC .. file); return t end
local function oval(t, f, y, w, h) t:ClearAllPoints(); t:SetPoint("CENTER", f, "CENTER", 0, y); t:SetSize(max(w * 2, 1), max(h * 2, 1)) end
local function newFeet()
  local f = CreateFrame("Frame", "SecondNatureFeet", UIParent); f:SetFrameStrata("BACKGROUND"); f:EnableMouse(false); f:SetSize(2, 2); f:Hide()
  f.disc, f.line, f.sus = ringOn(f, "BACKGROUND", "sdisc"), ringOn(f, "BORDER", "sring"), ringOn(f, "BORDER", "sdash")
  f.name = U.WorldText(f, 13, "text", true); f.name:SetWordWrap(false); f.say = U.WorldText(f, 12, "text"); f.say:SetWordWrap(false)
  return f
end
local now, aim = nil, nil          -- (yards of the ring, where it is going)
local function placeFeet()
  local d = A.db.sight.ring
  if not aim or zoom() < 1 then feet:Hide() return end
  now = now and now + (aim.sees - now) * 0.25 or aim.sees
  local at = spot(0, -EYE); feet:ClearAllPoints(); feet:SetPoint("CENTER", UIParent, "CENTER", 0, at + d.up)
  local mid, r, h = S.Ground(0, now / 0.93); mid = mid - at
  local k = d.strength; local cr, cg, cb = U.Hex(A.db.sight.warn.red and S.hot and A.db.sight.high or aim.hue)
  if S.hot and A.db.sight.warn.red and not A.db.calm then k = k * (0.7 + 0.3 * sin(GetTime() * 9)) end
  oval(feet.disc, feet, mid, r, h); oval(feet.line, feet, mid, r, h); feet.disc:SetVertexColor(cr, cg, cb, 0.34 * k * min(1, 240 / r))          -- (a big one is only a line: it must not tint the world)
  feet.line:SetVertexColor(cr, cg, cb, k); feet.line:SetShown(d.inner); feet.disc:SetShown(d.inner and d.fill)
  feet.sus:SetShown(d.sus); if d.sus then local m2, r2, h2 = S.Ground(0, (now + ALERT) / 0.955); oval(feet.sus, feet, m2 - at, r2, h2); feet.sus:SetVertexColor(cr, cg, cb, 0.55 * k) end
  feet.name:SetShown(d.name); feet.say:SetShown(d.name and d.inner)          -- ("sees you here" belongs to the inner ring)
  if d.name then
    feet.name:SetFont(U.BOLD, d.font, "OUTLINE"); feet.say:SetFont(U.FONT, max(8, d.font - 1), "OUTLINE"); feet.say:SetTextColor(cr, cg, cb)
    feet.name:ClearAllPoints(); feet.name:SetPoint("BOTTOMLEFT", feet, "CENTER", min(r * 0.8, 260) + 8, h * 0.62 + mid); feet.say:ClearAllPoints(); feet.say:SetPoint("TOPLEFT", feet.name, "BOTTOMLEFT", 0, -1)
  end
  feet:Show()
end
-- ---------------------------------------------------------------- on a name bar: the eye, and the ring under him
-- (the game lets nobody measure a name bar: everything here hangs on it with sizes of our own)
local marks = {}
local function mark(plate)
  local m = marks[plate]; if m then return m end
  m = CreateFrame("Frame", nil, plate); m:EnableMouse(false); m:SetSize(2, 2); m:SetPoint("CENTER", plate, "CENTER"); m:SetIgnoreParentAlpha(true); m:SetIgnoreParentScale(true)
  m.low = CreateFrame("Frame", nil, m); m.low:EnableMouse(false); m.low:SetAllPoints(); m.low:SetFrameLevel(0)
  m.top = CreateFrame("Frame", nil, m); m.top:EnableMouse(false); m.top:SetAllPoints(); m.top:SetFrameLevel(60)
  m.disc, m.line, m.eye = ringOn(m.low, "BACKGROUND", "sdisc"), ringOn(m.low, "BORDER", "sring"), ringOn(m.top, "OVERLAY", "seye2")
  m:Hide(); marks[plate] = m
  return m
end
local function eyeOf(e) if A.db.sight.tone == "near" and not e.blind then return "seye" .. e.step - 1 end return e.sees < 3 and "seye0" or e.sees < 7.5 and "seye1" or "seye2" end
local function drawMarks(l)
  local d = A.db.sight
  for _, m in pairs(marks) do m.want = false end
  for _, e in ipairs(l) do
    local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, e.u)
    if ok and plate and not (plate.IsForbidden and plate:IsForbidden()) then
      local near = e.step > 1; local eye = d.eye.on and (near or not d.eye.close) and (near or d.eye.harmless or e.sees >= 3); local ring = d.under.on and (near or not d.under.close)
      if eye or ring then
        local m = mark(plate); m.want = true; m:SetScale(UIParent:GetEffectiveScale())
        local r, g, b = U.Hex(e.hue)
        m.eye:SetShown(eye); if eye then m.eye:SetTexture(PIC .. eyeOf(e)); m.eye:SetSize(d.eye.size, d.eye.size); m.eye:ClearAllPoints(); m.eye:SetPoint("BOTTOM", m, "CENTER", 0, d.eye.up); m.eye:SetVertexColor(r, g, b) end
        m.disc:SetShown(ring and d.under.fill); m.line:SetShown(ring and d.under.line)
        if ring then
          local game = d.under.form == "game"; if m.game ~= game then m.game = game; m.disc:SetTexture(PIC .. (game and "sgfill" or "sdisc")); m.line:SetTexture(PIC .. (game and "sgline" or "sring")) end
          -- (how far he is comes in steps: placeMarks glides from one to the next. In the first one you stand rather at its end)
          m.to = e.lo == 0 and e.hi and e.hi * 0.65 or e.far; if not (m:IsShown() and m.u == e.u and m.far) then m.far = m.to end m.u = e.u
          m.tall = e.npc and tall(e.u) or nil; if e.mine then A.sv.global.last = { lo = e.lo, hi = e.hi, to = m.to, far = m.far, tall = m.tall, level = e.level, zoom = zoom(), pitch = pitch and math.deg(pitch), read = cam.p ~= nil, off = cam.off } end          -- (his target, to check a picture by)
          m.r = (game and BODYRING * max(0.8, min((m.tall or ANCHOR) / ANCHOR, 2.5)) or e.sees) / 0.93
          local k = d.under.strength * (near and 1 or 0.75); if game then k = min(1, k * 1.4) end
          m.disc:SetVertexColor(r, g, b, (game and 0.75 or 0.4) * k); m.line:SetVertexColor(r, g, b, k)
        end
      end
    end
  end
  for _, m in pairs(marks) do m.ring = m.want and d.under.on and m.far and (m.disc:IsShown() or m.line:IsShown()); m:SetShown(m.want) end
  S.PlaceMarks()
end
S.marks = marks
function S.PlaceMarks()
  local d, base = A.db.sight.under, S.Dropped()
  for _, m in pairs(marks) do if m.ring and m:IsShown() then
    m.far = m.far + (m.to - m.far) * 0.1; local down, w, h = S.Under(m.far, m.r, m.tall)
    if base then down = spot(m.far, -EYE) - (S.Ground(m.far, m.r)) else down = down * d.hang end          -- (with the bars at their feet only the slant is left)
    oval(m.disc, m, -down, w, h); oval(m.line, m, -down, w, h)
  end end
end
-- name bars at their feet while you are stealthed, if he wants that and the game can. The old value is kept for each character and comes back with the end of stealth, of a fight, at logout, or at the next login
local ATBASE = "nameplateOtherAtBase"
local function bar() local ok, v = pcall(C_CVar.GetCVar, ATBASE); v = ok and P(v); return v ~= nil and v ~= false and tostring(v) or nil end
function S.CanDrop() return bar() ~= nil end
function S.Dropped() return bar() == "2" end
local function who() return (P(UnitName("player")) or "?") .. "-" .. (P(GetRealmName()) or "?") end
local function kept() local g = A.sv.global; if type(g.bars) ~= "table" then g.bars = {} end return g.bars end
local function raise() local k, n = kept(), who(); if k[n] and not InCombatLockdown() then pcall(C_CVar.SetCVar, ATBASE, k[n]); if bar() == k[n] then k[n] = nil end end end
local function dropBars(on)
  local k, n = kept(), who()
  if not on then if k[n] then A:Safe("sight.bars", raise) end return end
  if InCombatLockdown() or k[n] or S.Dropped() or not S.CanDrop() then return end
  local old = bar(); pcall(C_CVar.SetCVar, ATBASE, "2"); if S.Dropped() then k[n] = old end
end
-- ---------------------------------------------------------------- the minimap: where they usually stand, and where they walk (ForeverDB)
local CELL = 120
local grid, routes, gridOf, work
local function letter() return P(UnitFactionGroup("player")) == "Horde" and "H" or "A" end
local function hostile(db, id) local n = db.npc and db.npc[id]; local s = db.nfac and db.nfac[id]; if not n or type(s) == "string" and s:find(letter(), 1, true) or (n[4] or 0) <= 1 then return end          -- (friends, neutral ones who like you too, and rabbits)
   return n[4] and floor(((n[3] or n[4]) + n[4]) / 2 + 0.5) end
local loaded
local function base() local db = rawget(_G, "ForeverDB"); if not db and not loaded and not InCombatLockdown() then loaded = true; pcall(C_AddOns.LoadAddOn, "ForeverDB"); db = rawget(_G, "ForeverDB") end return type(db) == "table" and type(db.spw) == "table" and db or nil end
-- sorts the spots of this continent into squares, a little in every frame
local function sortOut(where)
  local db = base(); if not db then return end
  gridOf, grid, routes = where, {}, {}
  local g, w = grid, routes
  work = coroutine.create(function()
    local n = 0
    local function rest(k) n = n + k; if n > 600 then n = 0; coroutine.yield() end end
    for key, rows in pairs(db.spw) do
      local id = type(key) == "string" and tonumber(key:match("^c(%d+)$")); local lv = id and hostile(db, id)
      if lv then for _, r in ipairs(rows) do if r[1] == where then for k = 2, #r - 1, 2 do local c = floor(r[k] / CELL) * 4096 + floor(r[k + 1] / CELL); local s = g[c]; if not s then s = {}; g[c] = s end local i = #s; s[i + 1], s[i + 2], s[i + 3] = r[k], r[k + 1], lv end rest(#r) end end end
      rest(1)
    end
    for key, rows in pairs(type(db.wpath) == "table" and db.wpath or {}) do
      local id = tonumber(tostring(key):match("^c(%d+)$")); local lv = id and hostile(db, id)
      if lv then for _, r in ipairs(rows) do if r[1] == where and #r >= 8 then
        local q = { lv = lv, loop = r[2] == 1, x1 = 1e9, x2 = -1e9, y1 = 1e9, y2 = -1e9 }
        for k = 3, #r - 2, 3 do q[#q + 1] = r[k]; q[#q + 1] = r[k + 1]; q.x1, q.x2, q.y1, q.y2 = min(q.x1, r[k]), max(q.x2, r[k]), min(q.y1, r[k + 1]), max(q.y2, r[k + 1]) end
        w[#w + 1] = q
      end rest(#r) end end
    end
  end)
  local function go() if not work then return end local ok, err = coroutine.resume(work); if not ok then work = nil; error(err, 0) end if coroutine.status(work) == "dead" then work = nil else C_Timer.After(0, go) end end
  go()
end
-- does the game tell where a creature stands? ClosestUnitPosition is said to answer only in starting zones, and hides its answer. Tried once per creature you see, kept for us to read: how many values came, hidden or not
local tried = {}
function S.Try(u)
  local id = P(UnitGUID(u)); id = type(id) == "string" and tonumber(id:match("^Creature%-.-%-.-%-.-%-.-%-(%d+)")); if not id or tried[id] or not rawget(_G, "ClosestUnitPosition") then return end tried[id] = true
  local r = { pcall(ClosestUnitPosition, id) }; local n = 0; for i = 2, r[1] and 4 or 1 do if r[i] ~= nil then n = n + 1 end end
  local g = A.sv.global; g.near = type(g.near) == "table" and g.near or {}; if #g.near >= 40 then table.remove(g.near, 1) end
  g.near[#g.near + 1] = { id = id, ok = r[1], n = n, hidden = n > 0 and A.Secret(r[2]) or false }
end
function S.Sorted() return grid ~= nil and work == nil, grid, routes end
local map
local function newMap() local f = CreateFrame("Frame", "SecondNatureSpots", Minimap); f:SetAllPoints(); f:EnableMouse(false); f:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 4); f.p, f.d = {}, {}; f:Hide(); return f end
local function drawMap()
  local d = A.db.sight.map
  local ok, x, y, _, where = pcall(UnitPosition, "player"); x, y, where = ok and P(x), ok and P(y), ok and P(where)
  if not (x and y and where) or where ~= 0 and where ~= 1 then map:Hide(); S.says = "in here the game doesn't say where you are, so the minimap stays empty." return end          -- (inside, the game keeps your place to itself)
  if gridOf ~= where then sortOut(where) end
  if not grid then map:Hide(); S.says = "ForeverDB is not on, so the minimap stays empty." return end
  local okV, view = pcall(C_Minimap.GetViewRadius); view = okV and P(view) or 200; if view <= 0 then view = 200 end
  local wide = min(view * 0.94, d.reach); local half = (P(Minimap:GetWidth()) or 140) / 2; local px = half / view
  local face = P(C_CVar.GetCVar("rotateMinimap")) == "1" and P(GetPlayerFacing()) or 0; local c, s = cos(face), sin(face)
  local function at(wx, wy) local ex, no = -(wy - y) * px, (wx - x) * px; return ex * c + no * s, -ex * s + no * c end
  local n, skill = 0, S.Skill()
  if d.spots then
    local near = {}
    for cx = floor((x - wide) / CELL), floor((x + wide) / CELL) do for cy = floor((y - wide) / CELL), floor((y + wide) / CELL) do
      local q = grid[cx * 4096 + cy]
      for i = 1, q and #q or 0, 3 do local far = (q[i] - x) ^ 2 + (q[i + 1] - y) ^ 2; if far < wide ^ 2 then local sees = S.Sees(q[i + 2], false, skill); if d.weak or sees >= 3 then near[#near + 1] = { far, q[i], q[i + 1], sees } end end end
    end end
    table.sort(near, function(a, b) return a[1] < b[1] end)
    for i = 1, min(#near, 60) do
      local e = near[i]; n = n + 1
      local p = map.p[n]; if not p then p = { ringOn(map, "ARTWORK", "sdisc"), ringOn(map, "ARTWORK", "sring", 1), map:CreateTexture(nil, "ARTWORK", nil, 2) }; p[3]:SetTexture(U.M .. "dot"); map.p[n] = p end
      local ax, ay = at(e[2], e[3]); local w = max(9 * d.size, e[4] * 2 * px); local r, g, b = U.Hex(e[4] < 3 and A.db.sight.low or e[4] < 7.5 and A.db.sight.mid or A.db.sight.high)
      for k, t in ipairs(p) do t:ClearAllPoints(); t:SetPoint("CENTER", map, "CENTER", ax, ay); local z = k == 3 and 3 * d.size or w; t:SetSize(z, z); t:SetVertexColor(r, g, b, (k == 1 and 0.4 or 1) * d.strength); t:Show() end
    end
  end
  for i = n + 1, #map.p do for _, t in ipairs(map.p[i]) do t:Hide() end end
  local m = 0
  if d.walks and routes then
    local r, g, b = U.Hex("ff9a3c")
    for _, q in ipairs(routes) do
      if m < 120 and q.x1 < x + wide and q.x2 > x - wide and q.y1 < y + wide and q.y2 > y - wide then
        local gap, rest = view / 16, 0
        local last = q.loop and #q or #q - 2
        for i = 1, last, 2 do
          local ax, ay = q[i], q[i + 1]; local j = i + 2 <= #q and i + 2 or 1; local bx, by = q[j], q[j + 1]; local len = sqrt((bx - ax) ^ 2 + (by - ay) ^ 2); local t = rest
          while t < len and m < 120 do
            local wx, wy = ax + (bx - ax) * t / len, ay + (by - ay) * t / len; t = t + gap
            if (wx - x) ^ 2 + (wy - y) ^ 2 < wide ^ 2 then
              m = m + 1; local o = map.d[m]; if not o then o = map:CreateTexture(nil, "ARTWORK"); o:SetTexture(U.M .. "dot"); map.d[m] = o end
              local sx, sy = at(wx, wy); o:ClearAllPoints(); o:SetPoint("CENTER", map, "CENTER", sx, sy); o:SetSize(3 * d.size, 3 * d.size); o:SetVertexColor(r, g, b, d.strength); o:Show()
            end
          end
          rest = max(0, t - len)
        end
      end
    end
  end
  for i = m + 1, #map.d do map.d[i]:Hide() end
  S.says = not work and ("on the minimap: %s, %s."):format(d.spots and n .. " usual spots" or "usual spots are switched off", not d.walks and "patrols are switched off" or m > 0 and "and a patrol route" or "no patrol route known here")
  map:Show()
end
-- ---------------------------------------------------------------- the warning
local warn, edge
local SAY = { see = "is about to see you", sees = "sees you here", sus = "is getting suspicious" }
function S.NewWarn(parent, name)
  local f = CreateFrame("Frame", name, parent); f:EnableMouse(false); f:SetSize(60, 30)
  f.eye = ringOn(f, "ARTWORK", "seye2"); f.name = U.WorldText(f, 20, "text", true); f.name:SetWordWrap(false); f.say = U.WorldText(f, 16, "text", true); f.say:SetWordWrap(false)
  f.eye:SetPoint("CENTER"); f.name:SetPoint("TOP", f, "BOTTOM", 0, 2); f.say:SetPoint("TOP", f.name, "BOTTOM", 0, -2)
  A:Part(f, "eye", "Eye", f.eye, { noMove = true, noSize = true }); A:Part(f, "name", "Name", f.name, { text = true }); A:Part(f, "say", "Line under it", f.say, { text = true })
  return f
end
function S.DressWarn(f)
  local d = A.db.sight.warn; local s = d.size
  f:SetSize(s * 3, s * 1.9); f.eye:SetSize(s * 2.8, s * 2.8); f.eye:SetVertexColor(U.Hex(A.db.sight.high)); f.eye:SetShown(d.eye); f.name:SetShown(d.text); f.say:SetShown(d.text)
  f.name:SetFont(U.BOLD, s, "OUTLINE"); f.say:SetFont(U.BOLD, max(9, floor(s * 0.8)), "OUTLINE"); U.Wear(f.say, A.db.sight.high)
  A:Fit(f, "warn")
end
function S.Example(f) f.name:SetText("Captain"); f.say:SetText(SAY[A.db.sight.warn.when]); S.DressWarn(f) end
local rang = {}
-- who sets it off: near enough, and not your own target if he doesn't want that
local function alarm(l)
  local d, w = A.db.sight.warn, nil
  if not d.on then return end
  for _, e in ipairs(l) do
    if e.hi and (d.target or not e.mine) and (e.far < e.sees + (d.when == "sus" and ALERT or d.lead) or e.lo > 0 and e.lo < e.sees + (d.when == "sus" and ALERT or 0)) and (not w or e.score > w.score) then w = e end
  end
  return w
end
local function drawWarn(e)
  local d = A.db.sight.warn
  if not e then warn:Hide(); edge:Hide() return end
  if e.u then warn.name:SetText((UnitName(e.u))) else warn.name:SetText("Captain") end
  warn.say:SetText(SAY[d.when]); S.DressWarn(warn); warn:SetShown(d.eye or d.text)
  edge:SetShown(d.edge); edge.t:SetVertexColor(U.Hex(A.db.sight.high))
  local key = e.u and (P(UnitGUID(e.u)) or e.u) or "test"
  if (rang[key] or -99) + 8 < GetTime() then R.Sound(d.snd) end
  rang[key] = GetTime()
end
-- ---------------------------------------------------------------- all of it
local job, glide
function S.Stealthed() local ok, v = pcall(IsStealthed); return ok and P(v) == true end
function S.Active() return A:Live() and A.db.sight.on and S.Can() and not InCombatLockdown() and (S.test or S.Stealthed()) end
local function clear() S.DropCam(); aim, now, S.hot, S.worst = nil, nil, nil, nil; wipe(S.list); feet:Hide(); map:Hide(); warn:Hide(); edge:Hide(); for _, m in pairs(marks) do m:Hide() end end
local turn = 0
local function look()
  if not S.Active() then S.Refresh() return end
  local d = A.db.sight
  local l, worst = S.Scan()
  if S.test and not worst then worst = { sees = 7, far = 9, step = 2, score = 1, hue = d.mid, hi = 10, lo = 8 } end
  local hit = alarm(l); S.hot = hit ~= nil or S.test and d.warn.on
  aim = d.ring.on and worst and (worst.step > 1 or S.hot or not d.ring.close) and worst or nil
  if not aim then now = nil elseif d.ring.name then if aim.u then feet.name:SetText((UnitName(aim.u))) else feet.name:SetText("Captain") end feet.say:SetText(SAY.sees) end
  drawMarks(l); drawWarn(hit or S.test and {} or nil)
  turn = turn + 1; if turn % 2 == 1 then if d.map.on then drawMap() else map:Hide() end end
end
local function pulse() if edge:IsShown() then edge:SetAlpha(A.db.calm and 0.75 or 0.65 + 0.35 * sin(GetTime() * 6)) end readCam(); aimCam(); placeFeet(); S.PlaceMarks() end
function S.Refresh()
  if not feet then return end
  if S.test and (InCombatLockdown() or not A:Live() or not A.db.sight.on) then S.test = false end
  local on = S.Active()
  if on and not job then ask(); turn = 0; job, glide = A:Every(0.2, look), A:Every(0.03, pulse) elseif not on and job then job, glide = A:Stop(job), A:Stop(glide); clear() end
  local u = A.db.sight.under; dropBars(on and u.on and u.feet and (u.line or u.fill))
  if on then look() elseif A.arranging and A:Live() and A.db.sight.on and A.db.sight.warn.on and S.Can() then S.Example(warn); warn:Show() elseif not job then warn:Hide() end
end
function S.Test() if InCombatLockdown() then A:Print("not in a fight.") return end if not (A:Live() and A.db.sight.on) then A:Print("switch stealth vision on first.") return end if not S.Can() then A:Print("this is for rogues and druids.") return end S.test = not S.test; S.Refresh(); if S.test and A.db.sight.map.on then S.turn = (S.turn or 0) + 1; local mine, tries = S.turn, 0; S.says = nil; local function tell() tries = tries + 1; if not S.test or mine ~= S.turn then return end if S.says then A:Print(S.says) elseif tries < 15 then C_Timer.After(1, tell) end end C_Timer.After(1, tell) end end
function S.Stop() S.test = false; if feet then job, glide = A:Stop(job), A:Stop(glide); clear(); dropBars(false) end end
function S.Start()
  raise()          -- (left over from a logout in a fight, or switched off since)
  feet, map = newFeet(), newMap()
  warn = S.NewWarn(UIParent, "SecondNatureWarn"); warn:SetFrameStrata("HIGH"); warn:Hide()
  edge = CreateFrame("Frame", "SecondNatureEdge", UIParent); edge:SetFrameStrata("BACKGROUND"); edge:EnableMouse(false); edge:SetAllPoints(); edge.t = ringOn(edge, "BACKGROUND", "sedge"); edge.t:SetAllPoints(); edge:Hide()
  A:Piece("warn", warn, "Stealth warning", 0, 170, { size = "sight.warn.size", on = function() return S.Can() and A.db.sight.on and A.db.sight.warn.on end })
end
function S.view() return feet, warn, edge, map, job end
-- what really happened: seen out of stealth without an act of your own. Kept with the settings, the last 40, to measure the distances by
local acted = -9
A:OnUnit("UNIT_SPELLCAST_SENT", "player", function() acted = GetTime() end)
A:On("PLAYER_REGEN_DISABLED", function()
  if job and not S.test and GetTime() - acted > 1.5 and S.worst then
    local g, e = A.sv.global, S.worst; g.caught = type(g.caught) == "table" and g.caught or {}
    table.insert(g.caught, { me = P(UnitLevel("player")), skill = S.Skill(), level = e.level, lo = e.lo, hi = e.hi, mid = true, sees = floor(e.sees * 10 + 0.5) / 10 }); while #g.caught > 40 do table.remove(g.caught, 1) end
  end
  S.Refresh()
end)
A:On("PLAYER_REGEN_ENABLED", function() S.Refresh() end)
A:On("UPDATE_STEALTH", function() if S.Stealthed() then S.test = false end end)          -- (the real thing takes over)
A:On("PLAYER_LOGOUT", function() S.DropCam(); raise() end)
A:On("PLAYER_ENTERING_WORLD", function() if not cam.slot and mine()[me()] then S.DropCam() end end)          -- (left over from a crash)
-- (ForeverDB is big: better right after the login than in the moment you go into stealth)
A:On("PLAYER_ENTERING_WORLD", function() if not S.Stealthed() then raise() end if S.Can() and A.db.sight.on and A.db.sight.map.on and not rawget(_G, "ForeverDB") then C_Timer.After(6, function() if A:Live() then base() end end) end end)
for _, e in ipairs({ "UPDATE_STEALTH", "UPDATE_SHAPESHIFT_FORM", "PLAYER_ENTERING_WORLD" }) do A:On(e, function() S.Refresh() end) end
A:On("NAME_PLATE_UNIT_REMOVED", function(u) local ok, p = pcall(C_NamePlate.GetNamePlateForUnit, u); if ok and p and marks[p] then marks[p]:Hide() end end)
-- ---------------------------------------------------------------- the settings
local function on(k) return function() return S.Can() and A.db.sight.on and (not k or A.db.sight[k].on) end end
local function rings() return on("ring")() or on("under")() end
local function pct(v) return ("%d%%"):format(v * 100 + 0.5) end
local function yd(v) return ("%+.1f yd"):format(v) end
local function bars() return P(C_CVar.GetCVar("nameplateShowEnemies")) ~= "0" end
-- three enemies and what the rule says about them, in the colours of now
local function table3(row)
  local r, LV = { f = {} }, { -6, 0, 6 }
  local bg = row:CreateTexture(nil, "BACKGROUND"); bg:SetColorTexture(0.1, 0.13, 0.14, 1); bg:SetPoint("TOPLEFT", 14, -4); bg:SetPoint("BOTTOMRIGHT", -14, 4)
  for i = 1, 3 do
    local f = CreateFrame("Frame", nil, row); f:SetSize(190, 110); f:SetPoint("CENTER", (i - 2) * 200, 0); r.f[i] = f
    f.eye = ringOn(f, "OVERLAY", "seye2"); f.eye:SetSize(34, 34); f.eye:SetPoint("TOP", 0, 2); f.t = U.Text(f, 13, "text", true); f.t:SetPoint("TOP", 0, -32); f.w = U.Text(f, 11, "soft"); f.w:SetPoint("BOTTOM", 0, 2)
    f.disc, f.line = ringOn(f, "ARTWORK", "sdisc"), ringOn(f, "ARTWORK", "sring", 1)
  end
  function r:Read()
    local me, d = P(UnitLevel("player"), 1), A.db.sight
    for i, f in ipairs(r.f) do
      local lv = max(1, me + LV[i]); local e = { sees = S.Sees(lv), step = 1, blind = true }; local c = e.sees < 3 and d.low or e.sees < 7.5 and d.mid or d.high; local R1, G1, B1 = U.Hex(c)
      f.t:SetText("Level " .. lv); f.w:SetText(("sees you at %.1f yards"):format(e.sees)); f.eye:SetTexture(PIC .. eyeOf(e)); f.eye:SetVertexColor(R1, G1, B1); f.eye:SetAlpha(d.eye.on and 1 or 0.2)
      for k, t in ipairs({ f.disc, f.line }) do t:ClearAllPoints(); t:SetPoint("CENTER", f, "TOP", 0, -70); local game = d.under.form == "game"; t:SetTexture(PIC .. (game and (k == 1 and "sgfill" or "sgline") or k == 1 and "sdisc" or "sring")); local w = game and 74 or min(180, 14 + e.sees * 9); t:SetSize(w, w * 0.36); t:SetVertexColor(R1, G1, B1, (k == 1 and 0.4 or 1) * (d.under.on and d.under.strength or 0.15)); t:SetShown(k == 1 and d.under.fill or k == 2 and d.under.line) end
    end
  end
  return r
end
function S.Warn() return { { "slider", "sight.warn.size", "Size", 10, 48, 1 }, { "toggle", "sight.warn.eye", "The eye" }, { "toggle", "sight.warn.text", "Name and words" } } end
function S.Follows() return A.db.sight.ring.cam and canCam() end
function S.Page(sounds)
  local w = S.Warn(); for _, x in ipairs(w) do x.show = on("warn") end
  return { name = "Stealth vision", noPreview = true, inEditor = true, of = "warn",
    { "text", function() return S.Can() and "Only while you are stealthed, and never in a fight. Turn on what you want to see." or "This part is for rogues and druids." end },
    { "toggle", "sight.on", "Stealth vision", show = S.Can },
    { "toggle", "sight.ring.on", "Ring at your feet", hint = "How near the most dangerous one may come. Inside it, he sees you.", show = on() },
    { "toggle", "sight.under.on", "Rings under enemies", hint = "The colour is the sure part. How big and where is a guess.", show = on() },
    { "toggle", "sight.eye.on", "Eyes on the name bars", hint = "Shut: you are safe. Half open: he may get suspicious. Wide open: he may see you.", show = on() },
    { "toggle", "sight.map.on", "Spots and patrols on the minimap", hint = "Where they usually stand near you, not where they are now. Only outdoors.", show = on() },
    { "toggle", "sight.warn.on", "Warning when somebody is about to see you", show = on() },
    { "custom", 122, table3, show = on() },
    { "text", "The distances were measured in Classic, from the front. From behind he sees you later. The game doesn't say which way he looks, and how far away he is comes in steps of 2 to 5 yards.", show = on() },
    { "text", "|cffff9a3cYour enemy name bars are off. The eyes, both rings and the warning need them.|r", show = function() return on()() and not bars() end },
    { "button", function() if InCombatLockdown() then A:Print("not in a fight.") return end pcall(C_CVar.SetCVar, "nameplateShowEnemies", "1"); A:Changed("sight") end, "Enemy name bars", "Turn on", show = function() return on()() and not bars() end },
    { "button", function() S.Test() end, "Show it without stealth, to set it up", "Test", show = on() },
    { "head", "Ring at your feet", show = on("ring") },
    { "toggle", "sight.ring.close", "Only when it gets close", show = on("ring") }, { "toggle", "sight.ring.inner", "Inner circle: here he sees you", show = on("ring") }, { "toggle", "sight.ring.fill", "Colour inside the inner circle", show = function() return on("ring")() and A.db.sight.ring.inner end }, { "toggle", "sight.ring.sus", "Dashed ring: here he gets suspicious", show = on("ring") }, { "toggle", "sight.ring.name", "Say who it is", show = on("ring") }, { "slider", "sight.ring.font", "Letters", 9, 24, 1, show = on("ring") }, { "slider", "sight.ring.strength", "Strength", 0.1, 1, 0.05, pct, show = on("ring") },
    { "slider", "sight.ring.up", "Up and down", -200, 200, 1, show = on("ring") },
    { "head", "Rings under enemies", show = on("under") },
    { "toggle", "sight.under.close", "Only when it gets close", show = on("under") }, { "choice", "sight.under.form", "Size and look", { { "game", "Like the game's own ring" }, { "sees", "As far as he sees you" } }, show = on("under") }, { "toggle", "sight.under.line", "Circle line", show = on("under") }, { "toggle", "sight.under.fill", "Colour inside the circle", show = on("under") }, { "slider", "sight.under.strength", "Strength", 0.1, 1, 0.05, pct, show = on("under") }, { "slider", "sight.under.hang", "How far under the name bar", 0, 2.5, 0.05, pct, show = function() return on("under")() and not A.db.sight.under.feet end },
    { "toggle", "sight.under.feet", "Move name bars down to their feet", hint = "While you are stealthed. The rings fit better then. If a fight starts, the bars stay down until it is over.", show = function() return on("under")() and S.CanDrop() end },
    { "head", "Shape of all rings", show = rings }, { "toggle", "sight.ring.cam", "Follow the camera", hint = "The rings lie as steep as you look down.", show = rings }, { "slider", "sight.ring.tilt", "How flat they lie", 0.1, 0.9, 0.01, pct, hint = "Press Test, click yourself, and match the circle under you.", show = function() return rings() and not S.Follows() end }, { "slider", "sight.ring.fit", "Size of a yard", 0.4, 2, 0.01, pct, show = rings },
    { "head", "Eyes on the name bars", show = on("eye") }, { "toggle", "sight.eye.close", "Only when it gets close", show = on("eye") }, { "toggle", "sight.eye.harmless", "Also on those who hardly see you", show = on("eye") }, { "slider", "sight.eye.size", "Size", 12, 60, 1, show = on("eye") }, { "slider", "sight.eye.up", "Height above the bar", -40, 100, 1, show = on("eye") },
    { "head", "On the minimap", show = on("map") }, { "toggle", "sight.map.spots", "Usual spots", show = on("map") }, { "toggle", "sight.map.walks", "Patrol routes", show = on("map") }, { "slider", "sight.map.reach", "How far around you", 15, 200, 5, function(v) return ("%d yd"):format(v) end, show = on("map") }, { "toggle", "sight.map.weak", "Also those who hardly see you", show = on("map") }, { "slider", "sight.map.size", "Size", 0.5, 2.5, 0.1, pct, show = on("map") }, { "slider", "sight.map.strength", "Strength", 0.1, 1, 0.05, pct, show = on("map") },
    { "head", "Warning", show = on("warn") }, { "choice", "sight.warn.when", "When", { { "see", "He is about to see you" }, { "sus", "He gets suspicious" } }, show = on("warn") }, { "slider", "sight.warn.lead", "Yards before he sees you", 0, 5, 0.5, hint = "Creatures of your level see you at 1.5 yards. From 1.5 on, you are warned for them too.", show = function() return on("warn")() and A.db.sight.warn.when == "see" end },
    { "toggle", "sight.warn.edge", "Red edge round the screen", show = on("warn") }, { "toggle", "sight.warn.red", "The ring at your feet turns red", show = on("warn") }, { "choice", "sight.warn.snd", "Sound", sounds, show = on("warn") }, { "toggle", "sight.warn.target", "Also for your own target", hint = "Off: no alarm for the one you are sneaking up on.", show = on("warn") }, w[1], w[2], w[3],
    { "head", "Who and how well", show = on() }, { "toggle", "sight.players", "Enemy players too", show = on() }, { "slider", "sight.extra", "Extra levels of stealth", 0, 15, 1, hint = "From gear. Your stealth talents are counted by themselves.", show = on() }, { "slider", "sight.more", "They see further", -5, 10, 0.5, yd, hint = "If you get seen sooner than the rings say.", show = on() },
    { "choice", "sight.tone", "The colour says", { { "near", "How close he is to seeing you" }, { "sees", "How well he sees you" } }, show = on() }, { "colour", "sight.low", "Harmless", show = on() }, { "colour", "sight.mid", "Careful", show = on() }, { "colour", "sight.high", "Dangerous", show = on() } }
end
