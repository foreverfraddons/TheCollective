-- The people book: four sources, each person once.
local _, A = ...
local P = A.Plain
local B = { all = {}, by = {} }
A.B = B
local function low(n) return (n or ""):gsub("%-.*$", ""):lower() end
B.Low = low
local function book() local g = A.sv.global; g.people = g.people or {}; g.met = g.met or {}; g.groups = g.groups or {}; return g end
B.Book = book
-- what you told us about somebody: { star, note, nick, group, main, last, lvl }
function B.Note(key, make) local g = book(); local e = g.people[key]; if not e and make then e = {}; g.people[key] = e end return e end
function B.Edit(key, field, v) local e = B.Note(key, true); if v == "" then v = nil end e[field] = v; if not next(e) then book().people[key] = nil end A:Changed("people") end
local TOWN = {}
local TOWNS = { 1453, 1454, 1455, 1456, 1457, 1458 }                -- the six cities, by map, so every language works
local function towns() if not next(TOWN) and C_Map and C_Map.GetMapInfo then for _, id in ipairs(TOWNS) do local i = C_Map.GetMapInfo(id); if i and i.name then TOWN[i.name] = true end end end return TOWN end
function B.Doing(p)
  if p.away then return "away", "Away" elseif p.busy then return "away", "Busy" end
  if p.other then return "else", "In " .. p.other end
  if not p.place or p.place == "" then return "world", "On" end
  if towns()[p.place] then return "town", p.place end
  if p.inst then return "inst", p.place end
  return "world", p.place
