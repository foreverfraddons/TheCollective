-- Blah Blah: the box, tabs, side bar, find and copy, where-you-left-off, settings.
local _, A = ...
local U, L, S = A.UI, A.L, A.S
local P = A.Plain
local box, copyWin, job, unread, hooked, hush, away = nil, nil, nil, {}, false, nil, nil
local function tab(name, ...) local t = { name = name, k = {} }; for _, k in ipairs({ ... }) do t.k[k] = true end return t end
local defaults = { style = "panel", follow = true, w = 460, h = 240, back = 0.85, font = 13, gap = 2, tabsUp = true, side = "right", sideStyle = "under", sideSize = 18, gameFriends = false, bar = { friends = true, guild = true, whisper = true, mail = true, gear = true, bags = true, gold = true, tools = true }, stamp = "24", short = "short", links = true, fold = true, fade = true, delay = 25, faint = 0.25, alert = true, words = "", alertSound = true, keep = 200, keepWhispers = false, mark = true, log = false, tab = 1,
  tabs = { tab("All", "say", "party", "guild", "whisper", "channel", "loot", "system"), tab("Group", "party", "say"), tab("Guild", "guild"), tab("Whispers", "whisper"), tab("Loot", "loot") } }
local function look(id, name, about, v) return { id = id, name = name, about = about, values = v } end
local looks = { look("panel", "Panel", "Tabs on top, lines in the middle, a slim bar with buttons at the side.", { style = "panel", back = 0.85, side = "right", tabsUp = true, gap = 2 }), look("air", "Open air", "No panel. Each line stands on its own, older ones fade.", { style = "air", back = 0, side = "off", tabsUp = true, gap = 4 }), look("list", "Channel list", "Channels at the left with what you haven't read.", { style = "list", back = 0.9, side = "off", tabsUp = true, gap = 5 }) }
local function check(db)
  local o = {}
  for _, t in ipairs(db.tabs) do if type(t) == "table" and type(t.name) == "string" and #o < 8 then local k = {}; for _, g in ipairs(L.GROUPS) do if type(t.k) == "table" and t.k[g[1]] == true then k[g[1]] = true end end o[#o + 1] = { name = t.name:sub(1, 16), k = k } end end
  if #o == 0 then o = A.Copy(defaults.tabs) end db.tabs = o
  if not db.tabs[db.tab] then db.tab = 1 end
end
local function stamp(e) local s = A.db.stamp; if s == "off" then return "" end return "|cff7d766c" .. date(s == "24" and "%H:%M" or "%I:%M", e.t) .. "|r  " end
local function put(e)
  local r, g, b = e.r, e.g, e.b
  if e.hit then r, g, b = U.Hex(U.c.gold) end
  local st = A.hub.stage          -- (while you stream, whispers are bars here as well, old ones too)
  if e.k == "whisper" and st and st("whispers") then box.lines:AddMessage(stamp(e) .. "|cff5a5550" .. ("="):rep(14) .. "|r") return end
  if e.hidden then box.lines:AddMessage(e.text, r, g, b) else box.lines:AddMessage(stamp(e) .. e.text, r, g, b) end
end
local function wants(t, e) return t ~= nil and t.k[e.k] == true end
local search = ""
local function refill()
  if not box then return end
  box.lines:Clear()
  local t, l, n = A.db.tabs[A.db.tab], {}, 0
  for i = #L.all, 1, -1 do local e = L.all[i]; if e.mark or wants(t, e) and not (e.fold and A.Only(t)) and not (A.db.fold and e.k == "loot" and not e.fold and not A.Only(t) and not e.show) and (search == "" or not e.hidden and e.text and L.Clean(e.text):lower():find(search:lower(), 1, true)) then n = n + 1; l[n] = e; if n >= 400 then break end end end
  for i = n, 1, -1 do put(l[i]) end
