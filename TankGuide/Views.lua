------------------------------------------------------------
-- Tank-Guide / Paladin Tank Guide – grafische Ansichten
--  * Pre-Raid BiS: Symbol, Name, Werte & Fundort jedes Gegenstands,
--    Tooltip beim Drueberfahren, Haken fuer getragene Teile (per Item-ID)
--  * Talente & Levelpfad: alle drei Talentbaeume nebeneinander wie im Talentfenster
--    (Hintergrund, Pfeile, Punkte), Levelpfad zeigt die Stufe je Talent,
--    Tooltip zeigt, was das Talent kann, darunter die Liste der Skillung
------------------------------------------------------------
local ADDON, ns = ...

local function L(de, en) return ns.IsDE() and de or en end

local function Secret(v) return issecretvalue and issecretvalue(v) end

------------------------------------------------------------
-- Gegenstaende: Daten aus dem Client
------------------------------------------------------------
local function ItemName(id)
  local n
  if C_Item and C_Item.GetItemNameByID then n = C_Item.GetItemNameByID(id) end
  if not n and GetItemInfo then n = GetItemInfo(id) end
  return n
end

local function ItemQuality(id)
  local q
  if C_Item and C_Item.GetItemQualityByID then q = C_Item.GetItemQualityByID(id) end
  if not q and GetItemInfo then q = select(3, GetItemInfo(id)) end
  return q
end

local function ItemIcon(id)
  local t
  if C_Item and C_Item.GetItemIconByID then t = C_Item.GetItemIconByID(id) end
  if not t and GetItemIcon then t = GetItemIcon(id) end
  return t or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function RequestItem(id)
  if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id)
  elseif GetItemInfo then GetItemInfo(id) end
end

-- Zeilen, die keine Werte sind (Bindung, Haltbarkeit, Preis …)
local SKIP = {
  "^Bindet", "^Binds", "^Einzigartig", "^Unique", "^Haltbarkeit", "^Durability",
  "^Verkaufspreis", "^Sell Price", "^Gegenstandsstufe", "^Item Level", "^Klassen", "^Classes",
  "^Benötigt", "^Requires", "^<", "^\"", "^%s", "%(%d+/%d+%)$",
}
local function Keep(txt)
  if not txt or txt == "" or Secret(txt) then return false end
  for _, p in ipairs(SKIP) do if txt:find(p) then return false end end
  return true
end

