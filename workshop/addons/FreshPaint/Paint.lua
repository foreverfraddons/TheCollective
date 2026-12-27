-- The brush. A game window keeps every part, place and button it has: its pictures become see-through and ours lie behind.
-- Never: moving, sizing, showing, hiding, pressing, or writing into a game frame. What we know about a frame sits in our own table.
local _, A = ...
local U = A.UI
local B = { known = setmetatable({}, { __mode = "k" }) }
A.B = B
-- id, name, frames, group. frames load late sometimes: then the window gets its paint the moment the game loads it.
B.WINDOWS = {
  { "character", "Character", { "CharacterFrame", "PaperDollFrame", "ReputationFrame", "SkillFrame" }, "You" }, { "spells", "Spells and talents", { "SpellBookFrame", "PlayerSpellsFrame", "ClassTalentFrame", "PlayerTalentFrame" }, "You", careful = true }, { "dress", "Dressing room", { "DressUpFrame" }, "You" },
  { "merchant", "Vendor", { "MerchantFrame" }, "Trade" }, { "mail", "Mail", { "MailFrame", "OpenMailFrame", "InboxFrame", "SendMailFrame" }, "Trade" }, { "trade", "Trading", { "TradeFrame" }, "Trade" }, { "auction", "Auction house", { "AuctionFrame", "AuctionHouseFrame" }, "Trade", careful = true },
  { "quest", "Quest text", { "QuestFrame", "QuestFrameGreetingPanel", "QuestFrameDetailPanel", "QuestFrameProgressPanel", "QuestFrameRewardPanel" }, "Quests and people", paper = true }, { "gossip", "Talking to people", { "GossipFrame" }, "Quests and people", paper = true }, { "book", "Books and letters", { "ItemTextFrame" }, "Quests and people", paper = true },
  { "crafts", "Professions", { "TradeSkillFrame", "ProfessionsFrame", "CraftFrame" }, "Crafts", careful = true }, { "trainer", "Trainers", { "ClassTrainerFrame" }, "Crafts" }, { "flight", "Flight map", { "TaxiFrame", "FlightMapFrame" }, "Crafts", paper = true },
  { "social", "Friends and guild", { "FriendsFrame", "CommunitiesFrame", "GuildFrame" }, "Quests and people", careful = true }, { "inspect", "Inspecting", { "InspectFrame" }, "You" }, { "loot", "Loot", { "LootFrame" }, "Trade" },
  { "menu", "Game menu", { "GameMenuFrame" }, "The game", careful = true }, { "popups", "Questions", { "StaticPopup1", "StaticPopup2", "StaticPopup3", "StaticPopup4" }, "The game", careful = true }, { "tips", "Tooltips", { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }, "The game", tip = true },
}
-- Eye for what is only decoration: never icons, never something a game script colours by itself
-- windows with dark letters on paper (or a map in them) keep that picture, only the frame around it is ours
local KEEP = { Bg = true, Background = true, BG = true, Inset = true, InsetFrame = true }
local DECOR = { "NineSlice", "Bg", "Border", "TopTileStreaks", "Inset", "Background", "BG", "TitleBg", "TopBorder", "InsetFrame", "Header", "PortraitContainer" }
local function fadeRegions(f, st, deep)
  if not f.GetRegions then return end
  for _, r in ipairs({ f:GetRegions() }) do
    if r.GetObjectType and r:GetObjectType() == "Texture" and not st.mine[r] then
      local layer = r.GetDrawLayer and r:GetDrawLayer()
      if deep or layer == "BACKGROUND" or layer == "BORDER" then st.old[r] = st.old[r] or r:GetAlpha() or 1; r:SetAlpha(0) end
    end
  end
end
function B.State(f) local s = B.known[f]; if not s then s = { old = setmetatable({}, { __mode = "k" }), mine = {} }; B.known[f] = s end return s end
local function coat(f, st)
  if st.coat then return end
  local c = CreateFrame("Frame", nil, f); st.coat = c
  c:SetAllPoints(f); c:EnableMouse(false); c:SetFrameLevel(math.max((f:GetFrameLevel() or 1) - 1, 0))
  c.bg = U.Round(c, "bg", 1, "BACKGROUND"); c.bg:SetAllPoints(); c.edge = U.Round(c, "line", 1, "BORDER", "edge"); c.edge:SetAllPoints()
  c.head = U.Flat(c, "head", 1, "BORDER"); c.head:SetPoint("TOPLEFT", 2, -2); c.head:SetPoint("TOPRIGHT", -2, -2); c.head:SetHeight(22)
end
function B.On(w) return A:Live() and A.db.w[w[1]] ~= false end
function B.Paint(f, w)
  if type(f) ~= "table" or not f.GetRegions or f.IsForbidden and f:IsForbidden() then return end
  if InCombatLockdown() then A:Safe("paint", function() B.All() end) return end
  local st = B.State(f)
  coat(f, st)
  local main = f:GetParent() == UIParent or f:GetParent() == nil or w.tip
  st.coat:SetShown(main and true or false)
  st.coat.head:SetShown(main and not w.tip and A.db.head)
  U.Wear(st.coat.bg, "bg", A.db.back); U.Wear(st.coat.edge, w.tip and "line" or A.db.accent and "accent" or "line")
  st.on = true
  if not w.paper then fadeRegions(f, st, not main) end
  for _, k in ipairs(DECOR) do local d = not (w.paper and KEEP[k]) and f[k]; if type(d) == "table" and d.GetRegions and not (d.IsForbidden and d:IsForbidden()) then local ds = B.State(d); fadeRegions(d, ds, true); ds.on = true; st.parts = st.parts or {}; st.parts[d] = true
    elseif type(d) == "table" and d.SetAlpha and d.GetObjectType and d:GetObjectType() == "Texture" then st.old[d] = st.old[d] or d:GetAlpha() or 1; d:SetAlpha(0) end end
  local t = f.TitleText or f.TitleContainer and f.TitleContainer.TitleText or f.GetName and f:GetName() and rawget(_G, f:GetName() .. "TitleText")
  if type(t) == "table" and t.SetTextColor and main then if not st.title and t.GetTextColor then st.title = { t, t:GetTextColor() } end t:SetTextColor(U.Hex(U.c.accent)) end
end
function B.Strip(f)          -- back to the game's own look
  local st = B.known[f]
  if not st or not st.on then return end
  st.on = nil
  if st.coat then st.coat:Hide() end
  if st.title and type(st.title[2]) == "number" then st.title[1]:SetTextColor(st.title[2], st.title[3], st.title[4]); st.title = nil end
  for r, a in pairs(st.old) do r:SetAlpha(a) end wipe(st.old)
  for d in pairs(st.parts or {}) do local ds = B.known[d]; if ds then for r, a in pairs(ds.old) do r:SetAlpha(a) end wipe(ds.old); ds.on = nil end end
end
local hooked = setmetatable({}, { __mode = "k" })
function B.Window(w)
  for _, n in ipairs(w[3]) do
    local f = rawget(_G, n)
    if type(f) == "table" and f.HookScript and not (f.IsForbidden and f:IsForbidden()) then
      if B.On(w) then
        if not hooked[f] then hooked[f] = true; f:HookScript("OnShow", function() if B.On(w) then if w.tip and InCombatLockdown() then return end B.Paint(f, w); A:Fire("SHOWN", w[1], f) end end) end
        if f:IsShown() then B.Paint(f, w); A:Fire("SHOWN", w[1], f) end
      else A:Safe("strip" .. n, function() B.Strip(f) end) end
    end
  end
end
function B.All() for _, w in ipairs(B.WINDOWS) do B.Window(w) end end
