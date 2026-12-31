"""Distribui os 14 PNGs integrados na entrega 31."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
sources = {"interiores": root / "assets/interiors/crematory/refined",
           "livro": root / "assets/minigames/cremation"}
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    for category, source in sources.items():
        for path in sorted(source.glob("*.png")) + [source / "README.md"]:
            archive.write(path, f"Santa_Mortalha_Crematorio_Emporio_31/{category}/{path.name}")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist()) == 14
print("Crematório e Empório refinados: 14 PNGs OK")
