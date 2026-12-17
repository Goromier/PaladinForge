------------------------------------------------------------
-- Addon Schmiede: Paladin (Paladin Forge) – Kern
-- Ein Menue fuer alle Paladin-Addons der Addon-Schmiede:
--  * Rolle waehlen (Heilen / Tank / Vergelter) -> passende Module an
--  * jedes Modul einzeln an/aus, Status, Knopf "Oeffnen"
--  * Minimap-Knopf, /paladin, Eintrag unter Optionen > AddOns
-- Die Module sind die bekannten Einzel-Addons (gleiche Ordner,
-- gleiche Einstellungen). Ein-/Ausschalten wirkt nach /reload.
------------------------------------------------------------
local ADDON = ...
local VERSION = "0.6.0"

local CLIENT_DE = (GetLocale() == "deDE")
local IS_DE = CLIENT_DE
local function L(de, en) return IS_DE and de or en end

local db
local win, mmBtn, panel, quick

-- NEU 0.2.0: gemeinsame Schnittstelle fuer die Module
-- minimap = true: der Kern hat den einzigen Minimap-Knopf (Tank-Guide verzichtet auf seinen)
PaladinForge = PaladinForge or {}
-- NEU 0.4.0: Variante "Alles in einem Ordner" (AIO.lua setzt PaladinForge.aio vor allen Modulen)
local AIO = PaladinForge.aio and true or false
PaladinForge.started = PaladinForge.started or {}
PaladinForge.version = VERSION
PaladinForge.minimap = true

------------------------------------------------------------
-- Module
------------------------------------------------------------
local MODULES = {
  { folder = "HeilHelfer",     de = "Heil-Helfer",   en = "Paladin Healer",
    infoDE = "Gruppen- und Raidanzeige, Heilen per Klick, Läutern",
    infoEN = "Party and raid frames, click healing, cleanse",
    slash = "HEILHELFER",      roles = { heal = true } },
  { folder = "LaeuternHelfer", de = "Läutern-Helfer", en = "Paladin Debuffer",
    infoDE = "Gift, Krankheit, Magie und Fesseln entfernen",
    infoEN = "Remove poison, disease, magic and snares",
    slash = "LAEUTERNHELFER",  roles = { tank = true, ret = true } },
  { folder = "SchutzHelfer",   de = "Schutz-Helfer", en = "Paladin Tank",
    infoDE = "Tank-Rotation, Cooldowns, Warnungen",
    infoEN = "Tank rotation, cooldowns, warnings",
    slash = "SCHUTZHELFER",    roles = { tank = true } },
  { folder = "SiegelHelfer",   de = "Siegel-Helfer", en = "Paladin Seals",
    infoDE = "Siegel-Slots, Restlaufzeit, Entf. Zorn-Stapel, Wechsel-Hinweis",
    infoEN = "Seal slots, remaining time, Unsealed Wrath stacks, swap hint",
    slash = "SIEGELHELFER",    roles = { heal = true, tank = true, ret = true } },
  { folder = "TankGuide",      de = "Paladin-Guide", en = "Paladin Guide",
    infoDE = "Guides: Schutz, Heilig, Schockadin, Vergelter",
    infoEN = "Guides: Protection, Holy, Shockadin, Retribution",
    slash = "TANKGUIDE",       roles = { heal = true, tank = true, ret = true } },
}

local ROLES = { "heal", "tank", "ret" }
local ROLE_NAME = {
  heal = { "Heilen", "Healer" },
  tank = { "Tank", "Tank" },
  ret  = { "Vergelter", "Retribution" },
}
local function RoleName(r)
  local n = ROLE_NAME[r]
  if not n then return L("keine", "none") end
  return IS_DE and n[1] or n[2]
end

local function ModName(m) return IS_DE and m.de or m.en end

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cffffd100" .. L("Addon Schmiede: Paladin", "Paladin Forge") .. ":|r " .. msg)
end

------------------------------------------------------------
-- AddOn-API (neue C_AddOns-Variante, sonst die alte)
------------------------------------------------------------
local API = C_AddOns or {}
local function CharName() return UnitName("player") end

local IS_MODULE = {}
for _, m in ipairs(MODULES) do IS_MODULE[m.folder] = true end

local function RealAddonLoaded(name)
  local f = API.IsAddOnLoaded or IsAddOnLoaded
  if not f then return false end
  local ok, res = pcall(f, name)
  return ok and res and true or false
