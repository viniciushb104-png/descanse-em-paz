"""Empacota os nove PNGs modulares do minigame sem duplicar binários no Git."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
source = root / "assets/minigames/florist"
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
names = ("lily", "rose", "daisy", "violet", "greenery", "ribbon",
         "vase", "bowl", "wreath")
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    archive.write(source / "README.md", "Flores_para_a_Eternidade/README.md")
    for name in names:
        archive.write(source / f"{name}.png",
                      f"Flores_para_a_Eternidade/PNGs/{name}.png")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert len([n for n in archive.namelist() if n.endswith(".png")]) == 9
print("Pack floricultura OK: 9 PNGs")
