"""Empacota os nove PNGs modulares do escritório de Baltazar."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
source = root / "assets/minigames/finance"
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
names = ("envelope", "ledger", "receipt", "invoice", "haunted_bill", "quill",
         "coin_pouch", "stamp_ok", "stamp_hold")
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    archive.write(source / "README.md", "Baltazar_e_os_Boletos_Malditos/README.md")
    for name in names:
        archive.write(source / f"{name}.png",
                      f"Baltazar_e_os_Boletos_Malditos/PNGs/{name}.png")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert len([n for n in archive.namelist() if n.endswith(".png")]) == 9
print("Pack Baltazar OK: 9 PNGs")
