-- Stage Name: the switch, the lamp, the covers, the check page, and the small door other addons ask at.
local _, A = ...
local U, N = A.UI, A.N
local P = A.Plain
local lamp, covers, curtain, held = nil, {}, nil, {}
local PARTS = { { "name", "Your name", "Everywhere the game or an addon writes it." }, { "overhead", "The name over your head", "The game draws it, so it can only be switched off." }, { "alts", "Your other characters", "Every character you have used with Stage Name." }, { "whispers", "What whispers say", "Grey bars instead of the words." }, { "bnet", "Battle.net names", "Friends become Friend 1, Friend 2." },
  { "guild", "Your guild over heads", "Switches guild names over heads off." }, { "others", "Other players", "Everybody gets a part: Player 1, Guildmate 2." }, { "bubbles", "Speech bubbles", "Switches them off. Nobody can change what is in them." }, { "windows", "Keep whisper windows where they are" }, { "chat", "A cover over the chat box" }, { "map", "A cover over the minimap" } }
local defaults = { live = false, alias = "Streamer", login = "always", lamp = true, lampSize = 26, card = "Back in a moment", asked = false, p = { name = true, overhead = true, alts = true, whispers = true, bnet = true, guild = false, others = false, bubbles = false, windows = true, chat = false, map = false } }
local function look(id, name, about, t) local v = {}; for _, p in ipairs(PARTS) do if p[1] ~= "windows" then v["p." .. p[1]] = t[p[1]] or false end end return { id = id, name = name, about = about, values = v } end
local base = { name = true, overhead = true, alts = true, whispers = true, bnet = true }
local function plus(t) local o = A.Copy(base); for k, v in pairs(t) do o[k] = v end return o end
local looks = { look("understudy", "Understudy", "Names are swapped, words become bars. Everything else looks normal.", base), look("curtain", "Curtain", "Covers over the chat and the minimap. Safest, but you can't read them either.", plus({ chat = true, map = true, bubbles = true })),
  look("cast", "Cast list", "Everybody gets a part, not only you.", plus({ others = true, guild = true })), look("mix", "A mix", "Your name and everybody else's, bubbles off, no covers.", plus({ others = true, bubbles = true })) }

-- settings of the game we change, each kept and put back
local CV = { overhead = { "UnitNameOwn", "0" }, guild = { "UnitNamePlayerGuild", "0" }, bubbles = { "chatBubbles", "0" } }
local function cvars()
  local g = A.sv.global; g.was = g.was or {}
  for part, c in pairs(CV) do
    if N.On(part) then if g.was[c[1]] == nil then g.was[c[1]] = C_CVar.GetCVar(c[1]) or "1" end if C_CVar.GetCVar(c[1]) ~= c[2] then pcall(C_CVar.SetCVar, c[1], c[2]) end
    elseif g.was[c[1]] ~= nil then pcall(C_CVar.SetCVar, c[1], g.was[c[1]]); g.was[c[1]] = nil end
  end
end
local function cover(id, target, label)
  local on = N.On(id) and target ~= nil
  local c = covers[id]
  if on and not c then
    c = CreateFrame("Frame", nil, UIParent); c:SetFrameStrata("HIGH"); c:EnableMouse(false); c.bg = U.Flat(c, "bg", 1); c.bg:SetAllPoints(); c.t = U.Text(c, 13, "soft"); c.t:SetPoint("CENTER"); c.t:SetText(label); covers[id] = c
  end
  if on then c:ClearAllPoints(); c:SetPoint("TOPLEFT", target, -4, 4); c:SetPoint("BOTTOMRIGHT", target, 4, -4) end
  if c then c:SetShown(on) end
end
local listeners = {}
local function tags() A.tags = nil; if not N.On("bnet") or not (C_BattleNet and C_BattleNet.GetFriendAccountInfo and rawget(_G, "BNGetNumFriends")) then return end
  local o = {}; for i = 1, (BNGetNumFriends()) or 0 do local f = C_BattleNet.GetFriendAccountInfo(i); local tag = f and P(f.battleTag); if N.Good(tag) then local part = N.Part(tag, "Friend"); o[tag] = part; local short = tag:match("^(.-)#"); if N.Good(short) then o[short] = part end local real = P(f.accountName); if N.Good(real) then o[real] = part end end end A.tags = o end
