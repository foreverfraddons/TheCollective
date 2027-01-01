-- Any Second: the settings of the one key: what lies on it, what is worth an interrupt, and your finishers.
local _, A = ...
local U, K = A.UI, A.K
local P = A.Plain
A.SND = { none = false, tick = "IG_MAINMENU_OPTION_CHECKBOX_ON", bell = "ALARM_CLOCK_WARNING_3", chime = "UI_EPICLOOT_TOAST", drum = "RAID_WARNING" }
local SOUNDS = { { "none", "No sound" }, { "tick", "Tick" }, { "bell", "Bell" }, { "chime", "Chime" }, { "drum", "Drum" } }
local MODS = { { "SAME", "The same press" }, { "NONE", "No key, only show it" }, { "SHIFT", "Shift and the key" }, { "CTRL", "Ctrl and the key" }, { "ALT", "Alt and the key" }, { "OWN", "A key of its own" } }
local waitKey
local function keyButton(parent, path, w, title, hint)
  local b
  b = U.Button(parent, "", w, function() local o = waitKey; waitKey = nil; if o then o:EnableKeyboard(false); o:Read() end waitKey = b; b.text:SetText("Press a key"); b:EnableKeyboard(true) end, 24)
  b:EnableKeyboard(false)
  b:SetScript("OnKeyDown", function(_, key)
    if waitKey ~= b or key:match("^[LR]?SHIFT$") or key:match("^[LR]?CTRL$") or key:match("^[LR]?ALT$") then return end
    waitKey = nil; b:EnableKeyboard(false)
    if key == "ESCAPE" then key = "" else key = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. key end
    A:Set(path, key); b:Read()
  end)
  b:SetScript("OnHide", function() if waitKey == b then waitKey = nil end b:EnableKeyboard(false) end)
  function b:Read() if waitKey ~= b then local k = A:Get(path); b.text:SetText(k ~= "" and "Key: " .. k or "Set a key") end end
  U.Hint(b, title, hint)
  return b
