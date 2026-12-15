# Preparar la distribución de Windows

El ejecutable WinForms y el ZIP manual comparten exactamente la misma carga. El instalador solo consulta la red cuando se solicitan las versiones oficiales o se abre un enlace externo. Se ejecuta con los permisos del usuario. No necesita extraer ni ejecutar el instalador de NUXX-G.

## Entradas de la 0.19.2

- Windows x64, compilador de .NET Framework 4.7.1 o superior, PowerShell, Python 3.10 con Pillow y Git.
- Código limpio de [Urist Habla Español v1.1.1](https://github.com/NUXX-G/Urist-Habla-Espaniol/tree/v1.1.1), en la revisión fijada en `preparar.py`. Revisa las licencias y el glosario antes de cambiarlo.
- [UristHablaEspaniol.exe oficial](https://github.com/NUXX-G/Urist-Habla-Espaniol/releases/download/v1.1.1/UristHablaEspaniol.exe) y [es.po de objetos](https://raw.githubusercontent.com/dfint/translations-backup/80497a306a2271ccf2cb1d984fd0c70ec3534afa/translations/dwarf-fortress-steam/objects/es.po). Se comprueban las huellas SHA-256 antes de preparar el material.
- Dwarf Fortress 53.17 Steam Windows x64, SHA-256 `3436f0553d6fa17b25716f8b1f034b52e3d9dc30be7f3ddac67cd0ff731d7b16`. Se leen los raws locales para que el generador oficial produzca los selectores de nombres. El juego permanece cerrado.

Desde la raíz del proyecto y con las entradas descargadas en un directorio de trabajo separado, ajusta las rutas y ejecuta estos comandos.

```powershell
python -X utf8 instalador/preparar.py --urist C:\fuentes\urist --paquete C:\fuentes\UristHablaEspaniol.exe --po C:\fuentes\es.po --juego "E:\SteamLibrary\steamapps\common\Dwarf Fortress" --salida C:\entregas\0.19.2
.\instalador\compilar.ps1 -Salida C:\entregas\0.19.2
```

El archivo ICO intermedio envuelve la insignia original de las actas. Publica el EXE y el ZIP con sus sumas SHA-256.

## Mantenimiento

- `preparar.py` reproduce la composición de `instalador/src/diccionario.rs` con las rutinas CP850 de Urist. Recupera el módulo que el instalador oficial incluye literalmente con `include_bytes!` y comprueba su huella. El intervalo está fijado para esa publicación concreta. Un cambio de publicación requiere revisar el módulo y las huellas. No se modifican los binarios.
- `Paquete.cs` contiene la lista de destinos, la lectura del TOML, la detección de Steam, la comprobación de la edición y la detección de DFHack por sus archivos locales. El cargador existente se respeta aunque difiera del incluido. No se escriben los INI de DFHack, la carpeta hack, partidas ni mods de otros autores.
- `Gestor.cs` conserva un diario por instalación. Copia los archivos antes de sustituirlos, compara huellas, guarda el estado y permite recuperar operaciones interrumpidas. La restauración sigue el orden inverso de las operaciones. Un archivo administrado modificado por terceros bloquea la retirada antes de destruir esos cambios. Las actualizaciones de configuración preservan opciones ajenas a las casillas del instalador. Al cambiar una versión revisa también los archivos retirados o renombrados y la migración de sus copias.
- `Ventana.cs` controla la selección y la consulta de las releases. El corrector y el generador de nombres forman parte de la misma DLL de Urist. Las opciones se activan o desactivan por separado y su código se actualiza con Urist. El complemento de nombres de objetos tiene su propia carpeta y ciclo de instalación.
- Al sustituir una dependencia, revisa `Version.cs`, el manifiesto, los nombres y versiones del empaquetador, las constantes de compatibilidad y las atribuciones. El instalador no descarga una DLL nueva sin revisión.

## Terminología y codificación

Se han usado el [glosario de Urist](../licencias/Urist/glossary.csv) y las entradas de su diccionario final para los términos que no aparecen en él. La distinción entre el nombre nativo y el cargo de la campaña se conserva. Los identificadores de DF y las claves de los datos guardados no se traducen.

| Referencia | Texto |
| --- | --- |
| MINER, MASON, BREWER, CARPENTER | Minero, cantero, cervecero, carpintero |
| Kitchen, Still, Smelter, Loom | Cocina, destilador, fundidor, telar |
| ore, bar, barrel, stockpile | Mineral, barra, barril, almacén |
| SMELT, ORGANIZATION | Fundición, organización |
| PrepareMeal con 2, 3 o 4 ingredientes | Comida fácil, fina o lujosa |
| work order, manager, broker, bookkeeper | Orden de trabajo, gerente, agente comercial, contable |
| meeting area, migrant | Zona de reunión, migrante |

El identificador interno de estado `Falta mena disponible` se mantiene para las comparaciones de la campaña anterior. El cargo propio de secretario conserva su denominación. El mod sigue convirtiendo sus cadenas UTF-8 mediante DFHack. El diccionario, la tabla y la fuente de Urist se distribuyen en su formato original. La combinación Ctrl+F2 se puede desactivar sin modificar el mapa de teclas de DFHack.

Consulta los [límites de la verificación](../INSTALACION.md#pendiente-de-verificar).