local function lampDraw()
  if not lamp then
    lamp = CreateFrame("Button", nil, UIParent); lamp:SetFrameStrata("HIGH"); lamp.glow = U.Pic(lamp, "glow", 60, "bad", "BACKGROUND"); lamp.glow:SetPoint("CENTER"); lamp.dot = U.Pic(lamp, "dot", 16, "bad"); lamp.dot:SetPoint("CENTER"); lamp.ring = U.Pic(lamp, "ring", 22, "accent", "OVERLAY"); lamp.ring:SetPoint("CENTER")
    lamp:SetScript("OnClick", function() A:ToggleWindow() end); U.Hint(lamp, "Stage Name is on", "Viewers see your stage name. Click for the settings.")
    A:Piece("lamp", lamp, "Stage Name lamp", 860, 330, { size = "lampSize", on = function() return A.db.lamp end })
  end
  local s = A.db.lampSize; lamp:SetSize(s, s); lamp.dot:SetSize(s * 0.6, s * 0.6); lamp.ring:SetSize(s * 0.86, s * 0.86); lamp.glow:SetSize(s * 2.2, s * 2.2)
  lamp:SetShown(A.db.lamp and (N.On() or A.arranging) or false)
end
local function apply()
  N.active = N.On()
  if N.active then N.Hook(); N.Filters(); tags(); N.Sweep() else N.PutBack() end
  A:Safe("cvars", cvars)
  cover("chat", rawget(_G, "BlahBlahBox") and BlahBlahBox:IsShown() and BlahBlahBox or rawget(_G, "ChatFrame1"), "Chat is covered"); cover("map", rawget(_G, "Minimap"), "Map is covered")
  lampDraw()
  A.hub.nameOf = N.active and N.Name or nil; A.hub.stage = N.active and N.On or nil
  for _, fn in pairs(A.hub.onStage or {}) do A.Try(fn) end
  for _, fn in ipairs(listeners) do A.Try(fn) end
  local CC = rawget(_G, "CommandCenter")
  if type(CC) == "table" and CC.Fire then pcall(CC.Fire, CC, "STREAMER_NAME") end
end
A.Apply_ = apply
function A.GoLive(on) if A.db.live == on then return end A:Set("live", on); apply(); A:Print(on and "on. Viewers see " .. N.Alias() .. "." or "|cffff5c4doff|r. Your real name shows again.") end
-- the extra one: a curtain over the whole screen, at once, also in a fight
function A.Curtain(on)
  if on == nil then on = not (curtain and curtain:IsShown()) end
  if not curtain then
    if not on then return end
    curtain = CreateFrame("Button", nil, UIParent); curtain:SetAllPoints(UIParent); curtain:SetFrameStrata("TOOLTIP"); curtain:SetFrameLevel(900); curtain:RegisterForClicks("AnyUp")
    curtain.bg = U.Flat(curtain, "bg", 1); curtain.bg:SetAllPoints(); curtain.t = U.NameText(curtain, 44, "accent"); curtain.t:SetPoint("CENTER", 0, 20); curtain.s = U.Text(curtain, 14, "soft"); curtain.s:SetPoint("TOP", curtain.t, "BOTTOM", 0, -14); curtain.s:SetText("Click twice, or /curtain")
    curtain:SetScript("OnDoubleClick", function() A.Curtain(false) end)
  end
  curtain.t:SetText(A.db.card); curtain:SetShown(on)
end
function A.OnRefresh() apply() end
function A.OnOff() apply(); A.Curtain(false); if lamp then lamp:Hide() end end
function A.OnArrange() lampDraw() end
A:On("BN_FRIEND_INFO_CHANGED", tags)
A:On("PLAYER_REGEN_ENABLED", function() if N.active then N.Sweep() end end)
A.view = function() return lamp, covers, curtain end

