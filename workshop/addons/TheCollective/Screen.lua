-- The whole screen at once: layouts, moving everything, copies to go back to, profiles for all, moments, one code for everything.
local _, A = ...
local U, S, hub = A.UI, A.S, A.hub
local P = A.Plain
function S.Each(fn) for _, slug in ipairs(S.ORDER) do local a = hub.addons[slug]; if a and a.db and a.cfg then A.Try(fn, a, slug) end end end
-- ---------------------------------------------------------------- copies: before every big change, the last six
function S.Copy(why)
  local c = { t = time(), why = why, who = A.char, a = {} }
  local function one(a, slug) local v = {}; for path in pairs(a.lookKeys) do v[path] = A.Copy(a:Get(path)) end for path in pairs(a.keepKeys or {}) do v[path] = A.Copy(a:Get(path)) end for _, l in ipairs(S.LAYOUTS) do local o = l.set[slug]; for path in pairs(o and o.v or {}) do v[path] = A.Copy(a:Get(path)) end end v.pos, v.ties = nil, nil; c.a[slug] = { v = v, pos = A.Copy(a.db.pos), ties = A.Copy(a.db.ties), look = a.db.look } end
  S.Each(one); one(A, "thecollective")
  local l = A.sv.global.copies; table.insert(l, 1, c); l[13] = nil
end
-- only looks and places go back, on this character: everything else you changed since stays
local function dress(a, x)
  if type(x) ~= "table" then return end
  for path, v in pairs(x.v or {}) do a:Set(path, A.Copy(v)) end
  if x.v and next(x.v) and a.Missing then for path in pairs(a.Missing(x.v)) do local d = a.cfg.defaults; for k in path:gmatch("[^%.]+") do d = type(d) == "table" and d[tonumber(k) or k] end if d ~= nil then a:Set(path, A.Copy(d)) end end end          -- (saved before a setting existed)
  a.db.pos, a.db.ties = A.Copy(x.pos or {}), A.Copy(x.ties or {}); a.db.look = x.look or "custom"; a.Tidy(a.db)
  if a.cfg.check then A.Try(a.cfg.check, a.db) end
  for key, p in pairs(a.pieces or {}) do if p.o.back and not a.db.pos[key] then local knows; for _, k in ipairs(p.o.keep or {}) do if x.v and x.v[k] ~= nil then knows = true end end if not knows then p.o.back() end end end          -- (saved before a piece could stand on its own)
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
      if slug == "eyecontact" and a.Y and l.set.runningonempty then a.Y.Look(l.set.runningonempty[1], l.set.runningonempty[2]) end          -- (your own bars live in there)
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
  S.Each(function(a, slug) local v = {}; for path in pairs(a.lookKeys) do if path ~= "pos" then v[path] = A.Copy(a:Get(path)) end end for path in pairs(a.keepKeys or {}) do v[path] = A.Copy(a:Get(path)) end o[slug] = { v = v, pos = A.Copy(a.db.pos), ties = A.Copy(a.db.ties), look = a:Look(a.db.look) and a.db.look or "custom" } end)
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
  hub.round = A.db.roundAll and A.db.round or nil          -- (one roundness for all of them)
  for _, a in pairs(hub.addons) do if a.UI and a.UI.Reround then a.UI.Reround() end if a.UI and a.UI ~= U then a.UI.Palette(p); if a.db and a:Live() then a:Changed("palette") end end end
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