end

local function AddonExists(name)
  if AIO and IS_MODULE[name] then return true end
  local f = API.GetAddOnInfo or GetAddOnInfo
  if not f then return false end
  local ok, n, _, _, _, reason = pcall(f, name)
  if not ok or not n then return false end
  return reason ~= "MISSING"
end

local function AddonLoaded(name)
  if AIO and IS_MODULE[name] then return PaladinForge.started[name] and true or false end
  return RealAddonLoaded(name)
end

function PaladinForge.IsActive(folder) return AddonLoaded(folder) end

-- "Kein Siegel" zeigt nur der Siegel-Helfer, wenn er laeuft und seine Warnung an ist
function PaladinForge.SealWarnElsewhere()
  if not AddonLoaded("SiegelHelfer") then return false end
  local sdb = SiegelHelferDB
  return sdb ~= nil and sdb.warnNoSeal ~= false
end

------------------------------------------------------------
-- NEU 0.3.0: Gemeinsames Gedaechtnis fuer alle Module
--  * Wann wurde ein Zauber zuletzt gewirkt (nach Zauber-ID und Name)
--  * Gelernte Abklingzeiten (cdMem/cdSeen) – Schutz-Helfer und Siegel-Helfer teilen sie
--  * Gelernte Siegeldauer (durMem) – vom Siegel-Helfer gelernt, vom Schutz-Helfer genutzt
-- Werte, die im Kampf geheim sind, werden nie gespeichert (alles in pcall).
------------------------------------------------------------
local castAt = {}

local function Mem()
  PaladinForgeMem = PaladinForgeMem or {}
  local m = PaladinForgeMem
  m.cdMem = m.cdMem or {}
  m.cdSeen = m.cdSeen or {}
  m.durMem = m.durMem or {}
  return m
end

function PaladinForge.CastAt(idOrName)
  if idOrName == nil then return nil end
  return castAt[idOrName]
end

function PaladinForge.GetCD(key)
  local v = Mem().cdMem[key]
  if type(v) == "number" and v > 0 then return v end
end

function PaladinForge.CDSeen(key) return Mem().cdSeen[key] and true or false end

function PaladinForge.LearnCD(key, dur, seen)
  pcall(function()
    if type(dur) ~= "number" or dur <= 1.6 or dur > 3600 then return end
    local m = Mem()
    m.cdMem[key] = math.floor(dur + 0.5)
    if seen ~= false then m.cdSeen[key] = true end
  end)
end

-- key = Siegel-Schluessel des Siegel-Helfers (z. B. "furor"); ohne key: zuletzt gelernte Dauer
function PaladinForge.SealDur(key)
  local m = Mem()
  local v = (key and m.durMem[key]) or m.lastSealDur
  if type(v) == "number" and v > 0 then return v end
end

function PaladinForge.LearnSealDur(key, dur)
  pcall(function()
    if type(dur) ~= "number" or dur <= 0 or dur > 3600 then return end
    local m = Mem()
    local d = math.floor(dur + 0.5)
    if key then m.durMem[key] = d end
    m.lastSealDur = d
  end)
end

local castFrame = CreateFrame("Frame")
pcall(castFrame.RegisterUnitEvent, castFrame, "UNIT_SPELLCAST_SUCCEEDED", "player")
castFrame:SetScript("OnEvent", function(_, _, _, _, spellID)
  pcall(function()
    local now = GetTime()
    if spellID then castAt[spellID] = now end
    local n
    if C_Spell and C_Spell.GetSpellName then n = C_Spell.GetSpellName(spellID)
    elseif GetSpellInfo then n = GetSpellInfo(spellID) end
    if type(n) == "string" then castAt[n] = now end
  end)
end)

local function SetAddonEnabled(name, on)
  if AIO then return true end      -- Ein-Ordner-Variante: der Wunsch steht in db, Start ueber den Gate
  local f
  if on then f = API.EnableAddOn or EnableAddOn else f = API.DisableAddOn or DisableAddOn end
  if not f then return false end
  local ok = pcall(f, name, CharName())
  if not ok then ok = pcall(f, name) end
  return ok
end

------------------------------------------------------------
-- Gewuenschter Zustand
------------------------------------------------------------
local function Wanted(m)
  local o = db.override[m.folder]
  if o ~= nil then return o end
  return db.role and m.roles[db.role] and true or false
end

