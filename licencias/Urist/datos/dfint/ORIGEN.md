# Datos de terceros incluidos en el mod

Estos archivos **no son trabajo nuestro**. Se incluyen tal cual, con crédito, para que el mod se instale sin
conexión. Ver CREDITS.md.

| Archivo | Origen | Versión |
|---|---|---|
| `dfint_dictionary_es.csv` | [dfint/autobuild](https://github.com/dfint/autobuild) `translation_build/csv_with_objects/Spanish/` — traducción de la comunidad en [Transifex](https://explore.transifex.com/dwarf-fortress-translation/dwarf-fortress-steam/) vía [dfint/translations-backup](https://github.com/dfint/translations-backup) | autobuild df04774 (2026-11-21) |
| `offsets/*.toml` | [dfint/update-data](https://github.com/dfint/update-data) `store/offsets/` | update-data 831694e (2026-11-21) |
| `cp850.png`, `cp850.toml` | [dfint/update-data](https://github.com/dfint/update-data) `store/fonts/`, `store/encodings/` | ídem |
| `dfhooks.dll` | [DFHack/dfhooks](https://github.com/DFHack/dfhooks) (MIT), distribuido por dfint/update-data `store/libs/dfhooks/2026-11-10` | ídem |

Actualizar: `tools/actualizar-dfint.ps1` (copia desde external/ tras `tools/descargar-upstream.ps1`).
Nuestras correcciones NO modifican estos archivos: van en `overrides/` y se aplican encima.
