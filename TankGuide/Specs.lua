------------------------------------------------------------
-- Paladin-Guide – weitere Spezialisierungen: Heilig, Schockadin, Vergelter
-- Der Schutz-Guide steht in GuideData.lua und wird hier als "tank" uebernommen.
--
-- Quellen (Stand 13.12.2026, Patch 1.60.1):
--  * Wowhead Forever: Retribution Paladin DPS Rotation and Cooldowns (inkl. Shockadin),
--    Holy/Retribution Talent Builds, Retribution Overview
--  * Method.gg: Holy & Retribution BiS Gear and Stats (Item-IDs, Werte-Prio)
--  * Timesaver.gg: Holy 31/7/13, Retribution 12/8/31, Levelreihenfolge
--  * Conquestcapped: Holy-Guide, Shockadin 23/0/28, Shockadin Pre-Raid BiS
-- Wo die Quellen nicht jeden Punkt nennen, sind die Restpunkte nach den Baumregeln
-- ergaenzt (in den Notizen markiert).
------------------------------------------------------------
local ADDON, ns = ...

local G = "|cffffd100"   -- gold
local B = "|cff80c0ff"   -- blau
local R = "|cffff6060"   -- rot
local E = "|r"

ns.SPECS = {}
ns.SPEC_ORDER = { "tank", "holy", "shock", "ret" }

-- Schutz (aus GuideData.lua)
ns.SPECS.tank = {
  de = "Schutz", en = "Protection", titleDe = "Schutz-Paladin", titleEn = "Protection Paladin",
  TABS = ns.TABS, BUILD = ns.BUILD, BUILD_NAME = ns.BUILD_NAME, LEVELPATH = ns.LEVELPATH,
  LEVELTIP = ns.LEVELTIP, LEVELPOINTS = ns.LEVELPOINTS, BIS = ns.BIS,
  sourceDe = "Quelle: Wowhead, Patch 1.60.1", sourceEn = "Source: Wowhead, patch 1.60.1",
  bisHeadDe = "Empfohlenes Set laut Wowhead (Patch 1.60.1). Maus auf das Symbol: alle Werte.",
  bisHeadEn = "Recommended set from Wowhead (patch 1.60.1). Hover the icon for all stats.",
}

-- Neue Spezialisierung anlegen
local function NewSpec(key, t)
  t.TABS = {}
  ns.SPECS[key] = t
  return t
