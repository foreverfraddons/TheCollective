-- Second Nature: which answers are open right now. Only looks and tells; the game wants a press of yours for every cast.
local _, A = ...
local P = A.Plain
local R = { on = {}, first = nil }
A.R = R
-- where every class starts. what = the moment it opens; hit / got: the same moment as the game reports a swing (for when it hides whether a spell can be used)
R.START = {
  WARRIOR = { 7384, 6572, 34428, 5308 }, ROGUE = { 14251 }, HUNTER = { 19306, 1495 }, PALADIN = { 24275 },
}
R.WHAT = {
  [7384] = { "Your target dodges. In Battle Stance.", hit = { DODGE = true } }, [6572] = { "You dodge, parry or block. In Defensive Stance.", got = { DODGE = true, PARRY = true, BLOCK = true } },
  [34428] = { "After a kill." }, [5308] = { "The target is under 20% health." }, [24275] = { "The target is under 20% health." },
  [14251] = { "You parry.", got = { PARRY = true } }, [19306] = { "You parry.", got = { PARRY = true } }, [1495] = { "You dodge.", got = { DODGE = true } },
}
-- what the key does while nothing is open
R.FILL = { ROGUE = 1752, HUNTER = 2973 }
local OPEN = 5          -- (an answer stays open this many seconds)
function R.Class() local _, c = UnitClass("player"); return c end
function R.Name(id) return id and C_Spell.GetSpellName(id) or nil end
-- the rank you know of it, or nil
function R.Mine(id)
  local n = R.Name(id); if not n then return end
  local i = C_Spell.GetSpellInfo(n); local m = i and P(i.spellID)
  return m and P(C_SpellBook.IsSpellKnown(m)) and m or P(C_SpellBook.IsSpellKnown(id)) and id or nil
end
local function entry(id) return { id = id, key = true, mid = true, bar = true, side = true, snd = "none" } end
function R.List()
  local c = R.Class(); local l = A.db.list[c]
  if type(l) == "table" then return l, true end
  l = {}; for i, id in ipairs(R.START[c] or {}) do l[i] = entry(id) end
  return l, false
