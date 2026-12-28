--# lines come from the game's own window, land in the right tab, and are counted
W.chatTypes()
--START
W.gameChat("[Party] Tamsin: hello", "PARTY"); W.gameChat("[Guild] Oswin: hi there", "GUILD"); W.gameChat("Borin whispers: secret", "WHISPER"); W.Wait(0.2)
local box, _, unread = A.view(); assert(box:IsShown() and #box.lines._msg == 3, #box.lines._msg); assert(unread[2] == 1 and unread[3] == 1 and unread[4] == 1); assert(ChatFrame1:GetAlpha() == 0); ChatFrame1:SetAlpha(0.7); assert(ChatFrame1:GetAlpha() == 0)
box.tabs[3]:Click(); assert(#box.lines._msg == 1 and unread[3] == nil); A:Set("on", false); W.Wait(0.1); assert(ChatFrame1:GetAlpha() == 1 and not box:IsShown())
--# hidden lines are shown and never read; links, short names, my name, search, copy
W.chatTypes()
--START
W.gameChat(W.Hide("something"), "RAID"); W.gameChat("|Hchannel:channel:2|h[2. Trade - City]|h Hollis: see https://x.y/z now", "CHANNEL2"); W.gameChat("[Party] Borin: Fatedfr come here", "PARTY"); W.gameChat("[Party] Fatedfr: coming", "PARTY"); W.Wait(0.2)
local box = A.view(); local m = box.lines._msg; assert(W.Peek(m[1]) == "something"); assert(m[2]:find("%[2%. Trade%]") and m[2]:find("Haddon:BlahBlah:https://x.y/z")); assert(A.L.all[3].hit and not A.L.all[4].hit)
box.find.box:SetText("hollis"); assert(#box.lines._msg == 1); box.find.box:SetText(""); assert(#box.lines._msg == 4); A.Copy_("borin"); local _, c = A.view(); assert(c:IsShown() and c.e:GetText():find("Borin: Fatedfr come here") and not c.e:GetText():find("|")); A.Link_(nil, "addon:BlahBlah:https://x.y/z"); assert(c.e:GetText() == "https://x.y/z")
--# loot folds into one line, the loot tab shows all of it
W.chatTypes(); W.maybe.GOLD_AMOUNT = 1; W.maybe.SILVER_AMOUNT = 1; W.maybe.COPPER_AMOUNT = 1; GOLD_AMOUNT = "%d Gold"; SILVER_AMOUNT = "%d Silver"; COPPER_AMOUNT = "%d Copper"
--START
W.gameChat("You receive loot: [Silk]x3.", "LOOT"); W.gameChat("You receive loot: [Rag].", "LOOT"); W.gameChat("You loot 1 Gold, 2 Silver", "MONEY"); W.Wait(0.5); local box = A.view(); assert(#box.lines._msg == 0); W.Wait(5); assert(#box.lines._msg == 1 and box.lines._msg[1]:find("4 items"), box.lines._msg[1]); box.tabs[5]:Click(); assert(#box.lines._msg == 3, #box.lines._msg); box.tabs[1]:Click(); A.Link_(nil, "addon:BlahBlah:loot"); assert(#box.lines._msg == 4)
--# where I left off; fading; history over a reload without whispers; another chat addon
W.chatTypes()
--START
A.Left("away"); W.gameChat("[Guild] Oswin: hi", "GUILD"); W.gameChat("[Guild] Oswin: anyone", "GUILD"); A.Back(); local box = A.view(); assert(box.back:IsShown() and box.back.text:GetText() == "2 lines since you left"); box.back:Click(); assert(not box.back:IsShown())
W.Wait(30); assert(box:GetAlpha() < 0.5); assert(A:Running() == 0, A:Running()); W.gameChat("Borin whispers: x", "WHISPER"); assert(box:GetAlpha() == 1); W.Event("PLAYER_LOGOUT"); local h = A.sv.global.hist[A.char]; assert(#h == 3 or #h == 2, #h); for _, e in ipairs(h) do assert(e[2] ~= "whisper") end
W.loaded = { EllesmereUIChat = true }; A:Switch(); W.Wait(0.1); assert(A.held == "EllesmereUIChat" and not box:IsShown() and ChatFrame1:GetAlpha() == 1)
for _, l in ipairs(A.cfg.looks) do A:UseLook(l.id); W.Wait(0.2) end
--# after the review: www links, own lines with the game's time, two equal loots, whispers as bars while streaming
W.chatTypes()
--START
local L = A.L; assert(L.Polish("see https://www.x.y/z", A.db) == "see |cff7fb8e0|Haddon:BlahBlah:https://www.x.y/z|h[https://www.x.y/z]|h|r", L.Polish("see https://www.x.y/z", A.db)); assert(not L.Hit("18:05 [Party] [Fatedfr]: hi") and L.Hit("18:05 [Party] [Borin]: hi Fatedfr"))
W.gameChat("You receive loot: [Silk].", "LOOT"); W.gameChat("You receive loot: [Silk].", "LOOT"); assert(#L.all == 2, #L.all); W.gameChat("Borin whispers: secret", "WHISPER"); local box = A.view(); A.hub.stage = function() return true end; A.hub.onStage.blahblah(); local m = box.lines._msg; for _, t in ipairs(m) do assert(not t:find("secret")) end; A.hub.stage = nil
--# nothing of the game's chat shows through: tabs, combat log, typing box, its own time
W.chatTypes(); W.cvars.showTimestamps = "%I:%M %p "
local function fake(n, a) local f = CreateFrame("Frame", n, UIParent); f:SetAlpha(a or 1); f:EnableMouse(true); return f end
ChatFrame2 = fake("ChatFrame2"); ChatFrame2.isDocked = true; fake("ChatFrame1Tab"); fake("ChatFrame2Tab", 0.4)
local e = fake("ChatFrame1EditBox", 0.35); e._own = false; function e:SetIgnoreParentAlpha(v) self._own = v end function e:IsIgnoringParentAlpha() return self._own end function e:HasFocus() return self._f end
--START
W.gameChat("12:48 AM [Borin] says: ty", "SAY"); W.Wait(0.2)
local box = A.view(); local m = box.lines._msg; assert(#m == 1 and m[1]:find("|r  %[Borin%] says: ty$"), m[1])
local T1, T2, E = ChatFrame1Tab, ChatFrame2Tab, ChatFrame1EditBox
assert(T1:GetAlpha() == 0 and T2:GetAlpha() == 0 and ChatFrame2:GetAlpha() == 0); T2:SetAlpha(0.6); assert(T2:GetAlpha() == 0); assert(not T1:IsMouseEnabled() and not T2:IsMouseEnabled())
assert(E:GetAlpha() == 0 and E._own == true); E._f = true; E:SetAlpha(1); assert(E:GetAlpha() == 1); A.OnRefresh(); assert(E:GetAlpha() == 1); E._f = nil; E:SetAlpha(0.35); assert(E:GetAlpha() == 0)
ChatFrame2:Hide(); A:Set("log", true); W.Wait(0.1); assert(T2:GetAlpha() == 1 and T2:IsMouseEnabled() and ChatFrame2:GetAlpha() == 1 and T1:GetAlpha() == 0 and box:IsShown()); ChatFrame2:Show(); W.Wait(0.1); assert(not box:IsShown() and T1:GetAlpha() == 1 and T1:IsMouseEnabled()); ChatFrame2:Hide(); W.Wait(0.1); assert(box:IsShown() and T1:GetAlpha() == 0 and not T1:IsMouseEnabled())
A:Set("log", false); W.Wait(0.1); assert(T2:GetAlpha() == 0); ChatFrame2.isDocked = nil; A.OnRefresh(); W.Wait(0.1); assert(T2:GetAlpha() == 1 and T2:IsMouseEnabled())
A:Set("on", false); W.Wait(0.1); assert(T1:GetAlpha() == 1 and T1:IsMouseEnabled() and E:GetAlpha() == 0.35 and E._own == false)
assert(A.L.NoTime("00:47 hi") == "hi" and A.L.NoTime("[18:05:11] hi") == "hi" and A.L.NoTime("[Borin]: 12:30 ok") == "[Borin]: 12:30 ok")

--# the wheel reaches our lines: the game's see-through window above them gives it up, and takes it back when we go
local c = ChatFrame1; c:EnableMouseWheel(true); c.ScrollBar = CreateFrame("Frame", nil, c); c.ScrollBar:EnableMouse(true); c.ScrollBar:EnableMouseWheel(true); local k = CreateFrame("Button", nil, c.ScrollBar); k:EnableMouse(true); c.ScrollToBottomButton = CreateFrame("Button", nil, c); c.ScrollToBottomButton:EnableMouse(true)
W.k = k; ChatTypeInfo = setmetatable({}, { __index = function() return { r = 1, g = 1, b = 1, id = 1 } end })
--START
local c, k = ChatFrame1, W.k; for i = 1, 40 do W.gameChat("[Borin] says: " .. i, "SAY") end W.Wait(0.2)
assert(not c:IsMouseWheelEnabled() and not c.ScrollBar:IsMouseEnabled() and not c.ScrollBar:IsMouseWheelEnabled() and not k:IsMouseEnabled() and not c.ScrollToBottomButton:IsMouseEnabled()); local m = A.view().lines; assert(m:IsMouseWheelEnabled()); m:GetScript("OnMouseWheel")(m, 1); assert(m:GetScrollOffset() == 3); A.OnRefresh()
A:Set("on", false); W.Wait(0.2); assert(c:IsMouseWheelEnabled() and c.ScrollBar:IsMouseEnabled() and k:IsMouseEnabled() and c.ScrollToBottomButton:IsMouseEnabled())

--# the box can be dragged and pulled in the layout mode, its place and size are kept in the profile, the typing box comes along
ChatFrame1:ClearAllPoints(); ChatFrame1:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 40, 60); ChatFrame1:SetSize(430, 170); local e = CreateFrame("EditBox", "ChatFrame1EditBox", ChatFrame1); e:SetSize(430, 32); e:SetPoint("TOPLEFT", ChatFrame1, "BOTTOMLEFT", -5, -2); function e:SetIgnoreParentAlpha() end function e:IsIgnoringParentAlpha() return false end function e:HasFocus() return false end
--START
W.Wait(0.3); local box = A.view(); assert(A.db.follow); local w0, h0 = box:GetSize(); A:Arrange(true); local p = A.pieces.box; assert(p.box and p.box:IsShown(), "a box to grab"); local x0, y0 = A.Spot(box)
W.cursor = { 500, 500 }; p.box:GetScript("OnMouseDown")(p.box, "LeftButton"); W.cursor = { 600, 560 }; W.Wait(0.1); p.box:GetScript("OnMouseUp")(p.box, "LeftButton"); W.Wait(0.2)
local x, y = A.Spot(box); assert(not A.db.follow and math.abs(x - x0 - 100) < 9 and math.abs(y - y0 - 60) < 9, x - x0 .. " " .. y - y0); local w, h = box:GetSize(); assert(math.abs(w - w0) < 1 and math.abs(h - h0) < 1, "same size"); local _, to = ChatFrame1EditBox:GetPoint(1); assert(to == box)
local g = p.box.grip; W.cursor = { 700, 300 }; g:GetScript("OnMouseDown")(g); W.cursor = { 780, 250 }; W.Wait(0.1); g:GetScript("OnMouseUp")(g); W.Wait(0.2); local w2, h2 = box:GetSize(); assert(math.abs(w2 - w - 80) < 2 and math.abs(h2 - h - 50) < 2, w2 .. " " .. h2); local x2, y2 = A.Spot(box); assert(math.abs(x2 - w2 / 2 - (x - w / 2)) < 2 and math.abs(y2 + h2 / 2 - (y + h / 2)) < 2, "the corner stays"); A:Arrange(false)
A:UseProfile("other"); W.Wait(0.2); assert(A.db.follow); A:UseProfile("Default"); W.Wait(0.2); local x3, y3 = A.Spot(box); assert(math.abs(x3 - x2) < 1.5 and math.abs(y3 - y2) < 1.5 and math.abs(box:GetWidth() - w2) < 1, "back with the profile")
A:ResetPlace("box"); W.Wait(0.2); assert(A.db.follow and math.abs(A.Spot(box) - x0) < 2); _, to = ChatFrame1EditBox:GetPoint(1); assert(to == ChatFrame1)
A:Arrange(true); A:MoveTo("box", 0, 0); W.Wait(0.2); local pt = ChatFrame1EditBox:GetPoint(1); assert(pt == "TOPLEFT"); A:MoveTo("box", 0, -UIParent:GetHeight() / 2 + box:GetHeight() / 2 + 4); pt = ChatFrame1EditBox:GetPoint(1); assert(pt == "BOTTOMLEFT", "above it at the bottom of the screen"); A:ResetPlace("box"); assert(A.db.follow and math.abs(A.Spot(box) - x0) < 2, "at once"); A:Arrange(false)

--# the side bar: four places, four styles, nothing outside, nothing over the lines or the tabs, the typing box stays free
W.chatTypes(); ChatFrame1:ClearAllPoints(); ChatFrame1:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 140, 60); ChatFrame1:SetSize(430, 170); PsstMessenger = { UnreadMail = function() return W.unread or 0 end, ShowMessenger = function() W.shown = true end }
--START
W.Wait(0.3); local box = A.view(); local bar = box.side
local function E(f) local x, y = A.Spot(f); local w, h = f:GetSize(); return x - w / 2, x + w / 2, y - h / 2, y + h / 2 end
local function apart(a, b) local l, r, u, o = E(a); local l2, r2, u2, o2 = E(b); return r <= l2 + 0.6 or r2 <= l + 0.6 or o <= u2 + 0.6 or o2 <= u + 0.6 end
local _, _, chatLow = E(ChatFrame1)
for _, style in ipairs({ "panel", "list" }) do A:Set("style", style); for _, follow in ipairs({ true, false }) do A:Set("follow", follow); for _, side in ipairs({ "right", "left", "top", "bottom" }) do for _, st in ipairs({ "under", "badge", "bare", "beside" }) do for _, size in ipairs({ 12, 18, 30 }) do
  A:Set("side", side); A:Set("sideStyle", st); A:Set("sideSize", size); W.Wait(0.05); local n, what = 0, table.concat({ style, tostring(follow), side, st, size }, " ")
  local L, R, D, O = E(bar); local all = {}
  for id, b in pairs(bar.b) do if b:IsShown() then n = n + 1; local l, r, u, o = E(b); assert(l >= L - 0.6 and r <= R + 0.6 and u >= D - 0.6 and o <= O + 0.6, what .. " " .. id .. " outside"); for _, c in ipairs(all) do assert(apart(b, c), what .. " " .. id .. " on another") end all[#all + 1] = b end end
  assert(n == 10, what .. " " .. n); local bl, br, bd, bo = E(box); assert(L >= bl - 0.6 and R <= br + 0.6 and D >= bd - 0.6 and O <= bo + 0.6, what); assert(apart(bar, box.lines), what .. " over the lines"); for _, t in ipairs(box.tabs) do assert(apart(bar, t), what .. " over a tab") end
  if follow then assert(bd >= chatLow - 30, what .. " over the typing box") end assert(box.lines:GetHeight() > 60 and box.lines:GetWidth() > 100, what .. " no room for lines")
end end end end end
A:Set("side", "off"); W.Wait(0.1); assert(not bar:IsShown()); A:Set("side", "right")
--# the side bar shows the right numbers, colours them when needed, and its clicks do what the card says
W.chatTypes(); W.guild = "Stinky"; W.player.money = 1243600; W.maybe.EyeKneed = 1; W.maybe.PsstMessenger = 1; W.unread = 0; ToggleGuildFrame = function() W.opened = "guild" end; ToggleFriendsFrame = function() W.opened = "friends" end; ToggleAllBags = function() W.opened = "bags" end
C_FriendList = { GetNumFriends = function() return 2 end, GetFriendInfoByIndex = function(i) return { name = i == 1 and "Tamsin" or "Oswin", level = 60, area = "Orgrimmar", connected = i == 1 } end, ShowFriends = function() W.asked = (W.asked or 0) + 1 end }; C_BattleNet = {}
PsstMessenger = { UnreadMail = function() return W.unread end, ShowMessenger = function() W.opened = "psst" end, Conversations = function() return { { with = "Borin-Emberfall", unread = W.unread } } end }
QuickJoinToastButton = CreateFrame("Button", "QuickJoinToastButton", UIParent); QuickJoinToastButton:EnableMouse(true)
--START
W.Wait(0.5); local box = A.view(); local b = box.side.b; local function T(id) return b[id].n:GetText() end local function over(x, on) W.Run(b[x], on and "OnEnter" or "OnLeave") end
assert(T("friends") == "1" and T("guild") == "1" and T("whisper") == "0" and T("mail") == "-" and T("gold") == "124g", T("friends") .. T("guild") .. T("gold")); assert(W.asked == 1)
W.unread = 2; W.mail = true; W.Event("CHAT_MSG_WHISPER"); W.Wait(0.4); assert(T("whisper") == "2" and b.whisper.hot and T("mail") == "new" and b.mail.hot == "gold"); W.unread = 0; W.Wait(2.5); assert(T("whisper") == "0" and not b.whisper.hot, "read again")
local function card() local c = A.S.CardView(); local o = {}; for _, r in ipairs(c.r) do if r.a:IsShown() then o[#o + 1] = r.a:GetText() .. "=" .. (r.b:GetText() or "") end end return c, table.concat(o, "; ") end
over("friends", true); local c, s = card(); assert(c:IsShown() and s:find("Tamsin") and s:find("Orgrimmar") and not s:find("Oswin"), s); A.hub.stage = function() end; over("friends", true); c, s = card(); assert(not s:find("Tamsin"), "no names while streaming: " .. s); A.hub.stage = nil; over("friends"); assert(not c:IsShown())
W.player.money = 1343600; W.Event("PLAYER_MONEY"); W.Wait(0.3); over("gold", true); c, s = card(); assert(T("gold") == "134g" and s:find("Since you logged in=%+10"), s); over("gold")
for id, w in pairs({ friends = "friends", guild = "guild", bags = "bags", whisper = "psst" }) do W.opened = nil; b[id]:Click(); assert(W.opened == w, id) end
W.Fight(true); W.opened = nil; b.guild:Click(); b.friends:Click(); b.bags:Click(); assert(W.opened == nil, "no game windows in a fight"); W.Fight(false)
over("gear", true); c = card(); assert(c.foot:GetText() == ""); over("gear")
EyeKneed = { ready = true, Data = { Load = function() return true end, PlayerPos = function() return { i = 1, x = 1, y = 1 } end }, Catalog = { Get = function(_, w) return { find = function() return { { pt = {}, repBlock = "no", name = "x" }, { pt = {}, name = w } } end } end }, Go = function(_, c, m) W.opened = c.name .. m; return true end }
over("gear", true); c = card(); assert(c.foot:GetText():find("nearest repair")); b.gear:Click(); assert(W.opened == "repairguide"); b.mail:Click(); assert(W.opened == "mailguide"); EyeKneed.Catalog.Get = function() error("x") end; b.mail:Click()
-- the game's friends button: away while we are on, back when we go or when you want it
local q = QuickJoinToastButton; assert(q:GetAlpha() == 0 and not q:IsMouseEnabled()); q:SetAlpha(1); assert(q:GetAlpha() == 0); A:Set("gameFriends", true); W.Wait(0.1); assert(q:GetAlpha() == 1 and q:IsMouseEnabled()); A:Set("gameFriends", false); W.Wait(0.1); assert(q:GetAlpha() == 0); A:Set("on", false); W.Wait(0.1); assert(q:GetAlpha() == 1 and q:IsMouseEnabled()); A:Set("on", true); W.Wait(0.1); assert(q:GetAlpha() == 0)
A:Set("bar.gold", false); A:Set("bar.tools", false); W.Wait(0.1); assert(not b.gold:IsShown() and not b.copy:IsShown() and b.gear:IsShown())
--# the side bar with hidden numbers and names, and without Psst!
W.chatTypes(); W.guild = "Stinky"; C_FriendList = { GetNumFriends = function() return 1 end, GetFriendInfoByIndex = function() return { name = W.Hide("Tamsin"), level = W.Hide(60), area = W.Hide("x"), connected = true } end, ShowFriends = function() end }; C_BattleNet = { GetFriendAccountInfo = function() return { battleTag = W.Hide("a#1"), gameAccountInfo = { isOnline = true, characterName = W.Hide("x"), characterLevel = W.Hide(1), areaName = W.Hide("x"), richPresence = W.Hide("x") } } end }; BNGetNumFriends = function() return 1 end
GetMoney = function() return W.Hide(5) end; GetInventoryItemDurability = function() return W.Hide(5), W.Hide(5) end; HasNewMail = function() return W.Hide(true) end; GetNumGuildMembers = function() return W.Hide(5), W.Hide(5) end
--START
W.Wait(0.5); local b = A.view().side.b; assert(not b.whisper:IsShown()); for _, t in ipairs(A.S.list) do if t.id ~= "whisper" then W.Run(b[t.id], "OnEnter"); W.Run(b[t.id], "OnLeave") end end assert(#A.errs == 0, A.errs[1])

--# the side bar stays on the screen and leaves room for the lines, follows a new size of the game's chat, and has no clock when it is off
W.chatTypes(); ChatFrame1:ClearAllPoints(); ChatFrame1:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 35, 60); ChatFrame1:SetSize(430, 170); W.maybe.EyeKneed = 1; PsstMessenger = { UnreadMail = function() return W.unread or 0 end, ShowMessenger = function() end }
--START
W.Wait(0.3); local box = A.view(); local bar = box.side
local function E(f) local x, y = A.Spot(f); local w, h = f:GetSize(); x, y = x + UIParent:GetWidth() / 2, y + UIParent:GetHeight() / 2; return x - w / 2, x + w / 2, y - h / 2, y + h / 2 end
local function whole(what) local L, R, D, O = E(bar); assert(L >= -0.6 and R <= UIParent:GetWidth() + 0.6 and O <= UIParent:GetHeight() + 0.6, what .. " off the screen " .. L); for id, b in pairs(bar.b) do if b:IsShown() then local l, r, u, o = E(b); assert(l >= L - 0.6 and r <= R + 0.6 and u >= D - 0.6 and o <= O + 0.6, what .. " " .. id) end end end
for _, style in ipairs({ "panel", "list" }) do A:Set("style", style); for _, side in ipairs({ "left", "right", "top" }) do for _, at in ipairs({ { "BOTTOMLEFT", 35, 60 }, { "BOTTOMRIGHT", -5, 60 }, { "TOPLEFT", 0, 0 } }) do
  ChatFrame1:ClearAllPoints(); ChatFrame1:SetPoint(at[1], UIParent, at[1], at[2], at[3]); A:Set("side", side); A.OnRefresh(); W.Wait(0.05); whole(style .. side .. at[1]); assert(box.lines:GetWidth() >= 100 and box.lines:GetHeight() >= 60, style .. side .. at[1])
end end end
A:Set("style", "panel"); ChatFrame1:ClearAllPoints(); ChatFrame1:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 135, 60)
for _, side in ipairs({ "right", "top" }) do A:Set("side", side); ChatFrame1:SetSize(430, 170); W.Wait(0.3); ChatFrame1:SetSize(300, 120); for _, f in ipairs(ChatFrame1._hooks and ChatFrame1._hooks.OnSizeChanged or {}) do f(ChatFrame1) end W.Wait(0.3); whole("smaller chat " .. side) end
A:Set("follow", false); for _, style in ipairs({ "panel", "list" }) do for _, side in ipairs({ "left", "right", "top", "bottom" }) do for _, st in ipairs({ "under", "beside" }) do for _, size in ipairs({ 18, 30 }) do A:Set("style", style); A:Set("side", side); A:Set("sideStyle", st); A:Set("sideSize", size); A:Set("w", 260); A:Set("h", 100); W.Wait(0.05); local what = table.concat({ "small box", style, side, st, size }, " "); whole(what); assert(box.lines:GetWidth() >= 60 and box.lines:GetHeight() >= 30, what .. " " .. box.lines:GetWidth() .. " " .. box.lines:GetHeight()) end end end end
A:Set("fade", false); W.Wait(6); assert(A:Running() == 0, A:Running()); W.unread = 1; W.Event("CHAT_MSG_WHISPER"); W.Wait(0.5); assert(A:Running() == 1); A:Set("bar.whisper", false); W.Wait(3); assert(A:Running() == 0, "icon off"); A:Set("side", "off"); A:Set("bar.whisper", true); W.Event("CHAT_MSG_WHISPER"); W.Wait(3); assert(A:Running() == 0, "bar off")
W.player.money = 5000; W.Event("PLAYER_ENTERING_WORLD", true, false); W.player.money = 9000; W.Event("PLAYER_MONEY"); W.Event("PLAYER_ENTERING_WORLD", false, true); assert(A.sv.global.start[A.char] == 5000); W.Event("PLAYER_ENTERING_WORLD", true, false); assert(A.sv.global.start[A.char] == 9000)

--# in a narrow box the tabs give way to the side bar, with unread counts too
W.chatTypes()
--START
A:Set("follow", false); for _, k in ipairs({ "PARTY", "GUILD", "WHISPER", "LOOT" }) do W.gameChat("[x] Borin: y", k) end
for _, w in ipairs({ 260, 320, 460 }) do for _, side in ipairs({ "right", "left" }) do for _, up in ipairs({ true, false }) do A:Set("tabsUp", up); A:Set("side", side); A:Set("sideStyle", "beside"); A:Set("w", w); A:Set("h", 160); W.Wait(0.05); local box = A.view(); local last
  local function E(f) local x = A.Spot(f); return x - f:GetWidth() / 2, x + f:GetWidth() / 2 end local L, R = E(box.side); for i, t in ipairs(box.tabs) do local l, r = E(t); assert(side == "right" and r <= L + 0.6 or side == "left" and l >= R - 0.6 and r <= select(2, E(box)) + 0.6, w .. side .. i); assert(not last or l >= last - 0.6); last = r end
end end end
