-- Good Habits: settings. The switches can be read as a list, as tiles or as sentences.
local _, A = ...
local U, H = A.UI, A.H
local defaults = { h = {}, keep = 0, guildBank = false, stock = {}, view = "moment", feedLook = "receipt", feedRows = 5, feedStay = 12, feedFoot = true, fishKey = "", fishBtn = false, courtKey = "", courtBtn = true, courtSee = true, giveBetter = false, court = { size = 44, font = 13, words = "right", w = 190, h = 24 }, giveExtra = {}, healSpell = 0, healAt = 50, noPvp = true, thankHow = "THANK", crossSize = 26, crossThick = 2, crossColour = "e0a87f", crossFight = true,
  textSize = 18, inviteGuild = false }
for _, h in ipairs(H.list) do defaults.h[h.id] = false end
local LOOKS = { { "receipt", "Receipt" }, { "tags", "Tags" }, { "plain", "Plain text" } }
local looks = {}
for _, l in ipairs({ { "receipt", "Receipt", "One slip of paper for the loot feed, what you make an hour at the foot." }, { "tags", "Tags", "Every item on a small tag of its own." }, { "plain", "Plain text", "Only words, nothing behind them." } }) do
  looks[#looks + 1] = { id = l[1], name = l[2], about = l[3], values = { feedLook = l[1], feedFoot = l[1] ~= "plain" } }
end
local function flip(id) A:Set("h." .. id, not A.db.h[id]) end

-- a button that takes the next key you press for a setting
local waitKey
local function keyButton(parent, path, w, title, hint)
  local b
  b = U.Button(parent, "", w, function() local o = waitKey; waitKey = nil; if o then o:EnableKeyboard(false); o:Read() end waitKey = b; b.text:SetText("Press a key"); b:EnableKeyboard(true) end, 24)
  b:EnableKeyboard(false); b.path = path
  b:SetScript("OnKeyDown", function(_, key)
    if waitKey ~= b or key:match("^[LR]?SHIFT$") or key:match("^[LR]?CTRL$") or key:match("^[LR]?ALT$") then return end
    waitKey = nil; b:EnableKeyboard(false)
    if key == "ESCAPE" then key = "" else key = (IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. key end
    b.take(key)
  end)
  function b.take(key) if b.before then b.before() end A:Set(path, key); b:Read(); if b.after then b.after() end end
  -- (the wheel button and the side buttons of a mouse count as keys too)
  b:SetScript("OnMouseDown", function(_, m)
    local n = tostring(m):match("^Button(%d+)$") or m == "MiddleButton" and "3"; if waitKey ~= b or not n then return end
    waitKey = nil; b:EnableKeyboard(false)
    b.take((IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. "BUTTON" .. n)
  end)
  b:SetScript("OnHide", function() if waitKey == b then waitKey = nil end b:EnableKeyboard(false) end)
  function b:Read() if waitKey ~= b then local k = A:Get(path); b.text:SetText(k ~= "" and "Key: " .. k or "Set a key") end end
  U.Hint(b, title, hint)
  return b
end
local FISHKEY = { "fishKey", "Fishing key", "Click, then press the key. Escape takes it off. Outside a fight this key fishes instead of what it does now." }
local COURTKEY = { "courtKey", "Courtesy key", "Click, then press the key, or the wheel or a side button of your mouse with the pointer on this. Escape takes it off. It only does this while there is somebody to buff; the rest of the time it is your normal key." }
local function keyRow(o) return function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(o[2]); local b = keyButton(row, o[1], 150, o[2], o[3]); b:SetPoint("RIGHT", -14, 0); return b end end
-- what stands right under a habit that is on: its key, and a button on your screen
local UNDER = { fish = { FISHKEY, "fishBtn" }, giveBuff = { COURTKEY, "courtBtn" }, buffBack = { COURTKEY, "courtBtn" } }
-- ---------------------------------------------------------------- the three ways to read the switches
local ORDER, IN = {}, {}
for _, h in ipairs(H.list) do if not IN[h.moment] then IN[h.moment] = {}; ORDER[#ORDER + 1] = h.moment end table.insert(IN[h.moment], h) end
-- what belongs to a habit, as words in a sentence: { before, { path, choices } , after }
local THANKS = { { "THANK", "thank" }, { "BOW", "bow to" }, { "SALUTE", "salute" }, { "CHEER", "cheer at" }, { "WAVE", "wave at" }, { "HUG", "hug" } }
local SAY = {
  repair = { "When I open a vendor, repair my gear with ", { "guildBank", { { false, "my own gold" }, { true, "the guild bank" } } }, "." }, restock = { "At a vendor, buy what is on my list until I have enough." },
  fast = { "When I loot, take everything at once." }, feed = { "Show what came in as ", { "feedLook", { { "receipt", "a receipt" }, { "tags", "tags" }, { "plain", "plain text" } } }, "." },
  coin = { "When a quest lets me choose, put a coin on what sells best." }, fish = { "Use one key for the rod, the cast and the catch." },
  cross = { "Put a crosshair on me ", { "crossFight", { { true, "in a fight" }, { false, "always" } } }, "." }, text = { "In a fight, show what hits me and what heals me." },
  giveBuff = { "Show a button when somebody walks by without my buff." }, buffBack = { "Put who buffs me first on that button." }, heal = { "Let me heal strangers who are badly hurt with one click." },
  thank = { "When a stranger buffs me, ", { "thankHow", THANKS }, " them." },
  invite = { "Join a group by itself when ", { "inviteGuild", { { false, "a friend" }, { true, "a friend or guildmate" } } }, " asks." },
  zones = { "Keep the big zone names off my screen." }, red = { "Keep the red error lines off my screen." }, photo = { "Take a picture when I level up." },
}
local function views(row)
  local r = { tiles = {}, says = {}, items = {}, heads = {} }
  local function item(i, h)
    local x = CreateFrame("Frame", nil, row); x:SetHeight(48)
    x.t = U.Text(x, 13); x.t:SetPoint("TOPLEFT", 14, -8); x.t:SetText(h.name)
    x.a = U.Text(x, 11, "soft"); x.a:SetPoint("TOPLEFT", x.t, "BOTTOMLEFT", 0, -2); x.a:SetPoint("RIGHT", -70, 0); x.a:SetWordWrap(false); x.a:SetText(h.about)
    x.c = U.Check(x, function() return A.db.h[h.id] end, function(v) A:Set("h." .. h.id, v) end); x.c:SetPoint("RIGHT", -14, 0)
    U.Hint(x, h.name, h.about); x:EnableMouse(true)
    local q = UNDER[h.id]
    if q then
      x.more = CreateFrame("Frame", nil, x); x.more:SetPoint("TOPLEFT", 14, -44); x.more:SetPoint("RIGHT", -14, 0); x.more:SetHeight(30)
      x.key = keyButton(x.more, q[1][1], 150, q[1][2], q[1][3]); x.key:SetPoint("LEFT")
      x.btn = U.Check(x.more, function() return A.db[q[2]] end, function(v) A:Set(q[2], v) end); x.btn:SetPoint("LEFT", x.key, "RIGHT", 16, 0); local bt = U.Text(x.more, 12); bt:SetPoint("LEFT", x.btn, "RIGHT", 8, 0); bt:SetText("Button on my screen")
      x.mv = U.Button(x.more, "Move it", 80, function() if A.hub.startArrange then A.hub.startArrange() else A:Arrange(true) end end, 24); x.mv:SetPoint("LEFT", bt, "RIGHT", 14, 0)
    end
    r.items[i] = x
  end
  local function tile(i, h)
    local b = U.Button(row, "", 10, function() flip(h.id) end)
    b.text:ClearAllPoints(); b.text:SetPoint("TOPLEFT", 12, -10); b.text:SetPoint("RIGHT", -26, 0); b.text:SetText(h.name)
    b.a = U.Text(b, 11, "soft"); b.a:SetPoint("TOPLEFT", 12, -30); b.a:SetPoint("BOTTOMRIGHT", -10, 6); b.a:SetJustifyV("TOP"); b.a:SetText(h.about)
    b.dot = U.Pic(b, "tick", 14, "good"); b.dot:SetPoint("TOPRIGHT", -9, -9)
    r.tiles[i] = b
  end
  local function say(i, h)
    local x = CreateFrame("Frame", nil, row); x:SetHeight(32); x.bits = {}
    x.c = U.Check(x, function() return A.db.h[h.id] end, function(v) A:Set("h." .. h.id, v) end); x.c:SetPoint("LEFT", 14, 0)
    local after = x.c
    for n, s in ipairs(SAY[h.id]) do
      local b
      if type(s) == "string" then b = U.Text(x, 13); b:SetText(s)
      else
        b = CreateFrame("Button", nil, x); b.t = U.Text(b, 13, "accent"); b.t:SetPoint("LEFT")
        local ul = U.Flat(b, "accent", 0.6); ul:SetPoint("BOTTOMLEFT", 0, 2); ul:SetPoint("BOTTOMRIGHT", 0, 2); ul:SetHeight(1)
        function b:Read() for _, c in ipairs(s[2]) do if c[1] == A:Get(s[1]) then b.t:SetText(c[2]) end end b:SetSize(math.max(b.t:GetStringWidth(), 20), 20) end
        b:SetScript("OnClick", function() U.Menu(b, s[2], A:Get(s[1]), function(v) A:Set(s[1], v); b:Read() end) end)
      end
      b:SetPoint("LEFT", after, "RIGHT", n == 1 and 12 or 0, 0)
      after = b; x.bits[n] = b
    end
    r.says[i] = x
  end
  for i, h in ipairs(H.list) do item(i, h); tile(i, h); say(i, h) end
  for i, m in ipairs(ORDER) do local t = U.Text(row, 14, "accent", true); t:SetText(m); r.heads[i] = t end
  function r:Read()
    local v, w, y, n = A.db.view, math.max(row:GetWidth() or 0, 300), 0, 0
    for i, m in ipairs(ORDER) do
      r.heads[i]:SetShown(v == "moment")
      if v == "moment" then r.heads[i]:ClearAllPoints(); r.heads[i]:SetPoint("TOPLEFT", 14, -y - 12); y = y + 34 end
      for _, h in ipairs(IN[m]) do
        n = n + 1
        local i2; for k, q in ipairs(H.list) do if q == h then i2 = k end end
        local a, b, c = r.items[i2], r.tiles[i2], r.says[i2]
        a:SetShown(v == "moment"); b:SetShown(v == "tiles"); c:SetShown(v == "say")
        if v == "moment" then a:ClearAllPoints(); a:SetPoint("TOPLEFT", 0, -y); a:SetPoint("RIGHT"); a.c:Read(); local open = a.more and A.db.h[h.id]; if a.more then a.more:SetShown(open); a.key:Read(); a.btn:Read(); a.mv:SetShown(A.db[UNDER[h.id][2]]) end a.c:ClearAllPoints(); a.c:SetPoint("TOPRIGHT", -14, -14); a:SetHeight(open and 80 or 48); y = y + (open and 82 or 48)
        elseif v == "tiles" then
          local cw = (w - 28 - 16) / 3
          b:SetSize(cw, 78); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 14 + ((n - 1) % 3) * (cw + 8), -8 - math.floor((n - 1) / 3) * 86); b:Mark(A.db.h[h.id]); b.dot:SetShown(A.db.h[h.id]); y = 8 + math.ceil(n / 3) * 86
        else c:ClearAllPoints(); c:SetPoint("TOPLEFT", 0, -y - 4); c:SetPoint("RIGHT"); c.c:Read(); for _, q in ipairs(c.bits) do if q.Read then q:Read() end end y = y + 34 end
      end
    end
    r.h = y + 8
  end
  function r:Height() r:Read(); return r.h end
  return r
end

-- ---------------------------------------------------------------- the shopping list
local function stockList(row)
  local r = { l = {} }
  local e = U.Edit(row, 260, "Item number, or shift-click an item here"); e:SetPoint("TOPLEFT", 14, -6)
  local add = U.Button(row, "Add", 70, function()
    local id = tonumber(e.box:GetText():match("item:(%d+)") or e.box:GetText())
    if id and C_Item.GetItemInfoInstant(id) then A.db.stock[id] = A.db.stock[id] or 20; e.box:SetText(""); e.box:ClearFocus(); A:Changed("stock") else A:Print("that isn't an item number.") end
  end); add:SetPoint("LEFT", e, "RIGHT", 8, 0)
  e.box:SetScript("OnReceiveDrag", function() local kind, id = GetCursorInfo(); if kind == "item" then e.box:SetText(tostring(id)); ClearCursor() end end)
  if rawget(_G, "ChatFrameUtil") and ChatFrameUtil.InsertLink then hooksecurefunc(ChatFrameUtil, "InsertLink", function(link) if link and e.box:IsVisible() and e.box:HasFocus() then e.box:SetText(link:match("item:%d+") or "") end end) end
  function r:Read()
    local ids = {}
    for id in pairs(A.db.stock) do ids[#ids + 1] = id end
    table.sort(ids)
    for i, id in ipairs(ids) do
      local x = r.l[i]
      if not x then
        x = CreateFrame("Frame", nil, row); x:SetHeight(32)
        x.icon = U.Icon(x, 22); x.icon:SetPoint("LEFT", 14, 0); x.name = U.NameText(x, 13); x.name:SetPoint("LEFT", x.icon, "RIGHT", 8, 0)
        x.no = U.Button(x, "", 26, function() A.db.stock[x.id] = nil; A:Changed("stock") end); x.no:SetPoint("RIGHT", -14, 0); U.Pic(x.no, "cross", 10, "button"):SetPoint("CENTER")
        x.n = U.Slider(x, 230, 1, 400, 1, function() return A.db.stock[x.id] or 1 end, function(v) if x.id then A.db.stock[x.id] = v end end); x.n:SetPoint("RIGHT", x.no, "LEFT", -10, 0)
        r.l[i] = x
      end
      x.id = nil; x.id = id
      x.icon:SetTexture(C_Item.GetItemIconByID(id)); x.name:SetText(C_Item.GetItemNameByID(id) or ("Item " .. id)); x.n:Read()
      x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -38 - (i - 1) * 34); x:SetPoint("RIGHT"); x:Show()
    end
    for i = #ids + 1, #r.l do r.l[i]:Hide() end
    r.h = 44 + #ids * 34
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function on(id) return function() return A.db.h[id] end end
local function gives() return A.db.h.giveBuff or A.db.h.buffBack end
local function kind() return gives() or A.db.h.heal end
local THANKS2 = { { "THANK", "Thank" }, { "BOW", "Bow" }, { "SALUTE", "Salute" }, { "CHEER", "Cheer" }, { "WAVE", "Wave" }, { "HUG", "Hug" } }
local COURTESY = {}; for _, h in ipairs(H.list) do COURTESY[h.id] = h.name end
local pages = {
  { name = "Habits", { "choice", "view", "Show them as", { { "moment", "A list, by moment" }, { "tiles", "Tiles" }, { "say", "Sentences" } } }, { "custom", 400, views },
    { "button", function() for _, h in ipairs(H.list) do A.db.h[h.id] = false end A:Changed("h") end, "Everything off, as on the first day", "Switch all off" } },
  { name = "QoL", { "text", "Only what belongs to the habits you use shows here.", show = function() for _, v in pairs(A.db.h) do if v then return false end end return true end },
    { "head", "At a vendor", show = function() return A.db.h.repair or A.db.h.restock end },
    { "slider", "keep", "Always keep this much gold", 0, 500, 5, function(v) return v .. " g" end, show = function() return A.db.h.repair or A.db.h.restock end },
    { "toggle", "guildBank", "Let the guild bank pay for repairs", show = on("repair") },
    { "head", "What to restock", show = on("restock") }, { "custom", 50, stockList, show = on("restock") },
    { "head", "Loot feed", show = on("feed") }, { "choice", "feedLook", "Look", LOOKS, show = on("feed") }, { "slider", "feedRows", "Lines at most", 2, 8, 1, show = on("feed") }, { "slider", "feedStay", "A line stays", 4, 60, 1, function(v) return v .. " s" end, show = on("feed") },
    { "toggle", "feedFoot", "What you make an hour", show = on("feed") },
    { "head", "Fishing", show = on("fish") }, { "custom", 40, keyRow(FISHKEY), show = on("fish") }, { "toggle", "fishBtn", "Fishing button on my screen", hint = "Rod on and cast. Reel in with the key, or on the bobber.", show = on("fish") },
    { "head", "In a fight", show = function() return A.db.h.cross or A.db.h.text end }, { "toggle", "crossFight", "Crosshair only in a fight", show = on("cross") }, { "slider", "crossSize", "Crosshair size", 8, 80, 2, show = on("cross") }, { "slider", "crossThick", "Crosshair thickness", 1, 8, 1, show = on("cross") }, { "colour", "crossColour", "Crosshair colour", show = on("cross") },
    { "slider", "textSize", "Combat text size", 12, 36, 1, show = on("text") },
    { "head", "Friends", show = on("invite") }, { "toggle", "inviteGuild", "Guildmates count as friends", show = on("invite") } },
  { name = "Courtesies", { "text", "Small kindnesses for the people you meet. Nothing here happens in a fight." },
    { "toggle", "h.giveBuff", COURTESY.giveBuff }, { "toggle", "h.buffBack", COURTESY.buffBack }, { "toggle", "h.heal", COURTESY.heal }, { "toggle", "h.thank", COURTESY.thank },
    { "head", "The button and what it gives", show = gives }, { "text", function() local g, o = A.N.Gives(), {}; for _, x in ipairs(g) do o[#o + 1] = C_Spell.GetSpellName(x[1]) end return #o > 0 and "You give: " .. table.concat(o, ", ") .. "." or "Your class starts with no buff for others. Add a spell below if you have one." end, show = gives },
    { "custom", 40, keyRow(COURTKEY), show = gives }, { "toggle", "courtBtn", "Courtesy button on my screen", hint = "Off: only the key does it.", show = gives },
    { "toggle", "giveBetter", "Also replace a lower rank", hint = "Off: whoever has the buff, in any rank, is left alone.", show = gives },
    { "edit", function(v) local i = C_Spell.GetSpellInfo(tonumber(v) or v); if i then table.insert(A.db.giveExtra, i.spellID); A.N.Forget(); A:Changed("giveExtra") else A:Print("you don't know a spell with that name.") end end, "Another spell to give", "Name, then Enter", show = gives }, { "button", function() wipe(A.db.giveExtra); A:Changed("giveExtra") end, "Forget the spells you added", "Forget", show = function() return gives() and #A.db.giveExtra > 0 end },
    { "head", "Healing", show = on("heal") }, { "text", function() local id = A.N.Healing(); return id and "Heals with " .. C_Spell.GetSpellName(id) .. "." or "Your class has no heal for others." end, show = on("heal") }, { "slider", "healAt", "Heal strangers under", 10, 90, 5, function(v) return v .. "%" end, show = on("heal") },
    { "edit", function(v) local i = C_Spell.GetSpellInfo(tonumber(v) or v); if i then A:Set("healSpell", i.spellID) else A:Print("you don't know a spell with that name.") end end, "Heal with another spell", "Name, then Enter", show = on("heal") },
    { "head", "How", show = function() return kind() or A.db.h.thank end }, { "toggle", "noPvp", "Leave people alone who are flagged for PvP", hint = "Helping them would flag you as well.", show = kind }, { "choice", "thankHow", "Say thanks with", THANKS2, show = on("thank") },
    { "toggle", "courtSee", "Show the names of friendly players as name bars", hint = "The game lets an addon see only people whose names it draws that way. It is put back when you switch the habit off. Without it only your target and whom you point at count.", show = function() return A.db.h.giveBuff or A.db.h.heal end } },
}
local function preview(box)
  local p = U.Panel(box, "bg", "line", 0.88); p:SetSize(240, 118); p:SetPoint("RIGHT", -40, 0)
  p.r = {}
  for i, e in ipairs({ { "Cinderwake Blade", 135349, "a94bf2" }, { "Silk Cloth  |cffa6a6a6x7|r", 132905, "ffffff" }, { "1|cfff0c060g|r 24|cffc7c7cfs|r", 133784, "f0c060" }, { "Fishing 214", nil, "9fe08f" } }) do
    local x = H.Row(p); x.e = e; x.text:SetText(e[1]); x.text:SetTextColor(U.Hex(e[3])); if e[2] then x.icon:SetTexture(e[2]) end p.r[i] = x
  end
  p.foot = U.WorldText(p, 12, "gold"); p.foot:SetPoint("BOTTOMRIGHT", -8, 6); p.foot:SetText("31|cfff0c060g|r |cffa6a6a6an hour|r")
  local list = U.Text(box, 13); list:SetPoint("TOPLEFT", 20, -16); list:SetPoint("BOTTOM", 0, 10); list:SetWidth(380); list:SetJustifyV("TOP")
  local h, v = U.Flat(box, "accent", 0.8, "OVERLAY"), U.Flat(box, "accent", 0.8, "OVERLAY"); h:SetPoint("CENTER", 60, 0); v:SetPoint("CENTER", 60, 0)
  return function()
    local d = A.db
    local look = d.feedLook
    p:SetShown(d.h.feed); p.bg:SetShown(look == "receipt"); p.edge:SetShown(look == "receipt"); p.foot:SetShown(d.feedFoot)
    for i, x in ipairs(p.r) do x:ClearAllPoints(); x:SetPoint("TOPLEFT", 6, -6 - (i - 1) * (look == "tags" and 24 or 21)); x.bg:SetShown(look == "tags"); x.icon:SetShown(x.e[2] ~= nil and look ~= "plain"); x.text:ClearAllPoints(); x.text:SetPoint("LEFT", x.e[2] and look ~= "plain" and 24 or 4, 0) end
    local o = {}
    for _, q in ipairs(H.list) do if d.h[q.id] then o[#o + 1] = q.name end end
    if #o > 6 then local n = #o - 5; for i = #o, 6, -1 do o[i] = nil end o[6] = "|cffa6a6a6and " .. n .. " more|r" end
    list:SetText(#o == 0 and "|cffa6a6a6Nothing is on yet. Pick what you like below.|r" or "|cffe0a87fYour habits|r\n" .. table.concat(o, "\n"))
    h:SetShown(d.h.cross); v:SetShown(d.h.cross); h:SetSize(d.crossSize, d.crossThick); v:SetSize(d.crossThick, d.crossSize); U.Wear(h, d.crossColour, 0.8); U.Wear(v, d.crossColour, 0.8)
  end
end
function A.OnRefresh() H.Sync(true); H.Cross(); H.FeedDraw(); if H.on.fish then A:Safe("fish", H.SetKey) end A.N.Refresh() end
function A.OnOff() H.Sync(false) end
function A.OnArrange(on) A.N.Refresh(); if on and A.db.h.feed then H.Add("Silk Cloth", 132905, "ffffff", "x1", 7); H.Add("Cinderwake Blade", 135349, "a94bf2", "x2", 1) end H.FeedDraw() end
local WORDS = { { "right", "Right of it" }, { "left", "Left of it" }, { "under", "Under it" }, { "none", "None" } }
-- the courtesy button and a row of somebody hurt, in the editor and in the layout
local COURT = { { "key", function(row, w) return keyButton(row, COURTKEY[1], w, COURTKEY[2], COURTKEY[3]) end, "Key" }, { "slider", "court.size", "Size of the button", 24, 96, 1 }, { "slider", "court.font", "Letters", 9, 24, 1 }, { "choice", "court.words", "Name and reason", WORDS }, { "toggle", "courtBtn", "Show the button", hint = "Off: only the key does it." }, { "toggle", "courtSee", "See people by their name bars" }, { "slider", "court.w", "Width of a row", 90, 400, 2, show = function() return A.db.h.heal end }, { "slider", "court.h", "Height of a row", 16, 48, 1, show = function() return A.db.h.heal end } }
local HURT = { { "slider", "court.w", "Width", 90, 400, 2 }, { "slider", "court.h", "Height", 16, 48, 1 }, { "slider", "healAt", "Heal strangers under", 10, 90, 5, function(v) return v .. "%" end } }
local function own(k) return k == "courtesy" and COURT or k == "hurt" and HURT or nil end
local editor = { grip = function(k, id) if id ~= "*" then return end if k == "courtesy" then return { w = "court.size", h = "court.size" } elseif k == "hurt" then return { w = "court.w", h = "court.h" } end end, part = function(k) return own(k) end, parts = function(k) return k == "line" and { icon = { "feedLook" }, text = { "feedLook", "feedStay", "feedRows" } } or {} end, kinds = { { "line", "A line of the loot feed" }, { "courtesy", "Courtesy button" }, { "hurt", "Somebody hurt" } }, make = function(h, k) if k ~= "line" then return A.N.Make(h, k) end local x = H.Row(h); x:SetPoint("CENTER"); return x end, size = function(k) local c = A.db.court; if k == "courtesy" then return c.size + 8 + c.font * 10.5, c.size + 30 elseif k == "hurt" then return c.w, c.h end return 228, 22 end,
  draw = function(x, k) if k ~= "line" then return A.N.Draw(x, k) end x.icon:SetTexture(135349); x.icon:SetShown(A.db.feedLook ~= "plain"); x.text:SetText("Cinderwake Blade"); x.text:SetTextColor(U.Hex("a94bf2")); x.text:ClearAllPoints(); x.text:SetPoint("LEFT", A.db.feedLook ~= "plain" and 24 or 4, 0); x.bg:SetShown(A.db.feedLook == "tags"); A:Fit(x, "line") end,
  rows = function(k) return own(k) or { { "toggle", "h.feed", "Show what came in" }, { "toggle", "feedFoot", "What you make an hour" } } end }
A:Setup({ editor = editor, name = "Good Habits", slug = "goodhabits", rev = 10, version = "0.4.6", mine = { ["h.restock"] = true, stock = true, keep = true, fishKey = true, courtKey = true }, slash = { "habits", "goodhabits" }, defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 134, open = { stock = true, giveExtra = true }, check = function(db) local c = db.court; for n, q in pairs({ size = { 24, 96, 44 }, font = { 9, 24, 13 }, w = { 90, 400, 190 }, h = { 16, 48, 24 } }) do c[n] = type(c[n]) == "number" and c[n] == c[n] and A.Clamp(c[n], q[1], q[2]) or q[3] end if not ({ right = 1, left = 1, under = 1, none = 1 })[c.words] then c.words = "right" end for i = #db.giveExtra, 1, -1 do local v = db.giveExtra[i]; if type(v) ~= "number" or v < 1 or v > 2147483647 or v ~= math.floor(v) or i > 10 then table.remove(db.giveExtra, i) end end if db.healSpell < 0 or db.healSpell > 2147483647 or db.healSpell ~= math.floor(db.healSpell) then db.healSpell = 0 end db.thankHow = tostring(db.thankHow):match("^%u+$") or "THANK" end })
