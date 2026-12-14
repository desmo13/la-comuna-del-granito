"""Construye el paquete de distribución con artefactos fijados. No ejecuta el juego ni binarios de terceros."""
import argparse
import csv
import hashlib
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
URIST = "1d5de05ecd493465c9fabe75d4a2bcc75380c227"
GAME_SHA = "3436f0553d6fa17b25716f8b1f034b52e3d9dc30be7f3ddac67cd0ff731d7b16"
def check(data, digest, what):
    if hashlib.sha256(data).hexdigest() != digest:
        raise SystemExit("Huella inesperada de " + what)
    return data

def build(a, tmp):
    u = a.urist.resolve()
    rev = subprocess.check_output(["git", "-C", str(u), "rev-parse", "HEAD"], text=True).strip()
    if rev != URIST or subprocess.check_output(["git", "-C", str(u), "status", "--porcelain"]):
        raise SystemExit("Usa una copia limpia de Urist v1.1.1")
    game = check((a.juego/"Dwarf Fortress.exe").read_bytes(), GAME_SHA, "DF 53.17 Steam x64")
    if struct.unpack_from("<I", game, struct.unpack_from("<I", game, 60)[0]+8)[0] != 0x6AEA05A1:
        raise SystemExit("La versión del juego no corresponde a los datos de Urist")
    # El instalador Rust incorpora el módulo sin comprimir mediante include_bytes!.
    # Este intervalo solo vale para la publicación y huella siguientes.
    release = check(a.paquete.read_bytes(), "34d11f04abc238aa1a8169fb60898702854bcfe713bb9a33ef8044fcab90b4cb", "UristHablaEspaniol.exe")
    module = check(release[4066984:4066984+3660800], "dedcea997b817c90a5d118f979d98b8eb411f895e150e8140e773fd94ee3a4d9", "módulo oficial de Urist")
    loader = check((u/"datos/dfint/dfhooks.dll").read_bytes(), "e80887525a1a8ccb65e35a12a2700ab51615cd469ac8966fdbc0b22a88936317", "dfhooks")
    po = check(a.po.read_bytes(), "9ad1c4e542601aba8110ee073b81134fa1deadc4b5995a9ab445fdc66c20526e", "objects/es.po")
    sys.path.insert(0, str(u/"pipeline"))
    import base
    import mod_raws
    # Mismo orden, codificación, comillas y CRLF que instalador/src/diccionario.rs.
    rows = base.leer_csv_dict()
    with (u/"overrides/es_ES.csv").open(encoding="utf-8", newline="") as stream:
        fixes = list(csv.DictReader(stream))
    changes = {r["en"]: r["es"] for r in fixes}
    existing = {k for k, _ in rows}
    final = [(k, changes.get(k, v)) for k, v in rows]
    final.extend((r["en"], r["es"]) for r in fixes if not r["base_hash"] and r["en"] not in existing)
    dictionary = tmp/"build/dfint_dictionary.csv"
    base.escribir_csv_dict(final, dictionary)
    print("Cadenas del diccionario CP850:", len(final))
    # Generador de NUXX-G limitado a un directorio temporal, sin publicar en Workshop.
    mod_raws.RAIZ, mod_raws.PO_DIR = tmp, tmp/"po"
    mod_raws.VANILLA = a.juego/"data/vanilla"
    mod_raws.SALIDA = tmp/mod_raws.MOD_ID
    (tmp/"po/objects").mkdir(parents=True)
    (tmp/"po/objects/es.po").write_bytes(po)
    (tmp/"datos/urist").mkdir(parents=True)
    shutil.copyfile(u/"datos/urist/cp850.png", tmp/"datos/urist/cp850.png")
    mod_raws.main()
    if not any((mod_raws.SALIDA/"objects").glob("*.txt")):
        raise SystemExit("Faltan los nombres")
    config = (u/"instalador/recursos/config.toml").read_text("utf-8").rstrip()
    config += "\n\n# Opciones de Urist Habla Español\ncorrector = true\nnombres = true\n"
    files = {
        "Urist/Cargador/dfhooks.dll": loader,
        "Urist/Traduccion/dfhooks_dfint.dll": module,
        "Urist/Traduccion/dfint-data/config.toml": config.encode(),
        "Urist/Traduccion/dfint-data/dictionary.csv": dictionary.read_bytes(),
        "Urist/Traduccion/dfint-data/encoding.toml": (u/"datos/urist/cp850.toml").read_bytes(),
        "Urist/Traduccion/dfint-data/offsets.toml": (u/"datos/dfint/offsets/53.17_steam_win64.toml").read_bytes(),
        "Urist/Traduccion/data/art/curses_640x300.png": (u/"datos/urist/cp850.png").read_bytes()
    }
    for path, prefix in [(ROOT/"comuna_del_granito",""), (ROOT/"licencias",""), (mod_raws.SALIDA,"Urist/Nombres/")]:
        for f in path.rglob("*"):
            if f.is_file() and f.suffix.lower() in {".txt",".png",".lua",".csv",".toml",".md",""}:
                files[prefix+f.relative_to(path.parent).as_posix()] = f.read_bytes()
    for doc in ["INSTALACION.md","CREDITS.md","CHANGELOG.md"]:
        files[doc] = (ROOT/doc).read_bytes()
    files["SHA256SUMS.txt"] = "".join(hashlib.sha256(data).hexdigest()+"  "+name+"\n" for name,data in sorted(files.items())).encode()
    a.salida.mkdir(parents=True, exist_ok=True)
    dest = a.salida/"La-Comuna-del-Granito-0.19.1.zip"
    with zipfile.ZipFile(dest,"w") as z:
        for name,data in sorted(files.items()):
            z.writestr(zipfile.ZipInfo(name),data,compress_type=zipfile.ZIP_DEFLATED)
    print(dest,len(files),hashlib.sha256(dest.read_bytes()).hexdigest())

if __name__ == "__main__":
    args = argparse.ArgumentParser()
    for name in ("urist","juego","po","paquete","salida"):
        args.add_argument("--"+name,type=Path,required=True)
    with tempfile.TemporaryDirectory() as tmp:
        build(args.parse_args(),Path(tmp))
