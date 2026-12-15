# Renovación gráfica · 0.19.2

Esta edición cambia los dibujos y las referencias gráficas. Conserva los archivos de objetos, entidades, reacciones, edificios y los scripts de juego de la 0.19.1. La revisión de arte no certifica el estado de las mecánicas experimentales de esa versión.

Para ver todo el conjunto, selecciona **La Comuna del Granito 0.19.2** al crear una arena o un mundo nuevo. DF puede conservar los recursos que estaban presentes al crear una partida. No sustituyas esos archivos dentro de una partida guardada.

## Qué cambia en el mapa

| Grupo | Tratamiento |
|---|---|
| Cinco pueblos | El orco se inclina bajo su hombrera. El ratero carga sal, el enano luce barba blanca, el kobold lleva una bolsa de correo y el saurio conserva su cresta y cola. |
| Cuatro vecinos | El ogro de turbera, el gigante, el coloso de cuerda y el devorador de pizarra tienen alturas, perfiles y materiales distintos. |
| Máquinas y criaturas | Seis máquinas y ocho criaturas. Los metales usan reflejos cálidos y sombras frías. Los cristales, las insignias y las banderas distinguen las familias. |
| Talleres | Imprenta, arsenal y socorro muestran obras y acabados independientes. Las huellas y los requisitos de construcción se conservan. |
| Objetos | El papel, los sellos, las gemas, los diez corazones, el equipo y las variantes de orientación se leen por silueta y color. |
| Instituciones | Las 27 imágenes de interfaz se exportan en orden horizontal y vertical para las dos rutas de texturas de DFHack. |

## Imágenes grandes y capas

El sistema de [gráficos de Dwarf Fortress](https://www.dwarffortresswiki.org/index.php/Graphics) y los ejemplos instalados de DF 53.17 permiten separar la imagen del mapa del icono de lista. Se usaron dos tamaños de superficie. Cada una de las seis unidades pequeñas ocupa un marco de 32 × 32. Los otros 17 cuerpos usan `LARGE_IMAGE` en un marco de 96 × 64 con los pies centrados en la celda inferior. La zona transparente permite aprovechar diferentes proporciones. El cuerpo sigue asociado a una sola casilla de juego. En una multitud, el dibujo puede cubrir parte de los vecinos.

Cada pueblo tiene un grupo de capas trasero para el manto y otro delantero para el cuerpo. `CONDITION_ITEM_WORN` consulta las prendas `ITEM_ARMOR_CLOAK` e `ITEM_ARMOR_CAPE`. La prueba con capas de algodón confirmó cambios en las cinco siluetas tras refrescar las texturas. En el ratero la mochila y la cola ocultan casi todo el manto. La vestimenta de base, las hombreras y las correas son parte del dibujo. Faltan variantes por material, peinado y pieza de armadura individual. Ninguna capa añade objetos al inventario.

## Comprobaciones reales

Se cargó la edición desde el selector de mods en una copia aislada de DF 53.17 con DFHack 53.17-r1. Las escenas se dispusieron con DFHack en la arena. Las pantallas del juego base están en inglés porque la prueba se hizo sin activar Urist. Los textos propios siguen en castellano.

En el repositorio, la carpeta `pruebas/arte` contiene cuatro capturas directas a 1920 × 1080 y cinco láminas de comparación. Las láminas son composiciones de los PNG de ambas versiones. El visor local `Comparativa.html` puede leer las referencias del juego instalado. Los archivos de referencia de DF se mantienen fuera del paquete.

- **Arena** muestra a las 23 especies simultáneamente. Se verificó que cada una tenía un icono de lista distinto y una unidad en una casilla visible.
- **Convivencia** usa 32 píxeles por casilla. Hay 24 objetos del mod sobre hierba, nueve criaturas del juego original junto a las de la Comuna y dos fases de cada taller, con tres talleres originales debajo. Se colocaron las fases para observar sus texturas. El ensayo no mide tiempos de trabajo.
- **Sin manto** y **Con manto** muestran la misma fila de ciudadanos con y sin la capa condicional.

El contraste se revisó sobre arena clara y hierba. La lectura del tamaño funciona especialmente bien en el gigante, el bastión y el escarabajo. Los grupos de remaches se funden en manchas de luz al reducir el zoom. Las inscripciones pequeñas de las láminas se simplificaron al exportar. Los iconos de instituciones y las orientaciones de los objetos se revisaron en atlas. Siguen pendientes los paneles de cada institución en una fortaleza normal, las partidas antiguas, el instalador en ejecución y Urist en marcha.

## Edición y exportación

Las ocho ilustraciones originales se conservan en `arte/originales`. Se crearon con generación de imágenes y se ajustaron a las cuadrículas de DF por reducción, recorte, cuantización de color y transparencia binaria. Los tamaños finales se eligen por sujeto. Las imágenes grandes y los iconos se obtienen directamente del original. Solo se amplía con vecino más próximo en las comparativas. No se usó el antiguo dibujo geométrico como fuente.

1. Edita el PNG nativo en `arte/mapa`, `arte/fichas`, `arte/capas`, `arte/objetos` o `arte/edificios`. Para reimportar las ilustraciones usa `python arte/insignias.py carpeta_de_revision`. Examina el resultado antes de copiarlo. Sin argumento, la orden vuelve a escribir los PNG editables.
2. Ejecuta `python arte/atlas.py` para montar las diez imágenes de distribución. `arte/talla.py` define las filas de unidades, capas y objetos. Los archivos de juego están en `comuna_del_granito/graphics`.
3. Ejecuta `python arte/atlas.py --comprobar`, `python pruebas/graficos.py`, `python pruebas/arsenal.py` y `python pruebas/arte192.py` con Python 3.10 o posterior y Pillow. La opción `--anterior` de la última prueba permite comparar los archivos de juego con el ZIP de la 0.19.1.
4. Si cambia un identificador o el orden de las celdas, actualiza también las referencias de `arte/fronteras.py` y `arte/yunque.py`. Estos scripts pueden regenerar definiciones de juego. Revisa las diferencias antes de incorporarlas. Para una sustitución de píxeles basta con montar los atlas.
5. Con las 23 unidades presentes en una arena en pausa, `pruebas/integracion_arte.lua` comprueba iconos y posiciones. Revisa a simple vista la alineación de los pies, los límites entre filas y las capas sobre fondo claro y oscuro.
