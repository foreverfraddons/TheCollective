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
local ids, groups, n = {}, {}, 0; for _, q in ipairs(A.B.GROUPS) do groups[q] = true end for _, w in ipairs(A.B.WINDOWS) do assert(not ids[w[1]], w[1]); ids[w[1]] = true; assert(groups[w[4]], w[4]); n = n + 1 end; local t = 0; for _, o in ipairs(A.cfg.pages[1]) do if o[1] == "toggle" then t = t + 1 end end assert(t == n and n > 50, t .. " " .. n)
--# windows the game places itself are left alone; a big map is not dragged to the small one's place; switched off = back home
W.window("StaticPopup1"); W.window("WorldMapFrame"); W.window("GossipFrame")
--START
local V, w, g = A.V, WorldMapFrame, GossipFrame; W.Wait(0.1); assert(not V.grips.StaticPopup1); w:Show(); g:Show(); local h = V.grips.WorldMapFrame
W.cursor = { 500, 500 }; h:GetScript("OnDragStart")(h); W.cursor = { 560, 500 }; W.Wait(0.1); h:GetScript("OnDragStop")(h); w.IsMaximized = function() return true end
w:ClearAllPoints(); w:SetPoint("TOP", UIParent, "TOP", 0, 0); local x = A.Spot(w); assert(math.abs(x) < 1, "the big map stays " .. x); w.IsMaximized = nil
local h2, x0 = V.grips.GossipFrame, A.Spot(g); W.cursor = { 500, 500 }; h2:GetScript("OnDragStart")(h2); W.cursor = { 580, 500 }; W.Wait(0.1); h2:GetScript("OnDragStop")(h2); local x1 = A.Spot(g); assert(math.abs(x1 - x0 - 80) < 1)
g:ClearAllPoints(); g:SetPoint("TOPLEFT", UIParent, "CENTER", 0, 50); g:SetPoint("BOTTOMRIGHT", UIParent, "CENTER", 200, -50); assert(#V.home.GossipFrame == 2, "both anchors noted"); x1 = A.Spot(g)
A:Set("move", false); W.Wait(0.1); local x2 = A.Spot(g); assert(math.abs(x2 - 100) < 1, "home again " .. x2); assert(#A.db.at.GossipFrame == 2, "place kept for later")
