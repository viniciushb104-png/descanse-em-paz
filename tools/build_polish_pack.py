"""Empacota os 15 PNGs originais da revisão visual do expediente."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
output = parser.parse_args().output
output.parent.mkdir(parents=True, exist_ok=True)
props = root / "assets/props/municipal"
hud = root / "assets/hud/expediente"
base = "Santa_Mortalha_Acabamento_27/"
with ZipFile(output, "w", ZIP_DEFLATED) as archive:
    archive.write(props / "README.md", base + "README.md")
    for path in sorted(props.glob("*.png")):
        archive.write(path, base + "Objetos/" + path.name)
    for path in sorted(hud.glob("*.png")):
        archive.write(path, base + "Interface/" + path.name)
with ZipFile(output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist()) == 15
print("Acabamento do expediente: 15 PNGs OK")
