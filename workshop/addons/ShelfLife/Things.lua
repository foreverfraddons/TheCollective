-- What can stand on the shelf. Every thing: name, picture, and either run() (opens something) or a secure action (item, spell, macro, a click on a game button).
local _, A = ...
local U = A.UI
local P = A.Plain
local T = {}
A.T = T
local function call(name, ...) local f = rawget(_G, name); if type(f) == "function" then f(...) return true end end
local BUILT = {
  { "bags", "Bags", 133633, function() call("ToggleAllBags") end, mark = function() local f = 0; for b = 0, 4 do f = f + ((C_Container.GetContainerNumFreeSlots(b)) or 0) end return f <= 3 and f or nil end },
  { "char", "Character", 136516, click = "CharacterMicroButton", run = function() call("ToggleCharacter", "PaperDollFrame") end }, { "spells", "Spellbook", 133741, click = "SpellbookMicroButton", alt = "PlayerSpellsMicroButton" }, { "talents", "Talents", 136222, click = "TalentMicroButton" },
  { "quests", "Quest log", 132172, click = "QuestLogMicroButton", run = function() call("ToggleQuestLog") end }, { "social", "Friends", 132174, run = function() if A.hub.addons.buddysystem and A.hub.addons.buddysystem:Live() then A.hub.addons.buddysystem.Open() else call("ToggleFriendsFrame", 1) end end }, { "guild", "Guild", 135026, click = "GuildMicroButton", run = function() call("ToggleGuildFrame") end },
  { "map", "World map", 134269, run = function() call("ToggleWorldMap") end }, { "mail", "Mail", 133460, run = function() end, mark = function() return HasNewMail() and "!" or nil end }, { "menu", "Game menu", 134400, run = function() if InCombatLockdown() then A:Print("not during a fight.") elseif rawget(_G, "GameMenuFrame") then GameMenuFrame:Show() end end },
  { "line", "A separator", nil },
}
local by = {}
for _, b in ipairs(BUILT) do by[b[1]] = b end
T.BUILT = BUILT
-- one entry of the saved list -> what it is now. e = { k = "game" / "ours" / "item" / "spell" / "macro" / "broker", id }
function T.Get(e)
  if e.k == "game" then local b = by[e.id]; if not b then return end
    local btn = b.click and rawget(_G, b.click) or b.alt and rawget(_G, b.alt)
    return { name = b[2], icon = b[3], line = e.id == "line", run = b[4] or b.run, click = btn and btn.GetName and btn:GetName(), mark = b.mark, ok = btn ~= nil or b[4] ~= nil or b.run ~= nil or e.id == "line" }
  elseif e.k == "ours" then local a = A.hub.addons[e.id]; if not a then return end return { name = a.cfg.name, icon = a.MEDIA .. "icon", own = true, ok = true, run = function() if a.ShelfClick then a.ShelfClick() else a:ToggleWindow() end end, mark = a.ShelfMark }
  elseif e.k == "item" then return { name = C_Item.GetItemNameByID(e.id) or "Item " .. e.id, icon = C_Item.GetItemIconByID(e.id), item = e.id, ok = true, count = function() return C_Item.GetItemCount(e.id) end, tip = function() GameTooltip:SetItemByID(e.id) end }
  elseif e.k == "spell" then return { name = C_Spell.GetSpellName(e.id) or "Spell", icon = C_Spell.GetSpellTexture(e.id), spell = e.id, ok = true, tip = function() GameTooltip:SetSpellByID(e.id) end }
  elseif e.k == "macro" then local n, i = GetMacroInfo(e.id); return n and { name = n, icon = i, macro = n, ok = true } or nil
  elseif e.k == "broker" then local o = T.Brokers()[e.id]; return o and { name = o.label or e.id, icon = o.icon, own = true, ok = true, run = function(btn, f) if o.OnClick then o.OnClick(f, btn) end end } or nil end
end
function T.Brokers() local o = {}; local LS = rawget(_G, "LibStub"); local l = LS and LS("LibDataBroker-1.1", true); if l then for n, d in l:DataObjectIterator() do if d.icon and d.OnClick then o[n] = d end end end return o end
function T.Key(e) return e.k .. ":" .. tostring(e.id) end
-- what the player holds on the mouse
function T.Held()
  local kind, a, _, c = GetCursorInfo()
  if kind == "item" then return { k = "item", id = a } elseif kind == "spell" then return { k = "spell", id = c or a } elseif kind == "macro" then local n = GetMacroInfo(a); return n and { k = "macro", id = n } end
end
-- everything that isn't on the shelf yet
function T.More(have)
  local o = {}
  for _, b in ipairs(BUILT) do local e = { k = "game", id = b[1] }; local t = T.Get(e); if t and t.ok and (b[1] == "line" or not have[T.Key(e)]) then o[#o + 1] = e end end
  for slug in pairs(A.hub.addons) do local e = { k = "ours", id = slug }; if slug ~= "shelflife" and not have[T.Key(e)] then o[#o + 1] = e end end
  for n in pairs(T.Brokers()) do local e = { k = "broker", id = n }; if not have[T.Key(e)] then o[#o + 1] = e end end
  return o
end
