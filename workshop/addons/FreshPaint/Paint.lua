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
  { "merchant", "Vendor", { "MerchantFrame" }, "Trade" }, { "mail", "Mail", { "MailFrame", "OpenMailFrame", "InboxFrame", "SendMailFrame" }, "Trade", paper = true }, { "trade", "Trading", { "TradeFrame" }, "Trade" }, { "auction", "Auction house", { "AuctionHouseFrame" }, "Trade", careful = true }, { "loot", "Loot", { "LootFrame" }, "Trade" },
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
local KEEP = { map = true, flight = true, zonemap = true }
local SKINS = {
  quiet = { back = 1, line = "line", lineA = 1, box = "panel", boxA = 1, press = "panel", pressA = 1, head = 1 },
  glass = { back = 0.74, line = "text", lineA = 0, box = "text", boxA = 0.07, press = "text", pressA = 0.13, head = 0.35 },
  gold = { back = 1, line = "a8843c", lineA = 1, box = "1b130d", boxA = 1, press = "1b130d", pressA = 1, head = 1, twice = true },
}
function B.Skin() return SKINS[A.db.skin] or SKINS.quiet end
-- drawings that are only there to look rich, by the names the game gives them
local ORNATE = { "^ui%-character%-info%-title", "^ui%-character%-info%-line", "^ui%-character%-info%-gearslot", "^ui%-character%-info%-general%-bg", "^ui%-character%-info%-stat%-", "^ui%-character%-info%-stattab$", "^ui%-character%-info%-scrollline", "^ui%-character%-info%-itemlevel", "^ui%-character%-info%-outfitcard$", "^common%-insideframe", "^common%-framedivider", "^_?ui%-frame", "^!?ui%-frame", "^_?uiframe", "frame%-metal", "nineslice", "^_?!?128%-", "^dialogbox", "^ui%-dialogbox", "background%-rock", "background%-marble", "innertoptile", "^questbg", "parchment", "^gossip.*bg", "^questlog.*background", "^spellbook%-background", "^talents%-background%-top", "woodenframe", "goldframe", "ornate" }
-- paper: the sheet something is written on. It goes, with light letters, or stays, with the game's dark ones (keepPaper)
local PAPER = { "^questbg", "parchment", "^gossip.*bg", "^questlog.*background" }
local FILES = { "mailitemborder", "ui%-mailframebg", "horizontalbar", "ui%-background%-rock", "ui%-background%-marble", "dialogframe", "char%-paperdoll", "ui%-panel%-", "framegeneral", "questframe", "auctionframe%-", "ui%-frame", "common%-input%-border" }
-- frames whose own drawings are all there to look rich, whatever their files are called (the client doesn't always tell). Their children are looked at as usual
local BARE = { InboxFrame = true, SendMailFrame = true, OpenMailFrame = true, ItemTextFrame = true, SendMailMoneyBg = true }
local NOTBARE = { SendMailErrorCoin = true }
-- text on a sheet: a field of ours lies where the sheet was
local PAGE = { SendMailScrollFrame = true, OpenMailScrollFrame = true }
local function shut(o) return type(o) ~= "table" or not o.GetObjectType or o.IsForbidden and o:IsForbidden() end
local function textAt(o, get) local ok, v = pcall(o[get], o); v = ok and A.Plain(v) or nil; return type(v) == "string" and v:lower() or nil end
local function paper(t) local a = t.GetAtlas and textAt(t, "GetAtlas"); if a then for _, p in ipairs(PAPER) do if a:find(p) then return true end end end return false end
local function ornate(t)
  local p = t.GetTextureFilePath and textAt(t, "GetTextureFilePath"); if p and p:find("ui%-dialog%-icon") then return false end          -- (a warning sign)
  local a = t.GetAtlas and textAt(t, "GetAtlas")
  if a then for _, p in ipairs(ORNATE) do if a:find(p) then return true end end return false end
  local f = t.GetTextureFilePath and textAt(t, "GetTextureFilePath") or textAt(t, "GetTexture"); if f then for _, p in ipairs(FILES) do if f:find(p) then return true end end end
  return false
end
-- everything we did to one window: st.old[region] = its strength before; st.ours = our own drawings; st.seen[frame] = done; st.words = letters we made light
function B.State(f) local s = B.known[f]; if not s then s = { old = {}, ours = {}, seen = {}, words = {}, again = {}, fonts = {}, has = {}, live = {}, sheet = {}, html = {} }; B.known[f] = s end return s end
local was0 = setmetatable({}, { __mode = "k" })          -- (how strong the game had it: a drawing can belong to more than one of our windows)
local function strength(r) if was0[r] == nil then was0[r] = A.Plain(r:GetAlpha(), 1) or 1 end return was0[r] end
local function sheet(st, r) st.sheet[r] = strength(r) end          -- (a sheet is only ever ours to dim)
local function fade(st, r) if shut(r) or not r.SetAlpha or st.mine and st.mine[r] then return end if st.old[r] == nil then local other; for _, o in pairs(B.known) do if o ~= st and o.on and (o.old[r] ~= nil or o.sheet[r] ~= nil) then other = true break end end if not other then was0[r] = nil end st.old[r] = strength(r) end r:SetAlpha(0) end
-- in a fight nothing new is painted, but what the game brings back goes away again: drawings only, never a frame
local function hideAgain(st) for r in pairs(st.old) do if r:GetObjectType() == "Texture" then r:SetAlpha(0) end end end
local function own(st, r, how) st.ours[#st.ours + 1] = r; st.mine = st.mine or {}; st.mine[r] = true; if how then st.again[#st.again + 1] = how; how() end return r end
-- a box of ours behind something: filled, with a thin line. how(fill, line) colours it, again whenever the settings change
-- part: which part of a window it is (Style.lua); on(): is it the chosen one; base: which fill it starts from
local function box(st, f, l, t, r, b, part, on, base)
  local a, e = f:CreateTexture(nil, "BACKGROUND", nil, -7), f:CreateTexture(nil, "BORDER", nil, 7)
  local q = { a = a, e = e, new = function() return own(st, f:CreateTexture(nil, "BORDER", nil, 7)) end }
  local function how() B.S.Wear(q, B.S.Face(st.id, part, on and on() or false, base)) end; q.how = how
  for _, q in ipairs({ a, e }) do q:SetPoint("TOPLEFT", l or 0, -(t or 0)); q:SetPoint("BOTTOMRIGHT", -(r or 0), b or 0) end
  U.Shape(a, "r"); U.Shape(e, "e"); own(st, a); own(st, e, how); st.has[part] = true
  return q
end
-- the letters on a button or a tab. The game writes them anew under the mouse, so ours come back right after
local function letter(st, f, part)
  local function go() local fs = f.GetFontString and f:GetFontString() or f.Text; if type(fs) == "table" then B.S.Letters(st.fonts, fs, st.id, part, nil, part ~= "tab" and f.IsEnabled and A.Plain(f:IsEnabled()) == false, f) end end          -- (the chosen tab is "off" for the game)
  st.again[#st.again + 1] = go; st.live[go] = go; go()
  if f.HookScript then for _, h in ipairs({ "OnEnter", "OnLeave" }) do f:HookScript(h, function() if st.on then A.Try(go) end end) end end
end
-- the light under the mouse: in the layer the game itself shows then. (Not by scripts: the game writes over those on its menu buttons each time the menu opens.)
local function hover(f, st, q)
  local h, l = f:CreateTexture(nil, "HIGHLIGHT"), f:CreateTexture(nil, "HIGHLIGHT", nil, 1); h:SetAllPoints(q.a); l:SetAllPoints(q.e); U.Shape(h, "r"); U.Shape(l, "e")
  q.h, q.hl = h, l; own(st, h); own(st, l); q.how(); st.lights = (st.lights or 0) + 1
end
local function states(st, f) for _, g in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do local t = f[g] and f[g](f); if t then fade(st, t) end end end
local PART = { "Left", "Middle", "Right", "Center", "LeftActive", "MiddleActive", "RightActive", "LeftHighlight", "MiddleHighlight", "RightHighlight", "LeftDisabled", "MiddleDisabled", "RightDisabled", "TopLeft", "TopRight", "TopMiddle", "BottomLeft", "BottomRight", "BottomMiddle", "MiddleLeft", "MiddleRight", "MiddleMiddle" }
local function parts(st, f) for _, k in ipairs(PART) do local t = f[k]; if type(t) == "table" and t.GetObjectType and t:GetObjectType() == "Texture" then fade(st, t) end end end
local KIND = {}
function KIND.close(st, f)
  states(st, f); hover(f, st, box(st, f, 3, 3, 3, 3, "close"))
  local x = f:CreateTexture(nil, "OVERLAY"); x:SetTexture(U.M .. "cross"); x:SetSize(10, 10); x:SetPoint("CENTER"); own(st, x, function() U.Wear(x, B.S.Get(st.id, "close", "lc") or "button", 1, "tint") end)
end
function KIND.button(st, f) parts(st, f); states(st, f); if type(f.NineSlice) == "table" then fade(st, f.NineSlice) end hover(f, st, box(st, f, 1, 1, 1, 1, "button")); letter(st, f, "button") end
function KIND.tab(st, f)
  parts(st, f); states(st, f)
  local function on() return f.LeftActive ~= nil and f.LeftActive:IsShown() or f.IsSelected ~= nil and A.Plain(f.isSelected) == true end
  local q = box(st, f, 2, 2, 2, 2, "tab", on); hover(f, st, q); st.live[f] = q.how; letter(st, f, "tab")
end
function KIND.side(st, f)          -- the picture tabs at the side of a window
  for _, k in ipairs({ "Background", "SelectedTexture", "TabGlow", "HighlightTexture" }) do if type(f[k]) == "table" then fade(st, f[k]) end end
  local q = box(st, f, 4, 4, 4, 4, "tab", function() return f.SelectedTexture:IsShown() end); hover(f, st, q); st.live[f] = q.how
end
function KIND.edit(st, f) parts(st, f); for _, k in ipairs({ "TopLeftTex", "TopRightTex", "TopTex", "BottomLeftTex", "BottomRightTex", "BottomTex", "LeftTex", "RightTex", "MiddleTex" }) do if type(f[k]) == "table" then fade(st, f[k]) end end
  box(st, f, -4, 1, 0, 1, "field", nil, "edit") end
function KIND.drop(st, f) if type(f.Background) == "table" then fade(st, f.Background) end hover(f, st, box(st, f, 1, 2, 1, 2, "button")) end
function KIND.check(st, f)
  for _, g in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture" }) do local t = f[g] and f[g](f); if t then fade(st, t) end end
  hover(f, st, box(st, f, 4, 4, 4, 4, "button"))
end
-- the arrows that turn a page, and those of a scroll bar
local function arrow(st, f, size, file, turn, part)
  local x = f:CreateTexture(nil, "OVERLAY"); x:SetTexture(U.M .. file); x:SetSize(size, size); x:SetPoint("CENTER"); x:SetRotation(turn)
  own(st, x, function() U.Wear(x, B.S.Get(st.id, part, part == "scroll" and "col" or "lc") or part == "scroll" and "accent" or "button", 1, "tint") end)
  st.live[x] = function() x:SetAlpha(part == "scroll" and B.S.Get(st.id, "scroll", "hide") and 0 or f.IsEnabled and A.Plain(f:IsEnabled()) == false and 0.3 or 1) end
end
function KIND.turn(st, f, back) for _, r in ipairs({ f:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end states(st, f); hover(f, st, box(st, f, 4, 4, 4, 4, "button")); arrow(st, f, 14, "point", back and math.pi or 0, "button") end
function KIND.scroll(st, f)
  local t, th = f.Track, f.Track.Thumb; st.has.scroll = true
  for _, p in ipairs({ t, th }) do for _, k in ipairs({ "Begin", "Middle", "End" }) do if type(p[k]) == "table" then fade(st, p[k]) end end end
  local function o(key, def) local v = B.S.Get(st.id, "scroll", key); if v == nil then return def end return v end
  local g = t:CreateTexture(nil, "BACKGROUND"); g:SetPoint("TOP"); g:SetPoint("BOTTOM"); own(st, g, function() local w = o("w", 5); g:SetWidth(math.max(1, w - 2)); U.Wear(g, "line", o("hide") and 0 or 0.8, "flat") end)
  local b = th:CreateTexture(nil, "ARTWORK"); b:SetPoint("TOP"); b:SetPoint("BOTTOM"); U.Shape(b, "r"); own(st, b, function() b:SetWidth(o("w", 5)); U.Wear(b, o("col", "accent"), o("hide") and 0 or 0.9, "tint") end)
  for k, turn in pairs({ Back = math.pi, Forward = 0 }) do local q = f[k]; if type(q) == "table" and q.GetRegions then
    for _, r in ipairs({ q:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end
    arrow(st, q, 11, "down", turn, "scroll")
  end end
end
function KIND.slot(st, f)          -- a place for a thing: its picture with round corners, and an edge in the colour of its quality
  local icon, rim = f.icon or f.Icon, f.IconBorder
  local n = f.GetNormalTexture and f:GetNormalTexture(); if n and icon then fade(st, n) end          -- (without a picture of its own the thing itself is shown there)
  if type(f.BorderFrame) == "table" then for _, r in ipairs({ f.BorderFrame:GetRegions() }) do fade(st, r) end end
  if st.id == "mail" then for _, r in ipairs({ f:GetRegions() }) do if r:GetObjectType() == "Texture" and r:GetDrawLayer() == "BACKGROUND" and r ~= icon then fade(st, r) end end end          -- (the game's empty place)
  local q = box(st, f, 0, 0, 0, 0, "slot", nil, "slot")
  if icon then U.Clip(icon, f); U.NoClip(icon, false); st.clips[icon] = true end
  local function edge()
    local F = B.S.Face(st.id, "slot", false, "slot"); local w = A.Plain((f:GetWidth())) or 37
    U.OwnRound(f, F.r and (F.r == 0 and 0 or A.Clamp(math.floor(F.r / (math.max(w, 8) / 2) * 8 + 0.5), 1, 8)) or nil)
    if B.S.Get(st.id, "slot", "mode") ~= "own" and type(rim) == "table" and rim.IsShown and rim:IsShown() then local r, g, b = rim:GetVertexColor(); r, g, b = A.Plain(r), A.Plain(g), A.Plain(b); if r and g and b and not (r > 0.95 and g > 0.95 and b > 0.95) then B.S.Wear(q, F, U.ToHex(r, g, b), 1) return end end
    B.S.Wear(q, F)
  end
  if type(rim) == "table" then fade(st, rim) end
  st.live[f] = edge; q.how = edge; edge()
end
function KIND.heading(st, f)          -- "General", "Attributes"
  fade(st, f.Background); st.has.heading = true; local t = f.Title or f.Label
  local l = f:CreateTexture(nil, "BORDER"); l:SetPoint("BOTTOMLEFT", 4, 1); l:SetPoint("BOTTOMRIGHT", -4, 1); l:SetHeight(1); own(st, l, function() U.Wear(l, B.S.Get(st.id, "heading", "hl") or "accent", 0.8, "flat") end)
  if type(t) == "table" and t.SetTextColor then local function go() st.words[t] = st.words[t] or { t:GetTextColor() }; t:SetTextColor(U.Hex(U.c.accent)); B.S.Letters(st.fonts, t, st.id, "heading", "accent") end st.again[#st.again + 1] = go; go() end
end
function KIND.inset(st, f) for _, r in ipairs({ f:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end if type(f.NineSlice) == "table" then fade(st, f.NineSlice) end
  local q = box(st, f, 0, 0, 0, 0, "field", nil, "inset")
  if st.paper and st.id ~= "mail" then local how = q.how; st.live[f] = function() if A.db.keepPaper then q.a:SetAlpha(0); q.e:SetAlpha(0) else how() end end end          -- (it would lie over the paper)
end
-- a letter in the inbox: one row
function KIND.row(st, f) for _, r in ipairs({ f:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end box(st, f, 0, 0, 0, 1, "field", nil, "inset") end
-- the place of the thing in a letter, there also when the row is empty (its button is hidden then)
function KIND.letterRow(st, f)
  KIND.row(st, f); local h = CreateFrame("Frame", nil, f); h:EnableMouse(false); h:SetFrameLevel(f:GetFrameLevel()); h:SetPoint("TOPLEFT", 4, -4); h:SetSize(36, 36); own(st, h); box(st, h, 0, 0, 0, 0, "slot", nil, "slot")
end
-- the line above the sum of a bill: made for paper
function KIND.sum(st, f, t)
  local l = f:CreateTexture(nil, "OVERLAY"); l:SetPoint("LEFT", t, "LEFT"); l:SetPoint("RIGHT", t, "RIGHT"); l:SetHeight(1); own(st, l, function() U.Wear(l, "accent", 0.7, "flat") end)
  st.sheet[t] = strength(t); st.live[t] = function() l:SetAlpha(not A.db.keepPaper and t:IsShown() and 0.7 or 0) end
end
-- a list that opens over the window (names while you type): never see-through, or nobody can read it
local overs = setmetatable({}, { __mode = "k" })
function KIND.over(st, f)
  if overs[f] then return end overs[f] = st          -- (one list for all windows: painted once)
  if type(f.NineSlice) == "table" then for _, r in ipairs({ f.NineSlice:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end end
  local a, e = f:CreateTexture(nil, "BACKGROUND", nil, -7), f:CreateTexture(nil, "BORDER", nil, 7); a:SetAllPoints(); e:SetAllPoints(); U.Shape(a, "r"); U.Shape(e, "e")
  own(st, a, function() U.Wear(a, B.S.Get(st.id, "back", "col") or "bg", 1, "tint") end); own(st, e, function() U.Wear(e, "accent", 1, "tint") end)
end
function KIND.page(st, f) local q = box(st, f, -1, -1, -1, -1, "field", nil, "edit"); local how = q.how; st.live[f] = function() if A.db.keepPaper then q.a:SetAlpha(0); q.e:SetAlpha(0) else how() end end end
-- the strip under the title of the inbox and of a letter is empty here (the game keeps it for its round picture): the title gets all of it
local function strip(st, f)
  local t, inbox = st.titleText, rawget(_G, "InboxFrame"); if not t or not t.AdjustPointsOffset then return end
  local function shown(n) local o = rawget(_G, n); return type(o) == "table" and o:IsShown() end
  local on
  if f == rawget(_G, "MailFrame") then on = shown("InboxFrame") and not shown("InboxTooMuchMail")
    if inbox and not st.inbox then st.inbox = true; for _, h in ipairs({ "OnShow", "OnHide" }) do inbox:HookScript(h, function() if st.on then A.Try(strip, st, f) end end) end end
  elseif f == rawget(_G, "ItemTextFrame") then on = not (shown("ItemTextCurrentPage") or shown("ItemTextPrevPageButton") or shown("ItemTextNextPageButton")) end
  if not st.on or not A.db.head or B.S.Get(st.id, "head", "hide") or B.S.Get(st.id, "head", "h") then on = false end
  if (on or false) ~= (st.low or false) then st.low = on; t:AdjustPointsOffset(0, on and -17 or 17) end
  if st.coat then st.coat.head:SetHeight(on and 56 or B.S.Get(st.id, "head", "h") or 22) end
end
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
local function dark(x, y, z) return x and y and z and x * 0.3 + y * 0.6 + z * 0.1 < 0.42 and math.max(x, y, z) < 0.62 end
-- a page of a book or a letter: four kinds of letters, each with its own colour
local TAGS = { "P", "H1", "H2", "H3" }
local function html(st, f)
  if not f.SetTextColor then return end
  local was = st.html[f] or {}; st.html[f] = was
  for _, t in ipairs(TAGS) do local ok, x, y, z = pcall(f.GetTextColor, f, t); x, y, z = ok and A.Plain(x), ok and A.Plain(y), ok and A.Plain(z); if x and y and z and dark(x, y, z) then was[t] = { x, y, z }; if t == "P" then f:SetTextColor(t, 0.93, 0.9, 0.84) else f:SetTextColor(t, U.Hex(U.c.gold)) end end end
end
local function htmlBack(st) for f, was in pairs(st.html) do if was.text then if A.Plain(f:GetText()) == was.now then f:SetText(was.text) end else for t, c in pairs(was) do f:SetTextColor(t, c[1], c[2], c[3]) end end end wipe(st.html) end
local function letters(st, r)
  if st.fonts[r] then return end          -- (these have a colour of your choice)
  local c = st.words[r]
  local x, y, z = r:GetTextColor(); x, y, z = A.Plain(x), A.Plain(y), A.Plain(z)
  if dark(x, y, z) then if not c then st.words[r] = { x, y, z } end if x > y + 0.12 then r:SetTextColor(U.Hex(U.c.gold)) else r:SetTextColor(0.93, 0.9, 0.84) end end
  if r:GetObjectType() ~= "FontString" then return end          -- (what you typed stays as you typed it)
  local t = A.Plain(r:GetText()); if type(t) == "string" and t:find("|c[fF][fF]000000") then local n = t:gsub("|c[fF][fF]000000", "|cffeee6d6"); st.html[r] = { text = t, now = n }; r:SetText(n) end
end
-- the sheets a mail or a book is written on
local SHEETS = { "ItemTextFramePageBg", "ItemTextMaterialTopLeft", "ItemTextMaterialTopRight", "ItemTextMaterialBotLeft", "ItemTextMaterialBotRight", "OpenStationeryBackgroundLeft", "OpenStationeryBackgroundRight", "SendStationeryBackgroundLeft", "SendStationeryBackgroundRight" }
-- only the letters, also in a fight: the game writes its dark colours anew each time, and the paper under them is gone
local function lighten(st, f, depth)
  for _, r in ipairs({ f:GetRegions() }) do if not shut(r) and r:GetObjectType() == "FontString" then letters(st, r) end end
  if depth < 10 then for _, c in ipairs({ f:GetChildren() }) do if not shut(c) and c:IsShown() then local k = c:GetObjectType(); if k == "SimpleHTML" then html(st, c) elseif k == "EditBox" then letters(st, c) end lighten(st, c, depth + 1) end end end
end
local function walk(st, f, w, depth, W, H)
  local kind = f:GetObjectType()
  if kind == "ModelScene" or kind == "PlayerModel" or kind == "DressUpModel" or kind == "ScrollingMessageFrame" or kind == "Cooldown" then return end
  local light = w.paper and not w.paperStays
  if kind == "SimpleHTML" then if light then html(st, f) end return end
  if w[1] == "mail" and not st.sums then local a, c = rawget(_G, "OpenMailArithmeticLine"), rawget(_G, "ConsortiumMailFrame"); c = type(c) == "table" and c.CommissionPaidDisplay; if st.root == rawget(_G, "OpenMailFrame") then st.sums = true; for _, t in ipairs({ a or false, type(c) == "table" and c.Separator or false }) do if t then A.Try(KIND.sum, st, t:GetParent(), t) end end end end
  if kind == "EditBox" and light then letters(st, f) end
  local name = f.GetName and A.Plain(f:GetName()) or nil; local bare = name and BARE[name]
  if name == "AutoCompleteBox" then A.Try(KIND.over, st, f) return end
  if not st.seen[f] then
    st.seen[f] = true
    local k = depth > 0 and what(f, kind) or nil
    if depth > 0 and not k and (f == st.root.Inset or f == st.root.InsetFrame) and not KEEP[w[1]] then k = "inset" end
    if name and depth > 0 then if name:find("^MailItem%d+$") then k = "letterRow" elseif name:find("^SendMailAttachment%d+$") then k = "slot" elseif kind == "Button" and not name:find("^Gamepad") and (name:find("PrevPageButton$") or name:find("NextPageButton$")) then k = "turn" elseif PAGE[name] then k = "page" elseif name == "SendMailMoneyBg" then k = "row" end end
    local up, back = depth > 0 and f:GetParent(), name and name:find("Prev") ~= nil; if type(up) == "table" and up == rawget(_G, "InboxFrame") and (f == up.PrevPageButton or f == up.NextPageButton) then k, back = "turn", f == up.PrevPageButton end
    if k then A.Try(KIND[k], st, f, back) end
    if k == "scroll" or k == "close" or k == "check" then return end
  end
  for _, r in ipairs({ f:GetRegions() }) do
    if not shut(r) and not (st.mine and st.mine[r]) then
      local t = r:GetObjectType()
      if t == "Texture" then
        if w.paper and not KEEP[w[1]] and st.sheet[r] == nil and st.old[r] == nil and paper(r) then sheet(st, r) end
        if st.sheet[r] == nil and bare and not KEEP[w[1]] and st.old[r] == nil then local n = r.GetName and A.Plain(r:GetName()) or nil; if not (n and NOTBARE[n]) then fade(st, r) end end
        if st.sheet[r] == nil and st.old[r] == nil and not st.fine[r] then
          local no, big = ornate(r), false
          if not no and BIG[(r:GetDrawLayer())] and depth < 5 and not KEEP[w[1]] then local rw, rh = r:GetSize(); rw, rh = A.Plain(rw, 0), A.Plain(rh, 0); no = rw > W * 0.45 and rh > H * 0.35; big = no end          -- (a big picture behind everything)
          if no and w.paper and not KEEP[w[1]] and big then sheet(st, r) elseif no then fade(st, r) else st.fine[r] = true end
        end
      elseif t == "FontString" and w.paper and not w.paperStays then letters(st, r) end
    end
  end
  if depth < 10 then for _, c in ipairs({ f:GetChildren() }) do if not shut(c) and not (st.mine and st.mine[c]) and c:IsShown() and not (w[1] == "mail" and (c == rawget(_G, "InboxFrame") or c == rawget(_G, "SendMailFrame"))) then walk(st, c, w, depth + 1, W, H) end end end
end
local function coat(f, st)
  if st.coat then return end
  local c = CreateFrame("Frame", nil, f); st.coat = c; st.mine = st.mine or {}; st.mine[c] = true
  c:SetAllPoints(f); c:EnableMouse(false); c:SetFrameLevel(math.max((f:GetFrameLevel() or 1) - 1, 0))
  B.S.NewCoat(c)
end
function B.On(w) return A:Live() and A.db.w[w[1]] ~= false end
local DECOR = { "NineSlice", "Bg", "Border", "TopTileStreaks", "TitleBg", "TopBorder", "PortraitContainer", "Header", "portrait" }
local closed
local function dress(f, w, st)
  w.paperStays = w.paper and (KEEP[w[1]] or A.db.keepPaper) or nil
  if st.stays ~= nil and st.stays ~= (w.paperStays or false) then closed(f) end st.stays = w.paperStays or false          -- (paper or no paper: the letters go back to the game's colours first)
  st.id, st.paper = w[1], w.paper
  st.root, st.live, st.fine, st.clips = f, st.live or {}, st.fine or {}, st.clips or {}
  coat(f, st); if w[1] == "mail" and type(rawget(_G, "AutoCompleteBox")) == "table" then A.Try(KIND.over, st, AutoCompleteBox) end if w[1] == "mail" or w[1] == "book" then for _, n in ipairs(SHEETS) do local t = rawget(_G, n); if t and (n:find("^ItemText") ~= nil) == (w[1] == "book") and st.sheet[t] == nil then sheet(st, t) end end end
  local main = f:GetParent() == UIParent or f:GetParent() == nil or w.tip
  local c = st.coat
  c:SetShown(main and true or false); B.S.Coat(c, w[1], w.tip)
  for _, k in ipairs(DECOR) do local d = f[k]; if type(d) == "table" and not shut(d) and d ~= st.coat then
    if d.GetRegions then for _, r in ipairs({ d:GetRegions() }) do if r:GetObjectType() == "Texture" then fade(st, r) end end if k == "NineSlice" or k == "Border" then fade(st, d) end else fade(st, d) end
  end end
  if w.tip then return end
  -- the character window is one colour throughout. The stone strip behind the level (the client gives a number for its picture, not a name, so it is found by its place), the scenery behind your character and the class picture behind the numbers all go
  if w[1] == "character" then
    local host, stats, m = f.TopBackgroundStripHost, rawget(_G, "CharacterStatsPaneScrollBox"), rawget(_G, "CharacterModelScene")
    local function gone(p, ...) if type(p) == "table" and not shut(p) then for _, k in ipairs({ ... }) do if type(p[k]) == "table" then fade(st, p[k]) end end end end
    gone(host, "TopBackgroundStrip", "TopBackgroundStripBottomEdge")
    gone(stats, "ClassBackground"); gone(m, "BackgroundTopLeft", "BackgroundTopRight", "BackgroundBotLeft", "BackgroundBotRight", "BackgroundOverlay")
  end
  if f == rawget(_G, "CharacterFrame") then A.Try(A.G.Take, f, st) end          -- (its page buttons: Pages.lua)
  local W, H = f:GetSize(); W, H = A.Plain(W, 300), A.Plain(H, 300)
  walk(st, f, w, 0, W > 0 and W or 300, H > 0 and H or 300)
  for q, a in pairs(st.sheet) do q:SetAlpha(w.paperStays and a or 0) end
  local t = f.TitleText or f.TitleContainer and f.TitleContainer.TitleText or f.GetName and f:GetName() and rawget(_G, f:GetName() .. "TitleText")
  if type(t) == "table" and t.SetTextColor and main then st.words[t] = st.words[t] or { t:GetTextColor() }; t:SetTextColor(U.Hex(U.c.accent)); B.S.Letters(st.fonts, t, w[1], "title", "accent") end
  st.titleText = type(t) == "table" and t or nil; if f:GetName() == "MailFrame" or f:GetName() == "ItemTextFrame" then strip(st, f) end
  B.Note(w[1], st)
end
-- which parts a window turned out to have: the editor shows those too
function B.Note(id, st) local g = A.sv.global; g.parts = type(g.parts) == "table" and g.parts or {}; local p = g.parts[id] or {}; g.parts[id] = p; for k in pairs(st.has) do p[k] = true end end
local open, job = {}, nil
-- windows fill themselves bit by bit (rows while you scroll, pages when you open them): while one is open, look at it again twice a second
local function look()
  if InCombatLockdown() then for f, w in pairs(open) do local st = B.known[f]; if w.paper and not w.paperStays and st and st.on and f:IsShown() then A.Try(lighten, st, f, 0) end if st and st.on and st.titleText and f:IsShown() then A.Try(strip, st, f) end end return end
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
  if InCombatLockdown() then if st.on and not w.tip then A.Try(hideAgain, st) end if st.on and f == rawget(_G, "CharacterFrame") then A.Try(A.G.Refresh) end if st.on and w.paper and not w.paperStays then open[f] = w; job = job or A:Every(0.5, look); lighten(st, f, 0) end A:Safe("paint", function() B.All() end) return end
  if not st.on then for _, r in ipairs(st.ours) do r:Show() end for i in pairs(st.clips or {}) do U.NoClip(i, false) end end
  st.on = true; dress(f, w, st)
  for r in pairs(st.old) do r:SetAlpha(0) end
  for _, fn in ipairs(st.again) do A.Try(fn) end for _, fn in pairs(st.live) do A.Try(fn) end
  if not w.tip and f:IsShown() then open[f] = w; job = job or A:Every(0.5, look) end
end
function B.Strip(f)          -- back to the game's own look
  local st = B.known[f]
  if not st or not st.on then return end
  st.on = nil; open[f] = nil; if st.low then strip(st, f) end
  if f == rawget(_G, "CharacterFrame") then A.Try(A.G.Give) end
  if st.coat then st.coat:Hide() end
  for r, a in pairs(st.old) do r:SetAlpha(a) end for r, a in pairs(st.sheet) do r:SetAlpha(a) end
  htmlBack(st)
  for _, r in ipairs(st.ours) do r:Hide() end
  for i in pairs(st.clips or {}) do U.NoClip(i, true) end
  for t in pairs(st.fonts) do B.S.LettersBack(st.fonts, t) end
  for t, c in pairs(st.words) do if type(c[1]) == "number" then t:SetTextColor(c[1], c[2], c[3]) end end wipe(st.words)
end
-- (the game uses the same letters in several windows: they go back to its own colour when ours closes)
function closed(f) local st = B.known[f]; if not st then return end htmlBack(st); for t in pairs(st.fonts) do B.S.LettersBack(st.fonts, t) end for t, c in pairs(st.words) do if type(c[1]) == "number" then t:SetTextColor(c[1], c[2], c[3]) end end wipe(st.words) end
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
-- the game writes its dark letters anew when another letter comes into an open window: ours come back at once
local function again(n) local f = rawget(_G, n); local st = f and B.known[f]; if st and st.on and f:IsShown() and st.paper and not A.db.keepPaper then A.Try(lighten, st, f, 0); if st.titleText then A.Try(strip, st, f) end end end
A:On("ITEM_TEXT_READY", function() again("ItemTextFrame"); C_Timer.After(0, function() again("ItemTextFrame") end) end)
A:Listen("SHOWN", function(id) local f = id == "mail" and rawget(_G, "OpenMailFrame"); if type(f) == "table" and type(f.Update) == "function" and not B.mailHook then B.mailHook = true; hooksecurefunc(f, "Update", function() again("OpenMailFrame") end) end end)
