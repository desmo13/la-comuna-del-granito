# La Comuna del Granito

Campaña en castellano para el modo Fortaleza de Dwarf Fortress. Pasas de dirigir una colonia del reino a organizar una imprenta, elegir la secretaría del partido y someter la independencia a votación. La milicia puede equiparse con fusiles de cerrojo fabricados en su propio arsenal.

## Probar la versión 0.3.0

1. Instala Dwarf Fortress 53.17 y DFHack 53.17-r1. Si instalas DFHack desde Steam, ábrelo una vez.
2. Descarga el repositorio con **Code → Download ZIP**, extráelo y copia la carpeta interior `comuna_del_granito` en la carpeta `mods` del juego. Comprueba que `info.txt` queda directamente dentro de `mods/comuna_del_granito/`.
3. En **Crear mundo → Mods**, activa **La Comuna del Granito** después del contenido base y embarca con una civilización enana.
4. Abre DFHack con **Ctrl + Mayús + P**, escribe `comuna` y pulsa Entrar. Construye la imprenta y encarga una hoja para abrir el primer congreso.

[Guía de campaña y talleres](comuna_del_granito/README.md)

## Desarrollo

El contenido instalable está en `comuna_del_granito/`. La simulación de campaña cubre la imprenta, el expediente de las actas, los cambios de mandato, las votaciones y la recuperación del estado por fortaleza. Desde la raíz del proyecto puedes ejecutarla con Lua 5.3 mediante `lua pruebas/campana.lua`.

La independencia afecta al gobierno local de la campaña. El reino de origen conserva sus vínculos en el mapa mundial.
