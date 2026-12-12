# Academia de Ciencias

![Academia y distintivos de las seis ramas](muestrario.png)

## Primer descubrimiento

1. Desde el embarque, coloca una mesa en una zona de reunión libre y activa. Abre **Academia** con Ctrl+G, desde el libro de actas o con `comuna academia`. En **Gestionar la sede**, escoge esa zona. Se conserva el nombre anterior al liberarla si nadie lo ha cambiado. Los templos, las sedes sindicales y las salas dedicadas quedan excluidos.
2. En **Designar investigadores**, selecciona un adulto y consulta sus habilidades. Elige varios ciudadanos para cubrir los intervalos en que unos trabajan y otros están libres. Puedes retirarlos sin borrar su contribución.
3. En **Ver árbol tecnológico**, selecciona **Aulas** con las flechas e Intro o con el ratón. Indica una prioridad y pulsa **Encargar muestras al gestor**. Para este proyecto necesitas una carpintería libre y un tronco. Si el encargo espera validación, nombra al secretario provisional en la Secretaría y comprueba las órdenes de trabajo.
4. Deja correr el juego. La ficha distingue puntos de estudio y prototipos. Al completar ambos se anuncia el descubrimiento. Aulas permite investigar a dos personas por mesa y desbloquea el conjunto **Puesto docente**.
5. Consulta el **Registro histórico de descubrimientos**. La ficha incluye el día y la contribución de cada autor. Desde la Casa de la Memoria puedes encargar un retrato y dedicar una sala si existe su figura histórica.

## Cómo se avanza

Cada 100 ticks del calendario se comprueba la disponibilidad de los investigadores. Se aprovechan intervalos sin trabajo asignado. Quedan fuera los ausentes, los inconscientes, los ciudadanos de servicio militar y quienes están de permiso. El mod simula la dedicación mediante estas observaciones. No obliga al enano a desplazarse físicamente al edificio. La sede necesita al menos una mesa terminada. Los investigadores libres rotan por los puestos.

Cada intervalo aporta diez puntos por persona, más su habilidad de rama y la mitad entera de su nivel de lógica. Un día básico equivale a 120 puntos. La duración real depende de los investigadores disponibles y de que se terminen los encargos. Con tutoría y dos o más participantes, el equipo recibe por persona dos puntos adicionales más la mitad entera de la mejor habilidad de enseñanza.

Los proyectos de prioridad alta van primero. A igual prioridad se usa el identificador de catálogo. Los puestos se reparten entre los proyectos activos. Cuando se completa el estudio, el equipo pasa al siguiente aunque falten muestras. Pausar conserva el trabajo y detiene el encargo de las siguientes muestras. Los trabajos ya emitidos quedan en el gestor.

La Academia solicita **una tanda cada vez**. La siguiente se pide al observar la finalización de la anterior. Si falta material o taller, revisa la ficha y vuelve a solicitarla. Los trabajos manuales equivalentes también aportan muestras mientras el proyecto está activo. Cada finalización se atribuye a un solo proyecto, con preferencia por el dueño del encargo. DFHack puede comunicar una sola finalización para una orden manual de varias unidades. Usa las órdenes de la Academia para garantizar una muestra por tanda. El juego consume los materiales en el taller y conserva los productos para la fortaleza.

## Catálogo

Cada fila de una rama requiere la anterior. Los requisitos adicionales aparecen en la ficha y tienen un acceso directo. Las cifras representan días básicos y tandas de prototipos. Cada tanda de la Academia usa un tronco, salvo los mecanismos, los bloques y el molino, que usan piedra.

| Rama y habilidad | Proyecto | Días | Muestra | Aplicación |
|---|---|---:|---|---|
| Industria · Fundición | Piezas normalizadas | 3 | 1 cajón | Reserva de mecanismos |
| | Carbonización controlada | 6 | 2 mecanismos | Reposición de combustible con horno de leña |
| | Turnos de fundición | 9 | 3 de carbón vegetal | Revisión de fundidores cada 300 ticks en lugar de 600. Requiere Censo |
| Agricultura · Agricultura | Conservación de cosechas | 2 | 1 barril | Reposición de barriles según recipientes vacíos |
| | Molienda descentralizada | 5 | 2 cubos | Reserva de molinos manuales |
| | Raciones por habitante | 8 | 1 molino manual | Da prioridad a la cocina y la destilería si faltan raciones. Requiere Censo |
| Medicina · Diagnóstico | Higiene de las salas | 2 | 1 cubo | Reserva de cubos |
| | Traumatología | 4 | 1 férula | Reserva de férulas |
| | Rehabilitación | 7 | 2 muletas | Reserva de muletas |
| Ingeniería · Carpintería | Construcción modular | 3 | 1 puerta | Reserva de bloques |
| | Vivienda obrera | 5 | 2 camas | Añade al mínimo de camas los hogares sin dormitorio tras descontar habitaciones libres |
| | Aislamiento de estancias | 8 | 3 de bloques | Añade al mínimo de puertas los dormitorios activos sin puerta terminada dentro de su zona |
| Educación · Aprendizaje | Aulas de formación | 1 | 1 silla | Dos puestos por mesa |
| | Grupos de estudio | 4 | 2 mesas | Dos proyectos simultáneos con personal suficiente |
| | Tutoría científica | 7 | 2 cofres | La enseñanza aumenta el rendimiento del equipo. Requiere Censo |
| Administración · Organización | Censo de almacenes | 2 | 1 mesa | Reserva de cajones de transporte |
| | Revisión del quinquenio | 5 | 2 cajones | Permite cambiar prioridades en un plan ya aprobado |
| | Nivelación de cargas | 9 | 3 cofres | Los sectores más rezagados se adelantan en talleres compartidos. Requiere Grupos |

