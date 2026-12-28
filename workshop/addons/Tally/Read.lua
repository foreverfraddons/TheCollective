-- What the game's own meter knows. Addons can't read the fight themselves here, so this is the only source.
-- During a fight its numbers are hidden: they can be shown and drawn as a bar, never compared, counted or sorted.
local _, A = ...
local R = {}
A.R = R
local secret, plain = A.Secret, A.Plain
local function DM() return rawget(_G, "C_DamageMeter") end
-- id, key, name, second (has a number per second), first ("rate": the per second is the main one), about
R.MODES = {
  { "DamageDone", "dmg", "Damage done", second = true, about = "All the damage dealt to enemies." }, { "Dps", "dps", "Damage per second", second = true, first = true, about = "Damage divided by how long the fight took." },
  { "HealingDone", "heal", "Healing done", second = true, about = "Healing that landed. Too much healing isn't counted." }, { "Hps", "hps", "Healing per second", second = true, first = true, about = "Healing divided by how long the fight took." },
  { "Absorbs", "absorb", "Absorbed", second = true, about = "Damage that shields soaked up." }, { "DamageTaken", "taken", "Damage taken", second = true, about = "All the damage they took." },
  { "AvoidableDamageTaken", "avoid", "Avoidable damage", about = "Damage they could have stepped out of." }, { "Interrupts", "int", "Interrupts", count = true, about = "Casts they stopped." },
  { "Dispels", "dispel", "Dispels", count = true, about = "Magic, curses and the like they took off." }, { "Deaths", "deaths", "Deaths", about = "Who died, and how far into the fight." }, { "EnemyDamageTaken", "enemy", "Damage to each enemy", about = "How much each enemy took." },
}
local ID = { DamageDone = 0, Dps = 1, HealingDone = 2, Hps = 3, Absorbs = 4, Interrupts = 5, Dispels = 6, DamageTaken = 7, AvoidableDamageTaken = 8, Deaths = 9, EnemyDamageTaken = 10 }
local SESSION = { Overall = 0, Current = 1, Expired = 2 }
R.by = {}
for _, m in ipairs(R.MODES) do local e = rawget(_G, "Enum"); local t = e and rawget(e, "DamageMeterType"); m.id = t and rawget(t, m[1]) or ID[m[1]]; R.by[m[2]] = m end
do local e = rawget(_G, "Enum"); local t = e and rawget(e, "DamageMeterSessionType"); for k in pairs(SESSION) do SESSION[k] = t and rawget(t, k) or SESSION[k] end end

-- why there is nothing, in one sentence; nil when all is well
function R.Trouble()
  local d = DM(); if not d or not d.GetCombatSessionFromType then return "This game has no meter of its own to read." end
  local ok, can = pcall(d.IsDamageMeterAvailable); if ok and plain(can) == false then return "The game's meter can't be used right now." end
  if not C_CVar.GetCVarBool("damageMeterEnabled") then return "The game's own meter is switched off. Click here to switch it on." end
end
function R.Enable() if not InCombatLockdown() and DM() and not C_CVar.GetCVarBool("damageMeterEnabled") then pcall(C_CVar.SetCVar, "damageMeterEnabled", "1") end end
function R.Fights()          -- the kept fights, newest first: id, name, seconds
  local d, o = DM(), {}; if not d then return o end
  local ok, l = pcall(d.GetAvailableCombatSessions); if not ok or type(l) ~= "table" then return o end
  for _, s in ipairs(l) do local id = plain(s.sessionID); if id then o[#o + 1] = { id, plain(s.name) or "Fight", plain(s.durationSeconds) } end end
  table.sort(o, function(a, b) return a[1] > b[1] end)
  return o
end
local function read(which, m)
  local d = DM(); if not d then return end
  local ok, s; if type(which) == "number" then ok, s = pcall(d.GetCombatSessionFromID, which, m.id) else ok, s = pcall(d.GetCombatSessionFromType, SESSION[which] or 1, m.id) end
  if ok and type(s) == "table" and type(s.combatSources) == "table" then return s end
end
local function filled(s) return s ~= nil and #s.combatSources > 0 end
-- the fight a meter shows: s, and which one it really is. "Current" is empty once a fight is over: then the one before it
function R.Session(which, m)
  local s = read(which, m)
  if which ~= "Current" or filled(s) or InCombatLockdown() then return s, which end
  local e = read("Expired", m); if filled(e) then return e, "Expired" end
  local f = R.Fights()[1]; e = f and read(f[1], m); if filled(e) then return e, f[1] end
  return s, which
end
function R.List(s, m)          -- the people in it, most first when that can be told; second answer: can the numbers be read
  local l, can = {}, true
  for i, x in ipairs(s and s.combatSources or {}) do l[i] = x; if x.totalAmount == nil or secret(x.totalAmount) then can = false end end
  if can and m[2] ~= "deaths" then local at = {}; for i, x in ipairs(l) do at[x] = i end table.sort(l, function(a, b) if a.totalAmount ~= b.totalAmount then return a.totalAmount > b.totalAmount end return at[a] < at[b] end) end
  return l, can and #l > 0
end
-- the spells of one of them. During a fight only your own are given out
function R.Spells(which, m, who)
  local d = DM(); if not d then return end
  if InCombatLockdown() and not who.mine then return end
  local guid = who.mine and UnitGUID("player") or who.guid; if not guid and not who.creature then return end
  local ok, s; if type(which) == "number" then ok, s = pcall(d.GetCombatSessionSourceFromID, which, m.id, guid, who.creature) else ok, s = pcall(d.GetCombatSessionSourceFromType, SESSION[which] or 1, m.id, guid, who.creature) end
  if not ok or type(s) ~= "table" or type(s.combatSpells) ~= "table" then return end
  local l, can = {}, true; for i, x in ipairs(s.combatSpells) do l[i] = x; if x.totalAmount == nil or secret(x.totalAmount) then can = false end end
  if can then table.sort(l, function(a, b) return a.totalAmount > b.totalAmount end) end
  return s, l, can
end
-- what to call a line: the spell, the pet that cast it, or who it was about (hits you took, an enemy's attackers)
function R.Spell(x)
  local ok, name = pcall(C_Spell.GetSpellName, x.spellID); if not ok then name = nil end
  if secret(name) then return name end if name == "" then name = nil end
  local pet, d = plain(x.creatureName), x.combatSpellDetails; local unit = type(d) == "table" and plain(d.unitName) or nil
  local more = pet and pet ~= "" and pet or unit and unit ~= "" and unit or nil
  if more and more == unit and plain(d.unitClassFilename, "") ~= "" then more = R.Name(more, true) end
  return name or more or "Other", name and more or nil
end
function R.Name(n, player) n = plain(n); if n and player then return n:match("^[^%-]+") or n end return n end          -- (without the realm; monsters may have a hyphen)
function R.Reset() local d = DM(); if d and d.ResetAllCombatSessions then pcall(d.ResetAllCombatSessions) end end
-- a number to read. A hidden one goes through the game's own shortener and stays hidden
function R.Short(v)
  if v == nil then return "" end
  if secret(v) then local ok, t = pcall(AbbreviateNumbers, v); if ok and t ~= nil then return t end return "" end
  if v >= 1e6 then return ("%.2fM"):format(v / 1e6) elseif v >= 1e4 then return ("%.1fk"):format(v / 1e3) end
  return tostring(math.floor(v + 0.5))
end
function R.Clock(s) s = math.floor(s + 0.5); return ("%d:%02d"):format(s / 60, s % 60) end
