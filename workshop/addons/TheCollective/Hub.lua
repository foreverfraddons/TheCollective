-- The window: a list of everything at the left, the chosen page at the right.
local _, A = ...
local U, S, hub = A.UI, A.S, A.hub
local win, nav, body, frames, now = nil, {}, nil, {}, "home"
-- ---------------------------------------------------------------- the addons that already stood alone
local function loaded(x) for _, f in ipairs(x[3]) do if C_AddOns.IsAddOnLoaded(f) then return f end end end
S.Loaded = loaded
function S.OpenOther(x)
  local host = x.global and rawget(_G, x.global)
  if type(host) == "table" and type(host.Page) == "table" and host.Page.Build then S.Open("other:" .. x[1]) return true end
  -- (after the first typed command the game keeps its list of commands elsewhere)
  local quick = rawget(_G, "hash_SlashCmdList")
  for _, w in ipairs(x[4]) do local fn = type(quick) == "table" and quick["/" .. w:upper()]; if type(fn) == "function" then A.Try(fn, "") return true end end
  for _, w in ipairs(x[4]) do
    for key, fn in pairs(SlashCmdList) do
      local i = 1
      while true do
        local s = rawget(_G, "SLASH_" .. key .. i)
        if type(s) ~= "string" then break end
        if s:lower() == "/" .. w then A.Try(fn, "") return true end
        i = i + 1
      end
    end
  end
  A:Print(x[1] .. " has no window I can open from here.")
  return false
end
-- on, off, resting: a dot and a word
local function state(a) if a.held then return "gold", "Resting: " .. a.held elseif a:Live() then return "good", "On" end return "soft", "Off" end
S.State = state

-- The game sometimes leaves a text empty that was set while its card had no size yet (seen 2026-12-26). Written once more when
-- everything stands, it shows. Typing boxes and message lists are left alone.
function S.Wake(root)
  C_Timer.After(0, function()
    local n = 0
    local function walk(f)
      n = n + 1
      if n > 4000 or f:IsForbidden() or not f:IsShown() then return end
      local kind = f:GetObjectType()
      if kind == "EditBox" or kind == "ScrollingMessageFrame" then return end
      for _, t in ipairs({ f:GetRegions() }) do if t:GetObjectType() == "FontString" then local s = t:GetText(); if A.Secret(s) then elseif s and s ~= "" then U.Say(t, s) end end end
      for _, c in ipairs({ f:GetChildren() }) do walk(c) end
    end
    A.Try(walk, root)
  end)
