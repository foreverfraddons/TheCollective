for _, h in ipairs({ "repair", "restock", "feed", "cross", "fish" }) do A:Set("h." .. h, true) end
W.known[7731] = true; W.spells[7731] = { name = "Fishing" }; ClearOverrideBindings = function() end; SetOverrideBindingClick = function() end
W.items[5] = { id = 5, name = "Rune of Teleportation" }; A.db.stock[5] = 20
local old, v = A.window.body.collectivePage.Open, { "moment", "tiles", "say" }
