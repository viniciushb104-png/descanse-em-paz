"""Empacota os seis medalhões de Santa Mortalha."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile
root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
folder = root / "assets/ui/merits"
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    for file in sorted(folder.glob("*.png")) + [folder / "README.md"]:
        archive.write(file, f"Santa_Mortalha_Medalhões_34/{file.name}")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist()) == 6
print("Caderno de Ofícios: 6 medalhões OK")
