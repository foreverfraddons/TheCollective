-- The whole screen at once: layouts, moving everything, copies to go back to, profiles for all, moments, one code for everything.
local _, A = ...
local U, S, hub = A.UI, A.S, A.hub
local P = A.Plain
function S.Each(fn) for _, slug in ipairs(S.ORDER) do local a = hub.addons[slug]; if a and a.db and a.cfg then A.Try(fn, a, slug) end end end
-- ---------------------------------------------------------------- copies: before every big change, the last six
function S.Copy(why)
  local c = { t = time(), why = why, who = A.char, a = {} }
  local function one(a, slug) local v = {}; for path in pairs(a.lookKeys) do v[path] = A.Copy(a:Get(path)) end for _, l in ipairs(S.LAYOUTS) do local o = l.set[slug]; for path in pairs(o and o.v or {}) do v[path] = A.Copy(a:Get(path)) end end v.pos, v.ties = nil, nil; c.a[slug] = { v = v, pos = A.Copy(a.db.pos), ties = A.Copy(a.db.ties), look = a.db.look } end
  S.Each(one); one(A, "thecollective")
  local l = A.sv.global.copies; table.insert(l, 1, c); l[13] = nil
end
-- only looks and places go back, on this character: everything else you changed since stays
local function dress(a, x)
  if type(x) ~= "table" then return end
  for path, v in pairs(x.v or {}) do a:Set(path, A.Copy(v)) end
  a.db.pos, a.db.ties = A.Copy(x.pos or {}), A.Copy(x.ties or {}); a.db.look = x.look or "custom"; a.Tidy(a.db)
  if a.cfg.check then A.Try(a.cfg.check, a.db) end
  a:PlaceAll(); a:Changed("look")
