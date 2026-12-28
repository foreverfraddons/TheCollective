-- Everybody In: the group headers, a layout for each size, the "everybody in?" bar, settings.
local _, A = ...
local U, F, K = A.UI, A.F, A.K
local P = A.Plain
local SIZES = { { "party", "Party", 5 }, { "r10", "Raid of 10", 10 }, { "r20", "Raid of 20", 20 }, { "r40", "Raid of 40", 40 } }
local head, fav, pets, spots, bar = nil, nil, nil, {}, nil
local pretend
local function size(look, w, h, font, per, col) return { look = look, w = w, h = h, gap = 3, font = font, power = true, role = true, grow = col or "down", sort = "group", hot = math.max(9, math.floor(h * 0.4)), pct = true, lvl = false, on = true } end
local defaults = { s = { party = size("bars", 190, 36, 13), r10 = size("bars", 150, 28, 12), r20 = size("seats", 80, 40, 11, 5, "right"), r40 = size("seats", 64, 32, 10, 5, "right") }, now = "party", percent = true, fade = true, far = 0.45, aggro = true, hots = true, hotMax = 3, dispel = true, wash = 25,
  me = true, pets = false, hide = true, check = true, clicks = A.Copy(K.DEFAULT), spells = {}, fav = {}, favOn = false }
local function look(id, name, about, t)
  local v = {}
  for _, s in ipairs(SIZES) do local c = t[s[1]]; for i, k in ipairs({ "look", "w", "h", "font", "grow" }) do v["s." .. s[1] .. "." .. k] = c[i] end local own = c[1] == "solid"; v["s." .. s[1] .. ".pct"], v["s." .. s[1] .. ".lvl"] = not own, own end
  return { id = id, name = name, about = about, values = v }
end
local B4, S4 = { party = { "bars", 190, 36, 13, "down" }, r10 = { "bars", 150, 28, 12, "down" }, r20 = { "bars", 120, 24, 11, "down" }, r40 = { "bars", 112, 20, 10, "down" } }, { party = { "seats", 92, 56, 12, "right" }, r10 = { "seats", 84, 48, 12, "right" }, r20 = { "seats", 80, 40, 11, "right" }, r40 = { "seats", 64, 32, 10, "right" } }
local O4 = { party = { "solid", 170, 56, 13, "down" }, r10 = { "solid", 128, 54, 13, "right" }, r20 = { "solid", 112, 50, 12, "right" }, r40 = { "solid", 92, 36, 11, "right" } }
local C4 = A.Copy(B4); for _, c in pairs(C4) do c[1] = "calm" end
local looks = { look("mix", "To begin with", "Long bars for a party and a raid of 10, seats for the big ones.", { party = B4.party, r10 = B4.r10, r20 = S4.r20, r40 = S4.r40 }), look("bars", "Long bars", "Name, health and percent on one line.", B4), look("seats", "Seats", "Small boxes that fill from the bottom.", S4), look("solid", "Solid", "Deep, dull class colours. Level and name in the corner, the role under it.", O4), look("calm", "Calm", "Dark bars, names in class colours. Missing health lights up red.", C4) }
local function check(db)
  for _, s in ipairs(SIZES) do local c = db.s[s[1]]; for k, v in pairs(defaults.s[s[1]]) do if type(c[k]) ~= type(v) then c[k] = v end end c.w, c.h, c.font, c.gap, c.hot = A.Clamp(c.w, 30, 320), A.Clamp(c.h, 12, 90), A.Clamp(c.font, 7, 24), A.Clamp(c.gap, 0, 20), A.Clamp(c.hot, 0, 30) end
  local o = {}; for _, n in ipairs(db.fav) do if type(n) == "string" and #o < 5 then o[#o + 1] = n end end db.fav = o
end
local function which()
  if pretend then return pretend end
  if A.arranging then return A.db.now end
  if not IsInRaid() then return "party" end
  local n = GetNumGroupMembers()
  return n <= 10 and "r10" or n <= 20 and "r20" or "r40"
end
A.Which = which

