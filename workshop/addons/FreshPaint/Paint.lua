-- The brush. A game window keeps every part, place and button it has: its pictures become see-through and ours lie behind.
-- Never: moving, sizing, showing, hiding, pressing, or writing into a game frame. What we know about a frame sits in our own table.
local _, A = ...
local U = A.UI
local B = { known = setmetatable({}, { __mode = "k" }) }
A.B = B
-- id, name, frames, group. frames load late sometimes: then the window gets its paint the moment the game loads it.
-- The list is made from the game's own interface files (tools/windows.py), without what Forever does not have (garrisons, covenants, pet battles ...).
-- careful = holds buttons the game protects; new = joined the list in 0.2.0: starts switched off.
B.GROUPS = { "You", "Trade", "Quests and people", "Crafts", "Groups and battle", "The game", "Bags and bank", "Other" }
B.WINDOWS = {
  { "character", "Character", { "CharacterFrame", "PaperDollFrame", "ReputationFrame", "SkillsFrame", "TokenFrame", "PVPRankFrame" }, "You" }, { "spells", "Spells and talents", { "PlayerSpellsFrame", "HeroTalentsSelectionDialog", "ClassTalentLoadoutCreateDialog", "ClassTalentLoadoutEditDialog", "ClassTalentLoadoutImportDialog" }, "You", careful = true, paper = true }, { "dress", "Dressing room", { "DressUpFrame" }, "You" }, { "inspect", "Inspecting", { "InspectFrame" }, "You" },
  { "currency", "Moving currency", { "CurrencyTransferMenu" }, "You", new = true }, { "legacy", "Legacy", { "LegacySystemFrame", "GenericTraitFrame" }, "You", new = true }, { "transmog", "Transmogrifier", { "TransmogFrame", "WardrobeCustomSetEditFrame" }, "You", new = true }, { "collections", "Collections", { "CollectionsJournal" }, "You", new = true }, { "achieve", "Achievements", { "AchievementFrame" }, "You", new = true }, { "stable", "Pet stable", { "PetStableFrame" }, "You", new = true },
  { "merchant", "Vendor", { "MerchantFrame" }, "Trade" }, { "mail", "Mail", { "MailFrame", "OpenMailFrame", "InboxFrame", "SendMailFrame" }, "Trade" }, { "trade", "Trading", { "TradeFrame" }, "Trade" }, { "auction", "Auction house", { "AuctionHouseFrame" }, "Trade", careful = true }, { "loot", "Loot", { "LootFrame" }, "Trade" },
  { "rolls", "Loot rolls", { "GroupLootFrame1", "GroupLootFrame2", "GroupLootFrame3", "GroupLootFrame4" }, "Trade", new = true }, { "lootlog", "Loot history", { "GroupLootHistoryFrame" }, "Trade", new = true }, { "blackmarket", "Black market", { "BlackMarketFrame" }, "Trade", new = true },
  { "quest", "Quest text", { "QuestFrame", "QuestFrameGreetingPanel", "QuestFrameDetailPanel", "QuestFrameProgressPanel", "QuestFrameRewardPanel" }, "Quests and people", paper = true }, { "questlog", "Quest details", { "QuestLogPopupDetailFrame" }, "Quests and people", paper = true, new = true }, { "map", "World map and quest log", { "WorldMapFrame" }, "Quests and people", paper = true, new = true, big = true }, { "gossip", "Talking to people", { "GossipFrame" }, "Quests and people", paper = true }, { "book", "Books and letters", { "ItemTextFrame" }, "Quests and people", paper = true },
  { "talking", "Talking head", { "TalkingHeadFrame" }, "Quests and people", new = true }, { "social", "Friends", { "FriendsFrame", "SocialUIFrame", "BattleNetInviteFrame", "AddFriendFrame", "FriendsFriendsFrame", "RecruitAFriendRecruitmentFrame" }, "Quests and people", careful = true }, { "guild", "Guild and communities", { "CommunitiesFrame", "CommunitiesSettingsDialog", "CommunitiesAvatarPickerDialog", "CommunitiesTicketManagerDialog", "CommunitiesGuildTextEditFrame", "CommunitiesGuildLogFrame", "CommunitiesGuildNewsFiltersFrame" }, "Quests and people", careful = true }, { "guildtools", "Guild ranks, name and charter", { "GuildControlUI", "GuildRenameFrame", "GuildRegistrarFrame", "PetitionFrame", "GuildInviteFrame" }, "Quests and people", careful = true, new = true }, { "tabard", "Tabard designer", { "TabardFrame" }, "Quests and people", new = true }, { "channels", "Chat channels", { "ChannelFrame", "CreateChannelPopup" }, "Quests and people", new = true }, { "choice", "Making a choice", { "PlayerChoiceFrame" }, "Quests and people", new = true },
  { "crafts", "Professions", { "ProfessionsFrame", "InspectRecipeFrame" }, "Crafts", careful = true }, { "orders", "Crafting orders", { "ProfessionsCustomerOrdersFrame" }, "Crafts", new = true }, { "trainer", "Trainers", { "ClassTrainerFrame" }, "Crafts" }, { "flight", "Flight map", { "FlightMapFrame", "TaxiFrame" }, "Crafts", paper = true }, { "sockets", "Sockets", { "ItemSocketingFrame" }, "Crafts", new = true }, { "upgrade", "Improving items", { "ItemUpgradeFrame", "ItemInteractionFrame" }, "Crafts", new = true }, { "digging", "Archaeology", { "ArchaeologyFrame" }, "Crafts", new = true },
  { "finder", "Group finder", { "LFGParentFrame" }, "Groups and battle", careful = true, new = true }, { "ready", "Ready and role questions", { "LFGInvitePopup", "PVPReadyPopup", "PVPReadyDialog", "PVPRoleCheckPopup", "PVPFramePopup", "RolePollPopup", "QuickJoinRoleSelectionFrame" }, "Groups and battle", careful = true, new = true }, { "raid", "Raid", { "RaidParentFrame" }, "Groups and battle", careful = true, new = true }, { "score", "Battleground score", { "PVPMatchScoreboard", "PVPMatchResults" }, "Groups and battle", new = true }, { "zonemap", "Battlefield map", { "BattlefieldMapFrame" }, "Groups and battle", paper = true, new = true }, { "recap", "How you died", { "DeathRecapFrame" }, "Groups and battle", new = true },
  { "menu", "Game menu", { "GameMenuFrame" }, "The game", careful = true }, { "options", "Options", { "SettingsPanel" }, "The game", careful = true, new = true }, { "addons", "Addon list", { "AddonList", "AddonDialog" }, "The game", new = true }, { "macros", "Macros", { "MacroFrame" }, "The game", careful = true, new = true }, { "keys", "Click casting and quick keys", { "ClickBindingFrame", "QuickKeybindFrame" }, "The game", careful = true, new = true }, { "editmode", "Edit mode", { "EditModeManagerFrame", "EditModeSystemSettingsDialog", "EditModeLayoutDialog", "EditModeImportLayoutDialog", "EditModeUnsavedChangesDialog" }, "The game", careful = true, new = true }, { "cooldowns", "Cooldown settings", { "CooldownViewerSettings", "CooldownViewerLayoutDialog", "CooldownViewerImportLayoutDialog" }, "The game", careful = true, new = true }, { "chatset", "Chat settings", { "ChatConfigFrame" }, "The game", careful = true, new = true }, { "colour", "Colour picker", { "ColorPickerFrame" }, "The game", new = true }, { "calendar", "Calendar", { "CalendarFrame" }, "The game", new = true }, { "clock", "Clock", { "TimeManagerFrame", "StopwatchFrame" }, "The game", new = true }, { "help", "Help", { "HelpFrame", "ReportCheatingDialog", "ReportFrame", "GuideFrame" }, "The game", new = true },
  { "popups", "Questions", { "StaticPopup1", "StaticPopup2", "StaticPopup3", "StaticPopup4" }, "The game", careful = true }, { "tips", "Tooltips", { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }, "The game", tip = true },
  { "bags", "Bags", { "ContainerFrameCombinedBags", "ContainerFrame1", "ContainerFrame2", "ContainerFrame3", "ContainerFrame4", "ContainerFrame5", "ContainerFrame6", "ContainerFrame7" }, "Bags and bank", careful = true, new = true }, { "bank", "Bank", { "BankFrame", "BankCleanUpConfirmationPopup" }, "Bags and bank", careful = true, new = true }, { "guildbank", "Guild bank", { "GuildBankFrame" }, "Bags and bank", new = true }, { "split", "Splitting a stack", { "StackSplitFrame" }, "Bags and bank", new = true },
}
-- ---------------------------------------------------------------- the paint
-- Nothing is ever written into the game's windows: their drawings are made see-through, ours lie in the same place, and switched off all of it comes back.
-- "map" windows hold a map or a book: that picture stays, only what is round it is ours.
local KEEP = { map = true, book = true, flight = true, zonemap = true }
local SKINS = {
  quiet = { back = 1, line = "line", lineA = 1, box = "panel", boxA = 1, press = "panel", pressA = 1, head = 1 },
  glass = { back = 0.74, line = "text", lineA = 0, box = "text", boxA = 0.07, press = "text", pressA = 0.13, head = 0.35 },
  gold = { back = 1, line = "a8843c", lineA = 1, box = "1b130d", boxA = 1, press = "1b130d", pressA = 1, head = 1, twice = true },
}
function B.Skin() return SKINS[A.db.skin] or SKINS.quiet end
-- drawings that are only there to look rich, by the names the game gives them
local ORNATE = { "^ui%-character%-info%-title", "^ui%-character%-info%-line", "^ui%-character%-info%-gearslot", "^ui%-character%-info%-general%-bg", "^ui%-character%-info%-stat%-", "^ui%-character%-info%-stattab$", "^ui%-character%-info%-scrollline", "^ui%-character%-info%-itemlevel", "^ui%-character%-info%-outfitcard$", "^common%-insideframe", "^common%-framedivider", "^_?ui%-frame", "^!?ui%-frame", "^_?uiframe", "frame%-metal", "nineslice", "^_?!?128%-", "^dialogbox", "^ui%-dialogbox", "background%-rock", "background%-marble", "innertoptile", "^questbg", "parchment", "^gossip.*bg", "^questlog.*background", "^spellbook%-background", "^talents%-background%-top", "woodenframe", "goldframe", "ornate" }
local FILES = { "ui%-background%-rock", "ui%-background%-marble", "dialogframe", "char%-paperdoll", "ui%-panel%-", "framegeneral", "questframe", "auctionframe%-", "ui%-frame", "common%-input%-border" }
local function shut(o) return type(o) ~= "table" or not o.GetObjectType or o.IsForbidden and o:IsForbidden() end
local function textAt(o, get) local ok, v = pcall(o[get], o); v = ok and A.Plain(v) or nil; return type(v) == "string" and v:lower() or nil end
local function ornate(t)
  local a = t.GetAtlas and textAt(t, "GetAtlas")
  if a then for _, p in ipairs(ORNATE) do if a:find(p) then return true end end return false end
  local f = t.GetTextureFilePath and textAt(t, "GetTextureFilePath") or textAt(t, "GetTexture"); if f then for _, p in ipairs(FILES) do if f:find(p) then return true end end end
  return false
