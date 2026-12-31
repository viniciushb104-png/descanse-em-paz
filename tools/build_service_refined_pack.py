"""Distribui os 18 sprites integrados nos serviços da entrega 32."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.output.parent.mkdir(parents=True, exist_ok=True)
sources = {"interiores": root / "assets/interiors/service_refined",
           "maquetes": root / "assets/minigames/service_practice"}
with ZipFile(args.output, "w", ZIP_DEFLATED) as archive:
    for category, source in sources.items():
        for path in sorted(source.glob("*.png")) + [source / "README.md"]:
            archive.write(path, f"Santa_Mortalha_Servicos_32/{category}/{path.name}")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist()) == 18
print("Serviços: 18 PNGs OK")
