-- Buffs and debuffs on somebody else, drawn by the game itself (its aura containers). We say which and how they look; we never see them.
-- Buttons can only be prepared while auras may be read; afterwards they work in fights too. The same way HealAssist does it.
local _, A = ...
local U = A.UI
local X = { ok = nil, waiting = {} }
A.Auras = X
X.COLOUR = { Magic = "4f9fff", Curse = "b05cff", Poison = "3ddc5a", Disease = "d9a441" }
X.LETTER = { Magic = "M", Curse = "C", Poison = "P", Disease = "D" }
function X.Open()
  if InCombatLockdown() then return false end
  if C_Secrets and C_Secrets.ShouldAurasBeSecret then local ok, s = pcall(C_Secrets.ShouldAurasBeSecret); if not ok or A.Secret(s) or s == true then return false end end
  return true
end
local function container(parent)
  if X.ok == false then return end
  if not X.loaded then X.loaded = true; if C_AddOns and C_AddOns.LoadAddOn and not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then pcall(C_AddOns.LoadAddOn, "Blizzard_AuraContainer") end end
  local ok, c = pcall(CreateFrame, "AuraContainer", nil, parent, "CustomAuraContainerTemplate")
  if not ok or type(c) ~= "table" or not c.SetUnit or not c.AddAuraGroup then X.ok = false; X.why = tostring(c); return end
  X.ok = true
  pcall(c.EnableMouse, c, false)
  return c
end
local function still(b) pcall(b.EnableMouse, b, false); if b.SetMouseClickEnabled then pcall(b.SetMouseClickEnabled, b, false) end if b.SetMouseMotionEnabled then pcall(b.SetMouseMotionEnabled, b, false) end end
local function colours() local m = {}; for t, h in pairs(X.COLOUR) do m[t] = CreateColor(U.Hex(h)) end return m end
local STYLE = Enum and rawget(Enum, "CustomAuraButtonDispelTypeTextureStyle") or {}
local function dress(btn, size, tint)
  pcall(btn.SetSize, btn, size, size); still(btn)
  local e = btn:CreateTexture(nil, "BACKGROUND"); e:SetPoint("TOPLEFT", -1, 1); e:SetPoint("BOTTOMRIGHT", 1, -1); e:SetColorTexture(0, 0, 0, 0.9)
  local i = btn:CreateTexture(nil, "ARTWORK"); i:SetAllPoints(btn); i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate"); cd:SetAllPoints(i); cd:SetReverse(true); cd:SetDrawEdge(false); cd:SetHideCountdownNumbers(size < 18)
  local top = CreateFrame("Frame", nil, btn); top:SetAllPoints(btn); top:SetFrameLevel(cd:GetFrameLevel() + 1)
  local n = top:CreateFontString(nil, "OVERLAY"); n:SetFont(STANDARD_TEXT_FONT, math.max(7, math.floor(size * 0.5)), "OUTLINE"); n:SetPoint("BOTTOMRIGHT", 2, -1)
  btn:SetIcon(i); btn:SetDurationCooldown(cd)
  if btn.SetApplicationCount and not pcall(btn.SetApplicationCount, btn, n, {}) then pcall(btn.SetApplicationCount, btn, n) end
  if tint and btn.AddDispelTypeTexture then
    local t = btn:CreateTexture(nil, "BACKGROUND", nil, 1); t:SetPoint("TOPLEFT", -2, 2); t:SetPoint("BOTTOMRIGHT", 2, -2); t:SetTexture("Interface\\Buttons\\WHITE8X8"); t:SetVertexColor(0, 0, 0)
    pcall(btn.AddDispelTypeTexture, btn, t, { style = STYLE.PreserveAsset or 3, showWhenHarmful = true, customDispelColorMap = colours() })
  end
