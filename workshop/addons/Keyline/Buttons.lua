-- One button: how it looks and what its key line says. The game does the casting (secure buttons); this file only paints.
local _, A = ...
local U = A.UI
local P = A.Plain
local K = { all = {}, bySlot = {} }
A.K = K
local AB = C_ActionBar or {}
local SHAPE = { key = "rounded", square = "square", rounded = "rounded", circle = "circle", six = "six", cut = "cut" }
local white
local function colours()                 -- (a yes / no the game may hide: it picks one of two colours for us)
  if not white then
    local r, g, b = U.Hex("6f8fd8")
    white, K.blue, K.dark = CreateColor(1, 1, 1, 1), CreateColor(r, g, b, 1), CreateColor(0.42, 0.42, 0.42, 1)
  end
end
function K.Dress(b)
  colours()
  b.icon = b:CreateTexture(nil, "ARTWORK"); b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.back = b:CreateTexture(nil, "BACKGROUND"); b.back:SetVertexColor(0.04, 0.04, 0.04, 0.7)
  b.edge = b:CreateTexture(nil, "OVERLAY"); b.halo = b:CreateTexture(nil, "OVERLAY"); b.halo:SetTexture(U.M .. "halo"); b.halo:SetBlendMode("ADD"); b.halo:Hide()
  if b.CreateMaskTexture then b.mask = b:CreateMaskTexture(); b.mask:SetAllPoints(b.icon); b.icon:AddMaskTexture(b.mask) end
  b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate"); b.cd:SetAllPoints(b.icon); b.cd:SetDrawBling(false); b.cd:SetDrawEdge(false); b.cd:SetSwipeColor(0, 0, 0, 0.7)
  b.top = CreateFrame("Frame", nil, b); b.top:SetAllPoints(); b.top:SetFrameLevel(b.cd:GetFrameLevel() + 2)
  b.line = U.Round(b.top, "bg", 0.92); b.keyText = U.Text(b.top, 11, "text", true); b.keyText:SetJustifyH("CENTER")
  b.n = U.WorldText(b.top, 12, "text", true); b.word = U.WorldText(b.top, 9, "text"); b.word:SetWordWrap(false)
  b.up = U.Pic(b.top, "star", 12, "gold", "OVERLAY"); b.up:SetPoint("TOPRIGHT", b.icon, 3, 3); b.up:Hide()
  b.free = b.top:CreateTexture(nil, "ARTWORK"); b.free:SetAllPoints(b.icon); b.free:SetBlendMode("ADD"); b.free:Hide(); b.freeEdge = b.top:CreateTexture(nil, "OVERLAY"); b.freeEdge:SetAllPoints(b.icon); b.freeEdge:Hide()
  A:Part(b, "key", "Key", b.keyText, { text = true }); A:Part(b, "line", "Key line", b.line, { noSize = true }); A:Part(b, "n", "How many you carry", b.n, { text = true }); A:Part(b, "word", "Macro name", b.word, { text = true }); A:Part(b, "up", "Higher rank star", b.up); A:Part(b, "halo", "Glow", b.halo)
  local g = b.halo:CreateAnimationGroup(); g:SetLooping("BOUNCE"); local a = g:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0.35); a:SetDuration(0.5); b.pulse = g
  b:HookScript("OnEnter", function() K.Tip(b) end); b:HookScript("OnLeave", function() GameTooltip:Hide() end)