end
-- everything we did to one window: st.old[region] = its strength before; st.ours = our own drawings; st.seen[frame] = done; st.words = letters we made light
function B.State(f) local s = B.known[f]; if not s then s = { old = {}, ours = {}, seen = {}, words = {}, again = {} }; B.known[f] = s end return s end
local function fade(st, r) if shut(r) or not r.SetAlpha or st.mine and st.mine[r] then return end if st.old[r] == nil then st.old[r] = A.Plain(r:GetAlpha(), 1) or 1 end r:SetAlpha(0) end
local function own(st, r, how) st.ours[#st.ours + 1] = r; st.mine = st.mine or {}; st.mine[r] = true; if how then st.again[#st.again + 1] = how; how() end return r end
-- a box of ours behind something: filled, with a thin line. how(fill, line) colours it, again whenever the settings change
local function box(st, f, l, t, r, b, how)
  local a, e = f:CreateTexture(nil, "BACKGROUND", nil, -7), f:CreateTexture(nil, "BORDER", nil, 7)
  for _, q in ipairs({ a, e }) do q:SetPoint("TOPLEFT", l or 0, -(t or 0)); q:SetPoint("BOTTOMRIGHT", -(r or 0), b or 0) end
  U.Shape(a, "r"); U.Shape(e, "e"); own(st, a); own(st, e, function() how(a, e) end)
  return a, e
end
local function press(a, e, on) local s = B.Skin(); U.Wear(a, on and "chosen" or s.press, on and 1 or s.pressA, "tint"); U.Wear(e, on and "accent" or s.line, on and 1 or s.lineA, "tint") end
-- the light under the mouse: in the layer the game itself shows then. (Not by scripts: the game writes over those on its menu buttons each time the menu opens.)
local function hover(f, st, a, e)
  local h, l = f:CreateTexture(nil, "HIGHLIGHT"), f:CreateTexture(nil, "HIGHLIGHT", nil, 1); h:SetAllPoints(a); l:SetAllPoints(e); U.Shape(h, "r"); U.Shape(l, "e")
  own(st, h, function() U.Wear(h, "accent", 0.16, "tint") end); own(st, l, function() U.Wear(l, "accent", 1, "tint") end); st.lights = (st.lights or 0) + 1
end
local function states(st, f) for _, g in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do local t = f[g] and f[g](f); if t then fade(st, t) end end end
local PART = { "Left", "Middle", "Right", "Center", "LeftActive", "MiddleActive", "RightActive", "LeftHighlight", "MiddleHighlight", "RightHighlight", "LeftDisabled", "MiddleDisabled", "RightDisabled", "TopLeft", "TopRight", "TopMiddle", "BottomLeft", "BottomRight", "BottomMiddle", "MiddleLeft", "MiddleRight", "MiddleMiddle" }
local function parts(st, f) for _, k in ipairs(PART) do local t = f[k]; if type(t) == "table" and t.GetObjectType and t:GetObjectType() == "Texture" then fade(st, t) end end end
local KIND = {}
function KIND.close(st, f)
  states(st, f); local a, e = box(st, f, 3, 3, 3, 3, press); hover(f, st, a, e)
  local x = f:CreateTexture(nil, "OVERLAY"); x:SetTexture(U.M .. "cross"); x:SetSize(10, 10); x:SetPoint("CENTER"); own(st, x, function() U.Wear(x, "button", 1, "tint") end)
end
function KIND.button(st, f) parts(st, f); states(st, f); if type(f.NineSlice) == "table" then fade(st, f.NineSlice) end local a, e = box(st, f, 1, 1, 1, 1, press); hover(f, st, a, e) end
function KIND.tab(st, f)
  parts(st, f); states(st, f)
  local function on() return f.LeftActive ~= nil and f.LeftActive:IsShown() or f.IsSelected ~= nil and A.Plain(f.isSelected) == true end
  local a, e; a, e = box(st, f, 2, 2, 2, 2, function(x, y) press(x, y, on()) end); hover(f, st, a, e, on); st.live[f] = function() if not f:IsMouseOver() then press(a, e, on()) end end
end
function KIND.side(st, f)          -- the picture tabs at the side of a window
  for _, k in ipairs({ "Background", "SelectedTexture", "TabGlow", "HighlightTexture" }) do if type(f[k]) == "table" then fade(st, f[k]) end end
  local function on() return f.SelectedTexture:IsShown() end
  local a, e; a, e = box(st, f, 4, 4, 4, 4, function(x, y) press(x, y, on()) end); hover(f, st, a, e, on); st.live[f] = function() if not f:IsMouseOver() then press(a, e, on()) end end
end
function KIND.edit(st, f) parts(st, f); for _, k in ipairs({ "TopLeftTex", "TopRightTex", "TopTex", "BottomLeftTex", "BottomRightTex", "BottomTex", "LeftTex", "RightTex", "MiddleTex" }) do if type(f[k]) == "table" then fade(st, f[k]) end end
  box(st, f, -4, 1, 0, 1, function(a, e) local s = B.Skin(); U.Wear(a, A.db.skin == "glass" and "text" or "foot", A.db.skin == "glass" and 0.08 or 0.8, "tint"); U.Wear(e, s.line, s.lineA, "tint") end) end
function KIND.drop(st, f) if type(f.Background) == "table" then fade(st, f.Background) end local a, e = box(st, f, 1, 2, 1, 2, press); hover(f, st, a, e) end
function KIND.check(st, f)
  for _, g in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture" }) do local t = f[g] and f[g](f); if t then fade(st, t) end end
  local a, e = box(st, f, 4, 4, 4, 4, press); hover(f, st, a, e)
end
function KIND.scroll(st, f)
  local t, th = f.Track, f.Track.Thumb
  for _, p in ipairs({ t, th }) do for _, k in ipairs({ "Begin", "Middle", "End" }) do if type(p[k]) == "table" then fade(st, p[k]) end end end
  local g = t:CreateTexture(nil, "BACKGROUND"); g:SetPoint("TOP"); g:SetPoint("BOTTOM"); g:SetWidth(3); own(st, g, function() U.Wear(g, "line", 0.8, "flat") end)
  local b = th:CreateTexture(nil, "ARTWORK"); b:SetPoint("TOP"); b:SetPoint("BOTTOM"); b:SetWidth(5); U.Shape(b, "r"); own(st, b, function() U.Wear(b, "accent", 0.9, "tint") end)
end
function KIND.slot(st, f)          -- a place for a thing: its picture with round corners, and an edge in the colour of its quality
  local icon, rim = f.icon or f.Icon, f.IconBorder
  local n = f.GetNormalTexture and f:GetNormalTexture(); if n then fade(st, n) end
  if type(f.BorderFrame) == "table" then for _, r in ipairs({ f.BorderFrame:GetRegions() }) do fade(st, r) end end
  local _, e = box(st, f, 0, 0, 0, 0, function(a) U.Wear(a, "foot", 0.7, "tint") end)
  if icon then U.Clip(icon, f); U.NoClip(icon, false); st.clips[icon] = true end
  local function edge()
    if type(rim) == "table" and rim.IsShown and rim:IsShown() then local r, g, b = rim:GetVertexColor(); r, g, b = A.Plain(r), A.Plain(g), A.Plain(b); if r and g and b and not (r > 0.95 and g > 0.95 and b > 0.95) then U.Wear(e, U.ToHex(r, g, b), 1, "tint") return end end
    local s = B.Skin(); U.Wear(e, s.line, math.max(s.lineA, 0.25), "tint")
  end
  if type(rim) == "table" then fade(st, rim) end
  st.live[f] = edge; edge()
end
function KIND.heading(st, f)          -- "General", "Attributes"
  fade(st, f.Background); local t = f.Title or f.Label
  local l = f:CreateTexture(nil, "BORDER"); l:SetPoint("BOTTOMLEFT", 4, 1); l:SetPoint("BOTTOMRIGHT", -4, 1); l:SetHeight(1); own(st, l, function() U.Wear(l, "accent", 0.8, "flat") end)
  if type(t) == "table" and t.SetTextColor then st.words[t] = st.words[t] or { t:GetTextColor() }; t:SetTextColor(U.Hex(U.c.accent)) end
end
function KIND.inset(st, f) for _, r in ipairs({ f:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end if type(f.NineSlice) == "table" then fade(st, f.NineSlice) end
  box(st, f, 0, 0, 0, 0, function(a, e) local s = B.Skin(); U.Wear(a, s.box, s.boxA, "tint"); U.Wear(e, s.line, s.lineA * 0.7, "tint") end) end
local function tex(v) return type(v) == "table" and v.GetObjectType ~= nil and v:GetObjectType() == "Texture" end
local function what(f, kind)
  local press_ = kind == "Button" or kind == "CheckButton" or kind == "DropdownButton" or kind == "ItemButton" or kind == "EventButton"
  if press_ then
    local n = f.GetNormalTexture and f:GetNormalTexture(); local a = n and n.GetAtlas and textAt(n, "GetAtlas") or ""; local file = n and (n.GetTextureFilePath and textAt(n, "GetTextureFilePath") or textAt(n, "GetTexture")) or ""
    if a:find("redbutton%-exit") or file:find("minimizebutton%-up") then return "close" end
    if tex(f.IconBorder) and tex(f.icon or f.Icon) then return "slot" end
    if tex(f.LeftActive) and tex(f.Left) then return "tab" end
    if tex(f.SelectedTexture) and tex(f.Icon) and tex(f.Background) then return "side" end
    if kind == "CheckButton" and (a:find("checkbox") or file:find("checkbox")) then return "check" end
    if tex(f.Background) and tex(f.Arrow) then return "drop" end
    if tex(f.Left) and tex(f.Right) and (tex(f.Middle) or tex(f.Center)) then return "button" end
  elseif kind == "EditBox" then if tex(f.Left) and tex(f.Right) or tex(f.TopLeftTex) then return "edit" end
  else
    if tex(f.SelectedTexture) and tex(f.Icon) and tex(f.Background) then return "side" end
    if type(f.Track) == "table" and type(f.Track.Thumb) == "table" then return "scroll" end
    if tex(f.Background) and (textAt(f.Background, "GetAtlas") or ""):find("info%-title") then return "heading" end
  end
end
local BIG = { BACKGROUND = true, BORDER = true }
-- dark letters were meant for paper: light ones where the paper is gone
local function letters(st, r)
  local c = st.words[r]
  local x, y, z = r:GetTextColor(); x, y, z = A.Plain(x), A.Plain(y), A.Plain(z)
  if x and y and z and x * 0.3 + y * 0.6 + z * 0.1 < 0.42 and math.max(x, y, z) < 0.62 then if not c then st.words[r] = { x, y, z } end if x > y + 0.12 then r:SetTextColor(U.Hex(U.c.gold)) else r:SetTextColor(0.93, 0.9, 0.84) end end
  local t = A.Plain(r:GetText()); if type(t) == "string" and t:find("|c[fF][fF]000000") then r:SetText((t:gsub("|c[fF][fF]000000", "|cffeee6d6"))) end
end
-- letters keep their paper: the sheet a mail is written on is never taken away
local SHEETS = { "OpenStationeryBackgroundLeft", "OpenStationeryBackgroundRight", "SendStationeryBackgroundLeft", "SendStationeryBackgroundRight" }
-- only the letters, also in a fight: the game writes its dark colours anew each time, and the paper under them is gone
local function lighten(st, f, depth)
  for _, r in ipairs({ f:GetRegions() }) do if not shut(r) and r:GetObjectType() == "FontString" then letters(st, r) end end
  if depth < 10 then for _, c in ipairs({ f:GetChildren() }) do if not shut(c) and c:IsShown() then lighten(st, c, depth + 1) end end end
end
local function walk(st, f, w, depth, W, H)
  local kind = f:GetObjectType()
  if kind == "ModelScene" or kind == "PlayerModel" or kind == "DressUpModel" or kind == "ScrollingMessageFrame" or kind == "Cooldown" or kind == "SimpleHTML" then return end
  if not st.seen[f] then
    st.seen[f] = true
    local k = depth > 0 and what(f, kind) or nil
    if depth > 0 and not k and (f == st.root.Inset or f == st.root.InsetFrame) and not w.paperStays then k = "inset" end
    if k then A.Try(KIND[k], st, f) end
    if k == "scroll" or k == "close" or k == "check" then return end
  end
  for _, r in ipairs({ f:GetRegions() }) do
    if not shut(r) and not (st.mine and st.mine[r]) then
      local t = r:GetObjectType()
      if t == "Texture" then
        if st.old[r] == nil and not st.fine[r] then
          local no = ornate(r)
          if not no and BIG[(r:GetDrawLayer())] and depth < 5 and not w.paperStays then local rw, rh = r:GetSize(); rw, rh = A.Plain(rw, 0), A.Plain(rh, 0); no = rw > W * 0.45 and rh > H * 0.35 end          -- (a big picture behind everything)
          if no then fade(st, r) else st.fine[r] = true end
        end
      elseif t == "FontString" and w.paper and not w.paperStays then letters(st, r) end
    end
  end
  if depth < 10 then for _, c in ipairs({ f:GetChildren() }) do if not shut(c) and not (st.mine and st.mine[c]) and c:IsShown() then walk(st, c, w, depth + 1, W, H) end end end
end
local function coat(f, st)
  if st.coat then return end
  local c = CreateFrame("Frame", nil, f); st.coat = c; st.mine = st.mine or {}; st.mine[c] = true
  c:SetAllPoints(f); c:EnableMouse(false); c:SetFrameLevel(math.max((f:GetFrameLevel() or 1) - 1, 0))
  c.bg = U.Round(c, "bg", 1, "BACKGROUND"); c.bg:SetAllPoints(); c.edge = U.Round(c, "line", 1, "BORDER", "edge"); c.edge:SetAllPoints()
  c.head = U.Flat(c, "head", 1, "BORDER"); c.head:SetPoint("TOPLEFT", 1, -1); c.head:SetPoint("TOPRIGHT", -1, -1); c.head:SetHeight(22); U.Clip(c.head, c)
  c.two = U.Round(c, "line", 0, "BORDER", "edge"); c.two:SetPoint("TOPLEFT", 3, -3); c.two:SetPoint("BOTTOMRIGHT", -3, 3)
end
function B.On(w) return A:Live() and A.db.w[w[1]] ~= false end
local DECOR = { "NineSlice", "Bg", "Border", "TopTileStreaks", "TitleBg", "TopBorder", "PortraitContainer", "Header", "portrait" }
local function dress(f, w, st)
  w.paperStays = w.paper and KEEP[w[1]] or nil
  st.root, st.live, st.fine, st.clips = f, st.live or {}, st.fine or {}, st.clips or {}
  coat(f, st); if w[1] == "mail" then for _, n in ipairs(SHEETS) do local t = rawget(_G, n); if t then st.fine[t] = true end end end
  local main = f:GetParent() == UIParent or f:GetParent() == nil or w.tip
  local s, c = B.Skin(), st.coat
  c:SetShown(main and true or false); c.head:SetShown(main and not w.tip and A.db.head)
  U.Wear(c.bg, "bg", A.db.back * s.back); U.Wear(c.edge, A.db.accent and not w.tip and "accent" or s.line, A.db.accent and 1 or s.lineA); U.Wear(c.head, "head", s.head, "flat"); U.Wear(c.two, s.line, s.twice and 0.45 or 0)
  for _, k in ipairs(DECOR) do local d = f[k]; if type(d) == "table" and not shut(d) and d ~= st.coat then
    if d.GetRegions then for _, r in ipairs({ d:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end if k == "NineSlice" or k == "Border" then fade(st, d) end else fade(st, d) end
  end end
  if w.tip then return end
  local W, H = f:GetSize(); W, H = A.Plain(W, 300), A.Plain(H, 300)
  walk(st, f, w, 0, W > 0 and W or 300, H > 0 and H or 300)
  local t = f.TitleText or f.TitleContainer and f.TitleContainer.TitleText or f.GetName and f:GetName() and rawget(_G, f:GetName() .. "TitleText")
  if type(t) == "table" and t.SetTextColor and main then st.words[t] = st.words[t] or { t:GetTextColor() }; t:SetTextColor(U.Hex(U.c.accent)) end
end
local open, job = {}, nil
-- windows fill themselves bit by bit (rows while you scroll, pages when you open them): while one is open, look at it again twice a second
local function look()
  if InCombatLockdown() then for f, w in pairs(open) do local st = B.known[f]; if w.paper and not w.paperStays and st and st.on and f:IsShown() then A.Try(lighten, st, f, 0) end end return end
  for f, w in pairs(open) do
    local st = B.known[f]
    if not (st and st.on and f:IsShown()) then open[f] = nil else
      A.Try(dress, f, w, st)
      for r in pairs(st.old) do if A.Plain(r:GetAlpha(), 0) ~= 0 then r:SetAlpha(0) end end
      for _, fn in pairs(st.live) do A.Try(fn) end
    end
  end
  if not next(open) then job = A:Stop(job) end
end
B.Look = look
function B.Paint(f, w)
  if shut(f) or not f.GetRegions then return end
  local st = B.State(f)
  if InCombatLockdown() then if st.on and w.paper and not w.paperStays then open[f] = w; job = job or A:Every(0.5, look); lighten(st, f, 0) end A:Safe("paint", function() B.All() end) return end
  if not st.on then for _, r in ipairs(st.ours) do r:Show() end for i in pairs(st.clips or {}) do U.NoClip(i, false) end end
  st.on = true; dress(f, w, st)
  for r in pairs(st.old) do r:SetAlpha(0) end
  for _, fn in ipairs(st.again) do A.Try(fn) end for _, fn in pairs(st.live) do A.Try(fn) end
  if not w.tip and f:IsShown() then open[f] = w; job = job or A:Every(0.5, look) end
end
function B.Strip(f)          -- back to the game's own look
  local st = B.known[f]
  if not st or not st.on then return end
  st.on = nil; open[f] = nil
  if st.coat then st.coat:Hide() end
  for r, a in pairs(st.old) do r:SetAlpha(a) end
  for _, r in ipairs(st.ours) do r:Hide() end
  for i in pairs(st.clips or {}) do U.NoClip(i, true) end
  for t, c in pairs(st.words) do if type(c[1]) == "number" then t:SetTextColor(c[1], c[2], c[3]) end end wipe(st.words)
end
-- (the game uses the same letters in several windows: they go back to its own colour when ours closes)
local function closed(f) local st = B.known[f]; if not st then return end for t, c in pairs(st.words) do if type(c[1]) == "number" then t:SetTextColor(c[1], c[2], c[3]) end end wipe(st.words) end
local hooked = setmetatable({}, { __mode = "k" })
function B.Window(w)
  for _, n in ipairs(w[3]) do
    local f = rawget(_G, n)
    if type(f) == "table" and f.HookScript and not (f.IsForbidden and f:IsForbidden()) then
      if B.On(w) then
        if not hooked[f] then hooked[f] = true; f:HookScript("OnShow", function() if B.On(w) then if w.tip and InCombatLockdown() then return end B.Paint(f, w); if not w.tip then C_Timer.After(0, function() if f:IsShown() and B.On(w) and not InCombatLockdown() then B.Paint(f, w) end end) end A:Fire("SHOWN", w[1], f) end end); if w.paper then f:HookScript("OnHide", function() closed(f) end) end end
        if f:IsShown() then B.Paint(f, w); A:Fire("SHOWN", w[1], f) end
      else A:Safe("strip" .. n, function() B.Strip(f) end) end
    end
  end
end
local said
function B.All()
  for _, w in ipairs(B.WINDOWS) do B.Window(w) end
  if not said and rawget(_G, "QuestInfo_Display") then said = true; hooksecurefunc("QuestInfo_Display", function() if A:Live() then look() end end) end          -- (the next page of a quest)
end