end
-- ---------------------------------------------------------------- pages of our own
local function grid(row, items, w, h, make)
  local r, n = { c = {} }, 0
  function r:Read()
    local W = math.max(row:GetWidth() or 0, 400) - 28; local per = math.max(1, math.floor((W + 8) / (w + 8))); local cw = (W - (per - 1) * 8) / per
    local list = type(items) == "function" and items() or items
    for i, it in ipairs(list) do local c = r.c[i]; if not c then c = make(row); r.c[i] = c end c:ClearAllPoints(); c:SetSize(cw, h); c:SetPoint("TOPLEFT", 14 + (i - 1) % per * (cw + 8), -6 - math.floor((i - 1) / per) * (h + 8)); c:Fill(it); c:Show() end
    for i = #list + 1, #r.c do r.c[i]:Hide() end
    r.h = math.ceil(#list / per) * (h + 8) + 10
  end
  function r:Height() r:Read(); return r.h end
  return r
end
S.Grid = grid
local function tile(row)
  local c = U.Button(row, "", 250, function() end, 58); c.text:Hide()
  c.i = c:CreateTexture(nil, "ARTWORK"); c.i:SetSize(32, 32); c.i:SetPoint("LEFT", 11, 0); c.i2 = U.Pic(c, "round", 32, "chosen"); c.i2:SetPoint("LEFT", 11, 0); c.i3 = U.Text(c, 15, "accent", true); c.i3:SetPoint("CENTER", c.i2)
  c.n = U.Text(c, 13, "gold"); c.n:SetPoint("TOPLEFT", 53, -12); c.n:SetWordWrap(false); c.a = U.Text(c, 11, "soft"); c.a:SetPoint("TOPLEFT", 53, -31); c.a:SetWordWrap(false)
  c.sw = U.Check(c, function() return c.addon and c.addon.db.on end, function(v) if c.addon then c.addon:Set("on", v); C_Timer.After(0.05, S.Read) end end); c.sw:SetPoint("RIGHT", -10, 0); c.dot = U.Pic(c, "dot", 9, "soft"); c.dot:SetPoint("RIGHT", -16, 0)
  function c:Fill(x)
    local a = type(x) == "string" and hub.addons[x]
    c.addon = a
    local file = a and a.MEDIA .. "icon"
    c.i:SetShown(a ~= nil and a ~= false); if file then c.i:SetTexture(file) end
    local other = type(x) == "table"
    local name = a and a.cfg.name or other and x[1] or ""
    c.i2:SetShown(other); c.i3:SetText(other and name:sub(1, 1) or ""); local tw = math.max(60, (c:GetWidth() or 250) - 107); c.n:SetWidth(tw); c.a:SetWidth(tw); U.Say(c.n, name); c.sw:SetShown(a ~= nil and a ~= false); c.dot:SetShown(other)
    if a then local _, w = state(a); U.Say(c.a, a.held and w or S.ABOUT[x] or ""); U.Wear(c.a, a.held and "gold" or "soft"); c.sw:Read(); c:SetScript("OnClick", function() S.Open(x) end)
    else U.Say(c.a, x[2]); U.Wear(c.a, "soft"); U.Wear(c.dot, "good"); c:SetScript("OnClick", function() S.OpenOther(x) end) end
  end
  return c
end
local function here(g) local o = {}; for _, x in ipairs(g[2]) do if type(x) == "string" then if hub.addons[x] then o[#o + 1] = x end elseif loaded(x) then o[#o + 1] = x end end return o end
S.Here = here
local function missing() local o = {}; for _, g in ipairs(S.GROUPS) do for _, x in ipairs(g[2]) do if type(x) == "table" and not loaded(x) then o[#o + 1] = x[1] elseif type(x) == "string" and not hub.addons[x] then o[#o + 1] = S.NAMES[x] or x end end end return o end
local function homePage()
  local rows = { { "text", function() local on, rest = 0, 0; S.Each(function(a) if a.held then rest = rest + 1 elseif a:Live() then on = on + 1 end end); return ("%d of our addons are on%s. Click one for its settings, the switch turns it off completely."):format(on, rest > 0 and (", %d rest because another addon does their job"):format(rest) or "") end },
    { "custom", 44, function(row) local x = 14; for _, b in ipairs({ { "Layout Editor", function() S.Edit(true) end }, { "Change the layout", function() S.Open("layouts") end }, { "Colours", function() S.Open("look") end }, { "Start again with the questions", function() S.Setup(true) end } }) do local q = U.Button(row, b[1], 10, b[2], 28); q:SetWidth((q.text:GetStringWidth() or 60) + 26); q:SetPoint("LEFT", x, 0); x = x + q:GetWidth() + 8 end end } }
  for _, g in ipairs(S.GROUPS) do rows[#rows + 1] = { "head", g[1], show = function() return #here(g) > 0 end }; rows[#rows + 1] = { "custom", 60, function(row) return grid(row, function() return here(g) end, 250, 58, tile) end, show = function() return #here(g) > 0 end } end
  rows[#rows + 1] = { "text", function() return "Not installed: " .. table.concat(missing(), ", ") .. "." end, show = function() return #missing() > 0 end }
  return rows
end
-- the layouts: names at the left, one big picture at the right that follows your mouse
local function picker(row, more)
  local r = { b = {} }
  r.pic = S.Picture(row); r.name = U.Text(row, 15, "gold", true); r.about = U.Text(row, 13); r.about:SetWordWrap(true); r.about:SetJustifyV("TOP"); r.rest = U.Text(row, 12, "soft"); r.rest:SetWordWrap(true); r.rest:SetJustifyV("TOP")
  local function chosen() local id = A.db.layout; return (S.Layout(id) or A.sv.global.layouts[id]) and id or nil end
  local function item(id) for _, l in ipairs(r.list) do if l.id == id then return l end end return r.list[1] end
  function r:Show(id)
    local l = item(id); r.at = l.id
    r.pic:Draw(l.id); U.Say(r.name, l.name); U.Say(r.about, l.about or "")
    local o = {}; S.Each(function(a) if a.held then o[#o + 1] = a.cfg.name end end)
    U.Say(r.rest, #o > 0 and "Not on your screen now, because another addon does their job: " .. table.concat(o, ", ") .. "." or "")
  end
  function r:Read()
    r.list = {}; for _, l in ipairs(S.LAYOUTS) do r.list[#r.list + 1] = l end for _, l in ipairs(more()) do r.list[#r.list + 1] = l end
    local W = math.max(row:GetWidth() or 0, 560) - 28
    local lw = math.floor(math.min(270, W * 0.34)); local pw = W - lw - 14
    for i, l in ipairs(r.list) do
      local b = r.b[i]
      if not b then b = U.Button(row, "", lw, function() end, 62); b.text:Hide(); b.n = U.Text(b, 14, "gold", true); b.n:SetPoint("TOPLEFT", 12, -9); b.a = U.Text(b, 11, "soft"); b.a:SetPoint("TOPLEFT", 12, -28); b.a:SetWordWrap(true); b.a:SetJustifyV("TOP")
        b.x = U.Button(b, "", 20, function() A.sv.global.layouts[b.id] = nil; if A.db.layout == b.id then A.db.layout = "" end A:Changed("layout") end, 18); b.x:SetPoint("TOPRIGHT", -5, -5); U.Pic(b.x, "cross", 8, "button"):SetPoint("CENTER")
        b:HookScript("OnEnter", function() r:Show(b.id) end); b:HookScript("OnLeave", function() r:Show(chosen()) end); r.b[i] = b end
      b.id = l.id; b:SetSize(lw, 62); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 14, -6 - (i - 1) * 68); b.n:SetWidth(lw - 40); b.a:SetWidth(lw - 22)
      U.Say(b.n, l.name); U.Say(b.a, l.short or l.about or ""); b.x:SetShown(l.own == true); b:Mark(chosen() == l.id); b:SetScript("OnClick", function() S.UseLayout(l.id) end); b:Show()
    end
    for i = #r.list + 1, #r.b do r.b[i]:Hide() end
    local ph = math.floor(pw * 9 / 16)
    r.pic:SetSize(pw, ph); r.pic:ClearAllPoints(); r.pic:SetPoint("TOPLEFT", 14 + lw + 14, -6)
    r.name:ClearAllPoints(); r.name:SetPoint("TOPLEFT", r.pic, "BOTTOMLEFT", 2, -10); r.about:SetWidth(pw - 4); r.about:ClearAllPoints(); r.about:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -4); r.rest:SetWidth(pw - 4); r.rest:ClearAllPoints(); r.rest:SetPoint("TOPLEFT", r.about, "BOTTOMLEFT", 0, -5)
    r:Show(r.at and row:IsMouseOver() and r.at or chosen())
    r.h = math.max(#r.list * 68 + 10, ph + 90)
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function layoutPage()
  local function own() local o = {}; for n in pairs(A.sv.global.layouts) do o[#o + 1] = { id = n, name = n, own = true, about = "Kept by you" } end table.sort(o, function(a, b) return a.name < b.name end); return o end
  return { { "text", "A layout places and dresses every addon at once. It changes looks and places only, nothing else you set. Before each change a copy is kept, so you can go back." }, { "custom", 420, function(row) return picker(row, own) end },
    { "head", "Keep your own" }, { "edit", function(v) A:Print(S.KeepLayout(v) and "kept as " .. v .. "." or "that name can't be used.") end, "Keep the screen as it is now", "A name, then Enter" },
    { "head", "Layout Editor" }, { "button", function() S.Edit(true) end, "Move and size every piece of every addon", "Open", hint = "On a grid if you like. Pieces also snap to each other, and one can follow another." },
    { "head", "Go back" }, { "custom", 40, function(row) local r = { l = {} }; function r:Read() local c = S.Copies(); for i = 1, 6 do local x = r.l[i]; if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(32); x:SetPoint("TOPLEFT", 0, -(i - 1) * 34); x:SetPoint("RIGHT"); x.t = U.Text(x, 13); x.t:SetPoint("LEFT", 14, 0); x.b = U.Button(x, "Go back", 100, function() S.Back(i); A:Changed("copies") end); x.b:SetPoint("RIGHT", -14, 0); r.l[i] = x end x:SetShown(c[i] ~= nil); if c[i] then x.t:SetText(date("%d %b %H:%M", c[i].t) .. "  |cffa6a6a6" .. tostring(c[i].why) .. "|r") end end if not r.none then r.none = U.Text(row, 13, "soft"); r.none:SetPoint("TOPLEFT", 14, -10); r.none:SetText("Nothing changed yet.") end r.none:SetShown(#c == 0); r.h = math.max(1, math.min(6, #c)) * 34 + 6 end function r:Height() r:Read(); return r.h end return r end } }
end
local function lookPage()
  local function card(row) local c = U.Button(row, "", 10, function() end, 74); c.text:ClearAllPoints(); c.text:SetPoint("TOPLEFT", 12, -10); c.s = {}; for i = 1, 5 do local p = U.Pic(c, "round", 22, "bg"); p:SetPoint("BOTTOMLEFT", 12 + (i - 1) * 27, 11); c.s[i] = p end
    function c:Fill(x) c.text:SetText(x.name); for i, k in ipairs({ "bg", "panel", "line", "accent", "gold" }) do U.Wear(c.s[i], x.p[k] or U.BASE[k]) end c:Mark(A.db.colour == x.id); c:SetScript("OnClick", function() A:Set("colour", x.id); S.Paint() end) end return c end
  local function looks(row)
    local r = { l = {} }
    function r:Read()
      local n = 0
      S.Each(function(a, slug) if #a.cfg.looks == 0 then return end n = n + 1; local x = r.l[n]
        if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(36); x.slug = slug; x.t = U.Text(x, 13); x.t:SetPoint("LEFT", 14, 0); x.c = U.Choice(x, 210, function() local o = {}; local b = hub.addons[x.slug]; for _, l in ipairs(b.cfg.looks) do o[#o + 1] = { l.id, l.name } end for m in pairs(b.sv.layouts) do o[#o + 1] = { m, m } end if b.db.look == "custom" then o[#o + 1] = { "custom", "Your own changes" } end return o end, function() return hub.addons[x.slug].db.look end, function(v) if v ~= "custom" then hub.addons[x.slug]:UseLook(v) end end); x.c:SetPoint("RIGHT", -14, 0); r.l[n] = x end
        x.slug = slug; x.t:SetText(a.cfg.name); x.c:Read(); x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -(n - 1) * 38); x:SetPoint("RIGHT"); x:Show() end)
      for i = n + 1, #r.l do r.l[i]:Hide() end r.h = n * 38 + 6
    end
    function r:Height() r:Read(); return r.h end return r
  end
  return { { "text", "The colours of every window and bar. The addons that already stood alone keep their own." }, { "custom", 84, function(row) return grid(row, S.COLOURS, 180, 74, card) end },
    { "toggle", "ownAccent", "My own colour for lines and titles" }, { "colour", "accent", "That colour", show = function() return A.db.ownAccent end }, { "head", "The look of each addon" }, { "custom", 300, looks } }
end
local function momentPage()
  local function names() local o = { { "", "Nothing special" } }; for _, n in ipairs(A:Profiles()) do o[#o + 1] = { n, n } end return o end
  local rows = { { "text", function() return "Let the whole screen change by itself: choose which profile belongs to which moment. The topmost that is true wins, and afterwards everything goes back." .. (S.moment and " |cfff0c060Now: " .. S.moment .. ".|r" or "") end }, { "custom", 40, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText("Use this"); local c = U.Check(row, function() return A.sv.global.momentsOn end, function(v) A.sv.global.momentsOn = v; S.Moment() end); c:SetPoint("RIGHT", -14, 0); return c end } }
  for _, w in ipairs(S.WHEN) do rows[#rows + 1] = { "custom", 40, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(w[2]); local c = U.Choice(row, 210, names, function() return A.sv.global.moments[w[1]] or "" end, function(v) A.sv.global.moments[w[1]] = v ~= "" and v or nil; S.Moment() end); c:SetPoint("RIGHT", -14, 0); return c end } end
  rows[#rows + 1] = { "text", "Only one profile so far? Make another under Profiles: it starts as a copy of this one. Changes never happen in the middle of a fight, they wait for the end." }
  return rows
end
local picked = {}
local function profilePage()
  local code
  local function parts(row)
    local r = { b = {} }
    function r:Read() local i = 0; for _, slug in ipairs(S.ORDER) do if code and code.a[slug] and hub.addons[slug] then i = i + 1; local b = r.b[i]; if not b then b = U.Button(row, "", 176, function(q) picked[q.slug] = picked[q.slug] == false; r:Read() end, 26); r.b[i] = b; b:SetScript("OnClick", function() picked[b.slug] = picked[b.slug] == false; r:Read() end) end b.slug = slug; b.text:SetText(hub.addons[slug].cfg.name); b:Mark(picked[slug] ~= false); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 14 + (i - 1) % 4 * 184, -4 - math.floor((i - 1) / 4) * 32); b:Show() end end for j = i + 1, #r.b do r.b[j]:Hide() end r.h = math.ceil(i / 4) * 32 + 8 end
    function r:Height() r:Read(); return r.h end return r
  end
  return { { "text", function() return "One profile holds the settings of all our addons together. This character uses: " .. A:Profile() .. "." end },
    { "custom", 40, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText("Profile for this character"); local c = U.Choice(row, 210, function() local o = {}; for _, n in ipairs(A:Profiles()) do o[#o + 1] = { n, n } end return o end, function() return A:Profile() end, function(v) S.Choose(v) end); c:SetPoint("RIGHT", -14, 0); return c end },
    { "edit", function(v) v = strtrim(v):sub(1, 32); if v ~= "" then S.Choose(v) end end, "New profile, starting as a copy of this one", "A name, then Enter" }, { "button", function() if not S.DropProfile(A:Profile()) then A:Print("the Default profile stays.") end end, "Delete this profile everywhere", "Delete" },
    { "head", "One code for everything" }, { "custom", 80, function(row)
      local e = U.Edit(row, 100, "Paste a code here, or press Make my code"); e:ClearAllPoints(); e:SetPoint("TOPLEFT", 14, -8); e:SetPoint("RIGHT", -14, 0); e.box:SetMaxLetters(0)
      local m = U.Button(row, "Make my code", 130, function() code = nil; e.box:SetText(S.Code()); e.box:SetFocus(); e.box:HighlightText(); A:Print("press Ctrl+C to copy the code.") end); m:SetPoint("TOPLEFT", e, "BOTTOMLEFT", 0, -8)
      local r = U.Button(row, "Look inside", 130, function() local t, why = S.ReadCode(e.box:GetText()); if t then code = t; wipe(picked); picked.stagename = false else code = nil; A:Print(why) end A:Fire("REFRESHED") end); r:SetPoint("LEFT", m, "RIGHT", 8, 0)
      local k = U.Button(row, "Use the chosen parts", 160, function() if not code then return end local ok, n = S.TakeCode(code, picked); A:Print(ok and "the code is now your profile \"" .. n .. "\". Your old one is still there." or n); if ok then code = nil; e.box:SetText("") end A:Fire("REFRESHED") end); k:SetPoint("LEFT", r, "RIGHT", 8, 0)
      return { Read = function() k:SetShown(code ~= nil) end } end },
    { "text", "Click what you want from this code:", show = function() return code ~= nil end }, { "custom", 60, parts, show = function() return code ~= nil end } }
end
S.MAP = { { "text", function() local r = A.Map.Rival(); return r and (A.Map.Rests() and "|cfff0c060Resting: " .. r .. " dresses the minimap now.|r" or "|cfff0c060Both " .. r .. " and The Collective dress the minimap.|r") or "Six looks for the game's own minimap. The buttons of your addons are in the drawer." end }, { "toggle", "map.anyway", "Dress it all the same", show = function() return A.Map.Rival() ~= nil end },
  { "toggle", "map.on", "Our minimap" }, { "choice", "map.style", "Look", A.Map.STYLES }, { "text", function() return A.Map.ABOUT[A.db.map.style] or "" end },
  { "toggle", "map.accent", "Edge in the main colour" }, { "button", function() A.Map.Open() end, "The drawer with addon buttons", "Open or shut" }, { "toggle", "map.anim", "The drawer moves", hint = "Off: it is simply there, and gone." }, { "toggle", "map.shut", "Shut the drawer after a click", show = function() return A.db.map.style ~= "bare" end },
  { "toggle", "map.zone", "Where you are" }, { "toggle", "map.coords", "Coordinates" }, { "toggle", "map.clock", "Clock" }, { "toggle", "map.h24", "18:05 instead of 06:05", show = function() return A.db.map.clock end },
  { "toggle", "map.night", "Day or night" }, { "toggle", "map.track", "Tracking button" }, { "toggle", "map.wheel", "Zoom with the wheel" }, { "slider", "map.back", "Zoom out again after", 0, 60, 5, function(v) return v == 0 and "never" or v .. " s" end, show = function() return A.db.map.wheel end } }
S.WINDOW = { { "toggle", "menu", "Button in the game menu", hint = "CollectiveUI, above AddOns. Press Esc to see it." }, { "slider", "windowSize", "Size of this window", 0.7, 1.3, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end } }
S.FLIGHT = { { "text", "Every flight, with the time that is left. A flight that nobody has timed yet is timed once, and known from then on." }, { "toggle", "flight.on", "Flight timer" }, { "toggle", "flight.rest", "Rest while EverArrow counts the flight itself", show = function() return C_AddOns.IsAddOnLoaded("EverArrow") end } }
-- one slider, but every look keeps its own roundness
for i, k in ipairs({ "round", "rail", "bare", "framed", "five" }) do table.insert(S.MAP, 6, { "slider", "map.r." .. k, "Roundness", 0, 10, 1, function(v) return v <= 0 and "square" or v >= 10 and "a circle" or ("%d%%"):format(v * 10) end, show = function() return A.db.map.style == k end }) end
S.PAGES = { home = { "Home", homePage }, layouts = { "Layouts", layoutPage }, look = { "Colours and looks", lookPage }, moments = { "Moments", momentPage }, profiles = { "Profiles and codes", profilePage }, map = { "Minimap", function() return S.MAP end }, buttons = { "Menu and bags", function() return S.BUTTONS end }, flight = { "Flight timer", function() return S.FLIGHT end }, window = { "Window and menu", function() return S.WINDOW end } }
local TOP = { "home", "layouts", "look", "moments", "profiles", "map", "buttons", "flight", "window" }

-- ---------------------------------------------------------------- the window
local filter, clicked = "", nil
local drawNav
function drawNav()
  local list = {}
  local function hit(n, extra) return filter == "" or (n .. " " .. (extra or "")):lower():find(filter, 1, true) end
  -- a search also looks inside: page names and the words of every setting
  local function inside(a) if filter == "" then return false end for _, p in ipairs(a.cfg.pages or {}) do if p.name:lower():find(filter, 1, true) then return p.name end for _, o in ipairs(p) do for i = 2, 3 do if type(o[i]) == "string" and not o[i]:find("^[%w_%.]+$") and o[i]:lower():find(filter, 1, true) then return p.name end end end end return false end
  for _, k in ipairs(TOP) do if hit(S.PAGES[k][1]) then list[#list + 1] = { k, S.PAGES[k][1] } end end
  for _, g in ipairs(S.GROUPS) do local first = true
    for _, x in ipairs(here(g)) do local a = type(x) == "string" and hub.addons[x]; local n = a and a.cfg.name or x[1]; local deep = a and inside(a); local role = S.ROLES[a and x or x[1]]
      if hit(n, (a and S.ABOUT[x] or x[2]) .. " " .. (role and role[1] .. " " .. role[2] or "")) or deep then if first then list[#list + 1] = { nil, g[1] }; first = false end list[#list + 1] = { a and x or "other:" .. n, role and role[1] or n, a, not a and x, deep, n .. ": " .. (role and role[2] or x[2] or "") } end end end
  local y = 0
  for i, e in ipairs(list) do
    local b = nav[i]
    if not b then b = CreateFrame("Button", nil, win.nav.child); b.bg = U.Round(b, "chosen", 1); b.bg:SetAllPoints(); b.t = U.Text(b, 13); b.t:SetPoint("TOPLEFT", 12, -5); b.s = U.Text(b, 11, "soft"); b.s:SetPoint("TOPLEFT", 12, -24); b.s:SetWidth(180); b.s:SetWordWrap(true); b.d = U.Pic(b, "dot", 7, "soft"); b.d:SetPoint("TOPRIGHT", -10, -9); b:SetScript("OnEnter", function() if b.go then b.bg:SetAlpha(0.5) end end); b:SetScript("OnLeave", function() b.bg:SetAlpha(b.id == now and 1 or 0) end); nav[i] = b end
    b.id, b.go = e[1], e[1] ~= nil
    b.t:SetText(e[2]); U.Wear(b.t, not e[1] and "soft" or e[1] == now and "accent" or "text"); b.t:SetFont(e[1] and U.FONT or U.BOLD, e[1] and 13 or 11, ""); b.bg:SetAlpha(e[1] == now and e[1] ~= nil and 1 or 0)
    b.d:SetShown(e[3] ~= nil and e[3] ~= false); if e[3] then U.Wear(b.d, (state(e[3]))) end
    b:SetScript("OnClick", function() clicked = e[1]; if e[4] then drawNav(); S.OpenOther(e[4]) elseif e[1] then S.Open(e[1], e[5] or nil) end end); b:EnableMouse(e[1] ~= nil)
    if not e[1] then y = y + 8 end
    b:ClearAllPoints(); b:SetPoint("TOPLEFT", 6, -y); b:SetPoint("RIGHT", -4, 0); local more = e[6] and e[1] == clicked; b.s:SetShown(more or false); b.s:SetText(more and e[6] or "")
    local h = e[1] and 25 or 20; if more then h = 30 + math.max(12, b.s:GetStringHeight() or 12) end b:SetHeight(h); y = y + h + 1; b:Show()
  end
  for i = #list + 1, #nav do nav[i]:Hide() end
  win.nav.child:SetHeight(y + 8); win.nav.Draw()
end
function S.Read() if not (win and win:IsShown()) then return end drawNav(); local f = frames[now]; if f and f.collectivePage and f.collectivePage.Read then f.collectivePage:Read() end end
local function place() win:ClearAllPoints(); win:SetPoint("CENTER"); win:SetScale(A.db.windowSize) end
local function build()
  win = U.Panel(UIParent, "bg", "line"); S.window = win; win:SetSize(1040, 660); win:SetFrameStrata("HIGH"); win:SetToplevel(true); win:EnableMouse(true); win:SetMovable(true); win:SetClampedToScreen(true); _G.TheCollectiveWindow = win; table.insert(UISpecialFrames, "TheCollectiveWindow")
  local head = CreateFrame("Frame", nil, win); head:SetPoint("TOPLEFT", 1, -1); head:SetPoint("TOPRIGHT", -1, -1); head:SetHeight(42); head.bg = U.Round(head, "head"); head.bg:SetAllPoints(); head:EnableMouse(true); head:RegisterForDrag("LeftButton"); head:SetScript("OnDragStart", function() win:StartMoving() end); head:SetScript("OnDragStop", function() win:StopMovingOrSizing() end)
  local p = head:CreateTexture(nil, "ARTWORK"); p:SetTexture(A.MEDIA .. "icon"); p:SetSize(26, 26); p:SetPoint("LEFT", 12, 0); local t = U.Text(head, 18, "accent", true); t:SetPoint("LEFT", p, "RIGHT", 9, 0); t:SetText("The Collective"); win.sub = U.Text(head, 13, "soft"); win.sub:SetPoint("LEFT", 236, -1)
  local x = U.Button(head, "", 26, function() win:Hide() end); x:SetPoint("RIGHT", -8, 0); U.Pic(x, "cross", 12, "button"):SetPoint("CENTER")
  local mv = U.Button(head, "Layout Editor", 112, function() S.Edit(true) end); mv:SetPoint("RIGHT", x, "LEFT", -6, 0)
  local e = U.Edit(win, 204, "Search every setting"); e:SetPoint("TOPLEFT", 10, -52); e.typed = function(v) filter = strtrim(v or ""):lower(); drawNav() end; win.find = e
  win.nav = U.Scroll(win); win.nav:SetPoint("TOPLEFT", 4, -88); win.nav:SetPoint("BOTTOMLEFT", 4, 10); win.nav:SetWidth(222); win.nav.child:SetWidth(210)
  local l = U.Flat(win, "line", 1, "BORDER"); l:SetPoint("TOPLEFT", 228, -43); l:SetPoint("BOTTOMLEFT", 228, 1); l:SetWidth(1)
  body = CreateFrame("Frame", nil, win); body:SetPoint("TOPLEFT", 229, -48); body:SetPoint("BOTTOMRIGHT", -1, 1)
  win:SetScript("OnHide", U.CloseMenu); win:HookScript("OnShow", function() C_Timer.After(0, S.Read) end); win:Hide(); place()
end
-- id: a page of ours, the slug of an addon, or other:Name
function S.Open(id, page)
  if not win then build() end
  win:Show()
  if S.PAGES[id] == nil and not hub.addons[id] and not id:find("^other:") then id = "home" end
  U.CloseMenu(); now = id; clicked = id
  -- (an addon with a big editor gets a wider window)
  local wide = hub.addons[id] and hub.addons[id].cfg.wide or 1040; win:SetWidth(math.max(1040, math.min(wide, UIParent:GetWidth() / win:GetScale() - 20)))
  local f = frames[id]
  if not f then
    f = CreateFrame("Frame", nil, body); f:SetAllPoints(); frames[id] = f
    if S.PAGES[id] then f.p = A.Page.Build(f, { bare = true, name = S.PAGES[id][1], pages = { { name = S.PAGES[id][1], unpack(S.PAGES[id][2]()) } } })
    elseif hub.addons[id] then f.p = hub.addons[id].Page.Build(f)
    else for _, g in ipairs(S.GROUPS) do for _, x in ipairs(g[2]) do if type(x) == "table" and "other:" .. x[1] == id then local h = CreateFrame("Frame", nil, f); h:SetPoint("TOPLEFT", 4, -4); h:SetSize(800, 600); A.Try(rawget(_G, x.global).Page.Build, h) end end end end
  end
  for k, x in pairs(frames) do x:SetShown(k == id) end
  if page and f.p and f.p.OpenNamed then f.p:OpenNamed(page) end
  win.sub:SetText(S.PAGES[id] and S.PAGES[id][1] or hub.addons[id] and hub.addons[id].cfg.name .. "  " .. (hub.addons[id].cfg.version or "") or id:gsub("^other:", ""))
  S.Read(); S.Wake(win)
end
function A:ToggleWindow(page) if win and win:IsShown() and not page then win:Hide() return end S.Open(page or now) end
for _, m in ipairs({ "REFRESHED", "SCREEN", "SWITCHED" }) do A:Listen(m, function() S.Read() end) end
S.Place = place

-- ---------------------------------------------------------------- our button in the game menu (Esc), right above AddOns
-- A button of our own that is not in the game's list: the game's buttons keep their scripts, we only move the lower ones down.
local menu
local function menuLayout()
  local f = GameMenuFrame
  if not A.db.menu or not A.db.on then menu:Hide() return end
  if InCombatLockdown() and f:IsProtected() then return end
  local at, first
  for b in f.buttonPool:EnumerateActive() do
    if b.layoutIndex then
      if b:GetText() == ADDONS then at = b end
      if b.topPadding and (not first or b.layoutIndex < first.layoutIndex) then first = b end
    end
  end
  at = at or first
  local p, rel, rp, x, y = nil, nil, nil, nil, nil
  if at then p, rel, rp, x, y = at:GetPoint(1) end
  if not p then menu:Hide() return end
  local w, h = at:GetSize()
  menu:SetSize(w, h); menu:ClearAllPoints(); menu:SetPoint(p, rel, rp, x, y)
  menu:SetText("|cff" .. U.c.accent .. "Collective|r|cffffffffUI|r"); menu:Show()
  for b in f.buttonPool:EnumerateActive() do
    if b.layoutIndex and b.layoutIndex >= at.layoutIndex then
      local bp, brel, brp, bx, by = b:GetPoint(1)
      if bp then b:ClearAllPoints(); b:SetPoint(bp, brel, brp, bx, (by or 0) - h) end
    end
  end
  f:SetHeight(f:GetHeight() + h)
end
function S.GameMenu()
  local f = rawget(_G, "GameMenuFrame")
  if menu or type(f) ~= "table" or not f.Layout or not f.buttonPool then return menu end
  menu = CreateFrame("Button", "TheCollectiveMenuButton", f, "MainMenuFrameButtonTemplate"); menu:Hide()
  menu:SetScript("OnClick", function()
    if InCombatLockdown() then A:Print("after the fight. /tc opens it now.") return end
    HideUIPanel(f); S.Open(now or "home")
  end)
  hooksecurefunc(f, "Layout", function() A.Try(menuLayout) end)
  return menu
end

-- ---------------------------------------------------------------- the first time
local ask
function S.Setup(on)
  if not on then if ask then ask:Hide() end return end
  if InCombatLockdown() then return end
  if not ask then
    ask = U.Panel(UIParent, "bg", "accent"); ask:SetSize(1040, 640); ask:SetPoint("CENTER"); ask:SetFrameStrata("DIALOG"); ask:EnableMouse(true); ask.steps = {}
    ask.t = U.Text(ask, 20, "accent", true); ask.t:SetPoint("TOPLEFT", 24, -22); ask.s = U.Text(ask, 13, "soft"); ask.s:SetPoint("TOPLEFT", 24, -50)
    local QUESTIONS = { { "Where do you want things?", "Every layout can be changed later, piece by piece.", function() local r = layoutPage(); return { r[2] } end }, { "Which colours?", "They change right now, look around you.", function() local r = lookPage(); return { r[2], r[3], r[4] } end },
      { "What do you need?", "Switched off means nothing of it runs.", function() return { { "toggle", "stream", "I stream: hide my character's name from viewers", hint = "Stage Name switches itself on when you log in." }, { "head", "Our addons" }, { "custom", 300, function(row) return grid(row, function() local o = {}; S.Each(function(_, s) o[#o + 1] = s end); return o end, 250, 58, tile) end } } end } }
    for i, q in ipairs(QUESTIONS) do local f = CreateFrame("Frame", nil, ask); f:SetPoint("TOPLEFT", 10, -78); f:SetPoint("BOTTOMRIGHT", -10, 62); f.p = A.Page.Build(f, { bare = true, pages = { { name = "x", unpack(q[3]()) } } }); f.q = q; ask.steps[i] = f end
    ask.next = U.Button(ask, "Next", 120, function() if ask.i == #ask.steps then A.sv.global.done = true; S.Setup(false); A:Print("ready. /tc opens the settings.") else ask:Go(ask.i + 1) end end, 32); ask.next:SetPoint("BOTTOMRIGHT", -20, 18)
    ask.prev = U.Button(ask, "Back", 100, function() ask:Go(ask.i - 1) end, 32); ask.prev:SetPoint("RIGHT", ask.next, "LEFT", -8, 0); local skip = U.Button(ask, "Not now", 100, function() A.sv.global.done = true; S.Setup(false) end, 32); skip:SetPoint("BOTTOMLEFT", 20, 18)
    function ask:Go(i) ask.i = i; for n, f in ipairs(ask.steps) do f:SetShown(n == i) end ask.t:SetText(ask.steps[i].q[1]); ask.s:SetText(("%d of %d. %s"):format(i, #ask.steps, ask.steps[i].q[2])); ask.prev:SetShown(i > 1); ask.next.text:SetText(i == #ask.steps and "Done" or "Next"); ask.steps[i].p:Read(); S.Wake(ask) end
  end
  if win then win:Hide() end
  ask:SetScale(math.min(1, (UIParent:GetHeight() - 20) / 640, (UIParent:GetWidth() - 20) / 1040)); ask:Show(); ask:Go(1)
end
S.view = function() return win, frames, ask, nav end
