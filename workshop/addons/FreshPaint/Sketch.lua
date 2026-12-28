-- The editor's pictures: every window Fresh Paint paints, drawn with the parts it has, dressed by the same rules as the real one (Style.lua).
local _, A = ...
local U, B, S = A.UI, A.B, A.B.S
local D = {}
A.D = D
-- how each window is built up: layout, width, height, tabs, buttons, and the parts besides ground, strip, title, line and closing button:
-- t tabs, b buttons, f fields and lists, i item places, h headings, r scroll bar; x = no closing button
local W = {
  character = { "body", 540, 420, "Character,Reputation,Skills,PvP", "", "tfih" }, spells = { "icons", 620, 440, "Spells,Talents", "Apply changes", "tbfr" }, dress = { "body", 420, 440, "", "Reset,Close", "bfi" }, inspect = { "body", 420, 420, "Character,PvP,Talents", "Talents", "tbfi" },
  currency = { "form", 320, 220, "", "Move,Cancel", "bf" }, legacy = { "icons", 600, 420, "Adventure,Work", "Apply", "tbf" }, transmog = { "body", 600, 440, "Items,Sets", "Apply", "tbfir" }, collections = { "list", 600, 440, "Mounts,Pets,Toys,Heirlooms", "Mount", "tbfr" }, achieve = { "list", 600, 430, "Achievements,Guild,Statistics", "", "tfrh" }, stable = { "list", 560, 420, "", "Stable", "bfr" },
  merchant = { "goods", 340, 450, "Vendor,Buyback", "Repair all,Sell grey", "tbfi" }, mail = { "list", 340, 430, "Inbox,Send mail", "Open all", "tbfir" }, trade = { "goods", 360, 430, "", "Trade,Cancel", "bfi" }, auction = { "list", 640, 440, "Buy,Sell,Auctions", "Search,Bid", "tbfir" }, loot = { "goods", 230, 260, "", "", "fir" },
  rolls = { "small", 290, 90, "", "Need,Greed,Pass", "bix" }, lootlog = { "list", 300, 360, "", "", "fir" }, blackmarket = { "list", 620, 420, "", "Bid", "bfir" },
  quest = { "text", 340, 440, "", "Accept,Decline", "bfirh" }, questlog = { "text", 340, 440, "", "Abandon,Share,Track", "bfirh" }, map = { "map", 660, 440, "", "Track", "bfr" }, gossip = { "text", 340, 440, "", "Goodbye", "bfr" }, book = { "text", 340, 440, "", "Back,Next", "bfr" },
  talking = { "small", 420, 120, "", "", "" }, social = { "list", 340, 430, "Friends,Who,Raid", "Add friend,Send message", "tbfr" }, guild = { "list", 620, 430, "Chat,Roster,Perks,Info", "Invite member", "tbfr" }, guildtools = { "form", 360, 320, "", "Save,Cancel", "bfr" }, tabard = { "body", 360, 420, "", "Accept,Cancel", "bf" }, channels = { "list", 360, 400, "", "New channel,Settings", "bfr" }, choice = { "text", 560, 320, "", "Choose", "bh" },
  crafts = { "list", 640, 450, "Recipes,Specialisations,Orders", "Create,Create all", "tbfirh" }, orders = { "list", 620, 430, "Browse,My orders", "Search,Place order", "tbfir" }, trainer = { "list", 340, 440, "", "Train", "bfr" }, flight = { "map", 480, 420, "", "", "" }, sockets = { "goods", 340, 340, "", "Apply", "bfi" }, upgrade = { "goods", 340, 380, "", "Upgrade", "bfi" }, digging = { "list", 460, 420, "Summary,Completed", "Solve", "tbfih" },
  finder = { "list", 380, 440, "Look for group,Browse", "Sign up,Refresh", "tbfr" }, ready = { "small", 300, 130, "", "Ready,Not ready", "bx" }, raid = { "list", 380, 430, "", "Ready check,Raid info", "bfr" }, score = { "list", 600, 400, "All,Alliance,Horde", "Leave", "tbfr" }, zonemap = { "map", 300, 220, "", "", "" }, recap = { "list", 340, 320, "", "Close", "bfi" },
  menu = { "menu", 220, 360, "", "Options,Shop,AddOns,Edit Mode,Support,Macros,Log Out,Exit Game,Return to Game", "bx" }, options = { "list", 660, 460, "Game,AddOns", "Defaults,Close", "tbfrh" }, addons = { "list", 480, 440, "", "Enable all,Disable all,Okay", "bfr" }, macros = { "icons", 340, 430, "General,Personal", "New,Delete,Save", "tbfr" }, keys = { "list", 460, 420, "", "Okay,Cancel", "bfr" }, editmode = { "form", 420, 400, "", "Save,Revert", "bfrh" }, cooldowns = { "icons", 400, 430, "Spells,Buffs", "Revert", "tbfrh" }, chatset = { "list", 560, 430, "", "Defaults,Okay", "bfrh" }, colour = { "form", 360, 260, "", "Okay,Cancel", "bfx" }, calendar = { "map", 600, 440, "", "", "f" }, clock = { "form", 240, 220, "", "Alarm on", "bf" }, help = { "text", 560, 420, "", "Open a ticket", "bfrh" },
  popups = { "small", 330, 120, "", "Accept,Cancel", "bfx" }, tips = { "tip", 250, 150, "", "", "" },
  bags = { "goods", 360, 330, "", "", "fi" }, bank = { "goods", 440, 420, "Bank,Warband", "Deposit all", "tbfi" }, guildbank = { "goods", 560, 400, "Bank,Log,Money log", "Deposit,Withdraw", "tbfi" }, split = { "form", 190, 110, "", "Okay,Cancel", "bfx" },
}
D.W = W
local byId = {}; for _, w in ipairs(B.WINDOWS) do byId[w[1]] = w end
D.byId = byId
local TITLE = { merchant = "Haddon Marsh", character = "Fatedfr", menu = "Game Menu", tips = "Cinderwake Blade", gossip = "Ysolde Finch", quest = "A Letter for Thalen", book = "Notes from the Road", flight = "Flight Master", talking = "Captain Orsk" }
local NAMES = { "Silk Cloth", "Cinderwake Blade", "Minor Potion", "Traveler Boots", "Oiled Thread", "Runed Rod", "Wool Bandage", "Copper Bar", "Riverbelt", "Old Lantern" }
local QUAL = { "9d9d9d", "a94bf2", "ffffff", "1eff00", "9d9d9d", "0070dd", "ffffff", "ffffff", "1eff00", "0070dd" }
local PEOPLE = { "Oswin", "Tamsin", "Borin", "Maelie", "Dorrik", "Sela", "Garrow", "Fenn", "Ilya", "Corvin" }
local function id(k) return type(k) == "string" and k:match("^w:(.+)$") or nil end
D.Id = id

