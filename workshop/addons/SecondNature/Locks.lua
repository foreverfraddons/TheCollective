-- Second Nature: lockboxes in your bags, easiest first. One tap picks one; the button then stands ready for the next.
local _, A = ...
local U, R = A.UI, A.R
local P = A.Plain
local L = { list = {}, skill = nil }
A.L = L
local PICK, LINE = 1804, 633
local need = {}          -- (what a kind of box asks for never changes)
local NEVER = { [0] = true, [2] = true, [4] = true, [6] = true, [7] = true, [9] = true, [11] = true }          -- (food, weapons, armour, ammo, materials, recipes, quivers: never locked, so their tooltips are left alone)
local box, btn, soon
local function plain(s) return (s:gsub("([%(%)%.%+%-%*%?%[%]%^%$%%])", "%%%1")) end
function L.Can() return R.Class() == "ROGUE" and P(C_SpellBook.IsSpellKnown(PICK)) == true end
-- your Lockpicking, as the game's list of skills says it
local function skill()
  local S = rawget(_G, "C_SkillInfo"); local ok, i = pcall(function() return S.GetSkillLineInfoByID(LINE) end); i = ok and type(i) == "table" and i or {}
  local rank = P(i.rank); return type(rank) == "number" and rank > 0 and rank + (P(i.tempPoints, 0) or 0) + (P(i.modifier, 0) or 0) or nil, P(i.name) or "Lockpicking"