end
function R.Change(fn) local l = A.Copy((R.List())); fn(l); A.db.list[R.Class()] = l; A:Changed("list") end
function R.Reset() A.db.list[R.Class()] = nil; A:Changed("list") end
function R.Add(text)
  local n = strtrim(text or ""); if n == "" then return false end
  local i = C_Spell.GetSpellInfo(tonumber(n) or n); local id = i and P(i.spellID)
  if not id or not R.Mine(id) then return false end
  for _, e in ipairs((R.List())) do if R.Name(e.id) == R.Name(id) then return true end end
  if #R.List() >= 12 then return false end
  R.Change(function(l) l[#l + 1] = entry(id) end)
  return true
end
function R.Check(db)
  for c, l in pairs(db.list) do
    if type(c) ~= "string" or type(l) ~= "table" then db.list[c] = nil else
      local o = {}
      for i = 1, 12 do local e = l[i]
        if type(e) == "table" and type(e.id) == "number" and e.id == math.floor(e.id) and e.id > 0 and e.id <= 2147483647 then
          o[#o + 1] = { id = e.id, key = e.key ~= false, mid = e.mid ~= false, bar = e.bar ~= false, side = e.side ~= false, snd = A.SOUND[e.snd] ~= nil and e.snd or "none" }
        end
      end
      db.list[c] = o
    end
  end
  for c, id in pairs(db.fill) do if type(c) ~= "string" or type(id) ~= "number" or id ~= math.floor(id) or id < 0 or id > 2147483647 then db.fill[c] = nil end end
end
function R.Filler() local id = A.db.fill[R.Class()]; if id == nil then id = R.FILL[R.Class()] end return id and id > 0 and id or nil end

-- ---------------------------------------------------------------- open or not
local open, lit = {}, {}          -- open[name] = until when, by the swings; lit[id] = the game itself lights it up
R.lit, R.open = lit, open
-- on its own cooldown? Whether it is only the short wait every spell gives can be trusted just while the game tells of a cooldown, so that is when it is noted
local cools = {}
local function note() for _, e in ipairs((R.List())) do local m = R.Mine(e.id); if m then local c = C_Spell.GetSpellCooldown(m); cools[m] = c ~= nil and P(c.isActive) == true and P(c.isOnGCD) ~= true or nil end end end
local function cooling(id)
  if not cools[id] then return false end
  local c = C_Spell.GetSpellCooldown(id); if c and P(c.isActive) == false then cools[id] = nil end
  return cools[id] == true
end
local function isOpen(id, mine)
  local n = R.Name(id)
  for q in pairs(lit) do if R.Name(q) == n then return true, "game" end end
  if cooling(mine) then return false end
  local ok, can = pcall(C_Spell.IsSpellUsable, mine)
  can = ok and P(can)
  if can == nil then return (open[n] or 0) > GetTime(), "swing" end          -- (the game won't say: go by the swings)
  return can == true, "game"
end
local was, list, extra = {}, {}, {}
local told = {}
local function tell(n, snd) if (told[n] or 0) + 2 < GetTime() then R.Sound(snd) end told[n] = GetTime() end          -- (a flicker says it once)
function R.Look()
  wipe(list)
  if not (A:Live() and not P(UnitIsDeadOrGhost("player"), false) and not (UnitInVehicle and P(UnitInVehicle("player"), false))) then wipe(was); R.on = list; return list end
  local seen = {}
  for _, e in ipairs((R.List())) do
    local mine = R.Mine(e.id)
    if mine then
      local n = R.Name(e.id); seen[n] = true
      if isOpen(e.id, mine) then list[#list + 1] = e; if not was[n] then tell(n, e.snd) end was[n] = true else was[n] = nil end
    end
  end
  if A.db.game then
    for id in pairs(lit) do
      local n = R.Name(id)
      if n and not seen[n] then
        seen[n] = true
        local x = extra[id] or { id = id, mid = true, side = true, bar = false, game = true }; extra[id] = x          -- (on the bars the game lights it itself)
        list[#list + 1] = x; if not was[n] then tell(n, A.db.gameSnd) end was[n] = true
      end
    end
  end
  for n in pairs(was) do if not seen[n] then was[n] = nil end end
  R.on = list
  return list
end
function R.Forget() wipe(open); wipe(lit); wipe(was); wipe(cools) end
local last = {}
function R.Sound(s) local k = A.SOUND[s]; local id = k and SOUNDKIT and SOUNDKIT[k]; if id and (last[s] or 0) + 0.5 < GetTime() then last[s] = GetTime(); PlaySound(id, "SFX") end end
-- a swing: who dodged, parried or blocked
local function swing(what) return function(unit, how)
  how = P(how); if type(how) ~= "string" then return end
  for _, e in ipairs((R.List())) do local w = R.WHAT[e.id]; if w and w[what] and w[what][how] then open[R.Name(e.id) or ""] = GetTime() + OPEN end end
  A.Soon()
end end
A:OnUnit("UNIT_COMBAT", "player", swing("got"))
A:OnUnit("UNIT_COMBAT", "target", swing("hit"))
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, _, id) id = P(id); local n = id and R.Name(id); if n then open[n] = nil end A.Soon() end)
A:On("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", function(id) id = P(id); if id then lit[id] = true; A.Soon() end end)
A:On("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", function(id) id = P(id); if id then lit[id] = nil; A.Soon() end end)
for _, e in ipairs({ "SPELL_UPDATE_USABLE", "UPDATE_SHAPESHIFT_FORM", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST" }) do A:On(e, function() A.Soon() end) end
A:On("SPELL_UPDATE_COOLDOWN", function() note(); A.Soon() end)
A:On("PLAYER_TARGET_CHANGED", function() for _, e in ipairs((R.List())) do local w = R.WHAT[e.id]; if w and w.hit then open[R.Name(e.id) or ""] = nil end end A.Soon() end)
