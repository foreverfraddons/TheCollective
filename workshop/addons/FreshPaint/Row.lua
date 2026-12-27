-- The game's menu buttons and bags in our look: a slim row (or two, or upright), and the bags as a second piece. Off until it is chosen; then the game's own row is put away.
local _, A = ...
local U, M = A.UI, A.M
local R = {}
A.R = R
local menu, bags, watch
local function lines(n, d) if d.lines == "up" then return 1, n elseif d.lines == "two" then return math.ceil(n / 2), 2 end return n, 1 end
-- puts n buttons into a frame, gives its size
local function set(f, list, d, plain)
  local s, g = d.size, d.gap
  local cols, rows = lines(#list, d); local pad = d.back and 5 or 0
  for i, b in ipairs(list) do
    M.Size(b, s, s); b.bare, b.kind = d.back, f.kind; b.v.bg:SetShown(not d.back); b.v.edge:SetShown(not d.back)
    local c, r; if d.lines == "up" then c, r = 0, i - 1 else c, r = (i - 1) % cols, math.floor((i - 1) / cols) end
    b:ClearAllPoints(); b:SetPoint("TOPLEFT", pad + c * (s + g), -pad - r * (s + g)); b:Show(); M.Paint(b)
  end
  f.ground:SetShown(d.back)
  return math.max(1, cols) * (s + g) - g + pad * 2, math.max(1, rows) * (s + g) - g + pad * 2
end
local function ground(f) f.ground = U.Panel(f, "bg", "line", 0.92); f.ground:SetAllPoints(); f.ground:SetFrameLevel(f:GetFrameLevel()); return f end
local function wanted() local o = {}; for _, x in ipairs(M.List()) do if not A.db.row.no[x.id] then o[#o + 1] = x end end return o end
local function bagList() local d, o = A.db.row, { 0 }; if d.small then for i = 1, 4 do o[#o + 1] = i end end if d.keyring and rawget(_G, "KeyRingButton") and KeyRingButton:IsShown() then o[#o + 1] = "key" end return o end
local BAGNAME = { [0] = "All", "One", "Two", "Three", "Four", key = "Key" }
-- (never in a fight)
local function fillMenu(f, name, plain)
  f.kind = "menu"; f.b = f.b or {}; local use = {}
  for i, x in ipairs(wanted()) do local b = f.b[i] or M.New(f, name and name .. i, plain); f.b[i] = b; M.Set(b, x); use[i] = b end
  for i = #use + 1, #f.b do f.b[i]:Hide() end
  return set(f, use, A.db.row)
end
local function fillBags(f, name, plain)
  f.kind = "bags"; f.by = f.by or {}; local use = {}
  for _, b in pairs(f.by) do b:Hide() end
  for i, k in ipairs(bagList()) do local b = f.by[k] or M.Bag(f, name and name .. BAGNAME[k], k, plain); f.by[k] = b; if not plain then M.Press(b, b.global) end use[i] = b end
  return set(f, use, A.db.row)
end
local fade
local function see()
  local d = A.db.row
  for _, f in ipairs({ menu or false, bags or false }) do if f and f:IsShown() then local a = (d.rest >= 1 or A.arranging or f:IsMouseOver(6, -6, -6, 6)) and 1 or d.rest; if f.a ~= a then f.a = a; f:SetAlpha(a) end end end
end
local function build()
  if menu then return end
  menu = ground(CreateFrame("Frame", "FreshPaintRow", UIParent, "SecureHandlerBaseTemplate")); bags = ground(CreateFrame("Frame", "FreshPaintBags", UIParent, "SecureHandlerBaseTemplate"))
  for _, f in ipairs({ menu, bags }) do f:SetFrameStrata("MEDIUM"); f:EnableMouse(false); f:SetSize(100, 30); f:Hide() end
  A:Piece("menu", menu, "Menu buttons", 757, -440, { size = "row.size", on = function() return A.db.row.menu end }); A:Piece("bags", bags, "Bags", 842, -486, { size = "row.size", on = function() return A.db.row.bags end })
end
function R.Refresh()
  local d = A.db.row
  local a, b = A:Live() and d.menu, A:Live() and d.bags
  if (a or b) and not menu and InCombatLockdown() then A:Safe("row", R.Refresh) return end
  if a or b then build() end
  M.Away("menu", a); M.Away("bags", b)
  if not menu then return end
  A:Safe("row", function()
    if a then menu:SetSize(fillMenu(menu, "FreshPaintMenu")); A:Place("menu") end
    if b then bags:SetSize(fillBags(bags, "FreshPaintBag")); A:Place("bags") end
    menu:SetShown(a and true or false); bags:SetShown(b and true or false)
  end)
  menu.a, bags.a = nil, nil; if not (a or b) or d.rest >= 1 then watch = A:Stop(watch); see() else watch = watch or A:Every(0.12, see); see() end
end
function R.view() return menu, bags end
-- (buttons come and go with your level: the game shows them later)
for _, e in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD" }) do A:On(e, function() if A.db.row.menu or A.db.row.bags then C_Timer.After(1, function() if A:Live() then R.Refresh() end end) end end) end

-- ---------------------------------------------------------------- settings
local LINES = { { "one", "One row" }, { "two", "Two rows" }, { "up", "Upright" } }
local function pct(v) return ("%d%%"):format(v * 100 + 0.5) end
local function looks() return { "slider", "row.size", "Size", 18, 60, 1 }, { "slider", "row.gap", "Space between", 0, 16, 1 }, { "choice", "row.lines", "Laid out as", LINES }, { "toggle", "row.back", "One panel behind them" }, { "slider", "row.rest", "Strength when the mouse is away", 0, 1, 0.05, function(v) return v <= 0 and "gone" or pct(v) end } end
local function which(k) return k == "bags" and { "toggle", "row.small", "The four bags too" } or { "head", "Which buttons" } end
local function rows(k)
  local o = { looks() }
  if k == "bags" then o[#o + 1] = which(k); o[#o + 1] = { "toggle", "row.keyring", "Key ring" } return o end
  o[#o + 1] = which(k)
  for _, e in ipairs(M.ALL) do local id = e[1]; o[#o + 1] = { "toggle", { function() return not A.db.row.no[id] end, function(v) A.db.row.no[id] = not v or nil; A:Changed("row.no") end }, e[3], show = function() return M.Get(id) ~= nil end } end
  return o
end
R.PAGE = { name = "Menu and bags", { "text", function() return M.Ruled() and "Whether this row is used is chosen in CollectiveUI, under Menu and bags. How it looks is set here." or "The game's own menu buttons and bags, in our look. They can stand anywhere: Layout Editor. Their keys and their clicks stay the same, also in a fight." end },
  { "toggle", "row.menu", "Menu buttons in our look", show = function() return not M.Ruled() end }, { "toggle", "row.bags", "Bags in our look", show = function() return not M.Ruled() end }, { "head", "Look" } }
for _, r in ipairs({ looks() }) do table.insert(R.PAGE, r) end
table.insert(R.PAGE, { "head", "Bags" }); table.insert(R.PAGE, { "toggle", "row.small", "The four bags too", hint = "Off: one bag with all the free places in it." }); table.insert(R.PAGE, { "toggle", "row.keyring", "Key ring" })
do local m = rows("menu"); for i = 6, #m do table.insert(R.PAGE, m[i]) end end
R.EDITOR = { kinds = { { "menu", "Menu buttons" }, { "bags", "Bags" } }, part = function(k) return rows(k) end, parts = function() return {} end, rows = rows,
  grip = function(_, id) if id == "*" then return { w = "row.size", h = "row.size" } end end,
  make = function(h, k) local b = k == "bags" and M.Bag(h, nil, 0, true) or M.New(h, nil, true); b.kind = k; b:SetPoint("CENTER"); if k ~= "bags" then M.Sign(b.v.pic, "book"); U.Wear(b.v.pic, M.colour, 1, "tint") end b.v.b = b; return b.v end,
  draw = function(v, k) v.b.kind = k; M.Size(v.b, A.db.row.size, A.db.row.size); M.Paint(v.b) end, size = function() return A.db.row.size, A.db.row.size end }