end
function S.Copies() local o = {}; for _, c in ipairs(A.sv.global.copies) do if c.who == A.char then o[#o + 1] = c end end return o end
function S.Back(i)
  local c = S.Copies()[i or 1]
  if not i then c = nil; for _, x in ipairs(S.Copies()) do if not x.redo then c = x break end end end          -- (/tc back: each time one step further)
  if not c or InCombatLockdown() then return false end
  local l = A.sv.global.copies
  for n, x in ipairs(l) do if x == c then table.remove(l, n) break end end
  S.Copy("Before going back"); l[1].redo = true
  S.Each(function(a, slug) dress(a, c.a[slug]) end); dress(A, c.a.thecollective); A:Fire("SCREEN")
  return true
end
-- ---------------------------------------------------------------- layouts
function S.Layout(id) for _, l in ipairs(S.LAYOUTS) do if l.id == id then return l end end end
function S.UseLayout(id)
  if InCombatLockdown() then A:Print("after the fight.") return false end
  local l, own = S.Layout(id), A.sv.global.layouts[id]
  if not l and not own then return false end
  S.Copy("Before the layout " .. (l and l.name or id))
  S.Each(function(a, slug)
    if own then
      dress(a, own[slug]); return
    else
      local o = l.set[slug]; if not o then return end
      if a:Look(o[1]) then a:UseLook(o[1]) end
      if o[2] then local pos = A.Copy(a.db.pos); for k, at in pairs(o[2]) do pos[k] = { at[1], at[2] } end a.db.pos = pos end
      a.db.ties = {}
      for path, v in pairs(o.v or {}) do a:Set(path, v) end
    end
    if a.cfg.check then A.Try(a.cfg.check, a.db) end
    a:PlaceAll(); a:Changed("look")
  end)
  if own then dress(A, own.thecollective) end
  A.db.layout = id; A:Changed("layout"); A:Fire("SCREEN")
  return true
end
function S.KeepLayout(name)
  name = strtrim(name or ""):sub(1, 32)
  if name == "" or S.Layout(name) then return false end
  local o = {}
  S.Each(function(a, slug) local v = {}; for path in pairs(a.lookKeys) do if path ~= "pos" then v[path] = A.Copy(a:Get(path)) end end o[slug] = { v = v, pos = A.Copy(a.db.pos), ties = A.Copy(a.db.ties), look = a:Look(a.db.look) and a.db.look or "custom" } end)
  o.thecollective = { v = {}, pos = A.Copy(A.db.pos), ties = A.Copy(A.db.ties), look = "custom" }
  A.sv.global.layouts[name] = o; A.db.layout = name; A:Changed("layout")
  return true
end
-- ---------------------------------------------------------------- colours for everything
function S.Paint()
  local c; for _, x in ipairs(S.COLOURS) do if x.id == A.db.colour then c = x end end
  local p = A.Copy(c and c.p or {})
  if A.db.ownAccent then p.accent = A.db.accent end
  hub.palette = p; U.Palette(p)
  for _, a in pairs(hub.addons) do if a.UI and a.UI ~= U then a.UI.Palette(p); if a.db and a:Live() then a:Changed("palette") end end end
end
-- ---------------------------------------------------------------- one profile for all
function S.Profile(name)
  if type(name) ~= "string" or name == "" or InCombatLockdown() then return false end
  S.Each(function(a) if a:Profile() ~= name then a:UseProfile(name, a:Profile()) end end)
  if A:Profile() ~= name then A:UseProfile(name, A:Profile()) end
  S.Paint(); A:Fire("SCREEN")
  return true
end
function S.DropProfile(name)
  if name == "Default" then return false end
  S.Each(function(a) a:DropProfile(name) end); A:DropProfile(name); S.Paint(); A:Fire("SCREEN")
  return true
end
function S.Code(pick)
  local o = { a = {}, tc = pick == nil and A.db or nil }
  S.Each(function(a, slug) if not pick or pick[slug] then o.a[slug] = a.db end end)
  return A.Encode("all", o)
end
function S.ReadCode(code)
  local t, why = A.Decode("all", code)
  if not t or type(t.a) ~= "table" then return nil, why or "That code can't be read." end
  return t
end
-- takes the chosen parts into a new profile; everything that isn't in the code stays a copy of now
function S.TakeCode(t, pick, name)
  if InCombatLockdown() then return false, "After the fight." end
  name = strtrim(name or "") ~= "" and strtrim(name):sub(1, 32) or "Shared"
  local base, n = name, 2
  local function taken(x) if A.sv.profiles[x] then return true end local y = false; S.Each(function(a) if a.sv.profiles[x] then y = true end end) return y end
  while taken(name) do name = base .. " " .. n; n = n + 1 end
  S.Each(function(a, slug)
    if t.a[slug] and (pick and pick[slug] ~= false or not pick and slug ~= "stagename") then local ok = a:Import(a.Encode(slug, t.a[slug]), name); if not ok then a:UseProfile(name, a:Profile()) end else a:UseProfile(name, a:Profile()) end
  end)
  if type(t.tc) == "table" then A:Import(A.Encode(A.cfg.slug, t.tc), name) else A:UseProfile(name, A:Profile()) end
  S.Paint(); A:Fire("SCREEN")
  if A.sv.global.base[A.char] then A.sv.global.base[A.char] = name; S.Moment() end
  return true, name
end
-- ---------------------------------------------------------------- moments
local function now()
  local inside, kind = IsInInstance()
  local n = GetNumGroupMembers()
  return { bg = inside and kind == "pvp", raid20 = IsInRaid() and n > 10, raid = IsInRaid(), dungeon = inside and kind == "party", party = IsInGroup() and not IsInRaid(), town = IsResting() and true or false }
end
-- which profile this moment asks for
local function asked() local g = A.sv.global; if not g.momentsOn then return end local is = now(); for _, w in ipairs(S.WHEN) do local p = g.moments[w[1]]; if p and A.sv.profiles[p] and is[w[1]] then return p end end end
-- decided when it runs, never earlier: a moment that is over before the fight is leaves nothing behind
local function moment()
  local g = A.sv.global
  if not A.db then return end
  local use, base = asked(), g.base[A.char]
  S.moment = use
  if use then
    if A:Profile() ~= use then if not base then g.base[A.char] = A:Profile() end S.Profile(use) end
  elseif base then g.base[A.char] = nil; if base ~= A:Profile() and A.sv.profiles[base] then S.Profile(base) end end
end
function S.Moment() A:Safe("moment", moment) end
-- you choose a profile. During a moment it waits: you get it when the moment is over
function S.Choose(name)
  if InCombatLockdown() then A:Print("after the fight.") return false end
  local use = asked()
  if use and use ~= name then
    local was = A:Profile()
    if not A.sv.profiles[name] then S.Profile(name); S.Profile(was) end
    A.sv.global.base[A.char] = name; A:Print("\"" .. name .. "\" comes when this moment is over. Right now \"" .. use .. "\" has the screen (Moments).")
    return true
  end
  A.sv.global.base[A.char] = nil
  return S.Profile(name)
end

-- ---------------------------------------------------------------- moving everything
local bar, side, grid, undo, was
local function spots() local o = {}; for id, m in pairs(hub.movers) do if m.addon.db then o[id] = { A.Copy(m.addon.db.pos[m.key]), A.Copy(m.addon.db.ties[m.key]) } end end return o end
local function put(o) for id, x in pairs(o) do local m = hub.movers[id]; if m then m.addon.db.pos[m.key], m.addon.db.ties[m.key] = A.Copy(x[1]), A.Copy(x[2]) end end S.Each(function(a) a:PlaceAll() end); A:PlaceAll(); A:FitBoxes() end
local watched = {}
local function watch(a)          -- (one step back = one drag, not each pixel of it)
  if watched[a] then return end
  watched[a] = true
  a:Listen("MOVED", function() if not S.editing or S.quiet then return end local t = GetTime(); if not was.t or t - was.t > 0.6 then undo[#undo + 1] = was.o; if #undo > 40 then table.remove(undo, 1) end end was.o, was.t = spots(), t; if side then side:Read() end end)
end
local function buildEdit()
  bar = U.Panel(UIParent, "bg", "accent"); bar:SetFrameStrata("TOOLTIP"); bar:SetSize(760, 44); bar:SetPoint("TOP", 0, -56); bar:EnableMouse(true)
  bar.t = U.Text(bar, 13); bar.t:SetPoint("LEFT", 14, 0); bar.t:SetText("Drag anything. Click a box for more.")
  local done = U.Button(bar, "Done", 74, function() S.Edit(false) end); done:SetPoint("RIGHT", -9, 0)
  local un = U.Button(bar, "One step back", 110, function() local o = table.remove(undo); if o then S.quiet = true; put(o); S.quiet = nil; was.o, was.t = spots(), nil; side:Read() end end); un:SetPoint("RIGHT", done, "LEFT", -6, 0)
  local gr = U.Button(bar, "Grid", 60, function() grid:SetShown(not grid:IsShown()); bar.gr:Mark(grid:IsShown()) end); gr:SetPoint("RIGHT", un, "LEFT", -6, 0); bar.gr = gr
  local e = U.Choice(bar, 130, { { "party", "Party" }, { "r10", "Raid of 10" }, { "r20", "Raid of 20" }, { "r40", "Raid of 40" } }, function() local x = hub.addons.everybodyin; return x and x.db.now or "party" end, function(v) local x = hub.addons.everybodyin; if x then x.db.now = v; x:Changed("now"); C_Timer.After(0.1, function() if S.editing then x:Arrange(false, true); x:Arrange(true, true) end end) end end); e:SetPoint("RIGHT", gr, "LEFT", -6, 0); bar.size = e
  grid = CreateFrame("Frame", nil, UIParent); grid:SetAllPoints(); grid:SetFrameStrata("BACKGROUND"); grid:Hide()
  local w, h = UIParent:GetWidth(), UIParent:GetHeight()
  for i = -math.floor(w / 128), math.floor(w / 128) do local l = U.Flat(grid, i == 0 and "accent" or "line", i == 0 and 0.8 or 0.5, "BACKGROUND"); l:SetWidth(1); l:SetPoint("TOP", i * 64, 0); l:SetPoint("BOTTOM", i * 64, 0) end
  for i = -math.floor(h / 128), math.floor(h / 128) do local l = U.Flat(grid, i == 0 and "accent" or "line", i == 0 and 0.8 or 0.5, "BACKGROUND"); l:SetHeight(1); l:SetPoint("LEFT", 0, i * 64); l:SetPoint("RIGHT", 0, i * 64) end
  -- about the box you clicked
  side = U.Panel(UIParent, "bg", "accent"); side:SetFrameStrata("TOOLTIP"); side:SetSize(250, 214); side:SetPoint("RIGHT", -20, -40); side:EnableMouse(true); side:SetMovable(true); side:SetClampedToScreen(true); side:RegisterForDrag("LeftButton"); side:SetScript("OnDragStart", side.StartMoving); side:SetScript("OnDragStop", side.StopMovingOrSizing)
  side.t = U.Text(side, 14, "accent", true); side.t:SetPoint("TOPLEFT", 12, -12); side.t:SetPoint("RIGHT", -12, 0); side.t:SetWordWrap(false)
  local function p() return hub.picked end
  local function num(label, x, i) local t = U.Text(side, 12, "soft"); t:SetPoint("TOPLEFT", x, -45); t:SetText(label); local b = U.Edit(side, 80, "0", function(v) v = tonumber(v); local q = p(); if v and q then local at = { q.nowx or 0, q.nowy or 0 }; at[i] = v; q.addon:MoveTo(q.key, at[1], at[2]); A:FitBoxes() end end); b:SetPoint("TOPLEFT", x + 18, -39); return b end
  side.x, side.y = num("x", 12, 1), num("y", 128, 2)
  local function b(text, x, y, w2, fn) local q = U.Button(side, text, w2, function() if p() then fn(p()); A:FitBoxes(); side:Read() end end); q:SetPoint("TOPLEFT", x, y); return q end
  b("To the middle", 12, -76, 110, function(q) q.addon:MoveTo(q.key, 0, q.nowy or 0) end); b("Mirror", 128, -76, 110, function(q) q.addon:MoveTo(q.key, -(q.nowx or 0), q.nowy or 0) end)
  side.tie = b("Tie to...", 12, -108, 110, function(q) if q.addon.db.ties[q.key] then q.addon:Tie(q.key) else hub.tying = q; side.h:SetText("Now click the piece it should follow.") end end)
  b("Put back", 128, -108, 110, function(q) q.addon:ResetPlace(q.key) end)
  side.set = b("Its settings", 12, -140, 226, function(q) local slug = q.addon.cfg.slug; S.Edit(false); if S.Open then S.Open(slug == A.cfg.slug and "map" or slug) end end)
  side.h = U.Text(side, 11, "soft"); side.h:SetPoint("TOPLEFT", 12, -176); side.h:SetPoint("RIGHT", -12, 0); side.h:SetWordWrap(true)
  function side:Read() local q = p(); side:SetShown(S.editing and q ~= nil or false); if not q then return end side.t:SetText(q.label); if not side.x.box:HasFocus() then side.x.box:SetText(tostring(A.Round(q.nowx or 0))) end if not side.y.box:HasFocus() then side.y.box:SetText(tostring(A.Round(q.nowy or 0))) end side.tie.text:SetText(q.addon.db.ties[q.key] and "Untie" or "Tie to..."); side.h:SetText(q.o.size and "The wheel on the box changes its size. Arrow keys move one step." or "Arrow keys move one step, with Shift ten.") end
end
function S.Edit(on)
  on = on and true or false
  if on and InCombatLockdown() then A:Print("not during a fight.") return false end
  if on == (S.editing == true) then return true end
  if on and not bar then buildEdit() end
  S.editing = on
  if on then S.Copy("Before moving things"); undo, was = {}, { o = spots() } end
  hub.picked = nil
  S.Each(function(a) watch(a); if on and a:Live() then a:Arrange(true, true) elseif a.arranging then a:Arrange(false, true) end end)
  watch(A); if on or A.arranging then A:Arrange(on, true) end
  hub.endArrange = on and function() S.Edit(false) end or nil
  hub.onPick = on and function() side:Read() end or nil
  bar:SetShown(on); side:Read(); if on then bar.size:Read() end if not on then grid:Hide(); bar.gr:Mark(false) end
  if S.window and on then S.window:Hide() end
  A:Fire("SCREEN")
  return true
end
A:Always("PLAYER_REGEN_DISABLED", function() if S.editing then S.Edit(false); A:Print("a fight started: moving stopped, everything stays where you put it.") end end)
-- ---------------------------------------------------------------- a picture of a layout: your screen, small, with names on it
-- Drawn from the layout itself, not from what happens to be on the screen, so it is the same for everybody.
local ROE = { stack = { health = { 0, -182, 240, 14 }, power = { 0, -200, 240, 18 }, cast = { 0, -260, 240, 18 } }, rail = { health = { -128, -190, 190, 12 }, power = { 128, -190, 190, 12 }, cast = { 0, -218, 220, 14 } }, arcs = { health = { -130, -20, 64, 256 }, power = { 130, -20, 64, 256 }, cast = { 0, -192, 200, 18 } } }
local HP, FOE, MANA, COOL = "4cc065", "d0493c", "4f93ee", "e0a87f"
local CLASS = { "3f7fe0", "c69b6d", "e8e8e8", "3fc7eb", "fff468" }
local function plan(id)
  local l, own = S.Layout(id), A.sv.global.layouts[id]
  local function of(slug)          -- its look and its places in this layout
    if own then local o = type(own[slug]) == "table" and own[slug] or {}; return o.look, type(o.pos) == "table" and o.pos or {} end
    local o = l and l.set[slug] or {}; return o[1], o[2] or {}
  end
  local list = {}
  local function add(...) list[#list + 1] = { ... } end
  local function at(pos, key, x, y) local p = pos[key]; if type(p) == "table" and type(p[1]) == "number" and type(p[2]) == "number" then return p[1], p[2] end return x, y end
  local look, pos = of("shelflife")
  if look == "line" then add("box", 0, 520, 120, 6, "6b6b6b") else add("box", 0, 508, 330, 52, "242424"); for i = 1, 6 do add("box", -138 + (i - 1) * 55, 508, 40, 40, "77706a") end end
  add("text", 0, look == "line" and 500 or 462, "Shortcuts", "soft")
  add("box", 860, 440, 150, 150, "3a4438"); add("box", 860, 440, 12, 12, "ffd75e"); add("text", 860, 345, "Map", "soft")
  look = of("tidbits"); if look == "quiet" then add("box", -720, -537, 480, 6, "8a6a50") else add("box", 0, -527, 1920, 26, "242424"); for _, x in ipairs({ -880, -790, -700, 0, 700, 790, 880 }) do add("box", x, -527, 56, 8, "8a8a8a") end end
  look, pos = of("blahblah")
  if look ~= "air" then add("box", -715, -385, 450, 220, "202124") end
  for i = 1, 5 do add("box", -715 - (i % 2) * 40, -320 - (i - 1) * 34, 370 - (i % 3) * 60, 9, look == "air" and "7a7a7a" or "9a9a9a") end
  add("text", -715, -258, look == "air" and "Chat, only words" or "Chat", "soft")
  look, pos = of("keyline")
  for b = 1, 3 do local x, y = at(pos, "bar" .. b, 0, ({ -474, -410, -346 })[b]); if look == "six" and b == 1 then for i = 1, 6 do add("box", x - 182 + (i - 1) * 73, y, 66, 66, "6d665f") end elseif look == "six" then for i = 1, 12 do add("box", x - 69 + ((i - 1) % 4) * 46, y + 46 - math.floor((i - 1) / 4) * 46, 40, 40, "6d665f") end else for i = 1, 12 do add("box", x - 275 + (i - 1) * 50, y, 44, 52, "6d665f") end end end
  add("text", 312, -410, "Action bars", "soft", "LEFT")
  -- your character, so you know where the middle is
  add("dot", 0, 62, 44, 44, "8d8478"); add("round", 0, -14, 64, 100, "8d8478")
  -- you and your target
  look, pos = of("eyecontact")
  for _, who in ipairs({ "player", "target" }) do
    local d, c = who == "player" and -1 or 1, who == "player" and HP or FOE
    local x, y = at(pos, who, d * 330, -205)
    if look == "face" then add("round", x - d * 112, y, 116, 116, who == "player" and "6f86a8" or "9a6a5a"); add("dot", x - d * 112, y + 18, 46, 46, "e2c4a2"); add("box", x + d * 58, y + 8, 220, 54, c); add("box", x + d * 58, y - 30, 220, 16, MANA); add("text", x + d * 40, y + 62, who == "player" and "You" or "Your target", "text")
    elseif look == "quiet" then add("box", x, y - 8, 240, 20, c); add("box", x, y - 25, 240, 7, MANA); add("text", x + d * 64, y + 24, who == "player" and "You" or "Your target", "text")
    else add("round", x + d * 115, y, 66, 66, who == "player" and "6f86a8" or "9a6a5a"); add("dot", x + d * 115, y + 10, 28, 28, "e2c4a2"); add("box", x - d * 33, y + 9, 226, 44, c); add("box", x - d * 33, y - 25, 226, 14, MANA); add("text", x + d * 70, y + 58, who == "player" and "You" or "Your target", "text") end
  end
  -- what you run on
  look, pos = of("runningonempty")
  local r = ROE[look] or ROE.stack
  if r == ROE.arcs then
    for k, side in pairs({ health = "arcL", power = "arcR" }) do local x, y = at(pos, k, r[k][1], r[k][2]); add(side, x, y, 64, 256, k == "health" and HP or MANA) end
    add("text", 178, 70, "Health and mana", "text", "LEFT")
  else
    local x, y
    for _, k in ipairs({ "health", "power" }) do x, y = at(pos, k, r[k][1], r[k][2]); add("box", x, y, r[k][3], r[k][4], k == "health" and HP or MANA) end
    if r == ROE.rail then add("text", 0, y + 26, "Health and mana", "text") else add("text", x, y - 30, "Health and mana", "text") end
  end
  -- cooldowns
  look, pos = of("anysecond")
  if look == "wings" then for d = -1, 1, 2 do local x, y = at(pos, d < 0 and "left" or "right", d * 260, -60); for i = 1, 6 do add("round", x + ((i - 1) % 2 - 0.5) * 50, y + 50 - math.floor((i - 1) / 2) * 50, 44, 44, COOL) end if d > 0 then add("text", x + 60, y, "Cooldowns", "text", "LEFT") end end
  elseif look == "runway" then local x, y = at(pos, "lane", 0, -140); add("box", x, y, 420, 8, "4a4038"); for i, n in ipairs({ -190, -130, -20, 90, 170 }) do add("round", x + n, y, 42, 42, COOL) end add("text", x + 222, y, "Cooldowns", "text", "LEFT")
  else local x, y = at(pos, "main", 0, -118); for i = 1, 6 do add("round", x - 125 + (i - 1) * 50, y, 44, 44, COOL) end local x2, y2 = at(pos, "util", 0, -80); for i = 1, 5 do add("round", x2 - 72 + (i - 1) * 36, y2, 31, 31, "a8805f") end add("text", x + 158, y, "Cooldowns", "text", "LEFT") end
  -- the group
  look, pos = of("everybodyin")
  local x, y = at(pos, "party", -780, 90)
  if look == "seats" then for i = 1, 5 do add("round", x - 192 + (i - 1) * 96, y, 90, 56, CLASS[i]) end add("text", x, y - 44, "Your group", "text")
  else for i = 1, 5 do local by = y + 78 - (i - 1) * 39; if look == "calm" then add("box", x, by, 190, 34, "2b2c2e"); add("box", x - 70, by, 34, 9, CLASS[i]) else add("box", x, by, 190, 34, CLASS[i]) end end add("text", x, y + 118, "Your group", "text") end
  return list
end
S.Plan = plan
function S.Picture(parent)
  local f = U.Panel(parent, "foot", "line"); f:SetClipsChildren(true)
  f.sky = U.Flat(f, "15191d", 1, "BORDER"); f.sky:SetPoint("TOPLEFT", 1, -1); f.sky:SetPoint("BOTTOMRIGHT", -1, 1)
  f.p, f.t = {}, {}
  f.top = CreateFrame("Frame", nil, f); f.top:SetAllPoints(); f.top:SetFrameLevel(f:GetFrameLevel() + 2)
  function f:Draw(id)
    f.id = id
    local w = f:GetWidth() or 0; if w < 50 then return end
    local k, n, m = (w - 2) / 1920, 0, 0
    local roe = hub.addons.runningonempty
    for i, e in ipairs(plan(id)) do
      local kind, x, y = e[1], e[2] * k, e[3] * k
      if kind == "text" then
        m = m + 1
        local t = f.t[m]; if not t then t = U.WorldText(f.top, 12, "text", true); f.t[m] = t end
        t:ClearAllPoints(); t:SetPoint(e[6] or "CENTER", f, "CENTER", x, y); U.Say(t, e[4]); U.Wear(t, e[5]); t:Show()
      else
        n = n + 1
        local t = f.p[n]; if not t then t = f:CreateTexture(nil, "ARTWORK"); f.p[n] = t end
        t:SetDrawLayer("ARTWORK", math.min(math.floor(n / 25), 7)); t:ClearAllPoints(); t:SetPoint("CENTER", x, y); t:SetSize(math.max(1.5, e[4] * k), math.max(1.5, e[5] * k))
        if t.SetTextureSliceMargins then t:SetTextureSliceMargins(0, 0, 0, 0) end
        local arc = (kind == "arcL" or kind == "arcR") and roe and roe.MEDIA .. kind
        if kind == "dot" then t:SetTexture(U.M .. "dot"); U.Wear(t, e[6], 1, "tint")
        elseif arc then t:SetTexture(arc); U.Wear(t, e[6], 1, "tint")
        else if kind == "arcL" or kind == "arcR" then t:SetWidth(math.max(2, 16 * k)) end U.Wear(t, e[6], 1, "flat"); t:SetVertexColor(1, 1, 1, 1) end
        t:Show()
      end
    end
    for i = n + 1, #f.p do f.p[i]:Hide() end
    for i = m + 1, #f.t do f.t[i]:Hide() end
  end
  return f
end
