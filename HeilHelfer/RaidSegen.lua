-- Heil-Helfer – Große Segen im Schlachtzugsfenster (NEU 1.5.0)
-- Ein Knopf je 5er-Gruppe. Ein Großer Segen trifft immer alle Spieler einer
-- Klasse im Schlachtzug. Jeder Klick wirkt deshalb auf die naechste Klasse
-- der Gruppe, der ihr Segen noch fehlt. Die Zahl zeigt, was noch offen ist.
-- Ziel und Zauber eines Knopfs lassen sich nur ausserhalb des Kampfes aendern.

local ADDON, ns = ...
local S = {}
ns.RaidSegen = S

local A -- Schnittstelle aus HeilHelfer.lua (wird in S.Init gesetzt)

local KEYS = { "might", "wisdom", "kings" }
-- Symbole der Großen Segen (Datei-Nummern aus dem Spiel 1.60.1)
local GREATER_TEX = { might = 135908, wisdom = 135912, kings = 135993 }
local CLASSES = { "WARRIOR", "ROGUE", "HUNTER", "PRIEST", "MAGE", "WARLOCK", "PALADIN", "DRUID", "SHAMAN" }
-- Startwerte. Macht erhoeht in WoW Forever nur die Nahkampf-Angriffskraft.
local DEFAULT = {
  WARRIOR = "might", ROGUE = "might", HUNTER = "kings",
  PRIEST = "wisdom", MAGE = "wisdom", WARLOCK = "wisdom",
  PALADIN = "kings", DRUID = "kings", SHAMAN = "kings",
}
local RENEW = 60       -- Sekunden: darunter gilt ein Segen als offen
local FULL_SCAN = 3    -- Sekunden: so oft werden alle Buffs neu gelesen

local buttons = {}
local state = {}       -- [GUID oder Name] = { found = { [segen] = { ex } }, single = { ex } }
local dirty = {}
local lastFull, lastRefresh, stale = 0, 0, true
local menu, win
local fakeBless = {}
local L

local function db() return HeilHelferDB end

local DE = {
  TITLE = "Große Segen", GROUP = "Gruppe %d: Große Segen", OPEN = "Noch offen: %d", DONE = "Alle gesegnet",
  LEFT = "Linksklick: %s", ALL = "%s auf alle: %s", ONE = "%s auf %s", RIGHT = "Rechtsklick: Segen wählen",
  FAR = "Gerade ist niemand in Reichweite.", COMBAT = "Im Kampf bleibt der Knopf auf seinem letzten Ziel.",
  NONE_KNOWN = "Noch nicht gelernt.", auto = "Passend zur Klasse", none = "Keiner",
  might = "Macht", wisdom = "Weisheit", kings = "Könige",
  HINT = "Diese Segen wirkt der Knopf im Schlachtzugsfenster, wenn er auf „Passend zur Klasse“ steht.",
  TANK = "Schutzkrieger bekommen Könige (Haupttank oder Tank-Rolle)", RESET = "Startwerte", CLOSE = "Schließen",
  AFTER = "Geht erst nach dem Kampf.",
}
local EN = {
  TITLE = "Greater Blessings", GROUP = "Group %d: Greater Blessings", OPEN = "Still missing: %d", DONE = "Everyone is blessed",
  LEFT = "Left-click: %s", ALL = "%s on all: %s", ONE = "%s on %s", RIGHT = "Right-click: choose a blessing",
  FAR = "Nobody is in range right now.", COMBAT = "In combat the button keeps its last target.",
  NONE_KNOWN = "Not learned yet.", auto = "Best for each class", none = "None",
  might = "Might", wisdom = "Wisdom", kings = "Kings",
  HINT = "The button in the raid window casts these blessings while it is set to \"Best for each class\".",
  TANK = "Protection warriors get Kings (main tank or tank role)", RESET = "Defaults", CLOSE = "Close",
  AFTER = "Only possible after combat.",
}

------------------------------------------------------------
-- Zauber und Einstellungen
------------------------------------------------------------
local function KnowsGreater(k)
  local a = A.ACTION_BY_KEY["g" .. k]
  return A.Knows(a.id, A.ActionName(a)) and true or false
end
local function KnowsSingle(k)
  local a = A.ACTION_BY_KEY[k]
  return A.Knows(a.id, A.ActionName(a)) and true or false
end

function S.ClassBless(cls)
  local t = db().raidBless
  return type(t) == "table" and t[cls] or DEFAULT[cls] or "kings"
end

local function Pick(g)
  local t = db().raidBlessPick
  return type(t) == "table" and t[g] or "auto"
