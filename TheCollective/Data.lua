-- What there is: the addons, the colours, the layouts for the whole screen.
local _, A = ...
local S = {}
A.S = S
-- slug (ours on the shared base) or folder(s) + slash words (the ones that already stood alone)
S.GROUPS = {
  { "On the screen", { "eyecontact", "keyline", "anysecond", "baseline", "secondnature", { "Toque", "The bars over everybody's heads", { "Toque", "CCPlates", "Overhead" }, { "toque", "ccplates" } } } },
  { "Group and fight", { "everybodyin", "badidea", "convene", { "HealAssist", "Healing frames", { "HealAssist" }, { "healassist" } }, "tally", { "LeaderLockbox", "For who leads the raid", { "LeaderLockbox" }, { "lockbox", "leaderlockbox" } }, { "Radialz", "A wheel of buttons", { "Radialz" }, { "radialz" } } } },
  { "Talk and people", { "blahblah", "buddysystem", { "Psst!", "Whispers", { "Psst", "PsstMessenger", "CCMessenger" }, { "psst", "psstmsg", "ccmsg" } }, { "Lexicon", "Chat in your language", { "LexiconChat" }, { "lexicon" } } } },
  { "Quests and roads", { { "Questicus", "Quests, step by step", { "Questicus" }, { "questicus" } }, { "EverArrow", "The arrow that knows the way", { "EverArrow" }, { "everarrow" } }, { "EyeKneed", "I need a trainer, food, repairs", { "EyeKneed" }, { "eyekneed" } } } },
  { "Quality of life", { "goodhabits", { "Item Right-Click Menu", "A menu on items", { "ItemRightClickMenu" }, { "itemmenu" } }, { "Nudge", "Reminders", { "Nudge", "CCReminders" }, { "nudge", "ccrem" } } } },
  { "Bags and work", { "shelflife", "tidbits", { "B.O.A.B.", "Your bags", { "BOAB", "CCBOAB" }, { "boab" } }, { "AltOrders", "Work for your other characters", { "AltOrders" }, { "altorders" } }, { "MeFirst", "Auctions", { "MeFirst" }, { "mefirst" } }, { "Junk Drawer", "Buttons in one box", { "JunkDrawer", "CCButtonBox" }, { "junk", "ccbox" } } } },
  { "Looks and fun", { "freshpaint", "stagename", "happydance", "cattoy", { "Say Cheese", "Pictures", { "SayCheese", "CCPhotographer" }, { "saycheese", "ccphoto" } }, { "Welcome Mat", "Your login screen", { "WelcomeMat" }, { "welcomemat" } } } },
}
S.ABOUT = { eyecontact = "You, your target, bosses, and your own bars", keyline = "Action bars", anysecond = "Cooldowns", baseline = "Buffs before the fight", secondnature = "What your class can answer with", everybodyin = "Party and raid", badidea = "Who they are angry at", tally = "Damage and healing numbers", convene = "Summons for warlocks", blahblah = "Chat", buddysystem = "Friends", shelflife = "Icons at the edge", tidbits = "Small facts in a bar", goodhabits = "Chores done for you", freshpaint = "The game's own windows", cattoy = "Your mouse", stagename = "For streamers", happydance = "Little celebrations" }
-- the list at the left says plainly what each addon does; under the one you click stands its own name and what it is for.
S.ROLES = {
  eyecontact = { "Unit frames", "You, your target, focus, pet and bosses, and your own bars close to your character." }, keyline = { "Action bars", "Your spells on up to ten bars, with the key under each button." },
  anysecond = { "Cooldowns", "What is coming back and when: spells, trinkets, potions and buffs." }, baseline = { "Buffs and rotation", "What is missing before a fight, your casts on a line, and what to press next." }, secondnature = { "Class tools", "Lights up what you can answer with, puts it on one key, and picks lockboxes." }, Toque = { "Nameplates", "The bars over everybody's heads." },
  everybodyin = { "Party and raid frames", "Your group: who is hurt, far away, dead or not ready." }, badidea = { "Threat meter", "Who the monster is after, and a warning before you pull it." }, convene = { "Summoning", "For warlocks: who waits for a summon, one click each." },
  HealAssist = { "Healing frames", "Frames to heal with, one click per spell." }, tally = { "Damage meter", "Damage and healing of your group, live, and the spells behind it." }, LeaderLockbox = { "Raid leading", "Plans, marks and notes for who leads." }, Radialz = { "Radial menu", "A wheel of buttons around your mouse." },
  blahblah = { "Chat", "The chat box with your own tabs, search and copy." }, buddysystem = { "Friends list", "Friends, guild and people you met, in one window." }, ["Psst!"] = { "Whispers", "Each whisper in a window of its own." }, Lexicon = { "Chat translator", "Reads and writes chat in your language." },
  Questicus = { "Questing", "What to do next, step by step." }, EverArrow = { "Directions", "The arrow that knows the way." }, EyeKneed = { "Service finder", "The nearest trainer, food, repairs and more." },
  shelflife = { "Dock", "A row of icons at the edge of the screen." }, tidbits = { "Data bars", "Gold, bags, gear, clock and more in a slim bar." }, goodhabits = { "Comforts and courtesies", "Repairs, looting, fishing, restocking, and courtesies for strangers." }, ["B.O.A.B."] = { "Bags", "All your bags in one window." }, AltOrders = { "Alt orders", "Work and mats between your own characters." },
  MeFirst = { "Auction alerts", "Tells you when somebody posts ahead of you." }, ["Item Right-Click Menu"] = { "Item menu", "More to do when you right-click an item." }, Nudge = { "Reminders", "Reminds you of what you asked it to." }, ["Junk Drawer"] = { "Button box", "Loose addon buttons in one box." },
  freshpaint = { "Window skins", "The game's own windows in our look, and movable." }, stagename = { "Streamer mode", "Covers names and whispers while you stream." }, happydance = { "Celebrations", "A short show for a boss, a level or a good drop." }, cattoy = { "Cursor", "Rings, trails and a laser pointer round your mouse." }, ["Say Cheese"] = { "Photo mode", "Takes pictures without the interface." }, ["Welcome Mat"] = { "Login and AFK screen", "What you see when you log in or step away." },
}
S.ORDER = {}
for _, g in ipairs(S.GROUPS) do for _, x in ipairs(g[2]) do if type(x) == "string" then S.ORDER[#S.ORDER + 1] = x end end end
-- colours of every window and bar. Copper is how everything starts.
S.COLOURS = {
  { id = "copper", name = "Copper", p = {} },
  { id = "slate", name = "Slate", p = { bg = "11151a", panel = "1a2028", line = "33404d", accent = "8fb8dc", gold = "f0c060", head = "0a0d11", foot = "06080a", chosen = "22364a", button = "cfe4f7" } },
  { id = "moss", name = "Moss", p = { bg = "111510", panel = "1a2019", line = "37422f", accent = "a3c980", gold = "e8d06a", head = "0a0d09", foot = "060806", chosen = "2a3a20", button = "ddf0c4" } },
  { id = "wine", name = "Wine", p = { bg = "160f12", panel = "22181c", line = "46303a", accent = "e08fa4", gold = "f0c060", head = "0e080a", foot = "080506", chosen = "42202c", button = "ffd9e2" } },
  { id = "ink", name = "Ink", p = { bg = "000000", panel = "101010", line = "4a4a4a", accent = "ffffff", gold = "ffd75e", head = "000000", foot = "000000", chosen = "333333", button = "ffffff" } },
}
local BARS = { bar1 = { 0, -474 }, bar2 = { 0, -410 }, bar3 = { 0, -346 }, bar4 = { 930, 0 }, stance = { -210, -290 }, pet = { 480, -474 }, xp = { 0, -514 } }
local function rest(o) for k, v in pairs({ keyline = { "base", BARS, v = { xp = false } }, tidbits = { "strip" }, shelflife = { "plank", v = { edge = "TOP", size = 36 } }, blahblah = { "panel" }, freshpaint = { "quiet", v = { sheet = "sheet" } }, badidea = { "rows", { rows = { 770, -330 }, lane = { 0, 250 }, feet = { 0, -120 }, warn = { 0, 145 } } }, tally = { "solid", { m1 = { 770, -150 }, m2 = { 522, -150 }, m3 = { 770, 48 }, m4 = { 522, 48 } } } }) do if o[k] == nil then o[k] = v end end return o end
S.LAYOUTS = {
  { id = "side", name = "Side by side", short = "You left, target right, bars between", about = "You at the left, your target at the right, what you run on in between.", set = rest({
    eyecontact = { "side", { player = { -330, -205 }, target = { 330, -205 }, targettarget = { 545, -190 }, focus = { -545, 40 }, pet = { -545, -190 }, boss = { 640, 190 } } },
    runningonempty = { "stack" }, anysecond = { "rows", { main = { 0, 0 - 118 }, util = { 0, -80 }, buffs = { 0, 90 }, extra = { 330, -290 }, bars = { 330, 0 } } }, baseline = { "line", { home = { 0, 200 } } },
    everybodyin = { "mix", { party = { -780, 90 }, r10 = { -720, 90 }, r20 = { -720, 60 }, r40 = { -760, 60 }, fav = { -480, 200 }, pets = { -540, 130 }, bar = { 0, 330 } } } }) },
  { id = "close", name = "Close in", short = "Curves around your character", about = "Everything for the fight right beside your character. The edges stay empty.", set = rest({
    eyecontact = { "arcs", { player = { -164, -45 }, target = { 164, -45 }, targettarget = { 360, -150 }, focus = { -480, 60 }, pet = { -360, -150 }, boss = { 640, 190 } } },
    runningonempty = { "arcs", { mana = { -90, -20 }, five = { -74, -20 }, gcd = { 74, -20 }, swing = { 90, -20 }, points = { 0, -238 }, cast = { 0, -258 }, totems = { 0, -282 } } }, anysecond = { "rows", { main = { 0, -255 }, util = { 0, -290 }, buffs = { 0, 90 }, extra = { 330, -290 }, bars = { 330, 0 } } }, baseline = { "bare", { home = { 0, 200 } } },
    everybodyin = { "mix", { party = { -780, 90 }, r10 = { -720, 90 }, r20 = { -720, 60 }, r40 = { -760, 60 }, fav = { -480, 200 }, pets = { -540, 130 }, bar = { 0, 330 } } }, blahblah = { "air" }, tidbits = { "quiet" } }) },
  { id = "healer", name = "Healer", short = "Your group in the middle", about = "Your group in the middle, where you look all the time. You and your target at its sides.", set = rest({
    eyecontact = { "side", { player = { -430, -205 }, target = { 430, -205 }, targettarget = { 645, -190 }, focus = { 430, -90 }, pet = { -645, -190 }, boss = { 640, 190 } } },
    runningonempty = { "stack", { points = { 0, -44 }, health = { 0, -60 }, power = { 0, -78 }, mana = { 0, -93 }, five = { 0, -102 }, gcd = { 0, -108 }, swing = { 0, -116 }, cast = { 0, -134 }, totems = { 0, 30 } } }, anysecond = { "rows", { main = { 0, -20 + 100 }, util = { 0, 120 }, buffs = { 0, 158 }, extra = { 430, -290 }, bars = { 430, 0 } } }, baseline = { "line", { home = { 0, 220 } } },
    everybodyin = { "seats", { party = { 0, -240 }, r10 = { 0, -240 }, r20 = { 0, -235 }, r40 = { 0, -228 }, fav = { -480, 100 }, pets = { -430, -90 }, bar = { 0, 330 } } } }) },
  { id = "face", name = "Face to face", short = "Two big portraits in the middle", about = "Big pictures in the middle, looking at each other.", set = rest({
    eyecontact = { "face", { player = { -174, -200 }, target = { 174, -200 }, targettarget = { 430, -170 }, focus = { -560, 40 }, pet = { -430, -170 }, boss = { 640, 190 } } },
    runningonempty = { "stack", { points = { 0, -24 }, health = { 0, -40 }, power = { 0, -58 }, mana = { 0, -73 }, five = { 0, -82 }, gcd = { 0, -88 }, swing = { 0, -96 }, cast = { 0, -114 }, totems = { 0, 40 } } }, anysecond = { "rows", { main = { 0, 90 }, util = { 0, 130 }, buffs = { 0, 170 }, extra = { 430, -290 }, bars = { 430, 0 } } }, baseline = { "line", { home = { 0, 230 } } },
    everybodyin = { "mix", { party = { -780, 90 }, r10 = { -720, 90 }, r20 = { -720, 60 }, r40 = { -760, 60 }, fav = { -480, 200 }, pets = { -540, 130 }, bar = { 0, 330 } } } }) },
  { id = "little", name = "Almost nothing", short = "Thin lines, no panels", about = "Thin lines, loose words. Your own frame steps back while nothing happens.", set = rest({
    eyecontact = { "quiet", { player = { -290, -230 }, target = { 290, -230 }, targettarget = { 480, -240 }, focus = { -480, 60 }, pet = { -480, -240 }, boss = { 640, 190 } }, v = { idle = true } },
    runningonempty = { "rail" }, anysecond = { "wings", { left = { -260, -60 }, right = { 260, -60 }, extra = { 330, -300 }, bars = { 330, 0 } } }, baseline = { "bare", { home = { 0, 200 } } },
    everybodyin = { "calm", { party = { -780, 90 }, r10 = { -720, 90 }, r20 = { -720, 60 }, r40 = { -760, 60 }, fav = { -480, 200 }, pets = { -540, 130 }, bar = { 0, 330 } } }, blahblah = { "air" }, tidbits = { "quiet" }, tally = { "quiet", { m1 = { 770, -150 }, m2 = { 522, -150 }, m3 = { 770, 48 }, m4 = { 522, 48 } } }, shelflife = { "line", v = { edge = "TOP", size = 34, hide = true } } }) },
}
-- the moments that can bring their own profile, the narrowest first
S.WHEN = { { "bg", "In a battleground" }, { "raid20", "In a raid of more than 10" }, { "raid", "In any raid" }, { "dungeon", "In a dungeon" }, { "party", "In a party" }, { "town", "In a town or an inn" } }
S.NAMES = { eyecontact = "Eye Contact", keyline = "Keyline", anysecond = "Any Second", baseline = "Baseline", secondnature = "Second Nature", everybodyin = "Everybody In", badidea = "Bad Idea", tally = "Tally", convene = "Convene", blahblah = "Blah Blah", buddysystem = "Buddy System", shelflife = "Shelf Life", tidbits = "Tidbits", goodhabits = "Good Habits", freshpaint = "Fresh Paint", cattoy = "Cat Toy", stagename = "Stage Name", happydance = "Happy Dance" }
