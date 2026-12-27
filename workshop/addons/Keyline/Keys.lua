-- Keys. Ours lie on top of the game's while Keyline is on, and the game's come back by themselves when it is off.
local _, A = ...
local U, K, B = A.UI, A.K, A.B
local owner, undo
local GAMEKEY = { [1] = "ACTIONBUTTON", [2] = "MULTIACTIONBAR1BUTTON", [3] = "MULTIACTIONBAR2BUTTON", [4] = "MULTIACTIONBAR3BUTTON", [5] = "MULTIACTIONBAR4BUTTON", [6] = "MULTIACTIONBAR5BUTTON", [7] = "MULTIACTIONBAR6BUTTON", [8] = "MULTIACTIONBAR7BUTTON", [11] = "SHAPESHIFTBUTTON", [12] = "BONUSACTIONBUTTON" }
local function store() local c = A.sv.global; if A.db.keysFor == "me" then c.mine = c.mine or {}; c.mine[A.char] = c.mine[A.char] or A.Copy(c.keys or {}); return c.mine[A.char] end c.keys = c.keys or {}; return c.keys end
K.Store = store
local function id(b) return b.set .. ":" .. b.pos end
-- the first time: what the game's own buttons listen to
function K.Import()
  local s = store()
  if next(s) then return end
  for set, cmd in pairs(GAMEKEY) do for n = 1, set > 10 and 10 or 12 do local key = GetBindingKey(cmd .. n); if key then s[key] = set .. ":" .. n end end end
  s._in = "1:0"