end
local function Tab(spec, key, de, en, textDe, textEn)
  spec.TABS[#spec.TABS + 1] = { key = key, de = de, en = en, textDe = textDe, textEn = textEn }
end
-- Stufenangabe je Talent aus den Levelpunkten bauen ("10–14 · 30")
local function FillLevels(spec)
  for _, p in ipairs(spec.BUILD) do
    local parts = {}
    for _, r in ipairs(spec.LEVELPOINTS) do
      if r[3] == p.en then parts[#parts + 1] = (r[1] == r[2]) and tostring(r[1]) or (r[1] .. "–" .. r[2]) end
    end
    p.lvl = p.lvl or table.concat(parts, " · ")
  end
end
-- Platzname je Ausruestungsplatz fuer die BiS-Listen
local SLOT_NAME = {
  [1] = { "Kopf", "Head" }, [2] = { "Hals", "Neck" }, [3] = { "Schulter", "Shoulder" }, [5] = { "Brust", "Chest" },
  [6] = { "Taille", "Waist" }, [7] = { "Beine", "Legs" }, [8] = { "Füße", "Feet" }, [9] = { "Handgelenke", "Wrist" },
  [10] = { "Hände", "Hands" }, [11] = { "Ring", "Ring" }, [12] = { "Ring", "Ring" }, [13] = { "Schmuck", "Trinket" },
  [14] = { "Schmuck", "Trinket" }, [15] = { "Rücken", "Back" }, [16] = { "Waffe", "Weapon" }, [17] = { "Nebenhand", "Off hand" },
  [18] = { "Buchband", "Libram" },
}
local function FillSlots(list)
  for _, r in ipairs(list) do
    local n = SLOT_NAME[r.slot] or { "?", "?" }
    r.de, r.en = r.de or n[1], r.en or n[2]
  end
end
-- Kurzform fuer Talent-Eintraege
local function T(tree, rank, spell, de, en, noteDe, noteEn)
  return { tree = tree, rank = rank, spell = spell, de = de, en = en, noteDe = noteDe, noteEn = noteEn }
end

------------------------------------------------------------
------------------------------------------------------------
-- HEILIG (Heiler) · 31/7/13
------------------------------------------------------------
------------------------------------------------------------
local H = NewSpec("holy", {
  de = "Heilig", en = "Holy", titleDe = "Heilig-Paladin", titleEn = "Holy Paladin",
  sourceDe = "Quellen: Wowhead, Timesaver, Conquestcapped, Method · Patch 1.60.1",
  sourceEn = "Sources: Wowhead, Timesaver, Conquestcapped, Method · patch 1.60.1",
  bisHeadDe = "Pre-Raid-Set laut Method.gg („realistische“ Liste, Patch 1.60.1). Maus auf das Symbol: alle Werte.",
  bisHeadEn = "Pre-raid set from Method.gg (\"realistic\" list, patch 1.60.1). Hover the icon for all stats.",
})

H.BUILD_NAME = { "Raid-Build 31/7/13 (Heilig 31 · Schutz 7 · Vergeltung 13)", "Raid build 31/7/13 (Holy 31 · Protection 7 · Retribution 13)" }
H.BUILD = {
  T(1, 5, 20205, "Spiritueller Fokus", "Spiritual Focus",
    "Weniger Zauberzeitverlust durch Schaden. Restpunkte, nach Baumregeln ergänzt.", "Less pushback when hit. Filler points, completed by tree rules."),
  T(1, 3, 20237, "Heilendes Licht", "Healing Light",
    "+12 % Heilung von Heiliges Licht, Lichtblitz & Heiliger Schock. Pflicht.", "+12 % healing of Holy Light, Flash of Light & Holy Shock. Must-have."),
  T(1, 2, 1310899, "Andacht", "Reverence",
    "30 % Manaregeneration läuft beim Zaubern weiter. Pflicht.", "30 % of mana regen continues while casting. Must-have."),
  T(1, 1, 429144, "Reinigende Macht", "Purifying Power",
    "Läutern & Reinigung des Glaubens 10 % billiger.", "Purify & Cleanse cost 10 % less."),
  T(1, 1, 20216, "Göttliche Gunst", "Divine Favor",
    "Nächster Lichtblitz, Heiliges Licht oder Heiliger Schock kritisch.", "Next Flash of Light, Holy Light or Holy Shock crits."),
  T(1, 5, 20210, "Illumination", "Illumination",
    "Kritische Heilungen geben Mana zurück. Alle 5 Punkte sind Pflicht.", "Critical heals refund mana. All 5 points are a must."),
  T(1, 2, 1310904, "Göttliche Präzision", "Divine Precision",
    "+8 % Treffer mit Heiligzaubern.", "+8 % hit with holy spells."),
  T(1, 2, 426065, "Lichtinfusion", "Infusion of Light",
    "Krit mit Heiliger Schock/Lichtblitz: nächstes Heiliges Licht 1 Sek. schneller.", "Holy Shock/Flash of Light crit: next Holy Light 1 sec faster."),
  T(1, 1, 1328548, "Eid des Lichts", "Oath of Light",
    "Auf den Haupttank: deutlich mehr Heilung von dir auf ihm.", "On the main tank: much more healing from you on that target."),
  T(1, 1, 1311606, "Heiliger Schock", "Holy Shock",
    "Spontane Heilung mit kurzer Abklingzeit.", "Instant heal on a short cooldown."),
  T(1, 2, 1328550, "Grenzenloses Licht", "Boundless Light",
    "Mehr Krit für Heiliger Schock auf Ziele ohne Eid des Lichts.", "More Holy Shock crit on targets without Oath of Light."),
  T(1, 5, 5923, "Heilige Kraft", "Holy Power",
    "Größerer kritischer Heilbonus. Pflicht.", "Bigger critical heal bonus. Must-have."),
  T(1, 1, 1310911, "Lichtwacht", "Light's Vigil",
    "30 Sek. Puffer: Heiliger Schock darauf heilt die ganze Gruppe ohne Abklingzeit.", "30 sec buff: Holy Shock on it heals the whole group without cooldown."),
  T(2, 5, 20257, "Göttliche Weisheit", "Divine Intellect",
    "Mehr Intelligenz: der einzige Pflicht-Heiltalent im Schutzbaum.", "More intellect: the only must-have healing talent in Protection."),
  T(2, 2, 1224697, "Heilige Pflicht", "Sacred Duty",
    "−60 Sek. auf Gottesschild & Göttlicher Schutz.", "−60 sec on Divine Shield & Divine Protection."),
  T(3, 5, 20101, "Segnung", "Benediction",
    "Spontanzauber 10 % billiger (Heiliger Schock, Segen, Richturteil).", "Instant spells cost 10 % less (Holy Shock, blessings, Judgement)."),
  T(3, 3, 20117, "Überzeugung", "Conviction",
    "+3 % kritische Trefferchance – auch für Heilungen.", "+3 % crit – also for heals."),
  T(3, 3, 1311074, "Gesegnetes Richturteil", "Sanctified Judgement",
    "Richturteil gibt einen Großteil der Siegel-Manakosten zurück.", "Judgement refunds most of the seal's mana cost."),
  T(3, 2, 26022, "Streben nach Gerechtigkeit", "Pursuit of Justice",
    "Mehr Lauftempo. Restpunkte laut Wowhead („Nutzen“).", "More run speed. Filler points per Wowhead (\"utility\")."),
}
H.LEVELPOINTS = {
  { 10, 14, "Spiritual Focus" }, { 15, 17, "Healing Light" }, { 18, 19, "Reverence" }, { 20, 20, "Divine Favor" },
  { 21, 25, "Illumination" }, { 26, 27, "Divine Precision" }, { 28, 29, "Infusion of Light" }, { 30, 30, "Holy Shock" },
  { 31, 31, "Oath of Light" }, { 32, 33, "Boundless Light" }, { 34, 34, "Purifying Power" }, { 35, 39, "Holy Power" },
  { 40, 40, "Light's Vigil" }, { 41, 45, "Divine Intellect" }, { 46, 47, "Sacred Duty" }, { 48, 52, "Benediction" },
  { 53, 55, "Conviction" }, { 56, 58, "Sanctified Judgement" }, { 59, 60, "Pursuit of Justice" },
}
H.LEVELPATH = {
  { 10, 19, "Spiritueller Fokus 5/5 · Heilendes Licht 3/3 · Andacht 2/2", "Spiritual Focus 5/5 · Healing Light 3/3 · Reverence 2/2",
    "Weniger Unterbrechung, stärkere Heilung, Mana beim Zaubern", "Less pushback, stronger heals, mana while casting" },
  { 20, 29, "Göttliche Gunst · Illumination 5/5 · Präzision · Lichtinfusion", "Divine Favor · Illumination 5/5 · Precision · Infusion of Light",
    "Ab 20 gibt es Lichtblitz beim Lehrer", "Flash of Light from the trainer at 20" },
  { 30, 34, "Heiliger Schock · Eid des Lichts · Grenzenloses Licht", "Holy Shock · Oath of Light · Boundless Light",
    "34: Reinigende Macht 1/2", "34: Purifying Power 1/2" },
  { 35, 40, "Heilige Kraft 5/5 · Lichtwacht", "Holy Power 5/5 · Light's Vigil",
    "Ab 40 höhere Ränge von Heiliger Schock beim Lehrer", "Higher Holy Shock ranks from the trainer at 40" },
  { 41, 47, "Göttliche Weisheit 5/5 · Heilige Pflicht 2/2", "Divine Intellect 5/5 · Sacred Duty 2/2",
    "Ab 50 höhere Ränge von Lichtwacht", "Higher Light's Vigil ranks from 50" },
  { 48, 60, "Segnung 5/5 · Überzeugung 3/3 · Gesegnetes Richturteil 3/3", "Benediction 5/5 · Conviction 3/3 · Sanctified Judgement 3/3",
    "59–60: Streben nach Gerechtigkeit 2/2", "59–60: Pursuit of Justice 2/2" },
}
H.LEVELTIP = {
  R .. "Leveling-Tipp:" .. E .. " Heilig levelt langsam. Viele leveln als Vergelter oder Schutz und heilen Dungeons mit Heil-Ausrüstung; ab 40 gibt es die Doppelte Talentspezialisierung.",
  R .. "Leveling tip:" .. E .. " Holy levels slowly. Many level as Retribution or Protection and heal dungeons in healing gear; dual specialization opens at 40.",
}
Tab(H, "talente", "Talente", "Talents", nil, nil)

Tab(H, "rotation", "Heilen", "Healing",
B .. "So heilst du als Heilig-Paladin (Conquestcapped, Wowhead):" .. E .. "\n\n" ..
G .. "1. Eid des Lichts auf den Haupttank" .. E .. "\nVor dem Kampf. Erhöht deine Heilung auf ihm deutlich, hält 1 Stunde.\n\n" ..
G .. "2. Lichtblitz" .. E .. "\nDein Hauptzauber: schnell und billig, macht den Großteil der Heilung.\n\n" ..
G .. "3. Heiliger Schock" .. E .. "\nSpontan auf alle anderen, die Schaden nehmen – auch in der Bewegung.\n\n" ..
G .. "4. Lichtwacht" .. E .. "\nVor Gruppenschaden setzen. Heiliger Schock auf das Ziel heilt die ganze Gruppe und hat keine Abklingzeit.\n\n" ..
G .. "5. Heiliges Licht" .. E .. "\nFür große Treffer – am besten mit Lichtinfusion (1 Sek. schneller nach einem Krit).\n\n" ..
G .. "6. Göttliche Gunst" .. E .. "\nSicherer Krit für einen wichtigen Heilzauber (gibt über Illumination Mana zurück).\n\n" ..
R .. "Tipp:" .. E .. " Immer den höchsten Rang nutzen: Herunterranken spart in Forever kein Mana.",

B .. "How to heal as a Holy Paladin (Conquestcapped, Wowhead):" .. E .. "\n\n" ..
G .. "1. Oath of Light on the main tank" .. E .. "\nBefore the fight. Greatly increases your healing on them, lasts 1 hour.\n\n" ..
G .. "2. Flash of Light" .. E .. "\nYour main spell: quick and cheap, does most of the healing.\n\n" ..
G .. "3. Holy Shock" .. E .. "\nInstant on everyone else taking damage – also while moving.\n\n" ..
G .. "4. Light's Vigil" .. E .. "\nPlace it before group damage. Holy Shock on that target heals the whole group with no cooldown.\n\n" ..
G .. "5. Holy Light" .. E .. "\nFor big hits – ideally with Infusion of Light (1 sec faster after a crit).\n\n" ..
G .. "6. Divine Favor" .. E .. "\nGuaranteed crit for an important heal (refunds mana via Illumination).\n\n" ..
R .. "Tip:" .. E .. " Always use the top rank: downranking does not save mana in Forever.")

Tab(H, "cooldowns", "Cooldowns & Mana", "Cooldowns & mana",
B .. "Notknöpfe und Mana:" .. E .. "\n\n" ..
G .. "Göttliche Gunst" .. E .. "\nNächste Heilung kritisch.\n\n" ..
G .. "Handauflegung" .. E .. "\nHeilt um dein max. Leben, kostet alles Mana · 20 Min. Abklingzeit.\n\n" ..
G .. "Segen des Schutzes" .. E .. "\nRettet Stoffträger, die Aggro ziehen (10 Sek. immun gegen Körperliches).\n\n" ..
G .. "Gottesschild" .. E .. "\nNotfall-Immunität für dich (löst Vorahnung aus).\n\n" ..
G .. "Mana" .. E .. "\n• Siegel der Weisheit + Richturteil: Treffer auf das Ziel geben Mana zurück.\n" ..
"• Gesegnetes Richturteil gibt die Siegelkosten großteils zurück.\n" ..
"• Segen der Weisheit auf dich: Mana alle 5 Sek.\n" ..
"• Kritische Heilungen + Illumination = Mana zurück.",

B .. "Panic buttons and mana:" .. E .. "\n\n" ..
G .. "Divine Favor" .. E .. "\nNext heal crits.\n\n" ..
G .. "Lay on Hands" .. E .. "\nHeals for your max health, costs all mana · 20 min cooldown.\n\n" ..
G .. "Blessing of Protection" .. E .. "\nSaves cloth wearers who pull aggro (10 sec immune to physical).\n\n" ..
G .. "Divine Shield" .. E .. "\nEmergency immunity for you (causes Forbearance).\n\n" ..
G .. "Mana" .. E .. "\n• Seal of Wisdom + Judgement: hits on the target restore mana.\n" ..
"• Sanctified Judgement refunds most of the seal cost.\n" ..
"• Blessing of Wisdom on yourself: mana every 5 sec.\n" ..
"• Critical heals + Illumination = mana back.")

Tab(H, "level", "Levelpfad", "Leveling path", nil, nil)

Tab(H, "werte", "Werte-Prio", "Stat priority",
B .. "Werte-Prio laut Method.gg, von oben nach unten:" .. E .. "\n\n" ..
G .. "1. Heilung (Heilkraft)" .. E .. ": erhöht direkt jede Heilung\n\n" ..
G .. "2. Intelligenz" .. E .. ": mehr Mana und Zauber-Krit\n\n" ..
G .. "3. Kritische Trefferchance" .. E .. ": stärkere Heilung und Mana über Illumination\n\n" ..
G .. "4. Mana alle 5 Sek." .. E .. ": feste Regeneration, auch im Kampf\n\n" ..
G .. "5. Willenskraft" .. E .. ": Regeneration außerhalb des Zauberns – Andacht behält 30 %\n\n" ..
G .. "6. Tempo" .. E .. ": kürzere Zauberzeiten\n\n" ..
R .. "Hinweis:" .. E .. " Trefferchance brauchst du nicht – Heilungen verfehlen nie.",

B .. "Stat priority from Method.gg, top to bottom:" .. E .. "\n\n" ..
G .. "1. Healing power" .. E .. ": directly increases every heal\n\n" ..
G .. "2. Intellect" .. E .. ": more mana and spell crit\n\n" ..
G .. "3. Crit chance" .. E .. ": stronger heals and mana via Illumination\n\n" ..
G .. "4. Mana per 5 sec" .. E .. ": fixed regen, also in combat\n\n" ..
G .. "5. Spirit" .. E .. ": regen while not casting – Reverence keeps 30 %\n\n" ..
G .. "6. Haste" .. E .. ": shorter cast times\n\n" ..
R .. "Note:" .. E .. " You don't need hit – heals never miss.")

Tab(H, "verzaubern", "Buffs & Tränke", "Buffs & potions",
B .. "Vor dem Raid:" .. E .. "\n\n" ..
G .. "Segen" .. E .. "\nSegen der Weisheit für dich, Segen des Lichts auf Tanks (Absprache mit den anderen Paladinen).\n\n" ..
G .. "Siegel" .. E .. "\nSiegel der Weisheit oder des Lichts richten, dann im Kampf nicht mehr nachlegen.\n\n" ..
G .. "Verbrauchsgüter" .. E .. "\n• Manatränke für lange Kämpfe\n• Mana-Öl auf die Waffe\n• Essen mit Mana-Regeneration oder Intelligenz\n\n" ..
R .. "Hinweis:" .. E .. " Die Quellen nennen für Forever noch keine eigene Verzauberungsliste für Heilig – nimm Heilkraft, Intelligenz und Mana/5 Sek.",

B .. "Before the raid:" .. E .. "\n\n" ..
G .. "Blessings" .. E .. "\nBlessing of Wisdom for you, Blessing of Light on tanks (coordinate with the other Paladins).\n\n" ..
G .. "Seals" .. E .. "\nJudge Seal of Wisdom or Light, then don't refresh during combat.\n\n" ..
G .. "Consumables" .. E .. "\n• Mana potions for long fights\n• Mana oil on your weapon\n• Food with mana regen or intellect\n\n" ..
R .. "Note:" .. E .. " The sources don't list Forever-specific Holy enchants yet – take healing power, intellect and mana per 5 sec.")

H.BIS = {
  { slot = 1, id = 12633, name = "Whitesoul Helm", nameEn = "Whitesoul Helm", kind = "craft",
    srcDe = "Schmiedekunst", srcEn = "Blacksmithing" },
  { slot = 2, id = 18723, name = "Animated Chain Necklace", nameEn = "Animated Chain Necklace", kind = "drop",
    srcDe = "Stratholme", srcEn = "Stratholme" },
  { slot = 3, id = 272855, name = "Premier Luminous Shoulders", nameEn = "Premier Luminous Shoulders", kind = "rep",
    srcDe = "PvP-Händler", srcEn = "PvP vendor" },
  { slot = 15, id = 272413, name = "Drape of Recovery", nameEn = "Drape of Recovery", kind = "vendor",
    srcDe = "Pix Xizzix, Schlingendorntal · 75 Tarnished Undermine Real", srcEn = "Pix Xizzix, Stranglethorn Vale · 75 Tarnished Undermine Real" },
  { slot = 5, id = 280027, name = "Crownroar Chestplate", nameEn = "Crownroar Chestplate", kind = "drop",
    srcDe = "Shaper's Terrace", srcEn = "Shaper's Terrace" },
  { slot = 9, id = 13969, name = "Loomguard Armbraces", nameEn = "Loomguard Armbraces", kind = "drop",
    srcDe = "Scholomance", srcEn = "Scholomance" },
  { slot = 10, id = 273363, name = "Premier Luminous Gauntlets", nameEn = "Premier Luminous Gauntlets", kind = "rep",
    srcDe = "PvP-Händler", srcEn = "PvP vendor" },
  { slot = 6, id = 18327, name = "Whipvine Cord", nameEn = "Whipvine Cord", kind = "drop",
    srcDe = "Düsterbruch", srcEn = "Dire Maul" },
  { slot = 7, id = 18386, name = "Padre's Trousers", nameEn = "Padre's Trousers", kind = "drop",
    srcDe = "Düsterbruch", srcEn = "Dire Maul" },
  { slot = 8, id = 13954, name = "Verdant Footpads", nameEn = "Verdant Footpads", kind = "drop",
    srcDe = "Stratholme", srcEn = "Stratholme" },
  { slot = 11, id = 16058, name = "Fordring's Seal", nameEn = "Fordring's Seal", kind = "quest",
    srcDe = "Quest „In Dreams“", srcEn = "Quest \"In Dreams\"" },
  { slot = 12, id = 22334, name = "Band of Mending", nameEn = "Band of Mending", kind = "drop",
    srcDe = "Stratholme", srcEn = "Stratholme" },
  { slot = 13, id = 272439, name = "Serenity Field", nameEn = "Serenity Field", kind = "vendor",
    srcDe = "Pix Xizzix · 125 Tarnished Undermine Real", srcEn = "Pix Xizzix · 125 Tarnished Undermine Real" },
  { slot = 14, id = 11819, name = "Second Wind", nameEn = "Second Wind", kind = "drop",
    srcDe = "Schwarzfelstiefen", srcEn = "Blackrock Depths" },
  { slot = 16, id = 18717, name = "Hammer of the Grand Crusader", nameEn = "Hammer of the Grand Crusader", kind = "drop",
    srcDe = "Stratholme", srcEn = "Stratholme" },
  { slot = 18, id = 272436, name = "Libram of Economy", nameEn = "Libram of Economy", kind = "vendor",
    srcDe = "Pix Xizzix · 50 Tarnished Undermine Real", srcEn = "Pix Xizzix · 50 Tarnished Undermine Real" },
}
Tab(H, "bis", "Pre-Raid BiS", "Pre-raid BiS", nil, nil)
FillLevels(H)
FillSlots(H.BIS)

------------------------------------------------------------
------------------------------------------------------------
-- SCHOCKADIN (Heilig-Schaden) · 23/0/28
------------------------------------------------------------
------------------------------------------------------------
local S = NewSpec("shock", {
  de = "Schockadin", en = "Shockadin", titleDe = "Schockadin", titleEn = "Shockadin",
  sourceDe = "Quellen: Wowhead, Conquestcapped · Patch 1.60.1",
  sourceEn = "Sources: Wowhead, Conquestcapped · patch 1.60.1",
  bisHeadDe = "Pre-Raid-Set laut Conquestcapped (Patch 1.60.1). Maus auf das Symbol: alle Werte.",
  bisHeadEn = "Pre-raid set from Conquestcapped (patch 1.60.1). Hover the icon for all stats.",
})

S.BUILD_NAME = { "Dungeon- & Raid-Build 23/0/28 (Heilig 23 · Vergeltung 28)", "Dungeon & raid build 23/0/28 (Holy 23 · Retribution 28)" }
S.BUILD = {
  T(1, 5, 20262, "Göttliche Stärke", "Divine Strength",
    "+10 % Stärke. Ergänzt nach Baumregeln.", "+10 % strength. Completed by tree rules."),
  T(1, 1, 20237, "Heilendes Licht", "Healing Light",
    "Etwas mehr Heilung für Notfall-Schocks. Ergänzt nach Baumregeln.", "A bit more healing for emergency shocks. Completed by tree rules."),
  T(1, 2, 1310899, "Andacht", "Reverence",
    "30 % Manaregeneration beim Zaubern. Ergänzt nach Baumregeln.", "30 % mana regen while casting. Completed by tree rules."),
  T(1, 5, 20224, "Verbesserte Siegel", "Improved Seals",
    "Mehr Schaden durch Siegel & Richturteile.", "More seal & Judgement damage."),
  T(1, 2, 429144, "Reinigende Macht", "Purifying Power",
    "Exorzismus & Heiliger Zorn: halbe Abklingzeit.", "Exorcism & Holy Wrath: half cooldown."),
  T(1, 1, 20216, "Göttliche Gunst", "Divine Favor",
    "Sicherer Krit für den nächsten Heiligen Schock.", "Guaranteed crit for your next Holy Shock."),
  T(1, 2, 1237268, "Heiliges Medium", "Holy Conduit",
    "Weihe, Heiliger Zorn, Exorzismus & Hammer des Zorns 40 % billiger.", "Consecration, Holy Wrath, Exorcism & Hammer of Wrath cost 40 % less."),
  T(1, 2, 1310904, "Göttliche Präzision", "Divine Precision",
    "+8 % Treffer mit Heiligzaubern.", "+8 % hit with holy spells."),
  T(1, 2, 1310905, "Geweihter Boden", "Consecrated Ground",
    "+10 % Heiligschaden gegen die ersten 4 Gegner in deiner Weihe.", "+10 % holy damage against the first 4 enemies in your Consecration."),
  T(1, 1, 1311606, "Heiliger Schock", "Holy Shock",
    "Spontan, 10 Sek. Abklingzeit, Schaden auf Reichweite oder Heilung.", "Instant, 10 sec cooldown, ranged damage or a heal."),
  T(3, 5, 20101, "Segnung", "Benediction",
    "Spontanzauber 10 % billiger.", "Instant spells cost 10 % less."),
  T(3, 2, 25956, "Verbessertes Richturteil", "Improved Judgement",
    "Kürzere Abklingzeit von Richturteil.", "Shorter Judgement cooldown."),
  T(3, 3, 20117, "Überzeugung", "Conviction",
    "+3 % kritische Trefferchance.", "+3 % crit."),
  T(3, 3, 1311074, "Gesegnetes Richturteil", "Sanctified Judgement",
    "Richturteil gibt Siegel-Mana zurück. Ergänzt nach Baumregeln.", "Judgement refunds seal mana. Completed by tree rules."),
  T(3, 1, 20375, "Siegel des Befehls", "Seal of Command",
    "Voraussetzung für Rache.", "Required for Vengeance."),
  T(3, 2, 26022, "Streben nach Gerechtigkeit", "Pursuit of Justice",
    "Mehr Lauftempo. Ergänzt nach Baumregeln.", "More run speed. Completed by tree rules."),
  T(3, 2, 9452, "Rechtschaffene Schwächung", "Vindication",
    "Nahkampftreffer senken die Angriffskraft des Ziels.", "Melee hits lower the target's attack power."),
  T(3, 1, 1311087, "Heiliger Richter", "Sacred Arbiter",
    "+20 % Schaden mit Heiliger Stoß, erneuert Richturteile. Ergänzt nach Baumregeln.", "+20 % Holy Strike damage, refreshes Judgements. Completed by tree rules."),
  T(3, 3, 20111, "Zweihandwaffen-Spezialisierung", "Two-Handed Weapon Specialization",
    "Mehr Schaden mit Zweihandwaffen.", "More damage with two-handed weapons."),
  T(3, 3, 20049, "Rache", "Vengeance",
    "Mehr Schaden nach kritischen Treffern. Ergänzt nach Baumregeln.", "More damage after crits. Completed by tree rules."),
  T(3, 3, 1311084, "Champion des Lichts", "Champion of the Light",
    "Zauberschaden bis zu 100 % deiner Intelligenz (3/5 laut Quelle).", "Spell damage up to 100 % of your intellect (3/5 per source)."),
}
S.LEVELPOINTS = {
  { 10, 14, "Divine Strength" }, { 15, 19, "Improved Seals" }, { 20, 21, "Purifying Power" }, { 22, 22, "Divine Favor" },
  { 23, 24, "Holy Conduit" }, { 25, 26, "Reverence" }, { 27, 28, "Divine Precision" }, { 29, 29, "Healing Light" },
  { 30, 30, "Holy Shock" }, { 31, 32, "Consecrated Ground" }, { 33, 37, "Benediction" }, { 38, 40, "Conviction" },
  { 41, 42, "Improved Judgement" }, { 43, 45, "Sanctified Judgement" }, { 46, 46, "Seal of Command" },
  { 47, 48, "Pursuit of Justice" }, { 49, 49, "Sacred Arbiter" }, { 50, 52, "Two-Handed Weapon Specialization" },
  { 53, 55, "Vengeance" }, { 56, 57, "Vindication" }, { 58, 60, "Champion of the Light" },
}
S.LEVELPATH = {
  { 10, 22, "Göttliche Stärke 5/5 · Verbesserte Siegel 5/5 · Reinigende Macht 2/2", "Divine Strength 5/5 · Improved Seals 5/5 · Purifying Power 2/2",
    "22: Göttliche Gunst", "22: Divine Favor" },
  { 23, 29, "Heiliges Medium 2/2 · Andacht 2/2 · Göttliche Präzision 2/2", "Holy Conduit 2/2 · Reverence 2/2 · Divine Precision 2/2",
    "29: Heilendes Licht 1/3", "29: Healing Light 1/3" },
  { 30, 32, "Heiliger Schock · Geweihter Boden 2/2", "Holy Shock · Consecrated Ground 2/2",
    "Ab jetzt Heiliger Schock auf Abklingzeit", "From now on Holy Shock on cooldown" },
  { 33, 45, "Segnung 5/5 · Überzeugung 3/3 · Verb. Richturteil 2/2 · Gesegnetes Richturteil 3/3", "Benediction 5/5 · Conviction 3/3 · Impr. Judgement 2/2 · Sanctified Judgement 3/3",
    "Mehr Mana und Krit", "More mana and crit" },
  { 46, 52, "Siegel des Befehls · Streben 2/2 · Heiliger Richter · Zweihand-Spez. 3/3", "Seal of Command · Pursuit 2/2 · Sacred Arbiter · Two-Hand Spec. 3/3",
    "", "" },
  { 53, 60, "Rache 3/3 · Rechtschaffene Schwächung 2/2 · Champion des Lichts 3/5", "Vengeance 3/3 · Vindication 2/2 · Champion of the Light 3/5",
    "", "" },
}
S.LEVELTIP = {
  R .. "Leveling-Tipp:" .. E .. " Weihe beim Questen nur gegen viele Gegner. Hammer des Zorns setzt den Schwungtimer zurück – direkt nach einem Nahkampfschlag wirken.",
  R .. "Leveling tip:" .. E .. " While questing use Consecration only against many enemies. Hammer of Wrath resets the swing timer – cast it right after a melee swing.",
}
Tab(S, "talente", "Talente", "Talents", nil, nil)

Tab(S, "rotation", "Rotation", "Rotation",
B .. "Prioritätsliste laut Wowhead – gilt für 1 Ziel und AoE:" .. E .. "\n\n" ..
G .. "1. Siegel des Kreuzfahrers richten" .. E .. "\nAuf Gegner, die länger leben, dann zu Siegel der Rechtschaffenheit wechseln.\n\n" ..
G .. "2. Siegel der Rechtschaffenheit" .. E .. "\nImmer aktiv halten.\n\n" ..
G .. "3. Richturteil" .. E .. "\nAuf Abklingzeit.\n\n" ..
G .. "4. Weihe" .. E .. "\nAuf Abklingzeit unter den Gegnern, solange das Mana reicht.\n\n" ..
G .. "5. Heiliger Stoß" .. E .. "\nAuf Abklingzeit.\n\n" ..
G .. "6. Heiliger Schock" .. E .. "\nAuf Abklingzeit (10 Sek. in Forever), trifft auch auf Reichweite.\n\n" ..
G .. "7. Hammer des Zorns" .. E .. "\nUnter 20 % Leben – direkt nach einem Nahkampfschlag.\n\n" ..
G .. "8. Exorzismus" .. E .. "\nGegen Untote & Dämonen.\n\n" ..
R .. "Mana knapp?" .. E .. " Zuerst die Weihe weglassen.",

B .. "Priority list from Wowhead – same for single target and AoE:" .. E .. "\n\n" ..
G .. "1. Judge Seal of the Crusader" .. E .. "\nOn enemies that live longer, then switch to Seal of Righteousness.\n\n" ..
G .. "2. Seal of Righteousness" .. E .. "\nAlways keep it up.\n\n" ..
G .. "3. Judgement" .. E .. "\nOn cooldown.\n\n" ..
G .. "4. Consecration" .. E .. "\nOn cooldown under the enemies, as long as mana allows.\n\n" ..
G .. "5. Holy Strike" .. E .. "\nOn cooldown.\n\n" ..
G .. "6. Holy Shock" .. E .. "\nOn cooldown (10 sec in Forever), also hits at range.\n\n" ..
G .. "7. Hammer of Wrath" .. E .. "\nBelow 20 % health – right after a melee swing.\n\n" ..
G .. "8. Exorcism" .. E .. "\nAgainst undead & demons.\n\n" ..
R .. "Low on mana?" .. E .. " Drop Consecration first.")

Tab(S, "cooldowns", "Cooldowns", "Cooldowns",
B .. "Was du drückst und wann:" .. E .. "\n\n" ..
G .. "Göttliche Gunst" .. E .. "\n2 Min.: nächster Heiliger Schock trifft sicher kritisch. Vor dem Pull und immer, wenn bereit.\n\n" ..
G .. "Schmuck, Tränke, Volksfähigkeiten" .. E .. "\nKein eigener Burst wie Zornige Vergeltung: am Kampfanfang auf Abklingzeit nutzen.\n\n" ..
G .. "Heiliger Schock auf Verbündete" .. E .. "\nWird jemand knapp, heile ihn statt den Gegner zu treffen.\n\n" ..
G .. "Handauflegung · Gottesschild · Segen des Schutzes" .. E .. "\nNotfälle (Gottesschild & Segen lösen Vorahnung aus).",

B .. "What to press and when:" .. E .. "\n\n" ..
G .. "Divine Favor" .. E .. "\n2 min: next Holy Shock is a guaranteed crit. Before the pull and whenever it is ready.\n\n" ..
G .. "Trinkets, potions, racials" .. E .. "\nNo burst like Avenging Wrath: use them on cooldown at the start of the fight.\n\n" ..
G .. "Holy Shock on allies" .. E .. "\nIf someone gets low, heal them instead of hitting the enemy.\n\n" ..
G .. "Lay on Hands · Divine Shield · Blessing of Protection" .. E .. "\nEmergencies (Divine Shield & Blessing cause Forbearance).")

Tab(S, "level", "Levelpfad", "Leveling path", nil, nil)

Tab(S, "werte", "Werte-Prio", "Stat priority",
B .. "Alles skaliert mit Zaubermacht (Wowhead) – Schockadin will Caster-lastige Ausrüstung:" .. E .. "\n\n" ..
G .. "1. Zaubermacht" .. E .. ": Heiliger Schock, Richturteil, Weihe, Heiliger Stoß\n\n" ..
G .. "2. Intelligenz" .. E .. ": Mana – und über Champion des Lichts zusätzlicher Zauberschaden\n\n" ..
G .. "3. Kritische Trefferchance" .. E .. ": in Forever für Nahkampf & Zauber gemeinsam\n\n" ..
G .. "4. Trefferchance" .. E .. ": Göttliche Präzision gibt schon +8 % auf Heiligzauber\n\n" ..
G .. "5. Stärke" .. E .. ": für die Nahkampfschläge\n\n" ..
R .. "Hinweis:" .. E .. " Die Reihenfolge ist aus den Quellen abgeleitet, eine feste Schockadin-Prio nennen sie nicht. Laut Conquestcapped: Treffer-Cap gegen Bosse 8 % (Nahkampf) und 17 % (Zauber).",

B .. "Everything scales with spell power (Wowhead) – Shockadin wants caster-leaning gear:" .. E .. "\n\n" ..
G .. "1. Spell power" .. E .. ": Holy Shock, Judgement, Consecration, Holy Strike\n\n" ..
G .. "2. Intellect" .. E .. ": mana – and extra spell damage via Champion of the Light\n\n" ..
G .. "3. Crit chance" .. E .. ": shared by melee & spells in Forever\n\n" ..
G .. "4. Hit" .. E .. ": Divine Precision already gives +8 % to holy spells\n\n" ..
G .. "5. Strength" .. E .. ": for your melee swings\n\n" ..
R .. "Note:" .. E .. " This order is derived from the sources, they don't give a fixed Shockadin priority. Per Conquestcapped: hit cap vs bosses is 8 % (melee) and 17 % (spells).")

Tab(S, "verzaubern", "Mana & Buffs", "Mana & buffs",
B .. "Mana ist dein größtes Limit (Wowhead):" .. E .. "\n\n" ..
G .. "Talente" .. E .. "\nGesegnetes Richturteil, Segnung und Heiliges Medium sparen am meisten.\n\n" ..
G .. "Weisheit" .. E .. "\nRichturteil der Weisheit auf dem Ziel und Segen der Weisheit auf dir.\n\n" ..
G .. "Weihe" .. E .. "\nAls Erstes streichen, wenn das Mana knapp wird.\n\n" ..
G .. "Verbrauchsgüter" .. E .. "\nManatränke, Zauberschaden-Elixiere und Essen mit Intelligenz oder Zaubermacht.",

B .. "Mana is your biggest limit (Wowhead):" .. E .. "\n\n" ..
G .. "Talents" .. E .. "\nSanctified Judgement, Benediction and Holy Conduit save the most.\n\n" ..
G .. "Wisdom" .. E .. "\nJudgement of Wisdom on the target and Blessing of Wisdom on you.\n\n" ..
G .. "Consecration" .. E .. "\nThe first thing to drop when mana runs low.\n\n" ..
G .. "Consumables" .. E .. "\nMana potions, spell damage elixirs and food with intellect or spell power.")

S.BIS = {
  { slot = 1, id = 250599, name = "Stalwart Helm", nameEn = "Stalwart Helm", kind = "craft",
    srcDe = "Schmiedekunst (Bauplan von Bloodaxe Veteran, Obere Schwarzfelsspitze)", srcEn = "Blacksmithing (plans from Bloodaxe Veteran, Upper Blackrock Spire)" },
  { slot = 2, id = 22403, name = "Nacreous Shell Necklace", nameEn = "Nacreous Shell Necklace", kind = "drop",
    srcDe = "Kanonenmeister Willey, Stratholme", srcEn = "Cannon Master Willey, Stratholme" },
  { slot = 3, id = 226969, name = "Soulforge Spaulders", nameEn = "Soulforge Spaulders", kind = "quest",
    srcDe = "T0.5-Questreihe (Vergeltung)", srcEn = "T0.5 quest line (Retribution)" },
  { slot = 15, id = 272411, name = "Arcanoweave Cloak", nameEn = "Arcanoweave Cloak", kind = "vendor",
    srcDe = "Pix Xizzix · 75 Tarnished Undermine Real", srcEn = "Pix Xizzix · 75 Tarnished Undermine Real" },
  { slot = 5, id = 226973, name = "Soulforge Breastplate", nameEn = "Soulforge Breastplate", kind = "quest",
    srcDe = "T0.5-Questreihe (Vergeltung)", srcEn = "T0.5 quest line (Retribution)" },
  { slot = 9, id = 226970, name = "Soulforge Bracers", nameEn = "Soulforge Bracers", kind = "quest",
    srcDe = "T0.5-Questreihe (Vergeltung)", srcEn = "T0.5 quest line (Retribution)" },
  { slot = 10, id = 12632, name = "Storm Gauntlets", nameEn = "Storm Gauntlets", kind = "craft",
    srcDe = "Lederverarbeitung", srcEn = "Leatherworking" },
  { slot = 6, id = 18405, name = "Belt of the Archmage", nameEn = "Belt of the Archmage", kind = "craft",
    srcDe = "Schneiderei", srcEn = "Tailoring" },
  { slot = 7, id = 250598, name = "Champion's Legplates", nameEn = "Champion's Legplates", kind = "craft",
    srcDe = "Schmiedekunst (Herkunft des Bauplans unbestätigt)", srcEn = "Blacksmithing (plans source unconfirmed)" },
  { slot = 8, id = 226974, name = "Soulforge Warboots", nameEn = "Soulforge Warboots", kind = "quest",
    srcDe = "T0.5-Questreihe (Vergeltung)", srcEn = "T0.5 quest line (Retribution)" },
  { slot = 11, id = 272406, name = "Channeler's Ring", nameEn = "Channeler's Ring", kind = "vendor",
    srcDe = "Pix Xizzix · 75 Tarnished Undermine Real", srcEn = "Pix Xizzix · 75 Tarnished Undermine Real" },
  { slot = 12, id = 22433, name = "Don Mauricio's Band of Domination", nameEn = "Don Mauricio's Band of Domination", kind = "drop",
    srcDe = "Dunkelmeister Gandling, Scholomance", srcEn = "Darkmaster Gandling, Scholomance" },
  { slot = 13, id = 22321, name = "Heart of Wyrmthalak", nameEn = "Heart of Wyrmthalak", kind = "drop",
    srcDe = "Oberanführer Wyrmthalak, Untere Schwarzfelsspitze", srcEn = "Overlord Wyrmthalak, Lower Blackrock Spire" },
  { slot = 14, id = 13213, name = "Smolderweb's Eye", nameEn = "Smolderweb's Eye", kind = "drop",
    srcDe = "Mutter Glimmernetz, Untere Schwarzfelsspitze", srcEn = "Mother Smolderweb, Lower Blackrock Spire" },
  { slot = 16, id = 22333, name = "Hammer of Divine Might", nameEn = "Hammer of Divine Might", kind = "drop",
    srcDe = "Kormok, Scholomance (Kohlenbecken der Beschwörung)", srcEn = "Kormok, Scholomance (Brazier of Beckoning)" },
  { slot = 18, id = 272435, name = "Libram of Law", nameEn = "Libram of Law", kind = "vendor",
    srcDe = "Pix Xizzix · 50 Tarnished Undermine Real", srcEn = "Pix Xizzix · 50 Tarnished Undermine Real" },
}
Tab(S, "bis", "Pre-Raid BiS", "Pre-raid BiS", nil, nil)
FillLevels(S)
FillSlots(S.BIS)

------------------------------------------------------------
------------------------------------------------------------
-- VERGELTER (Nahkampf-Schaden) · 12/8/31 mit Entfesselter Zorn
------------------------------------------------------------
------------------------------------------------------------
local V = NewSpec("ret", {
  de = "Vergelter", en = "Retribution", titleDe = "Vergelter-Paladin", titleEn = "Retribution Paladin",
  sourceDe = "Quellen: Wowhead, Timesaver, Method · Patch 1.60.1",
  sourceEn = "Sources: Wowhead, Timesaver, Method · patch 1.60.1",
  bisHeadDe = "Pre-Raid-Set laut Method.gg (Seelenschmiede-Set, Patch 1.60.1). Maus auf das Symbol: alle Werte.",
  bisHeadEn = "Pre-raid set from Method.gg (Soulforge set, patch 1.60.1). Hover the icon for all stats.",
})

V.BUILD_NAME = { "Raid-Build 12/8/31 mit Entfesselter Zorn", "Raid build 12/8/31 with Unsealed Wrath" }
V.BUILD = {
  T(1, 5, 20262, "Göttliche Stärke", "Divine Strength",
    "+10 % Stärke.", "+10 % strength."),
  T(1, 5, 20224, "Verbesserte Siegel", "Improved Seals",
    "Mehr Schaden durch Siegel & Richturteile.", "More seal & Judgement damage."),
  T(1, 2, 1237268, "Heiliges Medium", "Holy Conduit",
    "Weihe, Exorzismus & Hammer des Zorns 40 % billiger.", "Consecration, Exorcism & Hammer of Wrath cost 40 % less."),
  T(2, 5, 20257, "Göttliche Weisheit", "Divine Intellect",
    "Mehr Intelligenz und Mana.", "More intellect and mana."),
  T(2, 3, 20189, "Präzision", "Precision",
    "+3 % Nahkampf-Trefferchance.", "+3 % melee hit."),
  T(3, 5, 20101, "Segnung", "Benediction",
    "Spontanzauber 10 % billiger – jeder Siegelwechsel kostet Mana.", "Instant spells cost 10 % less – every seal swap costs mana."),
  T(3, 2, 25956, "Verbessertes Richturteil", "Improved Judgement",
    "Kürzere Abklingzeit von Richturteil.", "Shorter Judgement cooldown."),
  T(3, 3, 20117, "Überzeugung", "Conviction",
    "+3 % kritische Trefferchance.", "+3 % crit."),
  T(3, 3, 1311074, "Gesegnetes Richturteil", "Sanctified Judgement",
    "Richturteil gibt einen Großteil der Siegel-Manakosten zurück.", "Judgement refunds most of the seal's mana cost."),
  T(3, 1, 20375, "Siegel des Befehls", "Seal of Command",
    "Dein Hauptsiegel mit langsamer Zweihandwaffe.", "Your main seal with a slow two-hander."),
  T(3, 2, 26022, "Streben nach Gerechtigkeit", "Pursuit of Justice",
    "Mehr Lauftempo.", "More run speed."),
  T(3, 1, 9453, "Unumstößlicher Glaube", "Unyielding Faith",
    "Kürzere Furcht- & Desorientierungseffekte. Freier Punkt laut Wowhead.", "Shorter fear & disorient effects. Free point per Wowhead."),
  T(3, 1, 1311087, "Heiliger Richter", "Sacred Arbiter",
    "+20 % Schaden mit Heiliger Stoß, erneuert Richturteile.", "+20 % Holy Strike damage, refreshes Judgements."),
  T(3, 3, 20111, "Zweihandwaffen-Spezialisierung", "Two-Handed Weapon Specialization",
    "Mehr Schaden mit Zweihandwaffen.", "More damage with two-handed weapons."),
  T(3, 1, 20066, "Buße", "Repentance",
    "Humanoide bis 6 Sek. außer Gefecht – Befehl-Richturteil macht dann doppelten Schaden.", "Incapacitates humanoids up to 6 sec – Command's Judgement then deals double damage."),
  T(3, 3, 20049, "Rache", "Vengeance",
    "Mehr Schaden nach kritischen Treffern.", "More damage after crits."),
  T(3, 5, 1311084, "Champion des Lichts", "Champion of the Light",
    "Zauberschaden bis zu 100 % deiner Intelligenz.", "Spell damage up to 100 % of your intellect."),
  T(3, 1, 1310735, "Entfesselter Zorn", "Unsealed Wrath",
    "Speichert bis zu 3 Kopien deines Siegels – ersetzt das Siegel-Twisten.", "Stores up to 3 copies of your seal – replaces seal twisting."),
}
V.LEVELPOINTS = {
  { 10, 14, "Benediction" }, { 15, 17, "Conviction" }, { 18, 19, "Improved Judgement" }, { 20, 20, "Seal of Command" },
  { 21, 22, "Pursuit of Justice" }, { 23, 25, "Sanctified Judgement" }, { 26, 26, "Sacred Arbiter" },
  { 27, 29, "Two-Handed Weapon Specialization" }, { 30, 30, "Repentance" }, { 31, 33, "Vengeance" },
  { 34, 34, "Unyielding Faith" }, { 35, 39, "Champion of the Light" }, { 40, 40, "Unsealed Wrath" },
  { 41, 45, "Divine Strength" }, { 46, 50, "Improved Seals" }, { 51, 52, "Holy Conduit" },
  { 53, 57, "Divine Intellect" }, { 58, 60, "Precision" },
}
V.LEVELPATH = {
  { 10, 20, "Segnung 5/5 · Überzeugung 3/3 · Verb. Richturteil 2/2 · Siegel des Befehls", "Benediction 5/5 · Conviction 3/3 · Impr. Judgement 2/2 · Seal of Command",
    "Bis 20 Siegel der Rechtschaffenheit, ab 20 Siegel des Befehls", "Seal of Righteousness until 20, Seal of Command from 20" },
  { 21, 29, "Streben 2/2 · Gesegnetes Richturteil 3/3 · Heiliger Richter · Zweihand-Spez. 3/3", "Pursuit 2/2 · Sanctified Judgement 3/3 · Sacred Arbiter · Two-Hand Spec. 3/3",
    "", "" },
  { 30, 34, "Buße · Rache 3/3 · Unumstößlicher Glaube 1/2", "Repentance · Vengeance 3/3 · Unyielding Faith 1/2",
    "", "" },
  { 35, 40, "Champion des Lichts 5/5 · Entfesselter Zorn", "Champion of the Light 5/5 · Unsealed Wrath",
    "Ab 40: 3 Stapel Befehl sammeln, dann ein Schlag mit Rechtschaffenheit", "From 40: build 3 Command stacks, then one swing with Righteousness" },
  { 41, 52, "Göttliche Stärke 5/5 · Verbesserte Siegel 5/5 · Heiliges Medium 2/2", "Divine Strength 5/5 · Improved Seals 5/5 · Holy Conduit 2/2",
    "", "" },
  { 53, 60, "Göttliche Weisheit 5/5 · Präzision 3/3", "Divine Intellect 5/5 · Precision 3/3",
    "", "" },
}
V.LEVELTIP = {
  R .. "Leveling-Tipp:" .. E .. " Weihe beim Questen nur gegen viele Gegner. Reihenfolge nach Timesaver, Heiliges Medium auf 51–52 vorgezogen, weil es 10 Punkte im Heilig-Baum braucht.",
  R .. "Leveling tip:" .. E .. " While questing use Consecration only against many enemies. Order per Timesaver, Holy Conduit moved to 51–52 because it needs 10 points in Holy.",
}
Tab(V, "talente", "Talente", "Talents", nil, nil)

Tab(V, "rotation", "Rotation: 1 Ziel", "Rotation: single",
B .. "Prioritätsliste laut Wowhead (Entfesselter Zorn):" .. E .. "\n\n" ..
G .. "1. Siegel des Kreuzfahrers richten" .. E .. "\nAuf Gegner, die länger leben, dann zu Siegel des Befehls wechseln.\n\n" ..
G .. "2. Siegel des Befehls" .. E .. "\nImmer aktiv halten.\n\n" ..
G .. "3. Richturteil" .. E .. "\nAuf Abklingzeit – es verbraucht dein Siegel in Forever nicht mehr.\n\n" ..
G .. "4. Hammer des Zorns" .. E .. "\nUnter 20 % Leben.\n\n" ..
G .. "5. Heiliger Stoß" .. E .. "\nAuf Abklingzeit, erneuert auch deine Richturteile.\n\n" ..
G .. "6. 3 Stapel Entfesselter Zorn" .. E .. "\nFür den nächsten Schlag zu Siegel der Rechtschaffenheit wechseln, danach zurück zu Befehl.\n\n" ..
G .. "7. Exorzismus" .. E .. "\nGegen Untote & Dämonen.\n\n" ..
G .. "8. Weihe (optional)" .. E .. "\nNur wenn du AoE brauchst und Mana übrig ist.\n\n" ..
R .. "Tipp:" .. E .. " Langsame Zweihandwaffe mit hohem Schaden. Klassisches Siegel-Twisten gibt es nicht mehr.",

B .. "Priority list from Wowhead (Unsealed Wrath):" .. E .. "\n\n" ..
G .. "1. Judge Seal of the Crusader" .. E .. "\nOn enemies that live longer, then switch to Seal of Command.\n\n" ..
G .. "2. Seal of Command" .. E .. "\nAlways keep it up.\n\n" ..
G .. "3. Judgement" .. E .. "\nOn cooldown – it no longer consumes your seal in Forever.\n\n" ..
G .. "4. Hammer of Wrath" .. E .. "\nBelow 20 % health.\n\n" ..
G .. "5. Holy Strike" .. E .. "\nOn cooldown, also refreshes your Judgements.\n\n" ..
G .. "6. 3 Unsealed Wrath stacks" .. E .. "\nSwitch to Seal of Righteousness for your next swing, then back to Command.\n\n" ..
G .. "7. Exorcism" .. E .. "\nAgainst undead & demons.\n\n" ..
G .. "8. Consecration (optional)" .. E .. "\nOnly if you need AoE and have mana.\n\n" ..
R .. "Tip:" .. E .. " Slow, high-damage two-hander. Classic seal twisting is gone.")

Tab(V, "aoe", "Rotation: AoE", "Rotation: AoE",
B .. "Gleiche Reihenfolge wie bei 1 Ziel, nur die Weihe rückt nach oben:" .. E .. "\n\n" ..
G .. "1. Siegel des Befehls" .. E .. "\nAktiv halten (Kreuzfahrer vorher nur auf langlebige Ziele).\n\n" ..
G .. "2. Richturteil" .. E .. "\nAuf Abklingzeit.\n\n" ..
G .. "3. Weihe" .. E .. "\nDirekt nach dem Richturteil.\n\n" ..
G .. "4. Hammer des Zorns" .. E .. "\nUnter 20 % Leben.\n\n" ..
G .. "5. Heiliger Stoß" .. E .. "\nAuf Abklingzeit.\n\n" ..
G .. "6. Entfesselter Zorn" .. E .. "\nBei 3 Stapeln ein Schlag mit Rechtschaffenheit.\n\n" ..
G .. "7. Exorzismus" .. E .. "\nGegen Untote & Dämonen.\n\n" ..
R .. "Heiliger Zorn:" .. E .. " Selten – nur gegen Untote & Dämonen, das Wirken setzt den Schwungtimer zurück.",

B .. "Same order as single target, Consecration moves up:" .. E .. "\n\n" ..
G .. "1. Seal of Command" .. E .. "\nKeep it up (Crusader before only on long-lived targets).\n\n" ..
G .. "2. Judgement" .. E .. "\nOn cooldown.\n\n" ..
G .. "3. Consecration" .. E .. "\nRight after Judgement.\n\n" ..
G .. "4. Hammer of Wrath" .. E .. "\nBelow 20 % health.\n\n" ..
G .. "5. Holy Strike" .. E .. "\nOn cooldown.\n\n" ..
G .. "6. Unsealed Wrath" .. E .. "\nAt 3 stacks one swing with Righteousness.\n\n" ..
G .. "7. Exorcism" .. E .. "\nAgainst undead & demons.\n\n" ..
R .. "Holy Wrath:" .. E .. " Rarely – only vs undead & demons, casting resets the swing timer.")

Tab(V, "cooldowns", "Cooldowns", "Cooldowns",
B .. "Kein Burst wie Zornige Vergeltung – darum:" .. E .. "\n\n" ..
G .. "Schmuck, Schadenstränke, Volksfähigkeiten" .. E .. "\nAm Anfang langer Kämpfe auf Abklingzeit.\n\n" ..
G .. "Hammer der Gerechtigkeit" .. E .. "\nBetäubung – Befehl-Richturteil macht auf betäubte Ziele etwa doppelten Schaden.\n\n" ..
G .. "Buße" .. E .. "\nHumanoide bis 6 Sek. außer Gefecht, ebenfalls doppelter Befehl-Schaden.\n\n" ..
G .. "Segen des Schutzes" .. E .. "\nWenn jemand dem Tank die Aggro klaut.\n\n" ..
G .. "Handauflegung · Gottesschild" .. E .. "\nEchte Notfälle (Handauflegung kostet alles Mana, Gottesschild löst Vorahnung aus).",

B .. "No burst like Avenging Wrath – so:" .. E .. "\n\n" ..
G .. "Trinkets, damage potions, racials" .. E .. "\nOn cooldown at the start of long fights.\n\n" ..
G .. "Hammer of Justice" .. E .. "\nStun – Command's Judgement does about double damage to stunned targets.\n\n" ..
G .. "Repentance" .. E .. "\nIncapacitates humanoids up to 6 sec, also double Command damage.\n\n" ..
G .. "Blessing of Protection" .. E .. "\nWhen someone pulls aggro from the tank.\n\n" ..
G .. "Lay on Hands · Divine Shield" .. E .. "\nReal emergencies (Lay on Hands costs all mana, Divine Shield causes Forbearance).")

Tab(V, "level", "Levelpfad", "Leveling path", nil, nil)

Tab(V, "werte", "Werte-Prio", "Stat priority",
B .. "Frühe Prio laut Method.gg (noch in Arbeit):" .. E .. "\n\n" ..
G .. "1. Nahkampf-Trefferchance bis 8 %" .. E .. ": dann verfehlen deine Angriffe Bosse nicht mehr\n\n" ..
G .. "2. Waffenkunde bis 6,5 %" .. E .. ": kein Ausweichen mehr (14 % auch kein Parieren)\n\n" ..
G .. "3. Zaubermacht" .. E .. ": dein Hauptschadenswert, die meisten Fähigkeiten skalieren damit\n\n" ..
G .. "4. Stärke / Angriffskraft" .. E .. ": 1 Stärke = 2 Angriffskraft\n\n" ..
G .. "5. Intelligenz" .. E .. ": Mana und Zauber-Krit (mit Champion des Lichts auch Zauberschaden)\n\n" ..
G .. "6. Kritische Trefferchance" .. E .. ": sehr stark, sobald Treffer & Waffenkunde sitzen\n\n" ..
R .. "Waffe:" .. E .. " Langsame Zweihandwaffe mit hohem Schaden für Siegel des Befehls.",

B .. "Early priority from Method.gg (work in progress):" .. E .. "\n\n" ..
G .. "1. Melee hit up to 8 %" .. E .. ": then your attacks can't miss bosses\n\n" ..
G .. "2. Expertise up to 6.5 %" .. E .. ": no more dodges (14 % also no parries)\n\n" ..
G .. "3. Spell power" .. E .. ": your main damage stat, most abilities scale with it\n\n" ..
G .. "4. Strength / attack power" .. E .. ": 1 strength = 2 attack power\n\n" ..
G .. "5. Intellect" .. E .. ": mana and spell crit (with Champion of the Light also spell damage)\n\n" ..
G .. "6. Crit chance" .. E .. ": very strong once hit & expertise are capped\n\n" ..
R .. "Weapon:" .. E .. " Slow, high-damage two-hander for Seal of Command.")

Tab(V, "verzaubern", "Buffs & Tränke", "Buffs & potions",
B .. "Verbrauchsgüter auf Stufe 60 (Timesaver):" .. E .. "\n\n" ..
"• Fläschchen der höchsten Macht (Flask of Supreme Power)\n" ..
"• Elixier der heiligen Macht (Elixir of Holy Power)\n" ..
"• Schadenstränke am Kampfanfang\n\n" ..
G .. "Mana" .. E .. "\nJeder Siegelwechsel kostet Mana: Segnung, Gesegnetes Richturteil, Richturteil der Weisheit und Segen der Weisheit helfen.\n\n" ..
G .. "Waffenkunde" .. E .. "\nMethod nennt das Fläschchen der natürlichen Präzision als Weg zum Waffenkunde-Soft-Cap.\n\n" ..
R .. "Hinweis:" .. E .. " Eine Forever-eigene Verzauberungsliste nennen die Quellen noch nicht – nimm Treffer, Zaubermacht und Stärke.",

B .. "Consumables at level 60 (Timesaver):" .. E .. "\n\n" ..
"• Flask of Supreme Power\n" ..
"• Elixir of Holy Power\n" ..
"• Damage potions at the start of the fight\n\n" ..
G .. "Mana" .. E .. "\nEvery seal swap costs mana: Benediction, Sanctified Judgement, Judgement of Wisdom and Blessing of Wisdom help.\n\n" ..
G .. "Expertise" .. E .. "\nMethod names Flask of Natural Precision as a way to the expertise soft cap.\n\n" ..
R .. "Note:" .. E .. " The sources don't list Forever-specific enchants yet – take hit, spell power and strength.")

V.BIS = {
  { slot = 1, id = 250599, name = "Stalwart Helm", nameEn = "Stalwart Helm", kind = "craft",
    srcDe = "Schmiedekunst (BoE)", srcEn = "Blacksmithing (BoE)" },
  { slot = 2, id = 22403, name = "Nacreous Shell Necklace", nameEn = "Nacreous Shell Necklace", kind = "quest",
    srcDe = "Quest „Work Well Done“", srcEn = "Quest \"Work Well Done\"" },
  { slot = 3, id = 226969, name = "Soulforge Spaulders", nameEn = "Soulforge Spaulders", kind = "quest",
    srcDe = "T0.5-Questreihe, Teil 3", srcEn = "T0.5 quest line, part 3" },
  { slot = 15, id = 272411, name = "Arcanoweave Cloak", nameEn = "Arcanoweave Cloak", kind = "vendor",
    srcDe = "Pix Xizzix · 75 Tarnished Undermine Real", srcEn = "Pix Xizzix · 75 Tarnished Undermine Real" },
  { slot = 5, id = 226973, name = "Soulforge Breastplate", nameEn = "Soulforge Breastplate", kind = "quest",
    srcDe = "T0.5-Questreihe, Teil 4", srcEn = "T0.5 quest line, part 4" },
  { slot = 9, id = 226970, name = "Soulforge Bracers", nameEn = "Soulforge Bracers", kind = "quest",
    srcDe = "T0.5-Questreihe, Teil 1", srcEn = "T0.5 quest line, part 1" },
  { slot = 10, id = 226975, name = "Soulforge Gauntlets", nameEn = "Soulforge Gauntlets", kind = "quest",
    srcDe = "T0.5-Questreihe, Teil 2", srcEn = "T0.5 quest line, part 2" },
  { slot = 6, id = 226971, name = "Soulforge Belt", nameEn = "Soulforge Belt", kind = "quest",
    srcDe = "T0.5-Questreihe, Teil 2", srcEn = "T0.5 quest line, part 2" },
  { slot = 7, id = 13498, name = "Handcrafted Mastersmith Leggings", nameEn = "Handcrafted Mastersmith Leggings", kind = "drop",
    srcDe = "Goraluk Hammerbruch, Obere Schwarzfelsspitze", srcEn = "Goraluk Anvilcrack, Upper Blackrock Spire" },
  { slot = 8, id = 226974, name = "Soulforge Warboots", nameEn = "Soulforge Warboots", kind = "quest",
    srcDe = "T0.5-Questreihe, Teil 3", srcEn = "T0.5 quest line, part 3" },
  { slot = 11, id = 19325, name = "Don Julio's Band", nameEn = "Don Julio's Band", kind = "rep",
    srcDe = "Ehrfürchtig Sturmlanzengarde / Frostwolfklan", srcEn = "Exalted Stormpike Guard / Frostwolf Clan" },
  { slot = 12, id = 272406, name = "Channeler's Ring", nameEn = "Channeler's Ring", kind = "vendor",
    srcDe = "Pix Xizzix · 75 Tarnished Undermine Real", srcEn = "Pix Xizzix · 75 Tarnished Undermine Real" },
  { slot = 13, id = 272437, name = "Adaptive Combat Assistant", nameEn = "Adaptive Combat Assistant", kind = "vendor",
    srcDe = "Pix Xizzix · 125 Tarnished Undermine Real", srcEn = "Pix Xizzix · 125 Tarnished Undermine Real" },
  { slot = 14, id = 13965, name = "Blackhand's Breadth", nameEn = "Blackhand's Breadth", kind = "quest",
    srcDe = "Quest „For The Horde!“ / „General Drakkisath's Demise“", srcEn = "Quest \"For The Horde!\" / \"General Drakkisath's Demise\"" },
  { slot = 16, id = 647, name = "Destiny", nameEn = "Destiny", kind = "drop",
    srcDe = "Weltdrop (BoE)", srcEn = "World drop (BoE)" },
  { slot = 18, id = 23203, name = "Libram of Fervor", nameEn = "Libram of Fervor", kind = "drop",
    srcDe = "Weltdrop (BoE)", srcEn = "World drop (BoE)" },
}
Tab(V, "bis", "Pre-Raid BiS", "Pre-raid BiS", nil, nil)
FillLevels(V)
FillSlots(V.BIS)

------------------------------------------------------------
-- Umschalten: die Ansichten lesen immer ns.TABS, ns.BUILD usw.
------------------------------------------------------------
function ns.SelectSpec(key)
  local s = ns.SPECS[key] or ns.SPECS.tank
  if not ns.SPECS[key] then key = "tank" end
  ns.SPEC = key
  ns.TABS, ns.BUILD, ns.BUILD_NAME = s.TABS, s.BUILD, s.BUILD_NAME
  ns.LEVELPATH, ns.LEVELTIP, ns.LEVELPOINTS, ns.BIS = s.LEVELPATH, s.LEVELTIP, s.LEVELPOINTS, s.BIS
  return key
end
ns.SelectSpec("tank")