-- nach /reload anders als jetzt?
local function Pending()
  if db.langPending then return true end
  if not db.role then return false end
  for _, m in ipairs(MODULES) do
    if AddonExists(m.folder) and Wanted(m) ~= AddonLoaded(m.folder) then return true end
  end
  return false
end

local function ApplyAddons()
  for _, m in ipairs(MODULES) do
    if AddonExists(m.folder) then SetAddonEnabled(m.folder, Wanted(m)) end
  end
end

local UpdateWindow

-- Ein-Ordner-Variante: soll ein Modul beim Einloggen starten?
function PaladinForge.WantedByName(folder)
  if not db or not db.role then return true end
  for _, m in ipairs(MODULES) do
    if m.folder == folder then return Wanted(m) end
  end
  return true
end

StaticPopupDialogs["PALADINFORGE_RELOAD"] = {
  text = "%s",
  button1 = ACCEPT or "OK",
  button2 = CANCEL or "Cancel",
  OnAccept = function() ReloadUI() end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function AskReload()
  if not Pending() then return end
  StaticPopup_Show("PALADINFORGE_RELOAD",
    L("Die Module ändern sich erst nach dem Neuladen der Oberfläche. Jetzt neu laden?",
      "Modules change after reloading the UI. Reload now?"))
end

------------------------------------------------------------
-- NEU 0.3.0: Eine Sprache fuer alle Module
-- Jedes Modul liest beim Einloggen db.lang ("auto", "de", "en").
-- Der Kern schreibt seine Sprache vorher in alle Modul-Einstellungen.
------------------------------------------------------------
local MODULE_DB = {
  HeilHelfer = "HeilHelferDB", LaeuternHelfer = "LaeuternHelferDB", SchutzHelfer = "SchutzHelferDB",
  SiegelHelfer = "SiegelHelferDB", TankGuide = "TankGuideDB",
}

local function PushLanguage()
  for _, var in pairs(MODULE_DB) do
    local t = _G[var]
    if type(t) ~= "table" then t = {}; _G[var] = t end
    t.lang = db.lang
  end
  db.langPushed = db.lang
end

local function AdoptLanguage()
  -- Hat jemand die Sprache in einem Modul-Menue umgestellt (oder ist es der erste
  -- Start mit 0.3.0), gilt diese Wahl ab jetzt fuer alle Module.
  local base = db.langPushed
  for _, m in ipairs(MODULES) do
    local t = _G[MODULE_DB[m.folder]]
    local l = type(t) == "table" and t.lang
    if (l == "auto" or l == "de" or l == "en") and l ~= base then
      if base or l ~= "auto" then db.lang = l break end
    end
  end
end

local function SetRole(r, ask)
  if r ~= "heal" and r ~= "tank" and r ~= "ret" then return end
  db.role = r
  wipe(db.override)
  ApplyAddons()
  Print(L("Rolle: ", "Role: ") .. RoleName(r))
  if UpdateWindow then UpdateWindow() end
  if ask then AskReload() end
end

local function SetModule(m, on)
  if (m.roles[db.role or ""] and true or false) == on then
    db.override[m.folder] = nil
  else
    db.override[m.folder] = on
  end
  ApplyAddons()
  if UpdateWindow then UpdateWindow() end
end

-- NEU 0.5.0: der Guide oeffnet passend zur Rolle
local GUIDE_FOR_ROLE = { heal = "holy", tank = "tank", ret = "ret" }

local function OpenModule(m, guideSpec)
  if not AddonLoaded(m.folder) then
    Print(ModName(m) .. L(" ist nicht geladen.", " is not loaded."))
    return
  end
  if m.folder == "TankGuide" and TankGuide_Open then
    local spec = guideSpec or GUIDE_FOR_ROLE[db and db.role or ""]
    if spec then pcall(TankGuide_Open, spec) return end
  end
  local f = SlashCmdList and SlashCmdList[m.slash]
  if f then
    local ok, err = pcall(f, "")
    if not ok then Print(tostring(err)) end
  end
end

local function StatusText(m)
  if not AddonExists(m.folder) then return "|cff888888" .. L("nicht installiert", "not installed") .. "|r" end
  local want, loaded = Wanted(m), AddonLoaded(m.folder)
  if not db.role then want = loaded end            -- noch keine Rolle: nichts wird geaendert
  if loaded and want then return "|cff33ff33" .. L("aktiv", "active") .. "|r" end
  if loaded and not want then return "|cffff8800" .. L("aus nach Neuladen", "off after reload") .. "|r" end
  if want then return "|cffffd100" .. L("an nach Neuladen", "on after reload") .. "|r" end
  return "|cff888888" .. L("aus", "off") .. "|r"
end

------------------------------------------------------------
-- Fenster
------------------------------------------------------------
local W, H = 470, 500
local roleBtns, rows = {}, {}
local reloadBtn, langBtn, roleLabel, hint, title

local function MakeButton(parent, w, h, text, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, h)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local function CreateWindow()
  if win then return end
  win = CreateFrame("Frame", "PaladinForgeFrame", UIParent)
  win:SetSize(W, H)
  win:SetFrameStrata("DIALOG")
  win:SetToplevel(true)
  win:SetClampedToScreen(true)
  win:SetMovable(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint()
    db.point = { p, rp, x, y }
  end)
  if db.point then
    win:SetPoint(db.point[1], UIParent, db.point[2], db.point[3], db.point[4])
  else
    win:SetPoint("CENTER")
  end
  tinsert(UISpecialFrames, "PaladinForgeFrame")

  local bg = win:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.05, 0.06, 0.10, 0.95)
  -- goldener Rand
  for _, s in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 2 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 },
                       { "TOPLEFT", "BOTTOMLEFT", 2, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 } }) do
    local t = win:CreateTexture(nil, "BORDER")
    t:SetColorTexture(0.85, 0.68, 0.25, 1)
    t:SetPoint(s[1]); t:SetPoint(s[2])
    if s[3] > 0 then t:SetWidth(s[3]) else t:SetHeight(s[4]) end
  end

  local banner = win:CreateTexture(nil, "ARTWORK")
  banner:SetSize(300, 150)
  banner:SetPoint("TOP", 0, -8)
  banner:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Banner")

  local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -2, -2)

  title = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOP", banner, "BOTTOM", 0, -4)

  roleLabel = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  roleLabel:SetPoint("TOPLEFT", 18, -190)

  for i, r in ipairs(ROLES) do
    local b = MakeButton(win, 130, 26, "", function() SetRole(r, true) end)
    b:SetPoint("TOPLEFT", 18 + (i - 1) * 146, -210)
    b.role = r
    b.glow = b:CreateTexture(nil, "OVERLAY")
    b.glow:SetPoint("TOPLEFT", -3, 3)
    b.glow:SetPoint("BOTTOMRIGHT", 3, -3)
    b.glow:SetColorTexture(1, 0.82, 0, 0.25)
    roleBtns[i] = b
  end

  local modHead = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  modHead:SetPoint("TOPLEFT", 18, -250)
  win.modHead = modHead

  for i, m in ipairs(MODULES) do
    local y = -270 - (i - 1) * 36
    local cb = CreateFrame("CheckButton", nil, win, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    cb:SetPoint("TOPLEFT", 14, y)
    cb:SetScript("OnClick", function(self) SetModule(m, self:GetChecked() and true or false) end)
    local name = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    name:SetPoint("TOPLEFT", cb, "TOPRIGHT", 4, -1)
    local info = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    info:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
    local st = win:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    st:SetPoint("TOPRIGHT", win, "TOPRIGHT", -96, y - 6)
    local open = MakeButton(win, 70, 22, "", function() OpenModule(m) end)
    open:SetPoint("TOPRIGHT", win, "TOPRIGHT", -18, y - 1)
    rows[i] = { cb = cb, name = name, info = info, st = st, open = open, m = m }
  end

  hint = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  hint:SetPoint("BOTTOMLEFT", 18, 44)
  hint:SetPoint("BOTTOMRIGHT", -18, 44)
  hint:SetJustifyH("LEFT")

  reloadBtn = MakeButton(win, 150, 24, "", function() ReloadUI() end)
  reloadBtn:SetPoint("BOTTOMLEFT", 18, 14)

  langBtn = MakeButton(win, 130, 24, "", function()
    local nxt = { auto = "de", de = "en", en = "auto" }
    db.lang = nxt[db.lang] or "auto"
    if db.lang == "auto" then IS_DE = CLIENT_DE else IS_DE = (db.lang == "de") end
    PushLanguage()
    db.langPending = true
    UpdateWindow()
  end)
  langBtn:SetPoint("BOTTOMRIGHT", -18, 14)

  win:Hide()
end

UpdateWindow = function()
  if not win then return end
  title:SetText(L("Addon Schmiede: Paladin", "Paladin Forge") .. "  |cff888888v" .. VERSION .. "|r")
  roleLabel:SetText(L("Deine Rolle: ", "Your role: ") .. "|cffffd100" .. RoleName(db.role) .. "|r")
  for _, b in ipairs(roleBtns) do
    b:SetText(RoleName(b.role))
    b.glow:SetShown(db.role == b.role)
  end
  win.modHead:SetText(L("Module", "Modules"))
  for _, r in ipairs(rows) do
    local exists = AddonExists(r.m.folder)
    r.cb:SetChecked(Wanted(r.m))
    r.cb:SetEnabled(exists and db.role ~= nil)
    r.name:SetText(ModName(r.m))
    r.info:SetText(IS_DE and r.m.infoDE or r.m.infoEN)
    r.st:SetText(StatusText(r.m))
    r.open:SetText(L("Öffnen", "Open"))
    r.open:SetEnabled(AddonLoaded(r.m.folder))
  end
  local pend = Pending()
  reloadBtn:SetText(L("Neu laden", "Reload UI"))
  reloadBtn:SetEnabled(pend)
  local lang = { auto = L("Sprache: Auto", "Language: auto"), de = "Sprache: Deutsch", en = "Language: English" }
  langBtn:SetText(lang[db.lang] or lang.auto)
  if not db.role then
    hint:SetText(L("Wähle oben deine Rolle. Danach werden die passenden Module eingeschaltet.",
      "Choose your role above. The matching modules are then switched on."))
  elseif pend then
    hint:SetText("|cffffd100" .. L("Änderungen (auch die Sprache aller Module) wirken nach dem Neuladen.",
      "Changes (including the language of all modules) take effect after reloading.") .. "|r")
  else
    hint:SetText(L("Rolle wechseln: /paladin heilen | tank | vergelter",
      "Switch role: /paladin heal | tank | ret"))
  end
end

local function ToggleWindow()
  CreateWindow()
  if win:IsShown() then win:Hide() else UpdateWindow(); win:Show() end
end

------------------------------------------------------------
-- NEU 0.2.0: Schnellmenue (Rechtsklick auf den Minimap-Knopf)
------------------------------------------------------------
local function CreateQuick()
  if quick then return end
  quick = CreateFrame("Frame", "PaladinForgeQuick", UIParent)
  quick:SetFrameStrata("DIALOG")
  quick:SetClampedToScreen(true)
  quick:EnableMouse(true)
  local bg = quick:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.05, 0.06, 0.10, 0.95)
  for _, s in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 1 },
                       { "TOPLEFT", "BOTTOMLEFT", 1, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", 1, 0 } }) do
    local t = quick:CreateTexture(nil, "BORDER")
    t:SetColorTexture(0.85, 0.68, 0.25, 1)
    t:SetPoint(s[1]); t:SetPoint(s[2])
    if s[3] > 0 then t:SetWidth(s[3]) else t:SetHeight(s[4]) end
  end
  quick.title = quick:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  quick.title:SetPoint("TOP", 0, -8)
  quick.btns = {}
  tinsert(UISpecialFrames, "PaladinForgeQuick")
  quick:Hide()
end

local function ShowQuick(anchor)
  CreateQuick()
  if quick:IsShown() then quick:Hide() return end
  for _, b in ipairs(quick.btns) do b:Hide() end
  quick.title:SetText(L("Paladin-Module", "Paladin modules"))
  local n = 0
  local function Add(text, fn)
    n = n + 1
    local b = quick.btns[n]
    if not b then
      b = MakeButton(quick, 170, 22, "", nil)
      quick.btns[n] = b
    end
    b:SetText(text)
    b:SetScript("OnClick", function() quick:Hide(); fn() end)
    b:ClearAllPoints()
    b:SetPoint("TOP", 0, -28 - (n - 1) * 25)
    b:Show()
  end
  for _, m in ipairs(MODULES) do
    if AddonLoaded(m.folder) then
      if m.folder == "TankGuide" and TankGuide_Open then
        -- ein Eintrag je Guide
        for _, g in ipairs({ { "tank", "Schutz", "Protection" }, { "holy", "Heilig", "Holy" },
                             { "shock", "Schockadin", "Shockadin" }, { "ret", "Vergelter", "Retribution" } }) do
          Add(L("Guide: ", "Guide: ") .. L(g[2], g[3]), function() OpenModule(m, g[1]) end)
        end
      else
        Add(ModName(m), function() OpenModule(m) end)
      end
    end
  end
  Add(L("Menü / Rolle", "Menu / role"), function() ToggleWindow() end)
  quick:SetSize(190, 36 + n * 25)
  quick:ClearAllPoints()
  quick:SetPoint("TOPRIGHT", anchor, "BOTTOMLEFT", 8, 8)
  quick:Show()
end

------------------------------------------------------------
-- Minimap-Knopf
------------------------------------------------------------
local function PlaceMinimapButton()
  if not mmBtn then return end
  local a = math.rad(db.minimapAngle or 160)
  local r = (Minimap:GetWidth() / 2) + 6
  mmBtn:ClearAllPoints()
  mmBtn:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

local function CreateMinimapButton()
  if mmBtn or not Minimap then return end
  mmBtn = CreateFrame("Button", "PaladinForgeMinimapButton", Minimap)
  mmBtn:SetSize(31, 31)
  mmBtn:SetFrameStrata("HIGH")
  mmBtn:SetFrameLevel((Minimap:GetFrameLevel() or 0) + 10)
  mmBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  mmBtn:RegisterForDrag("LeftButton")
  mmBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  local icon = mmBtn:CreateTexture(nil, "ARTWORK")
  icon:SetSize(20, 20)
  icon:SetPoint("TOPLEFT", 7, -5)
  icon:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Logo")
  local border = mmBtn:CreateTexture(nil, "OVERLAY")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

  mmBtn:SetScript("OnClick", function(_, button)
    if button == "RightButton" then
      ShowQuick(mmBtn)
    else
      ToggleWindow()
    end
  end)
  mmBtn:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local cx, cy = GetCursorPosition()
      local s = Minimap:GetEffectiveScale()
      db.minimapAngle = math.deg(math.atan2(cy / s - my, cx / s - mx))
      PlaceMinimapButton()
    end)
  end)
  mmBtn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  mmBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(L("Addon Schmiede: Paladin", "Paladin Forge"))
    GameTooltip:AddLine(L("Rolle: ", "Role: ") .. RoleName(db.role), 1, 1, 1)
    GameTooltip:AddLine(L("Linksklick: Menü", "Left click: menu"), 0.8, 0.8, 0.8)
    GameTooltip:AddLine(L("Rechtsklick: Module und Guides öffnen", "Right click: open modules and guides"), 0.8, 0.8, 0.8)
    GameTooltip:AddLine(L("Ziehen: verschieben", "Drag: move"), 0.8, 0.8, 0.8)
    GameTooltip:Show()
  end)
  mmBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
  PlaceMinimapButton()
  mmBtn:SetShown(not db.hideMinimap)
