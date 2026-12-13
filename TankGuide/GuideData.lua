------------------------------------------------------------
-- Tank-Guide / Paladin Tank Guide – Inhalte
-- Quelle: Schutz-Paladin Tank Guide (Wowhead, Patch 1.60.1)
-- Farben: |cffffd100 gold (Faehigkeit/Ueberschrift), |cff80c0ff blau (Hinweis), |cffff6060 rot (Achtung)
------------------------------------------------------------
local ADDON, ns = ...

local G = "|cffffd100"   -- gold
local B = "|cff80c0ff"   -- blau
local R = "|cffff6060"   -- rot
local E = "|r"

ns.TABS = {}

local function Tab(key, de, en, textDe, textEn)
  ns.TABS[#ns.TABS + 1] = { key = key, de = de, en = en, textDe = textDe, textEn = textEn }
end

------------------------------------------------------------
------------------------------------------------------------
-- Skillung 0/35/16 (Wowhead-Talentrechner, Patch 1.60.1)
-- tree: 1 Heilig, 2 Schutz, 3 Vergeltung · spell: Zauber-ID zum Abgleich mit dem Talentbaum im Spiel
-- (der Name aus der Zauber-ID ist im Spiel immer richtig uebersetzt; de/en sind die Rueckfallnamen)
------------------------------------------------------------
ns.BUILD_NAME = { "Standard-Build 0/35/16 (Schutz 35 · Vergeltung 16)", "Standard build 0/35/16 (Protection 35 · Retribution 16)" }
ns.BUILD = {
  { tree = 2, rank = 5, lvl = "10–14", spell = 20127,   de = "Verschanzen", en = "Redoubt",
    noteDe = "Nach Nahkampftreffern Chance auf deutlich mehr Blockchance.", noteEn = "Chance for much more block after melee hits." },
  { tree = 2, rank = 3, lvl = "15–17", spell = 20189,   de = "Präzision", en = "Precision",
    noteDe = "+3 % Nahkampf-Trefferchance.", noteEn = "+3 % melee hit." },
  { tree = 2, rank = 2, lvl = "18–19", spell = 1224697, de = "Heilige Pflicht", en = "Sacred Duty",
    noteDe = "−60 Sek. auf Bollwerk, Gottesschild & Göttlicher Schutz.", noteEn = "−60 sec on Bulwark, Divine Shield & Divine Protection." },
  { tree = 2, rank = 1, lvl = "20", spell = 1311015, de = "Bollwerk des Templers", en = "Templar's Bulwark",
    noteDe = "Schild = 100 % deines max. Lebens für 8 Sek.", noteEn = "Shield = 100 % of your max health for 8 sec." },
  { tree = 2, rank = 2, lvl = "21–22", spell = 20150,   de = "Schild-Spezialisierung", en = "Shield Specialization",
    noteDe = "Mehr Blockwert & löst über Schildgeschworen Effekte aus.", noteEn = "More block value, procs via Shieldsworn." },
  { tree = 2, rank = 3, lvl = "23–24 · 60", spell = 20143, de = "Zähigkeit", en = "Toughness",
    noteDe = "Mehr Rüstung von Gegenständen. Vor dem Verteidigungs-Cap etwa so gut wie Vorahnung.", noteEn = "More armor from items. Before the defense cap about as good as Anticipation." },
  { tree = 2, rank = 1, lvl = "25", spell = 1310994, de = "Schnelles Richturteil", en = "Swift Judgement",
    noteDe = "1 Min. Abklingzeit: mehr Opener-Bedrohung & Backup-Spott.", noteEn = "1 min cooldown: more opener threat & backup taunt." },
  { tree = 2, rank = 3, lvl = "26–28", spell = 20468,   de = "Verbesserter Zorn der Gerechtigkeit", en = "Improved Righteous Fury",
    noteDe = "Weniger erlittener Schaden mit Zorn der Gerechtigkeit.", noteEn = "Less damage taken with Righteous Fury." },
  { tree = 2, rank = 5, lvl = "29 · 39 · 57–59", spell = 20096, de = "Vorahnung", en = "Anticipation",
    noteDe = "Mehr Verteidigung: der gleichmäßigste Schadenseingang.", noteEn = "More defense: the smoothest damage intake." },
  { tree = 2, rank = 1, lvl = "30", spell = 20925,   de = "Heiliger Schild", en = "Holy Shield",
    noteDe = "+30 % Blockchance, jeder Block macht Heiligschaden & Bedrohung.", noteEn = "+30 % block, every block deals holy damage & threat." },
  { tree = 2, rank = 5, lvl = "31–35", spell = 20177,   de = "Abrechnung", en = "Reckoning",
    noteDe = "Extra-Angriffe nach Blocks & erlittenen Krits.", noteEn = "Extra attacks after blocks & crits taken." },
  { tree = 2, rank = 3, lvl = "36–38", spell = 1311034, de = "Eiserner Glaube", en = "Iron Creed",
    noteDe = "+30 % Bedrohung durch Heiliger Stoß & −6 % Schaden.", noteEn = "+30 % threat from Holy Strike & −6 % damage taken." },
  { tree = 2, rank = 1, lvl = "40", spell = 1328544, de = "Schildgeschworen", en = "Shieldsworn",
    noteDe = "Heiliger Stoß −4 Sek. Abklingzeit & löst Heiliger Schild aus.", noteEn = "Holy Strike −4 sec cooldown & triggers Holy Shield." },
  { tree = 3, rank = 5, lvl = "41–45", spell = 20060,   de = "Abwehr", en = "Deflection",
    noteDe = "+5 % Parierchance.", noteEn = "+5 % parry." },
  { tree = 3, rank = 2, lvl = "46–47", spell = 25956,   de = "Verbessertes Richturteil", en = "Improved Judgement",
    noteDe = "Kürzere Abklingzeit von Richturteil.", noteEn = "Shorter Judgement cooldown." },
  { tree = 3, rank = 3, lvl = "48–50", spell = 20117,   de = "Überzeugung", en = "Conviction",
    noteDe = "+3 % kritische Trefferchance.", noteEn = "+3 % crit." },
  { tree = 3, rank = 3, lvl = "51–53", spell = 1311074, de = "Gesegnetes Richturteil", en = "Sanctified Judgement",
    noteDe = "Richturteil gibt einen Großteil der Siegel-Manakosten zurück.", noteEn = "Judgement refunds most of the seal's mana cost." },
  { tree = 3, rank = 2, lvl = "54–55 (oder schon 21)", spell = 26022, de = "Streben nach Gerechtigkeit", en = "Pursuit of Justice",
    noteDe = "Mehr Lauftempo, stapelt mit jeder Stiefel-Verzauberung.", noteEn = "More run speed, stacks with any boot enchant." },
  { tree = 3, rank = 1, lvl = "56", spell = 1311087, de = "Heiliger Richter", en = "Sacred Arbiter",
    noteDe = "+20 % Schaden mit Heiliger Stoß, erneuert deine Richturteile auf dem Ziel.", noteEn = "+20 % Holy Strike damage, refreshes your Judgements on the target." },
}
Tab("talente", "Talente", "Talents", nil, nil)

------------------------------------------------------------
Tab("rotation", "Rotation: 1 Ziel", "Rotation: single",
B .. "Prioritätsliste: immer von oben prüfen!" .. E .. "\n\n" ..
G .. "1. Siegel des Furors" .. E .. "\nBeim Tanken immer aktiv halten.\n\n" ..
G .. "2. Richturteil" .. E .. "\nKein globaler CD, kollidiert mit nichts.\n\n" ..
G .. "3. Weihe" .. E .. "\nWenn das Mana reicht, sonst weiter nach unten.\n\n" ..
G .. "4. Heiliger Schild" .. E .. "\nVor Heiliger Stoß zünden.\n\n" ..
G .. "5. Heiliger Stoß" .. E .. "\nWaffenschaden + Heiligschaden, skaliert mit Zaubermacht.\n\n" ..
G .. "6. Exorzismus" .. E .. "\nNur gegen Untote & Dämonen.\n\n" ..
G .. "7. Hammer des Zorns" .. E .. "\nNur wenn du höchstens 1 Ziel tankst.\n\n" ..
R .. "Tipp:" .. E .. " Kommt Heiliger Schild gleich wieder? Zwei Heilige Stöße in sein Fenster packen.",

B .. "Priority list: always check from the top!" .. E .. "\n\n" ..
G .. "1. Seal of Fury" .. E .. "\nAlways keep it up while tanking.\n\n" ..
G .. "2. Judgement" .. E .. "\nNo global cooldown, clashes with nothing.\n\n" ..
G .. "3. Consecration" .. E .. "\nIf mana allows, otherwise move on.\n\n" ..
G .. "4. Holy Shield" .. E .. "\nUse before Holy Strike.\n\n" ..
G .. "5. Holy Strike" .. E .. "\nWeapon damage + holy damage, scales with spell power.\n\n" ..
G .. "6. Exorcism" .. E .. "\nUndead & demons only.\n\n" ..
G .. "7. Hammer of Wrath" .. E .. "\nOnly when tanking 1 target at most.\n\n" ..
R .. "Tip:" .. E .. " Holy Shield coming back soon? Fit two Holy Strikes into its window.")

------------------------------------------------------------
Tab("aoe", "AoE-Tanken", "AoE tanking",
B .. "Prioritätsliste für mehrere Gegner:" .. E .. "\n\n" ..
G .. "1. Siegel des Furors" .. E .. "\nBeim Tanken immer aktiv halten.\n\n" ..
G .. "2. Richturteil" .. E .. "\nKein globaler CD.\n\n" ..
G .. "3. Weihe" .. E .. "\nWenn das Mana reicht.\n\n" ..
G .. "4. Heiliger Zorn" .. E .. "\nUntote & Dämonen, die du nicht tankst: betäubt 2 Sek.\n\n" ..
G .. "5. Heiliger Schild" .. E .. "\nBlocks machen Schaden & extra Bedrohung.\n\n" ..
G .. "6. Heiliger Stoß" .. E .. "\nAuf Abklingzeit.\n\n" ..
G .. "7. Exorzismus" .. E .. "\nGegen Untote & Dämonen.\n\n" ..
R .. "Vor dem Pull:" .. E .. " Zorn der Gerechtigkeit & Aura der Vergeltung. Erstes Richturteil mit Siegel des Kreuzfahrers oder der Weisheit.",

B .. "Priority list for several enemies:" .. E .. "\n\n" ..
G .. "1. Seal of Fury" .. E .. "\nAlways keep it up while tanking.\n\n" ..
G .. "2. Judgement" .. E .. "\nNo global cooldown.\n\n" ..
G .. "3. Consecration" .. E .. "\nIf mana allows.\n\n" ..
G .. "4. Holy Wrath" .. E .. "\nUndead & demons you are not tanking: stuns 2 sec.\n\n" ..
G .. "5. Holy Shield" .. E .. "\nBlocks deal damage & extra threat.\n\n" ..
G .. "6. Holy Strike" .. E .. "\nOn cooldown.\n\n" ..
G .. "7. Exorcism" .. E .. "\nAgainst undead & demons.\n\n" ..
R .. "Before the pull:" .. E .. " Righteous Fury & Retribution Aura. First Judgement with Seal of the Crusader or Seal of Wisdom.")

------------------------------------------------------------
Tab("cooldowns", "Cooldowns", "Cooldowns",
B .. "Deine Notknöpfe & Spott-Tricks:" .. E .. "\n\n" ..
G .. "Bollwerk des Templers" .. E .. "\n100 % max. Leben als Schild für 8 Sek. · 5 Min. (4 Min. mit Heilige Pflicht)\n\n" ..
G .. "Handauflegung" .. E .. "\nHeilt um dein max. Leben, kostet alles Mana · 20 Min. Abklingzeit\n\n" ..
G .. "Gottesschild" .. E .. "\n12 Sek. immun. Spott per Siegel des Furors hält Gegner 3 Sek. bei dir.\n\n" ..
G .. "Segen des Schutzes" .. E .. "\n10 Sek. immun gegen Körperliches, stark für Caster im Dungeon.\n\n" ..
G .. "Schnelles Richturteil" .. E .. "\n1 Min. Abklingzeit: mehr Opener-Bedrohung & Backup-Spott.\n\n" ..
R .. "Achtung:" .. E .. " Bollwerk, Gottesschild & Segen des Schutzes lösen alle „Vorahnung“ aus: nie direkt hintereinander nutzen!",

B .. "Your panic buttons & taunt tricks:" .. E .. "\n\n" ..
G .. "Templar's Bulwark" .. E .. "\nShield of 100 % max health for 8 sec · 5 min (4 min with Sacred Duty)\n\n" ..
G .. "Lay on Hands" .. E .. "\nHeals for your max health, costs all mana · 20 min cooldown\n\n" ..
G .. "Divine Shield" .. E .. "\n12 sec immune. Taunting with Seal of Fury keeps enemies on you for 3 sec.\n\n" ..
G .. "Blessing of Protection" .. E .. "\n10 sec immune to physical damage, strong for casters in dungeons.\n\n" ..
G .. "Swift Judgement" .. E .. "\n1 min cooldown: more opener threat & backup taunt.\n\n" ..
R .. "Careful:" .. E .. " Bulwark, Divine Shield & Blessing of Protection all cause Forbearance: never use them back to back!")

------------------------------------------------------------
-- Levelpfad: Zeilen mit Stufenbereich, damit die eigene Stufe markiert werden kann
ns.LEVELPATH = {
  { 10, 14, "Verschanzen 5/5", "Redoubt 5/5",
    "Chance auf mehr Blockchance nach Nahkampftreffern", "Chance for more block after melee hits" },
  { 15, 19, "Präzision 3/3 · Heilige Pflicht 2/2", "Precision 3/3 · Sacred Duty 2/2",
    "Treffer & kürzere Defensiv-Abklingzeiten", "Hit & shorter defensive cooldowns" },
  { 20, 24, "Bollwerk des Templers · Schild-Spez. 2/2", "Templar's Bulwark · Shield Spec. 2/2",
    "23–24: Zähigkeit 2/5", "23–24: Toughness 2/5" },
  { 25, 29, "Schnelles Richturteil · Verb. Zorn d. G. 3/3", "Swift Judgement · Impr. Righteous Fury 3/3",
    "29: Vorahnung 1/5", "29: Anticipation 1/5" },
  { 30, 35, "Heiliger Schild · Abrechnung 5/5", "Holy Shield · Reckoning 5/5",
    "Blocks machen Schaden & geben Extra-Angriffe", "Blocks deal damage & grant extra attacks" },
  { 36, 40, "Eiserner Glaube 3/3 · Schildgeschworen", "Iron Creed 3/3 · Shieldsworn",
    "39: Vorahnung 2/5", "39: Anticipation 2/5" },
  { 41, 50, "Abwehr 5/5 · Verb. Richturteil 2/2", "Deflection 5/5 · Impr. Judgement 2/2",
    "48–50: Überzeugung 3/3 (Vergeltung)", "48–50: Conviction 3/3 (Retribution)" },
  { 51, 60, "Gesegnetes Richturteil 3/3 · Streben 2/2", "Sanctified Judgement 3/3 · Pursuit 2/2",
    "56: Heiliger Richter · 57–59: Vorahnung 5/5 · 60: Zähigkeit 3/5", "56: Sacred Arbiter · 57–59: Anticipation 5/5 · 60: Toughness 3/5" },
}
ns.LEVELTIP = {
  R .. "Leveling-Tipp:" .. E .. " Streben nach Gerechtigkeit 2/2 schon auf Stufe 21 holen.",
  R .. "Leveling tip:" .. E .. " Get Pursuit of Justice 2/2 as early as level 21.",
}
-- Reihenfolge der Talentpunkte Stufe 10–60 (aus dem Levelpfad oben), Schluessel = englischer Name in ns.BUILD
ns.LEVELPOINTS = {
  { 10, 14, "Redoubt" }, { 15, 17, "Precision" }, { 18, 19, "Sacred Duty" }, { 20, 20, "Templar's Bulwark" },
  { 21, 22, "Shield Specialization" }, { 23, 24, "Toughness" }, { 25, 25, "Swift Judgement" },
  { 26, 28, "Improved Righteous Fury" }, { 29, 29, "Anticipation" }, { 30, 30, "Holy Shield" },
  { 31, 35, "Reckoning" }, { 36, 38, "Iron Creed" }, { 39, 39, "Anticipation" }, { 40, 40, "Shieldsworn" },
  { 41, 45, "Deflection" }, { 46, 47, "Improved Judgement" }, { 48, 50, "Conviction" },
  { 51, 53, "Sanctified Judgement" }, { 54, 55, "Pursuit of Justice" }, { 56, 56, "Sacred Arbiter" },
  { 57, 59, "Anticipation" }, { 60, 60, "Toughness" },
}
Tab("level", "Levelpfad", "Leveling path", nil, nil)

------------------------------------------------------------
Tab("tipps", "Level-Tipps", "Leveling tips",
G .. "1. Streben nach Gerechtigkeit früh" .. E .. "\n2/2 schon auf Stufe 21: mehr Lauftempo beim Questen.\n\n" ..
G .. "2. Pflicht beim Lehrer" .. E .. "\nRichturteil, Heiliger Stoß, Siegel des Furors, Aura der Vergeltung & Weihe.\n\n" ..
G .. "3. Vor jedem Pull" .. E .. "\nZorn der Gerechtigkeit an, Weihe vorlegen, Heiliger Schild drücken.\n\n" ..
G .. "4. Mana sparen" .. E .. "\nWeihe nicht spammen. Richturteil & Heiliger Stoß zusammen nutzen (5-Sek.-Regel).\n\n" ..
G .. "5. Kein Unterbrecher" .. E .. "\nSchutz hat keinen Kick: bei Zauberern vorsichtig pullen.\n\n" ..
G .. "6. Berufe: Schmiedekunst + Bergbau" .. E .. "\nFrühe Platte mit Zaubermacht & Wetzsteine. Das 60-%-Reittier gibt's gratis.",

G .. "1. Pursuit of Justice early" .. E .. "\n2/2 at level 21: more run speed while questing.\n\n" ..
G .. "2. Must-haves from the trainer" .. E .. "\nJudgement, Holy Strike, Seal of Fury, Retribution Aura & Consecration.\n\n" ..
G .. "3. Before every pull" .. E .. "\nRighteous Fury on, drop Consecration, press Holy Shield.\n\n" ..
G .. "4. Save mana" .. E .. "\nDon't spam Consecration. Use Judgement & Holy Strike together (5 sec rule).\n\n" ..
G .. "5. No interrupt" .. E .. "\nProtection has no kick: pull casters carefully.\n\n" ..
G .. "6. Professions: Blacksmithing + Mining" .. E .. "\nEarly plate with spell power & sharpening stones. The 60 % mount is free.")

------------------------------------------------------------
Tab("werte", "Werte-Prio", "Stat priority",
B .. "Ausgewogene Prio laut Wowhead, von oben nach unten:" .. E .. "\n\n" ..
G .. "1. Ausdauer" .. E .. ": 1 Ausdauer = 10 Leben (vor Multiplikatoren)\n\n" ..
G .. "2. Zaubermacht" .. E .. ": dein wichtigster Bedrohungswert\n\n" ..
G .. "3. Nahkampf-Trefferchance" .. E .. ": Cap 8 % gegen Bosse (Stufe 63)\n\n" ..
G .. "4. Verteidigung bis 440" .. E .. ": ab 440 können dich Bosse nicht mehr kritisch treffen\n\n" ..
G .. "5. Rüstung" .. E .. ": weniger körperlicher Schaden\n\n" ..
G .. "6. Weniger Ausweichen/Parieren" .. E .. ": Soft-Cap 6,5 %, darüber zählt es nur halb\n\n" ..
G .. "7. Beweglichkeit" .. E .. ": Ausweichen, Rüstung & kritische Treffer\n\n" ..
R .. "Hinweis:" .. E .. " Gut itemisierte Teile schlagen eine starre Reihenfolge.",

B .. "Balanced priority from Wowhead, top to bottom:" .. E .. "\n\n" ..
G .. "1. Stamina" .. E .. ": 1 stamina = 10 health (before multipliers)\n\n" ..
G .. "2. Spell power" .. E .. ": your most important threat stat\n\n" ..
G .. "3. Melee hit" .. E .. ": cap 8 % against bosses (level 63)\n\n" ..
G .. "4. Defense up to 440" .. E .. ": from 440 bosses can no longer crit you\n\n" ..
G .. "5. Armor" .. E .. ": less physical damage\n\n" ..
G .. "6. Less dodge/parry" .. E .. ": soft cap 6.5 %, above that it counts half\n\n" ..
G .. "7. Agility" .. E .. ": dodge, armor & crit\n\n" ..
R .. "Note:" .. E .. " Well itemized pieces beat a rigid order.")

------------------------------------------------------------
Tab("verzaubern", "Verzaubern & Buffs", "Enchants & buffs",
B .. "Defensive Empfehlungen aus dem Wowhead-Guide:" .. E .. "\n\n" ..
G .. "Rücken" .. E .. ": Überragende Verteidigung\n" ..
G .. "Handgelenk" .. E .. ": Überragende Ausdauer\n" ..
G .. "Hände" .. E .. ": Große Beweglichkeit\n" ..
G .. "Füße" .. E .. ": Große Ausdauer\n" ..
G .. "Schild" .. E .. ": Große Ausdauer\n" ..
G .. "Waffe" .. E .. ": Beweglichkeit\n" ..
G .. "Brust & Beine" .. E .. ": Unverwüstliches Rüstungsset\n" ..
G .. "Offensiv" .. E .. ": Zaubermacht-Varianten\n\n" ..
G .. "Buffs & Tränke" .. E .. "\n" ..
"• Fläschchen der Titanen: +1200 Leben\n" ..
"• Großes Arkanelixier: +35 Zauberschaden\n" ..
"• Spinnenwurst: +15 Ausdauer\n" ..
"• Großer Steinschildtrank: +2000 Rüstung\n" ..
"• Drachenodemchili: Feuer-Procs",

B .. "Defensive recommendations from the Wowhead guide:" .. E .. "\n\n" ..
G .. "Back" .. E .. ": Superior Defense\n" ..
G .. "Wrist" .. E .. ": Superior Stamina\n" ..
G .. "Hands" .. E .. ": Greater Agility\n" ..
G .. "Feet" .. E .. ": Greater Stamina\n" ..
G .. "Shield" .. E .. ": Greater Stamina\n" ..
G .. "Weapon" .. E .. ": Agility\n" ..
G .. "Chest & legs" .. E .. ": Rugged Armor Kit\n" ..
G .. "Offensive" .. E .. ": spell power variants\n\n" ..
G .. "Buffs & potions" .. E .. "\n" ..
"• Flask of the Titans: +1200 health\n" ..
"• Greater Arcane Elixir: +35 spell damage\n" ..
"• Spider Sausage: +15 stamina\n" ..
"• Greater Stoneshield Potion: +2000 armor\n" ..
"• Dragonbreath Chili: fire procs")

------------------------------------------------------------
-- Pre-Raid BiS laut Wowhead (Patch 1.60.1)
-- slot = Ausruestungsplatz, id = Gegenstands-ID (Werte, Name & Symbol kommen im Spiel direkt vom Client)
-- stats = Rueckfall, falls der Client den Gegenstand noch nicht geladen hat
ns.BIS = {
  { slot = 1, de = "Kopf", en = "Head", id = 250599, name = "Bruchfester Helm", nameEn = "Stalwart Helm",
    kind = "craft", srcDe = "Schmiedekunst (ab Stufe 56)", srcEn = "Blacksmithing (level 56)",
    statsDe = "565 Rüstung · +12 Stärke · +2 % Treffer · +38 Zaubermacht", statsEn = "565 armor · +12 strength · +2 % hit · +38 spell power" },
  { slot = 2, de = "Hals", en = "Neck", id = 275736, name = "Horn von Ve'han", nameEn = "Horn of Ve'han",
    kind = "quest", srcDe = "Quest „Work Well Done“ bei Ketharas (Questreihe ab „The Dying God“ bei Velician)",
    srcEn = "Quest \"Work Well Done\" from Ketharas (chain starts with \"The Dying God\" from Velician)",
    statsDe = "+10 Ausdauer · +5 Verteidigung · +1,3 % Treffer", statsEn = "+10 stamina · +5 defense · +1.3 % hit" },
  { slot = 3, de = "Schulter", en = "Shoulder", id = 14552, name = "Stockade Pauldrons", nameEn = "Stockade Pauldrons",
    kind = "drop", srcDe = "Weltdrop (BoE, ab Stufe 50), z. B. Skeletal Acolyte · auch im Auktionshaus",
    srcEn = "World drop (BoE, level 50), e.g. Skeletal Acolyte · also on the auction house",
    statsDe = "472 Rüstung · +20 Ausdauer · +10 Verteidigung · +12 Zaubermacht", statsEn = "472 armor · +20 stamina · +10 defense · +12 spell power" },
  { slot = 15, de = "Rücken", en = "Back", id = 272411, name = "Arkanostoffumhang", nameEn = "Arcanoweave Cloak",
    kind = "vendor", srcDe = "Pix Xizzix, Schlingendorntal · 75 Tarnished Undermine Real", srcEn = "Pix Xizzix, Stranglethorn Vale · 75 Tarnished Undermine Real",
    statsDe = "46 Rüstung · +8 Intelligenz · +1 % Treffer · +16 Zaubermacht", statsEn = "46 armor · +8 intellect · +1 % hit · +16 spell power" },
  { slot = 5, de = "Brust", en = "Chest", id = 226992, name = "Brustschützer der Seelenschmiede", nameEn = "Soulforge Chestguards",
    kind = "quest", srcDe = "T0.5-Questreihe (Schutz-Version) · Händler in Eisenschmiede & Orgrimmar", srcEn = "T0.5 quest line (Protection version) · vendors in Ironforge & Orgrimmar",
    statsDe = "684 Rüstung · +29 Ausdauer · +18 Intelligenz · +5 Verteidigung · −1,2 % ausgewichen/pariert · +14 Zaubermacht",
    statsEn = "684 armor · +29 stamina · +18 intellect · +5 defense · −1.2 % dodged/parried · +14 spell power" },
  { slot = 9, de = "Handgelenk", en = "Wrist", id = 226985, name = "Handgelenksschützer der Seelenschmiede", nameEn = "Soulforge Wristguards",
    kind = "quest", srcDe = "T0.5-Questreihe (Schutz-Version) · Händler in Eisenschmiede & Orgrimmar", srcEn = "T0.5 quest line (Protection version) · vendors in Ironforge & Orgrimmar",
    statsDe = "296 Rüstung · +16 Ausdauer · +8 Intelligenz · +3 Verteidigung · +6 Zaubermacht", statsEn = "296 armor · +16 stamina · +8 intellect · +3 defense · +6 spell power" },
  { slot = 10, de = "Hände", en = "Hands", id = 226990, name = "Handschützer der Seelenschmiede", nameEn = "Soulforge Handguards",
    kind = "quest", srcDe = "T0.5-Questreihe (Schutz-Version) · Händler in Eisenschmiede & Orgrimmar", srcEn = "T0.5 quest line (Protection version) · vendors in Ironforge & Orgrimmar",
    statsDe = "393 Rüstung · +15 Ausdauer · +11 Intelligenz · +5 Verteidigung · +0,8 % Parieren · +12 Zaubermacht", statsEn = "393 armor · +15 stamina · +11 intellect · +5 defense · +0.8 % parry · +12 spell power" },
  { slot = 6, de = "Taille", en = "Waist", id = 250573, name = "Taillenschutz der Wacht", nameEn = "Warder's Waistguard",
    kind = "craft", srcDe = "Schmiedekunst · Bauplan für 90 Merchant's Favor (wohlwollend)", srcEn = "Blacksmithing · plans for 90 Merchant's Favor (honored)",
    statsDe = "324 Rüstung · +14 Ausdauer · +10 Verteidigung · +15 Zaubermacht", statsEn = "324 armor · +14 stamina · +10 defense · +15 spell power" },
  { slot = 7, de = "Beine", en = "Legs", id = 22753, name = "Lamellenbeinschützer der Schildwache", nameEn = "Sentinel's Lamellar Legguards",
    kind = "rep", srcDe = "Händler der Silberschwingen im Eschental · ehrfürchtig (Kriegshymnenschlucht, Allianz)", srcEn = "Silverwing Sentinels vendor in Ashenvale · exalted (Warsong Gulch, Alliance)",
    statsDe = "646 Rüstung · +21 Stärke · +21 Ausdauer · +1 % Treffer · +1 % Krit · +25 Zaubermacht", statsEn = "646 armor · +21 strength · +21 stamina · +1 % hit · +1 % crit · +25 spell power" },
  { slot = 8, de = "Füße", en = "Feet", id = 226974, name = "Kriegsstiefel der Seelenschmiede", nameEn = "Soulforge Warboots",
    kind = "quest", srcDe = "T0.5-Questreihe · Händler in Eisenschmiede & Orgrimmar", srcEn = "T0.5 quest line · vendors in Ironforge & Orgrimmar",
    statsDe = "470 Rüstung · +12 Stärke · +13 Ausdauer · +12 Intelligenz · 4 Mana/5 Sek. · +13 Zaubermacht", statsEn = "470 armor · +12 strength · +13 stamina · +12 intellect · 4 mp5 · +13 spell power" },
  { slot = 11, de = "Ring", en = "Ring", id = 19325, name = "Don Julios Band", nameEn = "Don Julio's Band",
    kind = "rep", srcDe = "Händler im Alteractal · ehrfürchtig Sturmlanzengarde (Horde: Frostwolfklan)", srcEn = "Vendor in Alterac Valley · exalted Stormpike Guard (Horde: Frostwolf Clan)",
    statsDe = "+10 Ausdauer · +1 % Treffer · +1 % Krit · +14 Angriffskraft", statsEn = "+10 stamina · +1 % hit · +1 % crit · +14 attack power" },
  { slot = 12, de = "Ring", en = "Ring", id = 272409, name = "Ring des Bewusstseins", nameEn = "Ring of Awareness",
    kind = "vendor", srcDe = "Pix Xizzix, Schlingendorntal · 75 Tarnished Undermine Real", srcEn = "Pix Xizzix, Stranglethorn Vale · 75 Tarnished Undermine Real",
    statsDe = "+8 Stärke · +10 Ausdauer · +9 Verteidigung", statsEn = "+8 strength · +10 stamina · +9 defense" },
  { slot = 13, de = "Schmuck", en = "Trinket", id = 14557, name = "The Lion Horn of Stormwind", nameEn = "The Lion Horn of Stormwind",
    kind = "drop", srcDe = "Weltdrop (BoE, ab Stufe 58), z. B. Blackhand Dreadweaver · defensiv", srcEn = "World drop (BoE, level 58), e.g. Blackhand Dreadweaver · defensive",
    statsDe = "+8 Verteidigung · Chance bei Treffern: +725 Rüstung für die Gruppe (30 Sek.)", statsEn = "+8 defense · chance when struck: +725 armor for the party (30 sec)" },
  { slot = 14, de = "Schmuck", en = "Trinket", id = 272437, name = "Adaptiver Kampfassistent", nameEn = "Adaptive Combat Assistant",
    kind = "vendor", srcDe = "Pix Xizzix, Schlingendorntal · 125 Tarnished Undermine Real · offensiv", srcEn = "Pix Xizzix, Stranglethorn Vale · 125 Tarnished Undermine Real · offensive",
    statsDe = nil, statsEn = nil },
  { slot = 16, de = "Waffe", en = "Weapon", id = 22383, name = "Weisenklinge", nameEn = "Sageblade",
    kind = "craft", srcDe = "Schmiedekunst (Schwertschmied) · seltener Bauplan", srcEn = "Blacksmithing (Swordsmith) · rare plans",
    statsDe = "39–73 Schaden, 1,80 · +14 Ausdauer · +6 Intelligenz · +1 % Treffer · +94 Zaubermacht", statsEn = "39–73 damage, 1.80 · +14 stamina · +6 intellect · +1 % hit · +94 spell power" },
  { slot = 17, de = "Schild", en = "Shield", id = 19321, name = "Das unbewegliche Objekt", nameEn = "The Immovable Object",
    kind = "rep", srcDe = "Händler im Alteractal · ehrfürchtig Sturmlanzengarde (Horde: Frostwolfklan)", srcEn = "Vendor in Alterac Valley · exalted Stormpike Guard (Horde: Frostwolf Clan)",
    statsDe = "2291 Rüstung · 41 Blocken · +14 Ausdauer · +25 Blockwert", statsEn = "2291 armor · 41 block · +14 stamina · +25 block value" },
  { slot = 18, de = "Buchband", en = "Libram", id = 23203, name = "Buchband der Inbrunst", nameEn = "Libram of Fervor",
    kind = "drop", srcDe = "Weltdrop (BoE, ab Stufe 60), z. B. Frostsäblerpirscher in Winterquell · Auktionshaus", srcEn = "World drop (BoE, level 60), e.g. Frostsaber Stalker in Winterspring · auction house",
    statsDe = "Siegel des Kreuzfahrers +48 Angriffskraft · Richturteil des Kreuzfahrers +33 Heiligschaden",
    statsEn = "Seal of the Crusader +48 attack power · Judgement of the Crusader +33 holy damage" },
}
Tab("bis", "Pre-Raid BiS", "Pre-raid BiS", nil, nil)
