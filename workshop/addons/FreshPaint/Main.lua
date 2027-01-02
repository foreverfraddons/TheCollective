-- Fresh Paint: switches, looks, settings.
local _, A = ...
local U, B, X, V, G = A.UI, A.B, A.X, A.V, A.G
local defaults = { w = {}, move = true, at = {}, sheet = "sheet", skin = "quiet", back = 0.97, head = true, accent = false, levels = true, enchant = true, weak = true, vendor = true, keepPaper = false, pageStyle = "beside", pageColour = true, pageSwap = true, pageSize = 100, pageAt = {}, row = { menu = false, bags = false, size = 30, gap = 4, lines = "one", back = false, rest = 1, small = true, keyring = true, no = {} } }
for _, w in ipairs(B.WINDOWS) do defaults.w[w[1]] = not w.careful and not w.new end
local looks = { { id = "quiet", name = "Quiet", about = "Charcoal, copper titles, thin lines.", values = { skin = "quiet" } }, { id = "glass", name = "Glass", about = "See-through panes without lines.", values = { skin = "glass" } }, { id = "gold", name = "Old gold", about = "Near black with a thin double gold line.", values = { skin = "gold" } } }
-- never two painters on one window
local OTHERS = { "EllesmereUIBlizzardSkin", "BetterBlizzSkins", "ForeverSimpleSkin", "Aurora", "ElvUI" }
function A.OnRefresh() B.All(); V.Refresh(); A:Safe("marks", X.Marks); X.Redraw(); A.R.Refresh() end
function A.OnArrange() A.R.Refresh() end
function A.OnOff() B.All(); V.Refresh(); A:Safe("marks", X.Marks); X.Self(false); A.R.Refresh(); local _, d, f = A.xview(); if d then d:Hide() end if f then f:Hide() end end
A:On("ADDON_LOADED", function() if A.sv then B.All(); V.Refresh() end end)          -- (windows the game loads when you first open them)
A:On("PLAYER_EQUIPMENT_CHANGED", function() C_Timer.After(0.2, function() if A:Live() then A:Safe("marks", X.Marks); X.Redraw() end end) end)
A:On("UPDATE_INVENTORY_DURABILITY", function() A:Safe("marks", X.Marks) end)
A:On("PLAYER_REGEN_ENABLED", function() B.All() end)
A:Listen("SHOWN", function(id, f) if id == "character" and f == rawget(_G, "CharacterFrame") then A:Safe("marks", X.Marks); X.Door(f) elseif id == "merchant" then X.Vendor(f) end end)

local function example() local o = {}; for i, g in ipairs({ { "Helm of the Tide", 58, 3 }, { "Amulet of Embers", 55, 3 }, { "Cinder Pauldrons", 61, 4 }, { "Cloak of Rain", 44, 2 }, { "Stormhide Vest", 60, 3 }, { "Worn Bracers", 39, 2 }, { "Grips of Thunder", 57, 3 }, { "Riverbelt", 52, 2 }, { "Legs of the Deep", 60, 3 }, { "Mudstompers", 47, 2 } }) do o[i] = { slot = i, name = g[1], lvl = g[2], q = g[3], enchanted = i % 3 == 0, needs = i % 3 == 1, icon = 135000 + i * 13 } end return o, 53.3 end
local function preview(box)
  local game = CreateFrame("Frame", nil, box); game:SetSize(250, 176); game:SetPoint("LEFT", 60, 0); game.p = U.Panel(game, "bg", "line"); game.p:SetAllPoints(); game.h = U.Flat(game.p, "head", 1, "BORDER"); game.h:SetPoint("TOPLEFT", 2, -2); game.h:SetPoint("TOPRIGHT", -2, -2); game.h:SetHeight(22); game.t = U.Text(game.p, 13, "accent", true); game.t:SetPoint("TOP", 0, -5); game.t:SetText("Fatedfr")
  game.s = {}; for i = 1, 8 do local s = CreateFrame("Frame", nil, game); s:SetSize(30, 30); s:SetPoint("TOPLEFT", i < 5 and 12 or 208, -32 - ((i - 1) % 4) * 35); s.i = U.Icon(s, 30); s.i:SetPoint("CENTER"); s.i:SetTexture(135000 + i * 13); s.l = U.WorldText(s, 11, "text", true); s.l:SetPoint("BOTTOM", 0, 1); game.s[i] = s end
  local demo = G.Example(game, { coat = game.p, titleText = game.t }); G.demo = demo
  local you = X.NewSelf(box, true); you:SetPoint("RIGHT", -40, 0)
  return function()
    local g, a = example(); local weak = A.db.weak and X.Weakest(g) or {}
    U.Wear(game.p.bg, "bg", A.db.back); game.h:SetShown(A.db.head); U.Wear(game.p.edge, A.db.accent and "accent" or "line")
    for i, s in ipairs(game.s) do s.l:SetText(A.db.levels and g[i].lvl or ""); s.l:SetTextColor(U.Hex(weak[i] and U.c.gold or X.QUAL[g[i].q])) end
    demo:Refresh(); if demo.last and demo.last ~= A.db.pageStyle and G.MENU[A.db.pageStyle] then demo:Open(true) end demo.last = A.db.pageStyle
    you:SetShown(A.db.sheet ~= "sheet"); if A.db.sheet ~= "sheet" then X.DrawSelf(you, g, a, A.db.sheet); you:SetScale(184 / you:GetHeight()) end
  end
