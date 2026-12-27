-- Convene: the four looks, the card for the people being summoned, settings.
local _, A = ...
local U, L = A.UI, A.L
local P = A.Plain
local told, placing = {}, nil
L.told = told
local win, clock, card
local STATE = { waiting = { "waiting", "f0c060", "dot" }, casting = { "summoning", "b79be0", "star" }, offered = { "has to accept", "b79be0", "ring" }, accepted = { "here", "40ff59", "tick" }, declined = { "said no - try again", "ff5c4d", "cross" }, far = { "far away", "a6a6a6", "point" } }
local defaults = { style = "list", w = 340, h = 26, first = "asked", words = false, wordList = "summon, sum, port", sayUp = "Summons are up at {zone}! Type 123 if you need one.", sayNow = "Summoning {name}, clicky clicky!", sayNext = "Next: {next}", sayHelp = "Two people please click the portal at {zone}.",
  tellPlace = false, card = true, warn = true, low = 3, silence = 120, hideFight = false, open = false, sound = false, here = false }
local looks = {}
for _, l in ipairs({ { "list", "The list", "One row for each person, a big button for the next.", 340, 26 }, { "strip", "The strip", "A low bar: who is next, who comes after.", 460, 40 }, { "board", "The raid board", "All eight groups, a small tile for each person.", 640, 22 }, { "circle", "The circle", "People round the ritual, the button in the middle.", 320, 320 } }) do looks[#looks + 1] = { id = l[1], name = l[2], about = l[3], values = { style = l[1], w = l[4], h = l[5] } } end
A.STATE = STATE
local function act(b, e)
  b.e = e
  b:SetAttribute("type1", e and "macro" or nil)
  b:SetAttribute("macrotext1", e and ("/target %s\n/cast %s"):format(L.UnitOf(e.name) or e.name, C_Spell.GetSpellName(L.SPELL) or "Ritual of Summoning") or nil)
end
local function person(parent, i, real)
  local b = CreateFrame("Button", real and "ConvenePerson" .. i or nil, parent, real and "SecureActionButtonTemplate" or nil)
  b.bg = U.Round(b, "panel"); b.bg:SetAllPoints(); b.edge = U.Round(b, "line", 1, "BORDER", "edge"); b.edge:SetAllPoints()
  b.sign = U.Pic(b, "dot", 12, "gold", "OVERLAY"); b.name = U.NameText(b, 13); b.name:SetWordWrap(false); b.word = U.Text(b, 11, "soft"); b.word:SetWordWrap(false)
  A:Part(b, "sign", "Sign", b.sign); A:Part(b, "name", "Name", b.name, { text = true }); A:Part(b, "word", "What they said", b.word, { text = true })
  if real then
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:SetAttribute("useOnKeyDown", false)
    b:HookScript("PreClick", function(_, btn) if btn == "LeftButton" and b.e and not InCombatLockdown() then if L.Shards() == 0 then A:Print("you have no soul shards.") return end L.Begin(b.e) end end)
    b:HookScript("OnClick", function(_, btn)
      if btn ~= "RightButton" or not b.e or InCombatLockdown() then return end
      local e = b.e
      U.Menu(b, { { "first", "Put first" }, { "up", "Move up" }, { "here", "Is here" }, { "off", "Take off the list" } }, nil, function(v)
        if v == "off" then L.Drop(e) elseif v == "here" then L.Set(e, "accepted") else local top = 0; for _, x in ipairs(L.list) do top = math.max(top, x.top or 0) end e.top = v == "first" and top + 1 or (e.top or 0) + 1; A:Fire("LIST") end
      end)
    end)
    b:SetScript("OnEnter", function() U.Wear(b.edge, "accent"); if b.e then GameTooltip:SetOwner(b, "ANCHOR_RIGHT"); GameTooltip:SetText(b.e.name, U.Hex(U.c.gold)); GameTooltip:AddLine("Click: target and summon. Right-click: order, here, take off.", 1, 1, 1, true); GameTooltip:Show() end end)
    b:SetScript("OnLeave", function() U.Wear(b.edge, "line"); GameTooltip:Hide() end)
  end
  return b
end
local function fill(b, e, tile)
  local s = STATE[e.state]
  b.sign:SetTexture(U.M .. s[3]); U.Wear(b.sign, s[2]); b.name:SetText(e.name); b.name:SetTextColor(U.Hex(U.ClassHex(e.class))); b.word:SetText(tile and "" or s[1] .. (e.zone and e.zone ~= "" and ", " .. e.zone or "")); U.Wear(b.word, s[2])
  b.sign:ClearAllPoints(); b.sign:SetPoint("LEFT", 8, 0); b.name:ClearAllPoints(); b.name:SetPoint("LEFT", 26, 0); b.word:ClearAllPoints(); b.word:SetPoint("RIGHT", -8, 0)
  b:SetAlpha(e.state == "accepted" and 0.55 or 1)
end
local function newWindow(parent, real)
  local f = U.Panel(parent, "bg", "line")
  f.title = U.Text(f, 14, "accent", true); f.title:SetText("Convene"); f.shard = U.Text(f, 12, "text"); f.eta = U.Text(f, 11, "soft"); f.none = U.Text(f, 12, "soft"); f.warn = U.Text(f, 11, "bad")
  f.people = {}
  f.next = person(f, 0, real); f.big = U.Text(f.next, 14, "button", true); f.big:SetPoint("LEFT", 12, 0); f.big:SetPoint("RIGHT", -12, 0); f.big:SetJustifyH("CENTER"); f.big:SetWordWrap(false)
  f.up = U.Button(f, "Summons are up", 118, function() if real then A.Up() end end, 24); f.more = U.Button(f, "Say next", 78, function() if real then L.Say(L.Fill(A.db.sayNext)) end end, 24); f.help = U.Button(f, "Need clickers", 104, function() if real then L.Say(L.Fill(A.db.sayHelp)) end end, 24)
  f.prog = U.Bar(f, "good"); f.ring = {}
  return f
end
-- draws the people into the window f, in the look you chose
local function draw(f, list, make, real, info)
  local d = A.db
  local style, w, h = d.style, d.w, d.h
  local need, here = 0, 0
  for _, e in ipairs(list) do if e.state == "accepted" then here = here + 1 else need = need + 1 end end
  local first
  for _, e in ipairs(list) do if e.state == "waiting" or e.state == "declined" then first = first or e end end
  f.shard:SetText(info.shards .. " shards"); U.Wear(f.shard, info.shards <= d.low and "bad" or "text")
  f.eta:SetText(need > 0 and info.eta and ("%d of %d here, about %d min to go"):format(info.all - need, info.all, math.max(1, info.eta / 60 + 0.5)) or info.all > 0 and need == 0 and "Everybody is here" or "")
  f.warn:SetText(d.warn and need > 0 and (info.shards < need and "Not enough shards for all" or info.near < 2 and "Two people have to click with you" or "") or "")
  f.big:SetText(first and "Summon " .. first.name or need > 0 and "Waiting for them" or "Nobody waits"); if real then act(f.next, first) end
  for _, x in ipairs({ f.next.sign, f.next.name, f.next.word }) do x:Hide() end
  U.Wear(f.next.bg, first and "chosen" or "panel"); U.Wear(f.next.edge, first and "accent" or "line")
  local n = 0
  local function put(e, x, y, pw, ph, tile) n = n + 1; local b = make(n); if real then act(b, e) end b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, y); b:SetSize(pw, ph); fill(b, e, tile); b.name:SetPoint("RIGHT", tile and -4 or -math.min(170, pw * 0.5), 0); A:Fit(b, "person"); b:Show() end
  f.title:ClearAllPoints(); f.shard:ClearAllPoints(); f.eta:ClearAllPoints(); f.warn:ClearAllPoints(); f.next:ClearAllPoints(); f.none:ClearAllPoints(); f.prog:ClearAllPoints()
  for _, b in ipairs({ f.up, f.more, f.help }) do b:ClearAllPoints(); b:SetShown(style ~= "strip" and style ~= "circle") end
  f.up:Mark(info.up); f.up.text:SetText(info.up and "Say it again" or "Summons are up")
  f.none:SetText(#list == 0 and (info.up and "Waiting for people to type 123." or "Press Summons are up to tell your group.") or "")
  f.prog:SetShown(style == "strip" and info.all > 0); f.prog:SetMinMaxValues(0, math.max(info.all, 1)); f.prog:SetValue(info.all - need)
  for _, r in ipairs(f.ring) do r:Hide() end
  f.title:Show(); f.eta:Show(); f.warn:Show(); f.none:Show()
  if style == "strip" then
    f:SetSize(w, 58); f.title:Hide(); f.next:SetPoint("TOPLEFT", 8, -8); f.next:SetSize(170, 32); f.shard:SetPoint("TOPRIGHT", -10, -9); f.eta:SetPoint("TOPRIGHT", -10, -25); f.warn:Hide(); f.none:SetPoint("LEFT", 188, 4)
    f.prog:SetPoint("BOTTOMLEFT", 8, 8); f.prog:SetPoint("BOTTOMRIGHT", -8, 8); f.prog:SetHeight(4)
    local x = 184; for _, e in ipairs(list) do if e ~= first and e.state ~= "accepted" and x + 84 < w - 150 then put(e, x, -10, 80, 28, true); x = x + 84 end end
  elseif style == "circle" then
    f:SetSize(w, w); f.title:SetPoint("TOPLEFT", 12, -10); f.shard:SetPoint("TOPRIGHT", -12, -11); f.next:SetPoint("CENTER"); f.next:SetSize(math.min(140, w * 0.44), 44); f.eta:SetPoint("BOTTOM", 0, 10); f.warn:SetPoint("TOP", f.next, "BOTTOM", 0, -6); f.none:Hide()
    for i = 1, 36 do local r = f.ring[i] or U.Pic(f, "dot", 4, "accent", "BORDER"); f.ring[i] = r; local a = i / 36 * math.pi * 2; r:ClearAllPoints(); r:SetPoint("CENTER", math.cos(a) * w * 0.36, math.sin(a) * w * 0.36); r:Show() end
    local k = math.min(#list, 8); for i = 1, k do local a = math.pi / 2 - (i - 1) / k * math.pi * 2; put(list[i], w / 2 + math.cos(a) * w * 0.36 - 44, -w / 2 + math.sin(a) * w * 0.36 + 13, 88, 26, true) end
  else
    f.title:SetPoint("TOPLEFT", 12, -10); f.shard:SetPoint("TOPRIGHT", -12, -11); f.next:SetPoint("TOPLEFT", 10, -32); f.next:SetPoint("TOPRIGHT", -10, -32); f.next:SetHeight(36)
    f.eta:SetPoint("TOPLEFT", 12, -73); f.warn:SetPoint("TOPRIGHT", -12, -73)
    local y = 92
    if style == "board" then
      local cw = (w - 20) / 8 - 3
      local at = {}
      for _, e in ipairs(list) do local g = e.group or 1; at[g] = (at[g] or 0) + 1; if at[g] <= 5 then put(e, 10 + (g - 1) * (cw + 3), -y - (at[g] - 1) * (h + 3), cw, h, true) end end
      y = y + 5 * (h + 3)
    else for i = 1, math.min(#list, 14) do put(list[i], 10, -y, w - 20, h); y = y + h + 3 end if #list == 0 then f.none:SetPoint("TOPLEFT", 12, -y - 4); y = y + 26 end end
    if style == "board" and #list == 0 then f.none:SetPoint("TOPLEFT", 12, -y + 60) end
    f.up:SetPoint("TOPLEFT", 10, -y - 4); f.more:SetPoint("LEFT", f.up, "RIGHT", 5, 0); f.help:SetPoint("LEFT", f.more, "RIGHT", 5, 0)
    f:SetSize(w, y + 38)
  end
  return n
end
local rows = {}
local later
local function paint()
  later = nil
  if not win then return end
  if InCombatLockdown() then A:Safe("paint", paint) return end
  local list = L.Order()
  local all = 0
  for _, u in ipairs(L.Units()) do all = all + 1; local e = L.by[P((UnitName(u)), "")]; if IsInRaid() then local _, _, g, _, _, _, z = GetRaidRosterInfo(tonumber(u:match("%d+"))); if e then e.group, e.zone = P(g), P(z) end end end
  if A.db.style == "board" and IsInRaid() then for _, u in ipairs(L.Units()) do local n = P((UnitName(u))); if n and not L.by[n] and not P(UnitIsUnit(u, "player"), false) then local _, _, g = GetRaidRosterInfo(tonumber(u:match("%d+"))); local _, c = UnitClass(u); list[#list + 1] = { name = n, state = L.Near(u) and "accepted" or "far", class = P(c), group = P(g) } end end end
  if A.arranging and #list == 0 then list = A.Fake() end
  local n = draw(win, list, function(i) rows[i] = rows[i] or person(win, i, true); return rows[i] end, true, { shards = L.Shards(), eta = L.Eta(), all = math.max(all, #L.list), near = L.Clickers(), up = L.listening })
  for i = n + 1, #rows do rows[i]:Hide(); act(rows[i]) end
end
function A.Soon() if not later then later = true; C_Timer.After(0.05, paint) end end
function A.Up() if not L.Channel() then A:Print("join a group first: summons go to people in your group.") return end L.listening = true; L.Say(L.Fill(A.db.sayUp)); L.Send("UP:" .. (P(GetSubZoneText(), ""))); A.Soon() end
function A.Open(on)
  if not L.Warlock() then A:Print("the list is for warlocks. On this character you get a card with your place in line.") return end
  if InCombatLockdown() then A:Print("the list can't open or close during a fight.") return end
  if on == nil then on = not (win and win:IsShown()) end
  if on and not win then
    win = newWindow(CreateFrame("Frame", "ConveneHolder", UIParent, "SecureHandlerStateTemplate"), true); win.holder = win:GetParent(); win.holder:SetAllPoints(UIParent); win.holder:EnableMouse(false); win:SetFrameStrata("MEDIUM"); win:EnableMouse(true)
    local x = U.Button(win, "", 22, function() A.Open(false) end, 20); x:SetPoint("BOTTOMRIGHT", win, "TOPRIGHT", 0, 3); U.Pic(x, "cross", 9, "button"):SetPoint("CENTER")
    A:Piece("list", win, "Convene", 480, 60, { size = "w", on = function() return win:IsShown() end })
  end
  if win then win:SetShown(on); A.OnRefresh() end
end
function A.OnRefresh() A:Safe("vis", function() if win then if A.db.hideFight then RegisterStateDriver(win.holder, "visibility", "[combat]hide;show") else UnregisterStateDriver(win.holder, "visibility"); win.holder:Show() end end end); A.Soon() end
function A.OnOff() clock = A:Stop(clock); placing = A:Stop(placing); wipe(told); L.listening = false; wipe(L.list); wipe(L.by); A:Safe("off", function() if win then win:Hide() end end); if card then card:Hide() end end
-- tells people their place in line: a moment later, only when it changed, at most four a second
function A.Places()
  if placing then return end
  placing = A:Every(1, function()
    local n, sent, more = 0, 0, false
    for name in pairs(told) do if not L.by[name] then told[name] = nil end end
    for _, e in ipairs(L.Order()) do if e.state == "waiting" then n = n + 1; if told[e.name] ~= n then if sent < 4 then sent = sent + 1; told[e.name] = n; L.Send("Q" .. n .. ":" .. e.name) else more = true end end else told[e.name] = nil end end
    if not more then placing = A:Stop(placing) end
  end)
end
A:Listen("LIST", function(what)
  A.Soon()
  if not clock then clock = A:Every(1, function() if not L.Look() then clock = A:Stop(clock) end end) end
  if what == "added" then if A.db.sound then PlaySound(SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or 856, "SFX") end if A.db.open and not InCombatLockdown() and not (win and win:IsShown()) then A.Open(true) end
  end
  A.Places()
end)
for _, e in ipairs({ "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING", "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER", "SAY", "YELL", "WHISPER" }) do A:On("CHAT_MSG_" .. e, L.Heard) end
A:OnUnit("UNIT_SPELLCAST_SUCCEEDED", "player", function(_, _, id) L.Cast(true, id) end)
A:OnUnit("UNIT_SPELLCAST_CHANNEL_STOP", "player", function(_, _, id) L.Cast(true, id) end)
A:OnUnit("UNIT_SPELLCAST_INTERRUPTED", "player", function(_, _, id) L.Cast(false, id) end)
A:OnUnit("UNIT_SPELLCAST_FAILED", "player", function(_, _, id) L.Cast(false, id) end)
A:On("CHAT_MSG_ADDON", function(prefix, msg, _, who) L.Got(prefix, msg, who) end)
A:On("BAG_UPDATE_DELAYED", function() if win and win:IsShown() then A.Soon() end end)
A:On("PLAYER_REGEN_ENABLED", function() A.Soon() end)
A:On("GROUP_ROSTER_UPDATE", function() for i = #L.list, 1, -1 do if not L.UnitOf(L.list[i].name) then L.by[L.list[i].name] = nil; table.remove(L.list, i) end end if not L.Channel() then L.listening = false; if card then card:Hide() end end A.Soon(); if #L.list > 0 then A.Places() end end)

-- ---------------------------------------------------------------- for the people being summoned: a small card, every class
local function cardShow(t, sub, button)
  if not A.db.card then return end
  if not card then
    card = U.Panel(UIParent, "bg", "accent", 0.95); card:SetSize(270, 62); card:SetFrameStrata("MEDIUM"); card:EnableMouse(true)
    card.t = U.Text(card, 14, "accent", true); card.t:SetPoint("TOPLEFT", 12, -10); card.s = U.Text(card, 12, "text"); card.s:SetPoint("TOPLEFT", 12, -32)
    card.ask = U.Button(card, "I need one", 84, function() if L.Say("123") then card.asked = true; cardShow("You asked for a summon", "Waiting for your place in line.") end end, 24); card.ask:SetPoint("BOTTOMRIGHT", -10, 9)
    card.x = U.Button(card, "", 20, function() card:Hide() end, 18); card.x:SetPoint("TOPRIGHT", -6, -6); U.Pic(card.x, "cross", 8, "button"):SetPoint("CENTER")
    A:Piece("card", card, "Convene card", 0, 260, { on = function() return A.db.card end })
  end
  card.t:SetText(t); card.s:SetText(sub or ""); card.ask:SetShown(button == true); card:Show()
end
A:Listen("SUMMONS", function(who, zone) if not L.Warlock() then cardShow("Summons are up", who .. (zone ~= "" and " at " .. zone or ""), true) end end)
A:Listen("PLACE", function(n, who) cardShow(n == 1 and "You are next" or "Number " .. n .. " in line", who .. " is summoning.") end)
A:On("CONFIRM_SUMMON", function() L.Send("O"); if card then cardShow("Your summon is here", "Accept it in the game's window.") end end)
local function hook(t, k, code) if type(t) == "table" and type(rawget(t, k)) == "function" then hooksecurefunc(t, k, function() if A:Live() then L.Send(code); if card then card:Hide() end end end) end end
function A.Fake() return { { name = "Borin", state = "casting", class = "WARRIOR", group = 1 }, { name = "Tamsin", state = "waiting", class = "PRIEST", group = 2, zone = "Ironforge" }, { name = "Oswin", state = "waiting", class = "HUNTER", group = 3, zone = "Stormwind" }, { name = "Elspeth", state = "offered", class = "MAGE", group = 1 }, { name = "Garrick", state = "declined", class = "ROGUE", group = 5 }, { name = "Wren", state = "accepted", class = "DRUID", group = 6 } } end
function A.OnArrange(on) if on then if L.Warlock() then A.Open(true) end cardShow("Number 2 in line", "Tamsin is summoning.") elseif card then card:Hide() end A.Soon() end
A.view = function() return win, rows, card end

local function preview(box)
  local f, p = newWindow(box, false), {}
  f:SetPoint("CENTER")
  return function() local n = draw(f, A.Fake(), function(i) p[i] = p[i] or person(f, i, false); return p[i] end, false, { shards = 7, eta = 200, all = 12, near = 3, up = true }); for i = n + 1, #p do p[i]:Hide() end f:SetScale(math.min(1, 226 / f:GetHeight(), ((box:GetWidth() or 700) - 20) / f:GetWidth())) end
end
local function edit(path, label, hint) return { "custom", 44, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(label); local e = U.Edit(row, 430, hint, function(v) A:Set(path, v) end); e:SetPoint("RIGHT", -14, 0); function e:Read() if not e.box:HasFocus() then e.box:SetText(A:Get(path)) end end return e end } end
local pages = {
  { name = "The list", { "button", function() A.Open(true) end, "Open the list", "Open" }, { "choice", "style", "Look", { { "list", "The list" }, { "strip", "The strip" }, { "board", "The raid board" }, { "circle", "The circle" } } }, { "choice", "first", "Who goes first", { { "asked", "Who asked first" }, { "warlock", "Warlocks" }, { "role", "Healers and tanks" } }, hint = "Right-click a name to put somebody first yourself." },
    { "slider", "w", "Width", 240, 900, 10 }, { "slider", "h", "Height of a row", 18, 40, 1, show = function() return A.db.style == "list" or A.db.style == "board" end }, { "toggle", "warn", "Warn about shards and clickers" }, { "slider", "low", "Few shards from", 0, 20, 1, adv = true }, { "slider", "silence", "Silence counts as no after", 30, 240, 10, function(v) return v .. " s" end, adv = true },
    { "toggle", "open", "Open by itself when somebody asks" }, { "toggle", "sound", "Sound when somebody asks" }, { "toggle", "hideFight", "Hide during fights" } },
  { name = "Words", { "text", "People in your group type 123 to ask and -123 to leave the line. In your messages {name}, {next} and {zone} are filled in." }, edit("sayUp", "Summons are up"), edit("sayNow", "When you summon"), edit("sayNext", "Say next"), edit("sayHelp", "Need clickers"),
    { "toggle", "words", "Other words count too", hint = "Only when that is all they wrote." }, edit("wordList", "Those words, with commas"), { "toggle", "tellPlace", "Whisper people their place in line" } },
  { name = "Being summoned", { "toggle", "card", "A small card on every character", hint = "Shows when a warlock with Convene is summoning: ask with one click, see your place in line." } },
}
local editor = { grip = function(_, id) return id == "*" and { h = "h" } or nil end, parts = { sign = { "first" }, name = { "h" }, word = { "words", "silence" } }, kinds = { { "person", "A person" } }, make = function(h) local b = person(h, 1, false); b:SetPoint("CENTER"); return b end, size = function() return 300, A.db.h end,
  draw = function(b) b:SetSize(300, A.db.h); fill(b, A.Fake()[1], false); b.name:SetPoint("RIGHT", -150, 0); A:Fit(b, "person") end,
  rows = function() return { { "choice", "style", "Look", { { "list", "The list" }, { "strip", "The strip" }, { "board", "Raid board" }, { "circle", "The circle" } } }, { "slider", "w", "Width", 240, 900, 10 }, { "slider", "h", "Height of a row", 18, 40, 1 } } end }
A:Setup({ editor = editor, name = "Convene", slug = "convene", rev = 4, version = "0.3.1", slash = { "convene", "summon" }, words = "list", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 236,
  command = function(w) if w == "list" then A.Open(); return true end end,
  start = function() pcall(C_ChatInfo.RegisterAddonMessagePrefix, L.PREFIX); pcall(C_ChatInfo.RegisterAddonMessagePrefix, L.OLD); hook(rawget(_G, "C_SummonInfo"), "ConfirmSummon", "A"); hook(rawget(_G, "C_SummonInfo"), "CancelSummon", "D") end })
