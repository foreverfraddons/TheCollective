-- Who needs a summon, and how it went. Asks the game first (summon status), then the other person's Convene, then looks who turned up.
local _, A = ...
local P = A.Plain
local L = { list = {}, by = {}, listening = false, times = {} }
A.L = L
L.PREFIX, L.OLD, L.SPELL, L.SHARD = "CONVENE1", "STNKSUM", 698, 6265
function L.Warlock() local _, c = UnitClass("player"); return c == "WARLOCK" end
function L.Channel() if IsInRaid() then return "RAID" elseif IsInGroup() then return "PARTY" end end
function L.Shards() return C_Item.GetItemCount(L.SHARD) end
local function units() local o, n = {}, GetNumGroupMembers(); if IsInRaid() then for i = 1, n do o[i] = "raid" .. i end else for i = 1, n - 1 do o[i] = "party" .. i end end return o end
L.Units = units
-- the whole name as the game writes it; a realm behind a dash is dropped
local function clean(n) return (n or ""):gsub("%-.*$", "") end
function L.UnitOf(name) local s = clean(name); for _, u in ipairs(units()) do local n = P((UnitName(u))); if n and clean(n) == s then return u end end end
function L.Say(text, how) local ch = how or L.Channel(); if not ch then A:Print("you're not in a group.") return false end if C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then A:Print("the game doesn't let addons write here.") return false end C_ChatInfo.SendChatMessage(text, ch); return true end
function L.Fill(t, e)
  local nx; for _, x in ipairs(L.Order()) do if x ~= e and (x.state == "waiting" or x.state == "declined") then nx = x break end end
  return (t:gsub("{name}", e and e.name or ""):gsub("{next}", nx and nx.name or "nobody"):gsub("{zone}", P(GetSubZoneText(), "") ~= "" and P(GetSubZoneText(), "") or P(GetRealZoneText(), "")))