end
local function keyRow(path, title) return function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(title); local b = keyButton(row, path, 150, title, "Click, then press the key. Escape takes it off. The key then does this instead of what it does now."); b:SetPoint("RIGHT", -14, 0); return b end end
local function rowsOf(row)          -- your answers: two lines each
  local r = { l = {} }
  r.none = U.Text(row, 13, "soft"); r.none:SetPoint("TOPLEFT", 14, -8); r.none:SetPoint("RIGHT", -14, 0); r.none:SetWordWrap(true)
  function r:Read()
    local l = K.List()
    r.none:SetText("Your class has no answer of this kind to start with. You can add one below."); r.none:SetShown(#l == 0)
    for i, e in ipairs(l) do
      local x = r.l[i]
      if not x then
        x = CreateFrame("Frame", nil, row); x:SetHeight(44); x:SetPoint("TOPLEFT", 0, -(i - 1) * 48); x:SetPoint("RIGHT")
        x.c = U.Check(x, function() local z = K.List()[i]; return z and z.key end, function(v) K.Change(function(z) z[i].key = v end) end); x.c:SetPoint("LEFT", 14, 0)
        x.i = U.Icon(x, 30); x.i:SetPoint("LEFT", 64, 0); x.t = U.Text(x, 13, "text", true); x.t:SetPoint("TOPLEFT", 104, -5); x.w = U.Text(x, 11, "soft"); x.w:SetPoint("TOPLEFT", 104, -22); x.w:SetPoint("RIGHT", -240, 0); x.w:SetWordWrap(false)
        local function b(right, fn, tip) local q = U.Button(x, "", 26, fn, 24); q:SetPoint("RIGHT", right, 0); U.Hint(q, tip, ""); return q end
        x.x = b(-14, function() K.Change(function(z) table.remove(z, i) end) end, "Take it off the list"); U.Pic(x.x, "cross", 9, "button"):SetPoint("CENTER")
        x.d = b(-44, function() K.Change(function(z) if z[i + 1] then z[i], z[i + 1] = z[i + 1], z[i] end end) end, "Later"); U.Pic(x.d, "down", 10, "button"):SetPoint("CENTER")
        x.u = b(-74, function() K.Change(function(z) if i > 1 then z[i], z[i - 1] = z[i - 1], z[i] end end) end, "Sooner"); local up = U.Pic(x.u, "down", 10, "button"); up:SetPoint("CENTER"); up:SetTexCoord(0, 1, 1, 0)
        x.s = U.Choice(x, 110, SOUNDS, function() local z = K.List()[i]; return z and z.snd end, function(v) K.Change(function(z) z[i].snd = v end); K.Sound(v) end); x.s:SetPoint("RIGHT", -112, 0)
        r.l[i] = x
      end
      local m = K.Mine(e.id); local w = K.WHAT[e.id]
      x.i:SetTexture(C_Spell.GetSpellTexture(m or e.id)); x.i:SetDesaturated(not m); x.t:SetText((K.Name(e.id) or "?") .. (not m and "  |cffa6a6a6not learned|r" or "")); x.w:SetText(w and w[1] or "Whenever the game says you can use it.")
      x.c:Read(); x.s:Read(); x.u:SetAlpha(i > 1 and 1 or 0.35); x.d:SetAlpha(i < #l and 1 or 0.35); x:Show()
    end
    for i = #l + 1, #r.l do r.l[i]:Hide() end
    r.h = #l == 0 and 40 or #l * 48
  end
  function r:Height() r:Read(); return r.h end
  return r
end
-- ---------------------------------------------------------------- what is worth an interrupt: one class or creature, with its spells
local CLASSES = { { "MAGE", "Mage", { 118, 116, 133, 2948, 11366, 5143 } }, { "PRIEST", "Priest", { 2060, 2061, 2054, 596, 605, 8129, 8092, 14914, 585 } }, { "DRUID", "Druid", { 5185, 8936, 339, 2637, 5176, 2912 } }, { "SHAMAN", "Shaman", { 331, 8004, 1064, 403, 421 } }, { "PALADIN", "Paladin", { 635, 19750 } }, { "WARLOCK", "Warlock", { 5782, 5484, 710, 686, 348, 6353, 689 } }, { "HUNTER", "Hunter", { 19434 } } }
local pick = "c:MAGE"
local function whoList()
  local o = {}; for _, c in ipairs(CLASSES) do o[#o + 1] = { "c:" .. c[1], c[2] .. " (player)" } end
  for _, m in ipairs(K.met()) do o[#o + 1] = { m[1], m[2] } end
  return o
end
local asked
local function spellsOf(who)
  if who:sub(1, 2) == "c:" then for _, c in ipairs(CLASSES) do if "c:" .. c[1] == who then return c[3] end end return {} end
  if not rawget(_G, "ForeverDB") and not asked and not InCombatLockdown() then asked = true; if C_AddOns and C_AddOns.LoadAddOn then pcall(C_AddOns.LoadAddOn, "ForeverDB") end end
  local db, id, o, seen = rawget(_G, "ForeverDB"), tonumber(who:sub(3)), {}, {}
  for _, t in ipairs(type(db) == "table" and { db.nspell or {}, db.ncast or {} } or {}) do for s in pairs(type(t[id]) == "table" and t[id] or {}) do if type(s) == "number" and not seen[s] and K.Name(s) then seen[s] = true; o[#o + 1] = s end end end
  table.sort(o, function(a, b) return K.Name(a) < K.Name(b) end)
  return o
end
function K.Says(id, who)          -- what kind of spell it is by the game, and whether it would light up
  local heal, bad, rest = K.Rule(who, who:sub(1, 2) == "c:")
  local helps, lethal = P(C_Spell.IsSpellHelpful(id), false), P(C_Spell.IsSpellImportant(id), false)
  return helps and "Helps a friend" or lethal and "Dangerous" or "Everything else", (heal and helps or bad and lethal or rest and not helps and not lethal) and true or false
end
local function whoRow(row)
  local r = { l = {} }
  local c = U.Choice(row, 200, whoList, function() return pick end, function(v) pick = v; A:Fire("REFRESHED") end); c:SetPoint("TOPLEFT", 14, -4)
  local q = U.Choice(row, 200, K.RULES, function() return A.db.k.kick.of[pick] or "none" end, function(v) A.db.k.kick.of[pick] = v ~= "none" and v or nil; A:Changed("k.kick.of") end); q:SetPoint("TOPRIGHT", -14, -4)
  local none = U.Text(row, 12, "soft"); none:SetPoint("TOPLEFT", 14, -40); none:SetPoint("RIGHT", -14, 0); none:SetWordWrap(true)
  function r:Read()
    local found = false; for _, w in ipairs(whoList()) do found = found or w[1] == pick end if not found then pick = "c:MAGE" end
    c:Read(); q:Read()
    local n = 0
    for _, id in ipairs(spellsOf(pick)) do
      local name = K.Name(id)
      if name and n < 14 then
        n = n + 1; local x = r.l[n]
        if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(24); x:SetPoint("TOPLEFT", 0, -38 - (n - 1) * 26); x:SetPoint("RIGHT"); x.i = U.Icon(x, 20); x.i:SetPoint("LEFT", 14, 0); x.t = U.Text(x, 13); x.t:SetPoint("LEFT", 42, 0); x.k = U.Text(x, 12, "soft"); x.k:SetPoint("LEFT", x, "CENTER", 20, 0); x.y = U.Text(x, 12, "soft", true); x.y:SetPoint("RIGHT", -14, 0); r.l[n] = x end
        local kind, yep = K.Says(id, pick); x.i:SetTexture(C_Spell.GetSpellTexture(id)); x.t:SetText(name); x.k:SetText(kind); x.y:SetText(yep and "Lights up" or "Stays dark"); U.Wear(x.y, yep and A.db.k.colour.kick or "soft"); x:Show()
      end
    end
    for i = n + 1, #r.l do r.l[i]:Hide() end
    none:SetText("ForeverDB knows no spells of this one."); none:SetShown(n == 0); r.h = 44 + math.max(n, 1) * 26
  end
  function r:Height() r:Read(); return r.h end
  return r
end
-- ----------------------------------------------------------------
local function onKey(k)          -- the rows that say how to press it
  local l = {}; for _, m in ipairs(MODS) do if not (k == "kill" and m[1] == "SAME" or k == "kick" and m[1] == "NONE") then l[#l + 1] = m end end          -- (Eviscerate can't share: the key doesn't see how much health is left)
  return { "choice", "k." .. k .. ".mod", "Press", l }, { "custom", 40, keyRow("k." .. k .. ".key", "Its key"), show = function() return A.db.k[k].mod == "OWN" end }
end
local function on() return A.db.k.on end
local function onOne()
  local k, o, left = A.db.k, {}, nil
  local function kicks(first) if k.kick.mod == "SAME" and k.kick.first == first then for _, id in ipairs(K.Kicks()) do o[#o + 1] = K.Name(id) end end end
  kicks(true)
  for _, e in ipairs((K.List())) do local n = e.key and K.Mine(e.id) and K.Name(e.id); if n then if not K.kept or K.kept[n] then o[#o + 1] = n else left = n end end end
  kicks(false)
  if k.fin.mod == "SAME" and #K.Order() > 0 then o[#o + 1] = "the next finisher" end
  return #o > 0 and ("Every press uses the first one that can go: |cffffffff%s|r.%s"):format(table.concat(o, ", "), left and " There is no room left for " .. left .. "." or "") or "You know nothing yet that belongs on this key."
end
local function press(k) local key = K.keys[k]; return key and "|cffffffff" .. key .. "|r" or "no key yet" end
local s = function(v) return v .. " s" end
local function names(l) local o = {}; for i, id in ipairs(l) do o[i] = K.Name(id) end return o end
local function rogue() return K.Rogue() end
local a1, a2 = onKey("kick"); local b1, b2 = onKey("fin"); local c1, c2 = onKey("kill")
local function both(x, f) local g = x.show; x.show = function() return f() and (not g or g()) end return x end
A.KeyPages = {
  { name = "One key", noPreview = true,
    { "toggle", "k.on", "One key", hint = "Your answers on one key. Their icons light up when they open." },
    { "custom", 40, keyRow("k.key", "The key"), show = on },
    { "text", function() return K.clash and "Two things ask for |cffffffff" .. K.clash .. "|r. Only the first one has it: pick another key or another way to press." or onOne() end, show = on },
    { "custom", 48, rowsOf, show = on },
    { "edit", function(v) if v ~= "" and not K.Add(v) then A:Print("that can't be added: " .. v) end end, "Add one", "Name", hint = "Only something you can't always press. Anything else would go off at every press.", show = on },
    { "button", function() K.Reset() end, "Back to the list you started with", "Start over", show = on },
    { "head", "Its icons", show = on }, { "choice", "k.place", "What none of your rows holds", { { "main", "At the end of Main" }, { "own", "In a row of its own" } }, show = function() return on() and A.db.style == "rows" end },
    { "slider", "g.key.size", "Size of that row", 14, 80, 1, show = function() return on() and K.Own() end }, { "slider", "g.key.per", "Icons in a row", 1, 16, 1, show = function() return on() and K.Own() end },
    { "slider", "k.glow", "Strength of the light", 0.2, 1, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end, show = on }, { "colour", "k.colour.react", "Answers", show = on }, { "colour", "k.colour.kick", "Interrupt", show = on }, { "colour", "k.colour.fin", "Next finisher", show = function() return on() and rogue() end }, { "colour", "k.colour.kill", "Finishing off", show = function() return on() and rogue() end } },
  { name = "Interrupts", noPreview = true,
    { "text", function() if not on() then return "Switch on One key first." end local l = K.Kicks(); return #l > 0 and ("%s: %s. It lights up when your target casts something worth it. %s"):format(table.concat(names(l), ", "), press("kick"), A.db.k.kick.mod == "SAME" and "The key can't see whether he casts, so a press uses it whenever it is ready" .. (A.db.k.kick.first and "." or " and none of your answers is open.") or "The game can't hold it back: a press while it is dark uses it too.") or "You know no interrupt yet, or it is switched off." end },
    { "toggle", "k.kick.on", "Interrupt", show = on }, both(a1, on), both(a2, on), { "choice", "k.kick.first", "Goes first on the key", { { false, "Your answers" }, { true, "The interrupt" } }, hint = "With little energy only the first one can go.", show = function() return on() and A.db.k.kick.mod == "SAME" end },
    { "edit", function(v) v = strtrim(v or ""); local id = K.Find(v); if v == "" then A.db.k.kick.own[K.Class()] = nil elseif id then A.db.k.kick.own[K.Class()] = id else A:Print("you don't know a spell called " .. v .. ".") return end A:Changed("k.kick.own") end, "Use another spell for it", "Name", hint = "Empty: the one of your class.", show = on, adv = true },
    { "text", "The game hides which spell it is, but it tells what kind it is.", show = on },
    { "head", "Against creatures", show = on }, { "toggle", "k.kick.npc.heal", "Heals and helpful spells", show = on }, { "toggle", "k.kick.npc.bad", "Dangerous spells", hint = "The game's own list. Some crowd control is missing from it.", show = on }, { "toggle", "k.kick.npc.rest", "Everything else", show = on },
    { "head", "Against players", show = on }, { "toggle", "k.kick.pc.heal", "Heals and helpful spells", show = on }, { "toggle", "k.kick.pc.bad", "Dangerous spells", hint = "The game's own list. Some crowd control is missing from it.", show = on }, { "toggle", "k.kick.pc.rest", "Everything else", show = on },
    { "head", "One class or creature", show = on }, { "text", "Creatures you targeted last are in the list. In dungeons the game hides who they are, so there the switches above count.", show = on }, { "custom", 200, whoRow, show = on } },
  { name = "Finishers", noPreview = true,
    { "text", function()
      if not on() then return "Switch on One key first." elseif not rogue() then return "This part is for rogues." end
      local o, kill = names(K.Order()), K.Kill() and "Eviscerate flashes when the target is nearly dead, and when you have points to spare. " or ""
      if #o == 0 and kill ~= "" then return kill end
      if #o > 0 and A.db.k.fin.mod == "NONE" then return "Their icons flash when one runs out and you have the points for it. " .. kill .. "You cast them yourself." end return #o > 0 and ("%s, in turn: |cffffffff%s|r. It walks on after each one and starts anew after a fight.%s"):format(press("snd"), table.concat(o, ", "), A.db.k.fin.mod == "SAME" and " Any press with a point or more uses the next one when nothing before it can go, also while it is dark. The points below only decide when it lights up." or "") or "You have learned none of these yet, or they are switched off."
    end },
    both({ "toggle", "k.fin.on", "Slice and Dice and Expose Armor" }, function() return on() and rogue() end), both(b1, function() return on() and rogue() end), both(b2, function() return on() and rogue() end),
    { "choice", "k.fin.what", "Which", { { "both", "Slice and Dice, Expose Armor" }, { "snd", "Only Slice and Dice" }, { "expose", "Only Expose Armor" } }, show = function() return on() and rogue() end },
    { "choice", "k.fin.must", "Must never run out", { { "snd", "Slice and Dice" }, { "expose", "Expose Armor" } }, hint = "It goes first.", show = function() return on() and rogue() and A.db.k.fin.what == "both" end },
    { "slider", "k.fin.snd", "Points for Slice and Dice", 1, 5, 1, show = function() return on() and rogue() and A.db.k.fin.what ~= "expose" end }, { "slider", "k.fin.expose", "Points for Expose Armor", 1, 5, 1, show = function() return on() and rogue() and A.db.k.fin.what ~= "snd" end },
    { "button", function() if InCombatLockdown() then A:Print("not in a fight.") else K.Try() end end, "Let them flash for a look", "Show me", show = function() return on() and rogue() end },
    { "slider", "k.fin.lead", "Flashes before it runs out", 0, 15, 1, s, show = function() return on() and rogue() end },
    { "head", "Eviscerate", show = function() return on() and rogue() end }, both({ "toggle", "k.kill.on", "Eviscerate" }, function() return on() and rogue() end), both(c1, function() return on() and rogue() end), both(c2, function() return on() and rogue() end),
    { "slider", "k.kill.at", "Flashes when the target is under", 0, 35, 1, function(v) return v == 0 and "never" or v .. "%" end, hint = "The others stay dark from there.", show = function() return on() and rogue() end }, { "slider", "k.kill.points", "Points it needs then", 1, 5, 1, show = function() return on() and rogue() end },
    { "slider", "k.kill.spare", "Also at five points, when the others last longer than", 5, 30, 1, s, show = function() return on() and rogue() end },
    { "text", "A finisher that missed starts its seconds all the same. After the fight they are put right.", show = function() return on() and rogue() end } },
}
