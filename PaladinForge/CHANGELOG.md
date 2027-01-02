# Addon Schmiede: Paladin (Paladin Forge)

## 0.8.0 (02.01.2027)
- **Neu: Ein Fenster für den ganzen Schlachtzug** (Heil-Helfer 1.5.0). Alle Gruppen stehen zusammen in einem Fenster, das sich an 10, 20 und 40 Spieler anpasst. Das Tank-Fenster bleibt eigenständig. Das neue Fenster erscheint dort, wo bisher Gruppe 1 stand.
- **Neu: Knopf für Große Segen an jeder 5er-Gruppe.** Ein Linksklick segnet die nächste Klasse, der ihr Segen fehlt. Ein Rechtsklick wählt Macht, Weisheit oder Könige. Schutzkrieger (Haupttank oder Tank-Rolle) bekommen Könige. Welche Klasse welchen Segen bekommt, stellst du mit `/hh segen` ein.
- Nach dem Update das Spiel ganz neu starten, `/reload` reicht nicht.

## 0.7.7 (27.12.2026)
- **Behoben: Fehlermeldung vom Schutz-Helfer beim Laden** (Schutz-Helfer 0.1.4). Das Modul wollte das Kampflog mitlesen, das WoW Forever für Addons sperrt. Diese Abfrage ist entfernt.
- Der Modus „Auto“ im Schutz-Helfer zählt Gegner über die Namensplaketten. Schalte die gegnerischen Namensplaketten dafür ein.

## 0.7.6 (24.12.2026)
- **Behoben: Fehlermeldung vom Siegel-Helfer nach dem Einloggen** (Siegel-Helfer 1.4.3). Das Spiel sperrt an einer Stelle die Rückmeldung, wann der Wechsel- oder Zurück-Hinweis erscheint. Das Addon fängt die Sperre jetzt ab, Ton und Leuchten richten sich dann nach der eigenen Stapel-Zählung.

## 0.7.5 (23.12.2026)
- **Neu: Lautstärke-Regler für den Warnton** (Heil-Helfer 1.4.15, Läutern-Helfer 1.2.11). Im Menü von `/hh` und `/lh` unter „Warnton“ von 10 bis 100 % in 10er-Schritten, jedes Modul für sich. Beim Loslassen hörst du den Ton zur Probe.
- Unter 100 % kommt beim Läutern ein eigener Ton. Das Spiel spielt diesen Ton im Kampf selbst ab und kann den Originalton dabei nicht leiser machen.

## 0.7.4 (22.12.2026)
- **Behoben: Kein Warnton beim Läutern im Kampf** (Heil-Helfer 1.4.14, Läutern-Helfer 1.2.10). Die Warnzeile war da, der Ton blieb stumm. Jetzt meldet das Addon schon vor dem Kampf alle bekannten Gifte, Krankheiten und Magie-Debuffs an, und das Spiel spielt den Ton selbst. Das gilt für dich und deine Gruppe, im Schlachtzug für deine eigene Gruppe.
- **Behoben: Alle Segen-Symbole leuchteten mitten im Kampf auf, obwohl die Segen aktiv waren.** Das Addon hielt „keine Buffs lesbar“ für „kein Segen da“. Jetzt bleibt der letzte sichere Stand stehen, solange das Spiel die Buffs verschweigt oder jemand zu weit weg ist.
- `/hh container` und `/lh container` zeigen, wie viele Töne angemeldet sind.

## 0.7.3 (22.12.2026)
- **Läutern-Helfer 1.2.9 übernommen:** Die große Warnung „LÄUTERN: Name“ und der Warnton kommen im Kampf jetzt auch bei Debuffs, die das Addon noch nicht kennt (wie im Heil-Helfer seit 0.7.2). Das Spiel zeigt Warntext und Debuff-Symbol selbst an, für dich und deine Gruppe, im Schlachtzug für deine eigene Gruppe.
- Neu: `/lh container` zeigt, ob die Kampf-Warnzeilen bereit sind.

