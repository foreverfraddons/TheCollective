-- Every habit is a small thing of its own: { id, moment, name, about, events, on(), off() }. A habit that is off listens to nothing.
local _, A = ...
local U = A.UI
local H = { list = {}, by = {}, on = {} }
A.H = H
local function habit(h) H.list[#H.list + 1] = h; H.by[h.id] = h; h.ev = h.ev or {} end
H.Habit = habit
local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function(_, e, ...) for _, h in ipairs(H.list) do if H.on[h.id] and h.ev[e] then A.Try(h.ev[e], ...) end end end)
function H.Listening() local n = 0; for _, h in ipairs(H.list) do if H.on[h.id] then for _ in pairs(h.ev) do n = n + 1 end end end return n end
function H.Sync(live)
  local want = {}
  for _, h in ipairs(H.list) do
    local on = live and A.db.h[h.id] or false
    if on ~= (H.on[h.id] or false) then
      H.on[h.id] = on
      if on and h.On then A.Try(h.On) elseif not on and h.Off then A.Try(h.Off) end
    end
    if on then for e in pairs(h.ev) do want[e] = true end end
  end
  H.reg = H.reg or {}
  for e in pairs(H.reg) do if not want[e] then frame:UnregisterEvent(e); H.reg[e] = nil end end
  for e in pairs(want) do if not H.reg[e] then pcall(frame.RegisterEvent, frame, e); H.reg[e] = true end end
end
local owed = 0          -- (what repairing takes: the game only takes it off a moment later)
local function spare() return math.max(0, GetMoney() - owed - A.db.keep * 10000) end
A:On("PLAYER_MONEY", function() owed = 0 end) A:On("MERCHANT_CLOSED", function() owed = 0 end)