end

local function ClassName(cls)
  return LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[cls] or cls
end

------------------------------------------------------------
-- Buffs lesen
------------------------------------------------------------
local function KeyOf(u)
  local id = A.plain(A.try(UnitGUID, u))
  if type(id) == "string" then return id end
  id = A.plain(A.try(UnitName, u))
  return type(id) == "string" and id or nil
end

local function ReadBless(u)
  if not ns.BannTon.Readable(u) then return nil end
  local names = {}
  for _, k in ipairs(KEYS) do
    names[A.ActionName(A.ACTION_BY_KEY[k])] = { k, false }
    names[A.ActionName(A.ACTION_BY_KEY["g" .. k])] = { k, true }
  end
  local st = { found = {} }
  for i = 1, 60 do
    local a = ns.LH.GetAura(u, i, "HELPFUL")
    if not a then break end
    local n = A.plain(a.name)
    if type(n) ~= "string" then return nil end -- Name geheim: nichts behaupten
    local hit = names[n]
    if hit then
      local ex = A.plain(a.expirationTime)
      ex = type(ex) == "number" and ex > 0 and ex or nil
      local src = A.plain(a.sourceUnit)
      local mine = src ~= nil and (src == "player" or A.plain(A.try(UnitIsUnit, src, "player")) == true) or false
      st.found[hit[1]] = { ex = ex, mine = mine }
      if mine and not hit[2] then st.single = { ex = ex } end
    end
  end
  return st
end

local function Fresh(f, now) return f ~= nil and (f.ex == nil or f.ex - now > RENEW) end

function S.Mark(unit) dirty[unit] = true end

------------------------------------------------------------
-- Wer ist im Schlachtzug?
------------------------------------------------------------
local function IsTank(u, role)
  if role == "MAINTANK" then return true end
  if A.plain(A.try(GetPartyAssignment, "MAINTANK", u)) then return true end
  return A.plain(A.try(UnitGroupRolesAssigned, u)) == "TANK"
end

-- Untergruppe je Platz im Schlachtzug
function S.Subgroups()
  local list, n = {}, A.plain(A.try(GetNumGroupMembers)) or 0
  for i = 1, math.min(type(n) == "number" and n or 0, 40) do
    local _, _, g = A.try(GetRaidRosterInfo, i)
    g = A.plain(g)
    list[i] = type(g) == "number" and g or math.ceil(i / 5)
  end
  return list
end

local function Gather()
  local test = ns.Raid.GetTest and ns.Raid.GetTest()
  local list = {}
  if test then
    for i, d in ipairs(ns.Raid.TestMembers(test)) do
      local b = fakeBless[d.tank and ("tank" .. i) or d.class] or (d.tank and fakeBless[d.class])
      list[i] = { unit = "fake" .. i, name = d.name, cls = d.class, g = d.g, tank = d.tank, usable = not d.dead, near = true,
        fake = i, st = { found = b and { [b] = {} } or {} } }
    end
    return list
  end
  for i, g in ipairs(S.Subgroups()) do
    local u = "raid" .. i
    if A.plain(A.try(UnitExists, u)) then
      local _, c = A.try(UnitClass, u)
      local role = select(10, A.try(GetRaidRosterInfo, i))
      local key = KeyOf(u)
      list[#list + 1] = { unit = u, name = A.plain(A.try(UnitName, u)) or u, cls = A.plain(c), g = g, key = key,
        tank = IsTank(u, A.plain(role)), near = A.InRange(u) and true or false,
        usable = not A.plain(A.try(UnitIsDeadOrGhost, u)) and A.plain(A.try(UnitIsConnected, u)) ~= false
          and A.plain(A.try(UnitIsVisible, u)) ~= false,
        st = key and state[key] or nil }
    end
  end
  return list
end

