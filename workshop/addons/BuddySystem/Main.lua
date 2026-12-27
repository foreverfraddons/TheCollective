-- Buddy System: the window (one list, by place, address book), the small version, pop-ups, settings.
local _, A = ...
local U, B = A.UI, A.B
local P = A.Plain
local win, mini, pops, known, holdUntil, fight, summary = nil, nil, {}, nil, 0, false, {}
local GROUPCOL = { "e0a87f", "7fb8e0", "8fd18a", "e07f9d", "b79be0", "f0c060" }
local defaults = { style = "list", guild = true, met = true, keep = 30, offline = true, mini = "off", miniRows = 6, pop = "star", popOff = false, sound = false, notes = true, key = false, w = 340, h = 520, cover = false }
local looks = {}
for _, l in ipairs({ { "list", "One list", "Tall and narrow, groups fold. Fits next to the game.", 340, 520 }, { "place", "By place", "Four columns: in town, out in the world, dungeon or raid, away or elsewhere.", 860, 460 }, { "book", "Address book", "Groups at the left, people in the middle, the person's card at the right.", 760, 500 } }) do looks[#looks + 1] = { id = l[1], name = l[2], about = l[3], values = { style = l[1], w = l[4], h = l[5] } } end
local folded, chosen, groupNow, search = { offline = true }, nil, "all", ""
-- covered: nobody who watches your screen sees who it is. The same person keeps the same number
local numbers, count = {}, 0
local function covered() return A.db.cover or A.hub.stage ~= nil end
A.hub.onStage = A.hub.onStage or {}; A.hub.onStage.buddysystem = function() if A:Live() and A.Draw then A.Draw() end end
local function shown(p) if covered() then if not numbers[p.key] then count = count + 1; numbers[p.key] = count end return "Friend " .. numbers[p.key] end return p.shown end
A.Shown_ = shown
local function groupOf(p) if p.star then return "star" end if p.group and B.Book().groups[p.group] then return "g:" .. p.group end if p.bn or p.friend then return "friends" end if p.guild then return "guild" end return "met" end
local NAMES = { star = "Favourites", friends = "Friends", guild = "Guild", met = "Met lately", offline = "Not online" }
local function groups() local o = { { "star", NAMES.star, U.c.gold } }; local own = {}; for n in pairs(B.Book().groups) do own[#own + 1] = n end table.sort(own); for i, n in ipairs(own) do o[#o + 1] = { "g:" .. n, n, B.Book().groups[n].c or GROUPCOL[i % 6 + 1] } end for _, k in ipairs({ "friends", "guild", "met" }) do o[#o + 1] = { k, NAMES[k], U.c.accent } end return o end
local function sorted(list) table.sort(list, function(a, b) if (a.on and 1 or 0) ~= (b.on and 1 or 0) then return a.on == true end if a.on and (a.away and 1 or 0) ~= (b.away and 1 or 0) then return not a.away end return a.shown:lower() < b.shown:lower() end) return list end

-- ---------------------------------------------------------------- one person
local function newRow(parent)
  local r = CreateFrame("Button", nil, parent); r:SetHeight(34)
  r.bg = U.Flat(r, "chosen", 1); r.bg:SetAllPoints(); r.bg:SetAlpha(0)
  r.dot = U.Pic(r, "dot", 9, "good"); r.dot:SetPoint("LEFT", 8, 0); r.name = U.NameText(r, 13); r.name:SetPoint("TOPLEFT", 24, -4); r.name:SetWordWrap(false); r.sub = U.NameText(r, 11, "soft"); r.sub:SetPoint("BOTTOMLEFT", 24, 4); r.sub:SetPoint("RIGHT", -6, 0); r.sub:SetWordWrap(false); r.lvl = U.Text(r, 12, "soft"); r.lvl:SetPoint("TOPRIGHT", -8, -5); r.name:SetPoint("RIGHT", r.lvl, "LEFT", -4, 0); r.star = U.Pic(r, "star", 10, "gold"); r.star:SetPoint("BOTTOMRIGHT", -8, 5)
  A:Part(r, "dot", "Online sign", r.dot); A:Part(r, "name", "Name", r.name, { text = true }); A:Part(r, "sub", "What they do", r.sub, { text = true }); A:Part(r, "lvl", "Level", r.lvl, { text = true }); A:Part(r, "star", "Favourite star", r.star)
  r:RegisterForClicks("AnyUp")
  r:SetScript("OnEnter", function() r.bg:SetAlpha(0.8) end); r:SetScript("OnLeave", function() r.bg:SetAlpha(chosen and r.p and chosen == r.p.key and 1 or 0) end)
  r:SetScript("OnClick", function(_, btn) if btn == "RightButton" then A.Menu_(r, r.p) else chosen = chosen ~= r.p.key and r.p.key or (A.db.style == "book" and chosen) or nil; A.Draw() end end)
  return r
end
-- the extra one: who is in the same place as you, right now
local function near(p) if not p.on or p.other or not p.place or p.place == "" then return false end local z = A.Plain(GetRealZoneText()); return z ~= nil and z == p.place end
A.Near = near
local function fillRow(r, p)
  r.p = p
  r.dot:SetTexture(U.M .. (not p.on and "ring" or p.busy and "cross" or p.away and "diamond" or "dot")); U.Wear(r.dot, not p.on and "soft" or (p.away or p.busy) and "gold" or p.other and "7fb8e0" or "good")
  r.name:SetText(shown(p) .. (covered() and "" or p.nick and p.now and " |cffa6a6a6" .. p.now.name .. "|r" or p.now and p.bn and " |cffa6a6a6" .. p.now.name .. "|r" or "")); r.name:SetTextColor(U.Hex(p.class and U.ClassHex(p.class) or "ffffff"))
  r.sub:SetText(p.on and (near(p) and "|cfff0c060Here with you|r  " or "") .. p.doing .. (p.rose and "  |cff40ff59+" .. p.rose .. " levels|r" or "") or B.Ago(p.seen)); r.lvl:SetText(p.lvl and p.lvl > 0 and p.lvl or ""); r.star:SetShown(p.star == true); r:SetAlpha(p.on and 1 or 0.6); r.bg:SetAlpha(chosen == p.key and 1 or 0); A:Fit(r, "row")
end
function A.Menu_(owner, p)
  local o = {}
  for _, x in ipairs({ { "whisper", "Whisper" }, { "invite", "Invite" }, { "join", "Ask to join" } }) do local ok = B.Can(p, x[1]); if ok then o[#o + 1] = x end end
  if not p.friend and not p.bn then o[#o + 1] = { "add", "Add as friend" } end
  o[#o + 1] = { "star", p.star and "No longer a favourite" or "Favourite" }
  for n in pairs(B.Book().groups) do if p.group ~= n then o[#o + 1] = { "g:" .. n, "Move to " .. n } end end
  if p.group then o[#o + 1] = { "g:", "Out of " .. p.group } end
  U.Menu(owner, o, nil, function(v) if v == "star" then B.Edit(p.key, "star", not p.star or nil) elseif v:sub(1, 2) == "g:" then B.Edit(p.key, "group", v:sub(3)) else B.Do(p, v) end end)
end
-- the card of a person: who, what can be done, note, nickname, other characters
local function newCard(parent)
  local c = U.Panel(parent, "panel", "line"); c.name = U.NameText(c, 17); c.name:SetPoint("TOPLEFT", 12, -12); c.name:SetPoint("RIGHT", -12, 0); c.sub = U.NameText(c, 12, "soft"); c.sub:SetPoint("TOPLEFT", 12, -36); c.sub:SetPoint("RIGHT", -12, 0); c.why = U.Text(c, 11, "soft"); c.b = {}
  for i, x in ipairs({ { "whisper", "Whisper" }, { "invite", "Invite" }, { "join", "Ask to join" } }) do local b = U.Button(c, x[2], 84, function() B.Do(c.p, x[1]) end, 26); b:SetPoint("TOPLEFT", 12 + (i - 1) * 89, -58); b.what = x[1]; c.b[i] = b end
  c.why:SetPoint("TOPLEFT", 12, -64)
  c.nick = U.Edit(c, 100, "Nickname", function(v) B.Edit(c.p.key, "nick", strtrim(v)) end); c.nick:SetPoint("TOPLEFT", 12, -94); c.nick:SetPoint("RIGHT", -12, 0)
  c.note = U.Edit(c, 100, "A note, only for you", function(v) B.Edit(c.p.key, "note", strtrim(v)) end); c.note:SetPoint("TOPLEFT", 12, -124); c.note:SetPoint("RIGHT", -12, 0)
  c.alts = U.NameText(c, 12, "soft"); c.alts:SetPoint("TOPLEFT", 12, -158); c.alts:SetPoint("RIGHT", -12, 0); c.alts:SetWordWrap(true); c.alts:SetJustifyV("TOP")
  c.alt = U.Edit(c, 100, "Also plays... (another character)", function(v) v = strtrim(v); if v ~= "" and B.Low(v) ~= c.p.key then B.Edit(B.Low(v), "main", c.p.key); c.alt.box:SetText("") end end); c.alt:SetPoint("BOTTOMLEFT", 12, 12); c.alt:SetPoint("RIGHT", -12, 0)
  return c
end
local function fillCard(c, p)
  c:SetShown(p ~= nil); if not p then return end
  if c.key ~= p.key then c.key = p.key; c.nick.box:ClearFocus(); c.note.box:ClearFocus(); c.alt.box:SetText("") end          -- (what you were typing belonged to somebody else)
  c.p = p; c.nick:SetShown(not covered()); c.note:SetShown(not covered()); c.alt:SetShown(not covered())
  c.name:SetText(shown(p)); c.name:SetTextColor(U.Hex(p.class and U.ClassHex(p.class) or "ffffff")); c.sub:SetText((not covered() and p.now and p.now.name ~= p.shown and p.now.name .. ", " or "") .. (p.lvl and p.lvl > 0 and "level " .. p.lvl .. ", " or "") .. (p.on and p.doing or "not online " .. B.Ago(p.seen)))
  local n, why = 0, nil
  for _, b in ipairs(c.b) do local ok, w = B.Can(p, b.what); b:SetShown(ok); if ok then b:ClearAllPoints(); b:SetPoint("TOPLEFT", 12 + n * 89, -58); n = n + 1 else why = w end end
  c.why:SetShown(n == 0); c.why:SetText("Can't be reached now: " .. (why or ""))
  if not c.nick.box:HasFocus() then c.nick.box:SetText(p.nick or "") end if not c.note.box:HasFocus() then c.note.box:SetText(p.note or "") end
  local o = {}; for _, q in ipairs(p.chars) do o[#o + 1] = q.name .. (q.lvl and q.lvl > 0 and " (" .. q.lvl .. ")" or "") end
  local t = #o > 1 and "Characters: " .. table.concat(o, ", ") or ""; if p.metWhere then t = t .. (t ~= "" and "\n" or "") .. ("Last together in %s, %s. %d times in all."):format(p.metWhere, B.Ago(p.metAt), p.metN or 1) end
  if p.rose then t = t .. (t ~= "" and "\n" or "") .. "Up " .. p.rose .. " levels since " .. (p.roseDay or "") end c.alts:SetText(covered() and "" or t)
end

-- ---------------------------------------------------------------- the window
local function newWindow(parent, real)
  local f = U.Panel(parent, "bg", "line")
  f.title = U.Text(f, 15, "accent", true); f.title:SetPoint("TOPLEFT", 12, -11); f.title:SetText("Buddy System"); f.n = U.Text(f, 12, "soft"); f.n:SetPoint("LEFT", f.title, "RIGHT", 8, -1)
  f.search = U.Edit(f, 150, "Search"); f.search:SetPoint("TOPLEFT", 10, -36); f.search:SetPoint("RIGHT", -10, 0); f.search.typed = function(v) if real then search = strtrim(v or ""); A.Draw() end end
  f.cols, f.card = {}, newCard(f)
  A:Part(f, "title", "Title", f.title, { text = true }); A:Part(f, "n", "How many are on", f.n, { text = true }); A:Part(f, "search", "Search", f.search, { noSize = true })
  for i = 1, 4 do local s = U.Scroll(f); s.rows, s.heads = {}, {}; f.cols[i] = s; s:Hide() end
  return f
end
local function head(s, n) local h = s.heads[n]; if not h then h = CreateFrame("Button", nil, s.child); h:SetHeight(24); h.t = U.Text(h, 12, "accent", true); h.t:SetPoint("LEFT", 20, 0); h.a = U.Pic(h, "down", 9, "accent"); h.a:SetPoint("LEFT", 6, 0); h:SetScript("OnClick", function() if h.key then folded[h.key] = not folded[h.key]; A.Draw() end end); s.heads[n] = h end return h end
local function fillCol(s, parts)
  local y, r, k = 0, 0, 0
  for _, g in ipairs(parts) do
    if g.name then k = k + 1; local h = head(s, k); h.key = g.key; h.t:SetText(g.name .. "  |cffa6a6a6" .. g.count .. "|r"); h.t:SetTextColor(U.Hex(g.col or U.c.accent)); h.a:SetShown(g.key ~= nil); h.a:SetRotation(g.key and folded[g.key] and math.pi / 2 or 0); h:ClearAllPoints(); h:SetPoint("TOPLEFT", 0, -y); h:SetPoint("RIGHT"); h:Show(); y = y + 25 end
    if not (g.key and folded[g.key]) or search ~= "" then for _, p in ipairs(g.list) do r = r + 1; if r > 400 then break end local x = s.rows[r] or newRow(s.child); s.rows[r] = x; fillRow(x, p); x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -y); x:SetPoint("RIGHT"); x:Show(); y = y + 35 end end
  end
  for i = r + 1, #s.rows do s.rows[i]:Hide() end for i = k + 1, #s.heads do s.heads[i]:Hide() end
  s.child:SetHeight(math.max(y, 1)); s:Show(); s.Draw()
end
local function paint(f, all)
  local d = A.db
  f:SetSize(d.w, d.h)
  local on, inG, off = 0, {}, {}
  for _, p in ipairs(all) do if p.on then on = on + 1 end if B.Match(p, search) then if p.on then local g = groupOf(p); inG[g] = inG[g] or {}; table.insert(inG[g], p) elseif groupOf(p) == "met" then inG.met = inG.met or {}; table.insert(inG.met, p) else off[#off + 1] = p end end end
  f.n:SetText(on .. " on"); A:Fit(f, "win")
  local cp; for _, p in ipairs(all) do if p.key == chosen then cp = p end end
  for i = 1, 4 do f.cols[i]:ClearAllPoints(); f.cols[i]:Hide() end f.card:ClearAllPoints()
  if d.style == "place" then
    local w = (d.w - 20) / 4
    local by = { town = {}, world = {}, inst = {}, rest = {} }
    for _, l in pairs(inG) do for _, p in ipairs(l) do if p.on then local k = p.kind; table.insert(by[k] or by.rest, p) end end end
    for i, c in ipairs({ { "town", "In town" }, { "world", "Out in the world" }, { "inst", "Dungeon or raid" }, { "rest", "Away or elsewhere" } }) do local s = f.cols[i]; s:SetPoint("TOPLEFT", 10 + (i - 1) * w, -68); s:SetSize(w - 6, d.h - 78 - (cp and 230 or 0))
      local zones, order = {}, {}; for _, p in ipairs(sorted(by[c[1]])) do local z = c[1] == "rest" and "" or p.place or ""; if not zones[z] then zones[z] = {}; order[#order + 1] = z end table.insert(zones[z], p) end table.sort(order)
      local parts = { { name = c[2], count = #by[c[1]], list = {} } }; for _, z in ipairs(order) do parts[#parts + 1] = { name = z ~= "" and z or nil, col = "a6a6a6", count = #zones[z], list = zones[z] } end fillCol(s, parts) end
    f.card:SetPoint("BOTTOMLEFT", 10, 10); f.card:SetSize(300, 220); fillCard(f.card, cp)
  else
    local parts = {}
    for _, g in ipairs(groups()) do local l = inG[g[1]]; if l and #l > 0 and (d.style ~= "book" or groupNow == "all" or groupNow == g[1]) then parts[#parts + 1] = { key = g[1], name = g[2], col = g[3], count = #l, list = sorted(l) } end end
    if d.offline and #off > 0 and (d.style ~= "book" or groupNow == "all" or groupNow == "offline") then parts[#parts + 1] = { key = "offline", name = NAMES.offline, col = "a6a6a6", count = #off, list = sorted(off) } end
    if d.style == "book" then
      f.side = f.side or {}
      local gs = { { "all", "Everybody" } }; for _, g in ipairs(groups()) do gs[#gs + 1] = g end gs[#gs + 1] = { "offline", NAMES.offline }
      for i, g in ipairs(gs) do local b = f.side[i]; if not b then b = U.Button(f, "", 140, function() groupNow = b.key; if b.key ~= "all" then folded[b.key] = nil end A.Draw() end, 26); f.side[i] = b end b.key = g[1]; b.text:SetText(g[2]); b:Mark(groupNow == g[1]); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 10, -70 - (i - 1) * 30); b:Show() end for i = #gs + 1, #f.side do f.side[i]:Hide() end
      f.cols[1]:SetPoint("TOPLEFT", 158, -68); f.cols[1]:SetPoint("BOTTOMRIGHT", -296, 10); f.card:SetPoint("TOPRIGHT", -10, -70); f.card:SetSize(280, 300); fillCard(f.card, cp or (parts[1] and parts[1].list[1]))
    else local ch = cp and 226 or 0; f.cols[1]:SetPoint("TOPLEFT", 8, -68); f.cols[1]:SetPoint("BOTTOMRIGHT", -6, 10 + ch); f.card:SetPoint("BOTTOMLEFT", 8, 8); f.card:SetPoint("BOTTOMRIGHT", -8, 8); f.card:SetHeight(218); fillCard(f.card, cp) end
    fillCol(f.cols[1], parts)
  end
  if d.style ~= "book" and f.side then for _, b in ipairs(f.side) do b:Hide() end end
end
function A.Draw() if win and win:IsShown() then paint(win, B.all) end if A.redraw then A.Try(A.redraw) end end
function A.Open(on)
  if on == nil then on = not (win and win:IsShown()) end
  if on and not A:Live() then A:Print("switch it on first.") return end
  if on and not win then
    win = newWindow(UIParent, true); win:SetFrameStrata("HIGH"); win:EnableMouse(true); win:SetToplevel(true); _G.BuddySystemList = win; table.insert(UISpecialFrames, "BuddySystemList")
    local x = U.Button(win, "", 24, function() A.Open(false) end, 22); x:SetPoint("TOPRIGHT", -8, -8); U.Pic(x, "cross", 10, "button"):SetPoint("CENTER")
    local a = U.Button(win, "Add", 50, function() StaticPopup_Show("ADD_FRIEND") end, 22); a:SetPoint("RIGHT", x, "LEFT", -5, 0)
    A:Piece("window", win, "Buddy System", 560, 60, { size = "w", on = function() return win:IsShown() end }); win:Hide()
  end
  if win then win:SetShown(on); if on then if C_FriendList and C_FriendList.ShowFriends then C_FriendList.ShowFriends() end if IsInGuild() and C_GuildInfo and C_GuildInfo.GuildRoster then C_GuildInfo.GuildRoster() end B.Read(); A.Draw() end end
end
A.ShelfClick = function() A.Open() end

-- ---------------------------------------------------------------- the small version: short list, faces or one line
local function drawMini()
  local d = A.db
  if d.mini == "off" and not (A.arranging and mini) then if mini then mini:Hide() end return end
  if d.mini == "off" then return end
  if not mini then
    mini = CreateFrame("Button", nil, UIParent); mini:SetFrameStrata("LOW"); mini.bg = U.Round(mini, "bg", 0.7); mini.bg:SetAllPoints(); mini.t = {}; mini.f = {}; mini:SetSize(170, 40); mini:SetScript("OnClick", function() A.Open() end)
    A:Piece("mini", mini, "Friends, small", 850, 120, { on = function() return A.db.mini ~= "off" end })
  end
  local l = {}
  for _, p in ipairs(B.all) do if p.on and (p.star or p.friend or p.bn) then l[#l + 1] = p end end
  table.sort(l, function(a, b) if (a.star and 1 or 0) ~= (b.star and 1 or 0) then return a.star == true end return a.shown:lower() < b.shown:lower() end)
  local n = math.min(#l, d.mini == "line" and 0 or d.miniRows)
  for i = 1, math.max(n, #mini.t, #mini.f) do
    local t, f = mini.t[i], mini.f[i]
    if d.mini == "list" and i <= n then if not t then t = U.NameText(mini, 12); mini.t[i] = t end t:ClearAllPoints(); t:SetPoint("TOPLEFT", 10, -6 - (i - 1) * 17); t:SetPoint("RIGHT", -8, 0); t:SetWordWrap(false); t:SetText(shown(l[i]) .. "  |cffa6a6a6" .. l[i].doing .. "|r"); t:SetTextColor(U.Hex(l[i].class and U.ClassHex(l[i].class) or "ffffff")); t:Show() elseif t then t:Hide() end
    if d.mini == "faces" and i <= n then if not f then f = CreateFrame("Frame", nil, mini); f:SetSize(26, 26); f.b = U.Pic(f, "dot", 26, "text"); f.b:SetPoint("CENTER"); f.t = U.NameText(f, 13, "bg"); f.t:SetPoint("CENTER"); mini.f[i] = f end f:ClearAllPoints(); f:SetPoint("LEFT", 6 + (i - 1) * 30, 0); f.b:SetVertexColor(U.Hex(l[i].class and U.ClassHex(l[i].class) or "c0c0c0")); f.t:SetText(shown(l[i]):match("^[%z\1-\127\194-\244][\128-\191]*") or "?"); f:Show() elseif f then f:Hide() end
  end
  mini.one = mini.one or U.WorldText(mini, 13); mini.one:SetPoint("CENTER"); mini.one:SetShown(d.mini == "line" or n == 0); mini.one:SetText(#l .. (#l == 1 and " friend on" or " friends on"))
  mini:SetSize(d.mini == "faces" and math.max(n * 30 + 10, 100) or d.mini == "line" and 110 or 210, d.mini == "list" and math.max(n, 1) * 17 + 12 or d.mini == "faces" and 36 or 24)
  mini:Show(); mini:SetAlpha(fight and 0.3 or 1)
end
-- ---------------------------------------------------------------- pop-ups: several at once become one, and none in a fight
local queue, waiting = {}, false
local function pop(text, p)
  local f = pops[1]
  if not f then f = U.Panel(UIParent, "bg", "accent", 0.95); pops[1] = f; f:SetSize(290, 54); f:SetFrameStrata("DIALOG"); f:EnableMouse(true); f.t = U.NameText(f, 13); f.t:SetPoint("TOPLEFT", 12, -9); f.t:SetPoint("RIGHT", -10, 0); f.t:SetWordWrap(true); f.b = U.Button(f, "Whisper", 76, function() if f.p then B.Do(f.p, "whisper"); f:Hide() end end, 20); f.b:SetPoint("BOTTOMRIGHT", -8, 7); A:Piece("pop", f, "Friend pop-up", 760, 40, { on = function() return A.db.pop ~= "none" end }) end
  f.t:SetText(text); f.p = p; f.b:SetShown(p ~= nil); f:Show(); f.stamp = GetTime(); local s = f.stamp
  C_Timer.After(6, function() if f.stamp == s and not A.arranging then f:Hide() end end)
  if A.db.sound then PlaySound(SOUNDKIT and SOUNDKIT.UI_BNET_TOAST or 18019, "SFX") end
end
local function flush()
  waiting = false
  if #queue == 0 or InCombatLockdown() then return end
  if #queue == 1 then local q = queue[1]; pop(shown(q[1]) .. (q[2] and " is on" or " went off") .. (q[2] and q[1].doing and q[1].doing ~= "On" and ", " .. q[1].doing or ""), q[2] and q[1] or nil)
  else local on, off = {}, 0; for _, q in ipairs(queue) do if q[2] then on[#on + 1] = shown(q[1]) else off = off + 1 end end local t = #on > 0 and table.concat(on, ", ", 1, math.min(#on, 4)) .. (#on > 4 and " and " .. #on - 4 .. " more" or "") .. " are on" or ""; if off > 0 then t = t .. (t ~= "" and ", " or "") .. off .. " went off" end pop(t) end
  wipe(queue)
end
local function news()
  local now = {}
  for _, p in ipairs(B.all) do if p.on then now[p.key] = p end end
  if known and GetTime() > holdUntil then
    local how = A.db.pop
    local function care(p) return how == "all" and (p.friend or p.bn or p.star) or how == "guild" and (p.friend or p.bn or p.guild) or how == "star" and p.star end
    for k, p in pairs(now) do if not known[k] and care(p) then queue[#queue + 1] = { p, true } end end
    if A.db.popOff then for k, p in pairs(known) do if not now[k] and care(p) then queue[#queue + 1] = { p, false } end end end
    if #queue > 0 and not waiting and not fight then waiting = true; C_Timer.After(1.5, flush) end
  end
  known = now
end
local later
local function again() if later then return end later = true; C_Timer.After(0.4, function() later = nil; if not A:Live() then return end B.Read(); news(); drawMini(); A.Draw() end) end
function A.OnRefresh() B.Read(); drawMini(); A.Draw() end
function A.OnOn() holdUntil = GetTime() + 12; known = nil; B.Forget(); if C_FriendList and C_FriendList.ShowFriends then C_FriendList.ShowFriends() end end
function A.OnOff() if win then win:Hide() end if mini then mini:Hide() end if pops[1] then pops[1]:Hide() end wipe(queue) end
function A.OnArrange(on) drawMini(); if on then pop("Tamsin is on, Ironforge") elseif pops[1] then pops[1]:Hide() end end
for _, e in ipairs({ "FRIENDLIST_UPDATE", "BN_FRIEND_INFO_CHANGED", "BN_FRIEND_ACCOUNT_ONLINE", "BN_FRIEND_ACCOUNT_OFFLINE", "GUILD_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE" }) do A:On(e, again) end
A:On("GROUP_ROSTER_UPDATE", function() C_Timer.After(2, function() if A:Live() then B.Meet(); again() end end) end)
A:On("PLAYER_REGEN_DISABLED", function() fight = true; if mini and mini:IsShown() then mini:SetAlpha(0.3) end end)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; if mini then mini:SetAlpha(1) end if #queue > 0 then C_Timer.After(2, flush) end end)
A.view = function() return win, mini, pops[1] end

-- ---------------------------------------------------------------- settings
local function example()
  local function p(n, c, l, place, x) local o = { key = n:lower(), name = n, shown = n, class = c, lvl = l, place = place, on = place ~= nil, chars = { { name = n, lvl = l } }, now = { name = n }, friend = true, seen = time() - 90000 }; for k, v in pairs(x or {}) do o[k] = v end o.kind, o.doing = o.kind or "world", o.doing or place or "" return o end
  return { p("Tamsin", "PRIEST", 41, "Ironforge", { star = true, kind = "town" }), p("Borin", "WARRIOR", 44, "Wetlands", { star = true, rose = 2 }), p("Oswin", "HUNTER", 38, "Stormwind", { kind = "town" }), p("Elspeth", "MAGE", 60, "Molten Core", { kind = "inst" }), p("Garrick", "ROGUE", 29, "Duskwood", { away = true, kind = "away", doing = "Away" }), p("Wren", "DRUID", 52), p("Hollis", "WARLOCK", 33, "Ashenvale", { friend = false, guild = true }) }
end
local function preview(box)
  local f = newWindow(box, false); f:EnableMouse(false); f:SetPoint("TOP", 0, -8)
  local function go() local s = search; search = ""; local h = A.db.h; paint(f, example()); search = s; f:SetScale(math.min(0.62, ((box:GetWidth() or 700) - 20) / f:GetWidth())) end
  return go
end
local function ownGroups(row)
  local r = { b = {} }
  local e = U.Edit(row, 260, "A new group, then Enter", function(v) v = strtrim(v):sub(1, 24); local g = B.Book().groups; if v ~= "" and not g[v] then local n = 0; for _ in pairs(g) do n = n + 1 end g[v] = { c = GROUPCOL[n % 6 + 1] }; A:Changed("groups") end end); e:SetPoint("TOPLEFT", 14, -6)
  function r:Read() e.box:SetText(""); local n = 0; local o = {}; for k in pairs(B.Book().groups) do o[#o + 1] = k end table.sort(o)
    for i, k in ipairs(o) do n = i; local x = r.b[i]; if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(28); x.s = U.Swatch(x, function() local g = B.Book().groups[x.k]; return g and g.c end, function(v) local g = B.Book().groups[x.k]; if g then g.c = v; A.Draw() end end); x.s:SetPoint("LEFT", 14, 0); x.t = U.NameText(x, 13); x.t:SetPoint("LEFT", 70, 0); x.d = U.Button(x, "Delete", 80, function() B.Book().groups[x.k] = nil; A:Changed("groups") end, 24); x.d:SetPoint("RIGHT", -14, 0); r.b[i] = x end x.k = k; x.t:SetText(k); x.s:Read(); x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -38 - (i - 1) * 30); x:SetPoint("RIGHT"); x:Show() end
    for i = n + 1, #r.b do r.b[i]:Hide() end r.h = 44 + n * 30 end
  function r:Height() r:Read(); return r.h end
  return r
end
local pages = {
  { name = "The window", { "button", function() A.Open(true) end, "Open the friends window", "Open" }, { "choice", "style", "Look", { { "list", "One list" }, { "place", "By place" }, { "book", "Address book" } } }, { "slider", "w", "Width", 280, 1100, 10 }, { "slider", "h", "Height", 320, 900, 10 }, { "toggle", "guild", "Guildmates" }, { "toggle", "offline", "People who aren't online" }, { "toggle", "cover", "Cover names", hint = "Stage Name does this by itself while you stream." }, { "head", "Your own groups" }, { "custom", 44, ownGroups } },
  { name = "Met lately", { "toggle", "met", "Remember people from your groups", hint = "With where and when. Only on your computer." }, { "slider", "keep", "Forget them after", 3, 120, 1, function(v) return v .. " days" end, hint = "Never the ones you starred or wrote a note about." }, { "button", function() wipe(B.Book().met); A:Changed("met") end, "Forget everybody I met", "Forget" } },
  { name = "Small and pop-ups", { "choice", "mini", "Always on the screen", { { "off", "Nothing" }, { "list", "A short list" }, { "faces", "Faces" }, { "line", "One line" } } }, { "slider", "miniRows", "People in it", 2, 15, 1, show = function() return A.db.mini == "list" or A.db.mini == "faces" end }, { "head", "Tell me when somebody comes on" }, { "choice", "pop", "Who", { { "star", "Favourites" }, { "all", "All friends" }, { "guild", "Friends and guild" }, { "none", "Nobody" } }, hint = "Never in a fight, and several at once become one." }, { "toggle", "popOff", "Also when they go" }, { "toggle", "sound", "With a sound" } },
}
local editor = { grip = function(k, id) return id == "*" and k == "win" and { w = "w", h = "h" } or nil end, parts = function(k) return k == "row" and { dot = { "offline" }, name = { "cover" } } or { n = { "guild", "offline" }, title = { "style" } } end, kinds = { { "row", "A friend" }, { "win", "The window" } }, make = function(h, k) local f = k == "row" and newRow(h) or newWindow(h, false); f:SetPoint("CENTER"); return f end, size = function(k) if k == "row" then return 300, 34 end return A.db.w, A.db.h end,
  draw = function(f, k) if k == "win" then local s = search; search = ""; paint(f, example()); search = s; return end f:SetWidth(300); local p; for _, x in ipairs(example()) do if x.on and not p then p = x end end; p = p or example()[1]; local was = p.star; p.star = true; fillRow(f, p); p.star = was end,
  rows = function() return { { "choice", "style", "Look", { { "list", "One list" }, { "place", "By place" }, { "book", "Address book" } } }, { "slider", "w", "Width", 280, 1100, 10 }, { "slider", "h", "Height", 320, 900, 10 } } end }
A:Setup({ editor = editor, name = "Buddy System", slug = "buddysystem", rev = 4, version = "0.3.1", slash = { "buddy", "buddysystem" }, words = "list", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 220, command = function(w) if w == "list" then A.Open(); return true end end })
