--# a boss in a fight waits, ends up in one show with the rest, and a new fight stops it
W.maybe.LOOT_ITEM_SELF, W.maybe.LOOT_ITEM_SELF_MULTIPLE, W.maybe.LOOT_ITEM_PUSHED_SELF, W.maybe.LOOT_ITEM_PUSHED_SELF_MULTIPLE = 1, 1, 1, 1
LOOT_ITEM_SELF = "You receive loot: %s."; LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
W.items[17] = { id = 17, name = "Cinderwake Blade", q = 4 }; W.items[18] = { id = 18, name = "Rag", q = 1 }
--START
W.Fight(true)
W.Event("ENCOUNTER_END", 7, "Old Gravemaw", 1, 5, 1)
W.Event("CHAT_MSG_LOOT", "You receive loot: |cffa335ee|Hitem:17::::|h[Cinderwake Blade]|h|r.")
W.Event("CHAT_MSG_LOOT", "You receive loot: |cffffffff|Hitem:18::::|h[Rag]|h|rx3.")
W.Event("CHAT_MSG_LOOT", W.Hide("x")); W.Wait(3)
assert(A.StageFrame() == nil, "nothing during a fight")
W.Fight(false); W.Wait(1); assert(A.StageFrame() == nil); W.Wait(1.5)
local s = A.StageFrame(); assert(s and s:IsShown()); assert(s.title:GetText() == "Old Gravemaw"); assert(s.sub:GetText() == "Also: Cinderwake Blade", s.sub:GetText())
assert(#A.char_().book == 2)
W.Fight(true); assert(not s:IsShown()); W.Fight(false); W.Wait(3); assert(not s:IsShown()); assert(A:Running() == 0)
--# a show ends by itself, party letters and prize
A:Set("m.level", "party"); W.Event("PLAYER_LEVEL_UP", 40); W.Wait(2.3)
local s = A.StageFrame(); assert(s:IsShown() and s.ball:IsShown()); W.Wait(9.5); assert(not s:IsShown()); assert(A:Running() == 0)
A:Set("levels", "ten"); W.Event("PLAYER_LEVEL_UP", 41); W.Wait(3); assert(not s:IsShown())
--# exalted: old ones are not celebrated, new ones are
W.fac = { { factionID = 5, name = "Old", reaction = 8 }, { factionID = 6, name = "New", reaction = 7 } }
C_Reputation = { GetNumFactions = function() return #W.fac end, GetFactionDataByIndex = function(i) return W.fac[i] end }
--START
A:Set("m.exalted", "nod"); W.fac[2].reaction = 8; W.Event("UPDATE_FACTION"); W.Wait(2.5)
local s = A.StageFrame(); assert(s and s.title:GetText() == "New")
--# play buttons in the settings
A:ToggleWindow(); for _, m in ipairs({ "boss", "loot", "level" }) do A.PlayExample(m); W.Wait(0.5) end; W.Wait(10)
SlashCmdList.HAPPYDANCE("now"); W.Wait(1); assert(A.StageFrame():IsShown())
