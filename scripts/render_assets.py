# /// script
# requires-python = ">=3.10"
# dependencies = ["resvg-py==0.5.0"]
# ///
"""Render the 18 manifest sprites from the editable EVA portrait layers."""
# Copyright (c) 2026 SilenceXSJ
# SPDX-License-Identifier: GPL-3.0-only
import json
import xml.etree.ElementTree as ET
from pathlib import Path

import resvg_py

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = ROOT / "themes/eva"
SVG = "http://www.w3.org/2000/svg"
ET.register_namespace("", SVG)


def collect_parts(node, inherited_part, parts):
    part = node.get("data-runtime-part", inherited_part)
    if node.tag == f"{{{SVG}}}path" and part:
        parts.setdefault(part, []).append(node)
    elif node.tag in (f"{{{SVG}}}g", f"{{{SVG}}}svg"):
        for child in node:
            collect_parts(child, part, parts)


def render(master, names):
    root = ET.parse(master).getroot()
    viewbox = root.get("data-runtime-viewbox", root.attrib["viewBox"])
    _, _, width, height = map(float, viewbox.split())
    # Keep the untrimmed canvas for pivots shared by eyes, hair, heads and jaws.
    # All layers plus the gallery preview must fit the registry's 24 MiB RGBA limit.
    output_size = {"width": str(round(width * 0.84)), "height": str(round(height * 0.84))}
    parts = {}
    collect_parts(root, None, parts)
    layers = {f"{master.stem}_{part}": paths for part, paths in parts.items()}
    if master.stem in names:
        base = root
        if group := root.get("data-runtime-group"):
            base = root.find(f".//{{{SVG}}}g[@id='{group}']")
            if base is None:
                raise ValueError(f"{master.name} has no group {group}")
        layers[master.stem] = list(base.iter(f"{{{SVG}}}path"))

    written = set()
    for name, paths in layers.items():
        if name not in names:
            continue
        sprite = ET.Element(f"{{{SVG}}}svg", {"viewBox": viewbox, **output_size})
        sprite.extend(root.findall(f"{{{SVG}}}defs"))
        sprite.extend(paths)
        png = resvg_py.svg_to_bytes(svg_string=ET.tostring(sprite, encoding="unicode"), skip_system_fonts=True)
        (PACKAGE / names[name]).write_bytes(png)
        written.add(name)
    return written


def main():
    manifest = json.loads((PACKAGE / "theme.json").read_text(encoding="utf-8"))
    names = {Path(path).stem: path for path in manifest["assets"]}
    (PACKAGE / "assets").mkdir(exist_ok=True)
    written = set()
    for master in sorted((ROOT / "artwork").glob("*.svg")):
        written.update(render(master, names))
    if missing := names.keys() - written:
        raise ValueError(f"Missing artwork for {sorted(missing)}")
    print(f"Rendered {len(written)} EVA sprites.")


if __name__ == "__main__":
    main()