-- Werte aus dem Tooltip des Clients lesen (Name in Zeile 1 wird uebersprungen)
local scan
local function ItemStatLines(id)
  local out = {}
  if C_TooltipInfo and C_TooltipInfo.GetItemByID then
    local ok, data = pcall(C_TooltipInfo.GetItemByID, id)
    if ok and data and data.lines then
      for i = 2, #data.lines do
        local ln = data.lines[i]
        local l, r = ln.leftText, ln.rightText
        if Keep(l) then
          if r and r ~= "" and not Secret(r) then l = l .. "  " .. r end
          out[#out + 1] = l
        end
      end
      if #out > 0 then return out end
    end
  end
  -- Rueckfall: unsichtbaren Tooltip auslesen
  if not scan then
    scan = CreateFrame("GameTooltip", "TankGuideScanTip", nil, "GameTooltipTemplate")
  end
  scan:SetOwner(WorldFrame, "ANCHOR_NONE")
  scan:ClearLines()
  local ok = pcall(scan.SetHyperlink, scan, "item:" .. id)
  if ok then
    for i = 2, scan:NumLines() do
      local fl = _G["TankGuideScanTipTextLeft" .. i]
      local fr = _G["TankGuideScanTipTextRight" .. i]
      local l = fl and fl:GetText()
      if Keep(l) then
        local r = fr and fr:IsShown() and fr:GetText()
        if r and r ~= "" and not Secret(r) then l = l .. "  " .. r end
        out[#out + 1] = l
      end
    end
  end
  scan:Hide()
  return out
end

local function EquippedId(id, slot)
  local slots = { slot }
  if slot == 11 or slot == 12 then slots = { 11, 12 } end
  if slot == 13 or slot == 14 then slots = { 13, 14 } end
  for _, s in ipairs(slots) do
    if GetInventoryItemID("player", s) == id then return true end
  end
  return false
end

local KIND_ICON = {
  craft  = "Interface\\Icons\\Trade_BlackSmithing",
  quest  = "Interface\\GossipFrame\\AvailableQuestIcon",
  drop   = "Interface\\Icons\\INV_Misc_Bag_10",
  vendor = "Interface\\GossipFrame\\VendorGossipIcon",
  rep    = "Interface\\Icons\\INV_Misc_Note_02",
}

local function ShowItemTip(btn)
  local r = btn.data
  GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
  if GameTooltip.SetItemByID then GameTooltip:SetItemByID(r.id) else GameTooltip:SetHyperlink("item:" .. r.id) end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L("Fundort: ", "Source: ") .. L(r.srcDe, r.srcEn), 0.5, 0.75, 1, true)
  GameTooltip:AddLine(L("Umschalt-Klick: in den Chat · Strg-Klick: anprobieren", "Shift-click: link in chat · Ctrl-click: try on"), 0.6, 0.6, 0.6, true)
  GameTooltip:Show()
end

local function ClickItem(btn)
  local id = btn.data.id
  local link = select(2, GetItemInfo(id))
  if not link then return end
  if IsModifiedClick and IsModifiedClick("CHATLINK") and ChatEdit_InsertLink then
    ChatEdit_InsertLink(link)
  elseif IsModifiedClick and IsModifiedClick("DRESSUP") and DressUpItemLink then
    DressUpItemLink(link)
  end
end

------------------------------------------------------------
-- Ansicht: Pre-Raid BiS
------------------------------------------------------------
local itemView
local function BuildItemView(parent, width)
  local v = CreateFrame("Frame", nil, parent)
  v:SetWidth(width)
  v.head = v:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  v.head:SetPoint("TOPLEFT", 4, -4)
  v.head:SetWidth(width - 8)
  v.head:SetJustifyH("LEFT")
  v.rows = {}
  for i, r in ipairs(ns.BIS) do
    local row = CreateFrame("Frame", nil, v)
    row:SetWidth(width - 8)
    row.bg = row:CreateTexture(nil, "BACKGROUND")
    row.bg:SetAllPoints()
    row.bg:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.04 or 0.0)

    local b = CreateFrame("Button", nil, row)
    b:SetSize(36, 36)
    b:SetPoint("TOPLEFT", 4, -4)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b.check = b:CreateTexture(nil, "OVERLAY")
    b.check:SetSize(18, 18)
    b.check:SetPoint("BOTTOMRIGHT", 6, -6)
    b.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    b.data = r
    b:SetScript("OnEnter", ShowItemTip)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", ClickItem)
    row.btn = b

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", b, "TOPRIGHT", 8, 0)
    row.name:SetWidth(width - 60)
    row.name:SetJustifyH("LEFT")

    row.srcIcon = row:CreateTexture(nil, "ARTWORK")
    row.srcIcon:SetSize(14, 14)
    row.srcIcon:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -3)
    row.src = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.src:SetPoint("TOPLEFT", row.srcIcon, "TOPRIGHT", 4, 0)
    row.src:SetWidth(width - 78)
    row.src:SetJustifyH("LEFT")
    row.src:SetTextColor(0.5, 0.75, 1)

    row.stats = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.stats:SetPoint("TOPLEFT", row.src, "BOTTOMLEFT", -18, -3)
    row.stats:SetWidth(width - 60)
    row.stats:SetJustifyH("LEFT")
    row.stats:SetJustifyV("TOP")
    if row.stats.SetSpacing then row.stats:SetSpacing(2) end
    row.data = r
    v.rows[i] = row
  end
  v.foot = v:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  v.foot:SetWidth(width - 8)
  v.foot:SetJustifyH("LEFT")
  return v
end

