"""Empacota as 15 artes originais da Entrega 29."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
base = "Santa_Mortalha_Aventuras_29/"
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    for pattern, folder in [
        ("assets/minigames/adventure/*.png", "Sprites"),
        ("assets/minigames/ghost/panoramas/*.webp", "Panoramas"),
    ]:
        for path in sorted(root.glob(pattern)):
            archive.write(path, base + folder + "/" + path.name)
    archive.write(root / "assets/minigames/adventure/README.md", base + "README.md")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist()) == 9
    assert sum(name.endswith(".webp") for name in archive.namelist()) == 6
print("Aventuras refinadas: 9 PNGs e 6 WEBPs OK")
