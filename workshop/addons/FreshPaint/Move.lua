-- Every window of the game can be dragged by its top edge, and stays where you put it.
-- The game keeps opening and closing them; we only put them back in your place each time the game has placed them.
local _, A = ...
local B, U = A.B, A.UI
local V = { grips = {}, home = {} }
A.V = V
local busy = {}
-- These the game puts somewhere each time for a reason (in a stack, at your mouse, by its edit mode), or lets you drag itself: not ours to move.
local LEAVE = {}
for n in ("GroupLootFrame1 GroupLootFrame2 GroupLootFrame3 GroupLootFrame4 LootFrame TalkingHeadFrame StackSplitFrame StaticPopup1 StaticPopup2 StaticPopup3 StaticPopup4 PVPReadyDialog PVPRoleCheckPopup PVPFramePopup PVPReadyPopup GuildInviteFrame RecruitAFriendRecruitmentFrame WardrobeCustomSetEditFrame " ..
  "BattlefieldMapFrame StopwatchFrame GroupLootHistoryFrame DeathRecapFrame EditModeManagerFrame EditModeSystemSettingsDialog EditModeLayoutDialog EditModeImportLayoutDialog EditModeUnsavedChangesDialog LFGInvitePopup RolePollPopup QuickJoinRoleSelectionFrame AddFriendFrame FriendsFriendsFrame BankCleanUpConfirmationPopup ColorPickerFrame AddonDialog"):gmatch("%S+") do LEAVE[n] = true end
local function theirs(w) return w[1] == "map" and C_AddOns.IsAddOnLoaded("Questicus") or w[1] == "bags" and C_AddOns.IsAddOnLoaded("CCBOAB") or w.tip end
local function may(f) return not (InCombatLockdown() and f:IsProtected()) end
local function on() return A:Live() and A.db.move end
local function ratio(f) local s = (f:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1); return s > 0 and s or 1 end
local function base(f, k) return f[k .. "Base"] or f[k] end          -- (the game's edit mode wraps these two; the plain one is wanted)
local function big(f) if type(f.IsMaximized) == "function" and f:IsMaximized() then return true end local w, h = f:GetSize(); local s = ratio(f); return (w or 0) * s >= UIParent:GetWidth() * 0.97 and (h or 0) * s >= UIParent:GetHeight() * 0.9 end
-- x, y = the window's top left corner, measured from the middle of the screen. Its top edge always stays in reach. (The left edge, because many windows grow to the right.)
local function put(f, x, y)
  local s, w, h, mine = ratio(f), UIParent:GetWidth() / 2, UIParent:GetHeight() / 2, f:GetWidth() * ratio(f)
  x, y = A.Clamp(x, 80 - w - mine, w - 80), A.Clamp(y, 40 - h, h)
  busy[f] = true; base(f, "ClearAllPoints")(f); base(f, "SetPoint")(f, "TOPLEFT", UIParent, "CENTER", x / s, y / s); busy[f] = nil
  return x, y
end
local function corner(f) local x, y, w, h = A.Spot(f); if x then return x - w / 2, y + h / 2 end end
local function saved(n) local at = A.db.at[n]; return type(at) == "table" and tonumber(at[1]) and tonumber(at[2]) and at or nil end
function V.Apply(f, n)
  local at = saved(n)
  if not on() or not at or busy[f] or big(f) then return end
  if not may(f) then V.later = true return end
  V.moved[n] = true; put(f, at[1], at[2])
end
V.moved = {}
local function note(f, n) local h = {}; for i = 1, f:GetNumPoints() do h[i] = { f:GetPoint(i) } end if #h > 0 then V.home[n] = h end end
local function home(f, n)          -- to where the game had it
  local h = V.home[n]; V.moved[n] = nil
  if not h then return end
  busy[f] = true; base(f, "ClearAllPoints")(f); for _, q in ipairs(h) do base(f, "SetPoint")(f, unpack(q, 1, 5)) end busy[f] = nil
end
function V.Back(n) A.db.at[n] = nil; local g = V.grips[n]; if g and V.moved[n] then if may(g.f) then home(g.f, n) else V.later = true end end end
function V.All() local l = {}; for n in pairs(A.db.at) do l[#l + 1] = n end for _, n in ipairs(l) do V.Back(n) end end
local function drag(g)
  if not may(g.f) then g:GetScript("OnDragStop")(g) return end
  local cx, cy = GetCursorPosition(); local s = UIParent:GetEffectiveScale()
  g.x, g.y = put(g.f, g.ox + cx / s, g.oy + cy / s)
end
local function grip(f, n)
  local g = CreateFrame("Frame", nil, f)
  g.f = f; V.grips[n] = g
  -- (the bag's title is a button of the game: the strip starts beside its picture, and leaves the title's own click alone)
  local bag = n == "ContainerFrameCombinedBags"
  g:SetPoint("TOPLEFT", bag and 60 or 0, 0); g:SetPoint("TOPRIGHT", -30, 0); g:SetHeight(24); g:SetFrameLevel(math.min((f:GetFrameLevel() or 1) + 20, 500))
  g:EnableMouse(true); g:RegisterForDrag("LeftButton")
  g:SetScript("OnDragStart", function(self)
    if not may(f) or big(f) then return end
    local x, y = corner(f); if not x then return end
    local cx, cy = GetCursorPosition(); local s = UIParent:GetEffectiveScale()
    self.ox, self.oy = x - cx / s, y - cy / s
    V.moved[n] = true; self:SetScript("OnUpdate", drag)
  end)
  g:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil); if self.x then A.db.at[n] = { self.x, self.y }; self.x = nil; A:Fire("MOVED", f) end end)
  g:SetScript("OnHide", function(self) if self:GetScript("OnUpdate") then self:GetScript("OnDragStop")(self) end end)
  g:SetScript("OnMouseUp", function(_, b) if b == "RightButton" and IsShiftKeyDown() then V.Back(n) elseif bag and b == "LeftButton" and not g.x and type(f.PortraitButton) == "table" and f.PortraitButton.Click then f.PortraitButton:Click() end end)
  note(f, n)
  -- the game puts its windows in their place again and again: take note of it, then ours
  local new
  hooksecurefunc(f, "ClearAllPoints", function() if not busy[f] and not big(f) then new = true end end)
  hooksecurefunc(f, "SetPoint", function(_, p, ...)
    if busy[f] or big(f) then return end
    local h = V.home[n]; if new or not h then h = {}; V.home[n] = h; new = nil end
    for i, q in ipairs(h) do if q[1] == p then table.remove(h, i) break end end
    h[#h + 1] = { p, ... }; V.Apply(f, n)
  end)
  f:HookScript("OnShow", function() V.Apply(f, n) end)
end
function V.Refresh()
  if not A.db then return end
  for _, w in ipairs(B.WINDOWS) do if not theirs(w) then
    for _, n in ipairs(w[3]) do
      local f = not LEAVE[n] and rawget(_G, n)
      if type(f) == "table" and f.HookScript and f.GetParent and not (f.IsForbidden and f:IsForbidden()) then
        local p = f:GetParent()
        if p == UIParent or p == nil then
          if on() and not V.grips[n] and may(f) then grip(f, n) end
          local g = V.grips[n]
          if g and may(g) then g:SetShown(on() and true or false) end
          if g and V.moved[n] and not (on() and saved(n)) then if may(f) then home(f, n) else V.later = true end
          elseif g and f:IsShown() then V.Apply(f, n) end
        end
      end
    end
  end end
end
A:Always("PLAYER_REGEN_ENABLED", function() if V.later then V.later = nil; V.Refresh() end end)
