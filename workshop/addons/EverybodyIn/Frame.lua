-- One person: bars, words and signs. The numbers go from the game straight into the bars.
local _, A = ...
local U = A.UI
local P = A.Plain
local F = { all = {}, by = {} }
A.F = F
-- the game's own role icons, the same ones its party frames show
local ROLE = { TANK = "UI-LFG-RoleIcon-Tank-Micro-GroupFinder", HEALER = "UI-LFG-RoleIcon-Healer-Micro-GroupFinder", DAMAGER = "UI-LFG-RoleIcon-DPS-Micro-GroupFinder" }
function F.Role(t, r) local a = ROLE[r]; if not a then return false end local own = rawget(_G, "GetMicroIconForRole"); a = type(own) == "function" and A.Try(own, r) or a; t:SetAtlas(a); U.Wear(t, "ffffff", 1, "tint"); return true end
local function raise(b) b.top:SetFrameLevel(b.hp:GetFrameLevel() + 8) end
function F.Dress(b)
  b.hp = U.Bar(b, "4fb85a", 0.85); b.pp = U.Bar(b, "4f8fe8", 0.85); b.line = U.Edge(b, "foot", 1); b.hp:Within(b); b.pp:Within(b)
  b.top = CreateFrame("Frame", nil, b); b.top:SetAllPoints()
  b.name = U.NameText(b.top, 12); b.name:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE"); b.name:SetWordWrap(false)
  b.pct = U.WorldText(b.top, 11, "text"); b.state = U.WorldText(b.top, 11, "text", true)
  b.role = b.top:CreateTexture(nil, "OVERLAY"); b.role:SetSize(14, 14); b.lead = U.Pic(b.top, "star", 10, "gold", "OVERLAY")
  b.mark = b.top:CreateTexture(nil, "OVERLAY"); b.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons"); b.mark:Hide()
  b.sign = U.Pic(b.top, "tick", 20, "good", "OVERLAY"); b.sign:SetPoint("CENTER"); b.sign:Hide()
  b.red = CreateFrame("Frame", nil, b.top); b.red:SetAllPoints(); b.red.e = U.Edge(b.red, "bad", 2); b.red:Hide()
  b.mine = CreateFrame("Frame", nil, b.top); b.mine:SetAllPoints(); b.mine.e = U.Edge(b.mine, "accent", 1); b.mine:Hide()
  for _, q in ipairs({ { "hp", "Health bar", b.hp, { noMove = true, noSize = true, bar = true } }, { "name", "Name", b.name, { text = true } }, { "pct", "Percent", b.pct, { text = true } }, { "state", "Dead, offline...", b.state, { text = true } }, { "role", "Role", b.role }, { "lead", "Leader star", b.lead }, { "mark", "Raid mark", b.mark }, { "sign", "Ready check", b.sign }, { "pp", "Power bar", b.pp, { noSize = true, bar = true } } }) do A:Part(b, q[1], q[2], q[3], q[4]) end
  raise(b)
end
-- what only the look Solid has: put on, and taken off again
local CROWN = "Interface\\GroupFrame\\UI-Group-LeaderIcon"
local function dressed(b, on)
  if not on and not b.solid then return end
  b.solid = on or nil
  U.OwnTex(b.hp, on and "matte" or nil); U.OwnTex(b.pp, on and "matte" or nil)
  for _, t in ipairs({ b.name, b.pct, b.state }) do U.Drop(t, on) end
  b.line:Key(on and "000000" or "foot"); b.mine.e:Key(on and "f2f2f2" or "accent")
  if on then b.lead:SetTexture(CROWN); U.Wear(b.lead, "ffffff", 1, "tint"); b.lead:SetSize(13, 13) else b.lead:SetTexture(U.M .. "star"); U.Wear(b.lead, "gold", 1, "tint"); b.lead:SetSize(10, 10) end
