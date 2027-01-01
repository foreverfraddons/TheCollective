-- What is being watched, and where its number comes from. First source that works wins:
-- 1 the game's own duration object, 2 plain numbers, 3 our clock from your own cast (shown with ~).
local _, A = ...
local T = { list = {}, by = {} }
A.T = T
local P, U = A.Plain, A.UI
local function key(e) return e.t .. ":" .. tostring(e.id) end
T.Key = key
-- name and picture of an entry
function T.Info(e)
  if e.t == "spell" or e.t == "buff" or e.t == "run" then return C_Spell.GetSpellName(e.id) or "Spell " .. e.id, C_Spell.GetSpellTexture(e.id) end
  if e.t == "item" then return C_Item.GetItemNameByID(e.id) or "Item " .. e.id, C_Item.GetItemIconByID(e.id) end
  local id = GetInventoryItemID("player", e.id)
  return id and C_Item.GetItemNameByID(id) or (e.id == 13 and "First trinket" or "Second trinket"), id and C_Item.GetItemIconByID(id) or 134400
end
-- how long its cooldown is by the book, in seconds (0 = none, nil = not known)
function T.Base(e)
  if e.t == "spell" and GetSpellBaseCooldown then local ms, g = GetSpellBaseCooldown(e.id); ms = P(ms); return ms and math.max(ms, 0) / 1000 end
end
-- can this character use it now
function T.Have(e)
  if e.t == "spell" or e.t == "buff" or e.t == "run" then return C_SpellBook.IsSpellKnown(e.id) or e.any == true end
  if e.t == "item" then return C_Item.GetItemCount(e.id) > 0 end
  local id = GetInventoryItemID("player", e.id)
  return id ~= nil and C_Item.GetItemSpell(id) ~= nil          -- (only trinkets with something to press)
end
-- state of one entry: s.on = counting, s.obj = the game's own clock, s.s / s.d = plain start and length, s.guess = from our own clock
local function plain(s, start, d)
  start, d = P(start), P(d)
  if not start or not d then return false end
  s.on = d > 1.6 and start > 0 and start + d > GetTime()
  s.s, s.d, s.obj, s.guess = start, d, nil, nil
  return true
end
T.casts, T.last = {}, -9          -- (when you cast what, and when you last cast anything)
function T.Read(e, s)
  if e.t == "spell" then
    local c, had = C_Spell.GetSpellCooldown(e.id), s.on
    if c then
      local active, gcd = P(c.isActive), P(c.isOnGCD)
      if active ~= nil then
        s.on = active and gcd ~= true
        -- (outside its own event the game can call the short wait after a cast a cooldown of this spell. Right after another cast of yours a new one only counts once it has lasted longer than that wait; one that runs already is left alone)
        local cast, b, d = T.casts[e.id], T.Base(e), P(c.duration); local now = GetTime()
        if s.on and d and d > 0 then s.on = d > 1.6; s.maybe = nil
        elseif s.on and b and b > 0 and not (cast and cast + b + 0.5 > now) and not had then s.maybe = s.maybe or now; s.on = not (now - T.last < 1.7 and now - s.maybe < 2.5); if s.on then s.maybe = nil end
        else s.maybe = nil end
        s.obj = s.on and C_Spell.GetSpellCooldownDuration(e.id) or nil
        s.s, s.d, s.guess = P(c.startTime), P(c.duration), nil
        if s.on and (not s.s or not s.d) then local cast = T.casts[e.id]; local b = T.Base(e); if cast and b and b > 0 then s.s, s.d = cast, b; s.guess = true else s.s, s.d = nil, nil end end
        return
      end
      if plain(s, c.startTime, c.duration) then return end
    end
    local cast, b = T.casts[e.id], T.Base(e)
    s.obj = nil
    s.on = cast ~= nil and b ~= nil and b > 0 and cast + b > GetTime()
    s.s, s.d, s.guess = cast, b, true
  elseif e.t == "item" then local a, d = C_Container.GetItemCooldown(e.id); if not plain(s, a, d) then s.on = s.on and s.s and s.s + s.d > GetTime() end
  elseif e.t == "slot" then local a, d = GetInventoryItemCooldown("player", e.id); if not plain(s, a, d) then s.on = s.on and s.s and s.s + s.d > GetTime() end
  else
    -- a buff on you: read between fights, by our own clock during one (the length was learned when it could be read)
    local learned = A.sv.global.length or {}; A.sv.global.length = learned
    if not InCombatLockdown() then
      local ok, a = pcall(C_UnitAuras.GetPlayerAuraBySpellID, e.id)
      if ok and a and P(a.duration) and P(a.expirationTime) then
        if a.duration > 0 then learned[e.id] = a.duration; s.on, s.s, s.d, s.guess = true, a.expirationTime - a.duration, a.duration, nil else s.on, s.s, s.d = true, nil, nil end
        s.obj = nil; return
      elseif ok and not a then s.on = false; return end
    end
    local cast = T.casts[e.id]
    local d = learned[e.id]
    if cast and d and (not s.s or cast > s.s) then s.on, s.s, s.d, s.guess, s.obj = cast + d > GetTime(), cast, d, true, nil
    elseif s.s and s.d then s.on = s.s + s.d > GetTime() end
  end
