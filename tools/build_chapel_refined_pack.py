"""Empacota os 12 PNGs originais do refinamento da capela."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
source = root / "assets/interiors/chapel/refined"
base = "Santa_Mortalha_Capela_30/"
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    for path in sorted(source.glob("*.png")):
        archive.write(path, base + path.name)
    archive.write(source / "README.md", base + "README.md")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist()) == 12
print("Capela refinada: 12 PNGs OK")
