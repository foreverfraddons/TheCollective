-- Swapping names in texts. The hook goes in the first time Stage Name is switched on and costs one yes / no question per text while it is off.
local _, A = ...
local P = A.Plain
local N = { active = false }
A.N = N
-- only a real name may be looked for. An empty one would match between every two letters of every text.
function N.Good(v) return type(v) == "string" and not A.Secret(v) and #strtrim(v) > 2 and v ~= rawget(_G, "UNKNOWNOBJECT") and v ~= "Unknown" and not v:find("|", 1, true) end
local me, second, tried = nil, nil, -99
local function names()
  if not me then local v = P((UnitName("player"))); if type(v) == "string" and #v > 1 and v ~= rawget(_G, "UNKNOWNOBJECT") and v ~= "Unknown" then me = v end end
  if not second and GetTime() - tried > 5 then          -- (Forever has a second name; it can arrive late)
    tried = GetTime()
    local realm = (GetRealmName and GetRealmName() or ""):gsub("%s", "")
    local function good(v) return type(v) == "string" and not A.Secret(v) and v ~= "" and v ~= me and v:gsub("%s", "") ~= realm end
    local _, s = UnitName("player")
    if good(s) then second = s elseif C_PlayerInfo and C_PlayerInfo.GetSecondaryName then local ok, v = pcall(C_PlayerInfo.GetSecondaryName, "player"); if ok and good(v) then second = v end end
  end
  return me, second
end
N.Names = names
function N.Alias() local a = strtrim(A.db.alias); return a ~= "" and a or "Streamer" end
-- the parts for other people: the same person keeps the same part until the next login
local cast, count = {}, {}
function N.Part(name, kind) local c = cast[name]; if not c then count[kind] = (count[kind] or 0) + 1; c = kind .. " " .. count[kind]; cast[name] = c end return c end
function N.On(part)
  if not (A.db and A.db.on and A:Live() and A.db.live) then return false end
  if part == nil then return true end
  if part == "messenger" then part = "windows" end
  local v = A.db.p[part]
  return v == nil and true or v
end
-- every whole word w in t becomes r (with a realm behind a dash, if there is one)
local function swap(t, w, r, realm)
  if w == "" then return t end
  local from = 1
  for _ = 1, 40 do
    local a, z = A.Word(t, w, from)
    if not a then break end
    if realm then local _, e = t:find("^%-[^%s|:,%.!%?%]%)]+", z + 1); z = e or z end
    t = t:sub(1, a - 1) .. r .. t:sub(z + 1); from = a + #r
  end
  return t
end
function N.Text(t)
  if not N.active or type(t) ~= "string" or A.Secret(t) then return t end
  local n, s = names()
  if N.On("name") and n and (t:find(n, 1, true) or s and t:find(s, 1, true)) then
    local a = N.Alias()
    if s then t = swap(swap(t, n .. " " .. s, a), n .. "-" .. s, a) end
    t = swap(t, n, a, true)
    if s then t = swap(t, s, a) end
  end
  if N.On("alts") then for alt in pairs(A.sv.global.alts or {}) do if alt ~= n and #alt > 2 and t:find(alt, 1, true) then t = swap(t, alt, N.Part(alt, "Character")) end end end
  if N.On("bnet") and A.tags then for tag, part in pairs(A.tags) do if N.Good(tag) and t:find(tag, 1, true) then t = swap(t, tag, part) end end end
  return t
end
-- a name of somebody. The unit says whether it's you, so a hidden name works too.
function N.Name(unit, real)
  if not N.active then return real end
  if N.On("name") and (unit == "player" or unit and P(UnitIsUnit(unit, "player")) == true) then return N.Alias() end
  if N.On("others") and unit and P(UnitIsPlayer(unit)) == true and type(real) == "string" and not A.Secret(real) then
    local kind = "Player"
    if IsInGuild() and UnitIsInMyGuild and P(UnitIsInMyGuild(unit)) then kind = "Guildmate" end
    return N.Part(real, kind)
  end
  return N.Text(real)
end
local busy, hooked = false, false
local was, now = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })          -- (what stood there, and what we wrote: so leaving the stage puts it back)
local function onText(fs)
  if busy or not N.active then return end
  local ok, t = pcall(fs.GetText, fs)
  if not ok or type(t) ~= "string" or A.Secret(t) then return end
  local n = N.Text(t)
  if n ~= t then busy = true; pcall(fs.SetText, fs, n); busy = false; was[fs], now[fs] = t, n elseif now[fs] then was[fs], now[fs] = nil, nil end
end
function N.PutBack()
  busy = true
  for fs, t in pairs(was) do local ok, v = pcall(fs.GetText, fs); if ok and not A.Secret(v) and v == now[fs] then pcall(fs.SetText, fs, t) end end
  busy = false; wipe(was); wipe(now)
end
N.OnText = onText
function N.Hook()
  if hooked then return end
  hooked = true
  local m = getmetatable(UIParent:CreateFontString())
  local i = m and m.__index
  if type(i) == "table" then hooksecurefunc(i, "SetText", onText); if i.SetFormattedText then hooksecurefunc(i, "SetFormattedText", onText) end end
end
-- everything already on the screen
function N.Sweep()
  local f, n = EnumerateFrames and EnumerateFrames(), 0
  while f and n < 20000 do n = n + 1; local ok, r = pcall(function() return { f:GetRegions() } end); if ok then for _, x in ipairs(r) do if x.GetObjectType and x:GetObjectType() == "FontString" then onText(x) end end end f = EnumerateFrames(f) end
end
-- chat lines, before they are written
local BAR = "|cff5a5550" .. ("="):rep(14) .. "|r"
local function filter(_, event, msg, who, ...)
  if not N.active then return false end
  if A.Secret(msg) or A.Secret(who) then return N.On("whispers") and event:find("WHISPER") ~= nil and event ~= "CHAT_MSG_MONSTER_WHISPER" or false end      -- (can't be read: better gone than shown)
  local m, w = N.Text(msg), N.Text(who)
  if N.On("whispers") and (event == "CHAT_MSG_WHISPER" or event == "CHAT_MSG_WHISPER_INFORM" or event == "CHAT_MSG_BN_WHISPER" or event == "CHAT_MSG_BN_WHISPER_INFORM") then m = BAR end
  if m ~= msg or w ~= who then return false, m, w, ... end
  return false
end
N.Filter = filter
function N.Filters()
  if N.filtered then return end
  N.filtered = true
  local add = rawget(_G, "ChatFrameUtil") and ChatFrameUtil.AddMessageEventFilter or rawget(_G, "ChatFrame_AddMessageEventFilter")
  if not add then return end
  for e in ("SAY YELL EMOTE TEXT_EMOTE GUILD OFFICER PARTY PARTY_LEADER RAID RAID_LEADER RAID_WARNING INSTANCE_CHAT INSTANCE_CHAT_LEADER WHISPER WHISPER_INFORM BN_WHISPER BN_WHISPER_INFORM CHANNEL SYSTEM ACHIEVEMENT GUILD_ACHIEVEMENT LOOT MONSTER_SAY MONSTER_WHISPER MONSTER_EMOTE MONSTER_YELL"):gmatch("%S+") do pcall(add, "CHAT_MSG_" .. e, filter) end
end