-- ---------------------------------------------------------------- the door for other addons: never throws, also answers when we are off
StageName = { api = 1 }
function StageName:Name(unit, real) if not A.sv then return real end local ok, v = pcall(N.Name, unit, real); if ok then return v end return real end
function StageName:Text(t) if not A.sv then return t end local ok, v = pcall(N.Text, t); if ok then return v end return t end
function StageName:On(part) return A.sv ~= nil and N.On(part) end
function StageName:OnChange(fn) if type(fn) == "function" then listeners[#listeners + 1] = fn end end

-- ---------------------------------------------------------------- the check page: what viewers can still see, told plainly
local function checks()
  local o = {}
  local function add(ok, t) o[#o + 1] = { ok, t } end
  if not N.On() then add("no", "Stage Name is off. Everything shows."); return o end
  add(N.On("name") and "yes" or "no", "Your name in texts, frames and chat")
  add(N.On("overhead") and C_CVar.GetCVar("UnitNameOwn") == "0" and "yes" or "no", "The name over your head")
  add(N.On("whispers") and "yes" or "no", "What whispers say"); add(N.On("bnet") and "yes" or "no", "Battle.net names")
  add(N.On("others") and "yes" or "no", "Names of other players in your chat and frames")
  add(N.On("bubbles") and "yes" or "no", "Speech bubbles")
  add("maybe", "Tooltips, and labels some windows write in their own way: point at your own frame once and look"); add("maybe", "Whispers that were in the chat box before you went on stage"); add("maybe", "Names the game keeps hidden from addons, in dungeons and raids"); add("no", "What you type while you type it, and the mail address line"); add("no", "The character screen and the first moment after logging in"); add("no", "What other people's streams show")
  return o
end
A.Checks = checks
local MARK = { yes = { "tick", "good" }, no = { "cross", "bad" }, maybe = { "ring", "gold" } }
local function checkPage(row)
  local r = { l = {} }
  function r:Read()
    local c = checks()
    for i, x in ipairs(c) do local q = r.l[i]; if not q then q = { U.Pic(row, "tick", 14, "good"), U.Text(row, 13) }; q[1]:SetPoint("TOPLEFT", 14, -8 - (i - 1) * 26); q[2]:SetPoint("LEFT", q[1], "RIGHT", 10, 0); r.l[i] = q end q[1]:SetTexture(U.M .. MARK[x[1]][1]); U.Wear(q[1], MARK[x[1]][2]); q[2]:SetText(x[2]); q[1]:Show(); q[2]:Show() end
    for i = #c + 1, #r.l do r.l[i][1]:Hide(); r.l[i][2]:Hide() end
    r.h = #c * 26 + 14
  end
  function r:Height() r:Read(); return r.h end
  return r
end
local function text(path, label, hint) return { "custom", 44, function(row) local t = U.Text(row, 13); t:SetPoint("LEFT", 14, 0); t:SetText(label); local e = U.Edit(row, 260, hint, function(v) A:Set(path, strtrim(v):sub(1, 40)) end); e:SetPoint("RIGHT", -14, 0); function e:Read() if not e.box:HasFocus() then e.box:SetText(A:Get(path)) end end return e end } end
local hide = { name = "What it hides" }
for _, p in ipairs(PARTS) do hide[#hide + 1] = { "toggle", "p." .. p[1], p[2], hint = p[3] } end
local pages = {
  { name = "On stage", { "custom", 54, function(row) local b; b = U.Button(row, "", 220, function() A.GoLive(not A.db.live) end, 34); b:SetPoint("LEFT", 14, 0); local c = U.Button(row, "Close the curtain", 170, function() A.Curtain(true) end, 34); c:SetPoint("LEFT", b, "RIGHT", 10, 0); function b:Read() b:Mark(A.db.live); b.text:SetText(A.db.live and "On stage. Click to leave" or "Go on stage") end return b end },
    text("alias", "Your stage name"), { "choice", "login", "When you log in", { { "always", "On by itself" }, { "ask", "Ask me" }, { "never", "As I left it, or off" } }, hint = "An addon can't see whether you are live." }, { "toggle", "lamp", "Lamp while it is on" }, text("card", "Words on the curtain") },
  hide, { name = "Check", { "text", "What your viewers can still see right now. Nothing on your screen is for your eyes only." }, { "custom", 200, checkPage } },
}
local function preview(box)
  local q = {}
  for i = 1, 3 do local p = U.Panel(box, "bg", "line", 0.9); p:SetSize(210, 96); p:SetPoint("CENTER", (i - 2) * 226, 0); p.h = U.Text(p, 11, "soft"); p.h:SetPoint("TOPLEFT", 10, -7); q[i] = p; p.l = {}; for k = 1, 3 do p.l[k] = U.Text(p, 12); p.l[k]:SetPoint("TOPLEFT", 10, -24 - (k - 1) * 21); p.l[k]:SetPoint("RIGHT", -8, 0); p.l[k]:SetWordWrap(false) end end
  q[1].h:SetText("Chat"); q[2].h:SetText("Your frame"); q[3].h:SetText("Friends")
  return function()
    local p = A.db.p
    local me, o = p.name and N.Alias() or "Yourname", p.others and "Player 1" or "Tamsin"
    q[1].l[1]:SetText("|cffe0a87f[" .. me .. "]|r on my way"); q[1].l[2]:SetText("|cffe0a87f[" .. o .. "]|r take your time"); q[1].l[3]:SetText("|cffff7fff" .. (p.whispers and "whispers: |cff5a5550==============|r" or "Borin whispers: secret plan|r")); q[2].l[1]:SetText(me); q[2].l[2]:SetText("|cffa6a6a6Over your head: " .. (p.overhead and "nothing" or "Yourname") .. "|r"); q[2].l[3]:SetText("|cffa6a6a6Bubbles " .. (p.bubbles and "off" or "on") .. "|r"); q[3].l[1]:SetText(p.bnet and "Friend 1" or "RealTag"); q[3].l[2]:SetText(p.bnet and "Friend 2" or "OtherTag"); q[3].l[3]:SetText("|cffa6a6a6Map " .. (p.map and "covered" or "shows") .. "|r")
    for i = 1, 3 do q[i]:SetAlpha(i == 1 and p.chat and 0.25 or 1) end
  end
end
SLASH_STAGECURTAIN1 = "/curtain"; SlashCmdList.STAGECURTAIN = function() if A:Live() then A.Curtain() end end
A:Setup({ name = "Stage Name", slug = "stagename", rev = 3, version = "0.2.0", slash = { "stage", "stagename" }, words = "live, curtain", defaults = defaults, looks = looks, pages = pages, preview = preview, previewHeight = 122,
  command = function(w) if w == "live" then A.GoLive(not A.db.live) return true elseif w == "curtain" then A.Curtain() return true end end,
  start = function()
    local g = A.sv.global; g.alts = g.alts or {}; local n = P((UnitName("player"))); if N.Good(n) then g.alts[n] = true end; for a in pairs(g.alts) do if not N.Good(a) then g.alts[a] = nil end end
    C_Timer.After(5, function() if A.db.live then A.sv.global.used = true end end)
    if A.db.login == "always" then A.db.live = true
    elseif A.db.login == "ask" then A.db.live = false
      local b = U.Panel(UIParent, "bg", "accent"); b:SetSize(330, 74); b:SetPoint("TOP", 0, -120); b:SetFrameStrata("DIALOG"); b:EnableMouse(true); local t = U.Text(b, 14); t:SetPoint("TOP", 0, -12); t:SetText("Are you streaming now?")
      local y = U.Button(b, "Yes, go on stage", 140, function() b:Hide(); A.GoLive(true) end); y:SetPoint("BOTTOMLEFT", 14, 10); local no = U.Button(b, "No", 140, function() b:Hide() end); no:SetPoint("BOTTOMRIGHT", -14, 10); if not A.db.on then b:Hide() end A.askBox = b end
  end })