end
function K.Size(b, w, h)
  local d = A.db
  local key = d.shape == "key"
  local line = d.keys == "line" and math.max(11, math.floor(h * 0.3)) or 0
  b.tall = h + line
  b.icon:ClearAllPoints(); b.icon:SetPoint("TOPLEFT"); b.icon:SetSize(w, h)
  -- (the four-cornered shapes follow the roundness; circle, six and cut are what they are)
  local r = U.Roundness(); local four = d.shape == "key" or d.shape == "square" or d.shape == "rounded"
  local file = four and (r > 0 and U.M .. "q" .. A.Clamp(math.floor(r / (math.min(w, h) / 2) * 8 + 0.5), 1, 8) or A.MEDIA .. "square") or A.MEDIA .. SHAPE[d.shape]
  b.back:SetTexture(file); b.back:SetAllPoints(b.icon)
  if four then U.Shape(b.edge, "e") else U.Shape(b.edge); b.edge:SetTextureSliceMargins(0, 0, 0, 0); b.edge.roundIs = nil; b.edge:SetTexture(A.MEDIA .. SHAPE[d.shape] .. "_edge") end
  b.edge:SetAllPoints(b.icon); U.Wear(b.edge, "line", 1, "tint")
  b.free:SetTexture(file); if four then U.Shape(b.freeEdge, "f") else U.Shape(b.freeEdge); b.freeEdge:SetTextureSliceMargins(0, 0, 0, 0); b.freeEdge.roundIs = nil; b.freeEdge:SetTexture(A.MEDIA .. SHAPE[d.shape] .. "_edge") end
  if b.mask then b.mask:SetTexture(file, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE") end
  b.cd:SetSwipeTexture(file)
  b.halo:ClearAllPoints(); b.halo:SetPoint("TOPLEFT", b.icon, -w * 0.24, h * 0.24); b.halo:SetPoint("BOTTOMRIGHT", b.icon, w * 0.24, -h * 0.24)
  b.line:SetShown(line > 0); b.line:ClearAllPoints(); b.line:SetPoint("TOPLEFT", b.icon, "BOTTOMLEFT", 0, -1); b.line:SetPoint("TOPRIGHT", b.icon, "BOTTOMRIGHT", 0, -1); b.line:SetHeight(math.max(line - 2, 1))
  b.keyText:ClearAllPoints(); b.keyText:SetShown(d.keys ~= "none")
  local fs = math.max(8, math.floor(h * 0.24))
  b.keyText:SetFont(U.BOLD, fs, line > 0 and "" or "OUTLINE")
  if line > 0 then b.keyText:SetPoint("CENTER", b.line, 0, 0) else b.keyText:SetPoint("TOPRIGHT", b.icon, -2, -2) end
  b.n:SetFont(U.BOLD, math.max(9, math.floor(h * 0.3)), "OUTLINE"); b.n:ClearAllPoints(); b.n:SetPoint("BOTTOMRIGHT", b.icon, -1, 1)
  b.word:ClearAllPoints(); b.word:SetPoint("BOTTOM", b.icon, 0, 1); b.word:SetWidth(w); b.word:SetJustifyH("CENTER")
  b.cd:SetHideCountdownNumbers(not d.numbers)
  A:Fit(b, "button", h / 46)
end
-- "SHIFT-2" as the line has room for
local SHORT = { MOUSEWHEELUP = "Wheel up", MOUSEWHEELDOWN = "Wheel dn", BUTTON3 = "Mouse 3", BUTTON4 = "Mouse 4", BUTTON5 = "Mouse 5", SPACE = "Space", BACKSPACE = "Back", CAPSLOCK = "Caps", NUMPADPLUS = "N +", NUMPADMINUS = "N -", NUMPADMULTIPLY = "N *", NUMPADDIVIDE = "N /", NUMPADDECIMAL = "N ." }
function K.KeyName(key, w)
  if not key or key == "" then return "" end
  local mods, base = {}, key
  for m, n in pairs({ ALT = "Alt", CTRL = "Ctrl", SHIFT = "Shift" }) do if base:find(m .. "-", 1, true) then mods[#mods + 1] = n; base = base:gsub(m .. "%-", "") end end
  table.sort(mods)
  base = SHORT[base] or base:gsub("^NUMPAD", "N ")
  if #mods == 0 then return base end
  local full = table.concat(mods, " ") .. " " .. base
  if w and w >= #full * 7.2 then return full end
  local s = ""
  for _, m in ipairs(mods) do s = s .. m:sub(1, w and w >= 40 and 2 or 1) .. (w and w >= 40 and " " or "") end
  return s .. base
end
function K.ShowKey(b, key) b.key = key; b.keyText:SetText(K.KeyName(key, b.icon:GetWidth())) end

-- ---------------------------------------------------------------- the colour of the line: switched on, too far, lit up
function K.Line(b)
  local d = A.db
  local c, t = nil, "text"
  if b.far then c = d.far elseif b.lit then c = d.lit; t = "bg" elseif b.on then c = U.c.accent; t = "bg" end
  if d.keys == "line" then U.Wear(b.line, c or "bg", 0.92); U.Wear(b.keyText, t); if c == d.far then U.Wear(b.keyText, "text") end
  else U.Wear(b.keyText, c or "text") end
  U.Wear(b.edge, b.on and "accent" or "line", 1, "tint")
end
local function lit(b, on)
  b.lit = on
  local how = A.db.glow
  if on and how ~= "line" and not A.E.Get("button", "halo", "hide") then b.halo:SetVertexColor(U.Hex(A.db.lit)); b.halo:Show(); if how == "pulse" then b.pulse:Play() else b.pulse:Stop() end else b.pulse:Stop(); b.halo:Hide() end
  K.Line(b)
end
K.Lit = lit
function K.Usable(b)
  if not b.slot then return end
  local use, power = AB.IsUsableAction(b.slot)
  if b.far and A.db.wash then b.icon:SetVertexColor(U.Hex(A.db.far)); return end
  if not A.db.wash then b.icon:SetVertexColor(1, 1, 1) return end
  if A.Secret(use) or A.Secret(power) then
    -- can't be asked, only shown: without power blue, otherwise as it is
    local c = C_CurveUtil and C_CurveUtil.EvaluateColorFromBoolean(power, K.blue, white)
    if c then b.icon:SetVertexColor(c:GetRGB()) end
  elseif use then b.icon:SetVertexColor(1, 1, 1) elseif power then b.icon:SetVertexColor(K.blue:GetRGB()) else b.icon:SetVertexColor(K.dark:GetRGB()) end
end
function K.Cool(b)
  if not b.slot then return end
  local info = AB.GetActionCooldown(b.slot)
  local on = info and P(info.isActive)
  if on == nil and info then local d = P(info.duration); on = d == nil or d > 0 end
  if on then
    local o = AB.GetActionCooldownDuration and AB.GetActionCooldownDuration(b.slot)
    if o then b.cd:SetCooldownFromDurationObject(o) elseif P(info.startTime) and P(info.duration) then b.cd:SetCooldown(info.startTime, info.duration) end
  else b.cd:Clear() end
  b.icon:SetDesaturated(A.db.grey and on and P(info.isOnGCD) ~= true or false)
end
function K.State(b) if b.slot then local on = P(AB.IsCurrentAction(b.slot)) or P(AB.IsAutoRepeatAction(b.slot)); b.on = on and true or nil; K.Line(b) end end
-- The game counts who asks it to watch a slot's range, for every addon together. Asking or giving back too often
-- can crash the whole game (2026-12-26, beside EllesmereUI's bars). So: ask once, give back once, and only while Keyline is in use.
local asked = {}
function K.Range(slot)
  if not slot or not AB.EnableActionRangeCheck then return end
  local want = A:Live() and A.db.range and K.bySlot[slot] ~= nil and next(K.bySlot[slot]) ~= nil and AB.GetActionTexture(slot) ~= nil or false
  if want == (asked[slot] or false) then return end
  asked[slot] = want or nil
  AB.EnableActionRangeCheck(slot, want)
end
function K.RangeAll()
  local all = {}
  for slot in pairs(asked) do all[slot] = true end
  for slot in pairs(K.bySlot) do all[slot] = true end
  for slot in pairs(all) do K.Range(slot) end
end
-- a place for what you hold on the mouse
function K.Free(b)
  local on = K.holding and b.slot ~= nil or false
  b.free:SetShown(on); b.freeEdge:SetShown(on)
  if on then U.Wear(b.free, "gold", 0.3, "tint"); U.Wear(b.freeEdge, "gold", 1, "tint") end
end
function K.Paint(b)
  local slot = b.slot
  local pic = slot and AB.GetActionTexture(slot)
  b.has = pic ~= nil
  b.icon:SetTexture(pic); b.icon:SetShown(pic ~= nil)
  b.n:SetText(pic and AB.GetActionDisplayCount and AB.GetActionDisplayCount(slot) or "")
  local kind, id
  if pic then kind, id = GetActionInfo(slot) end
  b.kind, b.id = P(kind), P(id)
  b.word:SetText(A.db.words and b.kind == "macro" and AB.GetActionText(slot) or "")
  b.far = nil
  K.Range(slot)
  b.up:SetShown(A.db.ranks and b.kind == "spell" and K.Newer(b.id) ~= nil)
  b:SetAlpha((pic ~= nil or A.db.empty or K.show or K.holding) and 1 or 0)
  K.Free(b)
  if pic then K.Usable(b); K.Cool(b); K.State(b); lit(b, b.kind == "spell" and K.litSpells[b.id] or false) else b.cd:Clear(); b.on = nil; lit(b, false) end
end
K.litSpells = {}

-- ---------------------------------------------------------------- the extra one: a star on a spell you know in a higher rank
local best
function K.ForgetRanks() best = nil end
function K.Newer(id)
  if not id then return end
  if not best then
    best = {}
    local B = C_SpellBook
    if B and B.GetNumSpellBookSkillLines and Enum.SpellBookSpellBank then
      for l = 1, B.GetNumSpellBookSkillLines() do
        local line = B.GetSpellBookSkillLineInfo(l)
        for i = (line and line.itemIndexOffset or 0) + 1, (line and line.itemIndexOffset + line.numSpellBookItems or 0) do
          local it = B.GetSpellBookItemInfo(i, Enum.SpellBookSpellBank.Player)
          if it and it.spellID and it.name and it.itemType == Enum.SpellBookItemType.Spell and not it.isPassive then best[it.name] = it.spellID end      -- (higher ranks come later in the book)
        end
      end
    end
  end
  local name = C_Spell.GetSpellName(id)
  local top = name and best[name]
  if top and top ~= id then return top end
end
function K.UpgradeRanks()
  if InCombatLockdown() then A:Print("not during a fight.") return 0 end
  local n = 0
  for slot = 1, 180 do
    local kind, id = GetActionInfo(slot)
    local top = kind == "spell" and K.Newer(id)
    if top then C_Spell.PickupSpell(top); PlaceAction(slot); ClearCursor(); n = n + 1 end
  end
  A:Print(n == 0 and "every spell on your bars is the newest you know." or n .. " spells changed to their newest rank.")
  return n
end
function K.Tip(b)
  if K.binding then return end
  if A.db.tips == "none" or A.db.tips == "calm" and InCombatLockdown() then return end
  GameTooltip:SetOwner(b, "ANCHOR_TOPRIGHT")
  if b.tip then b.tip() elseif b.slot and b.has then GameTooltip:SetAction(b.slot) else GameTooltip:Hide(); return end
  local top = b.kind == "spell" and b.up:IsShown() and K.Newer(b.id)
  if top then GameTooltip:AddLine("You know a higher rank. Settings, Buttons: put the newest ranks on my bars.", U.Hex(U.c.gold)) end
  GameTooltip:Show()
end
