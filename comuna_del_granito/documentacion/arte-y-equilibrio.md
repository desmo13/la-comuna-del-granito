# Arte y equilibrio de la versión 0.9.0

![Muestrario de la Comuna](muestrario.png)

## Vida pública · 0.14.0

El archivo usa la columna 3 que se había reservado para esta institución. El pliego de prensa y el estrado del congreso ocupan las columnas 15 y 16. Las facciones comparten el estrado. La lámina de cabeceras mide 544 × 32 y la de mapa 32 × 544. Los dos dibujos nuevos se generan con `arte/insignias.py`. Ejecuta después `python arte/atlas.py` para reunir las piezas.

## Investigación v1 · 0.13.0

El árbol activo usa el observatorio y los emblemas de industria, abastecimiento y gestión en las columnas 8, 9, 10 y 14. Las columnas 11 a 13 quedan reservadas. Las [vistas de la Academia](academia.md) reconstruyen la disposición observada en el juego.

## Academia de Ciencias · 0.12.0

La Academia se identifica por el observatorio con telescopio y estandarte. Cada rama tiene un emblema propio. Los siete gráficos ocupan las columnas 8 a 14 en el atlas de 480 × 32. Las fuentes y la generación siguen el proceso descrito a continuación.

## Insignias de la versión 0.11.0

El libro de leyes, la casa con corazón y el carrete identifican las cabeceras de Legislación, Bienestar y Producción automática. Son paneles, por lo que no requieren edificios físicos nuevos. Las columnas 5, 6 y 7 del atlas original de 256 × 32 píxeles contienen los dibujos. Para regenerarlos ejecuta `python arte/insignias.py` y luego `python arte/atlas.py` desde la raíz con Pillow instalado. Las fuentes de 32 × 32 están en `arte/edificios`.

## Qué cambia en el mapa

La imprenta se reconoce por el papel claro entre los montantes. El arsenal lleva una cubierta de acero y un estandarte. Ambos conservan la huella de una casilla y el espacio superior para la silueta. La paleta combina piedra gris, acero azulado, madera, latón y rojo ladrillo.

| Elemento | En la versión anterior | En esta versión |
| --- | --- | --- |
| Imprenta obrera | Prensa de `WORKSHOPS_1x1` | Bastidor en obra y prensa con rodillo y papel |
| Arsenal de la milicia | Diseño inicial en la página de la milicia | Obra con bloques y arsenal terminado en la página de talleres |
| Hoja impresa | `ITEM_SCRIBE` del juego | Periódico con cabecera roja |
| Fusil y cartuchos | Primeros dibujos del mod | Nueva silueta y dos orientaciones de los cartuchos |
| Casa de la Memoria | Sala con nombre | Busto en el panel y sobre la sala dedicada al seleccionarla |
| Comisión Estatal de Planificación | Panel de texto | Mesa de planos en la cabecera |

Las estatuas siguen siendo retratos históricos de Dwarf Fortress. El busto indica la dedicatoria de la zona aunque todavía falte la estatua. El distintivo es temporal y deja libre el mapa al salir de la selección. Los talleres comunes, bebidas y demás bienes del juego siguen teniendo su aspecto habitual. Desde la versión 0.10.0 la Casa de los Sindicatos usa su distintivo en el panel y en la sede elegida. El Tribunal queda reservado.

## Cómo ampliar los gráficos

Los PNG finales viajan en el ZIP. Para editarlos, usa el repositorio completo con Python 3 y Pillow.

1. Añade el original RGBA en `arte/edificios/`. Usa píxeles transparentes u opacos, sin semitransparencia. Reserva 32 × 64 para cada fase de taller y 32 × 32 para los demás objetos. Conserva el contraste al reducir la vista al tamaño real.
2. Añade el nombre al final de la lista correspondiente en `arte/atlas.py`. Ejecuta `python arte/atlas.py` desde la raíz. Las coordenadas empiezan en cero.
3. Para talleres u objetos, actualiza el tamaño en `graphics/tile_page_comuna.txt` y la asignación en `graphics/graphics_comuna.txt`. En `COMUNA_TALLERES`, las columnas 0 y 1 son las fases de la imprenta, 2 y 3 las del arsenal, y 4 la hoja en la fila inferior. En `COMUNA_MILICIA` las columnas son fusil, cartuchos rectos y diagonales.
4. Para instituciones, asigna la columna en `scripts_modactive/internal/comuna/graficos.lua` y ajusta el ancho de fila si amplías la hoja. DFHack almacena los recortes por ruta. Por eso se generan dos archivos del mismo catálogo. El mapa usa `mapa_instituciones.png` en celdas de 32 × 32 y las cabeceras usan `instituciones.png` en fragmentos de 8 × 16. En modo clásico se conserva el texto.
5. Actualiza las comprobaciones y ejecuta `python pruebas/graficos.py` y `lua pruebas/interfaz.lua`. Comprueba en un mundo de prueba la obra, el taller terminado y los objetos sobre suelos claros y oscuros.

## Equilibrio de la milicia

Se busca que cada impacto tenga más peso en el combate de DF y que la ballesta conserve la ventaja de sus tiempos más cortos. La habilidad a distancia es la misma y se mantienen las recetas del arsenal y los lotes de 15. El ajuste conserva la dificultad de apuntado de la ballesta. Los parámetros siguientes son valores internos del juego.

| Campo de los raws | Ballesta y virote de DF 53.17 | Milicia 0.8.0 | Milicia 0.9.0 |
| --- | ---: | ---: | ---: |
| AIM_DIFFICULTY | 2 | 3 | 2 |
| LOADED | 30:7 | 45:9 | 38:9 |
| INITIATE_SHOT_TIME | 1 | 2 | 2 |
| SHOT_RECOVERY_TIME | 0 | 4 | 2 |
| SHOOT_FORCE | 1000 | 1150 | 1200 |
| SHOOT_MAXVEL | 200 | 200 | 230 |
| SIZE de la munición | 150 | 120 | 150 |
| ATTACK, área | 5 | 6 | 4 |
| ATTACK, penetración | 1000 | 800 | 1200 |
| ATTACK, factor final | 1000 | 900 | 1050 |

La prueba `python pruebas/balance.py` comprueba la clase de munición, los tiempos, los márgenes de los parámetros y el lote. Para comparar con otra versión pasa como argumento la ruta de Dwarf Fortress entre comillas. Los datos de referencia proceden de `item_weapon.txt` e `item_ammo.txt` de la instalación base.

La prueba compara definiciones. El resultado de cada combate también depende del material, la protección, la habilidad y las condiciones del encuentro. Para valorar próximos ajustes en la arena del juego conviene registrar por separado aciertos, heridas y tiempo por encuentro con los mismos combatientes y equipo de protección.

## Exteriores e interfaz de la versión 0.15.0

Las columnas 17 a 21 corresponden a Exteriores, comercio, acogida, actas y reservas. Cada insignia ocupa 32 × 32 píxeles. La lámina de paneles mide 704 × 32 y la de mapa, 32 × 704. El Comisariado es una zona de reunión identificada por un emblema cuando se selecciona. Los retratos y las texturas personales pertenecen a los ciudadanos del juego.

Para añadir otro emblema, dibújalo en `arte/insignias.py`, actualiza el índice y el ancho en `graficos.lua` y las dimensiones esperadas en las pruebas gráficas. Regenera las dos láminas y comprueba la textura en ambas escalas. Los paneles usan `graficos.paint` para las cabeceras y `graficos.icon` para el mapa.
