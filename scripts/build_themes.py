# /// script
# requires-python = ">=3.10"
# dependencies = ["jinja2==3.1.6"]
# ///
"""Build the single-file Swift entries and self-contained NinebotDash packages."""
# Copyright (c) 2026 SilenceXSJ
# SPDX-License-Identifier: GPL-3.0-only
import json
import shutil
from pathlib import Path

from jinja2 import Environment, FileSystemLoader, StrictUndefined

ROOT = Path(__file__).resolve().parents[1]
FULL = ROOT / "themes/eva"


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    template = Environment(
        loader=FileSystemLoader(ROOT / "src"),
        undefined=StrictUndefined,
        trim_blocks=True,
        lstrip_blocks=True,
        keep_trailing_newline=True,
    ).get_template("EVATheme.swift.j2")
    subpaths = []
    for order, (theme_id, stage) in enumerate(
        (("eva", None), ("eva_x1", "X1"), ("eva_x2", "X2")), start=1120
    ):
        folder = ROOT / "themes" / theme_id
        theme = json.loads((folder / "theme.json").read_text(encoding="utf-8"))
        subpaths.append(folder.relative_to(ROOT).as_posix())
        entry = template.render(
            theme=theme, stage=stage, unit01=stage != "X2", unit02=stage != "X1",
            swift_case="eva" + (stage or ""), order=order,
        )
        (folder / theme["entryFile"]).write_text(entry.rstrip("\n") + "\n", encoding="utf-8")
        for name in ("LICENSE", "NOTICE"):
            shutil.copyfile(ROOT / name, folder / name)
        if stage:
            (folder / "assets").mkdir(exist_ok=True)
            for asset in theme["assets"]:
                shutil.copyfile(FULL / asset, folder / asset)
        else:
            # The existing marketplace registration uses the repository root.
            # Its manifest points at the same files as the selectable six-gear package.
            prefix = subpaths[-1] + "/"
            write_json(ROOT / "theme.json", {
                **theme, "entryFile": prefix + theme["entryFile"],
                "preview": prefix + theme["preview"],
                "assets": [prefix + path for path in theme["assets"]],
            })
    write_json(ROOT / "ninebot-themes.json", {"themes": subpaths})


if __name__ == "__main__":
    main()
