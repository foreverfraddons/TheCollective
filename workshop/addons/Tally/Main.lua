-- Tally: up to four meters, three looks, and the spells behind a number.
local _, A = ...
local U, R = A.UI, A.R
local secret, plain = A.Secret, A.Plain
local MAX, meters, job, fight = 4, {}, nil, false
local STYLES = { { "solid", "Solid" }, { "panel", "Panel" }, { "quiet", "Quiet" } }
local WHEN = { { "always", "Always" }, { "group", "In a group" }, { "fight", "In a fight, and a while after" }, { "both", "In a group, in a fight" } }
local RIGHT = { { "auto", "Per second, then the share" }, { "rate", "Always per second" }, { "share", "The share, after the fight" }, { "none", "Nothing" } }
local MODES = {}; for i, m in ipairs(R.MODES) do MODES[i] = { m[2], m[3] } end
local function meter(on, mode) return { on = on, mode = mode, fight = "Current", w = 240, h = 190 } end
local defaults = { meters = { meter(true, "dmg"), meter(false, "heal"), meter(false, "taken"), meter(false, "dps") }, style = "solid", row = 22, gap = 1, fs = 12, back = 0.95, icon = false, rank = false, right = "auto", when = "always", stay = 20, me = true, fit = true, hideGame = true, enable = true, top = 5 }
local function look(id, name, about, row, gap, back, rank) return { id = id, name = name, about = about, values = { style = id, row = row, gap = gap, back = back, rank = rank, fs = 12, icon = false } } end
local looks = {
  look("solid", "Solid", "Full bars in class colours, like the unit frames.", 22, 1, 0.95, false),
  look("panel", "Panel", "A window like the others: names over a thin bar.", 27, 3, 0.95, true),
  look("quiet", "Quiet", "No window. Names and thin lines, the title comes when you point at it.", 22, 2, 0, false),
}
local function M(i) return A.db.meters[i] end
local function head() return math.floor(A.db.fs * 1.75 + 0.5) end
local function classHex(c) c = plain(c); return c and c ~= "" and U.ClassHex(c) or nil end

-- ---------------------------------------------------------------- a row
local function newRow(parent)
  local r = CreateFrame("Button", nil, parent)
  r.bar = U.Bar(r, "soft", 0.55); r.bar:SetAllPoints(); r.over = CreateFrame("Frame", nil, r); r.over:SetAllPoints()
  r.icon = r.over:CreateTexture(nil, "ARTWORK"); r.rank = U.Text(r.over, 12, "soft"); r.name = U.NameText(r.over, 12); r.amt = U.Text(r.over, 12, "text", true); r.right = U.Text(r.over, 12, "text", true)
  r.amt:SetJustifyH("RIGHT"); r.right:SetJustifyH("RIGHT"); r.name:SetWordWrap(false); r.name:SetMaxLines(1)
  A:Part(r, "bar", "Bar", r.bar, { bar = true, hue = function() return r.hex end }); A:Part(r, "name", "Name", r.name, { text = true, hue = function() return r.hex end }); A:Part(r, "amt", "Number", r.amt, { text = true }); A:Part(r, "right", "Per second or share", r.right, { text = true }); A:Part(r, "rank", "Place in the list", r.rank, { text = true }); A:Part(r, "icon", "Class picture", r.icon)
  r.lit = U.Flat(r.over, "text", 0.07, "BORDER"); r.lit:SetAllPoints(); r.lit:Hide()
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  return r
end
local function dress(r)          -- how a row stands in the look of now
  local d, s = A.db, A.db.style; local fs, solid = d.fs, d.style == "solid"
  local sig = table.concat({ s, d.row, fs, d.icon and 1 or 0, d.rank and 1 or 0, r.two and 1 or 0 }, ",")
  if r.sig ~= sig then
    r.sig = sig
    U.OwnTex(r.bar, solid and "matte" or nil)
    r.name:SetFont(U.NameFont(), fs, solid and "OUTLINE" or ""); for _, t in ipairs({ r.amt, r.right, r.rank }) do t:SetFont(t == r.rank and U.FONT or U.BOLD, fs, solid and "OUTLINE" or "") end
    for _, t in ipairs({ r.name, r.amt, r.right, r.rank }) do U.Drop(t, s ~= "panel") end
    r.bar:ClearAllPoints(); r.over:ClearAllPoints(); r.over:SetPoint("TOPLEFT"); r.over:SetPoint("TOPRIGHT")
    if solid then r.bar:SetAllPoints(); r.over:SetPoint("BOTTOM") else local h = s == "panel" and 5 or 3; r.bar:SetPoint("BOTTOMLEFT"); r.bar:SetPoint("BOTTOMRIGHT"); r.bar:SetHeight(h); r.over:SetPoint("BOTTOM", 0, h) end
    local x = solid and 6 or 1
    r.icon:SetShown(d.icon); local q = math.max(8, d.row - (solid and 4 or 9)); r.icon:SetSize(q, q); r.icon:ClearAllPoints(); r.icon:SetPoint("LEFT", solid and 3 or 0, 0); if d.icon then x = q + (solid and 7 or 4) end
    r.rank:SetShown(d.rank); r.rank:ClearAllPoints(); r.rank:SetPoint("LEFT", x, 0); if d.rank then x = x + fs * 1.5 end
    r.right:ClearAllPoints(); r.right:SetPoint("RIGHT", solid and -6 or -1, 0); r.right:SetWidth(fs * 3.4)
    r.amt:ClearAllPoints(); if r.two then r.amt:SetPoint("RIGHT", r.right, "LEFT", -3, 0) else r.amt:SetPoint("RIGHT", solid and -6 or -1, 0) end r.amt:SetWidth(fs * 4.4)
    r.name:ClearAllPoints(); r.name:SetPoint("LEFT", x, 0); r.name:SetPoint("RIGHT", r.amt, "LEFT", -4, 0)
  end
