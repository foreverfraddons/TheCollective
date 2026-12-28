-- What we add to the game's windows: item levels and marks on the gear, the gear list, your character with the gear around it, a search at the vendor.
local _, A = ...
local U, B = A.UI, A.B
local P = A.Plain
local X = {}
A.X = X
X.SLOTS = { { 1, "Head", "CharacterHeadSlot", true }, { 2, "Neck", "CharacterNeckSlot" }, { 3, "Shoulders", "CharacterShoulderSlot", true }, { 15, "Back", "CharacterBackSlot", true }, { 5, "Chest", "CharacterChestSlot", true }, { 9, "Wrists", "CharacterWristSlot", true }, { 10, "Hands", "CharacterHandsSlot", true }, { 6, "Waist", "CharacterWaistSlot" }, { 7, "Legs", "CharacterLegsSlot", true }, { 8, "Feet", "CharacterFeetSlot", true }, { 11, "Ring", "CharacterFinger0Slot" }, { 12, "Ring", "CharacterFinger1Slot" }, { 13, "Trinket", "CharacterTrinket0Slot" }, { 14, "Trinket", "CharacterTrinket1Slot" }, { 16, "Main hand", "CharacterMainHandSlot", true }, { 17, "Off hand", "CharacterSecondaryHandSlot" }, { 18, "Ranged", "CharacterRangedSlot" } }
local QUAL = { [0] = "9d9d9d", "ffffff", "1eff00", "3f86ff", "a94bf2", "ff8000" }
X.QUAL = QUAL
-- everything you wear: { slot, name, link, ilvl, quality, enchanted, worn (0-1) }, and the average
function X.Gear()
  local o, sum, n = {}, 0, 0
  for _, s in ipairs(X.SLOTS) do
    local link = GetInventoryItemLink("player", s[1])
    if link then
      local name, _, q, lvl = C_Item.GetItemInfo(link)
      local d = C_Item.GetDetailedItemLevelInfo and C_Item.GetDetailedItemLevelInfo(link)
      lvl = P(d) or P(lvl) or 0
      local c, m = GetInventoryItemDurability(s[1]); c, m = P(c), P(m)
      local ench = link:match("item:%d+:(%d*)"); ench = ench and ench ~= "" and ench ~= "0" or false
      o[#o + 1] = { slot = s[1], label = s[2], frame = s[3], name = name or "?", link = link, lvl = lvl, q = q or 1, needs = s[4] and not ench, enchanted = ench, worn = c and m and m > 0 and c / m or nil, icon = GetInventoryItemTexture("player", s[1]) }
      if lvl > 0 then sum, n = sum + lvl, n + 1 end
    end
  end
  return o, n > 0 and sum / n or 0
end
-- the extra one: the weakest three pieces, the first places to look for something better
function X.Weakest(gear) local l = {}; for _, g in ipairs(gear) do if g.lvl > 0 then l[#l + 1] = g end end table.sort(l, function(a, b) return a.lvl < b.lvl end); local w = {}; for i = 1, math.min(3, #l) do if #l > 3 then w[l[i].slot] = true end end return w end
local tags = {}
function X.Marks()
  local on = B.On(B.WINDOWS[1]) and A.db.levels
  local gear, avg = X.Gear()
  local weak = A.db.weak and X.Weakest(gear) or {}
  local have = {}
  for _, g in ipairs(gear) do have[g.frame] = g end
  for _, s in ipairs(X.SLOTS) do
    local f, t, g = rawget(_G, s[3]), tags[s[3]], have[s[3]]
    if f and on and g then
      if not t then t = CreateFrame("Frame", nil, UIParent); t:SetFrameStrata("HIGH"); t:EnableMouse(false); t:SetAllPoints(f); t:SetParent(f); t.n = U.WorldText(t, 12, "text", true); t.n:SetPoint("BOTTOM", 0, 2); t.e = U.Pic(t, "diamond", 9, "bad", "OVERLAY"); t.e:SetPoint("TOPRIGHT", -1, -1); t.w = U.Pic(t, "down", 10, "gold", "OVERLAY"); t.w:SetPoint("TOPLEFT", 1, -2); t.d = U.Flat(t, "bad", 1, "OVERLAY"); t.d:SetPoint("BOTTOMLEFT", 1, 0); t.d:SetHeight(2); tags[s[3]] = t end
      t.n:SetText(g.lvl > 0 and g.lvl or ""); t.n:SetTextColor(U.Hex(QUAL[g.q] or "ffffff")); t.e:SetShown(A.db.enchant and g.needs and P(UnitLevel("player"), 1) >= 50); t.w:SetShown(weak[g.slot] == true); t.d:SetShown(g.worn ~= nil and g.worn < 0.3); t.d:SetWidth(math.max(1, (g.worn or 0) * 34)); t:Show()
    elseif t then t:Hide() end
  end
  X.avg = avg
end
-- ---------------------------------------------------------------- two ways to look at yourself, in windows of our own
local win
local function rows(f, gear, weak)
  local best = 1; for _, g in ipairs(gear) do best = math.max(best, g.lvl) end
  for i, g in ipairs(gear) do
    local r = f.rows[i]
    if not r then r = CreateFrame("Frame", nil, f); r:SetHeight(25); r.i = U.Icon(r, 21); r.i:SetPoint("LEFT", 10, 0); r.n = U.NameText(r, 12); r.n:SetPoint("LEFT", 37, 0); r.n:SetWidth(170); r.n:SetWordWrap(false); r.b = U.Bar(r, "accent", 0.5); r.b:SetPoint("LEFT", 214, 0); r.b:SetSize(80, 6); r.l = U.Text(r, 13, "text", true); r.l:SetPoint("LEFT", 302, 0); r.e = U.Text(r, 11, "soft"); r.e:SetPoint("RIGHT", -10, 0); r:EnableMouse(true); r:SetScript("OnEnter", function() if r.slot then GameTooltip:SetOwner(r, "ANCHOR_RIGHT"); GameTooltip:SetInventoryItem("player", r.slot); GameTooltip:Show() end end); r:SetScript("OnLeave", function() GameTooltip:Hide() end); f.rows[i] = r end
    r.slot = not f.example and g.slot or nil; r.i:SetTexture(g.icon); r.n:SetText(g.name); r.n:SetTextColor(U.Hex(QUAL[g.q] or "ffffff")); r.b:SetValue(g.lvl / best); r.b:Tint(weak[g.slot] and "gold" or "accent"); r.l:SetText(g.lvl); r.e:SetText(weak[g.slot] and "|cfff0c060look here first|r" or g.enchanted and "enchanted" or g.needs and "no enchant" or ""); r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -36 - (i - 1) * 26); r:SetPoint("RIGHT"); r:Show()
  end
  for i = #gear + 1, #f.rows do f.rows[i]:Hide() end
  f:SetSize(430, 46 + #gear * 26)
end
local function round(f, gear, weak)
  f:SetSize(470, 470)
  for i, g in ipairs(gear) do
    local c = f.ring[i]
    if not c then c = CreateFrame("Frame", nil, f); c:SetSize(40, 40); c.i = U.Icon(c, 38); c.i:SetPoint("CENTER"); c.e = U.Edge(c, "line", 1); c.l = U.WorldText(c, 12, "text", true); c.l:SetPoint("BOTTOM", 0, 1); c:EnableMouse(true); c:SetScript("OnEnter", function() if c.slot then GameTooltip:SetOwner(c, "ANCHOR_RIGHT"); GameTooltip:SetInventoryItem("player", c.slot); GameTooltip:Show() end end); c:SetScript("OnLeave", function() GameTooltip:Hide() end); f.ring[i] = c end
    local a = math.pi / 2 - (i - 1) / #gear * math.pi * 2
    c.slot = not f.example and g.slot or nil; c.i:SetTexture(g.icon); c.l:SetText(g.lvl); c.l:SetTextColor(U.Hex(QUAL[g.q] or "ffffff")); c.e:Key(weak[g.slot] and "gold" or "line"); c:ClearAllPoints(); c:SetPoint("CENTER", math.cos(a) * 195, math.sin(a) * 195 + 4); c:Show()
  end
  for i = #gear + 1, #f.ring do f.ring[i]:Hide() end
end
function X.NewSelf(parent, example)
  local f = U.Panel(parent, "bg", "line"); f.example = example; f.rows, f.ring = {}, {}
  f.t = U.Text(f, 14, "accent", true); f.t:SetPoint("TOPLEFT", 12, -11); f.a = U.Text(f, 13, "gold", true); f.a:SetPoint("TOPRIGHT", example and -12 or -40, -11)
  f.m = CreateFrame("PlayerModel", nil, f); f.m:SetPoint("CENTER", 0, 6); f.m:SetSize(230, 310); f.m:EnableMouse(false)
  return f
end
function X.DrawSelf(f, gear, avg, how)
  local weak = A.db.weak and X.Weakest(gear) or {}
  local list = how == "list"
  f.t:SetText(list and "Your gear" or "You"); f.a:SetText(("Item level %.1f"):format(avg)); f.m:SetShown(not list); f.bg:SetShown(list); f.edge:SetShown(list)
  for _, r in ipairs(f.rows) do r:Hide() end for _, r in ipairs(f.ring) do r:Hide() end
  if list then rows(f, gear, weak) else round(f, gear, weak); f.m:SetUnit("player") end
end
function X.Self(on)
  if on == nil then on = not (win and win:IsShown()) end
  if on and not win then
    win = X.NewSelf(UIParent); win:SetFrameStrata("HIGH"); win:EnableMouse(true); _G.FreshPaintYou = win; table.insert(UISpecialFrames, "FreshPaintYou")
    local x = U.Button(win, "", 24, function() X.Self(false) end, 22); x:SetPoint("TOPRIGHT", -8, -8); U.Pic(x, "cross", 10, "button"):SetPoint("CENTER"); A:Piece("you", win, "Your gear", 420, 40, { on = function() return win:IsShown() end })
  end
  if win then win:SetShown(on); if on then local g, a = X.Gear(); X.DrawSelf(win, g, a, A.db.sheet == "around" and "around" or "list") end end
end
function X.Redraw() if win and win:IsShown() then X.Self(true) end end
-- a button of ours beside the character window
local door
function X.Door(f)
  if not door then door = U.Button(UIParent, "Gear", 62, function() X.Self() end, 24); door:SetFrameStrata("HIGH"); door:SetClampedToScreen(true); U.Hint(door, "Your gear", "As a list, or around your character. Choose in Fresh Paint's settings.") end
  door:ClearAllPoints(); door:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 4); door:SetShown(A.db.sheet ~= "sheet" and f:IsShown())
  if not door.on then door.on = true; f:HookScript("OnHide", function() door:Hide() end) end
end
-- ---------------------------------------------------------------- the vendor: search dims what doesn't match, nothing moves
local find
function X.Vendor(f)
  if not find then
    find = U.Edit(UIParent, 170, "Search this vendor"); find:SetFrameStrata("HIGH"); find.typed = function() X.Dim() end; find.use = U.Button(find, "I can use", 76, function() find.only = not find.only; find.use:Mark(find.only); X.Dim() end, 26); find.use:SetPoint("LEFT", find, "RIGHT", 4, 0)
    f:HookScript("OnHide", function() find:Hide(); find.box:SetText(""); find.only = nil; find.use:Mark(false) end)
    if rawget(_G, "MerchantFrame_Update") then hooksecurefunc("MerchantFrame_Update", function() if find:IsShown() then X.Dim() end end) end
  end
  find:ClearAllPoints(); find:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 4); find:SetShown(A.db.vendor)
end
function X.Dim()
  local q = strtrim(find.box:GetText() or ""):lower()
  local per = rawget(_G, "MERCHANT_ITEMS_PER_PAGE") or 10
  local page = rawget(_G, "MerchantFrame") and MerchantFrame.page or 1
  local hits = 0
  for i = 1, GetMerchantNumItems() do
    local info = C_MerchantFrame.GetItemInfo(i)
    local ok = info and (q == "" or (P(info.name) or ""):lower():find(q, 1, true) ~= nil) and (not find.only or info.isUsable ~= false)
    if ok then hits = hits + 1 end
    if math.ceil(i / per) == page then local b = rawget(_G, "MerchantItem" .. ((i - 1) % per + 1)); if type(b) == "table" and b.SetAlpha then b:SetAlpha(ok and 1 or 0.25) end end
  end
  find.hits = hits
end
A.xview = function() return win, door, find, tags end