## 0.7.2 (21.12.2026)
- **Heil-Helfer 1.4.13 übernommen:** Die Warnung „LÄUTERN: Name“ kommt jetzt auch im Kampf. WoW Forever verschweigt dem Addon dort fast alle Debuffs, darum zeigt jetzt das Spiel selbst Warntext und Debuff-Symbol an, sobald ein bannbarer Debuff auf dir oder deiner Gruppe liegt.
- **Siegel-Helfer 1.4.2 übernommen:** Siegel-Restzeit, Echo und der Wechsel-/Zurück-Hinweis kommen jetzt direkt vom Spiel und stimmen darum auch im Kampf.
- **Neu im Siegel-Helfer:** Der Wechsel-Hinweis als Text lässt sich im Menü („Wechsel-Hinweis als Text“) oder mit `/siegel hinweis an|aus` abschalten, Ton und Leuchten bleiben.
- **Außerdem aus Siegel-Helfer 1.4.2:** Der Wechsel-Hinweis kommt wieder. Der heilige Schaden der Siegel hatte die Stapel-Zählung im Kampf blockiert. Die Siegel-Restzeit im Kampf stimmt wieder (Befehl-Treffer setzten sie bisher jedes Mal auf 30 zurück). Wechsel- und Zurück-Hinweis erscheinen nur noch im Kampf und nicht mehr doppelt. Restzeiten werden wie in der Buff-Leiste abgerundet.

## 0.7.1 (20.12.2026)
- **Wichtiger Fehler behoben im Siegel-Helfer und Schutz-Helfer:** Beide wollten beim Start ein Ereignis anmelden, das WoW Forever nicht mehr kennt. Dabei brach die Anmeldung ab. Im Siegel-Helfer kamen deshalb keine Schläge an (Schwungtimer, Stapel im Kampf, Treffer), im Schutz-Helfer fehlte der Kampflog. Jetzt wird jedes Ereignis einzeln angemeldet.
- **Siegel-Helfer 1.4.1 übernommen:** Stapel von Entfesselter Zorn werden im Kampf genauer gezählt, der Wechsel-Hinweis kommt nicht mehr zu früh. Der Schwungtimer im Siegel-Bogen hat jetzt eine eigene Option „Schwungtimer im Bogen“ (standardmäßig an) und hängt nicht mehr am alten Schwungbalken. Die Linie ist breiter und heller. Ist die Schlagdauer im Kampf geheim, nimmt das Addon die zuletzt bekannte Dauer. `/siegel status` zeigt die gemeldeten Schläge.

## 0.7.0 (18.12.2026)
- **Siegel-Helfer 1.4.0 (Paladin Seals) übernommen.**
  - **Neu: Siegel-Bogen neben deiner Figur.** Ein weicher, leuchtender Bogen in Siegelfarbe zeigt die Restzeit, innen läuft der Schwungtimer mit. In der Mitte steht das aktive Siegel mit großer Restzeit, daneben das Echo mit Stapeln, oben das Wechsel-Siegel. Beide Siegel-Symbole sind klickbar. Wahlweise links oder rechts (gespiegelt), Größe einstellbar, Siegel-Leiste abschaltbar.
  - **Genaue Siegelzeit auch im Kampf** über die Buff-Nummer des Siegels, das Spiel zeichnet die Uhr selbst, wenn die Zahlen geheim sind.
  - **Treffer sicherer erkannt:** Parierte oder verfehlte Schläge zählen keinen Stapel von Entfesselter Zorn mehr.
  - **Neu: Siegel-Paar nach Waffentempo** (Option) und **Ton „Glocke“** mit eigener Lautstärke in 10-%-Schritten.
- Modul-Beschreibung im Forge-Menü angepasst.