end

------------------------------------------------------------
-- Optionen > AddOns
------------------------------------------------------------
local function RegisterOptions()
  panel = CreateFrame("Frame")
  panel.name = L("Addon Schmiede: Paladin", "Paladin Forge")
  local t = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  t:SetPoint("TOPLEFT", 16, -16)
  t:SetText(panel.name)
  local d = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
  d:SetText(L("Alle Paladin-Addons der Addon-Schmiede in einem Menü.", "All Addon Schmiede Paladin addons in one menu."))
  local b = MakeButton(panel, 160, 24, L("Menü öffnen", "Open menu"), function()
    if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then HideUIPanel(InterfaceOptionsFrame) end
    CreateWindow(); UpdateWindow(); win:Show()
  end)
  b:SetPoint("TOPLEFT", d, "BOTTOMLEFT", 0, -12)
  if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    pcall(function()
      local cat = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
      Settings.RegisterAddOnCategory(cat)
    end)
  elseif InterfaceOptions_AddCategory then
    pcall(InterfaceOptions_AddCategory, panel)
  end
end

------------------------------------------------------------
-- Befehle
------------------------------------------------------------
local ROLE_ALIAS = {
  heilen = "heal", heal = "heal", healer = "heal", heiler = "heal", holy = "heal",
  tank = "tank", schutz = "tank", prot = "tank", protection = "tank",
  vergelter = "ret", ret = "ret", vergeltung = "ret", retribution = "ret", dd = "ret",
}