end
local ROLEFIRST = { HEALER = 1, TANK = 1 }
-- waiting first (in the order you chose), then on the way, said no, here
local RANK = { casting = 1, waiting = 2, offered = 3, declined = 4, accepted = 5 }
function L.Order()
  local o = {}
  for i, e in ipairs(L.list) do e.i = i; o[#o + 1] = e end
  local how = A.db.first
  table.sort(o, function(a, b)
    if RANK[a.state] ~= RANK[b.state] then return RANK[a.state] < RANK[b.state] end
    if (a.top or 0) ~= (b.top or 0) then return (a.top or 0) > (b.top or 0) end
    if how == "warlock" and (a.class == "WARLOCK") ~= (b.class == "WARLOCK") then return a.class == "WARLOCK" end
    if how == "role" and (ROLEFIRST[a.role] or 0) ~= (ROLEFIRST[b.role] or 0) then return (ROLEFIRST[a.role] or 0) > (ROLEFIRST[b.role] or 0) end
    return a.i < b.i
  end)
  return o
end
function L.Count() local need, here = 0, 0; for _, e in ipairs(L.list) do if e.state == "accepted" then here = here + 1 else need = need + 1 end end return need, here end
function L.Add(name, quiet)
  name = clean(name)
  local u = L.UnitOf(name)
  if not u then return end
  local e = L.by[name]
  if not e then local _, c = UnitClass(u); e = { name = name, state = "waiting", at = GetTime(), class = P(c), role = P(UnitGroupRolesAssigned(u)) }; L.by[name] = e; L.list[#L.list + 1] = e
    if A.db.tellPlace and not quiet then local n = 0; for i, x in ipairs(L.Order()) do if x == e then n = i end end L.SayTo(name, "You are number " .. n .. " for a summon.") end
  elseif e.state == "accepted" or e.state == "declined" then e.state, e.at = "waiting", GetTime() end
  A:Fire("LIST", "added"); return e
end
function L.SayTo(name, text) if not (C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()) then C_ChatInfo.SendChatMessage(text, "WHISPER", nil, name) end end
function L.Drop(e) L.by[e.name] = nil; if L.told then L.told[e.name] = nil end for i, x in ipairs(L.list) do if x == e then table.remove(L.list, i) break end end if L.now == e then L.now = nil end A:Fire("LIST") end
function L.Set(e, s)
  if not e or e.state == s then return end
  if s == "accepted" and e.began then L.times[#L.times + 1] = GetTime() - e.began; if #L.times > 8 then table.remove(L.times, 1) end end
  e.state, e.at = s, GetTime(); A:Fire("LIST")
end
-- the extra one: how long until everybody is here, from how long the last summons really took
function L.Eta() local need = L.Count(); if need == 0 then return end local t = 45; if #L.times > 0 then t = 0; for _, x in ipairs(L.times) do t = t + x end t = t / #L.times end return need * math.max(t, 10), #L.times > 0 end
function L.Near(u) if InCombatLockdown() then return end local ok, v = pcall(CheckInteractDistance, u, 4); return ok and P(v) == true end
function L.Clickers() local n = 0; for _, u in ipairs(units()) do if L.Near(u) then n = n + 1 end end return n end

-- what somebody typed: 123, your own words when switched on, -123 to leave
function L.Heard(msg, who)
  msg, who = P(msg), P(who)
  if not L.listening or not msg or not who then return end
  if clean(who) == P((UnitName("player"))) or not L.UnitOf(who) then return end
  local t = strtrim(msg:lower())
  if t:find("^%-%s*123") then local e = L.by[clean(who)]; if e and e.state == "waiting" then L.Drop(e) end return end
  local yes = t:find("%f[%d]123%f[%D]") ~= nil
  if not yes and A.db.words then for w in (A.db.wordList .. ","):gmatch("%s*(.-)%s*,") do if w ~= "" and (t == w:lower() or t == w:lower() .. " pls" or t == w:lower() .. " please" or t == w:lower() .. " me") then yes = true end end end
  if yes then L.Add(who); return true end
end
function L.Begin(e) L.now = e; e.began = GetTime(); L.Set(e, "casting"); L.Say(L.Fill(A.db.sayNow, e)) end
local function ritual(id) id = P(id); return id == L.SPELL or id and C_Spell.GetSpellName(id) == C_Spell.GetSpellName(L.SPELL) end
function L.Cast(ok, id)
  if not ritual(id) or not L.now or L.now.state ~= "casting" then return end
  local e = L.now; L.now = nil
  if ok then local u = L.UnitOf(e.name); e.near = u and L.Near(u); L.Set(e, "offered") else L.Set(e, "waiting") end
end
-- once a second while somebody is being summoned
function L.Look()
  local busy = false
  for _, e in ipairs(L.list) do
    if e.state == "offered" or e.state == "casting" then
      busy = true
      local u = L.UnitOf(e.name)
      local s = u and C_IncomingSummon and P(C_IncomingSummon.IncomingSummonStatus(u))
      if s == 2 then L.Set(e, "accepted") elseif s == 3 then L.Set(e, "declined") elseif s == 1 and e.state == "casting" then L.Set(e, "offered")
      elseif e.state == "offered" and u and not e.near and L.Near(u) then L.Set(e, "accepted")
      elseif GetTime() - e.at > (e.state == "offered" and A.db.silence or 40) then L.Set(e, e.state == "offered" and "declined" or "waiting") end
    end
  end
  return busy
end
function L.Send(code) local ch = L.Channel(); if ch then pcall(C_ChatInfo.SendAddonMessage, L.PREFIX, code, ch) end end
function L.Got(prefix, msg, who)
  prefix, msg, who = P(prefix), P(msg), P(who)
  if (prefix ~= L.PREFIX and prefix ~= L.OLD) or not msg or not who then return end
  local e = L.by[clean(who)]
  if e then if msg == "A" then L.Set(e, "accepted") elseif msg == "D" then L.Set(e, "declined") elseif msg == "O" and (e.state == "casting" or e.state == "waiting") then e.near = false; L.Set(e, "offered") end end
  local up = msg:match("^UP:(.*)$"); if up then A:Fire("SUMMONS", clean(who), up) end
  local n, name = msg:match("^Q(%d+):(.+)$"); if n and name == P((UnitName("player"))) then A:Fire("PLACE", tonumber(n), clean(who)) end
end
