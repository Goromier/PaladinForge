#!/usr/bin/env python3
"""Baut die Variante "Alles in einem Ordner" (PaladinForgeAIO) aus dem Kern + den fuenf Modulen.
Aufruf: python3 build-aio.py <Quellordner mit PaladinForge/ HeilHelfer/ ...> <Zielordner>
"""
import os, re, sys, shutil

SRC, OUT = sys.argv[1], sys.argv[2]
NAME = "PaladinForgeAIO"
MODULES = ["HeilHelfer", "LaeuternHelfer", "SchutzHelfer", "SiegelHelfer", "TankGuide"]
# Modul -> Text, hinter dem der Start-Schalter eingefuegt wird (Login-Handler)
GATES = {
    "HeilHelfer/HeilHelfer.lua": '    if class ~= "PALADIN" then return end\n',
    "LaeuternHelfer/LaeuternHelfer.lua": '    if class ~= "PALADIN" then return end\n',
    "SchutzHelfer/SchutzHelfer.lua": '    if class ~= "PALADIN" then return end\n',
    "SiegelHelfer/SiegelHelfer.lua": '    if class ~= "PALADIN" then return end\n',
    "TankGuide/TankGuide.lua": '    db.tab = db.tab or "rotation"\n',
}

def read_toc(path):
    meta, files = {}, []
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if line.startswith("## "):
            k, _, v = line[3:].partition(":")
            meta[k.strip()] = v.strip()
        elif line and not line.startswith("#"):
            files.append(line)
    return meta, files

dst = os.path.join(OUT, NAME)
shutil.rmtree(dst, ignore_errors=True)
os.makedirs(dst)

core_meta, _ = read_toc(os.path.join(SRC, "PaladinForge", "PaladinForge.toc"))
for f in ("Logo.tga", "Banner.tga", "PaladinForge.lua", "CHANGELOG.md"):
    shutil.copy(os.path.join(SRC, "PaladinForge", f), dst)

with open(os.path.join(dst, "AIO.lua"), "w", encoding="utf-8") as f:
    f.write('''------------------------------------------------------------
-- Addon Schmiede: Paladin – Variante "Alles in einem Ordner"
-- Laedt vor allen Modulen: eigener Namensraum je Modul und Start-Schalter.
------------------------------------------------------------
PaladinForge = PaladinForge or {}
PaladinForge.aio = true
PaladinForge.started = PaladinForge.started or {}

local spaces = {}
function PaladinForgeAIO_NS(name)
  spaces[name] = spaces[name] or {}
  return spaces[name]
end

-- true = Modul soll fuer diese Rolle nicht starten
function PaladinForgeAIO_Gate(name)
  local want = true
  if PaladinForge.WantedByName then want = PaladinForge.WantedByName(name) end
  if want == false then return true end
  PaladinForge.started[name] = true
  return false
end
''')

files, svars, bindings = ["AIO.lua"], [], []
for mod in MODULES:
    meta, mfiles = read_toc(os.path.join(SRC, mod, mod + ".toc"))
    svars += [v.strip() for v in meta.get("SavedVariablesPerCharacter", "").split(",") if v.strip()]
    os.makedirs(os.path.join(dst, mod))
    for fn in os.listdir(os.path.join(SRC, mod)):
        if fn.endswith(".tga"):
            shutil.copy(os.path.join(SRC, mod, fn), os.path.join(dst, mod, fn))
        elif os.path.isdir(os.path.join(SRC, mod, fn)):     # z. B. Sounds/, Textures/
            shutil.copytree(os.path.join(SRC, mod, fn), os.path.join(dst, mod, fn))
    for lf in mfiles:
        rel = mod + "/" + lf
        code = open(os.path.join(SRC, mod, lf), encoding="utf-8").read()
        n = code.count("local ADDON, ns = ...")
        assert n == 1, (rel, n)
        code = code.replace("local ADDON, ns = ...",
                            'local ADDON, ns = "%s", PaladinForgeAIO_NS("%s")' % (mod, mod))
        code = code.replace("Interface\\\\AddOns\\\\%s\\\\" % mod,
                            "Interface\\\\AddOns\\\\%s\\\\%s\\\\" % (NAME, mod))
        if rel in GATES:
            g = GATES[rel]
            assert code.count(g) == 1, (rel, code.count(g))
            if mod == "TankGuide":
                stop = '    if PaladinForgeAIO_Gate("TankGuide") then self:UnregisterAllEvents() return end\n'
            else:
                stop = '    if PaladinForgeAIO_Gate("%s") then self:UnregisterAllEvents() return end\n' % mod
            code = code.replace(g, g + stop)
        open(os.path.join(dst, mod, lf), "w", encoding="utf-8").write(code)
        files.append(mod + "\\" + lf)
    bx = open(os.path.join(SRC, mod, "Bindings.xml"), encoding="utf-8").read()
    bindings.append(re.search(r"<Bindings>(.*)</Bindings>", bx, re.S).group(1).strip("\n"))
files.append("PaladinForge.lua")

with open(os.path.join(dst, "Bindings.xml"), "w", encoding="utf-8") as f:
    f.write("<Bindings>\n" + "\n".join(bindings) + "\n</Bindings>\n")

toc = """## Interface: {iface}
## Title: Paladin Forge (All-in-One)
## Title-deDE: Addon Schmiede: Paladin (Alles in einem)
## IconTexture: Interface\\AddOns\\{name}\\Logo
## Notes: All Paladin addons of the Addon Schmiede in ONE folder: Paladin Healer, Paladin Debuffer, Paladin Tank, Paladin Seals and Paladin Tank Guide. Choose your role and the matching modules start. Do not use together with the single addons. Command: /paladin
## Notes-deDE: Alle Paladin-Addons der Addon-Schmiede in EINEM Ordner: Heil-Helfer, Läutern-Helfer, Schutz-Helfer, Siegel-Helfer und Tank-Guide. Rolle wählen, die passenden Module starten. Nicht zusammen mit den Einzel-Addons nutzen. Befehl: /paladin
## Author: Goromier
## Version: {ver}
## X-Curse-Project-ID: 1873330
## SavedVariables: PaladinForgeMem
## SavedVariablesPerCharacter: PaladinForgeDB, {svars}

{files}
""".format(iface=core_meta["Interface"], name=NAME, ver=core_meta["Version"],
           svars=", ".join(svars), files="\n".join(files))
open(os.path.join(dst, NAME + ".toc"), "w", encoding="utf-8").write(toc)
print("gebaut:", dst, "-", len(files), "Lua-Dateien")