end
-- is it still locked, and how much skill does it ask? Both stand in the tooltip
local function read(bag, slot, word)
  local ok, t = pcall(C_TooltipInfo.GetBagItem, bag, slot)
  local locked, n, red
  for i, l in ipairs(ok and type(t) == "table" and t.lines or {}) do
    local s = P(l.leftText)
    if type(s) == "string" and i > 1 then
      if s == LOCKED then locked = true end
      if s:find(word, 1, true) then
        n = tonumber(s:match("%((%d+)%)") or s:match("(%d+)")) or n
        local c = type(l.leftColor) == "table" and l.leftColor; local r, g = c and P(c.r), c and P(c.g); if r and g then red = r > 0.9 and g < 0.2 end          -- (red: the game says you can't)
      end
    end
  end
  return locked, n, red
end
function L.Scan()
  local mine, word = skill()
  local o = {}
  L.skill = mine
  for bag = 0, 4 do for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
    local i = C_Container.GetContainerItemInfo(bag, slot)
    local kind = i and P(i.itemID) and select(6, C_Item.GetItemInfoInstant(P(i.itemID)))
    if i and not NEVER[kind] then
      local locked, n, red = read(bag, slot, word)
      if locked then
        local id = P(i.itemID); n = n or need[id]; need[id] = n
        o[#o + 1] = { bag = bag, slot = slot, id = id, need = n, busy = P(i.isLocked) == true, count = P(i.stackCount, 1), name = P(i.itemName) or C_Item.GetItemNameByID(id) or "Lockbox", pic = P(i.iconFileID) or C_Item.GetItemIconByID(id), hard = red or n and mine and n > mine or false }
      end
    end
  end end
  table.sort(o, function(a, b) if a.hard ~= b.hard then return not a.hard end local x, y = a.need or 0, b.need or 0; if x ~= y then return x < y end if a.bag ~= b.bag then return a.bag < b.bag end return a.slot < b.slot end)
  L.list = o
  return o
end
-- how the button looks: the same here and in the editor
local function face(b)
  b.glow = b:CreateTexture(nil, "BACKGROUND"); b.glow:SetTexture(U.M .. "glow"); b.glow:SetBlendMode("ADD"); U.Wear(b.glow, "gold", 0.7, "tint")
  b.pic = U.Icon(b, 44); b.pic:SetPoint("CENTER"); b.edge = U.Edge(b, "gold", 1)
  b.n = U.WorldText(b, 13, "text", true); b.n:SetPoint("BOTTOMRIGHT", -2, 2)
  b.name = U.WorldText(b, 13, "text", true); b.name:SetWordWrap(false); b.why = U.WorldText(b, 11, "soft"); b.why:SetWordWrap(false)
  A:Part(b, "pic", "Icon", b.pic, { noSize = true, noMove = true }); A:Part(b, "glow", "Glow", b.glow, { noMove = true }); A:Part(b, "n", "How many", b.n, { text = true }); A:Part(b, "name", "Name", b.name, { text = true }); A:Part(b, "why", "How many are left", b.why, { text = true })
end
function L.Dress(b)
  local d = A.db.lock; local s = d.size
  b:SetSize(s, s); b.pic:SetSize(s, s); b.glow:ClearAllPoints(); b.glow:SetPoint("TOPLEFT", -s * 0.41, s * 0.41); b.glow:SetPoint("BOTTOMRIGHT", s * 0.41, -s * 0.41)
  b.n:SetFont(U.BOLD, math.max(9, s * 0.32), "OUTLINE"); b.name:SetFont(U.BOLD, d.font, "OUTLINE"); b.why:SetFont(U.FONT, math.max(8, d.font - 2), "OUTLINE")
  b.name:SetPoint("BOTTOMLEFT", b, "RIGHT", 8, 1); b.why:SetPoint("TOPLEFT", b, "RIGHT", 8, -2); b.name:SetWidth(d.font * 13); b.why:SetWidth(d.font * 13); b.name:SetJustifyH("LEFT"); b.why:SetJustifyH("LEFT")
  b.name:SetShown(d.words); b.why:SetShown(d.words)
  A:Fit(b, "lock")
end
function L.Make(h) local f = CreateFrame("Frame", nil, h); f:SetPoint("CENTER"); face(f); return f end
function L.Fill(b, x, left, hard)
  if not x then return end
  b.pic:SetTexture(x.pic); b.pic:SetDesaturated(x.hard); b.n:SetText(left > 1 and left or ""); b.name:SetText(x.name)
  b.why:SetText(x.hard and (x.need and "Needs " .. x.need or "Needs more skill") or (left == 1 and "1 to pick" or left .. " to pick") .. (hard > 0 and ", " .. hard .. " too hard" or "") .. (A.db.lock.key ~= "" and "  [" .. A.db.lock.key .. "]" or ""))
end
function L.Example(b) L.Fill(b, { pic = 132596, name = "Iron Lockbox" }, 3, 1); L.Dress(b) end
local function casting() local ok, n = pcall(UnitCastingInfo, "player"); return not ok or n ~= nil end
local function arm(x)
  btn:SetAttribute("type", x and "spell" or nil); btn:SetAttribute("spell", x and R.Name(PICK) or nil)
  btn:SetAttribute("target-bag", x and x.bag or nil); btn:SetAttribute("target-slot", x and x.slot or nil)
end
local function build()
  if box then return end
  box = CreateFrame("Frame", "SecondNatureLocks", UIParent, "SecureHandlerStateTemplate"); box:SetSize(44, 44); box:SetFrameStrata("MEDIUM"); box:EnableMouse(false)
  btn = CreateFrame("Button", "SecondNaturePick", box, "SecureActionButtonTemplate"); btn:SetPoint("CENTER"); btn:RegisterForClicks("AnyDown", "AnyUp"); btn:SetAttribute("useOnKeyDown", false); face(btn)
  -- the last look before the game casts: is that box still there and still locked, and are your hands free?
  btn:SetScript("PreClick", function()
    if InCombatLockdown() then return end
    L.Scan(); local x = L.list[1]
    arm(x and not x.hard and not x.busy and not casting() and x or nil)
  end)
  btn:SetScript("PostClick", function(_, _, down) if not down then L.Soon(0.3) end end)
  U.Hint(btn, "Lockboxes", "One tap picks one box. The next one stands ready when it is open.")
  RegisterStateDriver(box, "visibility", "[combat]hide;show")
  A:Piece("lock", box, "Lockbox button", -300, -60, { size = "lock.size", on = function() return A.db.lock.on and L.Can() end })
end
function L.Refresh()
  if not A.ready then return end
  A:Safe("locks", function()
    local d = A.db.lock
    local want = A:Live() and d.on and L.Can()
    if not want and not A.arranging then if box then ClearOverrideBindings(box); btn:Hide() end return end
    build(); L.Dress(btn); box:SetSize(d.size, d.size)
    ClearOverrideBindings(box)
    if A.arranging then arm(nil); L.Example(btn); btn:SetShown(want and true or false); return end
    L.Scan()
    local left, hard = 0, 0; for _, x in ipairs(L.list) do if x.hard then hard = hard + 1 else left = left + 1 end end
    local x = L.list[1]
    local show = x ~= nil and (left > 0 or d.hard)
    btn:SetShown(show)
    if show then L.Fill(btn, x, left, hard) end
    if left > 0 then arm(x); if d.key ~= "" then SetOverrideBindingClick(box, true, d.key, "SecondNaturePick") end else arm(nil) end          -- (the key is only ours while there is a box)
  end)
end
function L.Soon(t) if soon then return end soon = true; C_Timer.After(t or 0.2, function() soon = nil; if A:Live() then L.Refresh() end end) end
A:On("BAG_UPDATE_DELAYED", function() if L.Can() then L.Soon() end end)
A:On("SPELLS_CHANGED", function() L.Soon(0.5) end)
A:On("SKILL_LINES_CHANGED", function() if L.Can() then L.Soon(0.5) end end)
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, _, id) if P(id) == PICK then L.Soon(0.4) end end)
L.view = function() return box, btn end
