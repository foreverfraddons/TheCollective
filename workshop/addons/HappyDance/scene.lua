A:UseLook("all"); W.items[1] = 1
local old = A.window.body.collectivePage.Open
A.window.body.collectivePage.Open = function(P, i) old(P, i); W.Wait(.1); A.PlayExample(({ "boss", "level", "loot", "exalted" })[i] or "boss") end