end
-- c = layout of this size: look bars / seats / calm / solid, w, h ...
function F.Shape(b, c, k)
  k = k or 1
  b.c = c; dressed(b, c.look == "solid")
  local w, h = c.w * k, c.h * k
  local pw = c.power and math.max(2, math.floor(h * 0.12)) or 0
  b.hp:ClearAllPoints(); b.hp:SetPoint("TOPLEFT"); b.hp:SetPoint("BOTTOMRIGHT", 0, pw)
  b.pp:ClearAllPoints(); b.pp:SetPoint("BOTTOMLEFT"); b.pp:SetPoint("BOTTOMRIGHT"); b.pp:SetHeight(math.max(pw - 1, 1)); b.pp:SetShown(pw > 0)
  b.hp:SetOrientation(c.look == "seats" and "VERTICAL" or "HORIZONTAL")
  b.hp:SetReverseFill(false)
  local fs = math.max(8, math.floor(c.font * k))
  b.name:SetFont(STANDARD_TEXT_FONT, fs, "OUTLINE"); b.pct:SetFont(U.FONT, math.max(8, fs - 1), "OUTLINE"); b.state:SetFont(U.BOLD, math.max(8, fs - 1), "OUTLINE")
  b.name:ClearAllPoints(); b.pct:ClearAllPoints(); b.state:ClearAllPoints(); b.role:ClearAllPoints(); b.lead:ClearAllPoints(); b.mark:ClearAllPoints()
  local rs = c.look == "seats" and A.Clamp(h * 0.3, 10 * k, 13 * k) or A.Clamp(h * 0.42, 10 * k, 15 * k)
  if c.look == "seats" then
    b.name:SetPoint("LEFT", b.hp, c.role and h < 48 * k and rs + 3 or 3, 5 * k); b.name:SetPoint("RIGHT", b.hp, -3, 5 * k); b.name:SetJustifyH("CENTER")
    b.pct:SetPoint("BOTTOM", b.hp, 0, 3 * k); b.state:SetPoint("BOTTOM", b.hp, 0, 3 * k)
    b.role:SetPoint("TOPLEFT", 2, -2); b.lead:SetPoint("TOPRIGHT", -2, -2); b.mark:SetPoint("TOP", 0, 5)
  elseif b.solid then          -- (level and name in the corner, the role under it, the rest stays empty)
    b.name:SetFont(U.NameFont(), fs, "OUTLINE"); b.pct:SetFont(U.BOLD, math.max(8, fs - 1), "OUTLINE")
    local low = h - pw < fs * 2 + 8          -- (too low for two lines: everything on one)
    if low then b.name:SetPoint("LEFT", b.hp, 4, 0); b.name:SetPoint("RIGHT", b.hp, -4, 0) else b.name:SetPoint("TOPLEFT", b.hp, 4 * k, -4 * k); b.name:SetPoint("RIGHT", b.hp, -4, 0) end
    b.name:SetJustifyH("LEFT"); rs = A.Clamp(h * 0.3, 9 * k, 16 * k)
    b.pct:SetPoint(low and "RIGHT" or "BOTTOMRIGHT", b.hp, -4, low and 0 or 4 * k); b.state:SetPoint(low and "RIGHT" or "BOTTOMRIGHT", b.hp, -4, low and 0 or 4 * k)
    if low then b.role:SetPoint("BOTTOMRIGHT", b.hp, 0, 0) else b.role:SetPoint("BOTTOMLEFT", b.hp, 0, 0) end b.lead:SetPoint("CENTER", b, "TOPLEFT", 6, 2); b.mark:SetPoint("CENTER", b, "TOP", 0, 0)
  else
    b.name:SetPoint("LEFT", b.hp, c.role and 20 * k or 6, 0); b.name:SetPoint("RIGHT", b.hp, -46 * k, 0); b.name:SetJustifyH("LEFT")
    b.pct:SetPoint("RIGHT", b.hp, -5, 0); b.state:SetPoint("RIGHT", b.hp, -5, 0)
    b.role:SetPoint("LEFT", 4, pw / 2); b.lead:SetPoint("TOPLEFT", -3, 5); b.mark:SetPoint("CENTER", b.hp, 0, 0)
  end
  b.role:SetSize(rs, rs); b.mark:SetSize(math.min(18, h * 0.6), math.min(18, h * 0.6)); b.sign:SetSize(math.min(24, h * 0.7), math.min(24, h * 0.7))
  U.Wear(b.hp.back, c.look == "calm" and "7a2a26" or "foot", c.look == "calm" and 0.95 or 0.85, "flat")
  for n, q in pairs(A.db.s) do if q == c then A:Fit(b, n, k) end end
