------------------------------------------------------------
-- Paladin-Guide (frueher Tank-Guide) 1.1.0 – Goromier
-- Paladin-Guides im Spiel: Schutz, Heilig, Schockadin, Vergelter – Fenster mit Tabs
--  * Talente, Rotation, AoE, Cooldowns, Levelpfad, Tipps, Werte, Verzaubern, BiS
--  * Levelpfad: deine aktuelle Stufe ist markiert
--  * Pre-Raid BiS: Symbol, Werte & Fundort je Gegenstand, Haken fuer getragene Teile
--  * Talente: Talentbaum mit markierter Skillung, Tooltips zeigen, was die Talente koennen
--  * Minimap-Knopf (ziehbar, /tankguide minimap blendet ihn aus)
-- Befehl: /tankguide (auch /tguide)
------------------------------------------------------------
local ADDON, ns = ...
local VERSION = "1.1.0"

local CLIENT_DE = (GetLocale() == "deDE")
local IS_DE = CLIENT_DE
local function L(de, en) return IS_DE and de or en end
function ns.IsDE() return IS_DE end
local function AddonName() return L("Paladin-Guide", "Paladin Guide") end
local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffffd100" .. AddonName() .. ":|r " .. msg) end

local db
local win, UpdateWindow

------------------------------------------------------------
-- Inhalte, die zur Laufzeit gebaut werden
------------------------------------------------------------
local function LevelText(lvl)
  lvl = lvl or UnitLevel("player") or 1
  local t = { "|cff80c0ff" .. L("Talentreihenfolge aus dem Wowhead-Talentrechner. Stufe: ",
                                 "Talent order from the Wowhead talent calculator. Level: ") .. lvl .. "|r\n" }
  for _, r in ipairs(ns.LEVELPATH) do
    local cur = lvl >= r[1] and lvl <= r[2]
    local done = lvl > r[2]
    local range = r[1] .. "–" .. r[2]
    local head = L(r[3], r[4])
    local sub = L(r[5], r[6])
    if cur then
      t[#t + 1] = "|cff40ff40> " .. range .. "  " .. head .. L("  (jetzt)", "  (now)") .. "|r\n   |cffa0ffa0" .. sub .. "|r"
    elseif done then
      t[#t + 1] = "|cff909090" .. range .. "  " .. head .. "\n   " .. sub .. "|r"
    else
      t[#t + 1] = "|cffffd100" .. range .. "|r  " .. head .. "\n   |cffc0c0c0" .. sub .. "|r"
    end
  end
  t[#t + 1] = "\n" .. (IS_DE and ns.LEVELTIP[1] or ns.LEVELTIP[2])
  return table.concat(t, "\n")
end

ns.LevelText = LevelText

local function TabText(tab)
  if tab.key == "level" then return LevelText() end
  return IS_DE and tab.textDe or tab.textEn
end

------------------------------------------------------------
-- Fenster
------------------------------------------------------------
local function Edge(f, r, g, b)
  local function line(p1, p2, w, h)
    local t = f:CreateTexture(nil, "BORDER")
    t:SetColorTexture(r, g, b, 1)
    t:SetPoint(p1); t:SetPoint(p2)
    if w then t:SetWidth(w) else t:SetHeight(h) end
  end
  line("TOPLEFT", "TOPRIGHT", nil, 2)
  line("BOTTOMLEFT", "BOTTOMRIGHT", nil, 2)
  line("TOPLEFT", "BOTTOMLEFT", 2, nil)
  line("TOPRIGHT", "BOTTOMRIGHT", 2, nil)
end

local TAB_W, W, H = 150, 960, 540
local CONTENT_W = W - TAB_W - 60

local function BuildWindow()
  win = CreateFrame("Frame", "TankGuideFrame", UIParent)
  win:SetSize(W, H)
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true)
  win:SetClampedToScreen(true)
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
    win:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
  end
  tinsert(UISpecialFrames, "TankGuideFrame")      -- ESC schliesst

  local bg = win:CreateTexture(nil, "BACKGROUND", nil, -2)
  bg:SetAllPoints()
  bg:SetColorTexture(0.05, 0.05, 0.12, 0.95)
  -- Hintergrundbild (abschaltbar mit /tankguide hintergrund)
  win.art = win:CreateTexture(nil, "BACKGROUND", nil, -1)
  win.art:SetAllPoints()
  win.art:SetTexture("Interface\\AddOns\\TankGuide\\Background")
  -- abgedunkelte Flaeche hinter dem Inhalt, damit der Text lesbar bleibt
  win.shade = win:CreateTexture(nil, "BACKGROUND", nil, 0)
  win.shade:SetPoint("TOPLEFT", TAB_W + 12, -46)
  win.shade:SetPoint("BOTTOMRIGHT", -8, 36)
  win.shade:SetColorTexture(0, 0, 0, 0.6)
  -- dunkle Leisten oben (Titel) und unten (Sprachknoepfe) ueber dem Bildrahmen
  win.topBar = win:CreateTexture(nil, "BACKGROUND", nil, 0)
  win.topBar:SetPoint("TOPLEFT", 4, -4)
  win.topBar:SetPoint("TOPRIGHT", -4, -4)
  win.topBar:SetHeight(38)
  win.topBar:SetColorTexture(0, 0, 0, 0.7)
  win.botBar = win:CreateTexture(nil, "BACKGROUND", nil, 0)
  win.botBar:SetPoint("BOTTOMLEFT", TAB_W + 12, 4)
  win.botBar:SetPoint("BOTTOMRIGHT", -4, 4)
  win.botBar:SetHeight(32)
  win.botBar:SetColorTexture(0, 0, 0, 0.7)
  Edge(win, 0.8, 0.65, 0.1)

  local logo = win:CreateTexture(nil, "ARTWORK")
  logo:SetSize(36, 36)
  logo:SetPoint("TOPLEFT", 10, -6)
  logo:SetTexture("Interface\\AddOns\\TankGuide\\Logo")

  win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  win.title:SetPoint("LEFT", logo, "RIGHT", 8, 0)

  local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)

  -- Tabs links
  local tabBg = win:CreateTexture(nil, "BACKGROUND", nil, 1)
  tabBg:SetPoint("TOPLEFT", 6, -48)
  tabBg:SetPoint("BOTTOMLEFT", 6, 6)
  tabBg:SetWidth(TAB_W)
  tabBg:SetColorTexture(0, 0, 0, 0.6)
  win.tabBg = tabBg

  -- NEU 1.1.0: Tab-Knoepfe werden je Spezialisierung neu belegt (verschieden viele Tabs)
  win.tabs = {}

  -- NEU 1.1.0: Spezialisierung waehlen (Schutz, Heilig, Schockadin, Vergelter)
  win.specBtns = {}
  for j, key in ipairs(ns.SPEC_ORDER) do
    local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    b:SetSize(100, 22)
    b:SetPoint("TOPRIGHT", -36 - (#ns.SPEC_ORDER - j) * 104, -12)
    b.spec = key
    b:SetScript("OnClick", function()
      db.spec = ns.SelectSpec(key)
      UpdateWindow()
    end)
    win.specBtns[j] = b
  end

  -- Inhalt mit Bildlauf
  local sf = CreateFrame("ScrollFrame", "TankGuideScroll", win, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", TAB_W + 18, -52)
  sf:SetPoint("BOTTOMRIGHT", -32, 40)
  local child = CreateFrame("Frame", nil, sf)
  child:SetSize(CONTENT_W, 10)
  sf:SetScrollChild(child)
  win.text = child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  win.text:SetPoint("TOPLEFT", 4, -4)
  win.text:SetWidth(W - TAB_W - 68)
  win.text:SetJustifyH("LEFT")
  win.text:SetJustifyV("TOP")
  if win.text.SetSpacing then win.text:SetSpacing(3) end
  win.scroll, win.child = sf, child

  -- Sprache unten
  win.langBtns = {}
  for j, opt in ipairs({ { "auto", "Auto" }, { "de", "Deutsch" }, { "en", "English" } }) do
    local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    b:SetSize(74, 22)
    b:SetText(opt[2])
    b:SetPoint("BOTTOMRIGHT", -14 - (3 - j) * 78, 10)
    b:SetScript("OnClick", function()
      db.lang = opt[1]
      IS_DE = (db.lang == "de") or (db.lang == "auto" and CLIENT_DE)
      UpdateWindow()
    end)
    b.lang = opt[1]
    win.langBtns[j] = b
  end
  win.foot = win:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  win.foot:SetPoint("BOTTOMLEFT", TAB_W + 18, 14)
  win.foot:SetTextColor(0.6, 0.6, 0.6)

  win:SetScript("OnShow", function() UpdateWindow() end)
  win:Hide()           -- neue Fenster sind sichtbar
end

UpdateWindow = function(keepScroll)
  if not win or not win:IsShown() then return end
  win.art:SetShown(not db.noArt)
  win.shade:SetShown(not db.noArt)
  win.topBar:SetShown(not db.noArt)
  win.botBar:SetShown(not db.noArt)
  win.tabBg:SetColorTexture(0, 0, 0, db.noArt and 0.35 or 0.6)
  local spec = ns.SPECS[ns.SPEC] or ns.SPECS.tank
  win.title:SetText(AddonName() .. " – " .. L(spec.titleDe, spec.titleEn))
  for _, b in ipairs(win.specBtns) do
    local sp = ns.SPECS[b.spec]
    b:SetText(L(sp.de, sp.en))
    if b.spec == ns.SPEC then b:LockHighlight() else b:UnlockHighlight() end
  end
  for i = #win.tabs + 1, #ns.TABS do
    local b = CreateFrame("Button", nil, win)
    b:SetSize(TAB_W - 8, 30)
    b:SetPoint("TOPLEFT", 10, -52 - (i - 1) * 34)
    b.bg = b:CreateTexture(nil, "BACKGROUND", nil, 2)
    b.bg:SetAllPoints()
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.text:SetPoint("LEFT", 8, 0)
    b.text:SetJustifyH("LEFT")
    b:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2", "ADD")
    b:SetScript("OnClick", function(self)
      db.tab = self.key
      UpdateWindow()
    end)
    win.tabs[i] = b
  end
  local cur
  for i, b in ipairs(win.tabs) do
    local tab = ns.TABS[i]
    b:SetShown(tab ~= nil)
    if not tab then break end
    b.key = tab.key
    b.text:SetText(L(tab.de, tab.en))
    if tab.key == db.tab then
      cur = tab
      b.bg:SetColorTexture(0.8, 0.65, 0.1, 0.35)
      b.text:SetTextColor(1, 1, 1)
    else
      b.bg:SetColorTexture(0, 0, 0, 0)
      b.text:SetTextColor(1, 0.82, 0)
    end
  end
  -- Hide uebrige Tabs (break oben ueberspringt sie)
  for i = #ns.TABS + 1, #win.tabs do win.tabs[i]:Hide() end
  cur = cur or ns.TABS[1]
  for key, view in pairs(ns.VIEWS) do
    if key ~= cur.key then view.Hide() end
  end
  local view = ns.VIEWS[cur.key]
  if view then
    win.text:Hide()
    local h, pending = view.Show(win.child, CONTENT_W, db)
    win.child:SetHeight(h + 12)
    -- Gegenstaende noch nicht im Client: gleich noch einmal versuchen
    if pending and not win.retry then
      win.retry = true
      C_Timer.After(1, function() win.retry = nil; UpdateWindow(true) end)
    end
  else
    win.text:Show()
    win.text:SetText(TabText(cur))
    win.child:SetHeight(win.text:GetStringHeight() + 12)
  end
  if not keepScroll then win.scroll:SetVerticalScroll(0) end
  for _, b in ipairs(win.langBtns) do
    if b.lang == db.lang then b:LockHighlight() else b:UnlockHighlight() end
  end
  win.foot:SetText(L(spec.sourceDe, spec.sourceEn) .. " · " .. VERSION)
end

local function Toggle(tabKey, specKey)
  if not db then return end
  if specKey then db.spec = ns.SelectSpec(specKey) end
  if not win then BuildWindow() end
  if tabKey then
    db.tab = tabKey
    if win:IsShown() then UpdateWindow() else win:Show() end
    return
  end
  if win:IsShown() then win:Hide() else win:Show() end
end
function TankGuide_Toggle(tabKey, specKey) Toggle(tabKey, specKey) end
-- NEU 1.1.0: Guide einer Spezialisierung oeffnen ("tank", "holy", "shock", "ret")
function TankGuide_Open(specKey, tabKey)
  if not db then return end
  db.spec = ns.SelectSpec(specKey)
  if not win then BuildWindow() end
  if tabKey then db.tab = tabKey end
  if win:IsShown() then UpdateWindow() else win:Show() end
end
function ns.RefreshView() UpdateWindow(true) end

BINDING_HEADER_TANKGUIDE = AddonName()
BINDING_NAME_TANKGUIDE_TOGGLE = L("Guide öffnen/schließen", "Open/close guide")

------------------------------------------------------------
-- Minimap-Knopf: Linksklick oeffnet/schliesst, ziehen verschiebt am Rand
------------------------------------------------------------
local mmBtn
local function PlaceMinimapButton()
  if not mmBtn then return end
  local a = math.rad(db.minimapAngle or 200)
  local r = (Minimap:GetWidth() / 2) + 6
  mmBtn:ClearAllPoints()
  mmBtn:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

local function CreateMinimapButton()
  if mmBtn or not Minimap then return end
  mmBtn = CreateFrame("Button", "TankGuideMinimapButton", Minimap)
  mmBtn:SetSize(31, 31)
  -- immer ueber der Minimap zeichnen (auch wenn die Minimap selbst hoch liegt)
  mmBtn:SetFrameStrata("HIGH")
  mmBtn:SetFrameLevel((Minimap:GetFrameLevel() or 0) + 10)
  mmBtn:SetToplevel(true)
  mmBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  mmBtn:RegisterForDrag("LeftButton")
  mmBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  -- dunkler Kreis als Grund, damit der Knopf auch ohne Spiel-Texturen sichtbar ist
  local bgTex = mmBtn:CreateTexture(nil, "BACKGROUND")
  bgTex:SetSize(24, 24)
  bgTex:SetPoint("TOPLEFT", 5, -3)
  bgTex:SetColorTexture(0, 0, 0, 0.8)
  if bgTex.SetMask then pcall(bgTex.SetMask, bgTex, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end
  local icon = mmBtn:CreateTexture(nil, "ARTWORK")
  icon:SetSize(20, 20)
  icon:SetPoint("TOPLEFT", 7, -5)
  icon:SetTexture("Interface\\AddOns\\TankGuide\\Logo")
  mmBtn.icon = icon
  local border = mmBtn:CreateTexture(nil, "OVERLAY")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

  mmBtn:SetScript("OnClick", function(_, button)
    if button == "RightButton" then Toggle("level") else Toggle() end
  end)
  mmBtn:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local cx, cy = GetCursorPosition()
      local sc = Minimap:GetEffectiveScale()
      db.minimapAngle = math.deg(math.atan2(cy / sc - my, cx / sc - mx))
      PlaceMinimapButton()
    end)
  end)
  mmBtn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  mmBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(AddonName())
    GameTooltip:AddLine(L("Linksklick: Guide öffnen/schließen", "Left-click: open/close guide"), 1, 1, 1)
    GameTooltip:AddLine(L("Rechtsklick: Levelpfad", "Right-click: leveling path"), 1, 1, 1)
    GameTooltip:AddLine(L("Ziehen: Knopf verschieben", "Drag: move button"), 0.6, 0.6, 0.6)
    GameTooltip:AddLine("/tankguide minimap " .. L("blendet ihn aus", "hides it"), 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  mmBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
  PlaceMinimapButton()
end

-- NEU 1.0.1: Mit "Addon Schmiede: Paladin" gibt es nur noch dessen Minimap-Knopf
local function ForgeOwnsMinimap()
  return PaladinForge and PaladinForge.minimap and true or false
end

local function UpdateMinimapButton()
  if ForgeOwnsMinimap() then
    if mmBtn then mmBtn:Hide() end
    return
  end
  if db.hideMinimap then
    if mmBtn then mmBtn:Hide() end
  else
    local ok, err = pcall(CreateMinimapButton)
    if not ok then Print(L("Minimap-Knopf konnte nicht erstellt werden: ", "Could not create minimap button: ") .. tostring(err)) end
    if mmBtn then mmBtn:Show(); PlaceMinimapButton(); C_Timer.After(2, PlaceMinimapButton) end
  end
end

local function MinimapStatus()
  if not Minimap then return L("keine Minimap gefunden", "no minimap found") end
  if not mmBtn then return L("Knopf nicht erstellt", "button not created") end
  local x, y = mmBtn:GetCenter()
  return L("sichtbar: ", "visible: ") .. (mmBtn:IsVisible() and L("ja", "yes") or L("nein", "no")) ..
         L(" · Minimap sichtbar: ", " · minimap visible: ") .. (Minimap:IsVisible() and L("ja", "yes") or L("nein", "no")) ..
         " · " .. L("Position", "position") .. " " .. math.floor(x or 0) .. "/" .. math.floor(y or 0) ..
         " · " .. L("Winkel", "angle") .. " " .. math.floor(db.minimapAngle or 200)
end

------------------------------------------------------------
-- Befehle
------------------------------------------------------------
local SPEC_ALIAS = {
  tank = "tank", schutz = "tank", prot = "tank", protection = "tank",
  heilig = "holy", holy = "holy", heal = "holy", heilen = "holy", heiler = "holy",
  schock = "shock", shock = "shock", schockadin = "shock", shockadin = "shock",
  vergelter = "ret", ret = "ret", retribution = "ret", vergeltung = "ret",
}

local ALIAS = {
  talente = "talente", talents = "talente", rotation = "rotation", aoe = "aoe",
  cooldowns = "cooldowns", cd = "cooldowns", level = "level", levelpfad = "level",
  tipps = "tipps", tips = "tipps", werte = "werte", stats = "werte",
  verzaubern = "verzaubern", enchants = "verzaubern", buffs = "verzaubern", bis = "bis",
}

SLASH_TANKGUIDE1 = "/tankguide"
SLASH_TANKGUIDE2 = "/tguide"
SlashCmdList.TANKGUIDE = function(msg)
  local cmd = strsplit(" ", ((msg or ""):lower():gsub("^%s+", "")))
  if cmd == "hilfe" or cmd == "help" then
    Print("/tankguide  – " .. L("Fenster öffnen/schließen", "open/close window"))
    Print("/tankguide schutz | heilig | schock | vergelter  – " .. L("Guide wählen", "choose guide"))
    Print("/tankguide talente | rotation | aoe | cooldowns | level | tipps | werte | verzaubern | bis")
    Print("/tankguide reset  – " .. L("Fensterposition zurücksetzen", "reset window position"))
    Print("/tankguide minimap  – " .. L("Minimap-Knopf an/aus", "minimap button on/off") .. " · /tankguide minimap reset")
    Print("/tankguide hintergrund  – " .. L("Hintergrundbild an/aus", "background image on/off"))
    Print("/tankguide check  – " .. L("prüfen, ob alle Talente der Skillung im Baum gefunden werden", "check that all build talents are found in the tree"))
  elseif cmd == "hintergrund" or cmd == "background" or cmd == "bg" then
    db.noArt = not db.noArt
    Print(L("Hintergrundbild ", "Background image ") .. (db.noArt and L("aus", "off") or L("an", "on")))
    if win then UpdateWindow(true) end
  elseif cmd == "minimap" and ForgeOwnsMinimap() then
    Print(L("Den Guide öffnest du über den Minimap-Knopf von Addon Schmiede: Paladin (Rechtsklick). An/aus: /paladin minimap",
            "Open the guide with the Paladin Forge minimap button (right click). On/off: /paladin minimap"))
  elseif cmd == "minimap" then
    local arg = select(2, strsplit(" ", (msg or ""):lower()))
    if arg == "reset" then
      db.hideMinimap, db.minimapAngle = nil, nil
    else
      db.hideMinimap = not db.hideMinimap
    end
    UpdateMinimapButton()
    Print(L("Minimap-Knopf ", "Minimap button ") .. (db.hideMinimap and L("aus", "hidden") or L("an", "shown")) ..
          (db.hideMinimap and "" or (" (" .. MinimapStatus() .. ")")))
  elseif cmd == "check" then
    local ok, all, miss, trees, apiOK, nTabs = ns.TalentCheck()
    Print(L("Talentbäume: ", "Talent trees: ") .. trees .. L(" · Skillung gefunden: ", " · build talents found: ") .. ok .. " / " .. all)
    Print(L("Punkte aus dem Spiel lesbar: ", "Points readable from the game: ") .. (apiOK and L("ja", "yes") or L("nein", "no")) ..
          " (GetNumTalentTabs = " .. nTabs .. ")")
    if #miss > 0 then Print(L("Nicht gefunden: ", "Not found: ") .. table.concat(miss, ", ")) end
  elseif cmd == "reset" then
    db.point = nil
    if win then win:ClearAllPoints(); win:SetPoint("CENTER", UIParent, "CENTER", 0, 40) end
    Print(L("Position zurückgesetzt.", "Position reset."))
  elseif SPEC_ALIAS[cmd] then
    TankGuide_Open(SPEC_ALIAS[cmd])
  elseif ALIAS[cmd] then
    Toggle(ALIAS[cmd])
  else
    Toggle()
  end
end

------------------------------------------------------------
-- Ereignisse
------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_LOGIN" then
    TankGuideDB = TankGuideDB or {}
    db = TankGuideDB
    if db.lang ~= "de" and db.lang ~= "en" then db.lang = "auto" end
    IS_DE = (db.lang == "de") or (db.lang == "auto" and CLIENT_DE)
    db.tab = db.tab or "rotation"
    db.spec = ns.SelectSpec(db.spec or "tank")
    UpdateMinimapButton()
    BINDING_HEADER_TANKGUIDE = AddonName()
    BINDING_NAME_TANKGUIDE_TOGGLE = L("Guide öffnen/schließen", "Open/close guide")
    for _, e in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_EQUIPMENT_CHANGED", "GET_ITEM_INFO_RECEIVED",
                         "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE" }) do
      pcall(self.RegisterEvent, self, e)
    end
    local _, class = UnitClass("player")
    if class == "PALADIN" then
      Print(L("geladen (", "loaded (") .. VERSION .. L("). Öffnen: /tankguide", "). Open: /tankguide"))
    end
  else
    -- Stufe, Ausruestung, Gegenstandsdaten oder Talente geaendert: Ansicht neu zeichnen (gebuendelt)
    if win and win:IsShown() and (db.tab == "level" or db.tab == "bis" or db.tab == "talente") and not win.pendingRedraw then
      win.pendingRedraw = true
      C_Timer.After(0.3, function() win.pendingRedraw = nil; UpdateWindow(true) end)
    end
  end
end)