-- ---------------------------------------------------------------- the game's headers fill themselves, also in a fight
local CONF = [[ self:SetWidth(self:GetParent():GetAttribute("w") or 80); self:SetHeight(self:GetParent():GetAttribute("h") or 36) ]]
local function adopt(b)
  if b.eb then return end
  b.eb = true
  F.Dress(b); F.all[#F.all + 1] = b
  b:RegisterForClicks("AnyUp")
  b:HookScript("OnAttributeChanged", function(_, k, v) if k == "unit" then F.Take(b, v) end end)
  b:HookScript("OnEnter", function() if A.db.tip ~= false and b.unit and not InCombatLockdown() then GameTooltip:SetOwner(b, "ANCHOR_RIGHT"); GameTooltip:SetUnit(b.unit); GameTooltip:Show() end end)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  ClickCastFrames = ClickCastFrames or {}; ClickCastFrames[b] = true
  F.Take(b, b:GetAttribute("unit"))
end
-- a frame got another person
function F.Take(b, u)
  u = P(u)
  if b.unit and F.by[b.unit] then F.by[b.unit][b] = nil end
  b.unit = u
  if u then F.by[u] = F.by[u] or {}; F.by[u][b] = true; if b.c then F.Ready(b, b.readyNow and GetReadyCheckStatus(u)); F.All(b); F.Auras(b) end end
end
local function header(name, template)
  local h = CreateFrame("Frame", name, UIParent, template or "SecureGroupHeaderTemplate")
  h:SetAttribute("template", "SecureUnitButtonTemplate"); h:SetAttribute("initialConfigFunction", CONF)
  h:SetFrameStrata("LOW")
  return h
end
local function kids(h, fn) local i = 1; while true do local b = h:GetAttribute("child" .. i); if not b then break end fn(b); i = i + 1 end return i - 1 end
local function shape(h, c, per, most)
  local right = c.grow == "right"
  h:Hide(); kids(h, function(b) b:ClearAllPoints() end)          -- (the game only adds anchors: old ones would pull people sideways)
  h:SetAttribute("w", c.w); h:SetAttribute("h", c.h)
  h:SetAttribute("point", right and "LEFT" or "TOP"); h:SetAttribute("xOffset", right and c.gap or 0); h:SetAttribute("yOffset", right and 0 or -c.gap)
  h:SetAttribute("columnAnchorPoint", right and "TOP" or "LEFT"); h:SetAttribute("columnSpacing", c.gap); h:SetAttribute("unitsPerColumn", per); h:SetAttribute("maxColumns", math.ceil(most / per))
end
local ORDER = { group = { "GROUP", "1,2,3,4,5,6,7,8" }, role = { "ASSIGNEDROLE", "TANK,HEALER,DAMAGER,NONE" }, class = { "CLASS", "WARRIOR,PALADIN,DRUID,ROGUE,SHAMAN,HUNTER,PRIEST,MAGE,WARLOCK" } }
local function build()
  head = header("EverybodyInHeader"); fav = header("EverybodyInFavourites"); pets = header("EverybodyInPets", "SecureGroupPetHeaderTemplate")
  for _, h in ipairs({ head, fav, pets }) do h:SetAttribute("showParty", true); h:SetAttribute("showRaid", true); h:SetAttribute("showSolo", false) end
  for i, s in ipairs(SIZES) do local f = CreateFrame("Frame", nil, UIParent); f:SetSize(200, 200); spots[s[1]] = f; A:Piece(s[1], f, "Everybody In: " .. s[2], -640, i == 1 and 60 or 40, { on = function() return which() == s[1] end }) end
  local f = CreateFrame("Frame", nil, UIParent); f:SetSize(190, 60); spots.fav = f; A:Piece("fav", f, "Everybody In: your five", -420, 60, { on = function() return A.db.favOn end })
  f = CreateFrame("Frame", nil, UIParent); f:SetSize(190, 60); spots.pets = f; A:Piece("pets", f, "Everybody In: pets", -640, -120, { on = function() return A.db.pets end })
  -- all 40 buttons are made now, so nobody who joins in a fight is missing
  head:SetPoint("TOPLEFT", spots.party); shape(head, defaults.s.r40, 5, 40)
  head:SetAttribute("startingIndex", -39); head:Show(); kids(head, adopt); head:Hide(); head:SetAttribute("startingIndex", 1)
  for _, x in ipairs({ { fav, spots.fav, 5 }, { pets, spots.pets, 40 } }) do local h = x[1]; h:SetPoint("TOPLEFT", x[2]); shape(h, defaults.s.r40, 5, x[3]); h:SetAttribute("startingIndex", 1 - x[3]); h:Show(); kids(h, adopt); h:Hide(); h:SetAttribute("startingIndex", 1) end
end
local fakes = {}
local function apply()
  local d, live = A.db, A:Live()
  local k = which()
  local c = d.s[k]
  local show = live and c.on and not pretend and not A.arranging
  local most = k == "party" and 5 or k == "r10" and 10 or k == "r20" and 20 or 40
  local per = c.grow == "right" and 5 or 5
  head:ClearAllPoints(); head:SetPoint("TOPLEFT", spots[k])
  shape(head, c, per, most)
  local o = ORDER[c.sort]
  head:SetAttribute("groupBy", o[1]); head:SetAttribute("groupingOrder", o[2]); head:SetAttribute("sortMethod", c.sort == "group" and "INDEX" or "NAME"); head:SetAttribute("showPlayer", d.me)
  local wide, tall = c.w * (c.grow == "right" and per or math.ceil(most / per)) + c.gap * 4, c.h * (c.grow == "right" and math.ceil(most / per) or per) + c.gap * 4
  spots[k]:SetSize(wide, tall)
  if show then head:Show() end
  kids(head, function(b) adopt(b); if b.c ~= c or b.sig ~= d then b:SetSize(c.w, c.h) end F.Shape(b, c); K.Dress(b); F.All(b); F.Auras(b) end)
  fav:ClearAllPoints(); fav:SetPoint("TOPLEFT", spots.fav); shape(fav, c, 5, 5); fav:SetAttribute("nameList", table.concat(d.fav, ",")); fav:SetAttribute("sortMethod", "NAMELIST"); fav:SetAttribute("showPlayer", true); spots.fav:SetSize(c.w, c.h * 5)
  if show and d.favOn and #d.fav > 0 then fav:Show() end
  kids(fav, function(b) adopt(b); b:SetSize(c.w, c.h); F.Shape(b, c); K.Dress(b); F.All(b); F.Auras(b) end)
  pets:ClearAllPoints(); pets:SetPoint("TOPLEFT", spots.pets); shape(pets, { w = c.w, h = math.max(16, c.h * 0.6), gap = c.gap, grow = c.grow }, 10, 40)
  if show and d.pets then pets:Show() end
  kids(pets, function(b) adopt(b); b:SetSize(c.w, math.max(16, c.h * 0.6)); local q = A.Copy(c); q.h, q.power, q.role, q.hot, q.lvl = math.max(16, c.h * 0.6), false, false, 0, false; F.Shape(b, q); K.Dress(b); F.All(b) end)
  A.Pretend(live and (pretend or A.arranging) and k or nil)
  -- the game's own frames rest while ours are on
  if live and d.hide and not A.away then A.away = CreateFrame("Frame"); A.away:Hide(); local raid = d.s.r10.on and d.s.r20.on and d.s.r40.on; local list = {}; if d.s.party.on then list = { "CompactPartyFrame", "PartyFrame" } end if raid then if not A.hub.collective then list[#list + 1] = "CompactRaidFrameManager" end list[#list + 1] = "CompactRaidFrameContainer" end          -- (the raid panel is CollectiveUI's to hide, when it is here)
    for _, n in ipairs(list) do local f = rawget(_G, n); if type(f) == "table" and f.SetParent then f:SetParent(A.away) end end end
  A:PlaceAll()
end
function A.OnRefresh() A:Safe("apply", apply) end
function A.OnOff() pretend = nil; bar.job = A:Stop(bar.job); bar:Hide(); A:Safe("apply", apply); if A.away then A:Print("off. The game's own group frames come back after /reload.") end end
function A.OnArrange() A.OnRefresh() end

-- ---------------------------------------------------------------- a pretend group: no group needed to set things up
local NAMES = { "Borin", "Tamsin", "Fatedfr", "Oswin", "Elspeth", "Garrick", "Wren", "Hollis", "Perrin", "Ivy", "Corwin", "Maren", "Dunstan", "Sable", "Rook", "Odette", "Bram", "Linnea", "Thorne", "Quill" }
local CLASS = { "WARRIOR", "PRIEST", "SHAMAN", "HUNTER", "MAGE", "ROGUE", "DRUID", "WARLOCK", "PALADIN" }
local function example(b, c, i, k)
  F.Shape(b, c, k)
  local hex = U.ClassHex(CLASS[(i * 5) % 9 + 1])
  local hp = ({ 1, 0.64, 0.88, 0.31, 1, 0.95, 0.72, 0, 1, 0.8 })[(i - 1) % 10 + 1]
  if c.look == "calm" then b.hp:SetStatusBarColor(0.13, 0.135, 0.14); b.name:SetTextColor(U.Hex(hex)) else local r, g, bl = U.Hex(hex); local q = b.solid and 0.76 or 0.82; b.hp:SetStatusBarColor(r * q, g * q, bl * q); b.name:SetTextColor(1, 1, 1) end
  b.hp:SetMinMaxValues(0, 1); b.hp:SetValue(hp); b.pp:SetValue(1 - (i % 7) / 10); b.name:SetText((c.lvl and (60 - i % 7) .. " " or "") .. NAMES[(i - 1) % 20 + 1])
  b.pct:SetText(hp > 0 and A.db.percent and c.pct and ("%d%%"):format(hp * 100) or ""); b.state:SetText(hp == 0 and "Dead" or ""); b.state:SetTextColor(U.Hex("ff5c4d"))
  b.role:SetShown(c.role); F.Role(b.role, i % 5 == 1 and "TANK" or i % 5 == 2 and "HEALER" or "DAMAGER")
  b.lead:SetShown(i == 1); b.mark:Hide(); b.sign:Hide(); b.red:SetShown(i == 1 and A.db.aggro); b.mine:SetShown(i == 3); b:SetAlpha(i % 10 == 9 and A.db.fade and A.db.far or 1)
end
A.ExampleFrame = example
function A.Pretend(k)
  local n = 0
  if k then
    local c = A.db.s[k]
    for _, s in ipairs(SIZES) do if s[1] == k then n = s[3] end end
    for i = 1, n do
      local b = fakes[i]
      if not b then b = CreateFrame("Frame", nil, UIParent); b:SetFrameStrata("LOW"); F.Dress(b); fakes[i] = b end
      b:SetSize(c.w, c.h); example(b, c, i)
      local x, y = (i - 1) % 5, math.floor((i - 1) / 5)
      if c.grow ~= "right" then x, y = y, x end
      b:ClearAllPoints(); b:SetPoint("TOPLEFT", spots[k], "TOPLEFT", x * (c.w + c.gap), -y * (c.h + c.gap)); b:Show()
    end
  end
  for i = n + 1, #fakes do fakes[i]:Hide() end
end

-- ---------------------------------------------------------------- everybody in?
local function buildBar()
  bar = U.Panel(UIParent, "bg", "accent", 0.92); bar:SetSize(420, 46); bar:SetFrameStrata("MEDIUM"); bar:Hide()
  bar.t = U.Text(bar, 14, "accent", true); bar.t:SetPoint("TOPLEFT", 12, -7); bar.t:SetText("Everybody in?"); bar.n = U.Text(bar, 13); bar.n:SetPoint("TOPRIGHT", -12, -8); bar.b = U.Bar(bar, "accent"); bar.b:SetPoint("BOTTOMLEFT", 12, 9); bar.b:SetPoint("BOTTOMRIGHT", -12, 9); bar.b:SetHeight(5)
  A:Piece("bar", bar, "Everybody in?", 0, 330, { on = function() return A.db.check end })
end
local answers = {}
local function counts(over)
  local yes, no, wait, off = 0, 0, 0, 0
  for i = 1, GetNumGroupMembers() do
    local u = IsInRaid() and "raid" .. i or i == 1 and "player" or "party" .. (i - 1)
    local s = P(GetReadyCheckStatus(u))
    if over then s = answers[u] == "ready" and "ready" or "notready" else answers[u] = s end
    if P(UnitIsConnected(u), true) == false then off = off + 1 elseif s == "ready" then yes = yes + 1 elseif s == "notready" then no = no + 1 else wait = wait + 1 end
    for b in pairs(F.by[u] or {}) do F.Ready(b, s or "waiting") end
  end
  bar.n:SetText(("|cff40ff59%d ready|r   |cfff0c060%d waiting|r%s%s"):format(yes, wait, no > 0 and "   |cffff5c4d" .. no .. " no|r" or "", off > 0 and "   |cffa6a6a6" .. off .. " offline|r" or ""))
end
A:On("READY_CHECK", function(_, sec)
  wipe(answers); counts(); if not A.db.check then return end
  local till = GetTime() + (P(sec) or 30)
  bar.b:SetMinMaxValues(0, P(sec) or 30); bar:Show(); bar.job = A:Stop(bar.job)
  bar.job = A:Every(0.1, function() bar.b:SetValue(math.max(0, till - GetTime())) end)
end)
A:On("READY_CHECK_CONFIRM", function() counts() end)
A:On("READY_CHECK_FINISHED", function() counts(true); bar.job = A:Stop(bar.job); C_Timer.After(4, function() if not bar.job then bar:Hide(); for _, b in ipairs(F.all) do F.Ready(b) end end end) end)

-- ---------------------------------------------------------------- events: only the frames of that person
local function unitEvent(e, fn) A:On(e, function(u) u = P(u); local l = u and F.by[u]; if l then for b in pairs(l) do if b.c and b:IsVisible() then fn(b) end end end end) end
unitEvent("UNIT_HEALTH", F.Health); unitEvent("UNIT_MAXHEALTH", F.Health); unitEvent("UNIT_CONNECTION", F.State); unitEvent("UNIT_FLAGS", F.State); unitEvent("INCOMING_RESURRECT_CHANGED", F.State); unitEvent("INCOMING_SUMMON_CHANGED", F.State)
unitEvent("UNIT_POWER_UPDATE", F.Power); unitEvent("UNIT_MAXPOWER", F.Power); unitEvent("UNIT_DISPLAYPOWER", F.Power); unitEvent("UNIT_NAME_UPDATE", F.All); unitEvent("UNIT_LEVEL", F.Name); unitEvent("UNIT_THREAT_SITUATION_UPDATE", F.Aggro); unitEvent("UNIT_IN_RANGE_UPDATE", F.Range)
local function every(fn) return function() for _, b in ipairs(F.all) do if b.unit and b.c and b:IsVisible() then fn(b) end end end end
A:On("RAID_TARGET_UPDATE", every(F.Signs)); A:On("PLAYER_TARGET_CHANGED", every(F.Signs)); A:On("PLAYER_ROLES_ASSIGNED", every(F.Signs)); A:On("PARTY_LEADER_CHANGED", every(F.Signs))
local lastKey
A:On("GROUP_ROSTER_UPDATE", function() local k = which(); if k ~= lastKey then lastKey = k; A.OnRefresh() end every(F.All)() end)
A:On("PLAYER_ENTERING_WORLD", function() A.OnRefresh() end)
A.head = function() return head, fav, pets, bar, fakes end
function A.SetPretend(k) pretend = pretend ~= k and k or nil; if pretend and not A:Live() then pretend = nil; A:Print("switch it on first.") end A.OnRefresh() end

-- ---------------------------------------------------------------- settings
local function path(k) return "s." .. A.db.now .. "." .. k end
local function opt(kind, key, label, ...)
  local r = { ... }
  return { line = function(k) return { kind, "s." .. k .. "." .. key, label, unpack(r) } end, "custom", 40, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(label); local function get() return A:Get(path(key)) end local function set(v) A:Set(path(key), v) end
    local c = kind == "toggle" and U.Check(row, get, set) or kind == "choice" and U.Choice(row, 210, r[1], get, set) or U.Slider(row, 250, r[1], r[2], r[3], get, set); c:SetPoint("RIGHT", -14, 0); return c end }
end
local function sizes(row) local r = { b = {} }; for i, s in ipairs(SIZES) do local b = U.Button(row, s[2], 110, function() A.db.now = s[1]; A:Changed("now"); if pretend then pretend = s[1]; A.OnRefresh() end end); b:SetPoint("LEFT", 14 + (i - 1) * 116, 0); r.b[i] = b end
  local t = U.Button(row, "Pretend group", 120, function() A.SetPretend(A.db.now) end); t:SetPoint("RIGHT", -14, 0); function r:Read() for i, b in ipairs(r.b) do b:Mark(SIZES[i][1] == A.db.now) end t:Mark(pretend ~= nil) end return r end
local clickRows = {}
local function clicks(row)
  local r = { c = {} }
  for i, c in ipairs(K.COMBOS) do
    local y = -6 - (i - 1) * 34
    local t = U.Text(row, 13); t:SetPoint("TOPLEFT", 14, y - 5); t:SetText(c[3])
    local ch = U.Choice(row, 210, K.DOES, function() return A.db.clicks[i] or "none" end, function(v) A.db.clicks[i] = v; A:Changed("clicks") end); ch:SetPoint("TOPRIGHT", -14, y)
    local e = U.Edit(row, 190, "Spell name", function(v) A.db.spells[i] = v; A:Changed("spells") end); e:SetPoint("RIGHT", ch, "LEFT", -8, 0); r.c[i] = { ch, e }
  end
  function r:Read() for i, x in ipairs(r.c) do x[1]:Read(); local s = A.db.clicks[i] == "spell"; x[2]:SetShown(s); if s and not x[2].box:HasFocus() then x[2].box:SetText(A.db.spells[i] or "") end end end
  return r
end
local function favs(row)
  local r = { b = {} }
  local e = U.Edit(row, 250, "A name, then Enter", function(v) v = strtrim(v); if v ~= "" and #A.db.fav < 5 then table.insert(A.db.fav, v); A:Changed("fav") elseif #A.db.fav >= 5 then A:Print("five is the most.") end end); e:SetPoint("TOPLEFT", 14, -6)
  local t = U.Button(row, "Add my target", 120, function() local n = P((UnitName("target"))); if n and #A.db.fav < 5 then table.insert(A.db.fav, n); A:Changed("fav") end end); t:SetPoint("LEFT", e, "RIGHT", 8, 0)
  for i = 1, 5 do local b = U.Button(row, "", 130, function() table.remove(A.db.fav, i); A:Changed("fav") end); b:SetPoint("TOPLEFT", 14 + (i - 1) * 136, -40); U.Hint(b, "Click to take off"); r.b[i] = b end
  function r:Read() e.box:SetText(""); for i, b in ipairs(r.b) do b:SetShown(A.db.fav[i] ~= nil); b.text:SetText(A.db.fav[i] or "") end end
  return r
end
local LOOKS = { { "bars", "Long bars" }, { "seats", "Seats" }, { "solid", "Solid" }, { "calm", "Calm" } }
local pct = function(v) return ("%d%%"):format(v * 100 + 0.5) end
local pages = {
  { name = "Each size", covered = true, { "custom", 42, sizes }, opt("choice", "look", "Look", LOOKS), opt("slider", "w", "Width", 30, 320, 2), opt("slider", "h", "Height", 12, 90, 1), opt("slider", "gap", "Space between", 0, 20, 1), opt("slider", "font", "Letters", 7, 24, 1),
    opt("choice", "grow", "Groups go", { { "down", "Down, next to each other" }, { "right", "Across, under each other" } }), opt("choice", "sort", "Sorted by", { { "group", "Group" }, { "role", "Role" }, { "class", "Class" } }), opt("toggle", "power", "Line for mana, rage or energy"), opt("toggle", "role", "Role icons"), opt("toggle", "lvl", "Level in front of the name"), opt("toggle", "pct", "Health in percent at this size"), opt("slider", "hot", "Size of your own buffs", 0, 30, 1), opt("toggle", "on", "Use Everybody In at this size") },
  { name = "What it shows", { "toggle", "percent", "Health in percent" }, { "toggle", "fade", "Fade people who are far away" }, { "slider", "far", "How much stays of them", 0.1, 0.9, 0.05, pct, show = function() return A.db.fade end }, { "toggle", "aggro", "Red edge on who has the monster's attention" }, { "toggle", "hots", "Your own buffs on them" }, { "slider", "hotMax", "Buffs at most", 1, 4, 1 },
    { "toggle", "dispel", "What you can remove", hint = "The edge and a letter in the colour of its kind: magic, curse, poison, disease." }, { "slider", "wash", "Tint over the bar", 0, 80, 5, function(v) return v .. "%" end, show = function() return A.db.dispel end }, { "toggle", "check", "\"Everybody in?\" at a ready check" }, { "toggle", "me", "You too" }, { "toggle", "pets", "Pets" }, { "toggle", "hide", "Put the game's own group frames away", hint = "Counts after /reload." } },
  { name = "Clicks", { "text", "What a click on somebody does. Spells use the best rank you know. Changes wait until a fight is over." }, { "custom", 284, clicks } },
  { name = "Your five", { "toggle", "favOn", "A row of their own for up to five people", hint = "Your tanks, or friends you look after. They stay in their group as well." }, { "custom", 80, favs } },
}
local function preview(box)
  local b = {}
  return function()
    local k = A.db.now
    local c, n = A.db.s[k], 0
    for _, s in ipairs(SIZES) do if s[1] == k then n = s[3] end end
    local cols, rows = c.grow == "right" and 5 or math.ceil(n / 5), c.grow == "right" and math.ceil(n / 5) or 5
    local z = math.min(1, ((box:GetWidth() or 700) - 20) / (cols * (c.w + c.gap)), ((box:GetHeight() or 190) - 14) / (rows * (c.h + c.gap)))
    for i = 1, n do
      local f = b[i]; if not f then f = CreateFrame("Frame", nil, box); F.Dress(f); b[i] = f end
      f:SetSize(c.w * z, c.h * z); example(f, c, i, z)
      local x, y = (i - 1) % 5, math.floor((i - 1) / 5); if c.grow ~= "right" then x, y = y, x end
      f:ClearAllPoints(); f:SetPoint("TOPLEFT", box, "CENTER", (x - cols / 2) * (c.w + c.gap) * z, (rows / 2 - y) * (c.h + c.gap) * z); f:Show()
    end
    for i = n + 1, #b do b[i]:Hide() end
  end
end
local function whole(k) local q = "s." .. k .. "."; return { { "choice", q .. "look", "Look", LOOKS }, { "slider", q .. "w", "Width", 30, 320, 1 }, { "slider", q .. "h", "Height", 12, 90, 1 }, { "slider", q .. "gap", "Space between", 0, 20, 1 }, { "slider", q .. "font", "Letters", 7, 24, 1 }, { "toggle", q .. "power", "Power bar" }, { "toggle", q .. "role", "Role" }, { "toggle", q .. "lvl", "Level in front of the name" }, { "toggle", q .. "pct", "Health in percent at this size" }, { "slider", q .. "hot", "Your heals over time", 0, 30, 1 } } end
local editor = { grip = function(k, id) return id == "*" and { w = "s." .. k .. ".w", h = "s." .. k .. ".h" } or nil end, part = function(k, id) local q = "s." .. k .. "."; local font = { "slider", q .. "font", "Letters of this size", 7, 24, 1 }
  return ({ name = { font, { "slider", q .. "w", "Width", 30, 320, 1 } }, pct = { { "toggle", "percent", "Health in percent" }, font }, state = { font }, role = { { "toggle", q .. "role", "Role icons" } }, pp = { { "toggle", q .. "power", "Line for mana, rage or energy" } }, sign = { { "toggle", "check", "\"Everybody in?\" at a ready check" } } })[id] end, kinds = { { "party", "Party" }, { "r10", "10" }, { "r20", "20" }, { "r40", "40" } }, make = function(h) local f = CreateFrame("Frame", nil, h); f:SetPoint("CENTER"); F.Dress(f); return f end, size = function(k) return A.db.s[k].w, A.db.s[k].h end, rows = whole,
  draw = function(f, k) local c = A.db.s[k]; f:SetSize(c.w, c.h); example(f, c, 1); f.red:Hide(); f.mark:SetTexCoord(0, 0.25, 0, 0.25); f.mark:Show(); f.sign:Show() end }
A:Setup({ editor = editor, name = "Everybody In", slug = "everybodyin", rev = 8, version = "0.5.1", rivals = { "HealAssist", "EllesmereUIRaidFrames", "ElvUI", "Grid2", "VuhDo", "Cell" }, rival = function() if not A.CC("unitFrames.on") then return end local _, p = A.CC("unitFrames.units.party.on"); local _, r = A.CC("unitFrames.units.raid.on"); return (p ~= false or r ~= false) and "Command Center" or nil end, slash = { "everybodyin", "ebi" }, words = "test", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 200, open = { clicks = true, spells = true, fav = true }, check = check,
  command = function(w) if w == "test" then A.SetPretend(A.db.now); return true end end,
  start = function() buildBar(); A:Safe("build", build); lastKey = which() end })
