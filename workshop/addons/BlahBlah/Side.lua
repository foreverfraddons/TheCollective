-- Blah Blah: the bar with buttons. Friends, guild, whispers, mail, gear, bags, gold and the chat tools, on any side of the box, in four styles.
-- It only reads. No button here is a protected one, so the box stays free to move and hide in a fight.
local _, A = ...
local U = A.UI
local P = A.Plain
local S = { list = {}, by = {} }
A.S = S
local PINK = "ff9ad5"
local CALM = "b9b3ac"
local function calm() return not InCombatLockdown() end
local function busy() A:Print("not during a fight.") end
-- while you stream, no names on the cards
local function covered() return A.hub.stage ~= nil end
local function first(n) return P(n, "?"):match("^[^-]+") or "?" end

-- ---------------------------------------------------------------- other addons of ours, only when they are there
local function psst() local s = rawget(_G, "PsstMessenger"); if type(s) == "table" and type(s.UnreadMail) == "function" and type(s.ShowMessenger) == "function" then return s end end
local function eye() local e = rawget(_G, "EyeKneed"); if type(e) == "table" and e.ready and type(e.Go) == "function" and type(e.Catalog) == "table" and type(e.Data) == "table" then return e end end
-- the nearest repair or mailbox: EyeKneed knows it, EverArrow leads there
function S.Lead(what)
  local e = eye(); if not e then return end
  local ok, c = pcall(function()
    if e.Data.Load and not e.Data:Load() then return end
    local q, here = e.Catalog:Get(what), e.Data:PlayerPos()
    if not (q and here) then return end
    for _, c in ipairs(q.find(here) or {}) do if c.pt and not c.repBlock then return c end end
  end)
  if ok and c then pcall(e.Go, e, c, "guide") return end          -- (it says itself when it can't lead)
  A:Print(what == "mail" and "no mailbox found from here." or "nobody found from here who repairs.")
end

-- ---------------------------------------------------------------- what is on it. read() = text, colour when it needs you; wide = letters it can need; card(add) = the lines under the mouse
local function item(t) S.list[#S.list + 1] = t; S.by[t.id] = t end
local function online()
  local o, seen = {}, {}
  if C_FriendList and C_FriendList.GetNumFriends then for i = 1, P(C_FriendList.GetNumFriends(), 0) or 0 do local f = C_FriendList.GetFriendInfoByIndex(i); if f and P(f.connected) then local n = first(f.name); seen[n] = n ~= "?" or nil; o[#o + 1] = { n, P(f.level, 0), P(f.area, "") } end end end
  if C_BattleNet and C_BattleNet.GetFriendAccountInfo and rawget(_G, "BNGetNumFriends") then
    for i = 1, P((BNGetNumFriends()), 0) or 0 do
      local f = C_BattleNet.GetFriendAccountInfo(i); local g = f and f.gameAccountInfo
      if g and P(g.isOnline) then
        local n = P(g.characterName); if n == "" then n = nil end
        if not (n and seen[n]) then o[#o + 1] = n and { first(n), P(g.characterLevel, 0), P(g.areaName, "") } or { (P(f.battleTag, "?"):match("^[^#]+")) or "?", 0, P(g.richPresence, "") } end
      end
    end
  end
  return o
end
S.Online = online
local function plain(n) return n and n > 0 and "  |cffa6a6a6" .. n .. "|r" or "" end
item({ id = "friends", name = "Friends", wide = 2, read = function() return tostring(#online()) end,
  card = function(add) local o = online(); if #o == 0 then add("Nobody is on right now.") elseif covered() then add("On right now", #o) else for i = 1, math.min(#o, 12) do add(o[i][1] .. plain(o[i][2]), o[i][3]) end if #o > 12 then add("and " .. #o - 12 .. " more") end end end,
  foot = "Click: your friends", click = function() local b = A.hub.addons.buddysystem; if b and b:Live() then b.Open() elseif not calm() then busy() elseif rawget(_G, "ToggleFriendsFrame") then ToggleFriendsFrame(1) end end })
item({ id = "guild", name = "Guild", wide = 3, read = function() if not IsInGuild() then return "-" end local _, on = GetNumGuildMembers(); return tostring(P(on, 0)) end,
  card = function(add)
    if not IsInGuild() then add("You are in no guild.") return end
    local all, on = GetNumGuildMembers(); all, on = P(all, 0), P(on, 0)
    add("Online", on .. " of " .. all)
    local here, n, l = P(GetRealZoneText()), 0, {}
    for i = 1, all do local name, _, _, lvl, _, zone, _, _, is, _, class = GetGuildRosterInfo(i); if P(is) then if here and here ~= "" and P(zone) == here then n = n + 1 end l[#l + 1] = { first(name), P(lvl, 0), P(zone, ""), P(class) } end end
    add("In your zone", n)
    if not covered() then for i = 1, math.min(#l, 10) do add(l[i][1] .. plain(l[i][2]), l[i][3], nil, U.ClassHex(l[i][4])) end if #l > 10 then add("and " .. #l - 10 .. " more") end end
  end, foot = "Click: the guild window", click = function() if not calm() then busy() elseif rawget(_G, "ToggleGuildFrame") then ToggleGuildFrame() end end })
local function unread() local s = psst(); if not s then return 0 end local ok, n = pcall(s.UnreadMail, s); return ok and type(n) == "number" and n or 0 end
item({ id = "whisper", name = "Whispers", wide = 2, there = function() return psst() ~= nil end, read = function() local n = unread(); return tostring(n), n > 0 and PINK or nil end,
  card = function(add)
    local n = unread(); if n == 0 then add("Nothing new.") return end
    if covered() then add("Not read yet", n) return end
    local s = psst(); local ok, l = pcall(function() return s.Conversations and s:Conversations() end); local k = 0
    for _, c in ipairs(ok and type(l) == "table" and l or {}) do if type(c) == "table" and type(c.with) == "string" and (tonumber(c.unread) or 0) > 0 then k = k + 1; if k <= 8 then add((c.with:gsub("[#%-].*$", "")), c.unread) end end end
    if k == 0 then add("Not read yet", n) end
  end, foot = "Click: your messages", click = function() local s = psst(); if s then pcall(s.ShowMessenger, s) end end })
item({ id = "mail", name = "Mail", wide = 3, read = function() if P(HasNewMail()) then return "new", "gold" end return "-" end,
  card = function(add)
    if not P(HasNewMail()) then add("Nothing new.") return end
    if covered() or not rawget(_G, "GetLatestThreeSenders") then add("New mail is waiting.") return end
    local any; for _, s in ipairs({ GetLatestThreeSenders() }) do s = P(s); if s then if not any then add("From") end any = true; add(s) end end
    if not any then add("New mail is waiting.") end
  end, foot = function() return eye() and "Click: the way to the nearest mailbox" end, click = function() S.Lead("mail") end })
local SLOTS = { { 1, "Head" }, { 3, "Shoulders" }, { 5, "Chest" }, { 6, "Waist" }, { 7, "Legs" }, { 8, "Feet" }, { 9, "Wrists" }, { 10, "Hands" }, { 16, "Main hand" }, { 17, "Off hand" }, { 18, "Ranged" } }
local function worn(v) return v <= 0.25 and "bad" or v <= 0.5 and "gold" or nil end
local function pc(v) return ("%d%%"):format(v * 100 + 0.5) end
local function gear()
  local l, sum = {}, 0
  for _, s in ipairs(SLOTS) do local c, m = GetInventoryItemDurability(s[1]); c, m = P(c), P(m); if c and m and m > 0 then l[#l + 1] = { s[2], c / m }; sum = sum + c / m end end
  table.sort(l, function(a, b) return a[2] < b[2] end)
  return l, #l > 0 and sum / #l or 1
end
item({ id = "gear", name = "Gear", wide = 4, read = function() local l = gear(); local v = l[1] and l[1][2] or 1; return pc(v), worn(v) end,
  card = function(add) local l, all = gear(); if #l == 0 then add("Nothing on you wears out.") return end for i = 1, math.min(4, #l) do add(l[i][1], pc(l[i][2]), worn(l[i][2])) end add("Everything together", pc(all)) end,
  foot = function() return eye() and "Click: the way to the nearest repair" end, click = function() S.Lead("repair") end })
local function bags()
  local free, all, l = 0, 0, {}
  for b = 0, 4 do local n = P(C_Container.GetContainerNumSlots(b), 0) or 0; if n > 0 then local f, kind = C_Container.GetContainerNumFreeSlots(b); f = P(f, 0) or 0; local own = P(kind, 0) == 0; l[#l + 1] = { b, f, n, own }; if own then free, all = free + f, all + n end end end          -- (quivers and such are not counted)
  return free, all, l
end
item({ id = "bags", name = "Bags", wide = 3, read = function() local f = bags(); return tostring(f), f == 0 and "bad" or f <= 3 and "gold" or nil end,
  card = function(add) local f, all, l = bags(); add("Free", f .. " of " .. all); for _, b in ipairs(l) do add(b[1] == 0 and "Backpack" or "Bag " .. b[1], b[2] .. " of " .. b[3], not b[4] and "soft" or nil) end end,
  foot = "Click: open your bags", click = function() if not calm() then busy() elseif rawget(_G, "ToggleAllBags") then ToggleAllBags() end end })
local function purse()          -- (never at logout: the game answers 0 there)
  local m = P(GetMoney()); if not m or not A.sv then return end
  local g = A.sv.global; g.gold = type(g.gold) == "table" and g.gold or {}; g.start = type(g.start) == "table" and g.start or {}; g.start[A.char] = g.start[A.char] or m
  local _, class = UnitClass("player"); g.gold[A.char] = { m = m, c = P(class) }
end
local function short(m) local g = math.floor(m / 10000); if g >= 10000 then return math.floor(g / 1000) .. "k" elseif g > 0 then return g .. "g" elseif m >= 100 then return math.floor(m / 100) .. "s" end return m .. "c" end
S.Short = short
item({ id = "gold", name = "Gold", wide = 5, read = function() local m = P(GetMoney()); return m and short(m) or "-" end,
  card = function(add)
    local m = P(GetMoney()); if not m then return end
    add("Now", U.Money(m)); local d = m - ((A.sv.global.start or {})[A.char] or m); add("Since you logged in", (d < 0 and "-" or d > 0 and "+" or "") .. U.Money(math.abs(d)), d > 0 and "good" or nil)
    local l, all = {}, 0; for k, c in pairs(A.sv.global.gold or {}) do if type(c) == "table" and type(c.m) == "number" then l[#l + 1] = { k, c }; all = all + c.m end end
    if #l < 2 then return end
    table.sort(l, function(a, b) return a[2].m > b[2].m end)
    if not covered() then for i = 1, math.min(#l, 8) do add(first(l[i][1]), U.Money(l[i][2].m), nil, U.ClassHex(l[i][2].c)) end end
    add("All " .. #l .. " characters", U.Money(all), "accent")
  end })
item({ id = "copy", name = "Copy this tab", tool = true, click = function() A.Copy_("") end })
item({ id = "find", name = "Search this tab", tool = true, click = function() A.FindToggle() end })
item({ id = "set", name = "Settings", tool = true, click = function() A:ToggleWindow() end })
function S.On(t, all) local b = A.db.bar; if t.tool then return b.tools end return b[t.id] and (all or not t.there or t.there()) and true or false end

-- ---------------------------------------------------------------- the card under the mouse
local card
local function rowOf(i)
  local r = card.r[i]
  if not r then r = { a = U.NameText(card, 12), b = U.NameText(card, 12) }; r.a:SetWordWrap(false); r.b:SetWordWrap(false); r.b:SetJustifyH("RIGHT"); card.r[i] = r end
  return r
end
local W = 236
function S.Card(b)
  local t = b and b.t
  if not t or t.tool then if card then card:Hide(); card.of = nil end return end
  if not card then card = U.Panel(UIParent, "bg", "accent", 0.98); card:SetFrameStrata("DIALOG"); card:SetClampedToScreen(true); card:EnableMouse(false); card.t = U.Text(card, 13, "gold", true); card.t:SetPoint("TOPLEFT", 12, -10); card.line = U.Flat(card, "line", 1); card.line:SetHeight(1); card.foot = U.Text(card, 11, "soft"); card.r = {} end
  card.of = b; card.t:SetText(t.name)
  local n, y = 0, 32
  local function add(l, v, hue, own)
    n = n + 1; local r = rowOf(n)
    r.a:SetText(l); if own then U.Wear(r.a, own) else U.Wear(r.a, "cfcac4") end
    r.b:SetText(v == nil and "" or tostring(v)); U.Wear(r.b, hue or "text")
    local w = v == nil and 0 or math.min(r.b:GetStringWidth() or 0, 130); r.a:ClearAllPoints(); r.b:ClearAllPoints(); r.a:SetPoint("TOPLEFT", 12, -y); r.a:SetWidth(W - 24 - (w > 0 and w + 10 or 0)); r.b:SetPoint("TOPRIGHT", -12, -y); r.b:SetWidth(w > 0 and w + 2 or 1); r.a:SetJustifyH("LEFT"); r.a:Show(); r.b:Show(); y = y + 18
  end
  if b.demo then add("What you see here", "an example") else A.Try(t.card, add) end
  for i = n + 1, #card.r do card.r[i].a:Hide(); card.r[i].b:Hide() end
  local foot = not b.demo and (type(t.foot) == "function" and t.foot() or type(t.foot) == "string" and t.foot) or nil
  card.line:SetShown(foot ~= nil); card.foot:SetText(foot or "")
  if foot then card.line:ClearAllPoints(); card.line:SetPoint("TOPLEFT", 12, -y - 3); card.line:SetPoint("TOPRIGHT", -12, -y - 3); card.foot:ClearAllPoints(); card.foot:SetPoint("TOPLEFT", 12, -y - 10); y = y + 24 end
  card:SetSize(W, y + 8)
  -- (beside a standing bar, above or below a lying one, where there is more room; never over the bar itself)
  local s = (b:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1); local bar = b:GetParent()
  local function mid(f) local x, y = f:GetCenter(); return (P(x, 0) or 0) * s, (P(y, 0) or 0) * s end
  local x, y0 = mid(b); local bx, by = mid(bar); local hw, hh = bar:GetWidth() * s / 2 + 8, bar:GetHeight() * s / 2 + 8; local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
  card:ClearAllPoints()
  if b.stands then local left = bx > sw / 2; card:SetPoint(left and "TOPRIGHT" or "TOPLEFT", UIParent, "BOTTOMLEFT", left and bx - hw or bx + hw, y0 + b:GetHeight() * s / 2)
  else local up = by < sh / 2; card:SetPoint(up and "BOTTOM" or "TOP", UIParent, "BOTTOMLEFT", A.Clamp(x, W / 2, math.max(W / 2, sw - W / 2)), up and by + hh or by - hh) end
  card:Show()
end
function S.CardView() return card end

-- ---------------------------------------------------------------- the bar
local EX = { friends = { "4" }, guild = { "17" }, whisper = { "1", PINK }, mail = { "new", "gold" }, gear = { "41%", "gold" }, bags = { "23" }, gold = { "124g" } }
local function wear(b)
  local h = b.hot; U.Wear(b.pic, b.over and "accent" or not b.t.tool and h or CALM, 1, "tint")
  b.bg:SetShown(b.over == true)
end
local function button(bar, t)
  local b = CreateFrame("Button", nil, bar); b.t, b.demo = t, bar.demo
  b.bg = U.Round(b, "hover", 1); b.bg:SetAllPoints(); b.bg:Hide()
  b.pic = b:CreateTexture(nil, "ARTWORK"); b.pic:SetTexture(A.MEDIA .. "s-" .. t.id)
  b.badge = U.Round(b, "line", 1, "ARTWORK"); b.dot = U.Pic(b, "dot", 8, "gold", "OVERLAY"); b.n = U.Text(b, 12, "cfcac4", true); b.n:SetWordWrap(false)
  b:SetScript("OnEnter", function() b.over = true; wear(b); if not b.demo then A.Wake(); if t.ask then t.ask() end end if t.tool then GameTooltip:SetOwner(b, "ANCHOR_TOPLEFT"); GameTooltip:SetText(t.name, U.Hex(U.c.gold)); GameTooltip:Show() else S.Card(b) end end)
  local function out() b.over = nil; wear(b); if t.tool then GameTooltip:Hide() elseif card and card.of == b then S.Card() end end
  b:SetScript("OnLeave", out); b:SetScript("OnHide", function() if b.over then out() end end)
  if not bar.demo then b:SetScript("OnClick", function() if t.click then A.Try(t.click) end if card and card.of == b then S.Card() end end) end
  return b
end
function S.New(parent, demo)
  local bar = CreateFrame("Frame", nil, parent); bar.demo = demo; bar.b = {}
  bar.bg = U.Round(bar, "head", 1, "BORDER"); bar.bg:SetAllPoints()
  for _, t in ipairs(S.list) do bar.b[t.id] = button(bar, t) end
  return bar
end
-- how it fits: the wanted size first, then a bit smaller, then a second and third line. Only from the settings and the room, so it doesn't jump when a number changes.
local GAP, PAD = 2, 4
local function cells(d, s, demo, st)
  local stands = d.side == "left" or d.side == "right"
  local fs = A.Clamp(A.Round(s * 0.56), 10, 14)
  local o = {}
  for _, t in ipairs(S.list) do if S.On(t, demo) then
    local num = not t.tool; local tw = num and A.Round(t.wide * fs * 0.62) or 0
    local w, h = s + 8, s + 8
    if num and st == "under" then w, h = math.max(w, tw + 6), s + fs + 7 elseif num and st == "beside" then w = s + tw + 14 elseif num and st == "badge" then w, h = math.max(w, A.Round(s * 0.5) + tw + 8), s + 11 end
    o[#o + 1] = { t = t, w = w, h = h, tw = tw }
  end end
  return o, fs, stands
end
-- most: how thick it may get, so the lines keep their room. Before it takes that, the numbers go.
function S.Plan(d, room, demo, most)
  if d.side == "off" then return { thick = 0, l = {} } end
  local best
  for try = 1, 2 do for lines = 1, 3 do for _, k in ipairs(try == 1 and { 1, 0.9, 0.8 } or { 0.8, 0.6, 0.4 }) do
    local st = try == 1 and d.sideStyle or "bare"
    local s = math.max(12, A.Round(d.sideSize * k)); local l, fs, stands = cells(d, s, demo, st)
    if #l == 0 then return { thick = 0, l = {} } end
    local n, at, ok, deep = 1, 0, true, { 0 }
    for i, c in ipairs(l) do
      local len = stands and c.h or c.w
      if at > 0 and at + len > room - 2 * PAD then n, at = n + 1, 0; deep[n] = 0 end
      if len > room - 2 * PAD then ok = false end
      c.line, c.at = n, at; deep[n] = math.max(deep[n], stands and c.w or c.h); at = at + len + GAP; l[n == 1 and "end1" or "endn"] = at - GAP
    end
    best = { style = st, l = l, s = s, fs = fs, stands = stands, lines = n, deep = deep, from = {}, room = room }
    local sum = PAD; for i = 1, n do best.from[i] = sum; sum = sum + deep[i] + GAP end best.thick = sum - GAP + PAD
    if ok and n <= lines and best.thick <= (most or 1e9) then return best end
  end end end
  return best
end
function S.Lay(bar, plan)
  bar.plan = plan
  for _, b in pairs(bar.b) do b:Hide() end
  bar:SetShown(#plan.l > 0); if #plan.l == 0 then return end
  -- the tools stand at the far end when there is one line with room to spare
  local spare = plan.lines == 1 and math.max(0, plan.room - 2 * PAD - plan.l.end1) or 0
  local st = plan.style
  for _, c in ipairs(plan.l) do
    local b, t = bar.b[c.t.id], c.t
    local at, across = PAD + c.at + (t.tool and spare or 0), plan.from[c.line]
    b.stands = plan.stands; b:ClearAllPoints()
    if plan.stands then b:SetSize(plan.deep[c.line], c.h); b:SetPoint("TOPLEFT", across, -at) else b:SetSize(c.w, plan.deep[c.line]); b:SetPoint("TOPLEFT", at, -across) end
    b.pic:SetSize(plan.s, plan.s); b.pic:ClearAllPoints(); b.n:ClearAllPoints(); b.n:SetFont(U.BOLD, st == "badge" and math.max(8, plan.fs - 1) or plan.fs, ""); b.badge:Hide(); b.dot:Hide(); b.n:Hide()
    if t.tool or st == "bare" then b.pic:SetPoint("CENTER"); b.dot:ClearAllPoints(); b.dot:SetPoint("CENTER", b.pic, "TOPRIGHT", 0, -2)
    elseif st == "under" then b.pic:SetPoint("TOP", 0, -3); b.n:SetPoint("BOTTOM", 0, 2); b.n:Show()
    elseif st == "beside" then b.pic:SetPoint("LEFT", 4, 0); b.n:SetPoint("LEFT", b.pic, "RIGHT", 5, 0); b.n:Show()
    else b.pic:SetPoint("TOPLEFT", 4, -2); b.badge:ClearAllPoints(); b.badge:SetPoint("BOTTOMLEFT", b.pic, "BOTTOM", 1, -7); b.badge:Show(); b.n:SetPoint("CENTER", b.badge, 0, 0); b.n:Show() end
    b:Show()
  end
  S.Read(bar)
end
function S.Read(bar)
  local st = bar.plan and bar.plan.style
  for _, c in ipairs(bar.plan and bar.plan.l or {}) do
    local t = c.t; local b = bar.b[t.id]
    if not t.tool then
      local v, hot; if bar.demo then v, hot = unpack(EX[t.id]) else local ok; ok, v, hot = pcall(t.read); if not ok then A.Report(v); v, hot = "-", nil end end
      b.hot = hot; b.n:SetText(v)
      if st == "badge" then b.badge:SetSize(math.max(13, (b.n:GetStringWidth() or 8) + 7), bar.plan.fs + 3); U.Wear(b.badge, hot or "line", 1, "tint"); U.Wear(b.n, hot and "bg" or "text"); b.badge:SetShown(v ~= "-" and v ~= "0"); b.n:SetShown(v ~= "-" and v ~= "0") else U.Wear(b.n, hot or "cfcac4") end
      b.dot:SetShown(st == "bare" and hot ~= nil); if hot then U.Wear(b.dot, hot, 1, "tint") end
    end
    wear(b)
  end
end

-- ---------------------------------------------------------------- when something changes
local main, due, job
function S.Main(bar) main = bar end
local function look()
  if job then return end
  local function wanted() return main ~= nil and A.db.side ~= "off" and S.On(S.by.whisper) and unread() > 0 end
  if wanted() then job = A:Every(2, function() if unread() ~= tonumber(main.b.whisper.n:GetText() or 0) then S.Read(main) end if not wanted() then job = A:Stop(job) end end) end          -- (Psst! doesn't say when a whisper was read)
end
function S.Stop() job = A:Stop(job); S.Card(); if A.sv and type(A.sv.global.start) == "table" then A.sv.global.start[A.char] = nil end end
local function soon() if due or not main then return end due = true; C_Timer.After(0.2, function() due = nil; if A:Live() and main:IsShown() and A.db.side ~= "off" then S.Read(main); look() end end) end
S.Soon = soon
for _, e in ipairs({ "FRIENDLIST_UPDATE", "BN_FRIEND_INFO_CHANGED", "BN_FRIEND_ACCOUNT_ONLINE", "BN_FRIEND_ACCOUNT_OFFLINE", "GUILD_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE", "UPDATE_PENDING_MAIL", "MAIL_INBOX_UPDATE", "UPDATE_INVENTORY_DURABILITY", "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED", "CHAT_MSG_WHISPER", "CHAT_MSG_BN_WHISPER" }) do A:On(e, soon) end
A:On("PLAYER_ENTERING_WORLD", function(login) if login == true and A.sv then if type(A.sv.global.start) == "table" then A.sv.global.start[A.char] = nil end purse() end end)          -- (a reload is no new login)
A:On("PLAYER_MONEY", function() purse(); soon() end)
-- the game sends both lists only when asked; not more than once in 15 seconds, as the game wants it
local asked = {}
local function ask(what, fn) return function() local t = GetTime(); if asked[what] and t - asked[what] < 15 then return end asked[what] = t; A.Try(fn) end end
S.by.friends.ask = ask("friends", function() if C_FriendList and C_FriendList.ShowFriends then C_FriendList.ShowFriends() end end)
S.by.guild.ask = ask("guild", function() local g = rawget(_G, "C_GuildInfo"); if IsInGuild() and g and g.GuildRoster then g.GuildRoster() end end)
function S.Start() purse(); if A.db.side ~= "off" then if A.db.bar.friends then S.by.friends.ask() end if A.db.bar.guild then S.by.guild.ask() end end look() end

-- ---------------------------------------------------------------- the game's own friends button (the figure with a number): away while our box is on
local hushed
function S.Friends(away)
  local f = rawget(_G, "QuickJoinToastButton"); if type(f) ~= "table" then return end
  if away or hushed then A.Veil({ "QuickJoinToastButton" }, away); hushed = away or nil; A.Still(f, away, 2) end
end
