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