end
local GREY = "8f8a80"
local function ink(r, hex)
  r.hex = hex or GREY; local a, b, c = U.Hex(r.hex); local solid = A.db.style == "solid"; local q = solid and 0.7 or 1
  r.bar:SetStatusBarColor(a * q, b * q, c * q); if solid then r.name:SetTextColor(1, 1, 1) else r.name:SetTextColor(a, b, c) end A.E.Hue(r)
end
local function picture(r, class)
  if not A.db.icon then return end
  local at = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
  if r.spell ~= nil then local ok, t = pcall(C_Spell.GetSpellTexture, r.spell); r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); if ok and t ~= nil then r.icon:SetTexture(t) else r.icon:SetTexture(nil) end elseif at then r.icon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"); r.icon:SetTexCoord(at[1], at[2], at[3], at[4]) else r.icon:SetTexture(nil) end
end
-- write: one line. v: { name, amount, right, hex, share (0-1, or value and most, which may be hidden), rank }
local function write(r, v)
  if (v.right ~= nil) ~= (r.two or false) then r.two = v.right ~= nil end
  dress(r); ink(r, v.hex); picture(r, v.class)
  -- (hidden values: only ever asked whether they are there)
  if v.name == nil then r.name:SetText("?") else r.name:SetText(v.name) end if v.amount == nil then r.amt:SetText("") else r.amt:SetText(v.amount) end r.right:SetShown(v.right ~= nil); if v.right == nil then r.right:SetText("") else r.right:SetText(v.right) end r.rank:SetText(v.rank and tostring(v.rank) or "")
  if not pcall(r.bar.SetMinMaxValues, r.bar, 0, v.most) then r.bar:SetMinMaxValues(0, 1) end if v.value == nil or not pcall(r.bar.SetValue, r.bar, v.value) then r.bar:SetValue(0) end
end

-- ---------------------------------------------------------------- a meter
local function fightWord(i)
  local c, w = M(i), meters[i]; local t
  if c.fight == "Overall" then t = "All fights" elseif type(c.fight) == "number" then t = w.fightName or "Fight" else t = fight and "This fight" or "Last fight" end
  return w.long and t .. ", " .. R.Clock(w.long) or t
end
local function words(i) local w = meters[i]; if w.who then return w.who.name, "Back" end return R.by[M(i).mode][3], fightWord(i) end
local function modeMenu(i, at) U.Menu(at, MODES, M(i).mode, function(v) meters[i].who, meters[i].from = nil, 0; A:Set("meters." .. i .. ".mode", v) end) end
local function fightMenu(i, at)
  local l = { { "Current", "This fight, or the last one" }, { "Overall", "All fights together" } }; for _, f in ipairs(R.Fights()) do if #l < 14 then l[#l + 1] = { f[1], f[2] .. (f[3] and "  |cffa6a6a6" .. R.Clock(f[3]) .. "|r" or "") } end end
  U.Menu(at, l, M(i).fight, function(v) meters[i].who, meters[i].from = nil, 0; A:Set("meters." .. i .. ".fight", v) end)
end
local CHAT = { { "SAY", "Say" }, { "PARTY", "Party" }, { "RAID", "Raid" }, { "INSTANCE_CHAT", "Instance" }, { "GUILD", "Guild" }, { "OFFICER", "Officers" }, { "WHISPER", "Whisper your target" } }
local function open(ch)
  if ch == "PARTY" then return IsInGroup() elseif ch == "RAID" then return IsInRaid() elseif ch == "INSTANCE_CHAT" then return IsInGroup(LE_PARTY_CATEGORY_INSTANCE or 2) elseif ch == "GUILD" or ch == "OFFICER" then return IsInGuild()
  elseif ch == "WHISPER" then return UnitExists("target") and UnitIsPlayer("target") and not plain(UnitIsUnit("target", "player"), true) elseif ch == "SAY" then return (IsInInstance()) and true or false end
