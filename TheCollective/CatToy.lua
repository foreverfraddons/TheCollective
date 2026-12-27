-- Cat Toy has its own way of keeping settings (one set, no profiles). This lets it join the profiles, codes, copies and layouts here.
-- Its own file keeps only what is in use now; the profiles are kept with The Collective's settings.
local _, A = ...
local U, S, hub = A.UI, A.S, A.hub
-- (a layout changes how it looks, never what it does)
local NOT = { on = true, round = true, mini = true, miniAngle = true, errs = true, pos = true, ties = true, cast = true, gcd = true, show = true, cam = true, shake = true, calm = true }
local WORDS = { "Trail behind the mouse", "Mouse cursor", "Circle for casts and channels", "Circle for the global cooldown", "Shake the mouse to find it", "Colour of the casting circle", "Laser pointer shape", "Ring size, thickness, opacity", "Dark outline", "Centre dot", "Calm: no extra motion" }
function S.CatToy()
  local T = rawget(_G, "CatToy")
  if type(T) ~= "table" or type(T.db) ~= "table" or type(T.Page) ~= "table" or type(T.DEF) ~= "table" or type(T.Clean) ~= "function" or hub.addons.cattoy then return end
  local g = A.sv.global
  if type(g.cattoy) ~= "table" then g.cattoy = {} end
  for _, k in ipairs({ "profiles", "chars", "layouts" }) do if type(g.cattoy[k]) ~= "table" then g.cattoy[k] = {} end end
  local C = { sv = g.cattoy, lookKeys = {}, pieces = {}, pieceOrder = {}, char = A.char, MEDIA = "Interface\\AddOns\\CatToy\\Media\\", Encode = A.Encode, Tidy = function() end }
  local page = { name = "Cat Toy" }; for _, w in ipairs(WORDS) do page[#page + 1] = { "word", 0, w } end
  C.cfg = { name = "Cat Toy", slug = "cattoy", version = T.version, looks = {}, pages = { page }, defaults = T.DEF }
  for _, l in ipairs(T.LOOKS) do C.cfg.looks[#C.cfg.looks + 1] = { id = l[1], name = l[2], values = { look = l[1], class = false, r = l[3][1], g = l[3][2], b = l[3][3] } } end
  for k in pairs(T.DEF) do if not NOT[k] then C.lookKeys[k] = true end end
  local function plain(t) local o = {}; for k in pairs(T.DEF) do if k ~= "mini" and k ~= "miniAngle" then o[k] = t[k] end end return o end
  -- what is in use now, read fresh each time: { on, look, ... } plus the two empty lists every addon here has
  setmetatable(C, { __index = function(_, k) if k == "db" then local d = plain(T.db); d.pos, d.ties = {}, {}; return d end end })
  local function put(t) for k, def in pairs(plain(T.DEF)) do local v = t[k]; if v == nil then v = def end T.db[k] = v end T.Clean(T.db); T.Changed() end
  function C:Profile() return C.sv.chars[C.char] or "Default" end
  local function keep() C.sv.profiles[C:Profile()] = plain(T.db) end          -- (what you changed since belongs to the profile that was in use)
  C.Keep = keep
  function C:UseProfile(name, from)
    keep()
    if not C.sv.profiles[name] then C.sv.profiles[name] = A.Copy(C.sv.profiles[from or ""] or plain(T.db)) end
    C.sv.chars[C.char] = name; put(C.sv.profiles[name]); return true
  end
  function C:DropProfile(name)
    if name == "Default" or not C.sv.profiles[name] then return false end
    if C:Profile() == name then C:UseProfile("Default") end
    C.sv.profiles[name] = nil; for c, p in pairs(C.sv.chars) do if p == name then C.sv.chars[c] = nil end end
    return true
  end
  function C:Import(code, name)
    local t, why = A.Decode("cattoy", code)
    if not t then return false, why end
    keep()
    local d = plain(T.db); for k, v in pairs(plain(t)) do if type(v) == type(T.DEF[k]) then d[k] = v end end
    C.sv.profiles[name] = plain(T.Clean(d)); C.sv.chars[C.char] = name; put(C.sv.profiles[name])
    return true, name
  end
  function C:Get(k) return T.db[k] end
  function C:Set(k, v) if T.DEF[k] == nil or type(v) ~= type(T.DEF[k]) or T.db[k] == v then return end T.db[k] = v; T.Clean(T.db); T.Changed(); A:Fire("SCREEN") end
  function C:Look(id) for _, l in ipairs(C.cfg.looks) do if l.id == id then return l end end end
  function C:UseLook(id) local l = C:Look(id); if not l then return false end for k, v in pairs(l.values) do T.db[k] = v end T.Changed(); return true end
  function C:Live() return T.db.on == true end
  function C:Changed() T.Changed() end
  function C:PlaceAll() end
  function C:Listen() end
  function C:ToggleWindow() S.Open("cattoy") end
  function C:Arrange() return true end
  C.Page = { Build = function(parent)
    if parent.collectivePage then return parent.collectivePage end
    local sw = U.Check(parent, function() return T.db.on end, function(v) C:Set("on", v) end); sw:SetPoint("TOPRIGHT", -16, -6); U.Hint(sw, "Use Cat Toy", "Switched off, nothing of it runs.")
    local t = U.Text(parent, 14, "accent", true); t:SetPoint("TOPLEFT", 16, -9); t:SetText("Cat Toy")
    local reset = U.Button(parent, "Back to defaults", 126, T.Defaults, 24); reset:SetPoint("RIGHT", sw, "LEFT", -10, 0)
    local sc = U.Scroll(parent); sc:SetPoint("TOPLEFT", 0, -34); sc:SetPoint("BOTTOMRIGHT", 0, 4)          -- (its page is taller than our window)
    local f = T.Page.Build(sc.child); f:SetPoint("TOPLEFT"); sc.child:SetHeight(T.Page.H or 572); sc.Draw()
    local P = {}; function P:Read() sw:Read(); sc.Draw(); f.Refresh() end function P:OpenNamed() end
    parent.collectivePage = P; P:Read(); return P
  end }
  hub.addons.cattoy = C
  -- another character, or The Collective is new here: Cat Toy follows the profile this character uses
  local mine = C.sv.profiles[C:Profile()]
  if g.cattoy.last ~= C.char and type(mine) == "table" then put(mine) end
  g.cattoy.last = C.char
  return C
end
A:Always("PLAYER_LOGOUT", function() local c = hub.addons.cattoy; if c and c.Keep then c.Keep() end end)
