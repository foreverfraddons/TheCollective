-- Lines. They come from what the game itself writes into its chat windows (after every filter, so Lexicon and Stage Name are already in them).
-- The game's windows, tabs and typing box are never touched by code of ours; we only listen.
local _, A = ...
local P = A.Plain
local L = { all = {}, max = 2000 }
A.L = L
-- which channel a line belongs to: the game hands over a number, its own table says which
local GROUP = { SAY = "say", YELL = "say", EMOTE = "say", TEXT_EMOTE = "say", MONSTER_SAY = "say", MONSTER_YELL = "say", MONSTER_EMOTE = "say", MONSTER_WHISPER = "say", MONSTER_PARTY = "say", RAID_BOSS_EMOTE = "say", PARTY = "party", PARTY_LEADER = "party", RAID = "party", RAID_LEADER = "party", RAID_WARNING = "party", INSTANCE_CHAT = "party", INSTANCE_CHAT_LEADER = "party", BATTLEGROUND = "party", BATTLEGROUND_LEADER = "party",
  GUILD = "guild", OFFICER = "guild", GUILD_ACHIEVEMENT = "guild", WHISPER = "whisper", WHISPER_INFORM = "whisper", BN_WHISPER = "whisper", BN_WHISPER_INFORM = "whisper", AFK = "whisper", DND = "whisper", LOOT = "loot", MONEY = "loot", CURRENCY = "loot", COMBAT_XP_GAIN = "loot", COMBAT_HONOR_GAIN = "loot", COMBAT_FACTION_CHANGE = "loot", SKILL = "loot", TRADESKILLS = "loot", OPENING = "loot" }
L.GROUPS = { { "say", "Say and yell" }, { "party", "Party and raid" }, { "guild", "Guild" }, { "whisper", "Whispers" }, { "channel", "Channels" }, { "loot", "Loot, money, experience" }, { "system", "Everything else" } }
local ids
local function kind(id)
  id = P(id)
  if not ids then ids = {}; for t, i in pairs(rawget(_G, "ChatTypeInfo") or {}) do if type(i) == "table" and i.id then ids[i.id] = t end end end
  local t = id and ids[id]
  if not t then return "system" end
  return GROUP[t] or t:find("^CHANNEL") and "channel" or "system", t
end
L.Kind = kind
-- small changes to a text we can read: short channel names, links you can click
local function first(n) return n:match("^%s*%d*%.?%s*([%z\1-\127\194-\244][\128-\191]*)") or n end
function L.Polish(t, d)
  if d.short ~= "full" then t = t:gsub("(|Hchannel:[^|]*|h%[)([^%]]*)(%]|h)", function(a, n, c) if n:find("^%d+%. ") then n = d.short == "one" and (n:match("^(%d+)")) or n:gsub("%s%-.*$", "") elseif d.short == "one" then n = first(n) end return a .. n .. c end) end
  if d.links and not t:find("|Haddon:BlahBlah", 1, true) then t = t:gsub("(%f[%w][Hh][Tt][Tt][Pp][Ss]?://[^%s|%]%)]+)", "|cff7fb8e0|Haddon:BlahBlah:%1|h[%1]|h|r"); if not t:find("|Haddon:BlahBlah", 1, true) then t = t:gsub("(%f[%w]www%.[^%s|%]%)]+)", function(u) return "|cff7fb8e0|Haddon:BlahBlah:" .. u .. "|h[" .. u .. "]|h|r" end) end end
  return t