end
function A.Lines(i)          -- what a post says; nil and why not
  local w = meters[i]; local c, m = M(i), R.by[M(i).mode]
  if InCombatLockdown() then return nil, "the game keeps the numbers hidden during a fight. Post them afterwards." end
  local s, l, can = nil, nil, nil; if w.who then s, l, can = R.Spells(w.is or c.fight, m, w.who) else s = R.Session(c.fight, m); l, can = R.List(s, m) end
  if not l or #l == 0 or not can and c.mode ~= "deaths" then return nil, "there is nothing to post yet." end
  local o = { ("Tally: %s%s (%s)"):format(w.who and w.who.name .. ", " or "", m[3], fightWord(i)) }
  for n = 1, math.min(A.db.top, #l) do
    local x = l[n]; local name; if w.who then local more; name, more = R.Spell(x); if more then name = name .. " (" .. more .. ")" end else name = R.Name(x.name, plain(x.classFilename, "") ~= "") or "?" end
    local v; if c.mode == "deaths" then local t = plain(x.deathTimeSeconds); v = t and t >= 0 and R.Clock(t) or "" elseif m.first and not w.who then v = R.Short(x.amountPerSecond) else v = R.Short(x.totalAmount); if m.second and not w.who then v = v .. " (" .. R.Short(x.amountPerSecond) .. ")" end end
    o[#o + 1] = n .. ". " .. name .. "  " .. v
  end
  return o
end
function A.Post(i, ch)
  if not open(ch) then A:Print(({ PARTY = "you are not in a group.", RAID = "you are not in a raid.", INSTANCE_CHAT = "you are not in an instance group.", GUILD = "you are not in a guild.", OFFICER = "you are not in a guild.", WHISPER = "target a player first.", SAY = "addons may only use /say inside dungeons and raids." })[ch]) return end
  local l, why = A.Lines(i); if not l then A:Print(why) return end
  local to = ch == "WHISPER" and GetUnitName("target", true) or nil
  for n, t in ipairs(l) do C_Timer.After((n - 1) * 0.2, function() C_ChatInfo.SendChatMessage(t, ch, nil, to) end) end
end
local function free() for i = 1, MAX do if not M(i).on then return i end end end
local function moreMenu(i, at)
  local l = { { "post", "Post to chat ..." }, { "clear", "Clear all fights" } }
  if free() then l[#l + 1] = { "add", "Another meter" } end local n = 0; for k = 1, MAX do if M(k).on then n = n + 1 end end if n > 1 then l[#l + 1] = { "close", "Close this one" } end
  l[#l + 1] = { "move", "Layout Editor" }; l[#l + 1] = { "set", "Settings" }
  U.Menu(at, l, nil, function(v)
    if v == "post" then C_Timer.After(0, function() U.Menu(at, CHAT, nil, function(ch) A.Post(i, ch) end) end)
    elseif v == "clear" then for _, w in ipairs(meters) do w.who, w.from = nil, 0 end for k = 1, MAX do if type(M(k).fight) == "number" then M(k).fight = "Current" end end R.Reset(); A.DrawAll()
    elseif v == "add" then A.Another(i) elseif v == "close" then A:Set("meters." .. i .. ".on", false) elseif v == "move" then A:Arrange(true) else A:ToggleWindow() end
  end)
end
local function tip(i, r)
  local x, w = r.src, meters[i]; if not x or w.who or A.arranging then return end
  local m = R.by[M(i).mode]; GameTooltip:SetOwner(r, "ANCHOR_LEFT"); GameTooltip:SetText(m[3], U.Hex(U.c.gold)); local hint = "Click for its spells."
  if m[2] == "deaths" then hint = "Click for what happened."
  elseif InCombatLockdown() and not x.isLocalPlayer then hint = "The game shows other people's spells after the fight."
  else
    local s, l = R.Spells(w.is or M(i).fight, m, { guid = plain(x.sourceGUID), creature = plain(x.sourceCreatureID), mine = x.isLocalPlayer })
    for n = 1, math.min(5, #(l or {})) do pcall(function() local a, more = R.Spell(l[n]); if more then a = a .. " |cffa6a6a6" .. more .. "|r" end GameTooltip:AddDoubleLine(a, R.Short(l[n].totalAmount), 1, 1, 1, 1, 1, 1) end) end
  end
  GameTooltip:AddLine(hint, 0.65, 0.65, 0.65); GameTooltip:Show()
end
local draw, walkAll
local function pick(i, r)
  local w, c = meters[i], M(i); GameTooltip:Hide()
  if w.who then w.who, w.from = nil, 0; draw(i) return end
  local x = r.src; if not x then return end
  if c.mode == "deaths" then local id = plain(x.deathRecapID); local fn = rawget(_G, "OpenDeathRecapUI"); if id and id ~= 0 and fn and not InCombatLockdown() then pcall(fn, id) end return end
  if InCombatLockdown() and not x.isLocalPlayer then A:Print("other people's spells can be seen after the fight.") return end
  local name = x.isLocalPlayer and UnitName("player") or R.Name(x.name, plain(x.classFilename, "") ~= "") or "?"
  w.who = { guid = plain(x.sourceGUID), creature = plain(x.sourceCreatureID), mine = x.isLocalPlayer or nil, class = plain(x.classFilename), name = name }; w.from = 0; draw(i)
end
local function build(i)
  local f = CreateFrame("Frame", i and "TallyMeter" .. i or nil, UIParent); f.rows, f.from = {}, 0; if i then f:SetFrameStrata("LOW"); f:SetClampedToScreen(true) end
  f.bg = U.Round(f, "bg", 1); f.edge = U.Edge(f, "foot", 1)
  f.head = CreateFrame("Frame", nil, f); f.head:SetPoint("TOPLEFT"); f.head:SetPoint("TOPRIGHT")
  f.title = U.Text(f.head, 12, "text", true); f.fight = U.Text(f.head, 12, "soft", true); f.fight:SetJustifyH("RIGHT"); f.rule = U.Flat(f.head, "line", 1, "BORDER"); f.rule:SetHeight(1); f.rule:SetPoint("BOTTOMLEFT", 6, 0); f.rule:SetPoint("BOTTOMRIGHT", -6, 0)
  A:Part(f, "title", "What it shows", f.title, { text = true }); A:Part(f, "fight", "Which fight", f.fight, { text = true })
  f.list = CreateFrame("Frame", nil, f); f.none = U.Text(f, 12, "soft"); f.none:SetPoint("TOP", f.list, 0, -6); f.none:SetJustifyH("CENTER"); f.none:SetWordWrap(true)
  if not i then return f end
  local function over(b, t, key) b:SetScript("OnEnter", function() U.Wear(t, "gold") end); b:SetScript("OnLeave", function() U.Wear(t, key()) end) end
  f.b1 = CreateFrame("Button", nil, f.head); f.b1:SetPoint("TOPLEFT"); f.b1:SetPoint("BOTTOMRIGHT", f.head, "BOTTOM", 10, 0); f.b2 = CreateFrame("Button", nil, f.head); f.b2:SetPoint("TOPLEFT", f.head, "TOP", 10, 0); f.b2:SetPoint("BOTTOMRIGHT")
  for _, b in ipairs({ f.b1, f.b2 }) do b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
  over(f.b1, f.title, function() return A.db.style == "panel" and "accent" or "text" end); over(f.b2, f.fight, function() return A.db.style == "panel" and "button" or "soft" end)
  f.b1:SetScript("OnClick", function(_, b) if b == "RightButton" then moreMenu(i, f.b1) elseif f.who then f.who = nil; f.from = 0; draw(i) else modeMenu(i, f.b1) end end)
  f.b2:SetScript("OnClick", function(_, b) if b == "RightButton" then moreMenu(i, f.b2) elseif f.who then f.who = nil; f.from = 0; draw(i) else fightMenu(i, f.b2) end end)
  U.Hint(f.b1, "What it shows", "Click to choose. Right-click: post to chat, clear, another meter, settings."); U.Hint(f.b2, "Which fight", "Click to choose. Right-click: post to chat, clear, another meter, settings.")
  f:EnableMouseWheel(true); f:SetScript("OnMouseWheel", function(_, d) f.from = math.max(0, f.from - d); draw(i) end)
  f.fix = CreateFrame("Button", nil, f); f.fix:SetAllPoints(f.list); f.fix:SetScript("OnClick", function() R.Enable(); C_Timer.After(0.5, function() draw(i) end) end); f.fix:Hide()
  return f
end
local function row(f, n, i)
  local r = f.rows[n]; if r then return r end
  r = newRow(f.list); f.rows[n] = r
  if i then
    r:SetScript("OnEnter", function() r.lit:Show(); tip(i, r) end); r:SetScript("OnLeave", function() r.lit:Hide(); GameTooltip:Hide() end)
    r:SetScript("OnClick", function(_, b) if b == "RightButton" then if f.who then pick(i, r) else moreMenu(i, r) end else pick(i, r) end end)
  end
  return r
end
local function shape(f, c)          -- the frame of it in the look of now
  local d = A.db; local s, hh = d.style, head(); local pad = s == "solid" and 1 or s == "panel" and 8 or 0
  f:SetSize(c.w, c.h); f.head:SetHeight(hh + (s == "panel" and 4 or 0))
  for _, t in ipairs({ f.title, f.fight }) do t:SetFont(U.BOLD, t == f.fight and d.fs - 1 or d.fs, s == "quiet" and "OUTLINE" or ""); t:ClearAllPoints(); U.Drop(t, s == "quiet") end
  local x = s == "solid" and 7 or s == "panel" and 9 or 1; f.title:SetPoint("LEFT", x, 0); f.fight:SetPoint("RIGHT", -x, 0); f.title:SetPoint("RIGHT", f.fight, "LEFT", -6, 0); f.title:SetWordWrap(false)
  U.Wear(f.title, s == "panel" and "accent" or "text"); U.Wear(f.fight, s == "panel" and "button" or "soft"); f.rule:SetShown(s == "panel")
  U.Wear(f.bg, s == "solid" and "foot" or "bg", d.back, "tint"); f.edge:Key(s == "panel" and "line" or "foot", d.back > 0 and 1 or 0)
  f.list:ClearAllPoints(); f.list:SetPoint("TOPLEFT", pad, -f.head:GetHeight() - (s == "panel" and 4 or 0)); f.list:SetPoint("BOTTOMRIGHT", -pad, s == "panel" and 6 or 1); f.none:SetWidth(math.max(60, c.w - 24))
  f.pad = f.head:GetHeight() + (s == "panel" and 10 or 1)
  return math.max(1, math.floor((c.h - f.pad + d.gap) / (d.row + d.gap)))
end
-- lines: { ... } as write() takes them; n places from the top; the ground is as high as they need
local function lay(f, c, lines, most, i)
  local d = A.db; local n = 0
  for k = 1, math.min(#lines, most) do
    local r = row(f, k, i); local v = lines[k]; n = k; r:SetHeight(d.row); r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -(k - 1) * (d.row + d.gap)); r:SetPoint("RIGHT")
    r.src, r.spell = v.src, v.spell; write(r, v); A:Fit(r, "row"); r:Show()
  end
  for k = n + 1, #f.rows do f.rows[k]:Hide(); f.rows[k].src = nil end
  local tall = d.fit and not A.arranging and f.pad + math.max(n * (d.row + d.gap) - d.gap, n == 0 and d.row + 10 or 0) + 1 or c.h
  f.bg:ClearAllPoints(); f.bg:SetPoint("TOPLEFT"); f.bg:SetPoint("TOPRIGHT"); f.bg:SetHeight(math.min(tall, c.h)); if not f.edged then f.edged = true; f.edge.t:ClearAllPoints(); f.edge.t:SetPoint("TOPLEFT", f.bg, -1, 1); f.edge.t:SetPoint("BOTTOMRIGHT", f.bg, 1, -1) end
  A:Fit(f, "meter")
end
local function right(m, can, amount, rate, total)
  local want = A.db.right; if want == "none" or m.count or m[2] == "deaths" then return nil end
  if (want == "share" or want == "auto") and can and plain(total) and total > 0 then return ("%d%%"):format(amount / total * 100 + 0.5) end
  if m.second and not m.first and want ~= "share" then return R.Short(rate) end
end
function draw(i)
  local f, c = meters[i], M(i); if not (f and c) or A.pretend then return end
  local most = shape(f, c); local m = R.by[c.mode]; local lines, why = {}, R.Trouble()
  local s, is = R.Session(c.fight, m); f.is = is
  if type(c.fight) == "number" and not s then c.fight = "Current"; s, is = R.Session("Current", m); f.is = is end
  if type(c.fight) == "number" then for _, q in ipairs(R.Fights()) do if q[1] == c.fight then f.fightName = q[2] end end end
  local long = s and plain(s.durationSeconds); f.long = long and long > 0 and long or nil
  if f.who and s then
    local t, l, can = R.Spells(is, m, f.who)
    if t then local hex = classHex(f.who.class)
      for n, x in ipairs(l) do
        local name, more = R.Spell(x); if more then name = name .. " |cffa6a6a6" .. more .. "|r" end
        lines[n] = { name = name, amount = R.Short(x.totalAmount), right = right(m, can, x.totalAmount, x.amountPerSecond, t.totalAmount), value = x.totalAmount, most = t.maxAmount, hex = hex, rank = n, spell = x.spellID }
      end
    end
    if #lines == 0 then f.said = fight and "Other people's spells come after the fight." or "Nothing more is known about this one." end
  else
    local l, can = R.List(s, m)
    for n, x in ipairs(l) do
      local name = x.name; if plain(name) then name = R.Name(name, plain(x.classFilename, "") ~= "") end
      local amount = R.Short(m.first and x.amountPerSecond or x.totalAmount); local v, mo = x.totalAmount, s.maxAmount
      if c.mode == "deaths" then local t = plain(x.deathTimeSeconds); amount = t and t >= 0 and R.Clock(t) or ""; v, mo = 1, 1 end
      lines[n] = { src = x, name = name, amount = amount, right = right(m, can, x.totalAmount, x.amountPerSecond, s.totalAmount), value = v, most = mo, hex = classHex(x.classFilename), class = plain(x.classFilename), rank = n, mine = x.isLocalPlayer }
    end
    f.said = nil
  end
  -- the wheel turns the list; you are always in it
  f.from = A.Clamp(f.from, 0, math.max(0, #lines - most)); local all = #lines
  if f.from > 0 then for _ = 1, f.from do table.remove(lines, 1) end end
  if A.db.me and all > most and f.from == 0 and c.mode ~= "deaths" then for n = most + 1, #lines do if lines[n].mine then lines[most] = lines[n] end end end
  local a, b = words(i); f.title:SetText(a); f.fight:SetText(b)
  f.none:SetShown(#lines == 0); f.none:SetText(why or f.said or fight and "Counting ..." or c.mode == "deaths" and "Nobody died." or "Nothing counted yet."); f.fix:SetShown(why ~= nil and why:find("Click") ~= nil)
  if A.db.style == "quiet" then local on = A.arranging or f.near; f.head:SetAlpha(on and 1 or 0); if #lines == 0 and not on and not why then f.none:Hide() end else f.head:SetAlpha(1) end
  lay(f, c, lines, most, i)
end
A.Draw = function(i) A.Try(draw, i) end

-- ---------------------------------------------------------------- when they show, and how often they are drawn
local ended = -1000
local function wanted(i)
  if not (A:Live() and M(i).on) then return false end
  local w = A.db.when; if w == "always" or A.arranging or A.pretend then return true end
  local hot = fight or GetTime() - ended < A.db.stay
  if w == "group" then return IsInGroup() elseif w == "fight" then return hot end return IsInGroup() and hot
end
function A.DrawAll() for i, f in ipairs(meters) do local on = wanted(i) and true or false; f:SetShown(on); if on then A.Draw(i) end end end
local tock = 0
local function tick(dt)
  tock = tock + dt; local late
  for i, f in ipairs(meters) do
    if f:IsShown() then local near = f:IsMouseOver() and true or nil; if near ~= f.near then f.near = near; if A.db.style == "quiet" then A.Draw(i) end end end
  end
  if tock >= (fight and 0.5 or 3) then tock = 0; late = true end
  if late then A.DrawAll(); if A.db.hideGame then walkAll(true) end end          -- (the game gives every new row of its own the mouse again)
end
local soon
local function later() if soon then return end soon = true; C_Timer.After(0.3, function() soon = nil; if A:Live() then A.DrawAll() end end) end
-- the game's own windows step aside. (Seen through and without a mouse; the game needs them running, they are where the numbers come from.)
local GAME, was = { "DamageMeter", "DamageMeterSessionWindow1", "DamageMeterSessionWindow2", "DamageMeterSessionWindow3" }, setmetatable({}, { __mode = "k" })
local function walk(f, off)
  if f.IsForbidden and f:IsForbidden() then return end
  if off then if f.IsMouseEnabled and f:IsMouseEnabled() then was[f] = true; f:EnableMouse(false) end elseif was[f] then f:EnableMouse(true); was[f] = nil end
  for _, k in ipairs({ f:GetChildren() }) do walk(k, off) end
end
function walkAll(off) for _, n in ipairs(GAME) do local f = rawget(_G, n); if type(f) == "table" and f.GetChildren and not (InCombatLockdown() and f:IsProtected()) then A.Try(walk, f, off) end end end
local function gameOwn() local off = A:Live() and A.db.hideGame and true or false; A:Safe("game", function() A.Veil(GAME, off); walkAll(off) end) end
A.GameOwn = gameOwn
function A.OnOn() fight = InCombatLockdown() and true or false; if A.db.enable then R.Enable() end job = job or A:Every(0.15, tick) end
function A.OnOff() job = A:Stop(job); for _, f in ipairs(meters) do f:Hide() end A.pretend = nil; gameOwn() end
function A.OnRefresh() gameOwn(); if A.pretend then A.Example() else A.DrawAll() end end
function A.OnArrange() A.DrawAll() end
A:On("PLAYER_REGEN_DISABLED", function() fight = true; for _, f in ipairs(meters) do f.who = f.who and f.who.mine and f.who or nil end tock = 0; later() end)
A:On("PLAYER_REGEN_ENABLED", function() fight = false; ended = GetTime(); later() end)
for _, e in ipairs({ "DAMAGE_METER_RESET", "DAMAGE_METER_CURRENT_SESSION_UPDATED", "DAMAGE_METER_COMBAT_SESSION_UPDATED" }) do A:On(e, function() if not fight then later() end end) end
A:On("GROUP_ROSTER_UPDATE", later); A:On("PLAYER_ENTERING_WORLD", function() C_Timer.After(2, function() if A:Live() then gameOwn(); A.DrawAll() end end) end)
A:Listen("SETTING", function(p) if p == "enable" and A.db.enable then R.Enable() end end)
function A.Another(from)
  local n = free(); if not n then A:Print("four meters is the most.") return end
  local have = {}; for i = 1, MAX do if M(i).on then have[M(i).mode] = true end end
  local c = M(n); c.on = true; c.fight = "Current"; for _, m in ipairs({ "dmg", "heal", "taken", "int", "deaths" }) do if have[c.mode] and not have[m] then c.mode = m end end
  local p = from and A.pieces["m" .. from]; if p then c.w, c.h = M(from).w, M(from).h; local x, y = A.Spot(p.frame); if x then local W = UIParent:GetWidth() / 2; local s = x > 0 and -1 or 1; if math.abs(x + s * (c.w + 8)) + c.w / 2 > W then s = -s end A.db.pos["m" .. n] = { A.Round(x + s * (c.w + 8)), A.Round(y) }; A.db.ties["m" .. n] = nil end end
  A:Place("m" .. n); A:Changed("meters"); if A.arranging then A:Arrange(false, true); A:Arrange(true, true) end
end

-- ---------------------------------------------------------------- examples, for the picture and the editor
local DEMO = { { "Tamsin", "MAGE", 18480, 220 }, { "Corwin", "WARLOCK", 15960, 190 }, { "Wren", "HUNTER", 14700, 175 }, { "Borin", "WARRIOR", 9240, 110 }, { "Ivy", "DRUID", 2520, 30 } }
local function demo(share) local o, m = {}, R.by.dmg; for n, x in ipairs(DEMO) do o[n] = { name = x[1], amount = R.Short(x[3]), right = share and right(m, true, x[3], x[4], 60900) or not share and tostring(x[4]) or nil, value = x[3], most = 18480, hex = U.ClassHex(x[2]), class = x[2], rank = n } end return o end
local function example(f, c) local most = shape(f, c); f.title:SetText("Damage done"); f.fight:SetText("Last fight, 1:24"); f.none:Hide(); f.head:SetAlpha(1); lay(f, c, demo(true), most) end
local function preview(box) local f = build(); f:SetParent(box); return function() local c = { w = 250, h = 5 * (A.db.row + A.db.gap) + head() + 18 }; f:ClearAllPoints(); f:SetPoint("CENTER"); example(f, c) end end

-- ---------------------------------------------------------------- settings
local function pc(v) return ("%d%%"):format(v * 100 + 0.5) end
local pages = { { name = "Meters", inEditor = true } }
for i = 1, MAX do
  local p, show = "meters." .. i .. ".", function() return M(i).on end; local g = pages[1]
  g[#g + 1] = { "head", "Meter " .. i }; g[#g + 1] = { "toggle", p .. "on", "Show it" }; g[#g + 1] = { "choice", p .. "mode", "Counts", MODES, show = show }
  g[#g + 1] = { "slider", p .. "w", "Width", 140, 600, 1, show = show }; g[#g + 1] = { "slider", p .. "h", "Height", 50, 700, 1, show = show }
end
pages[2] = { name = "How it looks", { "choice", "style", "Kind", STYLES }, { "slider", "row", "Height of a row", 12, 48, 1 }, { "slider", "gap", "Space between rows", 0, 12, 1 }, { "slider", "fs", "Letters", 8, 24, 1 }, { "slider", "back", "Strength of the window", 0, 1, 0.05, pc },
  { "toggle", "icon", "Picture of the class or the spell" }, { "toggle", "rank", "Place in the list" }, { "choice", "right", "At the right", RIGHT, hint = "The share can only be known once a fight is over." }, { "toggle", "fit", "The window is only as high as its rows" } }
pages[3] = { name = "How it works", { "choice", "when", "Shows", WHEN }, { "slider", "stay", "Stays after a fight", 0, 120, 5, function(v) return v .. " sec" end, show = function() return A.db.when == "fight" or A.db.when == "both" end }, { "toggle", "me", "You are always in the list", hint = "In the last row when you are further down." },
  { "slider", "top", "Lines when you post to chat", 3, 15, 1 }, { "head", "The game's own meter" }, { "toggle", "hideGame", "Hide its windows" }, { "toggle", "enable", "Keep it switched on", hint = "Our numbers come from it. Off in the game's options means nothing to show." }, { "button", function() R.Reset(); A.DrawAll() end, "Clear all fights", "Clear" } }
local function sizes(i) return { { "choice", "meters." .. i .. ".mode", "Counts", MODES }, { "slider", "meters." .. i .. ".w", "Width", 140, 600, 1 }, { "slider", "meters." .. i .. ".h", "Height", 50, 700, 1 }, { "button", function() A.Another(i) end, "Another meter" }, { "button", function() A:Set("meters." .. i .. ".on", false) end, "Close this one", show = function() local n = 0; for k = 1, MAX do if M(k).on then n = n + 1 end end return n > 1 end } } end
local function panel(i) local o = sizes(i); o[#o + 1] = { "head", "How it looks" }; for _, l in ipairs(pages[2]) do o[#o + 1] = l end o[#o + 1] = { "head", "How it works" }; for _, l in ipairs(pages[3]) do if l[1] ~= "head" then o[#o + 1] = l end end return o end
local editor = { kinds = { { "meter", "The meter" }, { "row", "A row" } }, parts = function(k) return k == "row" and { name = { "fs" }, amt = { "fs" }, right = { "right" }, rank = { "rank" }, icon = { "icon" }, bar = { "row", "gap" } } or { title = { "fs" }, fight = { "fs" } } end,
  grip = function(k, id) return id == "*" and (k == "meter" and { w = "meters.1.w", h = "meters.1.h" } or { h = "row" }) or nil end,
  size = function(k) return M(1).w, k == "meter" and M(1).h or A.db.row end,
  make = function(h, k) local f = k == "meter" and build() or newRow(h); f:SetParent(h); f:ClearAllPoints(); f:SetPoint("CENTER"); return f end,
  draw = function(f, k) if k == "meter" then example(f, M(1)) else f:SetSize(M(1).w, A.db.row); local v = demo(true)[1]; v.right = v.right or "30%"; f.two = true; write(f, v); A:Fit(f, "row") end end }
-- the old CC Meter: what it showed and how big it was, taken over once
local function old()
  local g = A.sv.global; if g.took then return end g.took = true
  local o = rawget(_G, "CCMeterDB"); o = type(o) == "table" and type(o.global) == "table" and o.global; local m = o and type(o.meter) == "table" and o.meter; if not m then return end
  local c = M(1); if R.by[m.mode] then c.mode = m.mode end if tonumber(m.w) then c.w = A.Clamp(math.floor(m.w), 140, 600) end if tonumber(m.h) then c.h = A.Clamp(math.floor(m.h), 50, 700) end
  local at = m.at; if type(at) == "table" and tonumber(at[1]) and tonumber(at[2]) then A.db.pos.m1 = { A.Round(at[1] + c.w / 2 - UIParent:GetWidth() / 2), A.Round(at[2] - c.h / 2 - UIParent:GetHeight() / 2) } end
  if o.hideGameMeter == false then A.db.hideGame = false end if o.meterOn == false then A.db.on = false end if tonumber(m.shareLines) then A.db.top = A.Clamp(m.shareLines, 3, 15) end
end
local function check(db) for i = 1, MAX do local c = db.meters[i]; if not R.by[c.mode] then c.mode = "dmg" end if type(c.fight) ~= "number" and c.fight ~= "Overall" then c.fight = "Current" end end end
A:Setup({ editor = editor, name = "Tally", slug = "tally", rev = 1, version = "1.1.0", slash = { "tallymeters", "ccmeter" }, defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 190, check = check, words = "show, clear, post (party, raid, guild, say)",
  rival = function() local o = rawget(_G, "CCMeter"); return type(o) == "table" and o.ShowMeter and "the old CC Meter" or nil end,
  command = function(w, rest) if w == "clear" then R.Reset(); A.DrawAll(); A:Print("all fights cleared.") return true elseif w == "show" or w == "hide" then A:Set("meters.1.on", not M(1).on) return true
    elseif w == "post" then local ch = ({ party = "PARTY", raid = "RAID", guild = "GUILD", say = "SAY", officer = "OFFICER", instance = "INSTANCE_CHAT", whisper = "WHISPER" })[rest:lower()]; A.Post(1, ch or IsInRaid() and "RAID" or "PARTY") return true end end,
  start = function()
    for _, p in pairs(A.sv.profiles) do for _, c in pairs(type(p.meters) == "table" and p.meters or {}) do if type(c) == "table" and type(c.fight) == "number" then c.fight = "Current" end end end          -- (a single fight has another number after each login)
    old()
    for i = 1, MAX do
      local f = build(i); meters[i] = f; f:Hide(); f:SetSize(M(i).w, M(i).h)
      A:Piece("m" .. i, f, i == 1 and "Damage meter" or "Meter " .. i, 770 - (i - 1) % 2 * 248, -330 + math.floor((i - 1) / 2) * 198, { free = { "meters." .. i .. ".w", "meters." .. i .. ".h" }, on = function() return M(i).on end, panel = function() return panel(i) end })
    end
  end })
A.meters = meters
