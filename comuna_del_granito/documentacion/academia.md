# Academia de Ciencias · Investigación v1

La versión experimental 0.19.1 incluye **cinco ramas y quince tecnologías**. Consulta los requisitos de [Arsenal de la milicia](yunque.md). Crea un mundo nuevo con esta versión. Los registros de la Academia de la 0.12.0 tienen otra estructura y no se migran.

## Primer proyecto

1. Desde el embarque, coloca una mesa en una zona de reunión libre y activa. Abre **Academia** con Ctrl+G, desde el libro de actas, desde la Secretaría o con `comuna academia`. En **Gestionar la sede**, escoge esa zona. La Academia se identifica por el observatorio. Al trasladarla se restituye el nombre anterior si nadie lo ha cambiado. Quedan excluidos los templos, la sede sindical y las salas dedicadas.
2. En **Designar investigadores**, selecciona un adulto y consulta sus habilidades. Añade varios investigadores para que se releven cuando estén ocupados. Retirar a alguien conserva su contribución.
3. En **Ver árbol tecnológico**, selecciona **Silos** con las flechas e Intro o con el ratón. Indica una prioridad y pulsa **Encargar muestras al gestor**. Para este proyecto necesitas una carpintería libre y un tronco. Si el encargo espera validación, nombra al secretario provisional desde la Secretaría y comprueba las órdenes de trabajo.
4. Deja correr el juego. La ficha distingue jornadas de estudio y prototipos. Cuando se cumplen ambos requisitos se anuncia el descubrimiento. Conservación de cosechas permite fijar una reserva de recipientes y encargar una estación de trasiego.
5. Consulta el **Registro histórico de descubrimientos**. La ficha incluye el día, el año y la contribución de cada autor. Desde la Casa de la Memoria puedes encargar un retrato y dedicar una sala si existe su figura histórica.

![Academia con un proyecto en curso. Reconstrucción de la interfaz](vista-academia.png)

## Árbol tecnológico

Cada fila avanza de izquierda a derecha. Las tecnologías avanzadas pueden requerir proyectos de otras ramas. Al seleccionar un nodo aparecen sus requisitos y su efecto. La ficha da acceso directo a los requisitos pendientes.

![Árbol histórico de la 0.13.0. Reconstrucción anterior a la cuarta rama](vista-arbol.png)

| Rama | Proyecto | Jornadas básicas | Muestra | Aplicación |
|---|---|---:|---|---|
| Industria y metalurgia | Piezas normalizadas | 3 | 1 cajón | Reserva de mecanismos de piedra y conjunto de almacenaje |
| | Carbonización controlada | 6 | 2 mecanismos | Reposición de combustible con horno de leña |
| | Turnos de fundición | 9 | 3 tandas de carbón vegetal | Revisión de fundidores cada 300 ticks en lugar de 600. Requiere Censo |
| Agricultura y abastecimiento | Conservación de cosechas | 2 | 1 barril | Reposición de barriles según recipientes vacíos y estación de trasiego |
| | Molienda descentralizada | 5 | 2 cubos | Reserva de molinos manuales de piedra |
| | Raciones por habitante | 8 | 1 molino manual | Adelanta cocina y destilería si faltan raciones. Requiere Censo |
| Administración y planificación | Censo de almacenes | 2 | 1 mesa | Reserva de cajones de transporte y puesto de contabilidad |
| | Revisión del quinquenio | 5 | 2 cajones | Permite cambiar prioridades en un plan ya aprobado |
| | Nivelación de cargas | 9 | 3 cofres | Los sectores más rezagados se adelantan en talleres compartidos. Requiere Piezas |
| Defensa y logística militar | Intendencia de campaña | 3 | 2 cajones | Capotes y mochilas. Requiere Censo |
| | Puestos de socorro | 5 | 2 cubos | Férulas y reposición en el puesto |
| | Turnos de retaguardia | 8 | 2 cofres | Suplencias y reposición de mochilas. Requiere Piezas |
| Arsenal de la milicia | Sello del alba | 4 | 1 mecanismo | Primer grupo de recetas. Requiere Intendencia |
| | Sello del eco | 6 | 2 mecanismos | Segundo grupo. Requiere Alba y Piezas |
| | Sello del ánima | 10 | 3 mecanismos | Corazones de los guardianes. Requiere Eco y Relevos |

**Cómo leer el progreso.** Un porcentaje mide el estudio. «Muestra» indica que el estudio ha terminado y falta producción. «Pausa» conserva las aportaciones y las muestras terminadas. Una orden ya emitida sigue en el gestor. Para reanudar, elige una prioridad. Los proyectos pausados siguen accesibles en el árbol y en su rama.

![Proyecto al 44 % y prototipo fabricado. Reconstrucción de la interfaz](vista-proyecto.png)

## Dedicación y materiales

Una mesa terminada admite un investigador por turno. El equipo trabaja en un proyecto a la vez. Cuando acaba el estudio, pasa al siguiente aunque falten muestras. El mod simula la dedicación sin forzar a los enanos a desplazarse físicamente a la sede. Comprueba en ambos extremos de cada intervalo de 100 ticks que el investigador está disponible para el mismo proyecto. No se recuperan horas de ausencia. Una jornada corresponde a 1200 ticks del calendario de la fortaleza.