end
local function classHex(u) local _, c = UnitClass(u); c = P(c); return c and U.ClassHex(c) or "9a9a9a" end
F.ClassHex = classHex
local hundred
local function percent(u) if not hundred and C_CurveUtil then hundred = C_CurveUtil.CreateCurve(); hundred:AddPoint(0, 0); hundred:AddPoint(1, 100) end return UnitHealthPercent(u, false, hundred) end
local GREY = "4a4a4a"
function F.Colour(b)
  local u, c = b.unit, b.c
  if not (u and c) then return end
  local hex = classHex(u)
  if P(UnitIsConnected(u), true) == false then hex = GREY end
  if c.look == "calm" then b.hp:SetStatusBarColor(0.13, 0.135, 0.14); b.name:SetTextColor(U.Hex(hex))
  else local r, g, bl = U.Hex(hex); local q = b.solid and 0.76 or 0.82; b.hp:SetStatusBarColor(r * q, g * q, bl * q); b.name:SetTextColor(1, 1, 1) end
end
function F.Health(b)
  local u = b.unit
  if not u then return end
  b.hp:SetMinMaxValues(0, UnitHealthMax(u)); b.hp:SetValue(UnitHealth(u))
  if b.word then b.pct:SetText("") elseif A.db.percent and b.c and b.c.pct then b.pct:SetFormattedText("%.0f%%", percent(u)) else b.pct:SetText("") end
end
local PCOL = { [0] = "4f8fe8", [1] = "d8483c", [2] = "d88a3c", [3] = "f0d23c" }
function F.Power(b)
  local u = b.unit
  if not (u and b.c and b.c.power) then return end
  local t = P(UnitPowerType(u), 0)
  b.pp:SetMinMaxValues(0, UnitPowerMax(u, t)); b.pp:SetValue(UnitPower(u, t)); b.pp:SetStatusBarColor(U.Hex(b.solid and t == 0 and "006ac5" or PCOL[t] or PCOL[0]))
end
-- the word over the bar: offline, dead, summoned, being raised, far
function F.State(b)
  local u = b.unit
  if not u then return end
  local w, col
  if P(UnitIsConnected(u), true) == false then w, col = "Offline", "a6a6a6"
  elseif P(UnitIsDeadOrGhost(u), false) then
    w, col = "Dead", "ff5c4d"
    if UnitHasIncomingResurrection and P(UnitHasIncomingResurrection(u), false) then w, col = "Raised", "40ff59" end
  end
  local s = C_IncomingSummon and C_IncomingSummon.IncomingSummonStatus and P(C_IncomingSummon.IncomingSummonStatus(u), 0) or 0
  if s == 1 then w, col = "Summoned", "b79be0" elseif s == 2 then w, col = "Coming", "40ff59" elseif s == 3 then w, col = "Said no", "ff5c4d" end
  b.word = w
  b.state:SetText(w or ""); if w then b.state:SetTextColor(U.Hex(col)) end
  F.Health(b); F.Colour(b)
end
function F.Name(b)
  local u = b.unit
  if not u then return end
  local n = UnitName(u)
  if A.hub.nameOf then n = A.hub.nameOf(u, n) or n end                -- (Stage Name covers names while you stream)
  local lv = b.c and b.c.lvl and P(UnitLevel(u), 0) or 0
  if lv > 0 and type(n) ~= "nil" then b.name:SetFormattedText("%d %s", lv, n) else b.name:SetText(n) end
