"""Package the nine independent mascot sprite frames for reuse."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
source = root / "assets/sprites/halloween/animation"
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
names = ("repouso", "asas_altas", "asas_baixas", "feliz", "surpresa",
         "determinado", "pouso", "salto", "magia")
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    archive.write(source / "README.md", "Asas_do_Medo_Animacao/README.md")
    for name in names:
        archive.write(source / f"{name}.png", f"Asas_do_Medo_Animacao/frames/{name}.png")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert len([n for n in archive.namelist() if n.endswith(".png")]) == 9
print("Pack OK: 9 frames RGBA")
