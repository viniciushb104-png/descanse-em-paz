"""Distribui os 12 sprites integrados do atlas e da sinalização."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile
root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    for category, source in {"atlas": "assets/ui/town_map", "sinalizacao": "assets/props/municipal/wayfinding"}.items():
        folder = root / source
        for path in sorted(folder.glob("*.png")) + [folder / "README.md"]:
            archive.write(path, f"Santa_Mortalha_Atlas_33/{category}/{path.name}")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist()) == 12
print("Atlas e sinalização: 12 PNGs OK")
