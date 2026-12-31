-- Second Nature: one key. The game takes the first line of a macro that can go, so your order is the order of the lines.
-- Everything here belongs to protected buttons: it is written between fights and only used in them.
local _, A = ...
local U, R = A.UI, A.R
local K = {}
A.K = K
local key, top, at
-- your order, then what you do anyway. The game reads 255 letters at most.
function K.Macro()
  local lines, long, names = {}, 0, {}
  local function add(id, room)
    local n = R.Mine(id) and R.Name(id); if not n or names[n] then return end
    local s = "/cast " .. n; if long + #s + 1 > 255 - (room or 0) then return end
    names[n] = true; lines[#lines + 1] = s; long = long + #s + 1
  end
  local fill = R.Filler(); local keep = fill and R.Mine(fill) and #("/cast " .. (R.Name(fill) or "")) + 1 or 0
  for _, e in ipairs((R.List())) do if e.key then add(e.id, keep) end end
  if fill then add(fill) end
  return table.concat(lines, "\n"), #lines
end
local function build()
  if key then return end
  key = CreateFrame("Button", "SecondNatureKey", UIParent, "SecureActionButtonTemplate")
  key:SetSize(1, 1); key:SetPoint("BOTTOMLEFT"); key:EnableMouse(false); key:RegisterForClicks("AnyDown", "AnyUp")          -- (down or up: as you set it in the game)
  key:SetAttribute("type", "macro")
  top = CreateFrame("Button", "SecondNaturePress", UIParent, "SecureActionButtonTemplate")
  top:SetFrameStrata("MEDIUM"); top:RegisterForClicks("AnyUp"); top:SetAttribute("useOnKeyDown", false); top:SetAttribute("type", "macro"); top:Hide()
end
-- where the big button stands (told by the piece when it is placed or moved)
function K.At(x, y) at = { x, y }; K.Write() end
function K.Write()
  if not A.ready then return end
  A:Safe("press", function()
    build()
    local d, text, n = A.db, K.Macro()
    local live = A:Live() and n > 0 and not A.Yields(true)
    key:SetAttribute("macrotext", text); top:SetAttribute("macrotext", text)
    ClearOverrideBindings(key)
    if live and d.key ~= "" then SetOverrideBindingClick(key, true, d.key, "SecondNatureKey") end
    local click = live and d.show.mid and d.mid.click and at and not A.arranging
    if click then
      top:SetSize(d.mid.size, d.mid.size); top:ClearAllPoints(); top:SetPoint("CENTER", UIParent, "CENTER", at[1], at[2])
      RegisterStateDriver(top, "visibility", "[combat]show;hide")          -- (it holds its place for the whole fight, so it is not there outside of one)
    else UnregisterStateDriver(top, "visibility"); top:Hide() end
    K.live, K.text, K.click = live, text, click and true or false
  end)
end
K.view = function() return key, top end
