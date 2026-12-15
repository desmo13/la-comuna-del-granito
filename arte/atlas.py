"""Reconstruye o comprueba los atlas con Python 3 y Pillow."""
import argparse
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
MOD = HERE.parent / "comuna_del_granito"
PAGES = {
    "milicia": (32, ["fusil", "cartuchos", "cartuchos_diagonal"]),
    "talleres": (64, ["obra_imprenta", "imprenta", "obra_arsenal", "arsenal", "hoja", "obra_socorro", "socorro"]),
    "instituciones": (32, ["memoria", "comision", "sindicatos", "archivo", "tribunal",
                           "leyes", "bienestar", "textil", "academia", "rama_metal", "rama_campo",
                           "rama_sanidad", "rama_vivienda", "rama_ciencia", "rama_gestion", "prensa", "congreso", "exterior", "comercio", "acogida", "actas", "reservas", "control", "defensa", "capote", "coraza", "mochila"]),
}


def build(name, height, names, verify):
    atlas = Image.new("RGBA", (32 * len(names), height))
    for column, sprite in enumerate(names):
        with Image.open(HERE / "edificios" / (sprite + ".png")) as tile:
            expected = (32, 32 if sprite == "hoja" else height)
            if tile.mode != "RGBA" or tile.size != expected:
                raise ValueError(f"{sprite} requiere RGBA y dimensiones {expected}")
            alpha = tile.getchannel("A")
            if alpha.getextrema() != (0, 255) or len(alpha.getcolors()) != 2:
                raise ValueError(f"Revisa la transparencia de {sprite}")
            atlas.paste(tile, (32 * column, height - tile.height))
    if name == 'instituciones':
        # DFHack reutiliza el primer corte de cada ruta incluso si cambia TILE_DIM.
        icons = Image.new("RGBA", (32, len(names)*32))
        for i in range(len(names)):
            icons.paste(atlas.crop((32*i, 0, 32*i+32, 32)), (0, 32*i))
        output("mapa_instituciones", icons, verify)
    output(name, atlas, verify)


def output(name, atlas, verify):
    path = MOD / "graphics" / "images" / (name + ".png")
    if verify:
        with Image.open(path) as installed:
            if installed.size != atlas.size or installed.mode != atlas.mode or installed.tobytes() != atlas.tobytes():
                raise ValueError(f"El atlas {name} difiere de sus sprites editables")
    else:
        atlas.save(path)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--comprobar", action="store_true", help="comparar los píxeles sin reescribir los PNG")
    args = parser.parse_args()
    for page, (page_height, sprites) in PAGES.items():
        build(page, page_height, sprites, args.comprobar)
    import talla
    talla.build(args.comprobar)
    print("Atlas comprobados." if args.comprobar else "Atlas reconstruidos.")
