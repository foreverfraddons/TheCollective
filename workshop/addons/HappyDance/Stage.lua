-- The stage: three shows made of the same few pieces, built once. The game's own animations move them, not a frame script.
local _, A = ...
local U = A.UI
local S = {}
A.Stage = S
local COLOURS = { "e0a87f", "f0c060", "7fb8e0", "8fd18a", "e07f9d", "b79be0" }
local CONFETTI = { few = 24, some = 48, many = 84 }

local function anim(g, kind, d, delay, ...)
  local a = g:CreateAnimation(kind)
  a:SetDuration(d); if delay and delay > 0 then a:SetStartDelay(delay) end
  if kind == "Alpha" then local f, t = ...; a:SetFromAlpha(f); a:SetToAlpha(t) elseif kind == "Translation" then a:SetOffset(...) elseif kind == "Rotation" then a:SetDegrees((...)) elseif kind == "Scale" then local f, t = ...; a:SetScaleFrom(f, f); a:SetScaleTo(t, t) end
  return a
end
-- parent: the screen, or the settings picture (then k makes it small)
function S.New(parent, k)
  local s = CreateFrame("Frame", nil, parent)
  k = k or 1
  s.k = k
  s:SetAllPoints()
  s:EnableMouse(false)
  s:Hide()
  s.banner = CreateFrame("Frame", nil, s); s.banner:SetSize(520 * k, 90 * k)
  s.cloth = s.banner:CreateTexture(nil, "BACKGROUND"); s.cloth:SetTexture(A.MEDIA .. "cloth"); s.cloth:SetAllPoints()
  s.line = s.banner:CreateTexture(nil, "ARTWORK"); s.line:SetColorTexture(U.Hex(U.c.accent)); s.line:SetSize(360 * k, math.max(1, 2 * k)); s.line:SetPoint("CENTER", 0, 4 * k)
  s.title = U.WorldText(s.banner, 26 * k, "text", true); s.title:SetPoint("BOTTOM", s.banner, "CENTER", 0, 6 * k)
  s.sub = U.WorldText(s.banner, 14 * k, "gold"); s.sub:SetPoint("TOP", s.banner, "CENTER", 0, -2 * k)
  s.letters = {}
  s.beams = {}
  for i = 1, 2 do
    local b = s:CreateTexture(nil, "BACKGROUND"); b:SetTexture(A.MEDIA .. "beam"); b:SetSize(230 * k, 760 * k); b:SetPoint("TOP", s, "TOP", (i == 1 and -430 or 430) * k, 60 * k); b:SetVertexColor(U.Hex(COLOURS[i])); b:SetBlendMode("ADD")
    local g = b:CreateAnimationGroup(); g:SetLooping("BOUNCE"); anim(g, "Rotation", 6, 0, i == 1 and 24 or -24); b.g = g
    s.beams[i] = b
  end
  s.ball = s:CreateTexture(nil, "ARTWORK"); s.ball:SetTexture(A.MEDIA .. "ball"); s.ball:SetSize(110 * k, 110 * k)
  s.string = s:CreateTexture(nil, "ARTWORK"); s.string:SetColorTexture(0.75, 0.75, 0.75, 0.8); s.string:SetWidth(math.max(1, 2 * k)); s.string:SetPoint("TOP", s, "TOP"); s.string:SetPoint("BOTTOM", s.ball, "TOP", 0, -3 * k)
  s.spots = {}
  for i = 1, 10 do
    local t = s:CreateTexture(nil, "BACKGROUND"); t:SetTexture(U.M .. "glow"); t:SetSize(150 * k, 110 * k); t:SetVertexColor(U.Hex(COLOURS[i % #COLOURS + 1])); t:SetAlpha(0.3)
    t:SetPoint("CENTER", s, "CENTER", ((i * 367) % 1500 - 750) * k, ((i * 211) % 760 - 420) * k)
    local g = t:CreateAnimationGroup(); g:SetLooping("BOUNCE"); anim(g, "Translation", 5 + i % 3, 0, ((i % 2) * 2 - 1) * 170 * k, 40 * k); t.g = g
    s.spots[i] = t
  end
  s.paper = {}
  s.dancer = CreateFrame("PlayerModel", nil, s); s.dancer:SetSize(230 * k, 300 * k); s.dancer:EnableMouse(false)
  s.prize = CreateFrame("Frame", nil, s); s.prize:SetSize(120 * k, 120 * k)
  s.prize.limbs = s.prize:CreateTexture(nil, "BACKGROUND"); s.prize.limbs:SetTexture(A.MEDIA .. "limbs"); s.prize.limbs:SetAllPoints()
  s.prize.icon = U.Icon(s.prize, 62 * k); s.prize.icon:SetPoint("CENTER", 0, 4 * k)
  local g = s.prize:CreateAnimationGroup(); g:SetLooping("BOUNCE"); anim(g, "Translation", 0.45, 0, 0, 22 * k); anim(g, "Rotation", 0.45, 0, 9); s.prize.g = g
  g = s:CreateAnimationGroup(); anim(g, "Alpha", 0.35, 0, 0, 1); s.fadeIn = g
  g = s:CreateAnimationGroup(); anim(g, "Alpha", 0.6, 0, 1, 0); g:SetToFinalAlpha(true); g:SetScript("OnFinished", function() S.End(s) end); s.fadeOut = g
  s.drop = s.banner:CreateAnimationGroup()
  local up = anim(s.drop, "Translation", 0.001, 0, 0, 60 * k); up:SetOrder(1); local dn = anim(s.drop, "Translation", 0.45, 0, 0, -60 * k); dn:SetOrder(2); dn:SetSmoothing("OUT")
  return s
end
local function confetti(s, n, sides, calm)
  local k = s.k
  for i = 1, calm and 0 or n do
    local t = s.paper[i]
    if not t then
      t = s:CreateTexture(nil, "ARTWORK"); s.paper[i] = t
      t:SetColorTexture(U.Hex(COLOURS[i % #COLOURS + 1])); t:SetSize((5 + i % 4) * k, (9 + i % 5) * k)
      local g = t:CreateAnimationGroup(); g:SetLooping("REPEAT")
      local d = 3.2 + (i * 37 % 20) / 10
      anim(g, "Translation", d, (i * 53 % 30) / 10, ((i * 71) % 120 - 60) * k, -1150 * k); anim(g, "Rotation", d, 0, i % 2 == 0 and 500 or -420)
      t.g = g
    end
    local x = (i * 197) % 1000 / 1000
    if sides then x = x < 0.5 and x * 0.36 or 0.82 + (x - 0.5) * 0.36 end
    t:ClearAllPoints(); t:SetPoint("BOTTOM", s, "TOPLEFT", x * (s:GetWidth() or 1920), (20 + i * 31 % 90) * k)
    t:Show(); t.g:Play()
  end
  for i = (calm and 0 or n) + 1, #s.paper do s.paper[i].g:Stop(); s.paper[i]:Hide() end
end
-- the letters of the party banner hop one after the other
local function hop(s, words, calm)
  local k = s.k
  local x, all = 0, {}
  local n = 0
  for ch in words:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
    n = n + 1
    if n > 40 then break end
    local l = s.letters[n]
    if not l then
      l = U.WorldText(s.banner, 44 * k, "text", true); s.letters[n] = l
      local g = l:CreateAnimationGroup(); g:SetLooping("BOUNCE"); anim(g, "Translation", 0.5, (n % 6) * 0.08, 0, 13 * k); l.g = g
    end
    l:SetText(ch); l:SetTextColor(U.Hex(COLOURS[n % #COLOURS + 1])); l:Show()
    if calm then l.g:Stop() else l.g:Play() end
    local w = ch == " " and 15 * k or (l:GetStringWidth() or 20 * k) + 2 * k
    all[n] = { l, x }; x = x + w
  end
  for i, e in ipairs(all) do e[1]:ClearAllPoints(); e[1]:SetPoint("LEFT", s.banner, "CENTER", e[2] - x / 2, 16 * k) end
  for i = n + 1, #s.letters do s.letters[i]:Hide(); s.letters[i].g:Stop() end
end
-- what = { kind = "nod" / "little" / "party", title, sub, icon, joke }, o = { calm, paper, light, corner, dancer, seconds }
function S.Play(s, what, o)
  S.End(s, true)
  local k, kind, calm = s.k, what.kind, o.calm
  s:SetAlpha(1); s:Show()
  local party, little, nod = kind == "party", kind == "little", kind == "nod"
  s.cloth:SetShown(little); s.line:SetShown(nod)
  s.title:SetShown(not party); s.title:SetText(what.title); s.sub:SetText(what.sub or "")
  s.sub:ClearAllPoints(); s.sub:SetPoint("TOP", s.banner, "CENTER", 0, (party and -20 or little and -6 or -2) * k); U.Wear(s.sub, little and "text" or "gold")
  s.title:ClearAllPoints(); s.title:SetPoint("BOTTOM", s.banner, "CENTER", 0, (little and -8 or 8) * k)
  hop(s, party and (what.joke or what.title) or "", calm)
  confetti(s, nod and math.floor((CONFETTI[o.paper] or 0) / 4) or CONFETTI[o.paper] or 0, not party, calm)
  for _, b in ipairs(s.beams) do b:SetShown(little and not calm); b:SetAlpha(0.3 * o.light); if little and not calm then b.g:Play() end end
  s.ball:SetShown(party); s.string:SetShown(party)
  s.ball:ClearAllPoints(); s.ball:SetPoint("TOP", s, "TOP", -420 * k, -60 * k)
  for _, t in ipairs(s.spots) do t:SetShown(party and not calm); t:SetAlpha(0.32 * o.light); if party and not calm then t.g:Play() end end
  local dance = o.dancer and not nod
  s.dancer:SetShown(dance)
  if dance then
    s.dancer:ClearAllPoints()
    if party then s.dancer:SetPoint("BOTTOM", s, "BOTTOM", what.icon and -150 * k or 0, 130 * k) else s.dancer:SetPoint("BOTTOM" .. o.corner, s, "BOTTOM" .. o.corner, (o.corner == "LEFT" and 40 or -40) * k, 130 * k) end
    s.dancer:SetUnit("player")
    s.dancer:SetAnimation((not calm and (not s.dancer.HasAnimation or s.dancer:HasAnimation(69))) and 69 or 0)        -- (69 = dance)
  end
  s.prize:SetShown(party and what.icon ~= nil)
  if party and what.icon then s.prize.icon:SetTexture(what.icon); s.prize:ClearAllPoints(); s.prize:SetPoint("BOTTOM", s, "BOTTOM", 130 * k, 170 * k); if calm then s.prize.g:Stop() else s.prize.g:Play() end end
  s.fadeIn:Play()
  if not calm and not party then s.drop:Play() end
  s.till = GetTime() + o.seconds
end
function S.End(s, now)
  s.till = nil
  for _, l in ipairs({ s.paper, s.letters, s.spots, s.beams }) do for _, t in ipairs(l) do t.g:Stop() end end
  s.prize.g:Stop(); s.fadeIn:Stop(); s.fadeOut:Stop(); s.drop:Stop()
  s:Hide()
end
