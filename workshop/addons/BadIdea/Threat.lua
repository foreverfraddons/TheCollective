-- Reading threat. Asks the game first whether a number is hidden; a hidden one is only ever shown, never counted with.
local _, A = ...
local P = A.Plain
local T = { mobs = {}, rows = {} }
A.T = T
-- steps, the same words Toque uses
T.STEP = { safe = { "Safe", "4fb85a", "tick" }, warm = { "Warm", "ffd75e", "point" }, pulling = { "Pulling", "ff9a3c", "point" }, aggro = { "Aggro", "ff5c4d", "diamond" },
  secure = { "Secure", "4f8fe8", "tick" }, slipping = { "Slipping", "ff9a3c", "point" }, lost = { "Lost", "ff5c4d", "cross" }, off = { "Off-tank", "a57fd8", "dot" } }
T.RANK = { safe = 0, secure = 0, off = 0, warm = 1, pulling = 2, slipping = 2, aggro = 3, lost = 3 }
local function hidden(u, m) local f = C_Secrets and C_Secrets.ShouldUnitThreatValuesBeSecret; if f then local ok, v = pcall(f, u, m); if ok and v == true then return true end end return false end
-- one player against one enemy: { pct = 0-130 or nil, tank = yes/no/nil, state = 0-3 or nil, need = more until it comes to you, raw = hidden percent }
function T.Read(u, m, r)
  r = r or {}
  local tank, state, pct, _, value = UnitDetailedThreatSituation(u, m)
  r.raw = pct
  r.tank, r.state, r.pct, value = P(tank), P(state), P(pct), P(value)
  if r.state == nil then r.state = P(UnitThreatSituation(u, m)) end
  if r.tank == nil and r.state then r.tank = r.state >= 2 end
  r.need = nil
  if r.pct and value and r.pct > 5 and not r.tank then r.need = value / r.pct * 100 - value end          -- (the extra one: how much more it takes)
  r.any = r.state ~= nil or r.pct ~= nil
  return r
end
function T.Step(r, role, holderTanks)
  local d = A.db
  if role == "TANK" then
    if r.tank then return (r.next or 0) >= d.pull and "slipping" or "secure" end
    if r.state == nil and not r.pct then return nil end
    return holderTanks and "off" or "lost"
  end
  if r.tank then return "aggro" end
  if r.pct then return r.pct >= d.pull and "pulling" or r.pct >= d.warm and "warm" or "safe" end
  if r.state then return r.state >= 1 and "pulling" or "safe" end
end
function T.Role()
  local d = A.db
  if d.role ~= "auto" then return d.role end
  local r = P(UnitGroupRolesAssigned("player"))
  if r == "TANK" or r == "HEALER" then return r end
  return "DAMAGER"
end
local units, petOf = {}, {}
function T.Group()
  wipe(units)
  local n = GetNumGroupMembers()
  if IsInRaid() then for i = 1, n do units[#units + 1] = "raid" .. i; if A.db.pets then units[#units + 1] = "raidpet" .. i end end
  else units[1] = "player"; if A.db.pets then units[2] = "pet" end for i = 1, math.max(n - 1, 0) do units[#units + 1] = "party" .. i; if A.db.pets then units[#units + 1] = "partypet" .. i end end end
  return units
end
T.units = units
local function hostile(u) return UnitExists(u) and P(UnitCanAttack("player", u), false) and not P(UnitIsDeadOrGhost(u), false) end
-- the enemy that matters: your target, or what your friendly target is fighting
function T.Main()
  if hostile("target") then return "target" end
  if UnitExists("target") and hostile("targettarget") then return "targettarget" end
end
local BOSS, PLATE = {}, {}
for i = 1, 5 do BOSS[i] = "boss" .. i end
for i = 1, 40 do PLATE[i] = "nameplate" .. i end
local seen = {}
-- every enemy with a nameplate, plus bosses and focus, that is fighting us
function T.Mobs()
  local list = T.mobs
  wipe(list); wipe(seen)
  local main = T.Main()
  local function add(u)
    if #list >= 24 or not hostile(u) then return end
    if P(UnitAffectingCombat(u)) == false then return end
    if main and u ~= main and P(UnitIsUnit(u, main)) then return end
    for _, q in ipairs(list) do if P(UnitIsUnit(u, q)) then return end end
    list[#list + 1] = u
  end
  for _, u in ipairs(BOSS) do add(u) end
  add("focus")
  for _, u in ipairs(PLATE) do add(u) end
  return list
end
-- who holds an enemy: looks the enemy's target up among us
function T.Holder(m)
  local t = m .. "target"
  if not UnitExists(t) then return end
  for _, u in ipairs(units) do if P(UnitIsUnit(u, t)) then return u end end
  return t
end
local pool = {}
function T.List(m)
  local rows = T.rows
  wipe(rows)
  local best = 0
  for i, u in ipairs(units) do
    if UnitExists(u) and not P(UnitIsDeadOrGhost(u), false) then
      local r = T.Read(u, m, pool[i] or {}); pool[i] = r
      if r.any then r.unit, r.me = u, P(UnitIsUnit(u, "player"), u == "player"); rows[#rows + 1] = r end
    end
  end
  table.sort(rows, function(a, b)
    if (a.tank and 1 or 0) ~= (b.tank and 1 or 0) then return a.tank == true end
    local x, y = a.pct or (a.state or 0) * 30, b.pct or (b.state or 0) * 30
    if x ~= y then return x > y end
    return a.unit < b.unit
  end)
  if rows[1] and rows[1].tank then rows[1].next = rows[2] and (rows[2].pct or (rows[2].state or 0) >= 1 and 95) or 0; rows[1].nextUnit = rows[2] and rows[2].unit end
  return rows
end
function T.IsTank(u) return u ~= nil and P(UnitGroupRolesAssigned(u)) == "TANK" end
