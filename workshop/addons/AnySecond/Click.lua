-- Any Second: click an icon to cast it. The icons themselves only show; over each one lies a protected button of the game's kind,
-- placed between fights. In a fight nothing can move, so what lies under your mouse is always what you see there.
local _, A = ...
local U, T = A.UI, A.T
local C = { all = {} }
A.C = C
local GROUPS = { "main", "util", "extra", "bars", "key" }          -- (buffs only show what runs; on the runway and in the wings the icons travel)
local function holder(k)
  local h = C.all[k]; if h then return h end
  h = CreateFrame("Frame", "AnySecondClick" .. k, UIParent, "SecureHandlerStateTemplate"); h:SetAllPoints(UIParent); h:SetFrameStrata("MEDIUM"); h:EnableMouse(false); h.b = {}; C.all[k] = h
  return h
end
local function button(h, k, i)
  local b = CreateFrame("Button", "AnySecond" .. k .. i, h, "SecureActionButtonTemplate"); h.b[i] = b
  b:RegisterForClicks("LeftButtonUp"); b:SetAttribute("useOnKeyDown", false)
  if b.SetPassThroughButtons then b:SetPassThroughButtons("RightButton", "MiddleButton") end          -- (the right button still turns the camera)
  b.over = U.Edge(b, "gold", 1); b.over:Key("gold", 0)
  b.down = U.Round(b, "text", 0, "ARTWORK"); b.down:SetAllPoints()
  b:HookScript("OnEnter", function()
    b.over:Key("gold", 1)
    if InCombatLockdown() or not b.e then return end
    GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText((T.Info(b.e)), U.Hex(U.c.gold)); GameTooltip:AddLine("Click to use it.", 1, 1, 1, true); GameTooltip:Show()
  end)
  b:HookScript("OnLeave", function() b.over:Key("gold", 0); U.Wear(b.down, "text", 0); GameTooltip:Hide() end)
  b:HookScript("OnMouseDown", function(_, m) if m == "LeftButton" then U.Wear(b.down, "text", 0.3) end end)
  b:HookScript("OnMouseUp", function() U.Wear(b.down, "text", 0) end)
  return b
end
local function give(b, e)
  local kind, what
  if e.t == "spell" or e.t == "run" then kind, what = "spell", C_Spell.GetSpellName(e.id) elseif e.t == "item" then kind, what = "item", "item:" .. e.id elseif e.t == "slot" then kind, what = "item", tostring(e.id) end
  if not what then kind = nil end
  b:SetAttribute("*type1", kind); b:SetAttribute("spell", kind == "spell" and what or nil); b:SetAttribute("item", kind == "item" and what or nil)
  b.e = e
  return kind ~= nil
end
function C.On() return A:Live() and A.db.click and not A.arranging end
-- what a row keeps while you fight, whatever is changed in the settings meanwhile: its order, its sizes, the arrangement. The buttons over it can't follow until the end
function C.Fixed(f) return InCombatLockdown() and f.armed or nil end
function C.Style() return InCombatLockdown() and C.style or A.db.style end
function C.Write()
  if not (A.groups and A.db and (A.db.click or next(C.all))) then return end
  A:Safe("click", function()
    C.style = nil
    for _, k in ipairs(GROUPS) do
      local f, n = A.groups[k], 0
      if f then f.armed = nil end
      if C.On() and f and f.used and f.fixed then
        local h = holder(k)
        for i, e in ipairs(f.fixed) do
          local x = f.icons[i]; local cx, cy, w, hh
          if e.t ~= "buff" and x and x.k == T.Key(e) then cx, cy, w, hh = A.Spot(x) end
          if cx then n = n + 1; local b = h.b[n] or button(h, k, n); if give(b, e) then b:ClearAllPoints(); b:SetPoint("CENTER", UIParent, "CENTER", cx, cy); b:SetSize(w, hh); b:Show() else b:Hide() end end
        end
        if n > 0 then f.armed = { list = f.fixed, g = A.Copy(A.db.g[k]) }; C.style = A.db.style end
        RegisterStateDriver(h, "visibility", A.db.when == "fight" and "[combat]show;hide" or "show")
      end
      local h = C.all[k]
      if h then
        for i = n + 1, #h.b do h.b[i]:Hide(); h.b[i].e = nil end
        if n == 0 then UnregisterStateDriver(h, "visibility"); h:Hide() end
      end
    end
  end)
end