- Cuentan los adultos presentes y conscientes, sin tarea asignada, servicio militar, permiso laboral, hambre grave ni sed grave. El estrés elevado reduce el rendimiento a la mitad.
- La especialidad es Fundición, Agricultura u Organización según la rama. Cada nivel aporta un 5 % adicional hasta un 80 %. La lógica aporta un 2 % por nivel hasta un 20 %. La ficha muestra las jornadas equivalentes de estudio. Los autores conservan además el tiempo observado y su contribución porcentual.
- Cada muestra de la Academia requiere una unidad de madera salvo los mecanismos y el molino, que usan piedra. El juego consume los materiales en el taller y conserva los productos. Los trabajos manuales equivalentes también aportan muestras mientras el proyecto está activo. Cada finalización se atribuye a un único proyecto, con preferencia por el dueño del encargo.
- La Academia encadena órdenes unitarias porque DFHack puede comunicar una sola finalización para una orden manual de varias unidades. Si faltan materiales o taller, revisa la ficha y vuelve a solicitarla.

## Descubrimientos y producción

![Ficha con año, autor y efectos desbloqueados. Reconstrucción de la interfaz](vista-hallazgo.png)

Abre una tecnología terminada para configurar el mínimo común de la fortaleza entre 1 y 999. Con 0 se desactiva. Se revisa a diario y se piden como máximo tres tandas por tipo y revisión. Una orden manual equivalente, incluso suspendida, puede bloquear el encargo. Para las recetas de conjunto se comprueban de antemano los troncos, el taller y las órdenes pendientes. Cada pieza se fabrica en carpintería mediante una orden nativa. Se conservan las recetas del juego base.

| Receta desbloqueada | Piezas |
|---|---|
| Almacén de piezas | Cajón y cofre |
| Estación de trasiego | Barril y cubo |
| Puesto de contabilidad | Cajón, mesa y silla |

## Política y economía

La Academia está disponible desde la colonia. Tras la independencia, la Comisión permite fijar una cuota de nuevos descubrimientos hasta el número pendiente de investigar. La prioridad del sector científico pondera la evaluación anual. Raciones por habitante solo actúa en los sectores de comida o bebida con meta y automatización activas. Pide una tanda adicional por revisión mientras las existencias estén por debajo de una unidad por ciudadano, incluso con el hito cubierto.

La agenda se actualiza a diario. El jugador decide qué investigar. **Prioridad de subsistencia** adelanta los proyectos de abastecimiento activos durante la escasez. Por lo demás se respeta la prioridad elegida. Entre proyectos de igual prioridad se compara el respaldo que muestra la ficha, calculado de esta forma.

- El porcentaje de adultos afines aporta hasta 100. Centralistas y monárquicos favorecen industria. Libertarios y apolíticos prefieren abastecimiento. Consejistas y reformistas favorecen administración. La ficha política indica la preferencia. Dar prioridad alta a una rama afín mejora la satisfacción de referencia y terminar un proyecto afín influye según la convicción.
- La prioridad sectorial más alta con cuota aporta 20, 40 o 60. La escasez añade 60 a abastecimiento. La república centralizada añade 25 a industria, la comuna libertaria a abastecimiento y la parlamentaria a administración.
- Cada demanda científica aporta 30 al proyecto solicitado, con 30 adicionales bajo la república de consejos, 20 con autonomía sindical y 40 por compromiso firmado. Si persiste el empate decide el identificador de catálogo.

Los consejos con afiliados pueden solicitar un proyecto disponible cuando exista sede. Las urgencias tienen preferencia. Con un objetivo sectorial alto pueden pedirlo de inmediato. En otro caso esperan 14 días desde la elección. La petición tiene un plazo inicial de 28 días, admite negociación y requiere tres revisiones diarias de cumplimiento. El incumplimiento puede llevar a una huelga. Mineros, metalúrgicos y artesanos se interesan por industria. La milicia solicita proyectos de Defensa. En movilización, centralistas y consejistas respaldan esta rama al desempatar la cola. Agricultores y sanitarios por abastecimiento. Constructores y transportistas por administración.

## Ampliación

El catálogo y las reglas residen en `scripts_modactive/internal/comuna/ciencia.lua`. Registra una clave estable con `add`. El orden de alta enlaza cada proyecto con el anterior. El último argumento permite un requisito cruzado. Las tablas `recipes` y `kits` describen muestras y conjuntos. Los efectos especiales se consultan mediante `state.science.done[clave]`. Actualiza los límites y pruebas del plan si amplías el catálogo.

La capa nativa vive en `laboratorio.lua`. Los menús y el mapa interactivo están en `academia.lua` y `arbol.lua`. Añadir una rama requiere habilidad, abreviatura, relaciones políticas y distintivo. Los gráficos se regeneran desde el repositorio con `python arte/insignias.py` y `python arte/atlas.py`. Se conservan en el atlas los emblemas retirados para futuras ampliaciones.

[Comprobaciones dentro del juego, simulaciones y lista de verificación visual](pruebas-0.13.md)
