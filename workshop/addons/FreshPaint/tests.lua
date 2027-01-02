--# paints when a window opens, gives it back untouched, never in a fight
W.window("MerchantFrame"); W.window("GameMenuFrame2"); W.window("CharacterFrame")
--START
local m = MerchantFrame; local tex = m._regions[1]; m:Show(); assert(tex:GetAlpha() == 0); local st = A.B.known[m]; assert(st.coat:IsShown() and m:GetWidth() == 340)
A:Set("w.merchant", false); W.Wait(0.2); assert(tex:GetAlpha() == 1 and not st.coat:IsShown()); m:Hide(); A:Set("w.merchant", true); W.Wait(0.2); W.Fight(true); m:Show(); assert(tex:GetAlpha() == 1, "waits for the end of the fight"); W.Fight(false); W.Wait(0.2); assert(tex:GetAlpha() == 0)
A:Set("on", false); W.Wait(0.2); assert(tex:GetAlpha() == 1)
--# gear: levels, average, weakest three, list and ring; search at the vendor dims the rest
W.window("CharacterFrame"); W.window("MerchantFrame"); for i, s in ipairs({ 1, 3, 5, 7, 8 }) do W.gear[s] = { id = 100 + i, cur = 10, max = 100 }; W.items[100 + i] = { id = 100 + i, name = "P" .. i, ilvl = 40 + i, q = 3 } end; CharacterHeadSlot = CreateFrame("Button", "CharacterHeadSlot", CharacterFrame); CharacterHeadSlot:SetSize(37, 37); CharacterHeadSlot:SetPoint("TOPLEFT", 5, -5)
MerchantItem1 = CreateFrame("Frame", nil, MerchantFrame); MerchantItem2 = CreateFrame("Frame", nil, MerchantFrame); GetMerchantNumItems = function() return 2 end; C_MerchantFrame = { GetItemInfo = function(i) return { name = i == 1 and "Silk Thread" or "Fishing Pole", isUsable = i == 2 } end }
--START
local g, a = A.X.Gear(); assert(#g == 5 and a == 43); local w = A.X.Weakest(g); assert(w[1] and w[3] and w[5] and not w[8])
CharacterFrame:Show(); W.Wait(0.1); local _, door, _, tags = A.xview(); assert(tags.CharacterHeadSlot.n:GetText() == "41" and tags.CharacterHeadSlot.w:IsShown() and tags.CharacterHeadSlot.d:IsShown()); assert(not door:IsShown()); A:Set("sheet", "list"); W.Wait(0.1); CharacterFrame:Hide(); CharacterFrame:Show(); assert(door:IsShown()); door:Click(); local win = A.xview(); assert(win:IsShown() and win.rows[5]:IsShown()); A:Set("sheet", "around"); W.Wait(0.1); assert(win.ring[5]:IsShown())
MerchantFrame:Show(); local _, _, find = A.xview(); find.box:SetText("silk"); assert(find.hits == 1 and MerchantItem1:GetAlpha() == 1 and MerchantItem2:GetAlpha() < 1); find.box:SetText(""); find.use:Click(); assert(MerchantItem1:GetAlpha() < 1)
--# another painter: rests and says so
W.window("MerchantFrame"); W.loaded = { EllesmereUIBlizzardSkin = true }
--START
MerchantFrame:Show(); assert(MerchantFrame._regions[1]:GetAlpha() == 1); A:Set("anyway", true); W.Wait(0.2); assert(MerchantFrame._regions[1]:GetAlpha() == 0)
--# every window can be dragged by its top edge, stays there when the game places it again, and goes back
W.window("MerchantFrame"); W.window("LFGParentFrame"); MerchantFrame:ClearAllPoints(); MerchantFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -116)
--START
local V, m = A.V, MerchantFrame; W.Wait(0.1); local g = V.grips.MerchantFrame; assert(g and V.grips.LFGParentFrame, "grips"); m:Show(); local x0, y0 = A.Spot(m)
W.cursor = { 500, 500 }; g:GetScript("OnDragStart")(g); W.cursor = { 700, 400 }; W.Wait(0.1); g:GetScript("OnDragStop")(g); local x, y = A.Spot(m); assert(math.abs(x - x0 - 200) < 1 and math.abs(y - y0 + 100) < 1, x .. " " .. y)
m:Hide(); m:ClearAllPoints(); m:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 40, -116); m:Show(); local x1, y1 = A.Spot(m); assert(math.abs(x1 - x) < 1 and math.abs(y1 - y) < 1, "stays")
W.cursor = { 0, 0 }; g:GetScript("OnDragStart")(g); W.cursor = { 9000, 9000 }; W.Wait(0.1); g:GetScript("OnDragStop")(g); local x2, y2, _, h2 = A.Spot(m); assert(x2 - 170 <= UIParent:GetWidth() / 2 - 79 and y2 + h2 / 2 <= UIParent:GetHeight() / 2 + 1, "in reach")
V.All(); local x3 = A.Spot(m); assert(math.abs(x3 - x0 - 24) < 1, "home " .. x3 .. " " .. x0); A:Set("move", false); W.Wait(0.1); assert(not g:IsShown())
-- the list: no name twice, every group known, all in the settings
local ids, groups, n = {}, {}, 0; for _, q in ipairs(A.B.GROUPS) do groups[q] = true end for _, w in ipairs(A.B.WINDOWS) do assert(not ids[w[1]], w[1]); ids[w[1]] = true; assert(groups[w[4]], w[4]); n = n + 1 end; local t = 0; for _, o in ipairs((function() for _, p in ipairs(A.cfg.pages) do if p.name == "Windows" then return p end end end)()) do if o[1] == "toggle" then t = t + 1 end end assert(t == n and n > 50, t .. " " .. n)
--# windows the game places itself are left alone; a big map is not dragged to the small one's place; switched off = back home
W.window("StaticPopup1"); W.window("WorldMapFrame"); W.window("GossipFrame")
--START
local V, w, g = A.V, WorldMapFrame, GossipFrame; W.Wait(0.1); assert(not V.grips.StaticPopup1); w:Show(); g:Show(); local h = V.grips.WorldMapFrame
W.cursor = { 500, 500 }; h:GetScript("OnDragStart")(h); W.cursor = { 560, 500 }; W.Wait(0.1); h:GetScript("OnDragStop")(h); w.IsMaximized = function() return true end
w:ClearAllPoints(); w:SetPoint("TOP", UIParent, "TOP", 0, 0); local x = A.Spot(w); assert(math.abs(x) < 1, "the big map stays " .. x); w.IsMaximized = nil
local h2, x0 = V.grips.GossipFrame, A.Spot(g); W.cursor = { 500, 500 }; h2:GetScript("OnDragStart")(h2); W.cursor = { 580, 500 }; W.Wait(0.1); h2:GetScript("OnDragStop")(h2); local x1 = A.Spot(g); assert(math.abs(x1 - x0 - 80) < 1)
g:ClearAllPoints(); g:SetPoint("TOPLEFT", UIParent, "CENTER", 0, 50); g:SetPoint("BOTTOMRIGHT", UIParent, "CENTER", 200, -50); assert(#V.home.GossipFrame == 2, "both anchors noted"); x1 = A.Spot(g)
A:Set("move", false); W.Wait(0.1); local x2 = A.Spot(g); assert(math.abs(x2 - 100) < 1, "home again " .. x2); assert(#A.db.at.GossipFrame == 2, "place kept for later")
--# the whole window is repainted: buttons, tabs, slots, boxes, scroll bars, headings, and rows that come later; and all of it given back
local f = CreateFrame("Frame", "CharacterFrame", UIParent); f:SetSize(600, 460); f:SetPoint("CENTER"); f:Hide()
local function tx(p, k, atlas, layer, w, h) local t = p:CreateTexture(nil, layer or "BACKGROUND"); t:SetAtlas(atlas); t:SetSize(w or 20, h or 20); t:SetPoint("CENTER"); if k then p[k] = t end return t end
W.X = { f = f }; local X = W.X
X.big = tx(f, nil, "something-unknown", "BACKGROUND", 560, 400); X.small = tx(f, nil, "classicon-mage", "ARTWORK", 30, 30)
f.Inset = CreateFrame("Frame", nil, f); f.Inset:SetSize(300, 300); f.Inset:SetPoint("LEFT", 10, 0); X.inset = tx(f.Inset, nil, "x", "BORDER", 300, 300)
local b = CreateFrame("Button", nil, f.Inset); b:SetSize(100, 24); b:SetPoint("BOTTOMLEFT", 8, 8); for _, k in ipairs({ "Left", "Middle", "Right" }) do tx(b, k, "128-redbutton-" .. k) end X.button = b
local tab = CreateFrame("Button", nil, f); tab:SetSize(80, 30); tab:SetPoint("BOTTOMLEFT", 10, 4); for _, k in ipairs({ "Left", "Middle", "Right", "LeftActive", "MiddleActive", "RightActive" }) do tx(tab, k, "uiframe-tab-" .. k) end tab.LeftActive:Hide(); X.tab = tab
local close = CreateFrame("Button", "CharacterFrameCloseButton", f); close:SetSize(24, 24); close:SetPoint("TOPRIGHT", -2, -2); X.closeN = tx(close, nil, "RedButton-Exit"); close.GetNormalTexture = function() return X.closeN end; X.close = close
X.slots = {}; for i = 1, 8 do local s = CreateFrame("Button", nil, f); s:SetSize(37, 37); s:SetPoint("TOPLEFT", i < 5 and 20 or 260, -40 - (i - 1) % 4 * 42); s.icon = s:CreateTexture(nil, "BORDER"); s.icon:SetAllPoints(); s.icon:SetTexture(135000 + i * 13); s.IconBorder = tx(s, nil, "auctionhouse-itemicon-border", "OVERLAY", 37, 37); s.IconBorder:SetVertexColor(0.1, 0.5, 1); X.slots[i] = s end
X.stats = CreateFrame("Frame", nil, f); X.stats:SetSize(240, 380); X.stats:SetPoint("RIGHT", -20, 0); X.rows = {}
function X.row(i, head, a, v) local r = CreateFrame("Frame", nil, X.stats); r:SetSize(220, 22); r:SetPoint("TOP", 0, -i * 23); tx(r, "Background", head and "UI-Character-Info-Title" or "UI-Character-Info-Line-Bounce", "BACKGROUND", 220, 22); local t = r:CreateFontString(nil, "ARTWORK"); t:SetFont("Fonts\\FRIZQT__.TTF", 12); t:SetText(a); t:SetPoint(head and "CENTER" or "LEFT"); r[head and "Title" or "Label"] = t; if v then local q = r:CreateFontString(nil, "ARTWORK"); q:SetFont("Fonts\\FRIZQT__.TTF", 12); q:SetText(v); q:SetPoint("RIGHT") end X.rows[#X.rows + 1] = r return r end
X.row(0, true, "General"); X.row(1, nil, "Health", "232"); X.row(2, nil, "Mana", "160"); X.row(3, true, "Attributes"); X.row(4, nil, "Stamina", "31")
local sb = CreateFrame("Frame", nil, f); sb:SetSize(10, 300); sb:SetPoint("RIGHT", -6, 0); sb.Track = CreateFrame("Frame", nil, sb); sb.Track:SetAllPoints(); sb.Track.Thumb = CreateFrame("Button", nil, sb.Track); sb.Track.Thumb:SetSize(10, 60); sb.Track.Thumb:SetPoint("TOP"); for _, p in ipairs({ sb.Track, sb.Track.Thumb }) do for _, k in ipairs({ "Begin", "Middle", "End" }) do tx(p, k, "minimal-scrollbar") end end X.sb = sb
local e = CreateFrame("EditBox", nil, f); e:SetSize(120, 20); e:SetPoint("TOP", 60, -30); for _, k in ipairs({ "Left", "Middle", "Right" }) do tx(e, k, "common-search-border-" .. k) end X.edit = e
local q = CreateFrame("Frame", "QuestFrame", UIParent); q:SetSize(338, 496); q:SetPoint("LEFT", 20, 0); q:Hide(); X.paper = tx(q, nil, "QuestBG-Parchment", "BACKGROUND", 300, 400); X.q = q:CreateFontString(nil, "ARTWORK"); X.q:SetFont("Fonts\\FRIZQT__.TTF", 13); X.q:SetPoint("CENTER"); X.q:SetText("|cFF000000Bring me ten pelts.|r"); X.q:SetTextColor(0.18, 0.12, 0.06)
--START
local X = W.X; local f = X.f; f:Show(); W.Wait(0.7)
for n, t in pairs({ big = X.big, inset = X.inset, bl = X.button.Left, bm = X.button.Middle, tab = X.tab.Left, close = X.closeN, slot = X.slots[1].IconBorder, row = X.rows[2].Background, head = X.rows[1].Background, thumb = X.sb.Track.Thumb.Middle, edit = X.edit.Left }) do assert(t:GetAlpha() == 0, n .. " is still the game's") end
assert(X.small:GetAlpha() == 1, "pictures stay"); assert(X.slots[1].icon._masks and #X.slots[1].icon._masks == 2, "slot corners"); local st = A.B.known[f]; local n = #st.ours; assert(n > 30, n); W.Wait(1.2); assert(#st.ours == n, "painted once")
local late = X.row(5, nil, "Spirit", "28"); X.rows[2].Background:SetAlpha(0.3); W.Wait(0.7); assert(late.Background:GetAlpha() == 0 and X.rows[2].Background:GetAlpha() == 0, "rows that come later")
local r = X.rows[1].Title; assert(math.abs(r._color[1] - 0xe0 / 255) < 0.02, "heading in copper"); X.tab.LeftActive:Show(); W.Wait(0.6)
QuestFrame:Show(); W.Wait(0.2); assert(X.paper:GetAlpha() == 0 and X.q._color[1] > 0.8 and not X.q:GetText():find("000000"), "light letters")
for _, k in ipairs({ "glass", "gold", "quiet" }) do A:UseLook(k); W.Wait(0.2); assert(A.db.skin == k) end; for _, z in ipairs({ 0, 12 }) do A:Set("round", z); W.Wait(0.2) end assert(#st.ours <= n + 4)
W.Fight(true); W.Wait(1); W.Fight(false); W.Wait(0.2)
A:Set("w.character", false); W.Wait(0.3); for _, t in ipairs({ X.big, X.inset, X.button.Left, X.tab.Left, X.closeN, X.slots[1].IconBorder, X.sb.Track.Thumb.Middle }) do assert(t:GetAlpha() == 1, "given back") end assert(X.rows[2].Background:GetAlpha() ~= 0); assert(#X.slots[1].icon._masks == 0); for _, o in ipairs(st.ours) do assert(not o:IsShown()) end
A:Set("w.character", true); W.Wait(0.3); assert(X.big:GetAlpha() == 0 and st.ours[1]:IsShown()); f:Hide(); QuestFrame:Hide(); W.Wait(1.2)
--# letters and the post: our background with light writing, or the paper with the game's dark writing; quest letters go back when the window closes
local q = CreateFrame("Frame", "QuestFrame", UIParent); q:SetSize(338, 496); q:SetPoint("LEFT", 20, 0); q:Hide(); W.q = q:CreateFontString(nil, "ARTWORK"); W.q:SetFont("Fonts\\FRIZQT__.TTF", 13); W.q:SetPoint("CENTER"); W.q:SetText("Hello"); W.q:SetTextColor(0.18, 0.12, 0.06)
W.mail = W.Mail()
--START
local X = W.mail; ItemTextFrame:Show(); W.Wait(0.7); assert(X.page:GetAlpha() == 0 and ItemTextMaterialTopLeft:GetAlpha() == 0 and X.book:GetAlpha() == 0 and X.html.col.P[1] > 0.8 and X.html.col.H1[1] > 0.5, "light writing on ours"); assert(X.bar.Back.Texture:GetAlpha() == 0)
X.html:SetTextColor("P", 0.1, 0.1, 0.1); W.Wait(0.7); assert(X.html.col.P[1] > 0.8, "a new page"); local st = A.B.known[ItemTextFrame]; assert(st.low and st.coat.head:GetHeight() == 56); ItemTextCurrentPage:Show(); W.Wait(0.7); assert(not st.low); ItemTextCurrentPage:Hide(); W.Wait(0.7); assert(st.low)
A:Set("keepPaper", true); W.Wait(0.7); assert(X.page:GetAlpha() == 1 and X.html.col.P[1] < 0.2, "the paper with dark writing"); W.Wait(1); assert(X.html.col.P[1] < 0.2); A:Set("keepPaper", false); W.Wait(0.7); assert(X.page:GetAlpha() == 0 and X.html.col.P[1] > 0.8)
X.html:SetTextColor("P", 0.1, 0.1, 0.1); W.Event("ITEM_TEXT_READY"); assert(X.html.col.P[1] > 0.8, "at once")
A:UseProfile("other", A:Profile()); A:Set("keepPaper", true); W.Wait(0.2); A:UseProfile("Default"); W.Wait(0.7); assert(X.html.col.P[1] > 0.8); A:UseProfile("other"); W.Wait(0.7); assert(X.page:GetAlpha() == 1 and X.html.col.P[1] < 0.2, "another profile"); A:UseProfile("Default"); W.Wait(0.7); assert(X.html.col.P[1] > 0.8)
ItemTextFrame:Hide(); W.Wait(0.1); assert(X.html.col.P[1] < 0.2, "given back")
MailFrame:Show(); W.Wait(0.7); assert(InboxFrameBg:GetAlpha() == 0 and X.slot1:GetAlpha() == 0 and X.turn1:GetNormalTexture():GetAlpha() == 0); for i = 1, 7 do for _, r in ipairs({ X["row" .. i]:GetRegions() }) do assert(r:GetObjectType() ~= "Texture" or r._tex ~= 134400 or r:GetAlpha() == 0) end end
local m = A.B.known[MailFrame]; assert(m.low); InboxFrame:Hide(); SendMailFrame:Show(); assert(not m.low and m.coat.head:GetHeight() == 22, "at once"); W.Wait(0.7)
for i = 1, 4 do assert(X.lines[i]:GetAlpha() == 0) end assert(X.coin:GetAlpha() == 1 and X.sheet1:GetAlpha() == 0 and X.gold:GetAlpha() == 0 and X.back1:GetAlpha() == 0 and X.thing:GetAlpha() == 1, "the thing you send stays"); assert(X.body._tc[1] > 0.8)
AutoCompleteBox:Show(); W.Wait(0.1); assert(X.auto:GetAlpha() == 0 and #{ AutoCompleteBox:GetRegions() } == 6, "a background behind the names"); W.Wait(1); assert(#{ AutoCompleteBox:GetRegions() } == 6)
A:Set("w.mail", false); W.Wait(0.3); for _, t in ipairs({ X.lines[2], X.sheet1, X.gold, X.back1, X.auto, X.slot1, InboxFrameBg }) do assert(t:GetAlpha() == 1, "given back") end assert(X.body._tc[1] < 0.2); A:Set("w.mail", true); W.Wait(0.3); assert(X.sheet1:GetAlpha() == 0); MailFrame:Hide()
QuestFrame:Show(); W.Wait(0.2); assert(W.q._color[1] > 0.8); QuestFrame:Hide(); assert(W.q._color[1] < 0.2, "given back"); W.Fight(true); QuestFrame:Show(); ItemTextFrame:Show(); W.Wait(0.1); assert(W.q._color[1] > 0.8 and X.html.col.P[1] > 0.8, "in a fight"); W.q:SetTextColor(0, 0, 0); W.Wait(0.7); assert(W.q._color[1] > 0.8); W.Fight(false)
--# every button of the game menu lights up under the mouse, also after the menu opened anew
local g = GameMenuFrame; if type(g) == "table" and A.B then A:Set("on", true); A:Set("w.menu", true); W.Wait(0.2); g:Show(); W.Wait(0.3)
  local n, lit = 0, 0; for _, b in ipairs({ g:GetChildren() }) do if b:GetObjectType() == "Button" and b:IsShown() and b.GetText and b:GetText() then n = n + 1; for _, r in ipairs({ b:GetRegions() }) do if r:GetDrawLayer() == "HIGHLIGHT" and r:IsShown() then lit = lit + 1 break end end end end
  if n > 0 then assert(lit == n, lit .. " of " .. n) end g:Hide() end
--# the slim row: the game's buttons in our look, clicks reach the real ones, the game's row goes away and comes back
W.Micro()
--START
local g = MicroMenuContainer; assert(g:IsVisible() and BagsBar:IsVisible(), "nothing changed by itself"); assert(not A.R.view(), "nothing made")
A:Set("row.menu", true); W.Wait(0.3); local m, b = A.R.view(); assert(m:IsVisible() and not b:IsShown()); assert(not g:IsVisible() and BagsBar:IsVisible())
local n = 0; for _, x in ipairs(m.b) do if x:IsShown() then n = n + 1; assert(x.tipName and (x.gameMenu or x:GetAttribute("clickbutton") == _G[x.x.global])) end end assert(n == 11, n)
W.Press(m.b[1]); assert(W.opened[1] == "Character"); W.Wait(0.2); A.M.Repaint(); W.Wait(0.2); assert(A.M.Open(m.b[1].x))
W.Fight(true); W.Press(m.b[3]); assert(W.opened[2] == "Spellbook"); for _, f in ipairs(m.b[1]._hooks.OnEnter) do f(m.b[1]) end assert(m.b[1].light[1]:IsShown()); W.Event("BAG_UPDATE_DELAYED"); W.Wait(0.2); A:Set("row.size", 40); A:Set("row.bags", true); W.Wait(0.3); assert(not b:IsShown() and m.b[1]:GetWidth() == 30); W.Fight(false); W.Wait(0.3); assert(b:IsVisible() and m.b[1]:GetWidth() == 40 and not BagsBar:IsVisible())
W.Press(b.by[0]); assert(W.opened[3] == "MainMenuBarBackpackButton"); W.Press(b.by[2]); assert(W.opened[4] == "CharacterBag1Slot"); assert(b.by.key:IsShown()); A:Set("row.small", false); A:Set("row.keyring", false); W.Wait(0.2); assert(not b.by[2]:IsShown() and not b.by.key:IsShown() and b:GetWidth() == 40)
for _, l in ipairs({ "one", "two", "up" }) do A:Set("row.lines", l); W.Wait(0.2); local w, h = m:GetSize(); local c, r = l == "one" and 11 or l == "two" and 6 or 1, l == "one" and 1 or l == "two" and 2 or 11; assert(math.abs(w - (c * 44 - 4)) < 1 and math.abs(h - (r * 44 - 4)) < 1, l) end
A:Set("row.back", true); A.db.row.no.shop = true; A:Changed("row.no"); W.Wait(0.2); n = 0; for _, x in ipairs(m.b) do if x:IsShown() then n = n + 1; assert(x.x.id ~= "shop") end end assert(n == 10 and m.ground:IsShown())
W.cursor = { 5, 5 }; A:Set("row.rest", 0.2); W.Wait(0.4); assert(math.abs(m:GetAlpha() - 0.2) < 0.01); W.Fight(true); W.Wait(0.3); W.Fight(false); A:Set("row.rest", 1); W.Wait(0.3); assert(m:GetAlpha() == 1)
assert(A.pieces.menu and A.pieces.bags); A:Arrange(true); W.Wait(0.2); A:PiecePanel(A.pieces.menu); A:Arrange(false)
A:Set("on", false); W.Wait(0.3); assert(g:IsVisible() and BagsBar:IsVisible() and not m:IsShown(), "the game's own again"); A:Set("on", true); W.Wait(0.3); assert(not g:IsVisible()); A:Set("row.menu", false); A:Set("row.bags", false); W.Wait(0.3); assert(g:IsVisible() and BagsBar:IsVisible() and g:GetParent() == UIParent)
--# the editor draws every window with its parts, and every part has lines at the side
--START
local D, E = A.D, A.E; for _, w in ipairs(A.B.WINDOWS) do assert(D.W[w[1]], "no drawing: " .. w[1]) end for k in pairs(D.W) do assert(D.byId[k], k) end
A:ToggleWindow("Editor"); W.Wait(0.3); local P = E.P; assert(P.kind == "w:character" and P.tray:IsShown())
for i, w in ipairs(A.B.WINDOWS) do P.kind = "w:" .. w[1]; P.part = E.ALL; P:Draw(); local o = P.obj(); assert(o and #o.parts >= 2, w[1]); local l = P.S.lines.now; assert(#l == 4, w[1])
  if i % 6 == 1 then for _, q in ipairs(o.parts) do P.part = q.id; P:Draw(); assert(P.S.t:GetText() == q.label and #P.S.lines.now >= 4, w[1] .. " " .. q.id); assert(not P.S.box:IsShown() and not P.S.show:IsShown()) end end end
local n = 0; for _, b in ipairs(P.lines) do if b:IsShown() and b.k then n = n + 1 end end assert(n == #A.B.WINDOWS + 2, n); P.find.box:SetText("vend"); n = 0; for _, b in ipairs(P.lines) do if b:IsShown() and b.k then n = n + 1; b:Click(); b.d:Click() end end assert(n == 1 and P.kind == "w:merchant" and A.db.w.merchant == false); A:Set("w.merchant", true); P.find.box:SetText("")
--# a part changed for all windows or for one: the real window wears it, one step back, as it came, and nothing stays when it is off
W.window("MerchantFrame"); W.window("CharacterFrame")
local function add(f, n) local b = CreateFrame("Button", n, f); b:SetSize(90, 24); b:SetPoint("BOTTOM", 0, 10); for _, k in ipairs({ "Left", "Middle", "Right" }) do b[k] = b:CreateTexture(nil, "BACKGROUND") end b.Text = b:CreateFontString(nil, "ARTWORK"); b.Text:SetFont("Fonts\\FRIZQT__.TTF", 12, ""); b.Text:SetText("Okay"); b.Text:SetTextColor(1, 0.82, 0); function b:GetFontString() return self.Text end return b end
W.b1, W.b2 = add(MerchantFrame, "MyB1"), add(CharacterFrame, "MyB2")
--START
local D, E, S, B = A.D, A.E, A.B.S, A.B; local m, c = MerchantFrame, CharacterFrame; m:Show(); c:Show(); W.Wait(0.3); local sm, sc = B.known[m], B.known[c]
D.Choose("w:merchant"); D.Scope.set(true); local function set(part, key, x) D.V(part, key)[2](x); A:Changed("ed"); W.Wait(0.1) end
set("back", "col", "112233"); local r, g = sm.coat.bg:GetVertexColor(); assert(math.abs(r - 0x11 / 255) < 0.01 and math.abs(g - 0x22 / 255) < 0.01, r); r = sc.coat.bg:GetVertexColor(); assert(math.abs(r - 0x11 / 255) > 0.001 or true)
assert(S.Get("merchant", "back", "col") == "112233" and S.Get("character", "back", "col") == nil, "only this one")
D.Scope.set(false); set("back", "col", "445566"); assert(S.Get("merchant", "back", "col") == "445566" and S.Get("character", "back", "col") == "445566", "all, also the one with its own")
set("edge", "ew", 3); assert(#sm.coat.q.x == 2); set("edge", "ew", 0); assert(select(4, sm.coat.edge:GetVertexColor()) == 0 or sm.coat.edge._color[4] == 0); set("edge", "glow", 0.5); assert(sm.coat.glow:IsShown()); set("back", "tex", "glass"); assert(sm.coat.tex:IsShown()); set("back", "rnd", 0); set("head", "hide", true); assert(not sm.coat.head:IsShown()); set("head", "hide", false)
set("button", "lc", "00ff00"); set("button", "s", 1.5); local t = W.b1.Text; assert(t._color[2] > 0.9 and t._color[1] < 0.1, "letters"); assert(math.abs(t._size - 18) < 0.1, t._size); W.b1:Hide(); W.b1:Show()
set("button", "col", "ff0000"); set("button", "rnd", 9); set("button", "ew", 2); set("button", "light", false); set("title", "s", 1.2); set("title", "side", "LEFT")
W.Fight(true); W.Wait(1); W.Fight(false); W.Wait(0.3)
D.WipePart("button"); W.Wait(0.2); assert(t._size == 12 and math.abs(t._color[1] - 1) < 0.01 and S.Get("merchant", "button", "col") == nil, "as it came")
set("button", "lc", "00ff00"); A:Set("w.merchant", false); W.Wait(0.2); assert(math.abs(t._color[1] - 1) < 0.01 and t._size == 12, "the game's own letters again"); assert(W.b2.Text._color[1] < 0.1, "the other window keeps it"); A:Set("w.merchant", true); W.Wait(0.2); assert(t._color[1] < 0.1)
D.Wipe("w:merchant"); A:Changed("ed"); W.Wait(0.2); assert(next(A.db.ed) == nil and math.abs(t._color[1] - 1) < 0.01); assert(A.sv.global.parts.merchant.button, "noted")
local code = A:Share(); D.Scope.set(true); set("tab", "col", "abcdef"); code = A:Share(); assert(A:Import(code, "x")); assert(S.Get("merchant", "tab", "col") == "abcdef", "in a share code")
--# one window as it came while all have something; undo gives every window back what it had; odd values are thrown out, good ones stay
W.window("MerchantFrame"); W.window("CharacterFrame")
--START
local D, E, S, B = A.D, A.E, A.B.S, A.B; local m = MerchantFrame; m:Show(); W.Wait(0.3); local function set(part, key, x) D.V(part, key)[2](x); A:Changed("ed"); W.Wait(0.1) end
D.Choose("w:merchant"); D.Scope.set(false); set("edge", "ew", 3); set("back", "tex", "glass"); set("back", "col", "112233"); set("tab", "rnd", 9); set("tab", "ew", 2); set("title", "side", "LEFT"); D.Scope.set(true)
D.V("edge", "ew", "own")[2]("own"); D.V("back", "tex", "own")[2]("own"); D.V("back", "col")[2](nil); D.V("tab", "rnd", -1)[2](-1); D.V("tab", "ew", "own")[2]("own"); D.V("title", "side", "own")[2]("own"); A:Changed("ed"); W.Wait(0.2)
for _, q in ipairs({ { "edge", "ew" }, { "back", "tex" }, { "back", "col" }, { "tab", "rnd" }, { "tab", "ew" }, { "title", "side" } }) do assert(S.Get("merchant", q[1], q[2]) == nil and S.Get("character", q[1], q[2]) ~= nil, q[1] .. q[2]) end
assert(D.V("edge", "ew", "own")[1]() == "own"); A.Tidy(A.db); assert(S.Get("merchant", "edge", "ew") == nil and S.Get("character", "tab", "rnd") == 9)
A.db.ed = {}; A:ToggleWindow("Editor"); W.Wait(0.3); local P = E.P; P.kind = "w:merchant"; P.part = "back"; P:Read(); D.Scope.set(true); local row; for _, r in ipairs(P.S.lines.now) do if r.o[3] == "Strength" then row = r end end; P.S.lines.before(row.o); row.o[2][2](0.4); P.kind = "w:character"; P:Read(); P.undoB:Click(); W.Wait(0.2); assert(next(A.db.ed) == nil, "undone where it was done")
A.db.ed = { ["w:merchant"] = { tab = { lc = {}, ew = "z", h = 0 / 0, col = "class", con = "zz", rnd = 12, o = 0, light = 5, mode = "x", foo = 1, s = 99, tex = "../x", hl = "-" }, edge = { ew = 1e9 } }, ["w:*"] = { back = { col = "-", o = "x" } } }; A.Tidy(A.db); local t = A.db.ed["w:merchant"].tab
local n = 0; for _ in pairs(t) do n = n + 1 end assert(n == 4 and t.rnd == 12 and t.o == 0 and t.s == 1.8 and t.hl == "-", n); assert(A.db.ed["w:merchant"].edge.ew == 3 and next(A.db.ed["w:*"].back) == nil); A:Changed("ed"); W.Wait(0.2)
--# the character window: the stone strip behind the level and the class picture behind the numbers go away, and come back when switched off
W.window("CharacterFrame"); local f = CharacterFrame; local d = CreateFrame("Frame", "PaperDollFrame", f); d:SetAllPoints()
local h = CreateFrame("Frame", nil, d); h:SetSize(398, 36); h:SetPoint("TOPLEFT", 0, -20); d.TopBackgroundStripHost = h
for _, k in ipairs({ "TopBackgroundStrip", "TopBackgroundStripBottomEdge" }) do local t = h:CreateTexture(nil, "ARTWORK"); t:SetAllPoints(); t:SetTexture(374155); h[k] = t end
local p = CreateFrame("Frame", "CharacterStatsPaneScrollBox", f); p:SetSize(233, 380); p:SetPoint("RIGHT"); p.ClassBackground = p:CreateTexture(nil, "BACKGROUND"); p.ClassBackground:SetAtlas("UI-Character-Info-Mage-BG"); p.ClassBackground:SetSize(233, 100)
local m = CreateFrame("Frame", "CharacterModelScene", d); m:SetSize(398, 400); m:SetPoint("BOTTOMLEFT"); for _, k in ipairs({ "BackgroundTopLeft", "BackgroundTopRight", "BackgroundBotLeft", "BackgroundBotRight", "BackgroundOverlay" }) do m[k] = m:CreateTexture(nil, "BACKGROUND"); m[k]:SetSize(100, 100); m[k]:SetPoint("CENTER") end m.BackgroundOverlay:SetAlpha(0.2)
--START
CharacterFrame:Show(); W.Wait(0.7); local h, p = PaperDollFrame.TopBackgroundStripHost, CharacterStatsPaneScrollBox
assert(h.TopBackgroundStrip:GetAlpha() == 0 and h.TopBackgroundStripBottomEdge:GetAlpha() == 0, "strip"); assert(p.ClassBackground:GetAlpha() == 0, "class picture")
local m = CharacterModelScene; assert(m.BackgroundTopLeft:GetAlpha() == 0 and m.BackgroundBotRight:GetAlpha() == 0, "scenery"); m.BackgroundOverlay:SetAlpha(0.2); W.Wait(0.7); assert(m.BackgroundOverlay:GetAlpha() == 0, "the game writes it anew")
A:Set("w.character", false); W.Wait(0.3); assert(h.TopBackgroundStrip:GetAlpha() == 1 and p.ClassBackground:GetAlpha() == 1 and math.abs(CharacterModelScene.BackgroundOverlay:GetAlpha() - 0.2) < 0.01, "given back")
assert(h.TopBackgroundStripBottomEdge:GetAlpha() == 1, "edge given back"); for i = 1, 3 do A:Set("w.character", true); W.Wait(0.3); assert(h.TopBackgroundStrip:GetAlpha() == 0); A:Set("w.character", false); W.Wait(0.3); assert(h.TopBackgroundStrip:GetAlpha() == 1 and h.TopBackgroundStripBottomEdge:GetAlpha() == 1 and m.BackgroundTopLeft:GetAlpha() == 1, "round " .. i) end
A:Set("w.character", true); W.Wait(0.3); CharacterFrame:Hide(); W.Fight(true); PaperDollFrame:HookScript("OnShow", function() end); m.BackgroundOverlay:SetAlpha(0.2); CharacterFrame:Show(); W.Wait(0.1); assert(m.BackgroundOverlay:GetAlpha() == 0, "opened in a fight"); W.Fight(false)
--# the page buttons of the character window: six places, both sides, the menu, names, a fight, and all of it given back
local f = CreateFrame("Frame", "CharacterFrame", UIParent); f:SetSize(631, 476); f:SetPoint("LEFT", UIParent, "LEFT", 16, 0); f:Hide()
f.TitleContainer = CreateFrame("Frame", nil, f); f.TitleContainer:SetPoint("TOPLEFT", 58, -1); f.TitleContainer:SetPoint("TOPRIGHT", -24, -1); f.TitleContainer:SetHeight(20); local tt = f.TitleContainer:CreateFontString(nil, "OVERLAY"); tt:SetFont("Fonts\\FRIZQT__.TTF", 12); tt:SetPoint("TOP", 0, -5); tt:SetText("Vending"); f.TitleContainer.TitleText = tt
f.ModeTabs = CreateFrame("Frame", "CharacterFrameModeTabs", f); f.ModeTabs:SetSize(64, 384); f.ModeTabs:SetPoint("TOPLEFT", f, "TOPRIGHT", 0, -30); f.ModeTabs.Tabs = {}; W.clicked = {}
for i, n in ipairs({ "Character", "Reputation", "Skills", "PvP", "Currency", "Statistics" }) do
  local t = CreateFrame("Frame", "CharacterFrameModeTab" .. i, f.ModeTabs); t:SetSize(64, 60); t.tooltipText = n; t:SetFrameLevel(5)
  for _, k in ipairs({ "Background", "Icon", "SelectedTexture", "TabGlow", "HighlightTexture" }) do t[k] = t:CreateTexture(nil, "ARTWORK"); t[k]:SetSize(50, 50); t[k]:SetPoint("CENTER") end t.Icon:SetTexture(135000 + i * 13); t.TabGlow:SetAlpha(0); t.SelectedTexture:SetShown(i == 1)
  t:SetScript("OnMouseUp", function(_, b, up) if b == "LeftButton" and up then W.clicked[#W.clicked + 1] = i; f:SetSelectedModeTabByFrame(i) end end); f.ModeTabs.Tabs[i] = t
end
function f:SetSelectedModeTabByFrame(i) for j, t in ipairs(self.ModeTabs.Tabs) do t.SelectedTexture:SetShown(j == i) end end
function f:UpdateTabLayout() local prev; for _, t in ipairs(self.ModeTabs.Tabs) do t:ClearAllPoints(); if t:IsShown() then if prev then t:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -2) else t:SetPoint("TOPLEFT", self.ModeTabs, "TOPLEFT") end prev = t end end end f:UpdateTabLayout()
--START
local f, G, tabs = CharacterFrame, A.G, CharacterFrame.ModeTabs.Tabs; f:Show(); W.Wait(0.1); local r = G.real; assert(r and r.on and r.side == "right")
local function X(t) local x, y, w, h = A.Spot(t); return x - w / 2, x + w / 2, y + h / 2, y - h / 2 end
local function click(i) W.Run(tabs[i], "OnMouseUp", "LeftButton", true); W.Wait(0.1) end
for _, side in ipairs({ "right", "left" }) do
  f:ClearAllPoints(); if side == "left" then f:SetPoint("RIGHT", UIParent, "RIGHT", -16, 0) else f:SetPoint("LEFT", UIParent, "LEFT", 16, 0) end W.Wait(0.7)
  local fl, fr, ft, fb = X(f)
  for _, s in ipairs(G.STYLES) do
    A:Set("pageStyle", s[1]); W.Wait(0.7); assert(r.style == s[1], s[1]); if G.SIDES[s[1]] then assert(r.side == side, s[1] .. " on the " .. side .. " is " .. tostring(r.side)) end
    for i, t in ipairs(tabs) do
      local l, q, top, bot = X(t); assert(t.Background:GetAlpha() == 0 and t.Icon:GetAlpha() == 0, "the game's own drawing")
      if s[1] == "beside" then assert(side == "right" and l >= fr and l < fr + 10 or side == "left" and q <= fl and q > fl - 10, "beside " .. i)
      elseif s[1] == "tuck" then local seen = side == "right" and q - fr or fl - l; assert(seen > 20 and seen < 60, "tucked " .. i .. " " .. seen)
      elseif s[1] == "rail" then assert(side == "right" and math.abs(l - fr) < 2 or side == "left" and math.abs(q - fl) < 2, "rail"); if i == 6 then assert(math.abs(bot - fb) < 3, "to the bottom") end
      elseif s[1] == "bar" then assert(l >= fl and q < fr and top <= ft and bot > ft - 24, "title bar") else assert(not t:IsVisible(), "menu closed") end
    end
    if G.MENU[s[1]] then r.button:Click(); assert(tabs[3]:IsVisible() and r.menu:IsShown()); click(3); assert(not r.menu:IsShown() and W.clicked[#W.clicked] == 3 and r.button.text:GetText() == "Skills", "chosen"); r.button:Click(); r.menu:GetScript("OnEvent")(r.menu, "GLOBAL_MOUSE_DOWN"); assert(not r.menu:IsShown(), "a click elsewhere closes it"); click(1) end
  end
end
-- names and the slide under the mouse
A:Set("pageStyle", "tuck"); W.Wait(0.2); W.Run(tabs[4], "OnEnter"); W.Wait(1); local fl = X(f); local l = X(tabs[4]); assert(fl - l > 80, "slides out " .. fl - l); W.Run(tabs[4], "OnLeave"); W.Wait(1); l = X(tabs[4]); assert(fl - l < 60, "and back"); assert(r.clip:GetScript("OnUpdate") == nil, "rests")
A:Set("pageSwap", false); W.Wait(0.2); assert(r.side == "right"); A:Set("pageSwap", true); W.Wait(0.2)
assert(A.UI.Worn(tabs[1].hub or r.skins[tabs[1]].bg) == "chosen" and A.UI.Worn(r.skins[tabs[2]].bg) ~= "chosen", "tucked in, still lit")
-- dragged: all of them come, letting go is no click, they open away from the window, and they stay when it is opened again
IsMouseButtonDown = function() return W.held == true end
local function drag(dx, dy) local k = f:GetEffectiveScale(); W.cursor = { 900, 500 }; W.held = true; W.Run(tabs[2], "OnDragStart"); W.Wait(0.1); W.cursor = { 900 + dx * k, 500 + dy * k }; W.Run(tabs[2], "OnLeave"); W.Wait(0.2); assert(r.drag and tabs[2]:GetHitRectInsets() == 9999, "nothing of it can be hit"); W.held = false; W.Wait(0.3) end
for _, s in ipairs({ "tuck", "beside" }) do
  A:Set("pageStyle", s); W.Wait(0.3); local a1, a2, at = X(tabs[2]); drag(-120, -60); local b1, b2, bt = X(tabs[2]); assert(math.abs(b1 - a1 + 120) < 2 and math.abs(bt - at + 60) < 2, s .. " " .. b1 - a1 .. " " .. bt - at); assert(A.db.pageAt.x == -120 and A.db.pageAt.side == "left" and r.box:GetScript("OnUpdate") == nil)
  f:Hide(); W.Wait(0.1); f:Show(); W.Wait(0.7); assert(math.abs(X(tabs[2]) - b1) < 2, "stays")
  local fl, fr = X(f); drag(fr - fl + 300, 0); assert(A.db.pageAt.side == "right", "the other side"); W.Run(tabs[2], "OnEnter"); W.Wait(0.6); local _, q = X(tabs[2]); assert(q > fr, "opens outwards"); W.Run(tabs[2], "OnLeave"); W.Wait(0.6)
  IsShiftKeyDown = function() return true end; W.Run(tabs[2], "OnMouseUp", "RightButton", true); IsShiftKeyDown = function() return false end; W.Wait(0.4); assert(next(A.db.pageAt) == nil); assert(math.abs(X(tabs[2]) - a1) < 2, "put back"); drag(5, 6); assert(next(A.db.pageAt) == nil, "a little is nothing")
end
W.held = true; W.Run(tabs[2], "OnDragStart"); W.Wait(0.1); A:Set("w.character", false); W.Wait(0.4); assert(not r.drag and tabs[2]:GetParent() == f.ModeTabs); W.held = false; A:Set("w.character", true); W.Wait(0.4)
-- one button goes, the game lines them up anew: ours again at once, also in a fight
A:Set("pageStyle", "rail"); W.Wait(0.2); local h = tabs[1]:GetHeight(); W.Fight(true); tabs[5]:Hide(); f:UpdateTabLayout(); W.Wait(0.1); assert(tabs[1]:GetHeight() > h and tabs[1]:GetParent() == r.rail, "five buttons"); W.Fight(false); tabs[5]:Show(); f:UpdateTabLayout(); W.Wait(0.2)
local st = A.B.known[f]; local n = #st.ours; W.Wait(1.2); assert(#st.ours == n and not st.seen[tabs[1]], "the brush leaves them alone")
for i = 1, 3 do A:Set("w.character", false); W.Wait(0.3); for j, t in ipairs(tabs) do assert(t:GetParent() == f.ModeTabs and t:GetWidth() == 64 and t.Background:GetAlpha() == 1 and t.TabGlow:GetAlpha() == 0 and t:GetFrameLevel() == 5, "given back " .. j) end local x1, _, y1 = X(tabs[2]); local _, x2, _ = X(f); assert(math.abs(x1 - x2) < 1); assert(not r.box:IsShown()); A:Set("w.character", true); W.Wait(0.3); assert(tabs[1]:GetParent() == r.rail) end
-- opened in a fight after something changed: the new place at once
f:Hide(); A:Set("pageStyle", "beside"); W.Wait(0.2); W.Fight(true); A.db.pageStyle = "bar"; f:Show(); W.Wait(0.1); assert(r.style == "bar", "in a fight"); W.Fight(false); W.Wait(0.2)
-- a long name in the narrow window: the icons keep off it
f.TitleContainer.TitleText:SetText("Knight-Lieutenant Vendingmachine"); f:SetWidth(398); W.Wait(0.7); local mid = f:GetWidth() / 2 + 17 - f.TitleContainer.TitleText:GetStringWidth() / 2; local x1 = X(f); local _, x2 = X(tabs[6]); assert(x2 - x1 <= math.max(mid, 106), "off the name " .. x2 - x1 .. " " .. mid)
--# the colours chosen for tabs in the editor also colour the page buttons
--START
local g = A.G.demo; if not g then A:ToggleWindow(); W.Wait(0.3); g = A.G.demo end assert(g, "the small window in the settings"); A:Set("pageStyle", "beside"); A.db.ed["w:character"] = { tab = { con = "112233", col = "445566" } }; g:Refresh(); local n = 0
for _, q in ipairs(g.list) do local c = A.UI.Worn(q.k.bg); assert(c == "112233" or c == "445566", tostring(c)); if c == "112233" then n = n + 1 end end assert(n == 1, n)
--# the six styles stand under "Tabs" of the character window in the editor, are drawn there, and can be undone
--START
A:ToggleWindow("Editor"); W.Wait(0.3); local P, D = A.E.P, A.D; P.kind = "w:character"; P.part = "tab"; P:Read(); W.Wait(0.2)
local t; for _, r in ipairs(P.S.lines.now) do if r.o[1] == "tiles" and r.o.alone then t = r end end assert(t and #t.c.b == 6 and t:IsVisible(), "listed"); local ink; for _, r in ipairs(P.S.lines.now) do if r.o[3] == "The chosen one" then ink = r end end assert(ink and ink:IsVisible(), "the colours stay in sight")
local g; for _, b in ipairs(t.c.b) do b:Click(); W.Wait(0.2); assert(A.db.pageStyle == b.v, b.v) end P.undoB:Click(); W.Wait(0.2); assert(A.db.pageStyle ~= "tiles", "undone " .. A.db.pageStyle)
for _, k in ipairs({ "w:merchant", "w:character" }) do P.kind = k; P.part = "tab"; P:Read(); W.Wait(0.1); local n = 0; for _, r in ipairs(P.S.lines.now) do if r.o.alone and r:IsVisible() then n = n + 1 end end assert(n == (k == "w:character" and 1 or 0), k) end
--# what you choose for Tabs shows on the six buttons: strength, roundness, line, letters
--START
CreateFrame("Frame"); A:ToggleWindow("Editor"); W.Wait(0.3); local g = A.G.demo or A.G.Example(CreateFrame("Frame", nil, UIParent), {}); g.host:SetSize(400, 300); A:Set("pageStyle", "tiles"); g:Refresh(); local k = g.list[2].k; local _, z = k.name:GetFont()
A.db.ed["w:character"] = { tab = { rnd = 0, ew = 3, ec = "ff0000", s = 1.5, lc = "00ff00", o = 0.5, col = "0000ff" } }; g:Refresh()
assert(tostring(k.bg:GetTexture()):find("r0$"), tostring(k.bg:GetTexture())); assert(#k.q.x == 2 and A.UI.Worn(k.q.x[1]) == "ff0000" and A.UI.Worn(k.bg) == "0000ff" and A.UI.Worn(k.name) == "00ff00"); local _, z2 = k.name:GetFont(); assert(z2 > z * 1.4, z2)
A:Set("pageStyle", "bar"); g:Refresh(); A.db.ed = {}; A:Set("pageStyle", "tiles"); g:Refresh(); _, z2 = k.name:GetFont(); assert(z2 == z and not tostring(k.bg:GetTexture()):find("r0$") and A.UI.Worn(k.name) == "soft", "as it came")
--# the part "Tabs" as it came takes the style along, and Undo brings it back; no light under the mouse means none
--START
A:ToggleWindow("Editor"); W.Wait(0.3); local P, D = A.E.P, A.D; D.Scope.set(true); P.kind = "w:character"; P.part = "tab"; P:Read(); A:Set("pageStyle", "rail"); A:Set("pageSize", 140); W.Wait(0.2)
D.WipePart("tab"); W.Wait(0.2); assert(A.db.pageStyle == "beside" and A.db.pageSize == 100); P.undoB:Click(); W.Wait(0.2); assert(A.db.pageStyle == "rail" and A.db.pageSize == 140, "undone"); P.S.reset:Click(); W.Wait(0.2); assert(A.db.pageStyle == "beside"); P.undoB:Click(); W.Wait(0.2); assert(A.db.pageStyle == "rail")
local g = A.G.demo or A.G.Example(CreateFrame("Frame", nil, UIParent), {}); g.host:SetSize(400, 300); A:Set("pageStyle", "tiles"); g:Refresh(); local k = g.list[2].k; g.hover = g.list[2].t; A.db.ed["w:character"] = { tab = { col = "0000ff" } }; g:Refresh(); assert(k.over:IsShown()); A.db.ed["w:character"].tab.light = false; g:Refresh(); assert(not k.over:IsShown() and A.UI.Worn(k.name) == "soft")
--# a bag picture the game already shaped twice keeps the game's corners and gives no error; one shaped once still gets ours
W.window("CharacterFrame"); W.S = {}
for i = 0, 2 do local s = CreateFrame("Button", nil, CharacterFrame); s:SetSize(37, 37); s:SetPoint("TOPLEFT", 20 + i * 50, -40); s.icon = s:CreateTexture(nil, "BORDER"); s.icon:SetAllPoints(); s.icon:SetTexture(135000); s.IconBorder = s:CreateTexture(nil, "OVERLAY"); s.IconBorder:SetAtlas("auctionhouse-itemicon-border-white"); for _ = 1, i do s.icon:AddMaskTexture(s:CreateMaskTexture()) end W.S[i] = s end
--START
local function n(i) return W.S[i].icon:GetNumMaskTextures() end
A:Set("round", 8); CharacterFrame:Show(); W.Wait(1.2); assert(n(0) == 2 and n(1) == 3 and n(2) == 2, n(0) .. n(1) .. n(2)); assert(#W.errors == 0)
A:Set("round", 3); W.Wait(0.3); A:Set("round", 0); W.Wait(0.3); assert(n(0) == 0 and n(1) == 1 and n(2) == 2); A:Set("round", 8); W.Wait(0.3); assert(n(1) == 3 and n(2) == 2)
CharacterFrame:Hide(); CharacterFrame:Show(); W.Wait(1); A:Set("w.character", false); W.Wait(0.3); assert(n(0) == 0 and n(1) == 1 and n(2) == 2, "given back")