end
local function find(which) local set, n = which:match("^(%d+):(%d+)$"); local f = set and B.Set(tonumber(set)); return f and f.b[tonumber(n)] end
function K.Apply(live)
  if not owner then owner = CreateFrame("Frame", nil, UIParent) end
  ClearOverrideBindings(owner)
  for i = 1, 12 do for n, b in ipairs(B.Set(i).b) do b.set, b.pos = i, n; b.keyNow = nil end end
  if live then
    local keys = {}
    for key in pairs(store()) do if key ~= "_in" then keys[#keys + 1] = key end end
    table.sort(keys, function(a, b) if #a ~= #b then return #a < #b end return a < b end)
    for _, key in ipairs(keys) do
      local b = find(store()[key])
      if b and A.db.bars[b.set].on then SetOverrideBindingClick(owner, false, key, b:GetName(), "KEY"); b.keyNow = b.keyNow or key end
    end
  end
  for i = 1, 12 do for _, b in ipairs(B.Set(i).b) do K.ShowKey(b, b.keyNow) end end
end
-- gives a key to a button. Says where it came from; can be undone.
function K.Give(b, key)
  local s = store()
  local was = s[key]
  if was == id(b) then return end
  undo = A.Copy(s)
  s[key] = id(b)
  local from = was and find(was)
  local game = not was and GetBindingAction(key)
  K.Say((K.KeyName(key)) .. " is now " .. B.Label(b) .. "." .. (from and " It was " .. B.Label(from) .. "." or game and game ~= "" and " The game used it for: " .. (rawget(_G, "BINDING_NAME_" .. game) or game) .. "." or ""))
  K.Apply(true)
end
function K.Take(b) local s = store(); undo = A.Copy(s); for k, v in pairs(s) do if v == id(b) then s[k] = nil end end K.Say(B.Label(b) .. " has no key now."); K.Apply(true) end
function K.Undo() if undo then local s = store(); wipe(s); for k, v in pairs(undo) do s[k] = v end undo = nil; K.Say("Put back."); K.Apply(true) end end
function B.Label(b) return (b.set == 11 and "Stance " or b.set == 12 and "Pet " or "Bar " .. b.set .. ", button ") .. b.pos end

local pad
function K.Say(t) if pad and pad:IsShown() then pad.said:SetText(t) else A:Print(t) end end
local MOD = { LSHIFT = 1, RSHIFT = 1, LCTRL = 1, RCTRL = 1, LALT = 1, RALT = 1, LMETA = 1, RMETA = 1 }
local function full(key) return (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. key end
local function pressed(key)
  if MOD[key] then return end
  if key == "ESCAPE" then if K.at then K.Take(K.at) else K.Binding(false) end return end
  if not K.at then K.Say("Point at a button first."); return end
  K.Give(K.at, full(key))
end
K.Pressed = pressed
-- everything but the bars fades away, then point and press. From move mode it goes back there afterwards.
local shade, back
function K.Quick()
  local hub = A.hub; back = nil
  if A.arranging then if hub.endArrange then hub.endArrange(); back = hub.startArrange else A:Arrange(false); back = function() A:Arrange(true) end end end
  K.Binding(true)
end
local function dark(on)
  if on and not shade then
    shade = CreateFrame("Frame", nil, UIParent); shade:SetAllPoints(); shade:SetFrameStrata("FULLSCREEN"); shade:SetFrameLevel(1); shade:EnableMouse(true); shade.t = U.Flat(shade, "foot", 1); shade.t:SetAllPoints(); shade:Hide(); shade.a = 0
  end
  if not shade then return end
  for i = 1, 12 do local f = B.Set(i); f:SetFrameStrata(on and "FULLSCREEN" or "LOW"); if on then f:SetFrameLevel(20) end end
  local to = on and 0.9 or 0; if on then shade:Show() end
  shade:SetScript("OnUpdate", function(_, dt) shade.a = to > shade.a and math.min(to, shade.a + dt * 4) or math.max(to, shade.a - dt * 6); shade:SetAlpha(shade.a); if shade.a == to then shade:SetScript("OnUpdate", nil); if to == 0 then shade:Hide() end end end)
end
function K.Binding(on)
  if on and InCombatLockdown() then A:Print("not during a fight.") return end
  if on and not A:Live() then A:Print("switch it on first.") return end
  if not pad and not on then return end
  if not pad then
    pad = U.Panel(UIParent, "bg", "accent"); pad:SetSize(620, 72); pad:SetPoint("TOP", 0, -90); pad:SetFrameLevel(200); pad:SetFrameStrata("TOOLTIP"); pad:EnableMouse(true)
    local t = U.Text(pad, 14, "accent", true); t:SetPoint("TOPLEFT", 14, -12); t:SetText("Point at a button and press the key you want. Escape takes its key off.")
    pad.said = U.Text(pad, 13, "text"); pad.said:SetPoint("BOTTOMLEFT", 14, 12); pad.said:SetPoint("RIGHT", -190, 0); pad.said:SetWordWrap(false)
    local done = U.Button(pad, "Done", 76, function() K.Binding(false) end); done:SetPoint("BOTTOMRIGHT", -10, 9)
    local u = U.Button(pad, "Undo", 76, K.Undo); u:SetPoint("RIGHT", done, "LEFT", -6, 0)
    pad:SetScript("OnKeyDown", function(_, key) pressed(key) end)
    pad.cover = {}
    for i = 1, 12 do for _, b in ipairs(B.Set(i).b) do
      -- a plain cover on each button, so a click binds a mouse button and never casts
      local c = CreateFrame("Button", nil, pad); c.b = b; c:SetAllPoints(b); c:SetFrameStrata("FULLSCREEN_DIALOG"); c:RegisterForClicks("AnyUp"); c:EnableMouseWheel(true)
      c.t = U.Flat(c, "accent", 0.35); c.t:SetAllPoints(); c.t:Hide()
      c:SetScript("OnEnter", function() K.at = b; c.t:Show(); K.Say(B.Label(b) .. ": " .. (b.key and K.KeyName(b.key) or "no key")) end)
      c:SetScript("OnLeave", function() if K.at == b then K.at = nil end c.t:Hide() end)
      c:SetScript("OnClick", function(_, m) local n = m:match("^Button(%d+)$") or m == "MiddleButton" and "3"; if n then pressed("BUTTON" .. n) else K.Say("The left and right mouse button stay free.") end end)
      c:SetScript("OnMouseWheel", function(_, d) pressed(d > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN") end)
      pad.cover[#pad.cover + 1] = c
    end end
  end
  local was = K.binding; K.binding = on or nil; K.at = nil
  if not InCombatLockdown() and (was or on) then dark(on); if B.built and A:Live() then B.Apply(true) end elseif shade then shade:Hide(); A:Safe("strata", function() if not K.binding then dark(false) end end) end
  if on then K.show = true end
  if not InCombatLockdown() then pad:EnableKeyboard(on and true or false) end
  if on then pad.said:SetText("") for _, c in ipairs(pad.cover) do c:SetShown(c.b:IsVisible()) end end
  pad:SetShown(on and true or false)
  if not on then K.show = nil; local go = back; back = nil; if was and go and not InCombatLockdown() then C_Timer.After(0.05, function() if not InCombatLockdown() then go() end end) end end
  for _, b in ipairs(K.all) do if b.slot then K.Paint(b) end end
end
