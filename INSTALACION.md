# Instalación conjunta · La Comuna del Granito 0.19.2

## Renovación gráfica

Este paquete actualiza el arte de la 0.19.1. Selecciona La Comuna del Granito 0.19.2 en **Mods** al crear un mundo nuevo o una arena. La copia de un mod que DF conserva en un mundo existente puede seguir usando los atlas antiguos. Conserva esa copia y tus guardados. Las láminas de trabajo se incluyen únicamente en el repositorio.

## Antes de empezar

Usa Windows de 64 bits, .NET Framework 4.7.1 o posterior y **Dwarf Fortress 53.17 de Steam**. Se admite la compilación Windows x64 cuya huella figura en [la documentación técnica](https://github.com/desmo13/la-comuna-del-granito/tree/v0.19.2/instalador). Si cambia el ejecutable, espera un paquete compatible. Cierra el juego antes de instalar, actualizar, retirar o restaurar.

Para la campaña, instala [DFHack en Steam](https://store.steampowered.com/app/2346660/) de la rama 53.17 y ejecútalo con el juego una vez. La referencia de desarrollo es 53.17-r1. La traducción puede instalarse sin DFHack. El cargador compartido dfhooks y DFHack son componentes distintos.

## Instalador recomendado

1. Descarga [**Instalar-La-Comuna-0.19.2.exe**](https://github.com/desmo13/la-comuna-del-granito/releases/download/v0.19.2/Instalar-La-Comuna-0.19.2.exe). Es un ejecutable sin firma digital. Comprueba su SHA-256 con el archivo SHA256SUMS.txt adjunto. El ZIP no es necesario para usar el instalador.
2. Revisa la ruta detectada. Si tienes varias bibliotecas, utiliza **Examinar** para elegir la carpeta que contiene `Dwarf Fortress.exe`. Si pegas la ruta, pulsa **Detectar**.
3. En **Instalar o actualizar** marca solo los componentes principales que quieras gestionar. El instalador conserva los demás. Cuando seleccionas Urist, sus casillas representan la configuración que quedará activa. Desmarcar el corrector desactiva también la revisión de párrafos.
4. Si falta dfhooks, marca el cargador. Si ya existe, se conserva. El enlace de DFHack abre su página de Steam. Si solicitas la Comuna y falta DFHack, también puedes abrir la instalación en Steam tras confirmarlo. Steam gestiona su instalación y sus actualizaciones.
5. Pulsa **Aplicar selección** y revisa el resumen. Si ya había dfint o Urist se copiarán sus archivos antes de sustituirlos. No alternes instaladores sobre los mismos archivos. Para volver al programa original, retira primero la traducción instalada desde aquí.
6. Si quieres, marca **Abrir Dwarf Fortress al terminar**. Al crear un mundo, activa **La Comuna del Granito** después del contenido base. El complemento de nombres también se activa en la selección de mods. No dupliques el complemento si ya lo tienes desde [Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3845777108).

La traducción general se aplica al juego desde el arranque. Los mundos guardados pueden conservar textos ya generados y copias antiguas de los mods. El instalador no reescribe mundos, `installed_mods` ni partidas.

## Qué hace cada opción

| Componente | Función |
| --- | --- |
| La Comuna del Granito | Campaña de DFHack en castellano. Incluye la rama experimental del arsenal y catorce nuevas unidades de fantasía. Crea un mundo nuevo con la versión 0.19.2. |
| Urist Habla Español | Diccionario de dfint y NUXX-G, módulo 1.1.1, configuración, tabla y fuente CP850. |
| Corrector y párrafos | Reglas en tiempo real para texto generado, leyendas, conversaciones, combates y descripciones. El resultado depende del tipo de texto que entregue el juego. |
| Nombres compuestos | Ajusta las palabras del generador de nombres. |
| Nombres de objetos y criaturas | Mod opcional 1.0.2 con nombres de materiales, plantas, objetos y criaturas. Puede usarse por separado. Con Urist completo suele ser redundante. |
| Criaturas, pestañas y ayudas | Se pueden activar por separado. Si falla el cambio de pestaña, desactiva la traducción de pestañas. |
| Atajo de idioma | Ctrl+F2 alterna el idioma. Si interfiere con otro complemento, desmarca el atajo. El texto generado previamente puede conservar el idioma anterior. |

## Actualizar, desinstalar y restaurar

**Actualizar**. Ejecuta el instalador de la nueva publicación y marca solo la Comuna, Urist o el complemento que quieras sustituir. Para cambiar el corrector o los nombres compuestos, selecciona solo Urist y ajusta sus opciones. **Consultar versiones** consulta GitHub y ofrece abrir las páginas oficiales. No descarga ni ejecuta actualizaciones por su cuenta. La instalación no requiere conexión.

**Desinstalar**. Marca los componentes gestionados o las opciones de Urist que quieras desactivar. Cuando había un archivo previo, se recupera su original. Si el instalador creó el archivo, se retira. Si antes había una Comuna instalada a mano, al retirarla reaparecerá esa versión. La herramienta conserva dfhooks si lo usa otro módulo. Para eliminar una instalación ajena utiliza su instalador original.

**Restaurar**. Revierte la última operación completa. Repite para retroceder por el historial. Una operación interrumpida requiere recuperación antes de continuar. Si otro programa ha cambiado un archivo gestionado, comprueba el registro y las copias antes de resolver el conflicto. No fuerces la sustitución de DLL desconocidas.

Las copias de cada carpeta se guardan por usuario en `%LOCALAPPDATA%\LaComunaDelGranito\<identificador>\`. Cada operación conserva un índice y archivos `.bak`. El registro general es `%LOCALAPPDATA%\LaComunaDelGranito\instalacion.log`. Conserva este directorio si quieres restaurar más adelante. Los archivos de configuración de la traducción pueden contener ajustes personales.

## Instalación manual desde el ZIP

Extrae el ZIP en una carpeta temporal. **No vuelques el ZIP entero en el juego**. Copia antes a otra ubicación cada archivo que vayas a sustituir, manteniendo su ruta, y anota los que aún no existan.

- Para la campaña, copia `comuna_del_granito` dentro de `mods`. Verifica `mods\comuna_del_granito\info.txt`.
- Para Urist, copia el contenido de `Urist\Traduccion` a la raíz del juego, conservando las subcarpetas. Incluye `dfhooks_dfint.dll`, cuatro archivos de `dfint-data` y `data\art\curses_640x300.png`. Si existe otro dfint o Urist, conserva primero una copia completa de su configuración, módulo, fuente y diccionario. Evita dos módulos de traducción simultáneos.
- Solo si no existe `dfhooks.dll`, copia el de `Urist\Cargador`. Respeta siempre `dfhooks_dfhack.ini`, la carpeta `hack` y los cargadores existentes.
- Para el complemento, copia `Urist\Nombres\urist_castellano_nombres` dentro de `mods`.
- Con el juego cerrado, edita `dfint-data\config.toml` en UTF-8. Bajo `[settings]` usa `true` o `false` en `corrector`, `nombres`, `parrafos`, `bestias`, `pestanas`, `ayudas`, `corregir_centrado` y `watchdog`. Mantén juntos la tabla, la fuente y el diccionario CP850. No conviertas el CSV a UTF-8.

Para actualizar a mano repite solo los pasos del componente elegido. Para retirarlo, recupera tus copias y retira únicamente los archivos que añadiste tú. No borres la carpeta completa de datos ni el cargador compartido. El instalador no tiene historial de operaciones manuales.

## Pendiente de verificar

Se han realizado [pruebas focalizadas de la campaña](comuna_del_granito/documentacion/fronteras.md#verificación) en una copia de juego sin Urist, además de simulaciones Lua. El instalador se ha compilado sin firma digital. Quedan pendientes la detección en otros equipos y bibliotecas de Steam, los permisos de escritura, el escalado de la ventana, las combinaciones de componentes, las copias y recuperaciones reales, la consulta desde la aplicación, la apertura del juego y la convivencia efectiva de las DLL, tipografías, tildes y atajos con DFHack. Tampoco se ha comprobado el resultado lingüístico en una partida con Urist. Las capturas y pruebas de la versión anterior no validan esta entrega.

[Créditos y licencias](CREDITS.md) · [Cambios](CHANGELOG.md)
