"""Empacota 13 sprites PNG da expansão e dos minigames da Necrópole."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
base = "Santa_Mortalha_Necropole/"
props = root / "assets/minigames/necropole"
facades = root / "assets/expansion"
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    archive.write(props / "README.md", base + "README.md")
    for name in ("memorial", "crypt", "nursery", "registry"):
        archive.write(facades / f"{name}.png", base + f"Fachadas/{name}.png")
    for name in ("wall", "gate_closed", "gate_open", "key", "lantern", "shadow", "plaque", "violet", "folio"):
        archive.write(props / f"{name}.png", base + f"Objetos/{name}.png")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert len([n for n in archive.namelist() if n.endswith(".png")]) == 13
print("Pack necrópole OK: 13 PNGs")