-- ---------------------------------------------------------------- the Layout Editor: every piece of every addon as a box, on a grid
-- (made like EverArrow's: the logo flies in, a small panel holds the grid and Done, a box is dragged, pulled at its corner, or clicked for its settings)
local bar, side, grid, undo, was, intro
local LOGO = A.MEDIA .. "logo"
local function conf() local g = A.sv.global; if type(g.layoutGrid) ~= "table" then g.layoutGrid = { on = true, snap = false, size = 32 } end local c = g.layoutGrid; c.size = A.Clamp(tonumber(c.size) or 32, 8, 64); return c end
local function sizeOf(m) if m.addon.SizeOf then local v, d = m.addon:SizeOf(m); return v, d end end          -- (an addon can be one version behind)
local function extra(m) local o; local q = m.o or {}; if not m.addon.Get then return end for _, l in ipairs({ q.free or {}, q.keep or {} }) do for _, k in ipairs(l) do o = o or {}; o[k] = m.addon:Get(k) end end return o end
local function spots() local o = {}; for id, m in pairs(hub.movers) do if m.addon.db then o[id] = { A.Copy(m.addon.db.pos[m.key]), A.Copy(m.addon.db.ties[m.key]), (sizeOf(m)), extra(m) } end end return o end
local function put(o) for id, x in pairs(o) do local m = hub.movers[id]; if m then m.addon.db.pos[m.key], m.addon.db.ties[m.key] = A.Copy(x[1]), A.Copy(x[2]); if x[3] and sizeOf(m) ~= x[3] then m.addon:Set(m.o.size, x[3]) end for k, v in pairs(x[4] or {}) do if m.addon:Get(k) ~= v then m.addon:Set(k, v) end end end end S.Each(function(a) a:PlaceAll() end); A:PlaceAll(); for id in pairs(o) do local m = hub.movers[id]; if m and not m.addon.cfg and m.addon.PlaceAll then A.Try(m.addon.PlaceAll, m.addon) end end A:FitBoxes(); C_Timer.After(0.05, function() S.Each(function(a) a:PlaceAll() end); A:FitBoxes(); if side then side:Read() end end) end
local watched, noted = {}, nil
local function watch(a)          -- (one step back = one drag, not each pixel of it)
  if watched[a] then return end
  watched[a] = true
  a:Listen("MOVED", function() noted() end)
end
function noted() if not S.editing or S.quiet then return end local t = GetTime(); if not was.t or t - was.t > 0.6 then undo[#undo + 1] = was.o; if #undo > 40 then table.remove(undo, 1) end end was.o, was.t = spots(), t; if side then side:Read() end end
-- a size changed at the side is a step of its own
local function resized() if not S.editing or S.quiet then return end local now = spots(); for id, x in pairs(now) do local y = was.o[id]; local diff = y and y[3] ~= x[3]; for k, v in pairs(y and x[4] or {}) do if not y[4] or y[4][k] ~= v then diff = true end end if diff then noted() return end end end
local function drawGrid()
  local c = conf()
  hub.gridSnap = S.editing and c.snap and c.size or nil
  if not grid then grid = CreateFrame("Frame", nil, UIParent); grid:SetAllPoints(); grid:SetFrameStrata("BACKGROUND"); grid.l = {} end
  local n, w, h = 0, UIParent:GetWidth() or 1600, UIParent:GetHeight() or 900
  grid:SetShown(S.editing and c.on or false)
  if not (S.editing and c.on) then return end
  local function line(up, at)
    n = n + 1
    local t = grid.l[n]; if not t then t = grid:CreateTexture(nil, "BACKGROUND"); grid.l[n] = t end
    t:ClearAllPoints(); t:SetColorTexture(1, 1, 1, at == 0 and 0.32 or 0.1)
    if up then t:SetSize(1, h); t:SetPoint("TOP", at, 0) else t:SetSize(w, 1); t:SetPoint("LEFT", 0, at) end
    t:Show()
  end
  for at = 0, w / 2, c.size do line(true, at); if at > 0 then line(true, -at) end end          -- (from the middle outwards)
  for at = 0, h / 2, c.size do line(false, at); if at > 0 then line(false, -at) end end
  for i = n + 1, #grid.l do grid.l[i]:Hide() end
end
-- every piece back to where this layout has it, at the size it came with
function S.ResetPlaces()
  if InCombatLockdown() then return false end
  undo = undo or {}; undo[#undo + 1] = spots(); S.quiet = true
  local l, own = S.Layout(A.db.layout), A.sv.global.layouts[A.db.layout]
  -- where this layout wants a piece, what it is tied to, and its size
  local function home(m)
    local a, slug, key, path = m.addon, m.addon.cfg.slug, m.key, m.o.size
    local _, came = sizeOf(m)
    if own then
      local o = type(own[slug]) == "table" and own[slug]; if not o then return nil, nil, came end
      return type(o.pos) == "table" and o.pos[key], type(o.ties) == "table" and o.ties[key], path and type(o.v) == "table" and type(o.v[path]) == "number" and o.v[path] or came
    end
    local set, look = l and l.set[slug], nil
    if slug == "eyecontact" and a.Y and a.R and a.R.NAMES[key] then          -- (your own bars have looks of their own)
      set = l and l.set.runningonempty; for _, x in ipairs(a.Y.looks or {}) do if set and x.id == set[1] then look = x end end
    elseif set then look = a:Look(set[1]) end
    local v = look and look.values or {}
    return set and set[2] and set[2][key] or type(v.pos) == "table" and v.pos[key] or nil, nil, path and (set and set.v and set.v[path] or v[path]) or came
  end
  for _, m in pairs(hub.movers) do
    if m.addon.db then
      local at, tie, d = home(m); local v = sizeOf(m); if v and d and d ~= v then m.addon:Set(m.o.size, d) end
      m.addon.db.ties[m.key] = tie and A.Copy(tie) or nil; m.addon.db.pos[m.key] = at and { at[1], at[2] } or nil
      local o = own and type(own[m.addon.cfg.slug]) == "table" and own[m.addon.cfg.slug].v; local knows
      for k in pairs(extra(m) or {}) do if o and o[k] ~= nil then m.addon:Set(k, o[k]); knows = true end end
      if not o then local s, look = l and l.set[m.addon.cfg.slug], nil; look = s and m.addon.Look and m.addon:Look(s[1]) or nil; for _, k in ipairs(m.o.free or {}) do if k ~= m.o.size then local v = s and s.v and s.v[k] or look and look.values and look.values[k]; if v == nil then v = m.addon.cfg.defaults[k] end if v ~= nil and m.addon:Get(k) ~= v then m.addon:Set(k, v) end end end end
      if m.o.back and not at and not knows then m.o.back() end
    end
  end
  S.Each(function(a) a:PlaceAll() end); A:PlaceAll(); S.quiet = nil
  if was then was.o, was.t = spots(), nil end
  C_Timer.After(0.05, function() A:FitBoxes(); if side then side:Read() end end)
  return true
end
local function off(q) return select(5, A.Seen(q)) or 0 end          -- (how far the middle of what shows is from the middle of the frame)
local function buildEdit()
  bar = U.Panel(UIParent, "bg", "gold"); _G.TheCollectiveLayoutEditor = bar; bar:SetFrameStrata("TOOLTIP"); bar:SetSize(400, 262); bar:SetPoint("TOP", 0, -90); bar:EnableMouse(true); bar:SetMovable(true); bar:SetClampedToScreen(true)
  bar:RegisterForDrag("LeftButton"); bar:SetScript("OnDragStart", bar.StartMoving); bar:SetScript("OnDragStop", bar.StopMovingOrSizing)
  bar.logo = bar:CreateTexture(nil, "ARTWORK"); bar.logo:SetTexture(LOGO); bar.logo:SetSize(256, 64); bar.logo:SetPoint("TOP", 0, -10)
  bar.t = U.Text(bar, 12); bar.t:SetPoint("TOP", bar.logo, "BOTTOM", 0, -4); bar.t:SetWidth(368); bar.t:SetWordWrap(true); bar.t:SetJustifyH("CENTER"); bar.t:SetText("Click a box for its settings, drag it, pull its corner to size it.")
  local function check(text, x, get, set) local c = U.Check(bar, get, function(v) set(v); drawGrid() end); c:SetPoint("TOPLEFT", x, -120); local t = U.Text(bar, 12); t:SetPoint("LEFT", c, "RIGHT", 8, 0); t:SetText(text); return c end
  bar.show = check("Show grid", 16, function() return conf().on end, function(v) conf().on = v end)
  bar.snap = check("Snap to grid", 206, function() return conf().snap end, function(v) conf().snap = v end)
  local gl = U.Text(bar, 12); gl:SetPoint("TOPLEFT", 16, -155); gl:SetText("Grid size")
  bar.size = U.Slider(bar, 288, 8, 64, 4, function() return conf().size end, function(v) conf().size = v; drawGrid() end, function(v) return v .. " px" end); bar.size:SetPoint("TOPLEFT", 96, -151)
  local rl = U.Text(bar, 12); rl:SetPoint("TOPLEFT", 16, -188); rl:SetText("Group frames"); bar.rl = rl
  bar.group = U.Choice(bar, 130, { { "party", "Party" }, { "r10", "Raid of 10" }, { "r20", "Raid of 20" }, { "r40", "Raid of 40" } }, function() local x = hub.addons.everybodyin; return x and x.db.now or "party" end, function(v) local x = hub.addons.everybodyin; if x then x.db.now = v; x:Changed("now"); C_Timer.After(0.1, function() if S.editing then x:Arrange(false, true); x:Arrange(true, true) end end) end end); bar.group:SetPoint("TOPLEFT", 118, -182)
  local un = U.Button(bar, "Undo", 122, function() local o = table.remove(undo); if o then S.quiet = true; put(o); S.quiet = nil; was.o, was.t = spots(), nil; side:Read() end end); un:SetPoint("TOPRIGHT", -14, -182); bar.undo = un
  local re = U.Button(bar, "Reset positions and sizes", 196, S.ResetPlaces, 28); re:SetPoint("BOTTOMLEFT", 14, 14); U.Hint(re, "Reset positions and sizes", "Everything back to where your layout has it. Undo brings it back.")
  local done = U.Button(bar, "Done", 166, function() S.Edit(false) end, 28); done:SetPoint("BOTTOMRIGHT", -14, 14)
  table.insert(UISpecialFrames, "TheCollectiveLayoutEditor")
  bar:Hide(); bar:SetScript("OnHide", function() U.CloseMenu(); if S.editing then S.Edit(false) end end)          -- (Escape is leaving too)
  -- about the box you clicked: its name, and closed categories
  side = U.Panel(UIParent, "bg", "gold"); side:SetFrameStrata("TOOLTIP"); side:SetSize(280, 200); side:EnableMouse(true); side:SetMovable(true); side:SetClampedToScreen(true); side:RegisterForDrag("LeftButton")
  side:SetScript("OnDragStart", function() side.moved = true; side:StartMoving() end); side:SetScript("OnDragStop", side.StopMovingOrSizing)
  side.t = U.Text(side, 14, "accent", true); side.t:SetPoint("TOPLEFT", 12, -13); side.t:SetPoint("RIGHT", -44, 0); side.t:SetWordWrap(false)
  local x = U.Button(side, "", 22, function() A:PickBox(nil) end, 22); x:SetPoint("TOPRIGHT", -8, -8); U.Pic(x, "cross", 10, "button"):SetPoint("CENTER")
  local function p() return hub.picked end
  -- the place: one more category, above the ones the piece brings along
  local ph = U.Button(side, "", 256, function() side.open = not side.open; side:Read() end, 26); ph:SetWidth(244); U.Wear(ph.text, "accent"); ph.text:SetFont(U.BOLD, 13, ""); ph:SetPoint("TOPLEFT", 12, -40); ph.text:ClearAllPoints(); ph.text:SetPoint("LEFT", 9, 0); ph.text:SetText("Place"); ph.sign = U.Text(ph, 15, "button", true); ph.sign:SetPoint("RIGHT", -10, 0); side.ph = ph
  local pb = CreateFrame("Frame", nil, side); pb:SetPoint("TOPLEFT", 12, -70); pb:SetSize(256, 132); side.pb = pb
  local function num(label, x2, i) local t = U.Text(pb, 12, "soft"); t:SetPoint("TOPLEFT", x2, -9); t:SetText(label); local b = U.Edit(pb, 80, "0", function(v) v = tonumber(v); local q = p(); if v and q then local at = { q.nowx or 0, q.nowy or 0 }; at[i] = v; q.addon:MoveTo(q.key, at[1], at[2]); A:FitBoxes() end end); b:SetPoint("TOPLEFT", x2 + 18, -3); return b end
  side.x, side.y = num("x", 0, 1), num("y", 131, 2)
  local function b(text, x2, y, fn) local q = U.Button(pb, text, 125, function() if p() then fn(p()); A:FitBoxes(); side:Read() end end); q:SetPoint("TOPLEFT", x2, y); return q end
  b("To the middle", 0, -36, function(q) local dx = off(q); q.addon:MoveTo(q.key, -dx, q.nowy or 0) end); b("Mirror", 131, -36, function(q) local dx = off(q); q.addon:MoveTo(q.key, -(q.nowx or 0) - 2 * dx, q.nowy or 0) end)
  side.tie = b("Tie to...", 0, -67, function(q) if q.addon.db.ties[q.key] then q.addon:Tie(q.key) else hub.tying = q; side.h:SetText("Now click the piece it should follow.") end end)
  b("Put back", 131, -67, function(q) q.addon:ResetPlace(q.key) end)
  side.h = U.Text(pb, 11, "soft"); side.h:SetPoint("TOPLEFT", 0, -98); side.h:SetWidth(256); side.h:SetWordWrap(true)
  side.s = U.Scroll(side); side.l = A.E.Lines(side.s, 256, function() C_Timer.After(0.05, function() A:FitBoxes(); if S.editing then resized(); side:Read() end end) end); side.l.fold = true
  -- what a piece wants open at the top, above every category (list.top = how many lines)
  side.up = U.Scroll(side); side.up:SetPoint("TOPLEFT", 12, -40); side.up:SetPoint("RIGHT", -8, 0); side.lu = A.E.Lines(side.up, 256, function() C_Timer.After(0.05, function() A:FitBoxes(); if S.editing then side:Read() end end) end)
  side.set = U.Button(side, "All settings of this addon", 256, function() local q = p(); if q then local slug = q.addon.cfg.slug; S.Edit(false); if S.Open then S.Open(slug == A.cfg.slug and "map" or slug) end end end, 26); side.set:SetPoint("BOTTOMLEFT", 12, 12)
  -- as high as what is open, never higher than the screen
  local function size() local u = side.hasUp and side.lu.h + 6 or 0; side.up:SetShown(u > 0); side.up:SetHeight(math.max(u, 1)); ph:ClearAllPoints(); ph:SetPoint("TOPLEFT", 12, -40 - u); pb:ClearAllPoints(); pb:SetPoint("TOPLEFT", 12, -70 - u); local y = (side.open and 206 or 72) + u; pb:SetShown(side.open or false); ph.sign:SetText(side.open and "-" or "+"); side.s:ClearAllPoints(); side.s:SetPoint("TOPLEFT", 12, -y); side.s:SetPoint("BOTTOMRIGHT", -8, 46); side:SetHeight(math.min(y + (side.has and side.l.h + 4 or 0) + 46, UIParent:GetHeight() - 120)) end
  side.l.sized = function() if side.of then size() end end
  -- beside its box, on the side with room
  local function beside(q)
    if side.moved or not q.box then return end
    local x2, y2, w = A.Spot(q.box); if not x2 then return end
    local half = UIParent:GetWidth() / 2; local at = x2 + w / 2 + 14 + 280 < half and x2 + w / 2 + 14 or x2 - w / 2 - 14 - 280
    local top = UIParent:GetHeight() / 2; side:ClearAllPoints(); side:SetPoint("TOPLEFT", UIParent, "CENTER", A.Clamp(at, -half + 8, half - 288), A.Clamp(y2 + 120, -top + 420, top - 20))
  end
  function side:Read()
    local q = p(); side:SetShown(S.editing and q ~= nil or false); if not q then side.of = nil return end
    if side.of ~= q.id then
      side.of = q.id; side.open = false; beside(q)          -- (another box: every category closed)
      local list, a = A.E.PanelOf(q); local n = list and list.top or 0; side.hasUp = n > 0
      if n > 0 then local up, rest = {}, {}; for i, o in ipairs(list) do table.insert(i <= n and up or rest, o) end side.lu:Fill(q.id, up, a); list = rest end
      side.has = list ~= nil and #list > 0; side.s:SetShown(side.has)
      if side.has then if list[1][1] ~= "head" then list = A.Copy(list); table.insert(list, 1, { "head", "Settings" }) end side.l:Fill(q.id, list, a) end
    else if side.has then side.l:Read() end if side.hasUp then side.lu:Read() end end
    size()
    side.t:SetText(q.label); if not side.x.box:HasFocus() then side.x.box:SetText(tostring(A.Round(q.nowx or 0))) end if not side.y.box:HasFocus() then side.y.box:SetText(tostring(A.Round(q.nowy or 0))) end
    side.tie.text:SetText(q.addon.db.ties[q.key] and "Untie" or "Tie to..."); if not hub.tying then side.h:SetText("Arrow keys move it one step, with Shift ten.") end
  end
end
-- the logo: grows in the middle of the screen, then flies into the panel. Going out it rises and fades
local function boxes(a) for _, m in pairs(hub.movers) do if m.box then m.box:SetAlpha(a) end end end
local function fly(inn)
  if not intro then intro = CreateFrame("Frame", nil, UIParent); intro:SetFrameStrata("TOOLTIP"); intro:SetFrameLevel(200); intro:EnableMouse(false); intro.t = intro:CreateTexture(nil, "ARTWORK"); intro.t:SetTexture(LOGO); intro.t:SetAllPoints() end
  local t, lx, ly = 0, nil, nil
  local function at() local x, y = bar.logo:GetCenter(); local s = bar:GetEffectiveScale() / UIParent:GetEffectiveScale(); return (x or 800) * s, (y or 600) * s end
  local mx, my = UIParent:GetWidth() / 2, UIParent:GetHeight() / 2 + 40
  local function show(k, x, y, a) intro:SetSize(640 * k, 160 * k); intro:ClearAllPoints(); intro:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y); intro:SetAlpha(a) end
  local function over() intro:SetScript("OnUpdate", nil); intro:Hide() end
  if not inn then lx, ly = at(); show(0.4, lx, ly, 1) else bar:SetAlpha(0); bar.logo:SetAlpha(0); boxes(0); show(0.55, mx, my, 0) end
  intro:Show()
  intro:SetScript("OnUpdate", function(_, dt)
    t = t + math.min(dt, 0.05)
    if not inn then local k = math.min(1, t / 0.5); show(0.4 * (1 + 0.6 * k), lx, ly + 60 * k, 1 - k); if k >= 1 then over() end return end
    if t < 0.45 then local k = 1 - (1 - t / 0.45) ^ 2; show(0.55 + 0.5 * k, mx, my, k)
    elseif t < 1.1 then show(1.05 - 0.05 * math.min(1, (t - 0.45) / 0.2), mx, my, 1)
    elseif t < 1.65 then
      local k = (t - 1.1) / 0.55; k = k * k * (3 - 2 * k); lx, ly = at(); local c = k > 0.65 and (k - 0.65) / 0.35 or 0
      show(1 - 0.6 * k, mx + (lx - mx) * k, my + (ly - my) * k, 1 - c); bar:SetAlpha(k); bar.logo:SetAlpha(c)
    else over(); bar:SetAlpha(1); bar.logo:SetAlpha(1); boxes(1) end
  end)
end
function S.Edit(on)
  on = on and true or false
  if on and InCombatLockdown() then A:Print("not during a fight.") return false end
  if on == (S.editing == true) then return true end
  if on and not bar then buildEdit() end
  if on then S.Copy("Before the Layout Editor"); undo, was = {}, { o = spots() } end
  S.editing = on; hub.Moved = on and function() noted() end or nil          -- (for addons outside the shared base: "I was moved", one step back)
  hub.picked = nil
  S.Each(function(a) watch(a); if on and a:Live() then a:Arrange(true, true) elseif a.arranging then a:Arrange(false, true) end end)
  watch(A); if on or A.arranging then A:Arrange(on, true) end
  hub.endArrange = on and function() S.Edit(false) end or nil
  hub.onPick = on and function() side:Read() end or nil; hub.onSized = on and function() side:Read() end or nil
  side.of, side.moved = nil, nil
  drawGrid(); side:Read()
  if on then local e = hub.addons.everybodyin; e = e and e:Live() or false; bar.rl:SetShown(e); bar.group:SetShown(e); for _, w in ipairs({ bar.group, bar.show, bar.snap, bar.size }) do w:Read() end end
  if on then bar:Show(); fly(true) else bar:Hide(); bar:SetAlpha(1); boxes(1); if InCombatLockdown() or UnitAffectingCombat("player") then if intro then intro:SetScript("OnUpdate", nil); intro:Hide() end else fly(false) end end
  if S.window and on then S.window:Hide() end
  A:Fire("SCREEN")
  return true
end
A:Always("PLAYER_LOGIN", function() hub.startArrange = function() return S.Edit(true) end end)
A:Always("PLAYER_REGEN_DISABLED", function() if S.editing then S.Edit(false); if intro then intro:SetScript("OnUpdate", nil); intro:Hide() end A:Print("a fight started: the Layout Editor closed, everything stays where you put it.") end end)
-- ---------------------------------------------------------------- a picture of a layout: your screen, small, with names on it
-- Drawn from the layout itself, not from what happens to be on the screen, so it is the same for everybody.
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
    elseif look == "arcs" or look == "close" or look == "crown" then          -- (curves beside you, drawn as steps)
      local far = look == "close" and who == "target"
      if look == "crown" and who == "target" then for i = -5, 5 do add("box", x + i * 25, y + 6 - i * i * 1.4, 24, 9, c) end add("text", x, y + 40, "Your target", "text")
      else
        for side = -1, 1, 2 do if look ~= "arcs" or side == d then
          local cx, w = look == "arcs" and x - d * 28 or side * (far and 178 or 130), far and 6 or 11
          for i = -5, 5 do add("box", cx + side * (14 - i * i * 1.3), -20 + i * (far and 27 or 23), w, far and 25 or 21, (look == "arcs" or side < 0) and c or MANA) end
          if look == "arcs" then for i = -5, 5 do add("box", cx - side * 22 + side * (12 - i * i * 1.1), -20 + i * 20, 5, 18, MANA) end end
        end end
        add("text", look == "arcs" and x + d * 20 or 0, look == "arcs" and -172 or far and 185 or -172, who == "player" and "You" or "Your target", "text")
      end
    elseif look == "solid" then add("round", x, y + 8, 210, 62, c); add("box", x, y - 31, 206, 16, MANA); add("text", x - 60, y + 8, who == "player" and "You" or "Target", "text")
    elseif look == "quiet" then add("box", x, y - 8, 240, 20, c); add("box", x, y - 25, 240, 7, MANA); add("text", x + d * 64, y + 24, who == "player" and "You" or "Your target", "text")
    else add("round", x + d * 115, y, 66, 66, who == "player" and "6f86a8" or "9a6a5a"); add("dot", x + d * 115, y + 10, 28, 28, "e2c4a2"); add("box", x - d * 33, y + 9, 226, 44, c); add("box", x - d * 33, y - 25, 226, 14, MANA); add("text", x + d * 70, y + 58, who == "player" and "You" or "Your target", "text") end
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
        local arc = nil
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