## 0.6.0 (17.12.2026)
- **Siegel-Helfer 1.3.0 (Paladin Seals) übernommen.** Bisher steckte hier noch 1.0.1.
  - **Neu: Stapel von Entfesselter Zorn.** Unter jedem Siegel-Symbol zeigen drei Punkte und eine Zahl, wie viele Stapel (bis 3) auf dem Gegner liegen, auch im Kampf (Anzeige direkt vom Spiel, dazu Zählung über die Nahkampfschläge).
  - **Neu: Wechsel-Hinweis.** Bei voller Stapelzahl erscheint „Wechseln: <Siegel>“ mit blauem Leuchten und Ton, nach dem Auslösen „Zurück: <Siegel>“. Befehl ↔ Rechtschaffenheit als Paar, sonst das nächste gelernte Siegel.
  - **Neu: Schwungbalken** unter der Leiste, in der Farbe des aktiven Siegels.
  - **Neu: Warnton wählbar** (Raid-Warnung, Bereitschaft, Wecker, Flüstern oder eigene Datei `Warnton.ogg` im SiegelHelfer-Ordner), eigener Schalter für den Wechsel-Ton.
  - Menü erweitert (Stapel, Ab-Stapel, Schwungbalken, Ton), Eintrag unter Esc > Optionen > AddOns. Der eigene Minimap-Knopf des Siegel-Helfers bleibt in Paladin Forge aus, der Forge-Knopf reicht.
  - Behoben: Furor-Symbol, alle Siegel-Ränge werden erkannt, Siegelnamen im Tooltip in der richtigen Sprache.
- Modul-Beschreibung im Forge-Menü angepasst.

## 0.5.3 (17.12.2026)
- **Neu: Tooltip zeigt, was gebannt wird** (Heil-Helfer und Läutern-Helfer, Gruppe und Raid; Vorschlag von Michael). Fährt man mit der Maus über das Läutern-Symbol, steht im Tooltip jetzt der Zauber (Läutern bzw. Reinigung des Glaubens), „Zu bannen:“ mit der Art in Farbe (Gift grün, Krankheit braun, Magie blau), der Name des Debuffs, das Ziel in Klassenfarbe und „+1 weiterer bannbarer Debuff“, wenn mehr drauf ist. Im Kampf, wenn WoW Forever dem Addon den Debuff verschweigt, zeigt der Tooltip den Spiel-Tooltip des ersten bannbaren Debuffs (Art oben rechts). Derselbe Stand steckt in Paladin Healer 1.4.12 und Paladin Debuffer 1.2.8.
- **Neu: Kopfleiste ohne Gruppe ausblenden** (Läutern-Helfer, aus Paladin Debuffer 1.2.7). Bist du in keiner Gruppe, verschwinden Verschiebe-Balken und Spaltenköpfe; deine eigene Zeile bleibt. Abschaltbar im Menü unter „Anzeige“, `/lh test` zeigt die Leiste zum Verschieben.

## 0.5.2 (14.12.2026)
- **Behoben: Bannbare Debuffs im Kampf** (Heil-Helfer und Läutern-Helfer, Gruppe und Raid). WoW Forever sperrt im Kampf jede Debuff-Abfrage für Addons („Auras cannot be accessed when secret“). Jetzt zeigt das Spiel selbst die bannbaren Debuffs an: Auf jedem Läutern-Symbol liegt ein Aura-Container des Spiels mit Debuff-Symbol, Restzeit und farbigem Rahmen je Art (Gift grün, Krankheit braun, Magie blau). Der Klick geht weiter an das Läutern-Symbol und bannt wie gewohnt. Die Schalter für Gift, Krankheit und Magie im Menü gelten auch hier. Derselbe Fix steckt in Paladin Healer 1.4.11 und Paladin Debuffer 1.2.6.
- Zusätzlich merkt sich das Addon jeden bannbaren Debuff, den es außerhalb des Kampfes gesehen hat, und fragt im Kampf gezielt danach (das erlaubt das Spiel noch). So kommen bei bekannten Debuffs auch Warnung und Warnton im Kampf.
- Bewegungs-Debuffs (Segen der Freiheit): Die Abfrage nach Namen läuft jetzt auch im Kampf, wenn das Spiel gar keine Debuff-Liste liefert.
- `/hh debuffs` zeigt, welche bannbaren Debuffs das Addon sich schon gemerkt hat.
- Neu: `/hh container` zeigt, ob die Aura-Container bereit sind.
- **Behoben: Eigene Gifte, Krankheiten und Magie aus der Liste wurden nicht als bannbar erkannt** (Heil-Helfer). `/hh liste add` war bisher nur für Bewegungs-Debuffs (Segen der Freiheit) gedacht, ein Gift wie Giftstachel wurde dort nie als Gift angezeigt. Jetzt kann man die Art dazuschreiben: `/hh liste add Giftstachel gift` (auch `krankheit` oder `magie`, Name oder Zauber-ID). Ohne Art bleibt es ein Bewegungs-Eintrag. Die Liste zeigt solche Einträge als „Name [Gift]“. Derselbe Fix steckt in Paladin Healer 1.4.10.
- Hinweis: Im Kampf hält WoW Forever Namen geheim. Ein Eintrag über den Namen greift sicher, wenn das Addon den Debuff einmal lesbar gesehen hat (z. B. außerhalb des Kampfes); mit der Zauber-ID greift er immer, sobald die ID lesbar ist.

