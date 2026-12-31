"""Empacota os 12 PNGs originais da Entrega 28, sem arte duplicada."""
import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("output",type=Path)
args=parser.parse_args()
args.output.parent.mkdir(parents=True,exist_ok=True)
base="Santa_Mortalha_Oficios_Refinados_28/"
paths={"Translado":root/"assets/hud/translado/refined","Osvaldo":root/"assets/minigames/osvaldo"}
with ZipFile(args.output,"w",ZIP_DEFLATED) as archive:
    for folder,path in paths.items():
        for png in sorted(path.glob("*.png")):
            archive.write(png,base+folder+"/"+png.name)
    archive.write(root/"assets/hud/translado/README.md",base+"Translado/README.md")
    archive.write(root/"assets/minigames/osvaldo/README.md",base+"Osvaldo/README.md")
with ZipFile(args.output) as archive:
    assert archive.testzip() is None
    assert sum(name.endswith(".png") for name in archive.namelist())==12
print("Ofícios refinados: 12 PNGs OK")
