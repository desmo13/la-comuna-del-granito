# Créditos

**Urist Habla Español** es un fork del proyecto comunitario **[dfint](https://github.com/dfint)**
(traducción de Dwarf Fortress). Sin el hook, la infraestructura y el trabajo de traducción de dfint y su
comunidad, este mod no existiría. Gracias a todo el equipo de dfint.

## Repos de dfint que usamos

| Repo | Qué usamos | Licencia | Dónde está |
|---|---|---|---|
| [dfint/df-steam-hook-rs](https://github.com/dfint/df-steam-hook-rs) | **Fork**: el hook que traduce el juego. Le añadimos el corrector gramatical, el recentrado de textos, el registro de líneas (pruebas) y arreglamos una fuga de memoria | MIT (© 2023 shevernitskiy), conservada en `hook/LICENSE` | `hook/` |
| [dfint/installer](https://github.com/dfint/installer) | Referencia del proceso de instalación (qué archivos y dónde). Nuestro instalador está escrito desde cero | MIT (© 2023 shevernitskiy) | — |
| [dfint/translations-backup](https://github.com/dfint/translations-backup) | Traducción española de Transifex (`.po`), usada como contexto y para los créditos | Traducción comunitaria | — |
| [dfint/autobuild](https://github.com/dfint/autobuild) | Diccionario español compilado (`csv_with_objects/Spanish`): **base** de nuestra traducción | Traducción comunitaria | `datos/dfint/dfint_dictionary_es.csv` |
| [dfint/update-data](https://github.com/dfint/update-data) | Offsets por versión de DF, fuente y tabla cp850, `dfhooks.dll` | — | `datos/dfint/` |
| [dfint/changetext-py](https://github.com/dfint/changetext-py) | **Inspiración** del corrector gramatical (post-procesado de texto del proyecto ruso). No se copia código | MIT (© Skin36, Insolor) | — |

Versiones exactas incluidas: `datos/dfint/ORIGEN.md`.

## Traductores al español (Transifex)

La traducción base es obra de la comunidad de traductores de dfint en
[Transifex](https://explore.transifex.com/dwarf-fortress-translation/dwarf-fortress-steam/).
Lista completa (74 personas, sacada de los `.po`): [`datos/dfint/TRADUCTORES.md`](datos/dfint/TRADUCTORES.md).

## Otros

- **[DFHack](https://github.com/DFHack/dfhack)** — [dfhooks](https://github.com/DFHack/dfhooks) (MIT), el cargador
  que usa el hook; y DFHack, que usamos para automatizar las pruebas (no se distribuye con el mod).
- **Diccionario Hunspell es_ES / en_US** de [LibreOffice](https://github.com/LibreOffice/dictionaries): solo en
  desarrollo, para buscar erratas. No se distribuye.
- **Dwarf Fortress** © Bay 12 Games (Tarn y Zach Adams), editado por **Kitfox Games**. Este mod no está afiliado
  a ellos.

## Qué es trabajo de Urist Habla Español

Todo lo demás es nuestro, con licencia MIT (`LICENSE`): la corrección al castellano de España (glosario, tuteo,
vocabulario peninsular, ortografía, humor adaptado, retraducciones), la pipeline y sus validadores, el corrector
gramatical en tiempo real (`corrector/`, `reglas/hook.tsv`), los cambios al hook, la automatización de pruebas y el
instalador.