## 0.5.1 (14.12.2026)
- **Behoben: Krankheiten (und andere bannbare Debuffs) bei Gruppenmitgliedern im Kampf wurden nicht angezeigt.** Liefert das Spiel im Kampf über die normale Abfrage nichts, fragt das Addon jetzt zusätzlich die Liste der bannbaren Debuffs über ihre Kennnummern ab. Diese Liste hält WoW Forever nicht geheim. Gilt für Heil-Helfer und Läutern-Helfer. Derselbe Fix steckt in den Einzel-Addons Paladin Healer 1.4.9 und Paladin Debuffer 1.2.5.
- Neu: `/hh debuffs party1` (bis `party4`) prüft ein Gruppenmitglied statt dich selbst.
- CurseForge-Projekt-ID in der toc, damit die CurseForge-App Updates erkennt.

## 0.5.0 (13.12.2026)
- **Neu: Guides für Heilig, Schockadin und Vergelter.** Der Tank-Guide heißt jetzt **Paladin-Guide** (1.1.0) und hat oben vier Knöpfe: Schutz, Heilig, Schockadin, Vergelter.
  - Je Guide: Talentbaum mit markierter Skillung, Rotation bzw. Heilen, Cooldowns, Levelpfad mit deiner Stufe, Werte-Prio, Buffs und Pre-Raid BiS mit Symbolen, Fundorten und Haken für getragene Teile.
  - Skillungen: Heilig 31/7/13, Schockadin 23/0/28, Vergelter 12/8/31 (Entfesselter Zorn). Alle Builds und Levelreihenfolgen sind gegen die Baumregeln geprüft.
  - Quellen: Wowhead, Method.gg, Timesaver.gg, Conquestcapped (Patch 1.60.1). Wo die Quellen nicht jeden Punkt nennen, steht es in der Talent-Notiz.
- Der Guide ist jetzt für alle Rollen eingeschaltet und öffnet passend zur Rolle (Heilen → Heilig, Tank → Schutz, Vergelter → Vergelter).
- Schnellmenü (Rechtsklick auf den Minimap-Knopf): ein Eintrag je Guide.
- `/tankguide heilig | schock | vergelter | schutz` öffnet den jeweiligen Guide.

## 0.4.0 (13.12.2026)
- **Neu: Variante „Alles in einem Ordner“** (`PaladinForgeAIO`): Kern und alle fünf Module stecken in einem einzigen AddOn-Ordner. Die Rolle entscheidet, welche Module beim Einloggen starten; ausgeschaltete Module bleiben ganz still (keine Ereignisse).
  - Gleiche Einstellungen wie die Einzel-Addons und die Kern-Variante (Rolle, Positionen, Sprache bleiben erhalten).
  - Eine gemeinsame Tastenbelegungs-Datei, eigene Namensräume je Modul, Bildpfade angepasst.