end
function F.Signs(b)
  local u, c = b.unit, b.c
  if not (u and c) then return end
  local r = P(UnitGroupRolesAssigned(u), "NONE")
  b.role:SetShown(c.role and F.Role(b.role, r) or false)
  b.lead:SetShown(P(UnitIsGroupLeader(u), false) == true)
  local m = GetRaidTargetIndex(u)
  if m == nil then b.mark:Hide() elseif A.Secret(m) then if SetRaidTargetIconTexture and pcall(SetRaidTargetIconTexture, b.mark, m) then b.mark:Show() else b.mark:Hide() end
  else b.mark:SetTexCoord((m - 1) % 4 * 0.25, (m - 1) % 4 * 0.25 + 0.25, math.floor((m - 1) / 4) * 0.25, math.floor((m - 1) / 4) * 0.25 + 0.25); b.mark:Show() end
  b.mine:SetShown(P(UnitIsUnit(u, "target"), false) == true)
end
function F.Aggro(b)
  local u = b.unit
  if not (u and A.db.aggro) then b.red:Hide() return end
  local hidden = C_Secrets and C_Secrets.ShouldUnitThreatStateBeSecret and select(2, pcall(C_Secrets.ShouldUnitThreatStateBeSecret, u))
  local s = UnitThreatSituation(u)
  if hidden == true or A.Secret(s) then b.red:Hide() else b.red:SetShown((s or 0) >= 2) end
end
function F.Range(b)
  local u = b.unit
  if not u then return end
  local d = A.db
  if not d.fade or u == "player" or P(UnitIsUnit(u, "player"), false) then b:SetAlpha(1) return end
  local near, asked = UnitInRange(u)
  if A.Secret(near) then if b.SetAlphaFromBoolean then b:SetAlphaFromBoolean(near, 1, d.far) end
  else b:SetAlpha((near or P(asked) == false) and 1 or d.far) end
end
local READY = { ready = { "tick", "good" }, notready = { "cross", "bad" }, waiting = { "ring", "gold" } }
function F.Ready(b, s)
  b.readyNow = s
  local r = READY[s or ""]
  b.sign:SetShown(r ~= nil)
  if r then b.sign:SetTexture(U.M .. r[1]); U.Wear(b.sign, r[2]) end
end
function F.All(b) if b.unit and b.c then F.Name(b); F.State(b); F.Power(b); F.Signs(b); F.Aggro(b); F.Range(b) end end

-- buffs of yours and debuffs you can remove, drawn by the game
function F.Auras(b)
  local X, c, d = A.Auras, b.c, A.db
  if not (c and b.unit and X) then return end
  local want = table.concat({ d.hots and c.hot or 0, d.hotMax, d.dispel and 1 or 0, d.wash }, "|")
  if b.auraSig ~= want then
    if not X.Open() then X.Later(b, function() F.Auras(b) end) return end
    X.Shown(b.hots, false); X.Shown(b.watch, false); b.hots, b.watch = nil, nil
    if d.hots and c.hot > 0 then b.hots = X.Row(b, { size = c.hot, max = d.hotMax, filter = "HELPFUL|PLAYER|RAID", point = "TOPRIGHT" }); if b.hots then b.hots:SetPoint("TOPRIGHT", b, "TOPRIGHT", -2, -2); b.hots:SetFrameLevel(b.hp:GetFrameLevel() + 5) end end
    if d.dispel then b.watch = X.Watch(b, b.hp, d.wash / 100); if b.watch then b.watch:SetFrameLevel(b.hp:GetFrameLevel() + 2) end end
    b.auraSig = X.ok == false and want or (b.hots or b.watch or not (d.hots or d.dispel)) and want or nil
  end
  X.Unit(b.hots, b.unit); X.Unit(b.watch, b.unit)
end