end
-- is there enough energy, rage or mana for this spell. What you have against what it costs: true, false, or nil when it costs nothing we know of.
-- When the game hides what you have, the second and third thing are its own answer: 1 or 0, and white or the colour for too little. They can only be shown
local steps, most = {}, {}
local function price(id)
  local ok, l = pcall(C_Spell.GetSpellPowerCost, id); if not ok or type(l) ~= "table" then return end
  for _, c in ipairs(l) do local n, t = P(c.minCost) or P(c.cost), P(c.type); if n and t and n > 0 and t ~= 4 and not ((P(c.requiredAuraID) or 0) > 0 and P(c.hasRequiredAura) == false) then return n, t end end          -- (4 = combo points)
end
function T.Enough(id, colour)
  local n, t = price(id)
  if not n then
    local ok, can, short = pcall(C_Spell.IsSpellUsable, id); if not ok then return end
    if A.Secret(short) then
      local c = colour and C_CurveUtil and C_CurveUtil.EvaluateColorFromBoolean(short, CreateColor(U.Hex(colour)), CreateColor(1, 1, 1)); return nil, nil, c
    end
    if short == true then return false elseif P(can) == true then return true end
    return
  end
  most[t] = P(UnitPowerMax("player", t)) or most[t]
  local have = P(UnitPower("player", t)); if have then return have >= n end
  local top = most[t] or t == 3 and 100; if not top or top <= 0 or not C_CurveUtil then return end
  local at = (n - 0.5) / top; local k = t .. ":" .. at
  local c = steps[k]; if not c then c = C_CurveUtil.CreateCurve(); c:SetType(Enum.LuaCurveType.Step); c:AddPoint(0, 0); c:AddPoint(at, 1); steps[k] = c end
  local ink; if colour then
    k = k .. colour; local q = steps[k]; if not q then q = C_CurveUtil.CreateColorCurve(); q:SetType(Enum.LuaCurveType.Step); q:AddPoint(0, CreateColor(U.Hex(colour))); q:AddPoint(at, CreateColor(1, 1, 1)); steps[k] = q end
    ink = UnitPowerPercent("player", t, false, q)
  end
  return nil, UnitPowerPercent("player", t, false, c), ink
end
-- fills a new setup from the spellbook: short cooldowns on Main, long ones on Utility
function T.Suggest()
  local main, util, seen = {}, {}, {}
  local B = C_SpellBook
  if B.GetNumSpellBookSkillLines and Enum.SpellBookSpellBank then
    for l = 2, B.GetNumSpellBookSkillLines() do
      local line = B.GetSpellBookSkillLineInfo(l)
      if line and not line.shouldHide then
        for i = line.itemIndexOffset + 1, line.itemIndexOffset + line.numSpellBookItems do
          local it = B.GetSpellBookItemInfo(i, Enum.SpellBookSpellBank.Player)
          if it and it.spellID and not it.isPassive and not it.isOffSpec then
            local e = { t = "spell", id = it.spellID }
            local b = T.Base(e) or 0
            local name = it.name or it.spellID
            if b >= 6 then
              if seen[name] then seen[name].id = it.spellID              -- (a higher rank comes later in the book)
              else seen[name] = e; table.insert(b <= 60 and main or util, e) end
            end
          end
        end
      end
    end
  end
  while #main > 10 do table.insert(util, 1, table.remove(main)) end
  while #util > 12 do table.remove(util) end
  return main, util
end
-- a name or a number typed by the player
function T.Find(text)
  text = strtrim(tostring(text or ""))
  local kind, n = text:match("(%a+):(%d+)")
  n = tonumber(n or text)
  if kind == "item" then return n and { t = "item", id = n } end
  if kind == "spell" then return n and { t = "spell", id = n, any = true } end
  if n then
    if C_Spell.GetSpellName(n) then return { t = "spell", id = n, any = true } end
    if C_Item.GetItemInfoInstant(n) then return { t = "item", id = n } end
    return
  end
  local s = text ~= "" and C_Spell.GetSpellInfo(text)
  if s then return { t = "spell", id = s.spellID } end
  for b = 0, 4 do for i = 1, C_Container.GetContainerNumSlots(b) do
    local id = C_Container.GetContainerItemID(b, i)
    if id and (C_Item.GetItemNameByID(id) or ""):lower() == text:lower() then return { t = "item", id = id } end
  end end
end