**Reservas y recetas.** Abre una tecnología terminada para configurar el mínimo común de la fortaleza entre 1 y 999. Con 0 se desactiva. Se revisa a diario y se piden como máximo tres tandas por tipo y revisión. Una orden manual equivalente, incluso suspendida, puede bloquear el encargo. Siguen siendo necesarias las materias primas y la mano de obra. Las camas y puertas se fabrican para el inventario, y el jugador decide dónde instalarlas.

Las seis recetas propias combinan trabajos nativos de carpintería mediante DFHack. Cada pieza consume un tronco. Se comprueba el conjunto antes de enviarlo al gestor. Las piezas y los trabajos del juego base siguen disponibles desde el principio.

| Investigación | Receta | Piezas |
|---|---|---|
| Aulas | Puesto docente | Mesa y silla |
| Conservación | Estación de trasiego | Barril y cubo |
| Traumatología | Puesto de primeros auxilios | Férula, cubo y cama |
| Rehabilitación | Equipo de rehabilitación | Muleta, férula y silla |
| Vivienda obrera | Dormitorio equipado | Cama, puerta y cofre |
| Censo | Puesto de contabilidad | Cajón, mesa y silla |

## Política y economía

La Academia está disponible desde la colonia. Tras la independencia, la Comisión permite fijar una cuota de nuevos descubrimientos. Se limita al número pendiente de investigar. La prioridad de ese sector pondera la evaluación anual. La elección de proyectos y los prototipos siguen bajo control del jugador. Raciones por habitante solo actúa en los sectores de comida o bebida con meta y automatización activas. Pide una tanda adicional por revisión mientras las existencias estén por debajo de una unidad por ciudadano, incluso con el hito cubierto.

Los consejos con afiliados pueden pedir un proyecto disponible cuando exista sede. Las urgencias tienen preferencia. Con un objetivo sectorial alto pueden pedirlo de inmediato. En otro caso esperan 14 días desde la elección. La petición tiene un plazo inicial de 28 días, admite negociación y requiere tres revisiones diarias de cumplimiento. El incumplimiento puede llevar a una huelga. Las ramas de referencia son industria para mineros y metalúrgicos, agricultura para agricultores, educación para artesanos, ingeniería para constructores, administración para transportistas y medicina para sanitarios y milicia.

Cada rama muestra su corriente afín. Consejistas, centralistas, libertarios, reformistas, monárquicos y apolíticos prefieren respectivamente vivienda, industria, educación, sanidad, administración y alimentación. Una prioridad alta afín mejora la satisfacción de referencia y cada descubrimiento afín tiene un impacto individual según la convicción.

## Ampliar el catálogo

- En `scripts_modactive/internal/comuna/ciencia.lua`, registra un identificador estable con `add`. El orden de alta enlaza cada proyecto con el anterior. El último argumento permite un requisito cruzado. Comprueba que sea alcanzable.
- Elige un prototipo de `recipes` o registra tarea, producto, taller, etiqueta y recurso. Una reserva se enlaza por su clave. Los conjuntos se declaran en `kits`. Para efectos distintos, consulta `state.science.done[clave]` en el controlador correspondiente.
- La capa nativa vive en `laboratorio.lua`. Los menús y el mapa interactivo están en `academia.lua` y `arbol.lua`. Para una rama nueva, incorpora habilidad, abreviatura, relaciones políticas y distintivo. Los gráficos se regeneran desde el repositorio con `python arte/insignias.py` y `python arte/atlas.py`.
- Actualiza los casos de `pruebas/ciencia.lua` y ejecuta la comprobación de integración descrita en [Pruebas de la versión](pruebas-0.12.md).