end
-- a tab made only for loot shows every line of it
function A.Only(t) for k in pairs(t.k) do if k ~= "loot" then return false end end return t.k.loot == true end
local inset = { l = 0, r = 0, t = 0, b = 0, high = 240 }          -- (the room the bar with buttons takes, on its side)
local function tabsDraw()
  local d = A.db
  local list = d.style == "list"
  local x = 0
  -- in a narrow box all tabs give a little, so none runs over the bar
  local room, need = (box.wide or 1000) - inset.l - inset.r - 12, 0
  local function wide(t, i) if not box.gauge then box.gauge = U.Text(box, 12); box.gauge:Hide() end box.gauge:SetText(t.name); return (box.gauge:GetStringWidth() or 30) + 16 + (unread[i] and 18 or 0) end
  if not list then for i, t in ipairs(d.tabs) do need = need + wide(t, i) + 2 end end
  local fit = need > room and math.max(0.2, (room - 2 * #d.tabs) / (need - 2 * #d.tabs)) or 1
  for i = 1, math.max(#box.tabs, #d.tabs) do
    local t, b = d.tabs[i], box.tabs[i]
    if t then
      if not b then b = CreateFrame("Button", nil, box); b.t = U.Text(b, 12); b.t:SetWordWrap(false); b.t:SetJustifyH("LEFT"); b.u = U.Flat(b, "accent", 1); b.bg = U.Flat(b, "chosen", 1); b.bg:SetAllPoints(); b.n = U.Text(b, 11, "gold", true); b:RegisterForClicks("AnyUp"); b:SetScript("OnClick", function(_, m) if m == "RightButton" then A:ToggleWindow("Tabs") else A.db.tab = i; unread[i] = nil; refill(); tabsDraw() end end); b:SetScript("OnEnter", function() U.Wear(b.t, "text"); A.Wake() end); b:SetScript("OnLeave", function() tabsDraw() end); box.tabs[i] = b end
      local on = d.tab == i
      b.t:SetText(t.name); U.Wear(b.t, on and "accent" or "soft"); b.n:SetText(unread[i] and unread[i] > 0 and (unread[i] > 99 and "99+" or unread[i]) or ""); b.bg:SetAlpha(list and on and 1 or 0)
      b:ClearAllPoints(); b.t:ClearAllPoints(); b.n:ClearAllPoints(); b.u:ClearAllPoints()
      if list then local step = math.min(28, math.max(14, (inset.high - inset.t - inset.b - 12) / #d.tabs)); b:SetSize(102, step - 2); b.t:SetWidth(0); b:SetPoint("TOPLEFT", 4 + inset.l, -6 - inset.t - (i - 1) * step); b.t:SetPoint("LEFT", 9, 0); b.n:SetPoint("RIGHT", -7, 0); b.u:SetPoint("LEFT"); b.u:SetSize(2, step - 2)
      else local w = wide(t, i); if fit < 1 then w = math.floor(w * fit); b.t:SetWidth(math.max(6, w - 8 - (unread[i] and 18 or 0))) else b.t:SetWidth(0) end b:SetSize(w, 24); if d.tabsUp then b:SetPoint("TOPLEFT", 6 + inset.l + x, -2 - inset.t) else b:SetPoint("BOTTOMLEFT", 6 + inset.l + x, 2 + inset.b) end x = x + w + 2; b.t:SetPoint("LEFT", fit < 1 and 5 or 8, 0); b.n:SetPoint("LEFT", b.t, "RIGHT", 5, 0); b.u:SetPoint("BOTTOMLEFT", 4, 1); b.u:SetPoint("BOTTOMRIGHT", -4, 1); b.u:SetHeight(1) end
      b.u:SetShown(on); b:Show()
    elseif b then b:Hide() end
  end
end
local fadeAt = 0
function A.Wake() fadeAt = GetTime() + A.db.delay; if box and box.faded then box.faded = nil; box:SetAlpha(1) end if A.db.fade and not job then job = A:Every(0.5, A.Tick) end end
function A.Tick()
  local f = L.TakeFold(); if f then local e = { t = f.t, k = "loot", text = L.FoldText(f), r = 1, g = 1, b = 1, fold = true }; L.all[#L.all + 1] = e; if wants(A.db.tabs[A.db.tab], e) and not A.Only(A.db.tabs[A.db.tab]) and search == "" then put(e) end end
  if box:IsMouseOver(20, -20, -20, 20) then fadeAt = GetTime() + A.db.delay end
  if A.db.fade and GetTime() > fadeAt and not box.faded then box.faded = true; box:SetAlpha(A.db.faint) end
  if (not A.db.fade or box.faded) and not L.Folding() then job = A:Stop(job) end
end
A:Listen("LINE", function(e)
  if not A:Live() or not box then return end
  local d = A.db
  if e.k == "loot" and d.fold and L.Fold(e) then for i, t in ipairs(d.tabs) do if A.Only(t) then if i == d.tab then put(e) else unread[i] = (unread[i] or 0) + 1 end end end job = job or A:Every(0.5, A.Tick) return end
  for i, t in ipairs(d.tabs) do if wants(t, e) then if i == d.tab then if search == "" then put(e) end elseif i ~= 1 then unread[i] = (unread[i] or 0) + 1 end end end
  if e.hit and d.alertSound then PlaySound(SOUNDKIT and SOUNDKIT.TELL_MESSAGE or 3081, "SFX") end
  if box.lines.GetScrollOffset and box.lines:GetScrollOffset() > 0 then box.down:Show() end
  if away and not e.hidden then away.n = away.n + 1 end
  A.Wake(); tabsDraw()
end)

-- ---------------------------------------------------------------- the extra one: a mark where you left off
local function left(why) if not A.db.mark or away or not A:Live() then return end away = { n = 0, why = why }; local e = { t = time(), mark = true, k = "system", text = "|cffe0a87f" .. ("-"):rep(8) .. " you left here (" .. why .. ") " .. ("-"):rep(8) .. "|r", r = 1, g = 1, b = 1 }; away.e = e; L.all[#L.all + 1] = e; if box then put(e) end end
local function back() local a = away; away = nil; if a and box then if a.n > 0 then box.back.text:SetText(a.n .. (a.n == 1 and " line" or " lines") .. " since you left"); box.back:Show(); A.Wake(); C_Timer.After(25, function() if box then box.back:Hide() end end) else for i = #L.all, 1, -1 do if L.all[i] == a.e then table.remove(L.all, i) break end end refill() end end end
A.Left, A.Back = left, back
function A.JumpBack() for i = #L.all, 1, -1 do if L.all[i].mark then local n = 0; local t = A.db.tabs[A.db.tab]; for j = i + 1, #L.all do if wants(t, L.all[j]) then n = n + 1 end end box.lines:SetScrollOffset(math.max(0, n - 3)); break end end box.back:Hide() end
A:On("PLAYER_FLAGS_CHANGED", function(u) if P(u) ~= "player" then return end if P(UnitIsAFK("player")) then left("away") else back() end end)

-- ---------------------------------------------------------------- find and copy
local function copyOpen(text, title)
  if not copyWin then
    local f = U.Panel(UIParent, "bg", "accent"); copyWin = f; f:SetSize(620, 420); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing); _G.BlahBlahCopy = f; table.insert(UISpecialFrames, "BlahBlahCopy")
    f.t = U.Text(f, 15, "accent", true); f.t:SetPoint("TOPLEFT", 14, -12); local x = U.Button(f, "", 24, function() f:Hide() end, 22); x:SetPoint("TOPRIGHT", -8, -8); U.Pic(x, "cross", 10, "button"):SetPoint("CENTER")
    f.q = U.Edit(f, 300, "Search in everything kept, then Enter", function(v) A.Copy_(v) end); f.q:SetPoint("TOPLEFT", 14, -38)
    f.s = U.Scroll(f); f.s:SetPoint("TOPLEFT", 14, -74); f.s:SetPoint("BOTTOMRIGHT", -10, 34); f.e = CreateFrame("EditBox", nil, f.s.child); f.e:SetMultiLine(true); f.e:SetAutoFocus(false); f.e:SetFont(STANDARD_TEXT_FONT, 12, ""); f.e:SetPoint("TOPLEFT"); f.e:SetPoint("RIGHT"); f.e:SetScript("OnEscapePressed", function() f:Hide() end); f.e:SetMaxLetters(0)
    f.h = U.Text(f, 11, "soft"); f.h:SetPoint("BOTTOMLEFT", 14, 11); f.h:SetText("Everything is selected: press Ctrl+C. Hidden lines from dungeons and raids can't be copied.")
  end
  copyWin.t:SetText(title); copyWin:Show(); copyWin.e:SetText(text); local n = select(2, text:gsub("\n", "\n")) + 1; copyWin.e:SetHeight(n * 15 + 20); copyWin.s.child:SetHeight(n * 15 + 24); copyWin.s.Draw(); copyWin.e:SetFocus(); copyWin.e:HighlightText()
end
function A.Copy_(q) q = strtrim(q or ""):lower(); local o = {}; local t = A.db.tabs[A.db.tab]; for i = #L.all, 1, -1 do local e = L.all[i]; if not e.hidden and not e.mark and not e.fold and (q ~= "" or wants(t, e)) then local c = L.Clean(e.text); if q == "" or c:lower():find(q, 1, true) then table.insert(o, 1, date("%d %b %H:%M", e.t) .. "  " .. c); if #o >= 500 then break end end end end
  copyOpen(#o > 0 and table.concat(o, "\n") or "Nothing found.", q ~= "" and "Find and copy" or "Copy: " .. t.name) end
local function link(_, l, text, btn)
  local what = l:match("^addon:BlahBlah:(.+)$")
  if what == "loot" then local seen = 0; for i = #L.all, 1, -1 do local e = L.all[i]; if e.k == "loot" and not e.fold then e.show = true; seen = seen + 1; if seen > 40 then break end end end refill()
  elseif what then copyOpen(what, "Copy the link")
  elseif btn ~= "RightButton" and not IsShiftKeyDown() and not IsControlKeyDown() and not IsAltKeyDown() and (l:find("^player:") or l:find("^BNplayer:")) then
    local n = l:match("^player:([^:]+)"); local id = l:match("^BNplayer:[^:]*:(%d+)")
    local psst = rawget(_G, "PsstMessenger")
    if n and type(psst) == "table" and type(psst.ShowMessenger) == "function" and pcall(psst.ShowMessenger, psst, n) then return end
    U.Whisper(n or (text or ""):match("%[(.-)%]") or "?", id and tonumber(id))
  elseif SetItemRef then SetItemRef(l, text, btn, rawget(_G, "ChatFrame1")) end
end
A.Link_ = link

function A.FindToggle() box.find:SetShown(not box.find:IsShown()); if box.find:IsShown() then box.find.box:SetFocus() else box.find.box:SetText("") end end

-- ---------------------------------------------------------------- the box
local function build()
  box = CreateFrame("Frame", "BlahBlahBox", UIParent); box:SetFrameStrata("LOW"); box:EnableMouse(true); box.tabs = {}
  box.bg = U.Round(box, "bg", 0.85); box.bg:SetAllPoints(); box.edge = U.Round(box, "line", 1, "BORDER", "edge"); box.edge:SetAllPoints(); box.sideLine = U.Flat(box, "line", 1, "BORDER")
  local m = CreateFrame("ScrollingMessageFrame", nil, box); box.lines = m
  m:SetMaxLines(500); m:SetJustifyH("LEFT"); m:SetHyperlinksEnabled(true); m:SetIndentedWordWrap(true); m:EnableMouseWheel(true)
  m:SetScript("OnHyperlinkClick", link)
  m:SetScript("OnMouseWheel", function(_, d) A.Wake(); if IsShiftKeyDown() then if d > 0 then m:ScrollToTop() else m:ScrollToBottom() end elseif d > 0 then for _ = 1, 3 do m:ScrollUp() end else for _ = 1, 3 do m:ScrollDown() end end box.down:SetShown(m:GetScrollOffset() > 0) end)
  box.down = U.Button(box, "", 26, function() m:ScrollToBottom(); box.down:Hide() end, 22); U.Pic(box.down, "down", 11, "button"):SetPoint("CENTER"); box.down:SetPoint("BOTTOMRIGHT", m, -2, 2); box.down:SetFrameLevel(m:GetFrameLevel() + 5); box.down:Hide()
  box.back = U.Button(box, "", 190, A.JumpBack, 24); box.back:SetPoint("TOP", m, 0, -2); box.back:SetFrameLevel(m:GetFrameLevel() + 6); box.back:Hide()
  box.find = U.Edit(box, 170, "Search this tab"); box.find:SetPoint("TOPRIGHT", m, 0, 0); box.find:SetFrameLevel(m:GetFrameLevel() + 7); box.find.typed = function(v) search = strtrim(v or ""); refill() end; box.find.box:SetScript("OnEscapePressed", function() box.find.box:SetText(""); box.find.box:ClearFocus(); box.find:Hide() end); box.find:Hide()
  box.side = S.New(box); S.Main(box.side)
  box:SetScript("OnEnter", A.Wake)
  box:SetSize(460, 240)
  A:Piece("box", box, "Blah Blah", -690, -380, { size = "w", placed = function() if A.Typing then A.Typing() end end, free = { "w", "h" }, keep = { "follow" }, resize = function(w, h) box:SetSize(w, h) end, panel = function() return A.PANEL end,
    undock = function() local x, y = A.Spot(box); local w, h = box:GetSize(); local d = A.db; d.w, d.h = A.Clamp(A.Round(w), 260, 1000), A.Clamp(A.Round(h), 100, 800); if x then d.pos.box = { A.Round(x), A.Round(y) } end box:ClearAllPoints(); box:SetSize(d.w, d.h); d.follow = false; A:Place("box"); A:Changed("follow") end, back = function() A:Set("follow", true); if A:Live() and A.Dress then A.Dress() end end, docked = function() local cf = rawget(_G, "ChatFrame1"); return A.db.follow and cf ~= nil and cf:GetRect() ~= nil end })
end
-- the typing box comes along when our box stands somewhere else than the game's chat, and goes home when it doesn't
local homes = {}
function A.Typing()
  local mine = A:Live() and box and not A.db.follow and hush ~= "log"
  for i = 1, 20 do
    local e = rawget(_G, "ChatFrame" .. i .. "EditBox"); local f = rawget(_G, "ChatFrame" .. i)
    if type(e) == "table" and e.GetNumPoints then
      if mine and (i == 1 or type(f) == "table" and f.isDocked) then
        if not homes[e] then local p = {}; for n = 1, e:GetNumPoints() do p[n] = { e:GetPoint(n) } end homes[e] = p end
        local low = (P(box:GetBottom()) or 100) < 36; e:ClearAllPoints()
        if low then e:SetPoint("BOTTOMLEFT", box, "TOPLEFT", 0, 0); e:SetPoint("BOTTOMRIGHT", box, "TOPRIGHT", 0, 0) else e:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, 0); e:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, 0) end
      elseif homes[e] then e:ClearAllPoints(); for _, p in ipairs(homes[e]) do e:SetPoint(unpack(p)) end homes[e] = nil end
    end
  end
end
local function dress()
  local d = A.db
  local cf = rawget(_G, "ChatFrame1")
  local l, b, w, h
  if cf and cf.GetRect then l, b, w, h = cf:GetRect() end
  local list = d.style == "list"
  local topH, botH = not list and d.tabsUp and 27 or 6, not list and not d.tabsUp and 27 or 6
  -- the bar: standing it is as long as the box is high, lying as long as the box is wide. Over the game's chat the box grows for it, as far as the screen goes;
  -- what is missing the lines give. Never down, the game's typing box is there.
  local sits = d.follow and l and w and w > 50
  local stands = d.side == "left" or d.side == "right"
  local base = list and 112 or 8
  local gl, gr, gt = base, 8, topH          -- (how far the box reaches past the game's chat)
  local room, most
  if sits then
    local k = (UIParent:GetEffectiveScale() or 1) / (cf:GetEffectiveScale() or 1); local sw, sh = UIParent:GetWidth() * k, UIParent:GetHeight() * k
    local fl, fr, ft = math.max(0, l), math.max(0, sw - l - w), math.max(0, sh - b - h)
    room = stands and h + math.min(topH, ft) + botH or w + math.min(base, fl) + math.min(8, fr)
    most = d.side == "left" and fl - base + w - 110 or d.side == "right" and fr - 8 + w - 110 or d.side == "top" and ft - topH + h - 64 or h - 64
    local plan = S.Plan(d, room, nil, most); box.plan = plan
    gl, gr, gt = math.min(fl, base + (d.side == "left" and plan.thick or 0)), math.min(fr, 8 + (d.side == "right" and plan.thick or 0)), math.min(ft, topH + (d.side == "top" and plan.thick or 0))
  else box.plan = S.Plan(d, stands and d.h or d.w, nil, stands and d.w - base - 8 - 110 or d.h - topH - botH - 50) end
  local plan = box.plan
  inset.l, inset.r, inset.t, inset.b = 0, 0, 0, 0; if d.side ~= "off" then inset[d.side:sub(1, 1)] = plan.thick end
  box.wide = sits and w + gl + gr or d.w
  inset.high = sits and h + gt + botH or d.h
  local lft = base + inset.l
  if sits then box:ClearAllPoints(); box:SetPoint("BOTTOMLEFT", cf, "BOTTOMLEFT", -gl, -botH); box:SetPoint("TOPRIGHT", cf, "TOPRIGHT", gr, gt) else box:SetSize(d.w, d.h); A:Place("box") end
  box.bg:SetShown(d.style ~= "air"); box.edge:SetShown(d.style ~= "air"); U.Wear(box.bg, "bg", d.back)
  local m = box.lines
  m:ClearAllPoints(); m:SetPoint("TOPLEFT", lft, -topH - inset.t); m:SetPoint("BOTTOMRIGHT", -inset.r - 8, botH + inset.b)
  m:SetFont(STANDARD_TEXT_FONT, d.font, d.style == "air" and "OUTLINE" or ""); m:SetSpacing(d.gap); m:SetFading(d.style == "air"); m:SetTimeVisible(60); m:SetFadeDuration(6); m:SetShadowOffset(1, -1)
  box.sideLine:SetShown(list); box.sideLine:ClearAllPoints(); box.sideLine:SetPoint("TOPLEFT", 108 + inset.l, -4 - inset.t); box.sideLine:SetPoint("BOTTOMLEFT", 108 + inset.l, 4 + inset.b); box.sideLine:SetWidth(1)
  local bar = box.side; bar:ClearAllPoints()
  if stands then local k = d.side == "left" and "LEFT" or "RIGHT"; bar:SetPoint("TOP" .. k); bar:SetPoint("BOTTOM" .. k); bar:SetWidth(math.max(plan.thick, 1)) else local k = d.side == "bottom" and "BOTTOM" or "TOP"; bar:SetPoint(k .. "LEFT"); bar:SetPoint(k .. "RIGHT"); bar:SetHeight(math.max(plan.thick, 1)) end
  U.Wear(bar.bg, "head", math.max(d.back, 0.5)); S.Lay(bar, plan)
  tabsDraw(); A.Typing()
end
A.Dress = dress
-- the game sizes its chat late at login, and in its edit mode: then ours is laid out anew
local again
local function anew() if again then return end again = true; C_Timer.After(0.1, function() again = nil; if A:Live() and box and hush then dress() end end) end
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "EDIT_MODE_LAYOUTS_UPDATED", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do A:On(e, anew) end
-- the game's chat keeps working underneath; we only make it see-through (and its tabs deaf) while ours is up
local veiled, watched, busy, boxes = {}, {}, {}, {}
local function fade(n, on)
  local f = rawget(_G, n)
  if type(f) ~= "table" or not f.SetAlpha then return end
  if on and not watched[n] then watched[n] = true; hooksecurefunc(f, "SetAlpha", function(_, a) if veiled[n] and not busy[n] and a ~= 0 then busy[n] = true; f:SetAlpha(0); busy[n] = nil end end) end
  if on then veiled[n] = true; f:SetAlpha(0) elseif veiled[n] then veiled[n] = nil; f:SetAlpha(1) end
end
local function deaf(n, on) local f = rawget(_G, n); if type(f) == "table" and f.EnableMouse then f:EnableMouse(not on) end end
-- the typing box hangs on the chat window: it has to stay readable while that one is see-through. While you don't type, its empty frame goes too.
local function typing(n, on)
  local f = rawget(_G, n)
  if type(f) ~= "table" or not f.SetIgnoreParentAlpha then return end
  if on and not watched[n] then watched[n] = true; hooksecurefunc(f, "SetAlpha", function(_, a) if boxes[n] and not busy[n] and not A.Secret(a) and a > 0 and a < 1 then busy[n] = true; f:SetAlpha(0); busy[n] = nil end end) end
  if on then if not boxes[n] then boxes[n] = { was = f:IsIgnoringParentAlpha() } end f:SetIgnoreParentAlpha(true); if not f:HasFocus() and f:GetAlpha() < 1 then f:SetAlpha(0) end
  elseif boxes[n] then local was = boxes[n].was; boxes[n] = nil; f:SetIgnoreParentAlpha(was); if f:GetAlpha() < 1 then f:SetAlpha(f:HasFocus() and 1 or 0.35) end end
end
-- links in the see-through window under ours must not catch a click meant for our lines
local function links(f, on) if type(f) == "table" and f.SetHyperlinksEnabled then f:SetHyperlinksEnabled(not on and not f.isUninteractable) end end
-- the see-through window lies above ours: it must not take the wheel, nor its scroll bar and corner a click. (off = how each of them was)
local off = {}
local function still(f, on, depth)
  if type(f) ~= "table" or not f.EnableMouse or f.IsForbidden and f:IsForbidden() then return end
  if on then if not off[f] then off[f] = { f:IsMouseEnabled() and true or false, f.IsMouseWheelEnabled and f:IsMouseWheelEnabled() and true or false } end f:EnableMouse(false); if f.EnableMouseWheel then f:EnableMouseWheel(false) end
  elseif off[f] then local was = off[f]; off[f] = nil; f:EnableMouse(was[1]); if f.EnableMouseWheel then f:EnableMouseWheel(was[2]) end end
  if depth and depth > 0 and f.GetChildren then for _, k in ipairs({ f:GetChildren() }) do still(k, on, depth - 1) end end
end
A.Still = still
local function hands(f, on) if type(f) ~= "table" then return end still(f, on); still(f.ScrollBar, on, 3); still(f.ScrollToBottomButton, on); still(f.ResizeButton, on) end
-- the combat log: only hidden while it is one of the tabs. Pulled out to a window of its own, it stays.
local function keepLog() local f = rawget(_G, "ChatFrame2"); return A.db.log or type(f) == "table" and not f.isDocked end
local function quiet(want)
  for i = 1, 20 do
    local on = want and not (i == 2 and keepLog())
    local n = "ChatFrame" .. i
    fade(n, on); fade(n .. "Tab", on); fade(n .. "ButtonFrame", on); typing(n .. "EditBox", on)
    hands(rawget(_G, n), on)
    if on or watched[n .. "Tab"] then deaf(n .. "Tab", on); local f = rawget(_G, n); links(f, on); local b = rawget(_G, n .. "ButtonFrame"); local m = type(b) == "table" and b.minimizeButton; if type(m) == "table" and m.EnableMouse then m:EnableMouse(not on) end end
  end
  if want or watched.ChatFrame1Tab then deaf("ChatFrameMenuButton", want); deaf("ChatFrameChannelButton", want) end
  fade("GeneralDockManagerOverflowButton", want); if want or watched.GeneralDockManagerOverflowButton then deaf("GeneralDockManagerOverflowButton", want) end
end
-- the combat log looked at as a tab ("Keep the game's Combat Log tab"): then the game's own chat is there, with all its tabs, until you leave it
local function logOpen() local f = rawget(_G, "ChatFrame2"); return A.db.log and type(f) == "table" and f.isDocked and f:IsShown() and true or false end
local waiting
local function sync() if not (A:Live() and box and hush) then return end local l = logOpen(); hush = not l and true or "log"; quiet(not l); box:SetShown(not l); A.Typing() end
local function soon() if waiting then return end waiting = true; C_Timer.After(0, function() waiting = nil; sync() end) end
A:On("PLAYER_ENTERING_WORLD", function() soon() end)
local function hook()
  if hooked then return end
  hooked = true
  local heard = {}
  local function listen(i) local f = rawget(_G, "ChatFrame" .. i); if i ~= 2 and not heard[i] and type(f) == "table" and type(f.AddMessage) == "function" then heard[i] = true; hooksecurefunc(f, "AddMessage", function(_, text, r, g, b, id) if A:Live() then A.Try(L.Take, text, r, g, b, id, i) end end) end end
  for i = 1, 20 do listen(i) end
  local own = rawget(_G, "ChatFrame1"); if type(own) == "table" and own.HookScript then own:HookScript("OnSizeChanged", function() if A.db.follow then anew() end end) end
  local c = rawget(_G, "ChatFrame2"); if type(c) == "table" and c.HookScript then c:HookScript("OnShow", soon); c:HookScript("OnHide", soon) end
  for _, n in ipairs({ "FCFDock_AddChatFrame", "FCFDock_RemoveChatFrame" }) do if rawget(_G, n) then hooksecurefunc(n, soon) end end
  -- whispers can get a window of their own, made on the spot: that one too
  if rawget(_G, "FCF_OpenTemporaryWindow") then hooksecurefunc("FCF_OpenTemporaryWindow", function() for i = 11, 20 do listen(i) end if hush then sync() end end) end
end
function A.OnRefresh()
  if not box then build(); L.Load(); refill() end
  hook(); hush = true; sync(); dress(); refill(); S.Friends(not A.db.gameFriends); S.Start(); A.Wake()
end
function A.OnOff() job = A:Stop(job); S.Stop(); S.Friends(false); if box then box:Hide() end if hush then hush = nil; quiet(false) end if copyWin then copyWin:Hide() end A.Typing() end
function A.OnArrange() end
A:Always("PLAYER_LOGOUT", function() if A.db and A:Live() then L.Save() end end)
A.hub.onStage = A.hub.onStage or {}; A.hub.onStage.blahblah = function() if A:Live() and box then refill() end end
A.view = function() return box, copyWin, unread end

-- ---------------------------------------------------------------- settings
local function tabsPage(row)
  local r = { l = {} }
  for j, g in ipairs(L.GROUPS) do local t = U.Text(row, 11, "accent"); t:SetPoint("BOTTOM", row, "TOPLEFT", 196 + (j - 1) * 72, -34); t:SetWidth(70); t:SetWordWrap(true); t:SetJustifyH("CENTER"); t:SetText(g[2]) end
  function r:Read()
    for i, t in ipairs(A.db.tabs) do
      local x = r.l[i]
      if not x then x = CreateFrame("Frame", nil, row); x:SetHeight(32); x.n = U.Edit(x, 120, "Name", function(v) v = strtrim(v):sub(1, 16); if v ~= "" then A.db.tabs[i].name = v; A:Changed("tabs") end end); x.n:SetPoint("LEFT", 14, 0); x.c = {}
        for j, g in ipairs(L.GROUPS) do local c = U.Check(x, function() return A.db.tabs[i] and A.db.tabs[i].k[g[1]] end, function(v) A.db.tabs[i].k[g[1]] = v or nil; A:Changed("tabs") end); c:SetPoint("CENTER", x, "LEFT", 196 + (j - 1) * 72, 0); x.c[j] = c end
        x.no = U.Button(x, "", 24, function() if #A.db.tabs > 1 then table.remove(A.db.tabs, i); A.db.tab = 1; A:Changed("tabs") end end, 22); x.no:SetPoint("RIGHT", -12, 0); U.Pic(x.no, "cross", 9, "button"):SetPoint("CENTER"); r.l[i] = x end
      if not x.n.box:HasFocus() then x.n.box:SetText(t.name) end for _, c in ipairs(x.c) do c:Read() end x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -38 - (i - 1) * 34); x:SetPoint("RIGHT"); x:Show()
    end
    for i = #A.db.tabs + 1, #r.l do r.l[i]:Hide() end r.h = 46 + #A.db.tabs * 34
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local pct = function(v) return ("%d%%"):format(v * 100 + 0.5) end
local pages = {
  { name = "The box", { "text", function() return "The game's own chat keeps running underneath, and you type where you always type." end }, { "toggle", "follow", "Sit where the game's chat is", hint = "Each character has its own place for that one. Drag or pull our box in the Layout Editor and it has a place of its own, kept in your profile. The typing box comes along." }, { "slider", "w", "Width", 260, 1000, 10, show = function() return not A.db.follow end }, { "slider", "h", "Height", 100, 800, 10, show = function() return not A.db.follow end }, { "slider", "back", "Background", 0, 1, 0.05, pct }, { "slider", "font", "Letters", 9, 24, 1 }, { "slider", "gap", "Space between lines", 0, 12, 1 }, { "toggle", "tabsUp", "Tabs above the lines", show = function() return A.db.style ~= "list" end }, { "toggle", "log", "Keep the game's Combat Log tab", hint = "Drag that tab out and the combat log gets a window of its own. Then you can switch this off again: the window stays." } },
  { name = "Side bar", { "choice", "side", "Where it is", { { "right", "Right" }, { "left", "Left" }, { "top", "Top" }, { "bottom", "Bottom" }, { "off", "None" } } }, { "choice", "sideStyle", "Style", { { "under", "Number under the icon" }, { "badge", "Number on the corner" }, { "bare", "Icons only" }, { "beside", "Icon and number" } }, show = function() return A.db.side ~= "off" end }, { "slider", "sideSize", "Size of the icons", 12, 30, 1, hint = "When they don't fit, they get a little smaller, then stand in two lines.", show = function() return A.db.side ~= "off" end },
    { "toggle", "bar.friends", "Friends", show = function() return A.db.side ~= "off" end }, { "toggle", "bar.guild", "Guild", show = function() return A.db.side ~= "off" end }, { "toggle", "bar.whisper", "Whispers", hint = "Needs our addon Psst!. Without it the icon stays away.", show = function() return A.db.side ~= "off" end }, { "toggle", "bar.mail", "Mail", show = function() return A.db.side ~= "off" end }, { "toggle", "bar.gear", "Gear", hint = "Your most worn piece.", show = function() return A.db.side ~= "off" end }, { "toggle", "bar.bags", "Bags", hint = "Free places.", show = function() return A.db.side ~= "off" end }, { "toggle", "bar.gold", "Gold", show = function() return A.db.side ~= "off" end }, { "toggle", "bar.tools", "Copy, search and settings", show = function() return A.db.side ~= "off" end },
    { "toggle", "gameFriends", "Keep the game's own friends button", hint = "The small figure with a number. Off: it is away while Blah Blah is on." } },
  { name = "Tabs", { "text", "What each tab shows. New lines are counted on a tab until you look." }, { "custom", 200, tabsPage }, { "button", function() if #A.db.tabs < 8 then table.insert(A.db.tabs, tab("New", "say")); A:Changed("tabs") end end, "Another tab", "Add" } },
  { name = "Lines", { "choice", "stamp", "Time", { { "24", "18:05" }, { "12", "06:05" }, { "off", "None" } } }, { "choice", "short", "Channel names", { { "full", "As the game writes them" }, { "short", "Short" }, { "one", "Only the number or letter" } } }, { "toggle", "links", "Web links you can click", hint = "A click opens a small box to copy from." }, { "toggle", "fold", "Fold loot and money into one line" },
    { "toggle", "mark", "Mark where I left off", hint = "When you go away, a line is drawn. Back again, one click takes you there." }, { "toggle", "alert", "Light up lines with my name" }, { "custom", 44, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText("Also with these words"); local e = U.Edit(row, 330, "words, with commas, then Enter", function(v) A:Set("words", v) end); e:SetPoint("RIGHT", -14, 0); function e:Read() if not e.box:HasFocus() then e.box:SetText(A.db.words) end end return e end, show = function() return A.db.alert end }, { "toggle", "alertSound", "With a sound", show = function() return A.db.alert end } },
  { name = "Quiet and kept", { "toggle", "fade", "Fade when nobody talks" }, { "slider", "delay", "After", 5, 120, 5, function(v) return v .. " s" end, show = function() return A.db.fade end }, { "slider", "faint", "What stays of it", 0, 0.9, 0.05, pct, show = function() return A.db.fade end }, { "slider", "keep", "Lines kept over a reload", 0, 1000, 50 }, { "toggle", "keepWhispers", "Whispers too" }, { "button", function() wipe(L.all); A.sv.global.hist = nil; A:Changed("hist") end, "Forget every line", "Forget" } },
}
A.PANEL = {}; for i = 2, 7 do A.PANEL[i - 1] = pages[1][i] end for i = 1, 3 do A.PANEL[6 + i] = pages[2][i] end A.PANEL[10] = pages[1][8]
local function preview(parent)
  local f = CreateFrame("Frame", nil, parent); f.bg = U.Round(f, "bg", 0.85); f.bg:SetAllPoints(); f.edge = U.Round(f, "line", 1, "BORDER", "edge"); f.edge:SetAllPoints(); f:SetPoint("CENTER"); f.t, f.l = {}, {}
  local EX = { { "|cff7d766c18:05|r  |cffaaaaff[Party] |cfff48cbaTamsin|r: ready when you are|r" }, { "|cff7d766c18:05|r  |cff40ff40[Guild] |cffaad372Oswin|r: anyone for Scarlet Monastery?|r" }, { "|cff7d766c18:06|r  |cfff0c060[Party] |cffc69b6dBorin|r: Fatedfr, can you pull?|r" }, { "|cff7d766c18:06|r  Loot and money: 5 items, 1|cfff0c060g|r 12|cffc7c7cfs|r  |cffe0a87f[Show]|r" }, { "|cff7d766c18:07|r  |cffffc0c0[2. Trade] Hollis: |cff7fb8e0[www.example.com]|r|r" } }
  local bar = S.New(f, true)
  for i = 1, 5 do f.l[i] = U.NameText(f, 12); f.l[i]:SetWordWrap(false); f.t[i] = U.Text(f, 12) end
  return function()
    local d = A.db; local list = d.style == "list"
    f:SetSize(520, 214); f.bg:SetShown(d.style ~= "air"); f.edge:SetShown(d.style ~= "air"); U.Wear(f.bg, "bg", d.back)
    local stands = d.side == "left" or d.side == "right"; local plan = S.Plan(d, stands and 214 or 520, true, stands and 280 or 120); local n = { l = 0, r = 0, t = 0, b = 0 }; if d.side ~= "off" then n[d.side:sub(1, 1)] = plan.thick end
    local at = d.side == "off" and "right" or d.side; bar:ClearAllPoints(); bar:SetPoint(at == "bottom" and "BOTTOMLEFT" or at == "right" and "TOPRIGHT" or "TOPLEFT"); bar:SetPoint(at == "top" and "TOPRIGHT" or at == "left" and "BOTTOMLEFT" or "BOTTOMRIGHT")
    if stands then bar:SetWidth(math.max(plan.thick, 1)) else bar:SetHeight(math.max(plan.thick, 1)) end U.Wear(bar.bg, "head", math.max(d.back, 0.5)); S.Lay(bar, plan)
    local x = 12 + n.l
    for i = 1, 5 do local t = d.tabs[i]; f.t[i]:SetText(t and t.name .. (i == 3 and " |cfff0c0602|r" or "") or ""); U.Wear(f.t[i], i == 1 and "accent" or "soft"); f.t[i]:ClearAllPoints(); if list then f.t[i]:SetPoint("TOPLEFT", 12 + n.l, -8 - n.t - (i - 1) * 25) else f.t[i]:SetPoint(d.tabsUp and "TOPLEFT" or "BOTTOMLEFT", x, d.tabsUp and -7 - n.t or 7 + n.b); x = x + (f.t[i]:GetStringWidth() or 30) + 18 end
      local step = math.min(d.font, 15) + 5 + math.min(d.gap, 5); local top = (d.tabsUp and not list and -30 or -10) - n.t; f.l[i]:SetShown(-top + i * step <= 212 - n.b - (not d.tabsUp and not list and 24 or 0))
      local s = EX[i][1]; if d.stamp == "off" then s = s:gsub("^|cff7d766c.-|r  ", "") elseif d.stamp == "12" then s = s:gsub("18:", "06:") end
      f.l[i]:SetFont(STANDARD_TEXT_FONT, math.min(d.font, 15), d.style == "air" and "OUTLINE" or ""); f.l[i]:SetText(s); f.l[i]:ClearAllPoints(); f.l[i]:SetPoint("TOPLEFT", (list and 118 or 12) + n.l, top - (i - 1) * step); f.l[i]:SetPoint("RIGHT", -10 - n.r, 0); f.l[i]:SetAlpha(d.style == "air" and 0.4 + i * 0.12 or 1) end
  end
end
A:Setup({ name = "Blah Blah", slug = "blahblah", rev = 9, version = "0.3.0", rivals = { "EllesmereUIChat", "Chattynator", "Prat-3.0", "Glass", "PavChat", "BazChat", "ElvUI" }, slash = { "blah", "blahblah" }, words = "copy, find", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 232, open = { tabs = true }, check = check, quiet = { PLAYER_LOGOUT = true },
  command = function(w, rest) if not A:Live() then return end if w == "copy" then A.Copy_("") return true elseif w == "find" then A.Copy_(rest) return true end end })
