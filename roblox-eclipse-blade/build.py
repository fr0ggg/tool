#!/usr/bin/env python3
"""Costruisce dist/EclipseBlade.rbxmx: un solo file da trascinare in Roblox Studio.

Uso:  python3 build.py

Regole (le stesse di Rojo):
  cartella con init.server.luau  -> Script
  cartella con init.client.luau  -> LocalScript
  cartella con init.luau         -> ModuleScript
  altra cartella                 -> Folder
  file .luau                     -> ModuleScript
"""
import os
import sys
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ROOT, "src", "EclipseBlade")
OUT = os.path.join(ROOT, "dist", "EclipseBlade.rbxmx")

INIT = {"init.server.luau": "Script", "init.client.luau": "LocalScript", "init.luau": "ModuleScript"}

counter = 0


def cdata(text):
    # "]]>" non puo' stare dentro un blocco CDATA: lo spezzo in due
    return "<![CDATA[" + text.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def item(class_name, name, source, children, depth):
    global counter
    ref = "RBX%d" % counter
    counter += 1
    pad = "  " * depth
    out = ['%s<Item class="%s" referent="%s">' % (pad, class_name, ref), pad + "  <Properties>"]
    out.append('%s    <string name="Name">%s</string>' % (pad, escape(name)))
    if source is not None:
        out.append('%s    <ProtectedString name="Source">%s</ProtectedString>' % (pad, cdata(source)))
    out.append(pad + "  </Properties>")
    out.extend(children)
    out.append(pad + "</Item>")
    return "\n".join(out)


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def build(path, name, depth):
    entries = sorted(os.listdir(path))
    init = next((e for e in entries if e in INIT), None)
    children = []
    for e in entries:
        full = os.path.join(path, e)
        if e == init:
            continue
        if os.path.isdir(full):
            children.append(build(full, e, depth + 1))
        elif e.endswith(".luau"):
            children.append(item("ModuleScript", e[: -len(".luau")], read(full), [], depth + 1))
    if init:
        return item(INIT[init], name, read(os.path.join(path, init)), children, depth)
    return item("Folder", name, None, children, depth)


def main():
    body = build(SRC, "EclipseBlade", 1)
    xml = (
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n'
        "  <External>null</External>\n  <External>nil</External>\n" + body + "\n</roblox>\n"
    )
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(xml)
    print("scritto %s (%d oggetti, %.0f kB)" % (os.path.relpath(OUT, ROOT), counter, len(xml.encode("utf-8")) / 1024))


if __name__ == "__main__":
    sys.exit(main())
