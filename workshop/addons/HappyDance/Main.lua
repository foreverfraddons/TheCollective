-- Happy Dance: which moments count, waiting for the end of a fight, one show for everything that waited, and the memory book.
local _, A = ...
local U, S = A.UI, A.Stage
local stage, clock, waiting = nil, nil, {}
-- in order of importance
local MOMENTS = {
  { "boss", "A boss falls", "little" }, { "level", "Level up", "little" }, { "exalted", "Exalted with a faction", "off" },
  { "loot", "A good drop", "nod" }, { "bg", "Battleground won", "off" }, { "skill", "A skill at 300", "off" },
}
local KINDS = { { "off", "Nothing" }, { "nod", "Quiet nod" }, { "little", "Little show" }, { "party", "Full party" } }
local SECONDS = { nod = 4, little = 6, party = 8 }
local SOUNDS = { { "none", "No sound" }, { "chime", "Chime" }, { "fanfare", "Fanfare" }, { "silly", "Silly" } }
local KIT = { chime = "UI_EPICLOOT_TOAST", fanfare = "UI_WARFORGED_ITEM_LOOT_TOAST", silly = "UI_BONUS_LOOT_ROLL_END" }
local JOKES = { boss = "It had a family", level = "You are older now", exalted = "They like you", loot = "It is shiny", bg = "We did that", skill = "Look, no hands" }

local defaults = { on = false, calm = false, wait = 2, raids = false, paper = "some", light = 0.8, corner = "RIGHT", dancer = true, jokes = true, quality = 4, bosses = "every", levels = "every", length = 1, sound = "none", book = true, m = {} }
for _, m in ipairs(MOMENTS) do defaults.m[m[1]] = m[3] end
local function all(kind) return { ["m.boss"] = kind, ["m.level"] = kind, ["m.loot"] = kind, ["m.exalted"] = kind, ["m.bg"] = kind, ["m.skill"] = kind } end
local mix = { ["m.boss"] = "little", ["m.level"] = "party", ["m.loot"] = "nod", ["m.exalted"] = "party", ["m.bg"] = "little", ["m.skill"] = "nod" }
local looks = {
  { id = "start", name = "To begin with", about = "Bosses and levels get a little show, a good drop a nod.", values = { ["m.boss"] = "little", ["m.level"] = "little", ["m.loot"] = "nod", ["m.exalted"] = "off", ["m.bg"] = "off", ["m.skill"] = "off" } },
  { id = "nod", name = "Quiet nod", about = "A copper line, the name of what you got, a few sparks.", values = all("nod") },
  { id = "little", name = "Little show", about = "A banner drops, confetti at the sides, your character dances in a corner.", values = all("little") },
  { id = "party", name = "Full party", about = "Hopping letters, a mirror ball, and what you won grows legs.", values = all("party") },
  { id = "all", name = "All three", about = "Big moments get the party, small ones a nod.", values = mix },
}