-- ---------------------------------------------------------------- the drawing. Everything in it is ours and only made once per window
local function boxOf(f, inset, layer)          -- a filled box with a line, like the brush makes on the real one
  local a, e = f:CreateTexture(nil, "BACKGROUND"), f:CreateTexture(nil, layer or "BORDER"); for _, q in ipairs({ a, e }) do q:SetPoint("TOPLEFT", inset or 0, -(inset or 0)); q:SetPoint("BOTTOMRIGHT", -(inset or 0), inset or 0) end U.Shape(a, "r"); U.Shape(e, "e")
  return { a = a, e = e, new = function() return f:CreateTexture(nil, layer or "BORDER") end }
end
local function holder(o) local h = CreateFrame("Frame", nil, o); h:EnableMouse(false); return h end
local function split(s) local t = {}; for x in (s or ""):gmatch("[^,]+") do t[#t + 1] = x end return t end
local function press(o, kind, text)          -- a button or a tab with its words
  local b = CreateFrame("Frame", nil, o); b:EnableMouse(false); b.q = boxOf(b, 1); b.t = b:CreateFontString(nil, "OVERLAY"); b.t:SetFont(STANDARD_TEXT_FONT, 12, ""); b.t:SetPoint("LEFT", 6, 0); b.t:SetPoint("RIGHT", -6, 0); b.t:SetWordWrap(false); b.t:SetJustifyH("CENTER"); b.t:SetText(text); b.own = kind == "tab" and "ffd100" or "ffd100"; b.t:SetTextColor(U.Hex(b.own)); b.w = math.max(kind == "tab" and 54 or 70, (b.t:GetStringWidth() or 40) + 22)
  return b
end
function D.Make(hold, kind)
  local me = id(kind); local d, w = W[me], byId[me]
  local o = CreateFrame("Frame", nil, hold); o:SetPoint("CENTER"); o.id, o.d, o.w = me, d, w; o.fonts = {}
  local has = {}; for c in d[6]:gmatch("%a") do has[c] = true end
  local seen = type(A.sv.global.parts) == "table" and A.sv.global.parts[me] or {}
  for k, c in pairs({ tab = "t", button = "b", field = "f", slot = "i", heading = "h", scroll = "r" }) do if seen[k] then has[c] = true end end
  o.has = has
  local wide, high = d[2], d[3]
  -- (as wide and high as the real one, when the game has it already)
  local real = rawget(_G, w[3][1]); if type(real) == "table" and real.GetSize and not (real.IsForbidden and real:IsForbidden()) then local a, b = real:GetSize(); a, b = A.Plain(a), A.Plain(b); if a and b and a > 150 and b > 90 and d[1] ~= "menu" and d[1] ~= "tip" then wide, high = A.Clamp(a, d[2] * 0.8, d[2] * 1.3), A.Clamp(b, d[3] * 0.8, d[3] * 1.3) end end
  o.W, o.H = wide, high; o:SetSize(wide, high)
  o.ground = o; if me == "character" then o.ground = CreateFrame("Frame", nil, o); o.ground:EnableMouse(false); o.ground:SetAllPoints(); o.ground:SetFrameLevel(math.max(0, (o:GetFrameLevel() or 1) - 1)) end          -- (that one grows with its rail)
  S.NewCoat(o.ground)
  o.title = o:CreateFontString(nil, "OVERLAY"); o.title:SetFont(STANDARD_TEXT_FONT, 13, ""); o.title:SetPoint("TOPLEFT", 28, -5); o.title:SetPoint("TOPRIGHT", -28, -5); o.title:SetJustifyH("CENTER"); o.title:SetWordWrap(false)
  local said = real and (real.TitleText or real.TitleContainer and real.TitleContainer.TitleText); said = type(said) == "table" and said.GetText and A.Plain(said:GetText()) or nil
  o.title:SetText(TITLE[me] or type(said) == "string" and said ~= "" and said or w[2]); o.title:SetTextColor(U.Hex(U.c.accent))
  local tip = d[1] == "tip"
  local top, left, right, low = tip and 8 or 30, 10, -10, 10
  local function sect() local h = holder(o); return h end
  -- what the mouse can choose
  local g = sect(); g:SetPoint("TOPLEFT", 10, -26); g:SetPoint("BOTTOMRIGHT", -10, 14); A:Part(o, "back", "Background", g, { bare = true })
  if not tip then local h = sect(); h:SetPoint("TOPLEFT", 1, -1); h:SetPoint("TOPRIGHT", -1, -1); h:SetHeight(22); o.strip = h; A:Part(o, "head", "Title strip", h, { bare = true }) end
  if not tip then A:Part(o, "title", "Title", o.title, { bare = true }) end
  local e = sect(); e:SetPoint("BOTTOMLEFT", 0, -3); e:SetPoint("BOTTOMRIGHT", 0, -3); e:SetHeight(12); A:Part(o, "edge", "Border", e, { bare = true })
  if not has.x and not tip then local c = CreateFrame("Frame", nil, o); c:SetSize(24, 24); c:SetPoint("TOPRIGHT", 0, 1); c:EnableMouse(false); c.q = boxOf(c, 3); c.x = U.Pic(c, "cross", 10, "button", "OVERLAY"); c.x:SetPoint("CENTER"); o.close = c; A:Part(o, "close", "Closing button", c, { bare = true }) end
  o.tabs, o.btn, o.field, o.slot, o.heads, o.words = {}, {}, {}, {}, {}, {}
  if me == "character" then          -- (its six page buttons, where you chose to have them)
    o.pages = A.G.Example(o, { still = true, small = 1, coat = o.ground, titleText = o.title }); o.pageHold = sect(); A:Part(o, "tab", "Tabs", o.pageHold, { bare = true })
  elseif has.t then
    local h = sect(); h:SetPoint("TOPLEFT", o, "BOTTOMLEFT", 8, 2); h:SetHeight(30); local x = 0; local list = split(d[4]); if #list == 0 then list = { "One", "Two" } end
    for i, n in ipairs(list) do local b = press(h, "tab", n); b:SetSize(b.w, 28); b:SetPoint("LEFT", x, 0); b.on = i == 1; if i == 1 then b.own = "ffffff"; b.t:SetTextColor(1, 1, 1) end x = x + b.w + 2; o.tabs[i] = b end
    h:SetWidth(x); A:Part(o, "tab", "Tabs", h, { bare = true })
  end
  if has.b then
    local h, list = sect(), split(d[5]); if #list == 0 then list = { "Okay" } end
    if d[1] == "menu" then
      h:SetPoint("TOPLEFT", 18, -36); h:SetPoint("BOTTOMRIGHT", -18, 16); local bh = (high - 52) / #list
      for i, n in ipairs(list) do local b = press(h, "button", n); b:SetPoint("TOPLEFT", 0, -(i - 1) * bh); b:SetPoint("RIGHT"); b:SetHeight(bh - 4); o.btn[i] = b end
    else
      local x = 0; for i, n in ipairs(list) do local b = press(h, "button", n); if x + b.w > wide - 24 then break end b:SetSize(b.w, 24); b:SetPoint("LEFT", x, 0); x = x + b.w + 6; o.btn[i] = b end
      h:SetSize(math.max(x - 6, 20), 26); if d[1] == "small" or d[1] == "form" or d[1] == "text" then h:SetPoint("BOTTOM", 0, 10) else h:SetPoint("BOTTOMRIGHT", -12, 9) end low = 42
    end
    A:Part(o, "button", "Buttons", h, { bare = true })
  end
  local function word(p, text, size, col, bold) local t = p:CreateFontString(nil, "OVERLAY"); t:SetFont(STANDARD_TEXT_FONT, size or 12, ""); t:SetText(text); t:SetTextColor(U.Hex(col or "f1ece2")); t:SetWordWrap(false); return t end
  local function field(x1, y1, x2, y2) local f = CreateFrame("Frame", nil, o); f:EnableMouse(false); f:SetPoint("TOPLEFT", x1, -y1); f:SetPoint("BOTTOMRIGHT", x2, y2); f.q = boxOf(f); o.field[#o.field + 1] = f; return f end
  local function slot(p, n, size) local f = CreateFrame("Frame", nil, p); f:EnableMouse(false); f:SetSize(size, size); f.q = boxOf(f, 0, "OVERLAY"); f.i = f:CreateTexture(nil, "ARTWORK"); f.i:SetAllPoints(); f.i:SetTexture(134400 + (n * 7) % 60); f.i:SetTexCoord(0.08, 0.92, 0.08, 0.92); U.Clip(f.i, f); f.col = QUAL[(n - 1) % 10 + 1]; o.slot[#o.slot + 1] = f; return f end
  local function heading(p, text, x, y) local h = holder(p); h:SetPoint("TOPLEFT", x, -y); h:SetPoint("RIGHT", -8, 0); h:SetHeight(20); h.t = word(h, text, 13); h.t:SetPoint("LEFT", 4, 0); h.t:SetPoint("RIGHT", -4, 0); h.t:SetJustifyH("LEFT"); h.l = h:CreateTexture(nil, "BORDER"); h.l:SetPoint("BOTTOMLEFT", 2, 0); h.l:SetPoint("BOTTOMRIGHT", -2, 0); h.l:SetHeight(1); o.heads[#o.heads + 1] = h; return h end
  local function rows(p, first, n, step, with, x)
    for i = 1, n do
      local y = first + (i - 1) * step
      if with then local s = slot(p, i, step - 6); s:SetPoint("TOPLEFT", 8, -y); local t = word(p, NAMES[(i - 1) % 10 + 1], 12, QUAL[(i - 1) % 10 + 1]); t:SetPoint("TOPLEFT", 8 + step, -y - step / 2 + 9)
      else local t = word(p, me == "social" and PEOPLE[(i - 1) % 10 + 1] or (me == "guild" or me == "raid" or me == "score" or me == "finder") and PEOPLE[(i + 2) % 10 + 1] or (w[4] == "Trade" or w[4] == "Crafts" or w[4] == "Bags and bank") and NAMES[(i * 3) % 10 + 1] or w[2] .. " " .. i, 12, i % 3 == 1 and "ffd100" or "f1ece2"); t:SetPoint("TOPLEFT", x or 10, -y - 3) end
    end
  end
  local L = d[1]; local first = has.f and field or nil; local main
  if tip then
    local t = word(o, "Cinderwake Blade", 14, "a94bf2"); t:SetPoint("TOPLEFT", 10, -10)
    for i, x in ipairs({ "Two-Hand                    Sword", "61 - 92 Damage", "+14 Strength", "+9 Stamina", "Requires Level 48" }) do local q = word(o, x, 12); q:SetPoint("TOPLEFT", 10, -12 - i * 20) end
  elseif L == "menu" then main = nil
  elseif L == "small" then
    local t = word(o, me == "rolls" and "Cinderwake Blade" or me == "talking" and "Hold the bridge until the bells ring." or "Are you ready?", 13); t:SetPoint("TOP", me == "rolls" and 20 or 0, -32)
    if has.i then slot(o, 2, 34):SetPoint("TOPLEFT", 12, -30) end if has.f then field(70, high - 66, -70, 44) end
  elseif L == "body" then
    local n = math.floor((high - top - low - 6) / 40); local mid = has.h and 0.56 or 1
    if has.i then for i = 1, n do slot(o, i, 34):SetPoint("TOPLEFT", 10, -top - 4 - (i - 1) * 40); slot(o, i + 3, 34):SetPoint("TOPLEFT", wide * mid - (has.h and 34 or 44), -top - 4 - (i - 1) * 40) end end
    local x1, x2 = has.i and 52 or 12, has.i and wide * mid - (has.h and 42 or 52) or wide - 12
    local f = field(x1, top + 4, x2 - wide, low); local doll = f:CreateTexture(nil, "ARTWORK"); doll:SetTexture(U.M .. "r8"); if doll.SetTextureSliceMargins then doll:SetTextureSliceMargins(11, 11, 11, 11) end doll:SetPoint("BOTTOM", 0, 14); doll:SetSize(math.min(70, (x2 - x1) * 0.5), (high - top - low) * 0.5); doll:SetVertexColor(0.3, 0.28, 0.25); local face = U.Pic(f, "dot", 46, nil); face:SetPoint("BOTTOM", doll, "TOP", 0, 5); face:SetVertexColor(0.3, 0.28, 0.25)
    if has.h then local g2 = field(wide * mid + 10, top + 4, -12, low); heading(g2, "Attributes", 6, 6); for i, s in ipairs({ "Strength", "Agility", "Stamina", "Intellect", "Spirit" }) do local t = word(g2, s, 12); t:SetPoint("TOPLEFT", 12, -30 - (i - 1) * 21); local v = word(g2, tostring(({ 42, 38, 96, 171, 140 })[i]), 12, "ffffff"); v:SetPoint("TOPRIGHT", -12, -30 - (i - 1) * 21) end heading(g2, "Defences", 6, 142); local t, a = word(g2, "Armour", 12), word(g2, "812", 12, "ffffff"); t:SetPoint("TOPLEFT", 12, -166); a:SetPoint("TOPRIGHT", -12, -166); main = g2 else main = f end
  elseif L == "goods" then
    local grid = me == "bags" or me == "bank" or me == "guildbank"; local f = has.f and field(10, top + 4, -10 - (has.r and 14 or 0), low) or o; main = f
    if grid then local s = 36; local cols, rs = math.floor((wide - 30) / (s + 5)), math.floor((high - top - low - 12) / (s + 5)); for i = 1, cols * rs do local q = slot(f, (i * 7) % 10 + 1, s); q:SetPoint("TOPLEFT", 6 + (i - 1) % cols * (s + 5), -6 - math.floor((i - 1) / cols) * (s + 5)); if i > cols * rs * 0.7 then q.i:Hide(); q.col = nil end end
    elseif has.i then local cols = wide > 300 and 2 or 1; local step = 48; local rs = math.max(1, math.floor((high - top - low - 10) / step)); for i = 1, math.min(10, cols * rs) do local c, r = (i - 1) % cols, math.floor((i - 1) / cols); local cw = (wide - 30) / cols; local q = slot(f, i, 37); q:SetPoint("TOPLEFT", 8 + c * cw, -8 - r * step); local t = word(f, NAMES[i], 11, QUAL[i]); t:SetPoint("TOPLEFT", 50 + c * cw, -12 - r * step); t:SetWidth(cw - 52); t:SetJustifyH("LEFT"); local p = word(f, i * 3 .. "|cfff0c060g|r " .. i * 7 .. "|cffc7c7cfs|r", 11); p:SetPoint("TOPLEFT", 50 + c * cw, -28 - r * step) end end
  elseif L == "icons" then
    local f = field(10, top + 4, -10 - (has.r and 14 or 0), low); main = f; if has.h then heading(f, "Spells", 8, 6) end
    local y0 = has.h and 34 or 12; local s = 34; local cols, rs = math.floor((wide - 50) / 52), math.floor((high - top - low - y0) / 50); for i = 1, cols * rs do local t = f:CreateTexture(nil, "ARTWORK"); t:SetSize(s, s); t:SetPoint("TOPLEFT", 12 + (i - 1) % cols * 52, -y0 - math.floor((i - 1) / cols) * 50); t:SetTexture(135800 + i * 3); t:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
  elseif L == "text" or L == "form" then
    local f = has.f and field(12, top + 4, -12 - (has.r and 14 or 0), low) or o; main = f
    if has.h then heading(f, me == "help" and "How can we help?" or me == "choice" and "Which way?" or me == "editmode" and "Layout" or "A Letter for Thalen", 8, 8) end
    local y = (f == o and top + 6 or 8) + (has.h and 28 or 0); local ww = wide - 60
    for i, x in ipairs(L == "form" and { "Name", "Amount", "Choose one" } or { "The road north has been quiet since the thaw,", "too quiet for my liking. Take this letter to", "Thalen at the mill, and do not stop to talk", "to anyone on the way.", "", "Bring me his answer before nightfall." }) do local t = word(f, x, 12); t:SetPoint("TOPLEFT", 12, -y - (i - 1) * 20); t:SetWidth(ww); t:SetJustifyH("LEFT") end
    if has.i then for i = 1, 2 do slot(f, i + 1, 34):SetPoint("BOTTOMLEFT", 12 + (i - 1) * 42, 12) end end
  elseif L == "map" then
    local f = CreateFrame("Frame", nil, o); f:EnableMouse(false); f:SetPoint("TOPLEFT", 6, -26); f:SetPoint("BOTTOMRIGHT", has.f and has.r and -wide * 0.34 or -6, 6); local t = f:CreateTexture(nil, "ARTWORK"); t:SetAllPoints(); t:SetTexture(U.M .. "ground"); t:SetVertexColor(0.8, 0.75, 0.6)
    if has.f and has.r then main = field(wide * 0.67, top + 2, -24, low); rows(main, 8, 7, 24) elseif has.f then for i = 1, 14 do local c = field(16 + (i - 1) % 7 * ((wide - 32) / 7), 60 + math.floor((i - 1) / 7) * 90, 0, 0); c:ClearAllPoints(); c:SetPoint("TOPLEFT", 16 + (i - 1) % 7 * ((wide - 32) / 7), -60 - math.floor((i - 1) / 7) * 90); c:SetSize((wide - 32) / 7 - 4, 84) end end
  else          -- a list, with a page beside it when there is room
    local two = wide > 520; local cut = two and wide * 0.36 or wide
    local f = field(10, top + 4, cut - wide - (two and 0 or 10 + (has.r and 14 or 0)), low); main = f
    local step = has.i and not two and 40 or 26; local y0 = 8; if has.h and not two then heading(f, w[2], 6, 4); y0 = 32 end
    rows(f, y0, math.max(1, math.floor((high - top - low - y0 - 14) / step)), step, has.i and not two)
    if two then local p = field(cut + 8, top + 4, -10 - (has.r and 14 or 0), low); main = p; local y = 10; if has.h then heading(p, "Details", 8, 6); y = 36 end if has.i then slot(p, 2, 40):SetPoint("TOPLEFT", 12, -y); local t = word(p, NAMES[2], 14, QUAL[2]); t:SetPoint("TOPLEFT", 60, -y - 12); y = y + 54 end rows(p, y, math.max(1, math.floor((high - top - low - y - 14) / 26)), 26, false, 14) end
  end
  if #o.field > 0 then A:Part(o, "field", "Fields and lists", o.field[1], { bare = true }) end
  if #o.slot > 0 then local s = o.slot[1]; A:Part(o, "slot", "Item places", s, { bare = true }) end
  if #o.heads > 0 then A:Part(o, "heading", "Headings", o.heads[1], { bare = true }) end
  if has.r and main then
    local h = holder(o); h:SetPoint("TOPLEFT", main, "TOPRIGHT", 3, -2); h:SetPoint("BOTTOMLEFT", main, "BOTTOMRIGHT", 3, 2); h:SetWidth(10); h.t = h:CreateTexture(nil, "BACKGROUND"); h.t:SetPoint("TOP"); h.t:SetPoint("BOTTOM"); h.b = h:CreateTexture(nil, "ARTWORK"); h.b:SetPoint("TOP", 0, -8); h.b:SetHeight(high * 0.2); U.Shape(h.b, "r"); o.scroll = h; A:Part(o, "scroll", "Scroll bar", h, { bare = true })
  end
  return o
end
function D.Draw(o, kind)
  local me, p = o.id, o.id
  S.Coat(o.ground, me, o.d[1] == "tip")
  if o.strip then o.strip:SetHeight(S.Get(me, "head", "h") or 22) end
  S.Letters(o.fonts, o.title, me, "title", "accent"); o.title:SetShown(o.d[1] ~= "tip")
  if o.close then S.Wear(o.close.q, S.Face(p, "close")); U.Wear(o.close.x, S.Get(me, "close", "lc") or "button", 1, "tint") end
  for _, b in ipairs(o.tabs) do S.Wear(b.q, S.Face(p, "tab", b.on)); S.Letters(o.fonts, b.t, me, "tab") end
  if o.pages then
    local g, h = o.pages, o.pageHold; g:Refresh(); local menu = A.G.MENU[g.style]; g:Open(menu); h:ClearAllPoints()
    if menu then h:SetPoint("TOPRIGHT", g.button); h:SetPoint("BOTTOMLEFT", g.menu) elseif g.style == "rail" then h:SetAllPoints(g.rail) elseif g.style == "tuck" then h:SetPoint("TOPLEFT", g.clip); h:SetPoint("BOTTOMLEFT", g.clip); h:SetWidth(g.full) else h:SetPoint("TOPLEFT", g.tabs[1]); h:SetPoint("BOTTOMRIGHT", g.tabs[6]) end
  end
  for _, b in ipairs(o.btn) do S.Wear(b.q, S.Face(p, "button")); S.Letters(o.fonts, b.t, me, "button") end
  for _, f in ipairs(o.field) do S.Wear(f.q, S.Face(p, "field", nil, "inset")) end
  for _, s in ipairs(o.slot) do local F = S.Face(p, "slot", nil, "slot"); local w = s:GetWidth() or 36; U.OwnRound(s, F.r and (F.r == 0 and 0 or A.Clamp(math.floor(F.r / (w / 2) * 8 + 0.5), 1, 8)) or nil); if s.col and s.col ~= "ffffff" and S.Get(me, "slot", "mode") ~= "own" then S.Wear(s.q, F, s.col, 1) else S.Wear(s.q, F) end end
  for _, h in ipairs(o.heads) do S.Letters(o.fonts, h.t, me, "heading", "accent"); if not o.fonts[h.t] then h.t:SetTextColor(U.Hex(U.c.accent)) end U.Wear(h.l, S.Get(me, "heading", "hl") or "accent", 0.8, "flat") end
  if o.scroll then local w, no = S.Get(me, "scroll", "w") or 5, S.Get(me, "scroll", "hide"); o.scroll.t:SetWidth(math.max(1, w - 2)); U.Wear(o.scroll.t, "line", no and 0 or 0.8, "flat"); o.scroll.b:SetWidth(w); U.Wear(o.scroll.b, S.Get(me, "scroll", "col") or "accent", no and 0 or 0.9, "tint") end
  o:SetAlpha(A.db.w[me] ~= false and 1 or 0.7)
end
function D.Size(kind, o) local d = W[id(kind)]; local w, h = o and o.W or d[2], o and o.H or d[3]; if id(kind) == "character" then return w + 220, h end return w, h + (d[6]:find("t") and 56 or 0) end

-- ---------------------------------------------------------------- the settings of a part
local one = true          -- (only this window, or all of them)
D.Scope = { get = function() return one end, set = function(v) one = v end }
local E = A.E
local LINES = { { "own", "As it came" }, { 0, "None" }, { 1, "Thin" }, { 2, "Medium" }, { 3, "Thick" } }
local function pct(v) return ("%d%%"):format(v * 100 + 0.5) end
local cur          -- (the window the lines at the side are about now)
local function to() return one and cur or "w:*" end
local function v(part, key, def) return { function() local x; if one then x = S.Get(id(cur), part, key) else x = E.Get("w:*", part, key) end if x == nil then return def end return x end, function(x)
    if x == def then x = nil end          -- (as it came: nothing kept, or, when all the others have something, "-")
    if x == nil and one and E.Get("w:*", part, key) ~= nil then x = "-" end
    if not one then for k in pairs(D.byId) do if E.Get("w:" .. k, part, key) ~= nil then E.Put("w:" .. k, part, key, nil) end end end          -- (all windows: also the ones that had their own)
    if x ~= nil or E.Get(to(), part, key) ~= nil then E.Put(to(), part, key, x) end
  end } end
D.V = v
local function ink(part, key, label, show) return { "ink", v(part, key), label, show = show } end
local function round(part) return { "slider", v(part, "rnd", -1), "Roundness", -1, 12, 1, function(x) return x < 0 and "As all" or x == 0 and "Square" or tostring(x) end } end
local function strength(part, label) return { "slider", v(part, "o", 1), label or "Strength", 0, 1, 0.05, pct } end
local function line(part) return { "choice", v(part, "ew", "own"), "Line round it", LINES }, ink(part, "ec", "Colour of the line") end
local function letters(part, label) return { { "head", "Letters" }, { "tiles", v(part, "face", "own"), "font", U.FONTS }, { "slider", v(part, "s", 1), "Size of the letters", 0.6, 1.8, 0.05, pct }, ink(part, "lc", "Colour"), { "choice", v(part, "line", "own"), "Dark edge", { { "own", "As it came" }, { "none", "None" }, { "thin", "Thin" }, { "thick", "Thick" } } }, { "toggle", v(part, "shade", false), "Shadow" }, part == "title" and { "choice", v(part, "side", "own"), "Lines up", { { "own", "As it came" }, { "LEFT", "Left" }, { "CENTER", "Middle" }, { "RIGHT", "Right" } } } or nil } end
local LIGHT = function(part) return { "toggle", v(part, "light", true), "Light up under the mouse" } end
local function join(...) local o = {}; for i = 1, select("#", ...) do for _, r in ipairs((select(i, ...))) do o[#o + 1] = r end end return o end
local function build(part)
  if part == "back" then return { ink(part, "col", "Colour"), { "slider", { function() return S.Get(one and id(cur) or "*", "back", "o") or A.db.back end, v(part, "o")[2] }, "Strength", 0, 1, 0.05, pct }, round(part), { "head", "Texture" }, { "tiles", v(part, "tex", "own"), "tex", U.TEXTURES } }
  elseif part == "head" then return { { "toggle", { function() return not v(part, "hide", false)[1]() end, function(x) v(part, "hide", false)[2](not x) end }, "Show it" }, ink(part, "col", "Colour"), strength(part), { "slider", v(part, "h", 22), "Height", 10, 40, 1 } }
  elseif part == "title" then local l = letters(part); table.remove(l, 1); return l
  elseif part == "edge" then return { { "choice", v(part, "ew", "own"), "Line round it", LINES }, ink(part, "ec", "Colour of the line"), { "slider", v(part, "glow", 0), "Glow round it", 0, 1, 0.05, function(x) return x == 0 and "None" or pct(x) end } }
  elseif part == "close" then local a, b = line(part); return { ink(part, "col", "Colour"), ink(part, "lc", "The cross"), strength(part), round(part), a, b, LIGHT(part) }
  elseif part == "tab" then local a, b = line(part); return join(id(cur) == "character" and A.G.EDIT or {}, { ink(part, "con", "The chosen one"), ink(part, "col", "The others"), strength(part), round(part), a, b, LIGHT(part) }, letters(part))
  elseif part == "button" then local a, b = line(part); return join({ ink(part, "col", "Colour"), strength(part), round(part), a, b, LIGHT(part) }, letters(part))
  elseif part == "field" then local a, b = line(part); return { ink(part, "col", "Colour"), strength(part), round(part), a, b }
  elseif part == "slot" then return { { "choice", v(part, "mode", "quality"), "Colour of the edge", { { "quality", "By quality" }, { "own", "One colour" } } }, ink(part, "ec", "That colour", function() return S.Get(one and id(cur) or "*", "slot", "mode") == "own" end), { "choice", v(part, "ew", "own"), "Edge", LINES }, round(part) }
  elseif part == "heading" then local l = letters(part); table.remove(l, 1); table.insert(l, ink(part, "hl", "The line under it")); return l
  elseif part == "scroll" then return { { "toggle", { function() return not v(part, "hide", false)[1]() end, function(x) v(part, "hide", false)[2](not x) end }, "Show it" }, ink(part, "col", "Colour"), { "slider", v(part, "w", 5), "Width", 2, 12, 1 } } end
  return {}
end
local PART = { back = 1, head = 1, title = 1, edge = 1, close = 1, tab = 1, button = 1, field = 1, slot = 1, heading = 1, scroll = 1 }
local function wipePart(part) E.Mark(); if part == "tab" and id(cur) == "character" then A.G.Wipe() end if E.Get(to(), part, nil) == nil then local e = A.db.ed[to()]; if e then e[part] = nil end end if not one then for k in pairs(D.byId) do local e = A.db.ed["w:" .. k]; if e then e[part] = nil end end end A:Changed("ed"); if E.P then E.P:Read() end end
D.WipePart = wipePart
function D.Rows(kind)          -- the whole window
  local me = id(kind); local w = byId[me]
  return { { "toggle", "w." .. me, "Paint this window", hint = w.careful and "It holds buttons the game protects. If something in it ever stops working, switch it off here." or nil }, { "slider", v("whole", "o", 1), "See-through", 0.2, 1, 0.05, pct }, { "choice", "skin", "Look of all windows", { { "quiet", "Quiet" }, { "glass", "Glass" }, { "gold", "Old gold" } } },
    { "text", function() return A.db.w[me] == false and "Not painted now: the drawing is faded, the real one has the game's own look." or D.CanOpen(kind) and "Click a part in the drawing, or its name under it. Open the real one to see it change while you work." or "Click a part in the drawing, or its name under it. This one you open yourself, in its own place: it changes along while it is open." end } }
end
function D.PartRows(kind, part) if not PART[part] then return {} end local r = build(part); r[#r + 1] = { "button", function() wipePart(part) end, "This part as it came" }; return r end
function D.Wipe(kind) if id(kind) == "character" or not one then A.G.Wipe() end if one then A.db.ed[kind] = nil else for k in pairs(A.db.ed) do if k:find("^w:") then A.db.ed[k] = nil end end end end
function D.Choose(kind) cur = kind end

-- ---------------------------------------------------------------- the real window, where an addon may open it
local function call(n, ...) local f = rawget(_G, n); if type(f) == "function" then f(...) return true end end
local function panel(n) local f = rawget(_G, n); if type(f) == "table" and f.Show then if f:IsShown() then if type(rawget(_G, "HideUIPanel")) == "function" then HideUIPanel(f) else f:Hide() end elseif type(rawget(_G, "ShowUIPanel")) == "function" then ShowUIPanel(f) else f:Show() end return true end end
local OPEN = {
  character = { "ToggleCharacter", "PaperDollFrame" }, map = { "ToggleWorldMap" }, social = { "ToggleFriendsFrame", 1 }, bags = { "ToggleAllBags" }, help = { "ToggleHelpFrame" }, calendar = { "ToggleCalendar" }, achieve = { "ToggleAchievementFrame" }, collections = { "ToggleCollectionsJournal" }, clock = { "ToggleTimeManager" }, channels = { "ToggleChannelFrame" }, macros = { "ShowMacroFrame" }, zonemap = { "ToggleBattlefieldMap" }, raid = { "ToggleRaidFrame" }, lootlog = { "ToggleLootHistoryFrame" },
}
local PANEL = { addons = "AddonList", dress = "DressUpFrame", chatset = "ChatConfigFrame" }
function D.CanOpen(kind) local me = id(kind); local o = OPEN[me]; return o and type(rawget(_G, o[1])) == "function" or PANEL[me] and type(rawget(_G, PANEL[me])) == "table" or me == "tips" or me == "menu" and rawget(_G, "GameMenuFrame") ~= nil or false end
function D.Open(kind)
  if InCombatLockdown() then A:Print("not during a fight.") return end
  local me = id(kind); if not D.CanOpen(kind) then return end
  if me == "menu" then return A.M.GameMenu() end
  if me == "tips" then GameTooltip:SetOwner(UIParent, "ANCHOR_CURSOR"); GameTooltip:SetText("Cinderwake Blade", U.Hex("a94bf2")); GameTooltip:AddLine("Two-Hand Sword", 1, 1, 1); GameTooltip:AddLine("61 - 92 Damage", 1, 1, 1); GameTooltip:Show() return end
  if OPEN[me] then call(unpack(OPEN[me])) else panel(PANEL[me]) end
end
-- the list at the left: the slim row, then every window in its group. A dot says whether it is painted, a click on the dot switches it
function D.List()
  local o = { { "Slim row", { { "menu", "Menu buttons" }, { "bags", "Bags" } } } }
  for _, g in ipairs(B.GROUPS) do local l = {}; for _, w in ipairs(B.WINDOWS) do if w[4] == g then l[#l + 1] = { "w:" .. w[1], w[2], function() return A.db.w[w[1]] ~= false end, function() A:Set("w." .. w[1], A.db.w[w[1]] == false) end } end end if #l > 0 then o[#o + 1] = { g, l } end end
  return o
end
-- ---------------------------------------------------------------- one editor for the slim row and all windows
local R = A.R.EDITOR
local kinds = { R.kinds[1], R.kinds[2] }; for _, w in ipairs(B.WINDOWS) do kinds[#kinds + 1] = { "w:" .. w[1], w[2] } end
local function win(k) return id(k) ~= nil end
D.EDITOR = { kinds = kinds, sample = { kinds[1], kinds[2] }, list = D.List, chips = win, first = "w:character", scoped = function(k) return win(k) and D.Scope or nil end, only = function() return true end, choose = D.Choose,
  open = function(k) return win(k) and D.CanOpen(k) and function() D.Open(k) end or nil end, also = function() return A.G.Now() end, wipe = function(k) if win(k) then D.Wipe(k) return true end end,
  parts = function() return {} end, part = function(k, p) if win(k) then return D.PartRows(k, p) end return R.part(k, p) end, rows = function(k) if win(k) then return D.Rows(k) end return R.rows(k) end,
  grip = function(k, p) if not win(k) then return R.grip(k, p) end end, make = function(h, k) if win(k) then return D.Make(h, k) end return R.make(h, k) end, draw = function(o, k) if win(k) then return D.Draw(o, k) end return R.draw(o, k) end,
  size = function(k, o) if win(k) then return D.Size(k, o) end return R.size(k) end }