- Beide Varianten warnen beim Einloggen, wenn gleichzeitig die andere Variante oder Einzel-Addons laufen (sonst wäre alles doppelt).

## 0.3.0 (13.12.2026)
- **Eine Sprache für alle Module:** Der Knopf „Sprache“ im Menü stellt Heil-Helfer, Läutern-Helfer, Schutz-Helfer, Siegel-Helfer und Tank-Guide gemeinsam um (nach dem Neuladen). Stellst du die Sprache in einem Modul-Menü um, gilt sie ab dem nächsten Einloggen für alle.
- **Gemeinsames Gedächtnis** (für alle Charaktere): wann ein Zauber gewirkt wurde, gelernte Abklingzeiten und die gelernte Siegeldauer.
  - Der Schutz-Helfer nutzt die Siegeldauer, die der Siegel-Helfer gelernt hat (statt fest 30 Sek.).
  - Siegel-Helfer und Schutz-Helfer teilen die gelernte Abklingzeit von Richturteil.
- **Behoben (Siegel-Helfer 1.0.1):** Der Richturteil-Knopf leuchtete im Kampf manchmal grün, obwohl Richturteil noch abklang (Abklingzeit im Kampf nicht lesbar). Er zählt jetzt selbst ab dem Wirken – derselbe Fehler, der im Schutz-Helfer 0.1.1 behoben wurde.
- Ohne Rolle zeigt `/paladin status` geladene Module jetzt als „aktiv“.
- Enthaltene Module: Heil-Helfer 1.4.8, Läutern-Helfer 1.2.4, Schutz-Helfer 0.1.3, Siegel-Helfer 1.0.1, Tank-Guide 1.0.1.

## 0.2.0 (13.12.2026)
- **Ein Minimap-Knopf für alles:** Der Tank-Guide hat keinen eigenen Knopf mehr, solange Addon Schmiede: Paladin läuft.
- **Neu: Schnellmenü per Rechtsklick** auf den Minimap-Knopf. Es listet alle geladenen Module (auch den Tank-Guide) zum Öffnen, dazu „Menü / Rolle“.
- **„Kein Siegel“ nur noch einmal:** Läuft der Siegel-Helfer mit eingeschalteter Warnung, warnt der Schutz-Helfer nicht mehr zusätzlich.
- Gemeinsame Schnittstelle `PaladinForge` für die Module (Grundlage für weitere Zusammenlegungen).
- Enthaltene Module: Heil-Helfer 1.4.8, Läutern-Helfer 1.2.4, Schutz-Helfer 0.1.2, Siegel-Helfer 1.0.0, Tank-Guide 1.0.1.

## 0.1.0 (13.12.2026)
- Erste Version: ein Menü für alle Paladin-Addons der Addon-Schmiede.
- Rolle wählen (Heilen / Tank / Vergelter): die passenden Module werden eingeschaltet.
  - Heilen: Heil-Helfer (mit Läutern), Siegel-Helfer
  - Tank: Schutz-Helfer, Tank-Guide, Läutern-Helfer, Siegel-Helfer
  - Vergelter: Läutern-Helfer, Siegel-Helfer
- Jedes Modul einzeln an/aus, Status (aktiv / an bzw. aus nach Neuladen / nicht installiert), Knopf „Öffnen“.
- Minimap-Knopf (Linksklick Menü, Rechtsklick Hauptmodul der Rolle), Eintrag unter Optionen > AddOns.
- Befehle: /paladin (auch /pala, /forge) – heilen | tank | vergelter | status | minimap | reset | hilfe
- Enthaltene Module: Heil-Helfer 1.4.8, Läutern-Helfer 1.2.4, Schutz-Helfer 0.1.1, Siegel-Helfer 1.0.0, Tank-Guide 1.0.0.
  Gleiche Ordner und Einstellungen wie die Einzel-Addons – vorhandene Einstellungen bleiben erhalten.