local function Status()
  Print(L("Rolle: ", "Role: ") .. RoleName(db.role))
  for _, m in ipairs(MODULES) do
    Print("  " .. ModName(m) .. " (" .. m.folder .. "): " .. StatusText(m))
  end
end

SLASH_PALADINFORGE1 = "/paladin"
SLASH_PALADINFORGE2 = "/pala"
SLASH_PALADINFORGE3 = "/forge"
SlashCmdList.PALADINFORGE = function(msg)
  if not db then Print(L("Nur für Paladine aktiv.", "Only active on Paladins.")) return end
  local cmd = strsplit(" ", ((msg or ""):lower():gsub("^%s+", "")))
  if ROLE_ALIAS[cmd] then
    SetRole(ROLE_ALIAS[cmd], true)
  elseif cmd == "status" then
    Status()
  elseif cmd == "minimap" then
    db.hideMinimap = not db.hideMinimap
    if mmBtn then mmBtn:SetShown(not db.hideMinimap) end
    Print(L("Minimap-Knopf ", "Minimap button ") .. (db.hideMinimap and L("aus", "off") or L("an", "on")))
  elseif cmd == "reset" then
    db.point = nil
    if win then win:ClearAllPoints(); win:SetPoint("CENTER") end
    db.minimapAngle = nil
    PlaceMinimapButton()
    Print(L("Position zurückgesetzt.", "Position reset."))
  elseif cmd == "hilfe" or cmd == "help" or cmd == "?" then
    Print("/paladin  – " .. L("Menü öffnen/schließen", "open/close menu"))
    Print("/paladin heilen | tank | vergelter  – " .. L("Rolle wählen", "choose role"))
    Print("/paladin status  – " .. L("Module und ihr Zustand", "modules and their state"))
    Print("/paladin minimap  – " .. L("Minimap-Knopf an/aus", "minimap button on/off"))
    Print("/paladin reset  – " .. L("Positionen zurücksetzen", "reset positions"))
  else
    ToggleWindow()
  end