------------------------------------------------------------
-- Was ist in einer Gruppe noch offen?
-- Ergebnis: Liste aus { k, greater, cls, m (Ziel), far }
------------------------------------------------------------
function S.Tasks(list, g, now)
  local pick, tasks, ones, seen = Pick(g), {}, {}, {}
  for _, me in ipairs(list) do
    local c = me.cls
    if me.g == g and c and not seen[c] then
      seen[c] = true
      local k = pick ~= "auto" and pick or S.ClassBless(c)
      if k ~= "none" then
        local greater = KnowsGreater(k)
        local tankRule = pick == "auto" and c == "WARRIOR" and k ~= "kings" and db().raidBlessTank ~= false and KnowsSingle("kings")
        local open, tankOpen, raidOpen, near, any = false, false, false, nil, nil
        for _, m in ipairs(list) do
          if m.cls == c and m.usable then
            local special = tankRule and m.tank
            local st = m.st -- nil: nicht lesbar, also nichts behaupten
            local missing
            if special then
              missing = st and not Fresh(st.found.kings, now)
              if missing and m.g == g then
                tankOpen = true
                ones[#ones + 1] = { k = "kings", cls = c, m = m, far = not m.near }
              end
            else
              -- Ein Einzelsegen von dir gilt als Absicht und bleibt (nur bei Großen Segen)
              missing = st and not Fresh(st.found[k], now) and not (greater and Fresh(st.single, now))
              if missing then
                raidOpen = true
                if m.g == g then
                  open = true
                  if not greater and KnowsSingle(k) then ones[#ones + 1] = { k = k, cls = c, m = m, far = not m.near } end
                end
              end
            end
            if m.near and (not near or (m.g == g and near.g ~= g)) then near = m end
            any = any or m
          end
        end
        -- Erst die Krieger mit dem Großen Segen, sonst ueberschriebe er beim Schutzkrieger die Könige
        if greater and (open or (tankOpen and raidOpen)) then
          tasks[#tasks + 1] = { k = k, greater = true, cls = c, m = near or any, far = not near }
        end
      end
    end
  end
  for _, t in ipairs(ones) do tasks[#tasks + 1] = t end
  return tasks
end

local function SpellOf(t) return A.ACTION_BY_KEY[(t.greater and "g" or "") .. t.k] end

local function TaskText(t)
  local n = A.DisplayName(SpellOf(t))
  if t.greater then return L.ALL:format(n, ClassName(t.cls)) end
  return L.ONE:format(n, tostring(t.m.name))
end

------------------------------------------------------------
-- Knoepfe
------------------------------------------------------------
local function ShowTip(b)
  if not db().tooltip then return end
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  GameTooltip:SetText(L.GROUP:format(b.g))
  local pick = Pick(b.g)
  GameTooltip:AddLine(L[pick] or pick, 0.7, 0.7, 0.7)
  if not b.known then
    GameTooltip:AddLine(L.NONE_KNOWN, 1, 0.3, 0.3)
  elseif b.task then
    GameTooltip:AddLine(L.OPEN:format(b.open or 0), 1, 0.8, 0.2)
    for i = 1, math.min(#b.list, 6) do GameTooltip:AddLine("- " .. TaskText(b.list[i]), 1, 1, 1) end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.LEFT:format(TaskText(b.task)), 0.6, 0.8, 1)
    if b.task.far then GameTooltip:AddLine(L.FAR, 1, 0.5, 0.3) end
  else
    GameTooltip:AddLine(L.DONE, 0.6, 1, 0.6)
  end
  GameTooltip:AddLine(L.RIGHT, 0.6, 0.8, 1)
  if InCombatLockdown() then GameTooltip:AddLine(L.COMBAT, 0.7, 0.7, 0.7, true) end
  GameTooltip:Show()
end

local function SetPick(g, k)
  if type(db().raidBlessPick) ~= "table" then db().raidBlessPick = {} end
  db().raidBlessPick[g] = k ~= "auto" and k or nil
  S.Refresh()
end

local function OpenMenu(b)
  if not menu then
    menu = CreateFrame("Frame", "HeilHelferRaidBlessMenu", UIParent)
    menu:SetFrameStrata("DIALOG")
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    local bg = menu:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.06, 0.07, 0.09, 0.98)
    menu.rows = {}
    for i, k in ipairs({ "auto", "might", "wisdom", "kings", "close" }) do
      local r = CreateFrame("Button", nil, menu)
      r:SetSize(168, 22)
      r:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 22)
      r.hl = r:CreateTexture(nil, "BACKGROUND")
      r.hl:SetAllPoints()
      r.hl:SetColorTexture(0.35, 0.65, 1, 0.3)
      r.icon = r:CreateTexture(nil, "ARTWORK")
      r.icon:SetSize(18, 18)
      r.icon:SetPoint("LEFT", 2, 0)
      r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
      if GREATER_TEX[k] then r.icon:SetTexture(GREATER_TEX[k]) else r.icon:Hide() end
      r.fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      r.fs:SetPoint("LEFT", 26, 0)
      r.fs:SetText(k == "close" and L.CLOSE or L[k])
      r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
      r:SetScript("OnClick", function()
        menu:Hide()
        if k == "close" then return end
        if InCombatLockdown() then A.Print(L.AFTER) return end
        SetPick(menu.g, k)
      end)
      r.k = k
      menu.rows[i] = r
    end
    menu:SetSize(176, 8 + 5 * 22)
    menu:Hide()
  end
  if menu:IsShown() and menu.g == b.g then menu:Hide() return end
  menu.g = b.g
  for _, r in ipairs(menu.rows) do
    r.hl:SetShown(r.k == Pick(b.g))
    r:SetAlpha((r.k == "auto" or r.k == "close" or KnowsGreater(r.k) or KnowsSingle(r.k)) and 1 or 0.4)
  end
  menu:ClearAllPoints()
  menu:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, -3)
  menu:Show()
  GameTooltip:Hide()
end

local function MakeButton(parent, g)
  local b = CreateFrame("Button", "HeilHelferRaidBless" .. g, parent, "SecureActionButtonTemplate")
  b.g = g
  b.list = {}
  b:SetSize(18, 18)
  b:SetFrameStrata("MEDIUM")
  b:RegisterForClicks("AnyUp", "AnyDown")
  b.border = b:CreateTexture(nil, "BORDER")
  b.border:SetPoint("TOPLEFT", -1, 1)
  b.border:SetPoint("BOTTOMRIGHT", 1, -1)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
  b.count:SetPoint("BOTTOMRIGHT", 3, -3)
  pcall(b.count.SetFont, b.count, STANDARD_TEXT_FONT, 11, "OUTLINE")
  b.count:SetTextColor(1, 0.82, 0.25)
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:HookScript("OnEnter", ShowTip)
  b:HookScript("OnLeave", function() GameTooltip:Hide() end)
  b:HookScript("OnClick", function(self, mouse, down)
    if down then return end
    if mouse == "RightButton" then
      if InCombatLockdown() then A.Print(L.AFTER) return end
      OpenMenu(self)
    elseif mouse == "LeftButton" and self.task and self.task.m.fake then
      -- Raid-Test: nur vorfuehren, es wird nichts gewirkt
      local t = self.task
      if t.greater then
        fakeBless[t.cls] = t.k
        for k in pairs(fakeBless) do if t.cls == "WARRIOR" and k:find("^tank") then fakeBless[k] = nil end end
      else
        fakeBless[t.m.tank and ("tank" .. t.m.fake) or t.cls] = t.k
      end
      S.Refresh()
      ShowTip(self)
    end
  end)
  return b
end

-- Ziel, Zauber und Aussehen aller Knoepfe (nur ausserhalb des Kampfes)
function S.Refresh()
  if not A or InCombatLockdown() then return end
  local now = GetTime()
  local list = Gather()
  local known = false
  for _, k in ipairs(KEYS) do known = known or KnowsGreater(k) or KnowsSingle(k) end
  for g, b in ipairs(buttons) do
    local tasks = S.Tasks(list, g, now)
    local t
    for _, x in ipairs(tasks) do if not x.far then t = x break end end
    t = t or tasks[1]
    b.list, b.task, b.open, b.known = tasks, t, #tasks, known
    local macro = t and not t.m.fake and ("/cast [@" .. t.m.unit .. "] " .. A.ActionName(SpellOf(t))) or nil
    if macro ~= b.macro then
      b.macro = macro
      b:SetAttribute("type1", macro and "macro" or nil)
      b:SetAttribute("macrotext1", macro)
    end
    local pick = Pick(g)
    local k = t and t.k or (pick ~= "auto" and pick) or "kings"
    b.icon:SetTexture((t and not t.greater) and A.BLESS_TEX[k] or GREATER_TEX[k])
    b.icon:SetDesaturated(not t)
    b.icon:SetAlpha(t and (t.far and 0.5 or 1) or 0.4)
    if t then b.border:SetColorTexture(1, 0.78, 0.15, t.far and 0.5 or 1) else b.border:SetColorTexture(0, 0, 0, 0.6) end
    b.count:SetText(t and tostring(#tasks) or "")
  end
  stale = false
  lastRefresh = now
end

-- Laeuft alle 0,1 s. Im Kampf bleibt der letzte sichere Stand stehen.
function S.Scan()
  if not A or InCombatLockdown() then return end
  if ns.Raid.GetTest() then return end
  if not A.plain(A.try(IsInRaid)) then return end
  local now = GetTime()
  local full = now - lastFull >= FULL_SCAN
  if full then lastFull = now end
  if full or next(dirty) then
    local me = dirty.player
    for i = 1, #S.Subgroups() do
      local u = "raid" .. i
      if full or dirty[u] or (me and A.plain(A.try(UnitIsUnit, u, "player"))) then
        local key = KeyOf(u)
        local st = key and ReadBless(u)
        if st then state[key] = st; stale = true end
      end
    end
    dirty = {}
  end
  if stale or now - lastRefresh >= 0.5 then S.Refresh() end
end

-- Symbol fuer die Kachel: dein Segen auf dieser Person (oder nil)
function S.TileIcon(u, fake)
  if fake then
    local k = fake.tank and fake.index and fakeBless["tank" .. fake.index] or fakeBless[fake.class]
    return k and A.BLESS_TEX[k] or nil
  end
  local key = u and KeyOf(u)
  local st = key and state[key]
  if not st then return nil end
  for _, k in ipairs(KEYS) do
    local f = st.found[k]
    if f and f.mine and (not f.ex or f.ex > GetTime()) then return A.BLESS_TEX[k] end
  end
  return nil
end

-- Platz der Knoepfe (nur ausserhalb des Kampfes, aus Raid.lua)
function S.Place(g, parent, x, y)
  local b = buttons[g]
  if not x then b:Hide() return end
  b:ClearAllPoints()
  b:SetPoint("TOPRIGHT", parent, "TOPLEFT", x, y)
  b:Show()
end

function S.ResetTest() fakeBless = {}; stale = true; S.Refresh() end

------------------------------------------------------------
-- Einstellungen: welche Klasse bekommt welchen Segen?
------------------------------------------------------------
function S.ToggleWindow()
  if not A then return end
  if win and win:IsShown() then win:Hide() return end
  if not win then
    win = CreateFrame("Frame", "HeilHelferRaidBlessOptions", UIParent)
    win:SetSize(360, 400)
    win:SetPoint("CENTER")
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetMovable(true)
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function() win:StartMoving() end)
    win:SetScript("OnDragStop", function() win:StopMovingOrSizing() end)
    if UISpecialFrames then table.insert(UISpecialFrames, "HeilHelferRaidBlessOptions") end
    local bg = win:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.06, 0.07, 0.09, 0.98)
    local title = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText(L.TITLE)
    local x = CreateFrame("Button", nil, win, "UIPanelCloseButton")
    x:SetPoint("TOPRIGHT", 2, 2)
    local hint = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 14, -34)
    hint:SetWidth(332)
    hint:SetJustifyH("LEFT")
    hint:SetText(L.HINT)
    win.rows = {}
    local order = { "might", "wisdom", "kings", "none" }
    for i, c in ipairs(CLASSES) do
      local y = -70 - (i - 1) * 26
      local fs = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      fs:SetPoint("TOPLEFT", 18, y - 5)
      fs:SetText(ClassName(c))
      local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
      if cc then fs:SetTextColor(cc.r, cc.g, cc.b) end
      local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
      b:SetSize(150, 22)
      b:SetPoint("TOPRIGHT", -18, y)
      b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      b.Update = function() b:SetText(L[S.ClassBless(c)]) end
      b:SetScript("OnClick", function(_, mouse)
        local idx = 1
        for n, k in ipairs(order) do if k == S.ClassBless(c) then idx = n end end
        idx = (idx - 1 + (mouse == "RightButton" and -1 or 1)) % #order + 1
        if type(db().raidBless) ~= "table" then db().raidBless = {} end
        db().raidBless[c] = order[idx]
        b.Update()
        S.Refresh()
      end)
      win.rows[i] = b
    end
    local cb = CreateFrame("CheckButton", nil, win, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    cb:SetPoint("TOPLEFT", 14, -308)
    local cfs = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    cfs:SetPoint("LEFT", cb, "RIGHT", 4, 1)
    cfs:SetWidth(300)
    cfs:SetJustifyH("LEFT")
    cfs:SetText(L.TANK)
    cb:SetScript("OnClick", function(self) db().raidBlessTank = self:GetChecked() and true or false; S.Refresh() end)
    win.tank = cb
    local reset = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    reset:SetSize(120, 24)
    reset:SetPoint("BOTTOM", 0, 14)
    reset:SetText(L.RESET)
    reset:SetScript("OnClick", function()
      db().raidBless, db().raidBlessTank = nil, true
      win.Update()
      S.Refresh()
    end)
    win.Update = function()
      for _, b in ipairs(win.rows) do b.Update() end
      win.tank:SetChecked(db().raidBlessTank ~= false)
    end
    win:SetScript("OnShow", win.Update)
    win:Hide()
  end
  win:Show()
end

function S.Init(api, parent)
  A = api
  L = A.IS_DE and DE or EN
  for g = 1, 8 do buttons[g] = MakeButton(parent, g) end
end