local function UpdateItemView()
  local v = itemView
  local spec = ns.SPECS and ns.SPECS[ns.SPEC or "tank"]
  v.head:SetText("|cff80c0ff" .. (spec and L(spec.bisHeadDe, spec.bisHeadEn) or
    L("Empfohlenes Set laut Wowhead (Patch 1.60.1). Maus auf das Symbol: alle Werte.",
      "Recommended set from Wowhead (patch 1.60.1). Hover the icon for all stats.")) .. "|r")
  local y = -(v.head:GetStringHeight() + 12)
  local have, pending = 0, false
  for _, row in ipairs(v.rows) do
    local r = row.data
    local name = ItemName(r.id)
    if not name then
      pending = true
      RequestItem(r.id)
      name = L(r.name, r.nameEn)
    end
    local q = ItemQuality(r.id)
    local hex = "ffffffff"
    local qc = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if qc and qc.hex then hex = qc.hex:gsub("^|c", "") end
    local ok = EquippedId(r.id, r.slot)
    if ok then have = have + 1 end
    row.btn.icon:SetTexture(ItemIcon(r.id))
    row.btn.check:SetShown(ok)
    row.name:SetText("|cffffd100" .. L(r.de, r.en) .. ":|r |c" .. hex .. name .. "|r" ..
                     (ok and ("  |cff40ff40" .. L("(getragen)", "(equipped)") .. "|r") or ""))
    row.srcIcon:SetTexture(KIND_ICON[r.kind] or KIND_ICON.drop)
    row.src:SetText(L(r.srcDe, r.srcEn))

    local lines = ItemStatLines(r.id)
    local txt
    if #lines > 0 then
      for k, l in ipairs(lines) do
        if l:find("^Anlegen") or l:find("^Equip") or l:find("^Benutzen") or l:find("^Use") then
          lines[k] = "|cff1eff00" .. l .. "|r"
        elseif l:find("^%(") or l:find("^Set") or l:find("^%s") then
          lines[k] = "|cff909090" .. l .. "|r"
        end
      end
      txt = table.concat(lines, "\n")
    else
      txt = "|cffc0c0c0" .. (L(r.statsDe, r.statsEn) or L("Werte werden geladen …", "Loading stats …")) .. "|r"
    end
    row.stats:SetText(txt)

    local h = 4 + row.name:GetStringHeight() + 3 + math.max(14, row.src:GetStringHeight()) + 3 + row.stats:GetStringHeight() + 8
    h = math.max(h, 46)
    row:SetHeight(h)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", 4, y)
    y = y - h - 2
  end
  v.foot:ClearAllPoints()
  v.foot:SetPoint("TOPLEFT", 4, y - 6)
  v.foot:SetText("|cff40ff40" .. L("Getragen: ", "Equipped: ") .. have .. " / " .. #ns.BIS .. "|r")
  local total = -y + 6 + v.foot:GetStringHeight() + 10
  v:SetHeight(total)
  return total, pending
end

------------------------------------------------------------
-- Talente
------------------------------------------------------------
local function Norm(s)
  if not s or Secret(s) then return nil end
  return (s:lower():gsub("[%s%p]", ""))
end

local function SpellName(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
  if GetSpellInfo then return (GetSpellInfo(id)) end
end

local function SpellIcon(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
  if GetSpellTexture then return GetSpellTexture(id) end
end

local function BuildByName()
  local map = {}
  for _, t in ipairs(ns.BUILD) do
    local names = { t.de, t.en }
    local sn = SpellName(t.spell)
    if sn then names[3] = sn end
    for _, n in ipairs(names) do
      local k = Norm(n)
      if k then map[k] = t end
    end
  end
  return map
end

-- Verteilte Punkte des Spielers aus dem Spiel lesen (falls die Schnittstelle etwas liefert)
local function ReadRanks()
  local ranks, ok = {}, false
  if not (GetNumTalentTabs and GetNumTalents and GetTalentInfo) then return ranks, false end
  local okTabs, nTabs = pcall(GetNumTalentTabs)
  if not okTabs or type(nTabs) ~= "number" then return ranks, false end
  for tab = 1, nTabs do
    local okN, n = pcall(GetNumTalents, tab)
    if okN and type(n) == "number" then
      for i = 1, n do
        local okI, name, _, _, _, rank = pcall(GetTalentInfo, tab, i)
        local k = okI and Norm(name)
        if k then ranks[k] = rank or 0; ok = true end
      end
    end
  end
  return ranks, ok
end

-- Talentbaeume aus den eigenen Daten (TalentData.lua) bauen, Raenge wenn moeglich aus dem Spiel
-- { [tab] = { name, icon, bg, talents = { {index, name, icon, tier, col, rank, max, plan, pre, desc} } } }
local function ReadTrees()
  local trees, found = {}, {}
  local byName = BuildByName()
  local ranks, apiOK = ReadRanks()
  for tab, td in ipairs(ns.TREES or {}) do
    local tr = { name = L(td.de, td.en), icon = "Interface\\Icons\\" .. td.icon, bg = td.bg,
                 talents = {}, plan = 0, maxTier = 0 }
    local pos = {}
    for _, d in ipairs(td.talents) do pos[d.en] = d end
    for k, d in ipairs(td.talents) do
      local p = byName[Norm(d.en)] or byName[Norm(d.de)]
      local rank = ranks[Norm(d.de)] or ranks[Norm(d.en)] or ranks[Norm(SpellName(d.spell))] or 0
      local icon = "Interface\\Icons\\" .. d.icon
      if p then found[p] = { tab = tab, index = k, icon = icon, rank = rank }; tr.plan = tr.plan + p.rank end
      local pre = d.req and pos[d.req] and { tier = pos[d.req].tier, col = pos[d.req].col } or nil
      tr.talents[k] = { index = k, name = L(d.de, d.en), icon = icon, tier = d.tier, col = d.col,
                        rank = rank, max = d.max, plan = p, pre = pre, desc = L(d.descDe, d.descEn), spell = d.spell }
      if d.tier > tr.maxTier then tr.maxTier = d.tier end
    end
    trees[tab] = tr
  end
  return trees, found, apiOK
end

local CELL, GAPX, GAPY, HEAD = 32, 44, 44, 40


-- Stufen, auf denen die Punkte eines Talents verteilt werden (aus ns.LEVELPOINTS)
local function Levels(p)
  if p.levels then return p.levels end
  p.levels = {}
  for _, r in ipairs(ns.LEVELPOINTS or {}) do
    if r[3] == p.en then
      for l = r[1], r[2] do p.levels[#p.levels + 1] = l end
    end
  end
  table.sort(p.levels)
  return p.levels
end

local function PlanAt(p, lvl)
  local n = 0
  for _, l in ipairs(Levels(p)) do if l <= lvl then n = n + 1 end end
  return n
end

-- Welches Talent ist auf dieser Stufe dran?
local function StepAt(lvl)
  for _, r in ipairs(ns.LEVELPOINTS or {}) do
    if lvl >= r[1] and lvl <= r[2] then
      for _, p in ipairs(ns.BUILD) do if p.en == r[3] then return p end end
    end
  end
end

local function LevelList(p)
  local t, lv = {}, Levels(p)
  local i = 1
  while i <= #lv do
    local j = i
    while j < #lv and lv[j + 1] == lv[j] + 1 do j = j + 1 end
    t[#t + 1] = (i == j) and tostring(lv[i]) or (lv[i] .. "–" .. lv[j])
    i = j + 1
  end
  return table.concat(t, ", ")
end

local function TalentTip(btn)
  local t = btn.t
  GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
  GameTooltip:SetText(t.name, 1, 1, 1)
  GameTooltip:AddLine(L("Rang ", "Rank ") .. t.rank .. "/" .. t.max, 0.6, 0.6, 0.6)
  if t.desc then GameTooltip:AddLine(t.desc, 1, 0.82, 0, true) end
  GameTooltip:AddLine(" ")
  if t.plan then
    GameTooltip:AddLine(L("Skillung: ", "Build: ") .. t.plan.rank .. "/" .. t.max .. L("  · Stufe ", "  · level ") .. LevelList(t.plan), 0.25, 1, 0.25)
    if btn.viewLevel then
      GameTooltip:AddLine(L("Auf Stufe ", "At level ") .. btn.viewLevel .. ": " .. PlanAt(t.plan, btn.viewLevel) .. "/" .. t.plan.rank, 0.3, 0.85, 1)
    end
    GameTooltip:AddLine(L(t.plan.noteDe, t.plan.noteEn), 0.5, 0.75, 1, true)
  else
    GameTooltip:AddLine(L("Nicht Teil der Skillung.", "Not part of the build."), 0.6, 0.6, 0.6)
  end
  GameTooltip:Show()
end

local function BuildTalentView(parent, width)
  local v = CreateFrame("Frame", nil, parent)
  v:SetWidth(width)
  v.width = width
  v.head = v:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  v.head:SetPoint("TOPLEFT", 4, -4)
  v.head:SetWidth(width - 8)
  v.head:SetJustifyH("LEFT")
  v.boards, v.listRows, v.btns = {}, {}, {}
  v.info = v:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  v.info:SetWidth(width - 8)
  v.info:SetJustifyH("LEFT")
  v.listHead = v:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  v.listHead:SetWidth(width - 8)
  v.listHead:SetJustifyH("LEFT")
  v.extra = v:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  v.extra:SetWidth(width - 8)
  v.extra:SetJustifyH("LEFT")
  v.extra:SetJustifyV("TOP")
  if v.extra.SetSpacing then v.extra:SetSpacing(3) end
  return v
end

-- Ein Baum-Feld mit Hintergrundbild (4 Teile wie im Talentfenster), Kopfzeile, Symbolen und Pfeilen
local function Board(v, tab)
  local b = v.boards[tab]
  if b then return b end
  b = CreateFrame("Frame", nil, v)
  b.cells, b.lines, b.arrows = {}, {}, {}
  b.base = b:CreateTexture(nil, "BACKGROUND", nil, 0)
  b.base:SetAllPoints()
  b.base:SetColorTexture(0.04, 0.04, 0.08, 1)
  b.tl = b:CreateTexture(nil, "BACKGROUND", nil, 1)
  b.tr = b:CreateTexture(nil, "BACKGROUND", nil, 1)
  b.bl = b:CreateTexture(nil, "BACKGROUND", nil, 1)
  b.br = b:CreateTexture(nil, "BACKGROUND", nil, 1)
  b.shade = b:CreateTexture(nil, "BACKGROUND", nil, 2)
  b.shade:SetAllPoints()
  b.shade:SetColorTexture(0, 0, 0, 0.35)
  b.edge = {}
  for k, pts in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, 1 },
                         { "TOPLEFT", "BOTTOMLEFT", 1, nil }, { "TOPRIGHT", "BOTTOMRIGHT", 1, nil } }) do
    local t = b:CreateTexture(nil, "BORDER")
    t:SetColorTexture(0.55, 0.45, 0.2, 1)
    t:SetPoint(pts[1]); t:SetPoint(pts[2])
    if pts[3] then t:SetWidth(pts[3]) else t:SetHeight(pts[4]) end
    b.edge[k] = t
  end
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetSize(24, 24)
  b.title = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  b.pts = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.sep = b:CreateTexture(nil, "ARTWORK")
  b.sep:SetHeight(1)
  b.sep:SetColorTexture(0.8, 0.65, 0.2, 0.6)
  v.boards[tab] = b
  return b
end

local function Cell(b, n)
  local c = b.cells[n]
  if c then return c end
  c = CreateFrame("Button", nil, b)
  c:SetSize(CELL, CELL)
  c:SetFrameLevel(b:GetFrameLevel() + 3)
  c.border = c:CreateTexture(nil, "BACKGROUND")
  c.border:SetPoint("TOPLEFT", -2, 2)
  c.border:SetPoint("BOTTOMRIGHT", 2, -2)
  c.icon = c:CreateTexture(nil, "ARTWORK")
  c.icon:SetAllPoints()
  c.rankBg = c:CreateTexture(nil, "OVERLAY")
  c.rankBg:SetColorTexture(0, 0, 0, 0.85)
  c.rankBg:SetPoint("BOTTOMRIGHT", 5, -5)
  c.rankBg:SetSize(24, 12)
  c.rank = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  c.rank:SetPoint("CENTER", c.rankBg, "CENTER", 0, 0)
  c.lvlBg = c:CreateTexture(nil, "OVERLAY")
  c.lvlBg:SetColorTexture(0, 0, 0, 0.85)
  c.lvlBg:SetPoint("TOPLEFT", -5, 5)
  c.lvlBg:SetSize(20, 11)
  c.lvl = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  c.lvl:SetPoint("CENTER", c.lvlBg, "CENTER", 0, 0)
  c:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  c:SetScript("OnEnter", TalentTip)
  c:SetScript("OnLeave", function() GameTooltip:Hide() end)
  b.cells[n] = c
  return c
end

local function Pool(b, list, n, layer)
  local t = list[n]
  if not t then
    t = b:CreateTexture(nil, layer or "ARTWORK")
    list[n] = t
  end
  t:ClearAllPoints()
  t:Show()
  return t
end

local ARROW = "Interface\\TalentFrame\\UI-TalentArrows"
-- Texturkoordinaten wie im Blizzard-Talentfenster: [true] = gold, [false] = grau
local ARROW_TC = {
  top   = { [true] = { 0, 0.5, 0, 0.5 },   [false] = { 0, 0.5, 0.5, 1 } },
  left  = { [true] = { 0.5, 1, 0, 0.5 },   [false] = { 0.5, 1, 0.5, 1 } },
  right = { [true] = { 1, 0.5, 0, 0.5 },   [false] = { 1, 0.5, 0.5, 1 } },
}

local function ListRow(v, n)
  local r = v.listRows[n]
  if r then return r end
  r = CreateFrame("Frame", nil, v)
  r:SetWidth(v.width - 8)
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(24, 24)
  r.icon:SetPoint("TOPLEFT", 2, -2)
  r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.text:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, 0)
  r.text:SetWidth(v.width - 48)
  r.text:SetJustifyH("LEFT")
  if r.text.SetSpacing then r.text:SetSpacing(2) end
  v.listRows[n] = r
  return r
end

local function SmallBtn(v, key, text, w)
  local b = v.btns[key]
  if not b then
    b = CreateFrame("Button", nil, v, "UIPanelButtonTemplate")
    b:SetHeight(22)
    v.btns[key] = b
  end
  b:SetWidth(w)
  b:SetText(text)
  b:ClearAllPoints()
  b:Show()
  return b
end

-- Farbe & Beschriftung eines Talentsymbols; gibt zurueck, ob es "aktiv" (gold/gruen) ist
local function StyleCell(c, t, isLevel, lvl, step)
  c.lvlBg:Hide(); c.lvl:Hide()
  local p = t.plan
  if p and isLevel then
    local have = PlanAt(p, lvl)
    local first = Levels(p)[1]
    c.rank:SetText(have .. "/" .. p.rank)
    c.rankBg:Show(); c.rank:Show()
    if first then c.lvl:SetText(first); c.lvlBg:Show(); c.lvl:Show() end
    if p == step then
      c.icon:SetDesaturated(false); c.icon:SetAlpha(1)
      c.border:SetColorTexture(0.3, 0.85, 1, 1); c.rank:SetTextColor(0.3, 0.85, 1)
      return true
    elseif have >= p.rank then
      c.icon:SetDesaturated(false); c.icon:SetAlpha(1)
      c.border:SetColorTexture(0.25, 1, 0.25, 1); c.rank:SetTextColor(0.25, 1, 0.25)
      return true
    elseif have > 0 then
      c.icon:SetDesaturated(false); c.icon:SetAlpha(1)
      c.border:SetColorTexture(1, 0.82, 0, 1); c.rank:SetTextColor(1, 0.82, 0)
      return true
    end
    c.icon:SetDesaturated(true); c.icon:SetAlpha(0.85)
    c.border:SetColorTexture(1, 0.82, 0, 0.55); c.rank:SetTextColor(0.8, 0.8, 0.8)
    return false
  elseif p then
    local done = t.rank >= p.rank
    c.icon:SetDesaturated(false); c.icon:SetAlpha(1)
    if done then c.border:SetColorTexture(0.25, 1, 0.25, 1) else c.border:SetColorTexture(1, 0.82, 0, 1) end
    c.rank:SetText(p.rank .. "/" .. t.max)
    c.rank:SetTextColor(done and 0.25 or 1, done and 1 or 0.82, done and 0.25 or 0)
    c.rankBg:Show(); c.rank:Show()
    return true
  end
  c.icon:SetDesaturated(true); c.icon:SetAlpha(0.4)
  c.border:SetColorTexture(0.25, 0.25, 0.25, 1)
  if t.rank > 0 and not isLevel then
    c.rank:SetText(t.rank .. "/" .. t.max); c.rank:SetTextColor(0.7, 0.7, 0.7)
    c.rankBg:Show(); c.rank:Show()
  else
    c.rankBg:Hide(); c.rank:Hide()
  end
  return false
end

-- Alle Baeume nebeneinander zeichnen, wie im Talentfenster des Spiels
local function DrawBoards(v, trees, found, isLevel, lvl, step, y)
  local n = #trees
  local gap = 6
  local bw = math.floor((v.width - 8 - gap * (n - 1)) / n)
  local maxTier = 1
  for _, tr in ipairs(trees) do if tr.maxTier > maxTier then maxTier = tr.maxTier end end
  local gridW = 3 * GAPX + CELL
  local bh = HEAD + 14 + (maxTier - 1) * GAPY + CELL + 16
  for tab, b in pairs(v.boards) do if not trees[tab] then b:Hide() end end
  for tab, tr in ipairs(trees) do
    local b = Board(v, tab)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", 4 + (tab - 1) * (bw + gap), y)
    b:SetSize(bw, bh)
    b:Show()
    -- Hintergrund: 256x256 / 64x256 / 256x128 / 64x128 wie im Original, auf das Feld gestreckt
    local path = "Interface\\TalentFrame\\" .. tr.bg
    local w1, h1 = bw * 0.8, bh * (2 / 3)
    b.tl:SetTexture(path .. "-TopLeft");     b.tl:SetPoint("TOPLEFT");       b.tl:SetSize(w1, h1)
    b.tr:SetTexture(path .. "-TopRight");    b.tr:SetPoint("TOPRIGHT");      b.tr:SetSize(bw - w1, h1)
    b.bl:SetTexture(path .. "-BottomLeft");  b.bl:SetPoint("BOTTOMLEFT");    b.bl:SetSize(w1, bh - h1)
    b.br:SetTexture(path .. "-BottomRight"); b.br:SetPoint("BOTTOMRIGHT");   b.br:SetSize(bw - w1, bh - h1)
    for _, t in ipairs({ b.tl, b.tr, b.bl, b.br }) do t:SetAlpha(0.75) end

    local pts = tr.plan
    if isLevel then
      pts = 0
      for p, f in pairs(found) do if f.tab == tab then pts = pts + PlanAt(p, lvl) end end
    end
    b.icon:SetTexture(tr.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    b.icon:ClearAllPoints(); b.icon:SetPoint("TOPLEFT", 10, -8)
    b.title:ClearAllPoints(); b.title:SetPoint("LEFT", b.icon, "RIGHT", 6, 0)
    b.title:SetText(tr.name)
    b.pts:ClearAllPoints(); b.pts:SetPoint("TOPRIGHT", -10, -14)
    b.pts:SetText((pts > 0 and "|cff40ff40" or "|cff909090") .. pts .. "|r")
    b.sep:ClearAllPoints(); b.sep:SetPoint("TOPLEFT", 8, -HEAD + 2); b.sep:SetPoint("TOPRIGHT", -8, -HEAD + 2)

    local x0 = math.floor((bw - gridW) / 2)
    local function pos(tier, col) return x0 + (col - 1) * GAPX, -(HEAD + 12) - (tier - 1) * GAPY end
    local active = {}
    for _, c in ipairs(b.cells) do c:Hide() end
    for k, t in ipairs(tr.talents) do
      local c = Cell(b, k)
      c.t, c.tab, c.viewLevel = t, tab, lvl
      local px, py = pos(t.tier, t.col)
      c:ClearAllPoints()
      c:SetPoint("TOPLEFT", px, py)
      c.icon:SetTexture(t.icon)
      active[t.tier * 10 + t.col] = StyleCell(c, t, isLevel, lvl, step)
      c:Show()
    end
    -- Pfeile fuer Voraussetzungen
    for _, t in ipairs(b.lines) do t:Hide() end
    for _, t in ipairs(b.arrows) do t:Hide() end
    local nl, na = 0, 0
    for _, t in ipairs(tr.talents) do
      if t.pre then
        local on = active[t.tier * 10 + t.col] and active[t.pre.tier * 10 + t.pre.col] or false
        local r, g, bl, a = 0.45, 0.45, 0.45, 0.9
        if on then r, g, bl, a = 1, 0.82, 0, 1 end
        local sx, sy = pos(t.pre.tier, t.pre.col)
        local tx, ty = pos(t.tier, t.col)
        local half = CELL / 2
        if t.pre.col == t.col then
          nl = nl + 1
          local ln = Pool(b, b.lines, nl, "BORDER")
          ln:SetColorTexture(r, g, bl, a)
          ln:SetPoint("TOPLEFT", sx + half - 1, sy - CELL)
          ln:SetSize(3, (sy - CELL) - ty)
          na = na + 1
          local ar = Pool(b, b.arrows, na, "ARTWORK")
          ar:SetTexture(ARROW); ar:SetTexCoord(unpack(ARROW_TC.top[on]))
          ar:SetSize(18, 18)
          ar:SetPoint("BOTTOM", b, "TOPLEFT", tx + half, ty + 2)
        else
          -- erst nach unten (falls anderer Rang), dann zur Seite
          local dir = (t.col > t.pre.col) and 1 or -1
          local startX = sx + half
          local rowY = ty - half
          if t.pre.tier ~= t.tier then
            nl = nl + 1
            local v1 = Pool(b, b.lines, nl, "BORDER")
            v1:SetColorTexture(r, g, bl, a)
            v1:SetPoint("TOPLEFT", startX - 1, sy - CELL)
            v1:SetSize(3, (sy - CELL) - rowY)
          end
          nl = nl + 1
          local h = Pool(b, b.lines, nl, "BORDER")
          h:SetColorTexture(r, g, bl, a)
          local edgeX = (dir == 1) and tx or (tx + CELL)
          local fromX = (t.pre.tier ~= t.tier) and startX or ((dir == 1) and (sx + CELL) or sx)
          h:SetPoint("TOPLEFT", math.min(fromX, edgeX), rowY + 1)
          h:SetSize(math.abs(edgeX - fromX), 3)
          na = na + 1
          local ar = Pool(b, b.arrows, na, "ARTWORK")
          ar:SetTexture(ARROW); ar:SetTexCoord(unpack((dir == 1 and ARROW_TC.left or ARROW_TC.right)[on]))
          ar:SetSize(18, 18)
          if dir == 1 then ar:SetPoint("RIGHT", b, "TOPLEFT", tx + 2, rowY)
          else ar:SetPoint("LEFT", b, "TOPLEFT", tx + CELL - 2, rowY) end
        end
      end
    end
  end
  return bh
end

-- mode "build": Talente-Tab · mode "level": Levelpfad-Tab
local function UpdateTalentView(v, db, mode)
  local trees, found, apiOK = ReadTrees()
  local isPala = #trees > 0
  local isLevel = (mode == "level")
  local own = UnitLevel("player") or 1
  local lvl = isLevel and math.max(10, math.min(60, db.previewLevel or own)) or nil
  local step = lvl and StepAt(lvl)

  local y
  if isLevel then
    v.head:SetText(L("Levelpfad im Talentbaum · Stufe ", "Leveling path in the talent tree · level ") .. lvl ..
                   ((db.previewLevel and db.previewLevel ~= own) and L("  (Vorschau)", "  (preview)") or L("  (deine Stufe)", "  (your level)")))
    y = -(v.head:GetStringHeight() + 10)
    local function setLvl(n) db.previewLevel = n; ns.RefreshView() end
    local b1 = SmallBtn(v, "m5", "<< 5", 54); b1:SetPoint("TOPLEFT", 4, y); b1:SetScript("OnClick", function() setLvl(math.max(10, lvl - 5)) end)
    local b2 = SmallBtn(v, "m1", "< 1", 46); b2:SetPoint("LEFT", b1, "RIGHT", 4, 0); b2:SetScript("OnClick", function() setLvl(math.max(10, lvl - 1)) end)
    local b3 = SmallBtn(v, "p1", "1 >", 46); b3:SetPoint("LEFT", b2, "RIGHT", 4, 0); b3:SetScript("OnClick", function() setLvl(math.min(60, lvl + 1)) end)
    local b4 = SmallBtn(v, "p5", "5 >>", 54); b4:SetPoint("LEFT", b3, "RIGHT", 4, 0); b4:SetScript("OnClick", function() setLvl(math.min(60, lvl + 5)) end)
    local b5 = SmallBtn(v, "me", L("Meine Stufe", "My level"), 100); b5:SetPoint("LEFT", b4, "RIGHT", 10, 0); b5:SetScript("OnClick", function() setLvl(nil) end)
    local b6 = SmallBtn(v, "all", "60", 40); b6:SetPoint("LEFT", b5, "RIGHT", 4, 0); b6:SetScript("OnClick", function() setLvl(60) end)
    y = y - 30
  else
    v.head:SetText(L(ns.BUILD_NAME[1], ns.BUILD_NAME[2]))
    y = -(v.head:GetStringHeight() + 10)
  end

  if isPala then
    local bh = DrawBoards(v, trees, found, isLevel, lvl, step, y)
    y = y - bh - 8
    if isLevel then
      local pts = 0
      for _, p in ipairs(ns.BUILD) do pts = pts + PlanAt(p, lvl) end
      v.info:SetText("|cff4dd9ff■|r " .. L("blau: jetzt dran", "blue: next up") ..
                     "   |cff40ff40■|r " .. L("grün: fertig", "green: done") ..
                     "   |cffffd100■|r " .. L("gold: angefangen / später (Zahl oben = ab Stufe)", "gold: started / later (top number = from level)") ..
                     "\n" .. L("Auf Stufe ", "At level ") .. lvl .. ": " .. pts ..
                     ((pts == 1) and L(" Punkt verteilt", " point spent") or L(" Punkte verteilt", " points spent")) ..
                     (step and ("  ·  " .. L("jetzt: ", "now: ") .. "|cff4dd9ff" .. L(step.de, step.en) .. "|r") or ""))
    else
      local spent, planned = 0, 0
      for p, f in pairs(found) do
        planned = planned + p.rank
        spent = spent + math.min(f.rank or 0, p.rank)
      end
      v.info:SetText("|cff40ff40■|r " .. L("grün: schon so verteilt", "green: already spent like this") ..
                     "   |cffffd100■|r " .. L("gold: noch offen", "gold: still open") ..
                     "   |cff909090■|r " .. L("grau: nicht in der Skillung", "grey: not in the build") ..
                     "\n" .. (apiOK and (L("Nach Plan verteilt: ", "Spent as planned: ") .. spent .. " / " .. planned)
                            or L("Deine verteilten Punkte liefert das Spiel nicht, daher zeigt der Baum nur den Plan.",
                                 "The game does not report your spent points, so the tree shows the plan only.")))
    end
  else
    for _, b in pairs(v.boards) do b:Hide() end
    v.info:SetText("|cffff6060" .. L("Keine Talentdaten gefunden.", "No talent data found.") .. "|r")
  end
  v.info:ClearAllPoints()
  v.info:SetPoint("TOPLEFT", 4, y)
  y = y - v.info:GetStringHeight() - 14

  if isLevel then
    for _, r in ipairs(v.listRows) do r:Hide() end
    v.listHead:Hide()
    v.extra:ClearAllPoints()
    v.extra:SetPoint("TOPLEFT", 4, y)
    v.extra:SetText(ns.LevelText and ns.LevelText(lvl) or "")
    v.extra:Show()
    y = y - v.extra:GetStringHeight() - 6
  else
    v.extra:Hide()
    v.listHead:Show()
    v.listHead:ClearAllPoints()
    v.listHead:SetPoint("TOPLEFT", 4, y)
    v.listHead:SetText(L("Die Skillung im Überblick (Reihenfolge = Levelpfad)", "The build at a glance (order = leveling path)"))
    y = y - v.listHead:GetStringHeight() - 6
    local treeName = { L("Heilig", "Holy"), L("Schutz", "Protection"), L("Vergeltung", "Retribution") }
    for n, p in ipairs(ns.BUILD) do
      local r = ListRow(v, n)
      local f = found[p]
      local icon = (f and f.icon) or SpellIcon(p.spell) or "Interface\\Icons\\INV_Misc_QuestionMark"
      r.icon:SetTexture(icon)
      local name = (f and trees[f.tab] and (function()
        for _, t in ipairs(trees[f.tab].talents) do if t.index == f.index then return t.name end end
      end)()) or SpellName(p.spell) or L(p.de, p.en)
      r.text:SetText("|cffffd100" .. name .. "|r  " .. p.rank .. ((p.rank == 1) and L(" Punkt", " pt") or L(" Punkte", " pts")) ..
                     "  |cff909090(" .. treeName[p.tree] .. L(" · Stufe ", " · level ") .. p.lvl .. ")|r\n" ..
                     L(p.noteDe, p.noteEn))
      local h = math.max(28, r.text:GetStringHeight() + 6)
      r:SetHeight(h)
      r:ClearAllPoints()
      r:SetPoint("TOPLEFT", 4, y)
      r:Show()
      y = y - h - 4
    end
  end
  local total = -y + 10
  v:SetHeight(total)
  return total
end

-- Fuer /tankguide check: welche Talente der Skillung wurden im Baum gefunden?
function ns.TalentCheck()
  local trees, found, apiOK = ReadTrees()
  local miss = {}
  for _, p in ipairs(ns.BUILD) do if not found[p] then miss[#miss + 1] = L(p.de, p.en) end end
  local n = (GetNumTalentTabs and select(2, pcall(GetNumTalentTabs))) or "–"
  return #ns.BUILD - #miss, #ns.BUILD, miss, #trees, apiOK, tostring(n)
end

------------------------------------------------------------
-- Schnittstelle fuer TankGuide.lua
------------------------------------------------------------
ns.VIEWS = {}

-- NEU 1.1.0: eine Gegenstandsliste je Spezialisierung
local itemViews = {}
ns.VIEWS.bis = {
  Show = function(parent, width)
    local key = ns.SPEC or "tank"
    for k, v in pairs(itemViews) do if k ~= key then v:Hide() end end
    if not itemViews[key] then itemViews[key] = BuildItemView(parent, width) end
    itemView = itemViews[key]
    itemView:ClearAllPoints()
    itemView:SetPoint("TOPLEFT", 0, 0)
    itemView:Show()
    return UpdateItemView()
  end,
  Hide = function() for _, v in pairs(itemViews) do v:Hide() end end,
}

local talentView, levelView
ns.VIEWS.talente = {
  Show = function(parent, width, db)
    if not talentView then talentView = BuildTalentView(parent, width) end
    talentView:ClearAllPoints()
    talentView:SetPoint("TOPLEFT", 0, 0)
    talentView:Show()
    return UpdateTalentView(talentView, db, "build")
  end,
  Hide = function() if talentView then talentView:Hide() end end,
}

ns.VIEWS.level = {
  Show = function(parent, width, db)
    if not levelView then levelView = BuildTalentView(parent, width) end
    levelView:ClearAllPoints()
    levelView:SetPoint("TOPLEFT", 0, 0)
    levelView:Show()
    return UpdateTalentView(levelView, db, "level")
  end,
  Hide = function() if levelView then levelView:Hide() end end,
}