end

------------------------------------------------------------
-- Start
------------------------------------------------------------
local function InitDB()
  PaladinForgeDB = PaladinForgeDB or {}
  db = PaladinForgeDB
  db.override = db.override or {}
  if db.lang ~= "de" and db.lang ~= "en" then db.lang = "auto" end
  AdoptLanguage()
  PushLanguage()
  db.langPending = nil
  if db.lang ~= "auto" then IS_DE = (db.lang == "de") end
  Mem()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 ~= ADDON then return end
    self:UnregisterEvent("ADDON_LOADED")
    -- Die Module sind schon geladen (OptionalDeps), ihr PLAYER_LOGIN kommt erst noch:
    -- jetzt die gemeinsame Sprache in ihre Einstellungen schreiben.
    InitDB()
    return
  end
  if not db then InitDB() end
  local _, class = UnitClass("player")
  if class ~= "PALADIN" then db = nil return end
  CreateMinimapButton()
  RegisterOptions()
  if not db.role then
    -- erster Start: Rolle waehlen lassen
    if C_Timer and C_Timer.After then C_Timer.After(4, function() CreateWindow(); UpdateWindow(); win:Show() end)
    else CreateWindow(); UpdateWindow(); win:Show() end
  else
    -- Module von Hand in der AddOn-Liste geaendert? Dann gilt das, was jetzt geladen ist.
    for _, m in ipairs(AIO and {} or MODULES) do
      if AddonExists(m.folder) then
        local loaded = AddonLoaded(m.folder)
        if Wanted(m) ~= loaded then
          if (m.roles[db.role] and true or false) == loaded then db.override[m.folder] = nil
          else db.override[m.folder] = loaded end
        end
      end
    end
  end
  Print(L("geladen. Menü: /paladin", "loaded. Menu: /paladin"))
  -- Beide Varianten oder Einzel-Addons gleichzeitig? Das gibt doppelte Anzeigen.
  local clash = {}
  if AIO then
    for _, m in ipairs(MODULES) do if RealAddonLoaded(m.folder) then clash[#clash + 1] = m.folder end end
    if RealAddonLoaded("PaladinForge") then clash[#clash + 1] = "PaladinForge" end
  elseif RealAddonLoaded("PaladinForgeAIO") then
    clash[#clash + 1] = "PaladinForgeAIO"
  end
  if #clash > 0 then
    Print("|cffff4040" .. L("Bitte in der AddOn-Liste ausschalten (sonst doppelt): ", "Please disable in the AddOn list (otherwise doubled): ")
      .. table.concat(clash, ", ") .. "|r")
  end
end)
