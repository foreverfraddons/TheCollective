-- What a click on somebody does. Plain left click targets; the game drops target and menu on other clicks, so those go
-- through a hidden helper button (the way HealAssist found).
local _, A = ...
local K = {}
A.K = K
K.COMBOS = { { "", 1, "Left click" }, { "", 2, "Right click" }, { "", 3, "Middle click" }, { "shift-", 1, "Shift + left" }, { "ctrl-", 1, "Ctrl + left" }, { "alt-", 1, "Alt + left" }, { "shift-", 2, "Shift + right" }, { "ctrl-", 2, "Ctrl + right" } }
K.DEFAULT = { "target", "menu", "focus", "assist", "none", "none", "none", "none" }
K.DOES = { { "none", "Nothing" }, { "target", "Target" }, { "menu", "Menu" }, { "assist", "Target what they fight" }, { "focus", "Focus" }, { "follow", "Follow" }, { "taunt", "Taunt what hits them" }, { "kick", "Interrupt what they fight" }, { "pet", "Send my pet to help" }, { "spell", "A spell" } }
local TAUNT = { WARRIOR = { 355 }, DRUID = { 6795 } }
local KICK = { WARRIOR = { 6552, 72 }, ROGUE = { 1766 }, SHAMAN = { 8042 }, MAGE = { 2139 } }
local n = 0
local function proxy(b, kind)
  b.helpers = b.helpers or {}
  if not b.helpers[kind] then
    n = n + 1
    local p = CreateFrame("Button", "EverybodyInHelper" .. n, b, "SecureActionButtonTemplate")
    p:SetAllPoints(b); p:SetAlpha(0); p:EnableMouse(false); p:RegisterForClicks("AnyUp")
    p:SetAttribute("type", kind); p:SetAttribute("useparent-unit", true); p:SetAttribute("useOnKeyDown", false)
    b.helpers[kind] = "/click EverybodyInHelper" .. n
  end
  return b.helpers[kind]
end
local function first(list) for _, id in ipairs(list or {}) do local name = C_Spell.GetSpellName(id); if name and C_Spell.GetSpellInfo(name) then return name end end end
function K.Dress(b)
  local _, class = UnitClass("player")
  for i, c in ipairs(K.COMBOS) do
    local what = A.db.clicks[i] or "none"
    local pre, btn = c[1], c[2]
    local typ, text, spell
    if what == "target" then if pre == "" and btn == 1 then typ = "target" else typ, text = "macro", proxy(b, "target") end
    elseif what == "menu" then typ, text = "macro", proxy(b, "togglemenu")
    elseif what == "focus" then typ = "focus" elseif what == "assist" then typ = "assist"
    elseif what == "follow" then typ, text = "macro", "/target [@mouseover]\n/follow\n/targetlasttarget"
    elseif what == "pet" then typ, text = "macro", "/petassist [@mouseovertarget,harm]"
    elseif what == "taunt" or what == "kick" then local s = first((what == "taunt" and TAUNT or KICK)[class]); if s then typ, text = "macro", "/cast [@mouseovertarget,harm,nodead] " .. s end
    elseif what == "spell" then local s = A.db.spells[i]; if s and s ~= "" then typ, spell = "spell", s end end
    b:SetAttribute(pre .. "type" .. btn, typ); b:SetAttribute(pre .. "macrotext" .. btn, text); b:SetAttribute(pre .. "spell" .. btn, spell)
  end
end