end
local first = { name = "Windows", { "text", function() return "Every window has its own switch. Off means the game's own look, not touched at all. The ones that start switched off hold buttons the game protects: try those one at a time." end },
  { "custom", 40, function(row) local a = U.Button(row, "All in our look", 140, function() for _, w in ipairs(B.WINDOWS) do A.db.w[w[1]] = true end A:Changed("w") end); a:SetPoint("LEFT", 14, 0); local b = U.Button(row, "All the game's own", 150, function() for _, w in ipairs(B.WINDOWS) do A.db.w[w[1]] = false end A:Changed("w") end); b:SetPoint("LEFT", a, "RIGHT", 8, 0) end } }
local seen = {}
for _, w in ipairs(B.WINDOWS) do seen[w[4]] = seen[w[4]] or {}; table.insert(seen[w[4]], w) end
for _, g in ipairs(B.GROUPS) do if seen[g] then first[#first + 1] = { "head", g }; for _, w in ipairs(seen[g]) do first[#first + 1] = { "toggle", "w." .. w[1], w[2] } end end end
local pages = { first,
  { name = "Moving windows", { "toggle", "move", "Drag the game's windows by their top edge", hint = "It opens there again next time. Shift and right-click on the top edge puts it back." }, { "button", function() V.All() end, "Every window back to the game's own place", "Put back" }, { "text", "Not moved by us: loot, loot rolls, question boxes and the talking head, which the game places itself (use its edit mode), and separate bags. The combined bag does move." } },
  A.R.PAGE,
  G.PAGE,
  { name = "Your gear", { "choice", "sheet", "Your character", { { "sheet", "The game's window, repainted" }, { "list", "And a gear list beside it" }, { "around", "And your gear around you" } } }, { "button", function() X.Self() end, "Look at your gear now", "Show" }, { "toggle", "levels", "Item level on each piece" }, { "toggle", "weak", "Point at the weakest three", hint = "The first places to look for something better." }, { "toggle", "enchant", "Mark pieces without an enchant", hint = "From level 50." }, { "toggle", "vendor", "Search at vendors" } },
  { name = "Look", { "choice", "skin", "Look of the windows", { { "quiet", "Quiet" }, { "glass", "Glass" }, { "gold", "Old gold" } } }, { "slider", "round", "Roundness of every corner", 0, 12, 1, function(v) return v == 0 and "Square" or tostring(v) end, show = function() return A.hub.round == nil end }, { "slider", "back", "Background", 0.5, 1, 0.01, function(v) return ("%d%%"):format(v * 100 + 0.5) end }, { "toggle", "head", "Darker strip at the top" }, { "toggle", "accent", "Copper edge" }, { "toggle", "keepPaper", "Keep the paper", hint = "Letters, books and quests: the game's own sheet with dark letters. Off: our background with light ones." } } }
A:Setup({ name = "Fresh Paint", slug = "freshpaint", editor = A.D.EDITOR, edCheck = B.S.Check, wide = 1290, open = { ["row.no"] = true, pageAt = true }, rev = 13, version = "0.6.3", rivals = OTHERS, slash = { "paint", "freshpaint" }, words = "gear", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 200, command = function(w) if w == "gear" then X.Self() return true end end })