-- ---------------------------------------------------------------- at a vendor
habit({ id = "repair", moment = "At a vendor", name = "Repair my gear", about = "Repairs everything when you open a vendor who can.", ev = { MERCHANT_SHOW = function()
  if not CanMerchantRepair() then return end
  local cost, can = GetRepairAllCost()
  cost = A.Plain(cost, 0)
  if not can or cost <= 0 then return end
  if A.db.guildBank and CanGuildBankRepair and CanGuildBankRepair() and (not GetGuildBankWithdrawMoney or A.Plain(GetGuildBankWithdrawMoney(), 0) == -1 or A.Plain(GetGuildBankWithdrawMoney(), 0) >= cost) then
    RepairAllItems(true); A:Print("repaired for " .. U.Money(cost) .. ", asked the guild bank to pay.")
  elseif cost <= spare() then RepairAllItems(false); owed = owed + cost; A:Print("repaired for " .. U.Money(cost) .. ".")
  else A:Print("not repaired: it costs " .. U.Money(cost) .. " and you want to keep " .. A.db.keep .. " gold.") end
end } })
-- the extra one: keeps you stocked
habit({ id = "restock", moment = "At a vendor", name = "Restock what I use up", about = "Buys what is on your list, up to the number you want to carry.", ev = { MERCHANT_SHOW = function()
  local left, got = spare(), {}
  for i = 1, GetMerchantNumItems() do
    local id = GetMerchantItemID(i)
    local want = id and A.db.stock[id]
    if want then
      local need = want - C_Item.GetItemCount(id)
      local info = C_MerchantFrame.GetItemInfo(i)
      if need > 0 and info and A.Plain(info.price) and not info.hasExtendedCost then
        local pack = math.max(info.stackCount or 1, 1)
        local packs = math.ceil(need / pack)
        if info.numAvailable and info.numAvailable >= 0 then packs = math.min(packs, info.numAvailable) end
        if info.price > 0 then packs = math.min(packs, math.floor(left / info.price)) end
        local most = math.max(GetMerchantItemMaxStack and GetMerchantItemMaxStack(i) or 1, 1)
        local n = packs * pack
        if n > 0 then
          left = left - packs * info.price
          got[#got + 1] = n .. " " .. (info.name or "?")
          if pack > 1 then for _ = 1, math.min(packs, 20) do BuyMerchantItem(i) end          -- (sold in packs: one pack a time)
          else local guard = 0; while n > 0 and guard < 20 do local k = math.min(n, most); BuyMerchantItem(i, k); n = n - k; guard = guard + 1 end end
        end
      end
    end
  end
  if #got > 0 then A:Print("restocked: " .. table.concat(got, ", ") .. ".") end
end } })

-- ---------------------------------------------------------------- looting
habit({ id = "fast", moment = "Looting", name = "Loot faster", about = "Takes everything at once when auto loot is on.", ev = { LOOT_READY = function()
  if GetTime() - (H.last or 0) < 0.2 then return end
  if C_CVar.GetCVarBool("autoLootDefault") == IsModifiedClick("AUTOLOOTTOGGLE") then return end      -- (off, or B.O.A.B. is choosing the loot itself)
  H.last = GetTime()
  for i = GetNumLootItems(), 1, -1 do LootSlot(i) end
end } })
-- the feed: what came in, and what it made per hour
local feed, lines, made, since, clock = nil, {}, 0, 0, nil
local function feedDraw()
  if not feed then return end
  local d, now = A.db, GetTime()
  local look, y, any = d.feedLook, 0, false
  for i = 1, 8 do
    local l, x = lines[i], feed.rows[i]
    local on = l ~= nil and i <= d.feedRows and (now - l.t < d.feedStay or A.arranging)
    x:SetShown(on)
    if on then
      any = true
      x:ClearAllPoints(); x:SetPoint("BOTTOMLEFT", 6, y + (d.feedFoot and 22 or 4)); x:SetSize(228, 22)
      x.bg:SetShown(look == "tags"); x.icon:SetShown(l.icon ~= nil and look ~= "plain"); if l.icon then x.icon:SetTexture(l.icon) end
      x.text:ClearAllPoints(); x.text:SetPoint("LEFT", l.icon and look ~= "plain" and 24 or 4, 0); x.text:SetPoint("RIGHT", -4, 0)
      x.text:SetText(l.text .. (l.n > 1 and "  |cffa6a6a6x" .. l.n .. "|r" or "")); x.text:SetTextColor(U.Hex(l.col or U.c.text))
      A:Fit(x, "line")
      x:SetAlpha(A.arranging and 1 or A.Clamp((d.feedStay - (now - l.t)) / 1.5, 0, 1))
      y = y + (look == "tags" and 25 or 21)
    end
  end
  feed.bg:SetShown(look == "receipt" and any); feed.edge:SetShown(look == "receipt" and any)
  feed:SetHeight(math.max(y + (d.feedFoot and 26 or 8), 30))
  feed.foot:SetShown(d.feedFoot and any)
  if d.feedFoot and any then
    local h = (now - since) / 3600
    feed.foot:SetText(h > 0.02 and U.Money(math.max(0, math.floor(made / h))) .. " |cffa6a6a6an hour|r" or U.Money(math.max(0, made)))
  end
  if not any and clock then clock = A:Stop(clock) end
end
H.FeedDraw = feedDraw
function H.Row(parent, font)
  local x = CreateFrame("Frame", nil, parent); x:SetSize(228, 22)
  x.bg = U.Round(x, "bg", 0.85); x.bg:SetAllPoints()
  x.icon = U.Icon(x, 18); x.icon:SetPoint("LEFT", 3, 0)
  x.text = U.NameText(x, font or 13); x.text:SetFont(STANDARD_TEXT_FONT, font or 13, "OUTLINE"); x.text:SetWordWrap(false)
  A:Part(x, "icon", "Icon", x.icon); A:Part(x, "text", "Words", x.text, { text = true })
  return x
end
local function add(text, icon, col, key, n)
  clock = clock or A:Every(0.25, feedDraw)
  for i = #lines, 1, -1 do if GetTime() - lines[i].t >= A.db.feedStay then table.remove(lines, i) end end
  for i, l in ipairs(lines) do if l.key == key then l.n = l.n + n; l.t = GetTime(); if l.sum then l.sum = l.sum + n end table.remove(lines, i); table.insert(lines, 1, l); feedDraw(); return l end end
  local l = { text = text, icon = icon, col = col, key = key, n = n, t = GetTime() }
  table.insert(lines, 1, l); lines[9] = nil
  clock = clock or A:Every(0.25, feedDraw)
  feedDraw()
  return l
end
H.Add = add
local QUALITY = { [0] = "9d9d9d", "ffffff", "1eff00", "3f86ff", "a94bf2", "ff8000" }
local pats
local function lootLine(msg)
  msg = A.Plain(msg)
  if not msg then return end
  if not pats then
    pats = {}
    for _, k in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_SELF", "LOOT_ITEM_PUSHED_SELF" }) do
      local s = rawget(_G, k)
      if s then pats[#pats + 1] = "^" .. s:gsub("%%%d?%$?s", "\1"):gsub("%%%d?%$?d", "\2"):gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"):gsub("\1", "(.-)"):gsub("\2", "(%%d+)") .. "$" end
    end
  end
  for _, p in ipairs(pats) do
    local link, n = msg:match(p)
    local id = link and tonumber(link:match("item:(%d+)"))
    if id then add(link:match("%[(.-)%]") or C_Item.GetItemNameByID(id) or "?", C_Item.GetItemIconByID(id), QUALITY[C_Item.GetItemQualityByID(id) or 1], "i" .. id, tonumber(n) or 1); return end
  end
end
habit({ id = "feed", moment = "Looting", name = "Show what came in", about = "A small list of items, money, reputation and skill-ups, with what you make an hour.",
  On = function()
    H.money = GetMoney(); made, since = 0, GetTime()
    if not feed then
      feed = U.Panel(UIParent, "bg", "line", 0.88); feed:SetSize(240, 120); feed:SetFrameStrata("LOW"); feed:EnableMouse(false)
      feed.rows = {}
      for i = 1, 8 do feed.rows[i] = H.Row(feed) end
      feed.foot = U.WorldText(feed, 12, "gold"); feed.foot:SetPoint("BOTTOMRIGHT", -8, 6)
      A:Piece("feed", feed, "Loot feed", 700, -250, { on = function() return A.db.h.feed end })
    end
    feed:Show(); feedDraw()
  end,
  Off = function() clock = A:Stop(clock); wipe(lines); if feed then feed:Hide() end end,
  ev = { CHAT_MSG_LOOT = function(m) lootLine(m) end,
    PLAYER_MONEY = function()
      local now = GetMoney(); local d = now - (H.money or now); H.money = now
      if d == 0 then return end
      made = made + d
      if d > 0 then local l = add("", 133784, "f0c060", "money", 0); l.gold = (l.gold or 0) + d; l.n = 1; l.text = U.Money(l.gold); feedDraw() end
    end,
    CHAT_MSG_COMBAT_FACTION_CHANGE = function(m) m = A.Plain(m); if m then add(m, nil, "8fb7ff", "r" .. m, 1) end end,
    CHAT_MSG_SKILL = function(m) m = A.Plain(m); if m then add(m, nil, "9fe08f", "s" .. m, 1) end end } })

-- ---------------------------------------------------------------- quests
local coin
habit({ id = "coin", moment = "Quests", name = "Mark the reward worth most", about = "A coin on the reward a vendor pays the most for. It never picks for you.",
  Off = function() if coin then coin:Hide() end end,
  ev = { QUEST_FINISHED = function() if coin then coin:Hide() end end, QUEST_COMPLETE = function()
    if coin then coin:Hide() end
    local best, at = 0, nil
    for i = 1, GetNumQuestChoices() do
      local link = GetQuestItemLink("choice", i)
      local _, _, n = GetQuestItemInfo("choice", i)
      local price = link and select(11, C_Item.GetItemInfo(link)) or 0
      if price * (n or 1) > best then best, at = price * (n or 1), i end
    end
    local f = rawget(_G, "QuestInfoRewardsFrame")
    local b = at and f and f.RewardButtons and f.RewardButtons[at]
    if not b or GetNumQuestChoices() < 2 then return end
    if not coin then coin = CreateFrame("Frame", nil, UIParent); coin:SetSize(20, 20); local t = U.Pic(coin, "dot", 20, "gold"); t:SetPoint("CENTER"); local g = U.Text(coin, 13, "bg", true); g:SetPoint("CENTER"); g:SetText("g") end
    coin:SetFrameStrata("DIALOG"); coin:ClearAllPoints(); coin:SetPoint("CENTER", b, "TOPLEFT", 8, -6); coin:Show()
  end } })

-- ---------------------------------------------------------------- fishing: one key, one press for each step
local FISH = { 7620, 7731, 7732, 18248 }
local poles, line = {}, nil
local rod
local function fishing() for i = #FISH, 1, -1 do if C_SpellBook.IsSpellKnown(FISH[i]) then return C_Spell.GetSpellName(FISH[i]) end end end
local function hasPole() local id = GetInventoryItemID("player", 16); if not id then return false end local _, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id); return class == 2 and sub == 20 end
local function findPole()
  for b = 0, 4 do for s = 1, C_Container.GetContainerNumSlots(b) do
    local id = C_Container.GetContainerItemID(b, s)
    if id then local _, _, _, _, _, class, sub = C_Item.GetItemInfoInstant(id); if class == 2 and sub == 20 then return id end end
  end end
end
-- the same thing as a button on your screen: rod, cast. Reeling in is only possible with the key or on the bobber itself
local spot
local function screen(kind, what, pic)
  if not A.db.fishBtn or not H.on.fish then if spot then spot:Hide() end return end
  if not spot then
    spot = CreateFrame("Button", "GoodHabitsFish", UIParent, "SecureActionButtonTemplate"); spot:RegisterForClicks("AnyDown", "AnyUp"); spot:SetSize(46, 46); spot:SetFrameStrata("MEDIUM")
    spot.pic = U.Icon(spot, 46); spot.pic:SetPoint("CENTER"); spot.edge = U.Edge(spot, "accent", 1); spot.t = U.WorldText(spot, 11, "text", true); spot.t:SetPoint("TOP", spot, "BOTTOM", 0, -4); spot.k = U.WorldText(spot, 11, "gold", true); spot.k:SetPoint("TOPRIGHT", -3, -3)
    U.Hint(spot, "Fishing", "Click: rod on. Click: cast. Reel in with your fishing key, or right-click the bobber.")
    A:Piece("fishing", spot, "Fishing button", 300, -140, { on = function() return A.db.fishBtn and A.db.h.fish end })
  end
  spot:SetAttribute("type", kind); if kind then spot:SetAttribute(kind, what) end
  spot.pic:SetTexture(pic or 136245); spot.pic:SetDesaturated(kind == nil); spot.t:SetText(line and (A.db.fishKey ~= "" and "Reel in: " .. A.db.fishKey or "Click the bobber") or kind == "item" and "Rod on" or "Cast"); spot.k:SetText(A.db.fishKey)
  spot:Show()
end
local function setKey()
  if InCombatLockdown() then return end
  if not H.on.fish then if spot then spot:Hide() end return end
  ClearOverrideBindings(rod)
  local cast, pole = fishing(), not hasPole() and findPole()
  if line or not cast then screen(nil) elseif pole then screen("item", "item:" .. pole, C_Item.GetItemIconByID(pole)) else screen("spell", cast) end
  local key = A.db.fishKey
  if key == "" then return end
  if line then SetOverrideBinding(rod, true, key, "INTERACTTARGET"); return end
  local name = fishing()
  if not name then return end
  if hasPole() or not findPole() then rod:SetAttribute("type", "spell"); rod:SetAttribute("spell", name)
  else rod:SetAttribute("type", "item"); rod:SetAttribute("item", "item:" .. findPole()) end
  SetOverrideBindingClick(rod, true, key, "GoodHabitsRod")
end
local function soft(on)                     -- (the game's own "interact with what you look at", only while the line is out)
  local k = "SoftTargetInteract"
  local g = A.sv.global          -- (kept in the saved settings: a /reload with the line out must not lose it)
  if on and not g.soft then g.soft = C_CVar.GetCVar(k) or "0"; C_CVar.SetCVar(k, 3)
  elseif not on and g.soft then if C_CVar.GetCVar(k) == "3" then C_CVar.SetCVar(k, g.soft) end g.soft = nil end
end
local function isFishing(id) id = A.Plain(id); for _, f in ipairs(FISH) do if id == f then return true end end return false end
habit({ id = "fish", moment = "Fishing", name = "One key for fishing", about = "Press: rod on. Press: cast. Press: reel in. In a fight the key does its normal job.",
  On = function()
    if not rod then rod = CreateFrame("Button", "GoodHabitsRod", UIParent, "SecureActionButtonTemplate"); rod:RegisterForClicks("AnyDown", "AnyUp"); rod:SetSize(1, 1) end
    soft(false); A:Safe("fish", setKey)
  end,
  Off = function() line = nil; soft(false); if rod then A:Safe("fish", function() ClearOverrideBindings(rod); if spot then spot:Hide() end end) end end,
  ev = { UNIT_SPELLCAST_CHANNEL_START = function(u, _, id) if A.Plain(u) == "player" and isFishing(id) then line = true; if not InCombatLockdown() then soft(true) end A:Safe("fish", setKey) end end,
    UNIT_SPELLCAST_CHANNEL_STOP = function(u) if A.Plain(u) == "player" and line then line = nil; A:Safe("fish", function() soft(false); setKey() end) end end,
    PLAYER_EQUIPMENT_CHANGED = function() A:Safe("fish", setKey) end, PLAYER_REGEN_ENABLED = function() setKey() end,
    PLAYER_REGEN_DISABLED = function() ClearOverrideBindings(rod); soft(false); if spot then spot:Hide() end end } })      -- (the last moment before the fight locks the keys)
H.SetKey = setKey

-- ---------------------------------------------------------------- in a fight
local cross
habit({ id = "cross", moment = "In a fight", name = "Crosshair", about = "A small mark in the middle of the screen, on your character.",
  On = function()
    if not cross then cross = CreateFrame("Frame", nil, UIParent); cross:SetPoint("CENTER"); cross:SetFrameStrata("BACKGROUND"); cross.h = U.Flat(cross, "accent"); cross.v = U.Flat(cross, "accent"); cross.h:SetPoint("CENTER"); cross.v:SetPoint("CENTER") end
    H.Cross()
  end,
  Off = function() if cross then cross:Hide() end end,
  ev = { PLAYER_REGEN_DISABLED = function() cross:Show() end, PLAYER_REGEN_ENABLED = function() H.Cross() end } })
function H.Cross()
  if not (cross and H.on.cross) then return end
  local d = A.db
  cross:SetSize(d.crossSize, d.crossSize); cross.h:SetSize(d.crossSize, d.crossThick); cross.v:SetSize(d.crossThick, d.crossSize)
  U.Wear(cross.h, d.crossColour, 0.8); U.Wear(cross.v, d.crossColour, 0.8)
  cross:SetShown(not d.crossFight or InCombatLockdown())
end
local WORD = { DODGE = "Dodge", PARRY = "Parry", BLOCK = "Block", MISS = "Miss", RESIST = "Resist", ABSORB = "Absorb", IMMUNE = "Immune", DEFLECT = "Deflect", REFLECT = "Reflect", EVADE = "Evade" }
local floats, nextFloat, place = {}, 1, nil
local function float(text, col, up)
  local f = floats[nextFloat]
  if not f then
    f = CreateFrame("Frame", nil, place); f:SetSize(10, 10); f.t = U.WorldText(f, 18, "text", true); f.t:SetPoint("CENTER")
    local g = f:CreateAnimationGroup(); local a = g:CreateAnimation("Translation"); a:SetDuration(1.3); f.move = a; local b = g:CreateAnimation("Alpha"); b:SetFromAlpha(1); b:SetToAlpha(0); b:SetDuration(0.5); b:SetStartDelay(0.8)
    g:SetScript("OnFinished", function() f:Hide() end); f.g = g
    floats[nextFloat] = f
  end
  local n = nextFloat
  nextFloat = n % 12 + 1
  f.g:Stop(); f:ClearAllPoints(); f:SetPoint("CENTER", place, up and "LEFT" or "RIGHT", (n % 3 - 1) * 14, 0); f.move:SetOffset(0, up and 90 or -90)
  f.t:SetFont(U.BOLD, A.db.textSize, "OUTLINE"); f.t:SetText(text); f.t:SetTextColor(U.Hex(col)); f:Show(); f.g:Play()
end
H.Float = float
habit({ id = "text", moment = "In a fight", name = "My own combat text", about = "What hits you and what heals you, beside your character.",
  On = function() if not place then place = CreateFrame("Frame", nil, UIParent); place:SetSize(260, 40); place:SetFrameStrata("LOW"); A:Piece("text", place, "Combat text", 0, 60, { on = function() return A.db.h.text end }) end place:Show() end,
  Off = function() if place then place:Hide() end end,
  ev = { UNIT_COMBAT = function(unit, kind, flag, amount)
    if A.Plain(unit) ~= "player" then return end
    kind, flag = A.Plain(kind, "WOUND"), A.Plain(flag, "")
    if kind == "WOUND" then
      if A.Plain(amount, 1) == 0 then if WORD[flag] then float(WORD[flag], "a6a6a6") end else float(amount, flag == "CRITICAL" and "ff9a3c" or "ff5c4d") end
    elseif kind == "HEAL" then float(amount, "40ff59", true)
    elseif WORD[kind] then float(WORD[kind], "a6a6a6") end
  end } })

-- ---------------------------------------------------------------- friends
local ask
local function isFriend(name, guid)
  if A.db.inviteGuild and IsInGuild() and guid and IsGuildMember and IsGuildMember(guid) then return true end
  if guid and C_FriendList and C_FriendList.IsFriend and C_FriendList.IsFriend(guid) then return true end
  if guid and C_BattleNet and C_BattleNet.GetAccountInfoByGUID then local i = C_BattleNet.GetAccountInfoByGUID(guid); if i and i.isFriend then return true end end
  return false
end
local function closeAsk() if ask then ask.job = A:Stop(ask.job); ask:Hide() end end
habit({ id = "invite", moment = "Friends", name = "Join friends by itself", about = "Accepts a group invite from a friend after 3 seconds, unless you say no. Strangers always ask.",
  Off = closeAsk,
  ev = { PARTY_INVITE_REQUEST = function(name, _, _, _, _, _, guid)
      name, guid = A.Plain(name), A.Plain(guid)
      if not name or not isFriend(name, guid) or IsInGroup() then return end
      if not ask then
        ask = U.Panel(UIParent, "bg", "accent"); ask:SetSize(330, 64); ask:SetPoint("TOP", 0, -130); ask:SetFrameStrata("DIALOG"); ask:EnableMouse(true)
        ask.t = U.NameText(ask, 13); ask.t:SetPoint("TOPLEFT", 14, -12); ask.t:SetPoint("RIGHT", -110, 0)
        ask.no = U.Button(ask, "Not now", 84, closeAsk); ask.no:SetPoint("RIGHT", -12, 0)
        ask.bar = U.Bar(ask, "accent"); ask.bar:SetPoint("BOTTOMLEFT", 6, 6); ask.bar:SetPoint("BOTTOMRIGHT", -6, 6); ask.bar:SetHeight(4)
      end
      ask.t:SetText("Joining " .. name); ask.left = 3; ask.bar:SetMinMaxValues(0, 3); ask:Show()
      ask.job = A:Stop(ask.job)
      ask.job = A:Every(0, function(dt)
        ask.left = ask.left - dt; ask.bar:SetValue(math.max(ask.left, 0))
        if ask.left <= 0 then closeAsk(); ask.said = GetTime(); AcceptGroup() end          -- (closing the game's own question now would say no: it goes once we are in)
      end)
    end, PARTY_INVITE_CANCEL = closeAsk, GROUP_ROSTER_UPDATE = function() if IsInGroup() then closeAsk(); if ask and ask.said then if GetTime() - ask.said < 30 and StaticPopup_Hide then StaticPopup_Hide("PARTY_INVITE") end ask.said = nil end end end } })

-- ---------------------------------------------------------------- the screen
local function mute(name, off, events)
  local f = rawget(_G, name)
  if not f then return end
  if off then f:UnregisterAllEvents(); f:Hide() else for _, e in ipairs(events) do pcall(f.RegisterEvent, f, e) end end
end
habit({ id = "zones", moment = "The screen", name = "Hide big zone names", about = "The large name in the middle of the screen when you walk into a place.",
  On = function() mute("ZoneTextFrame", true); mute("SubZoneTextFrame", true) end,
  Off = function() mute("ZoneTextFrame", false, { "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS" }) end })
habit({ id = "red", moment = "The screen", name = "Hide red error lines", about = "\"Not enough mana\", \"Out of range\" and the like.",
  On = function() if UIErrorsFrame then UIErrorsFrame:UnregisterEvent("UI_ERROR_MESSAGE") end end, Off = function() if UIErrorsFrame then UIErrorsFrame:RegisterEvent("UI_ERROR_MESSAGE") end end })
habit({ id = "photo", moment = "The screen", name = "Picture at every level", about = "Takes a screenshot one second after you level up.", ev = { PLAYER_LEVEL_UP = function() C_Timer.After(1, function() if H.on.photo then Screenshot() end end) end } })
