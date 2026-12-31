"""Empacota nove sprites da oficina para reuso em outros jogos."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
source = root / "assets/minigames/workshop"
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
names = ("vigia", "noite", "aurora", "lamp", "gauge", "scanner",
         "clipboard", "tag_ok", "tag_hold")
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    archive.write(source / "README.md", "Oficina_da_Ultima_Viagem/README.md")
    for name in names:
        archive.write(source / f"{name}.png",
                      f"Oficina_da_Ultima_Viagem/PNGs/{name}.png")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert len([n for n in archive.namelist() if n.endswith(".png")]) == 9
print("Pack oficina OK: 9 PNGs")
