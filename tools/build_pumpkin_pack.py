"""Package the public sprite set without duplicating binary assets in Git."""
import argparse
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
source = root / "assets/sprites/halloween/pumpkins"
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
output = args.output.resolve()
output.parent.mkdir(parents=True, exist_ok=True)
manifest = json.loads((source / "manifest.json").read_text(encoding="utf-8"))
if len(manifest["sprites"]) != 12:
    raise SystemExit("Expected 12 sprite entries")
with ZipFile(output, "w", compression=ZIP_DEFLATED) as archive:
    archive.write(source / "README.md", "Asas_do_Medo_Aboboras/README.md")
    for sprite in manifest["sprites"]:
        filename = sprite["arquivo"]
        if Path(filename).name != filename:
            raise SystemExit("Invalid filename in sprite catalog")
        path = source / filename
        if not path.is_file() or path.suffix != ".png":
            raise SystemExit(f"Missing sprite: {filename}")
        sprite["arquivo"] = "PNGs/" + filename
        archive.write(path, "Asas_do_Medo_Aboboras/" + sprite["arquivo"])
    manifest["prancha"]["observacao"] = "Ordem original na prancha de geração; o pacote Web contém os PNGs individuais."
    archive.writestr("Asas_do_Medo_Aboboras/manifest.json",
                     json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
with ZipFile(output) as archive:
    if archive.testzip() is not None or len([x for x in archive.namelist() if x.endswith(".png")]) != 12:
        raise SystemExit("ZIP verification failed")
print(f"Pack OK: 12 PNGs, {output.stat().st_size} bytes")
