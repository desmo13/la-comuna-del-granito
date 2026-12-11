# La Comuna del Granito

Campaña en castellano para el modo Fortaleza de Dwarf Fortress. Pasas de dirigir una colonia del reino a organizar una imprenta, elegir la secretaría del partido y someter la independencia a votación. La milicia puede equiparse con fusiles de cerrojo fabricados en su propio arsenal.

## Probar la versión 0.8.0

1. Instala Dwarf Fortress 53.17 y DFHack 53.17-r1. Si instalas DFHack desde Steam, ábrelo una vez.
2. Descarga el [ZIP de la versión 0.8.0](https://github.com/desmo13/la-comuna-del-granito/releases/download/v0.8.0/La-Comuna-del-Granito-0.8.0.zip) y extráelo en la carpeta `mods` del juego. Comprueba que `info.txt` queda directamente dentro de `mods/comuna_del_granito/`.
3. En **Crear mundo → Mods**, activa **La Comuna del Granito** después del contenido base y embarca con una civilización enana.
4. En **Órdenes de trabajo**, pulsa **Secretaría** para nombrar al provisional y configurar pesca, ordeño, cubos y barriles. Puedes encargar trabajos a mano desde ese mismo panel.
5. Construye la imprenta y encarga una hoja para abrir el primer congreso. Ejecuta `comuna` desde el lanzador de DFHack (**Ctrl + Mayús + P**) para presentar una candidatura.
6. En **Casa de la Memoria** elige a un dirigente, encarga su estatua y dedica una zona de reunión con su nombre. También puedes abrir su archivo con `comuna memoria`.
7. Abre **Estado político de la población** o ejecuta `comuna politica` para consultar las seis corrientes, el apoyo al gobierno y la ficha de cada adulto. Está disponible antes de construir la imprenta. Si ya tenías una campaña, la [guía de actualización](comuna_del_granito/README.md#estado-político-de-la-población) indica cómo cargar los scripts nuevos en ese mundo.

Para automatizar la comida o la bebida, selecciona una cocina o destilería terminada, pulsa **Reservas**, elige una receta y escribe el mínimo. Por ejemplo, pide que se elabore vino enano al bajar de 50. También puedes seguir encargando trabajos a mano. [Guía de campaña y talleres](comuna_del_granito/README.md)

Después de la independencia, la **Comisión Estatal de Planificación** permite aprobar objetivos quinquenales para ocho sectores, seguir la producción y las carencias y consultar el efecto del balance anual sobre los ciudadanos. Abre la comisión desde la secretaría o con `comuna plan`. [Guía de los planes quinquenales](comuna_del_granito/README.md#comisión-estatal-de-planificación)

## Desarrollo

Ejecuta `lua pruebas/plan.lua` para comprobar los cinco aniversarios, la prioridad de las órdenes, el efecto de la escasez, la evolución política, el historial y la recarga de campañas.

Con `lua pruebas/politica.lua` puedes comprobar los cálculos de las seis corrientes, la reacción a experiencias y decisiones, la evolución diaria, las fichas y la migración de campañas anteriores. Las pruebas de campaña también recorren ambos tipos de elección con votantes de corrientes distintas.

La prueba `lua pruebas/memoria.lua` recorre los encargos de retratos, las dedicatorias y la identificación de una estatua instalada.

El contenido instalable está en `comuna_del_granito/`. Desde la raíz del proyecto puedes ejecutar las simulaciones con Lua 5.3. Ejecuta `lua pruebas/campana.lua` para recorrer la campaña. Para comprobar las reservas desde el botón del taller, ejecuta `lua pruebas/reservas.lua "ruta/a/hack/scripts/workorder.lua"` indicando el archivo de tu instalación de DFHack 53.17-r1.

La independencia afecta al gobierno local de la campaña. El reino de origen conserva sus vínculos en el mapa mundial.