end
-- a row of icons. o = { size, max, filter, ids, point ("TOPLEFT"...), tint }. nil while nothing may be prepared yet (try again later)
function X.Row(parent, o)
  if not X.Open() then return end
  local c = container(parent)
  if not c then return end
  local gap = o.gap or 2
  c:SetSize(o.max * (o.size + gap), o.size)
  local setA, setG = c.SetFlowLayoutAnchorPoint or c.SetAuraLayoutAnchorPoint, c.SetFlowLayoutGrowthDirection or c.SetAuraLayoutGrowthDirection
  local FD = rawget(_G, "AnchorUtil") and AnchorUtil.FlowDirection or { Left = -1, Right = 1, Up = 1, Down = -1 }
  if setA then pcall(setA, c, o.point) end
  if setG then pcall(setG, c, o.point:find("RIGHT") and FD.Left or FD.Right, o.point:find("BOTTOM") and FD.Up or FD.Down) end
  local late = c.SetAuraGroupMaxFrameCount and c.SetAuraGroupEnabled and (not o.ids or c.SetAuraGroupCandidateFilters)
  local ok, why = pcall(c.AddAuraGroup, c, "row", o.filter, { maxFrameCount = late and 0 or o.max, sortMethod = rawget(_G, "AuraContainerSortMethod") and AuraContainerSortMethod.Default, candidateFilters = o.ids and not late and { includeSpellIDs = o.ids } or nil,
    layout = { elementWidth = o.size, elementHeight = o.size, elementSpacing = gap, lineSpacing = gap }, initializeFrame = function(btn) pcall(dress, btn, o.size, o.tint) end })
  if ok and late then
    if o.ids then pcall(c.SetAuraGroupCandidateFilters, c, "row", { includeSpellIDs = o.ids }) end
    pcall(c.SetAuraGroupEnabled, c, "row", true); ok, why = pcall(c.SetAuraGroupMaxFrameCount, c, "row", o.max)
  end
  if not ok then c:Hide(); X.why = tostring(why); return end
  if c.SetEnabled then pcall(c.SetEnabled, c, true) end
  return c
end
-- a wash and an edge over a frame while it has something you can remove, in the colour of its kind
function X.Watch(parent, over, strength)
  if not X.Open() then return end
  local c = container(parent)
  if not c or not c.AddAuraSlot then return end
  c:SetAllPoints(over)
  local done
  pcall(c.AddAuraSlot, c, "watch", "HARMFUL|RAID_PLAYER_DISPELLABLE", { initializeFrame = function(btn)
    if not btn.AddDispelTypeTexture then return end
    still(btn); btn:ClearAllPoints(); btn:SetAllPoints(over)
    local wf = CreateFrame("Frame", nil, btn); wf:SetAllPoints(over); wf:SetAlpha(strength or 0.25)
    local how = { style = STYLE.PreserveAsset or 3, showWhenHarmful = true, customDispelColorMap = colours() }
    local w = wf:CreateTexture(nil, "ARTWORK"); w:SetAllPoints(); w:SetTexture("Interface\\Buttons\\WHITE8X8"); btn:AddDispelTypeTexture(w, how)
    local ef = CreateFrame("Frame", nil, btn); ef:SetAllPoints(over)
    for k = 1, 4 do
      local e = ef:CreateTexture(nil, "OVERLAY"); e:SetTexture("Interface\\Buttons\\WHITE8X8")
      if k < 3 then local p = k == 1 and "TOP" or "BOTTOM"; e:SetPoint(p .. "LEFT"); e:SetPoint(p .. "RIGHT"); e:SetHeight(2) else local p = k == 3 and "LEFT" or "RIGHT"; e:SetPoint("TOP" .. p); e:SetPoint("BOTTOM" .. p); e:SetWidth(2) end
      pcall(btn.AddDispelTypeTexture, btn, e, how)
    end
    if btn.SetDispelTypeText then local t = ef:CreateFontString(nil, "OVERLAY"); t:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE"); t:SetPoint("BOTTOMRIGHT", -3, 2); pcall(btn.SetDispelTypeText, btn, t, X.LETTER) end
    done = true
  end })
  if not done then c:Hide(); return end
  return c
end
function X.Unit(c, u) if c and c.unit ~= u then c.unit = u; pcall(c.SetUnit, c, u) end end
function X.Shown(c, on) if c then if c.SetEnabled then pcall(c.SetEnabled, c, on) end c:SetShown(on) end end
-- fn runs as soon as buttons may be prepared (again)
function X.Later(key, fn) X.waiting[key] = fn end
local function retry() if next(X.waiting) and X.Open() then local w = X.waiting; X.waiting = {}; for _, fn in pairs(w) do A.Try(fn) end end end
for _, e in ipairs({ "PLAYER_REGEN_ENABLED", "ADDON_RESTRICTION_STATE_CHANGED", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD" }) do A:On(e, function() if next(X.waiting) then C_Timer.After(0.5, function() if A:Live() then retry() end end) end end) end