end
function L.Clean(t) return (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", ""):gsub("|K.-|k", "?"):gsub("||", "|")) end
-- the game can put its own time in front of a line: we have ours
function L.NoTime(t) return (t:gsub("^%[?%d%d?:%d%d[:%d]*%s?[AaPp]?[Mm]?%]?%s+", "", 1)) end
local function gameTime() local v = C_CVar.GetCVar("showTimestamps"); return v ~= nil and v ~= "" and v ~= "none" end
local last = {}
-- one line from the game. Hidden text goes on unread; it can only be shown.
function L.Take(text, r, g, b, id, from)
  if text == nil then return end
  local hidden = A.Secret(text)
  local now = GetTime()
  
  -- (a hidden line can't be compared: then its kind, from another window at the same moment, has to do)
  local mark = hidden and "?" .. tostring(P(id)) or text
  if last.at ~= now then wipe(last); last.at = now end
  if last[mark] and last[mark] ~= from then return end last[mark] = from      -- (the same line in two of the game's windows)
  local k, t = kind(id)
  -- (a whisper window that is used again gets the old talk written into it once more: we have that already)
  if (from or 0) > 10 and not hidden and k == "whisper" then for i = #L.all, math.max(1, #L.all - 400), -1 do if L.all[i].raw == text then return end end end
  local e = { t = time(), k = k, r = P(r, 1), g = P(g, 1), b = P(b, 1), hidden = hidden or nil, text = hidden and text or L.Polish(gameTime() and L.NoTime(text) or text, A.db), type = t, raw = not hidden and k == "whisper" and text or nil }
  if not hidden and k ~= "loot" and t ~= "WHISPER_INFORM" and t ~= "BN_WHISPER_INFORM" then e.hit = L.Hit(text) end
  L.all[#L.all + 1] = e
  if #L.all > L.max + 200 then local n = {}; for i = 201, #L.all do n[#n + 1] = L.all[i] end L.all = n end
  A:Fire("LINE", e)
end
-- your name and your own words
function L.Hit(text)
  local d = A.db
  if not d.alert then return end
  local body = L.Clean(text):lower():gsub("^%[?%d+:%d+[:%d]*%s*[ap]?m?%]?%s*", "")          -- (without the game's own time in front)
  local said = body:match("^[^:]*:%s*(.*)$") or ""
  local me = P((UnitName("player")))
  if me and A.Word(said, me:lower()) then local who = body:match("^[^:]*"); if not who:find(me:lower(), 1, true) then return true end end
  for w in (d.words .. ","):gmatch("%s*(.-)%s*,") do if #w > 1 and said:find(w:lower(), 1, true) then return true end end
end
-- loot and money, folded: collected while they keep coming, one line afterwards
local fold = nil
local ownPats
function L.Own(t)
  if not ownPats then ownPats = {}; for _, k in ipairs({ "LOOT_ITEM_SELF", "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_CREATED_SELF" }) do local s = rawget(_G, k); if type(s) == "string" then ownPats[#ownPats + 1] = s:match("^(.-)%%") end end end
  if #ownPats == 0 then return true end
  for _, p in ipairs(ownPats) do if p ~= "" and t:sub(1, #p) == p then return true end end
  return false
end
function L.Fold(e)
  if e.hidden then return false end
  local t = L.Clean(e.text)
  if e.type == "LOOT" and not L.Own(t) then return false end
  fold = fold or { items = 0, copper = 0, other = 0 }
  if e.type == "MONEY" then local G, S, C = rawget(_G, "GOLD_AMOUNT"), rawget(_G, "SILVER_AMOUNT"), rawget(_G, "COPPER_AMOUNT"); local function n(p) return p and tonumber(t:match((p:gsub("%%d", "(%%d+)")))) or 0 end fold.copper = fold.copper + n(G) * 10000 + n(S) * 100 + n(C)
  elseif e.type == "LOOT" then fold.items = fold.items + (tonumber(t:match("x(%d+)%.?$")) or 1) else fold.other = fold.other + 1 end
  fold.last = GetTime(); fold.t = e.t
  return true
end
function L.FoldText(f)
  local o = {}
  if f.items > 0 then o[#o + 1] = f.items .. (f.items == 1 and " item" or " items") end if f.copper > 0 then o[#o + 1] = A.UI.Money(f.copper) end if f.other > 0 then o[#o + 1] = f.other .. " more" end
  return "|cffa6a6a6Loot and money:|r " .. table.concat(o, ", ") .. "  |cffe0a87f|Haddon:BlahBlah:loot|h[Show]|h|r"
end
function L.TakeFold(now) if fold and (now or GetTime() - fold.last > 4) then local f = fold; fold = nil; return f end end
function L.Folding() return fold ~= nil end
-- history over a reload: whispers only when you say so, hidden lines never
function L.Save()
  local o, d = {}, A.db
  for i = math.max(1, #L.all - d.keep + 1), #L.all do local e = L.all[i]; if not e.hidden and (e.k ~= "whisper" or d.keepWhispers) then o[#o + 1] = { e.t, e.k, e.text, math.floor(e.r * 255), math.floor(e.g * 255), math.floor(e.b * 255) } end end
  local h = A.sv.global.hist or {}; h[A.char] = d.keep > 0 and o or nil; A.sv.global.hist = h
end
function L.Load() local h = A.sv.global.hist and A.sv.global.hist[A.char]; for _, e in ipairs(type(h) == "table" and h or {}) do if type(e) == "table" and type(e[3]) == "string" then L.all[#L.all + 1] = { t = tonumber(e[1]) or 0, k = e[2], text = e[2] ~= "system" and L.NoTime(e[3]) or e[3], r = (e[4] or 255) / 255, g = (e[5] or 255) / 255, b = (e[6] or 255) / 255, old = true } end end end