local function char() local c = A.sv.global.chars or {}; A.sv.global.chars = c; c[A.char] = c[A.char] or { bosses = {}, exalted = {}, day = {}, book = {} }; return c[A.char] end
local function options(kind) local d = A.db; return { calm = d.calm, paper = d.paper, light = d.light, corner = d.corner, dancer = d.dancer, seconds = SECONDS[kind] * d.length } end
local function finish() clock = A:Stop(clock); if stage then S.End(stage) end end
local function run()
  if #waiting == 0 or InCombatLockdown() then return end
  table.sort(waiting, function(a, b) return a.rank < b.rank end)
  local top = waiting[1]
  local also = {}
  for i = 2, math.min(#waiting, 4) do also[#also + 1] = waiting[i].title end
  local what = { kind = top.kind, title = top.title, icon = top.icon, joke = A.db.jokes and top.joke or nil, sub = (top.kind == "party" and A.db.jokes and top.joke and top.title .. (top.sub and "  " or "") or "") .. (top.sub or "") }
  if #also > 0 then what.sub = "Also: " .. table.concat(also, ", ") end
  wipe(waiting)
  if not stage then stage = S.New(UIParent); stage:SetFrameStrata("LOW"); A:Piece("banner", stage.banner, "Happy Dance banner", 0, 330) end
  A:Place("banner")
  S.Play(stage, what, options(what.kind))
  if A.db.sound ~= "none" then local id = SOUNDKIT and SOUNDKIT[KIT[A.db.sound]]; if id then PlaySound(id, "SFX") end end
  clock = A:Stop(clock)
  clock = A:Every(0.2, function() if stage.till and GetTime() >= stage.till then stage.till = nil; clock = A:Stop(clock); stage.fadeOut:Play(); C_Timer.After(0.7, function() if not stage.till then S.End(stage) end end) end end)
end
A.RunShow = run
-- something good happened
function A.Moment(id, title, sub, icon, test)
  local rank
  for i, m in ipairs(MOMENTS) do if m[1] == id then rank = i end end
  if A.db.book and not test then
    local b = char().book
    b[#b + 1] = { t = time(), id = id, title = title, zone = A.Plain(GetRealZoneText(), ""), lvl = A.Plain(UnitLevel("player"), 0) }
    while #b > 200 do table.remove(b, 1) end
    A:Changed("book")
  end
  local kind = A.db.m[id]
  if kind == "off" and not test then return end
  if IsInRaid() and not A.db.raids and not test then return end
  if #waiting < 12 then waiting[#waiting + 1] = { rank = rank, kind = test or kind, title = title, sub = sub, icon = icon, joke = JOKES[id] } end
  if not InCombatLockdown() then C_Timer.After(test and 0 or A.db.wait, function() if A:Live() then run() end end) end
end
function A.OnOff() wipe(waiting); finish() end
function A.OnArrange(on)
  if on and not stage then A.Moment("level", "Level 40", nil, nil, "little"); run() end
  if stage then clock = A:Stop(clock); if on then S.Play(stage, { kind = "little", title = "Your banner" }, options("little")); stage.till = nil else S.End(stage) end end
end
A:On("PLAYER_REGEN_DISABLED", finish)                         -- (a fight ends the show at once)
A:On("PLAYER_REGEN_ENABLED", function() if #waiting > 0 then C_Timer.After(A.db.wait, function() if A:Live() then run() end end) end end)

-- ---------------------------------------------------------------- the moments
A:On("ENCOUNTER_END", function(id, name, _, _, won)
  if A.Plain(won) ~= 1 or not A.Plain(name) then return end
  local c, day = char(), date("%Y-%m-%d")
  local first = not c.bosses[id]
  local today = c.day[id] ~= day
  c.bosses[id] = (c.bosses[id] or 0) + 1
  c.day[id] = day
  if A.db.bosses == "first" and not first or A.db.bosses == "day" and not today then return end
  A.Moment("boss", name, first and "The first time you beat it" or ("Beaten %d times"):format(c.bosses[id]))
end)
A:On("PLAYER_LEVEL_UP", function(level)
  if A.db.levels == "ten" and level % 10 ~= 0 or A.db.levels == "last" and level < 60 then return end
  A.Moment("level", "Level " .. level)
end)
local patterns
local function pattern(s) return s and "^" .. s:gsub("%%%d?%$?s", "\1"):gsub("%%%d?%$?d", "\2"):gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"):gsub("\1", "(.+)"):gsub("\2", "%%d+") end
A.Pattern = pattern
A:On("CHAT_MSG_LOOT", function(msg)
  msg = A.Plain(msg)
  if not msg then return end
  if not patterns then patterns = {}; for _, k in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF" }) do patterns[#patterns + 1] = pattern(rawget(_G, k)) end end
  for _, p in ipairs(patterns) do
    local link = msg:match(p)
    local id = link and tonumber(link:match("item:(%d+)"))
    if id then
      local q = C_Item.GetItemQualityByID(id)
      if q and q >= A.db.quality then A.Moment("loot", link:match("%[(.-)%]") or C_Item.GetItemNameByID(id) or "Something good", nil, C_Item.GetItemIconByID(id)) end
      return
    end
  end
end)
-- standings: remembered per character, so the first look never celebrates old ones
local function standings(quiet)
  if not (C_Reputation and C_Reputation.GetNumFactions and C_Reputation.GetFactionDataByIndex) then return end
  local c = char()
  for i = 1, C_Reputation.GetNumFactions() do
    local f = C_Reputation.GetFactionDataByIndex(i)
    if f and f.factionID and f.factionID > 0 and A.Plain(f.reaction, 0) >= 8 and not c.exalted[f.factionID] then
      c.exalted[f.factionID] = true
      if not quiet and c.looked then A.Moment("exalted", f.name) end
    end
  end
  c.looked = true
end
A:On("PLAYER_ENTERING_WORLD", function() standings(true) end)
function A.OnOn() standings(true) end
A:On("UPDATE_FACTION", function() if not InCombatLockdown() then standings() end end)
A:On("CHAT_MSG_SKILL", function(msg)
  msg = A.Plain(msg)
  local p = msg and rawget(_G, "SKILL_RANK_UP")
  if not p then return end
  local name = msg:match((pattern(p):gsub("%%d%+", "300")))
  if name then A.Moment("skill", name, "300 of 300") end
end)
A:On("PVP_MATCH_COMPLETE", function(winner)
  local mine = UnitFactionGroup("player") == "Horde" and 0 or 1
  if A.Plain(winner) == mine then A.Moment("bg", "Victory", A.Plain(GetRealZoneText())) end
end)

-- ---------------------------------------------------------------- settings
local pic
local function preview(box)
  pic = S.New(box, 0.34)
  pic.banner:SetPoint("TOP", box, "TOP", 0, -14)
  local t = U.Text(box, 12, "soft"); t:SetPoint("CENTER"); t:SetText("Press a Play button")
  pic:HookScript("OnShow", function() t:Hide() end); pic:HookScript("OnHide", function() t:Show() end)
  return function() end
end
local EXAMPLE = { boss = { "Old Gravemaw", "The first time you beat it" }, level = { "Level 40" }, exalted = { "Harbour Folk" }, loot = { "Cinderwake Blade" }, bg = { "Victory" }, skill = { "Fishing", "300 of 300" } }
local function play(id)
  local e, kind = EXAMPLE[id], A.db.m[id]
  if kind == "off" then kind = "nod" end
  if not pic then return end
  local o = options(kind)
  S.Play(pic, { kind = kind, title = e[1], sub = kind == "party" and A.db.jokes and e[1] or e[2], joke = A.db.jokes and JOKES[id] or nil, icon = 135349 }, o)
  local till = pic.till
  C_Timer.After(o.seconds, function() if pic.till == till then S.End(pic) end end)
end
A.PlayExample = play
local first = { name = "Moments", { "head", "What gets a show" } }
for _, m in ipairs(MOMENTS) do
  first[#first + 1] = { "custom", 40, function(row)
    local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(m[2])
    local c = U.Choice(row, 150, KINDS, function() return A.db.m[m[1]] end, function(v) A:Set("m." .. m[1], v) end); c:SetPoint("RIGHT", -94, 0)
    local b = U.Button(row, "Play", 72, function() play(m[1]) end); b:SetPoint("RIGHT", -14, 0)
    return c
  end }
end
for _, o in ipairs({ { "head", "Which ones" }, { "choice", "bosses", "Bosses", { { "every", "Every time" }, { "day", "First of the day" }, { "first", "First time ever" } } },
  { "choice", "levels", "Levels", { { "every", "Every level" }, { "ten", "Every ten" }, { "last", "Only 60" } } }, { "choice", "quality", "Drops from", { { 3, "Rare" }, { 4, "Epic" }, { 5, "Legendary" } } } }) do first[#first + 1] = o end
local pages = { first,
  { name = "The show", { "toggle", "calm", "Calm", hint = "It fades in, stands still and fades out. No lights, nothing moves." }, { "choice", "sound", "Sound", SOUNDS },
    { "slider", "length", "Length", 0.5, 1.6, 0.1, function(v) return ("%d%%"):format(v * 100 + 0.5) end }, { "slider", "wait", "Wait after a fight", 2, 15, 1, function(v) return v .. " s" end },
    { "toggle", "raids", "Also in raids" }, { "toggle", "dancer", "Your character dances" }, { "choice", "corner", "Dances in the", { { "LEFT", "Left corner" }, { "RIGHT", "Right corner" } }, show = function() return A.db.dancer end },
    { "toggle", "jokes", "Jokes at the full party" }, { "choice", "paper", "Confetti", { { "none", "None" }, { "few", "A little" }, { "some", "Some" }, { "many", "A lot" } }, adv = true },
    { "slider", "light", "Strength of the lights", 0, 1, 0.1, function(v) return ("%d%%"):format(v * 100 + 0.5) end, adv = true } },
  { name = "Memory book", { "toggle", "book", "Keep a memory book", hint = "Every good moment of this character with its date and place, also those without a show." },
    { "custom", 60, function(row)
      local r = { l = {} }
      function r:Read()
        local b = char().book
        local n = math.min(#b, 60)
        for i = 1, n do
          local e, x = b[#b - i + 1], r.l[i]
          if not x then x = { U.NameText(row, 13, "gold"), U.NameText(row, 12, "soft") }; x[1]:SetPoint("TOPLEFT", 14, -6 - (i - 1) * 26); x[2]:SetPoint("TOPRIGHT", -14, -7 - (i - 1) * 26); r.l[i] = x end
          x[1]:SetText(e.title); x[2]:SetText(("%s, level %d, %s"):format(e.zone or "", e.lvl or 0, date("%d %b %Y", e.t))); x[1]:Show(); x[2]:Show()
        end
        for i = n + 1, #r.l do r.l[i][1]:Hide(); r.l[i][2]:Hide() end
        if not r.none then r.none = U.Text(row, 13, "soft"); r.none:SetPoint("TOPLEFT", 14, -8); r.none:SetText("Empty so far. Go and beat something.") end
        r.none:SetShown(n == 0); r.h = math.max(n * 26 + 12, 40)
      end
      function r:Height() r:Read(); return r.h end
      return r
    end } },
}
A:Setup({ name = "Happy Dance", slug = "happydance", rev = 1, version = "0.1.0", slash = { "happydance", "hooray" }, words = "now (a party for no reason)", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 190,
  command = function(word)
    if word == "now" then
      if not A:Live() then A:Print("switch it on first: /happydance on") elseif InCombatLockdown() then A:Print("not during a fight.") else A.Moment("level", "Party now", nil, 134414, "party") end
      return true
    end
  end })
A.char_ = char
function A.StageFrame() return stage, waiting end