end
local function person(key, name) local p = B.by[key]; if not p then p = { key = key, name = name, chars = {} }; B.by[key] = p; B.all[#B.all + 1] = p end return p end
local function char(p, c) for _, q in ipairs(p.chars) do if low(q.name) == low(c.name) then for k, v in pairs(c) do if q[k] == nil then q[k] = v end end return q end end p.chars[#p.chars + 1] = c; return c end
function B.Read()
  local g = book()
  B.all, B.by = {}, {}
  local me = low(P((UnitName("player"))))
  -- alts you put under somebody lead to that person
  local function root(n) local k, i = low(n), 0; while g.people[k] and g.people[k].main and i < 5 do k = g.people[k].main; i = i + 1 end return k end
  local charKey = {}
  if C_BattleNet and C_BattleNet.GetFriendAccountInfo and rawget(_G, "BNGetNumFriends") then
    for i = 1, (BNGetNumFriends()) or 0 do
      local f = C_BattleNet.GetFriendAccountInfo(i)
      local tag = f and P(f.battleTag)
      if tag then
        local p = person("bn:" .. tag:lower(), tag:match("^(.-)#") or tag)
        p.bn, p.src, p.bnid = tag, "Battle.net", f.bnetAccountID
        local a = f.gameAccountInfo
        if a and P(a.isOnline) then
          p.on = true; p.away, p.busy = P(f.isAFK) or P(a.isGameAFK), P(f.isDND) or P(a.isGameBusy)
          local n = P(a.characterName)
          if n and n ~= "" and P(a.clientProgram) == "WoW" and P(a.wowProjectID) == rawget(_G, "WOW_PROJECT_ID") then p.now = char(p, { name = n, class = P(a.classFilename) or B.ClassOf(P(a.className)), lvl = P(a.characterLevel), place = P(a.areaName), on = true, guid = P(a.playerGuid) }); charKey[low(n)] = p.key
          else p.other = P(a.richPresence) or "another game" end
        else p.seen = P(f.lastOnlineTime) end
      end
    end
  end
  local function add(n, src, c)
    if not n or low(n) == me then return end
    local k = charKey[low(n)] or root(n)
    local p = person(k, k == low(n) and n:gsub("%-.*$", "") or (B.Note(low(n)) or {}).name or n)
    p[src] = true; p.src = p.src or c.src; c.name = n:gsub("%-.*$", "")
    local q = char(p, c)
    if c.on then p.on = true; if not p.now or not p.now.on then p.now = q end p.away, p.busy = p.away or c.away, p.busy or c.busy elseif c.seen then p.seen = math.max(p.seen or 0, c.seen) end
  end
  if C_FriendList and C_FriendList.GetNumFriends then for i = 1, C_FriendList.GetNumFriends() do local f = C_FriendList.GetFriendInfoByIndex(i); if f then add(P(f.name), "friend", { src = "Friend", on = P(f.connected) == true, class = B.ClassOf(P(f.className)), lvl = P(f.level), place = P(f.area), away = P(f.afk), busy = P(f.dnd), guid = P(f.guid), gnote = P(f.notes) }) end end end
  if A.db.guild and IsInGuild() then
    for i = 1, GetNumGuildMembers() do local n, rank, _, lvl, _, zone, note, _, on, st, class = GetGuildRosterInfo(i); n = P(n)
      if n then local seen; if not P(on) and GetGuildRosterLastOnline then local y, m, d, h = GetGuildRosterLastOnline(i); if P(y) then seen = time() - ((y * 365 + m * 30 + d) * 24 + h) * 3600 end end add(n, "guild", { src = "Guild", on = P(on) == true, class = P(class), lvl = P(lvl), place = P(zone), rank = P(rank), away = P(st) == 1, busy = P(st) == 2, seen = seen, gnote = P(note) }) end end
  end
  if A.db.met then for k, m in pairs(g.met) do if not B.by[root(m.name)] and not charKey[k] then add(m.name, "metLately", { src = "Met", class = m.class, lvl = m.lvl, place = m.place, seen = m.t }); local p = B.by[root(m.name)]; if p then p.metAt, p.metWhere, p.metN = m.t, m.place, m.n end end end end
  for _, p in ipairs(B.all) do
    local n = B.Note(p.key) or {}
    p.now = p.now or p.chars[1]
    p.nick, p.note, p.star, p.group = n.nick, n.note, n.star, n.group
    p.class, p.lvl, p.place, p.guid = p.now and p.now.class, p.now and p.now.lvl, p.now and p.now.place, p.now and p.now.guid
    p.shown = p.nick or p.name
    p.kind, p.doing = B.Doing(p)
    -- remembered levels: "2 levels since Tuesday"
    if p.lvl and p.now and p.on and p.lvl > 0 then local e = B.Note(p.key); if e then local d = date("%Y-%m-%d"); if e.lvlDay ~= d then e.lvlWas, e.lvlWasDay = e.lvlLast, e.lvlDay; e.lvlDay = d end e.lvlLast = p.lvl; if e.lvlWas and p.lvl > e.lvlWas then p.rose, p.roseDay = p.lvl - e.lvlWas, e.lvlWasDay end end end
  end
  return B.all
end
local classes
function B.ClassOf(name) if not name then return end if not classes then classes = {}; for _, t in ipairs({ "LOCALIZED_CLASS_NAMES_MALE", "LOCALIZED_CLASS_NAMES_FEMALE" }) do for k, v in pairs(rawget(_G, t) or {}) do classes[v] = k end end end return classes[name] or (RAID_CLASS_COLORS[name:upper()] and name:upper()) or nil end
-- people from your groups, forgotten again after a while unless you starred or noted them
function B.Meet()
  if not A.db.met then return end
  local g, now = book(), time()
  for i = 1, GetNumGroupMembers() do
    local u = IsInRaid() and "raid" .. i or "party" .. i
    local n = UnitExists(u) and P((UnitName(u)))
    if n and not P(UnitIsUnit(u, "player"), false) and n ~= UNKNOWNOBJECT then local k = low(n); local m = g.met[k]; if not m then m = { name = n, n = 0, t = 0 }; g.met[k] = m end if now - m.t > 7200 then m.n = m.n + 1 end m.t = now; local _, c = UnitClass(u); m.class = P(c) or m.class; m.lvl = P(UnitLevel(u)) or m.lvl; m.place = P(GetRealZoneText()) or m.place end
  end
end
function B.Forget() local g = book(); local n = 0; for k, m in pairs(g.met) do local e = g.people[k]; if time() - (m.t or 0) > A.db.keep * 86400 and not (e and (e.star or e.note)) then g.met[k] = nil end n = n + 1 end end
local FIELDS = { "name", "nick", "note", "place", "class", "bn" }
function B.Match(p, q)
  if q == "" then return true end
  q = q:lower()
  for _, k in ipairs(FIELDS) do local s = p[k]; if type(s) == "string" and s:lower():find(q, 1, true) then return true end end
  for _, c in ipairs(p.chars) do if c.name:lower():find(q, 1, true) then return true end end
  return false
end
function B.Ago(t) if not t or t <= 0 then return "" end local d = math.max(0, time() - t); if d < 3600 then return math.max(1, math.floor(d / 60)) .. " min ago" elseif d < 86400 then return math.floor(d / 3600) .. " h ago" end return math.floor(d / 86400) .. (d < 172800 and " day ago" or " days ago") end
-- what can be done, and why not
function B.Can(p, what)
  if not p.on then return false, "not online" end
  if what == "whisper" then return true end
  if p.other then return false, "in another game" end
  if what == "join" then return not IsInGroup(), "you are in a group" end
  return true
end
function B.Do(p, what)
  local n = p.now and p.now.name
  if what == "whisper" then
    local psst = rawget(_G, "PsstMessenger")
    if type(psst) == "table" and type(psst.ShowMessenger) == "function" and n and not p.other then if pcall(psst.ShowMessenger, psst, n) then return end end
    if p.bnid and (p.other or not n) then A.UI.Whisper(A.Shown_(p), p.bnid)
    elseif n then A.UI.Whisper(n, nil, A.Shown_(p)) end
  elseif what == "invite" and n then C_PartyInfo.InviteUnit(n) elseif what == "join" and n then C_PartyInfo.RequestInviteFromUnit(n)
  elseif what == "add" and n then C_FriendList.AddFriend(n) end
end
