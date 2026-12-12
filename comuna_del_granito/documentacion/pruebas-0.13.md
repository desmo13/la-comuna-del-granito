# Comprobaciones de Investigación v1 · 0.13.0

## Dentro de Dwarf Fortress

Se usaron Dwarf Fortress 53.17 y DFHack 53.17-r1 en una copia temporal de una fortaleza con siete ciudadanos. Se añadieron los scripts desde la carpeta de desarrollo. Se prepararon una mesa, una zona y talleres mediante DFHack, se designó la secretaría y se simuló la independencia. Se configuró una constitución centralizada y una meta de cinco descubrimientos. Los talleres fabricaron los prototipos durante la simulación del juego.

- La sede registró una mesa y siete investigadores. El equipo terminó Conservación de cosechas, Censo de almacenes y Piezas normalizadas. La comprobación de integración confirmó nueve nodos, tres descubrimientos, tres ramas representadas y exactamente tres entradas en el plan.
- En la ficha de Piezas normalizadas se seleccionó la pausa al 44 % y con el cajón terminado. El estudio se mantuvo en 1600 de 3600 unidades de tiempo equivalente mientras terminaba Censo. Se reanudó desde la misma ficha con prioridad alta y se completó el proyecto.
- La reserva de mecanismos pasó de cero a dos y el panel indicó que estaba cubierta. Mineros y artesanos solicitaron Carbonización controlada y la agenda sumó 60 de respaldo sindical.
- La Casa de la Memoria mostró a los investigadores. La ficha de un ciudadano reformista mostró Administración y planificación y el efecto reciente de un descubrimiento sobre su satisfacción. Se comprobó el registro persistente de los autores y sus aportaciones.

## Vistas y lista de comprobación

Las cuatro imágenes de la [guía](academia.md) son **reconstrucciones**. La captura directa devolvió una ventana negra. Se leyeron los textos, las posiciones, los colores y las referencias a emblemas con `dfhack.screen.readTile` mientras cada panel estaba abierto. Se reprodujeron en otra tipografía y con un marco ilustrativo. El pie de pausa pertenece a DFHack y puede aparecer en inglés.

- [ ] **Academia** se abre desde el mapa con Ctrl+G. Se ven el observatorio, las mesas, los investigadores disponibles, el proyecto en curso y las tres ramas.
- [ ] **Árbol** presenta tres filas y tres columnas. Las flechas mueven el indicador y el detalle inferior cambia con el nodo. Intro y clic abren la ficha. Esc vuelve a la posición elegida.
- [ ] **Proyecto en curso** separa jornadas y muestras. Debe permitir consultar participantes, pausar y elegir otra prioridad. Pausar no debe borrar el progreso.
- [ ] **Descubrimiento** muestra el año, el autor principal, el beneficio y, cuando proceda, la receta o reserva. El registro histórico permite consultar a los demás autores y acceder a los homenajes.

## Comprobaciones automáticas y límites

Desde la raíz del repositorio con Lua 5.3, `lua pruebas/ciencia.lua` recorre las nueve tecnologías, las tres recetas de conjunto, las pausas, los turnos, la autoría, la reducción de rendimiento por estrés, la prioridad de emergencia, las preferencias y las peticiones sindicales. `lua pruebas/plan.lua` simula cinco años y comprueba el registro sin duplicados, las raciones y la nivelación de cargas. También se ejecutaron los casos anteriores de campaña, memoria, reservas, política, interfaz, fundición, sindicatos, constitución y bienestar. Los atlas se comprueban con `python pruebas/graficos.py` y Pillow.

Para repetir la comprobación en partida, pausa una fortaleza con el mod activo y ejecuta `lua dofile([[C:/ruta/al/repositorio/pruebas/integracion.lua]])` en la consola de DFHack, ajustando la ruta. Comprueba el estado existente sin iniciar proyectos ni forzar resultados.

Quedan por probar en partida las seis tecnologías avanzadas, las combinaciones de constitución, leyes y escasez, el cierre de un quinquenio, el ratón, otras resoluciones, la creación de un mundo con el ZIP definitivo y la recarga tras cerrar completamente el juego. La prueba de esta entrega no incluyó una campaña completa ni una fortaleza grande.
