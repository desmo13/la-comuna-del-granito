# Pruebas de la versión 0.12.0

## Ejecutadas dentro de Dwarf Fortress

Se usaron Dwarf Fortress 53.17 y DFHack 53.17-r1 en una copia temporal con siete ciudadanos. Se cargaron los scripts del mod desde la copia de desarrollo sobre una fortaleza existente. Para preparar el escenario se usó DFHack para crear zonas, colocar talleres, aportar una mesa, una cama, hematita y combustible, simular la independencia y preparar un plan con meta de cinco descubrimientos. La prueba combinó llamadas a los controladores, tiempo de juego sin pausar y navegación por los paneles. No se generó un mundo nuevo ni se jugó la campaña completa desde el embarque.

| Sistema | Resultado observado |
|---|---|
| Academia | Reconoció una mesa terminada y siete ciudadanos. Tras descubrir Aulas pasó de uno a dos puestos. Se retiró y reincorporó a un investigador desde el panel, y se liberó y reasignó la sede. |
| Árbol | Se recorrió con el teclado, se comprobó el enlace desde Molienda a su requisito y se inició Conservación. Las texturas de la Academia y sus seis ramas se resolvieron en modo gráfico. |
| Descubrimientos | Se terminaron Aulas de formación, Higiene de las salas, Conservación de cosechas, Piezas normalizadas, Construcción modular, Grupos de estudio, Traumatología, Censo de almacenes y Rehabilitación. |
| Prototipos | Una orden de dos mesas generó una sola muestra. Se completó el proyecto con una mesa adicional antes de corregirlo. La versión corregida separó las dos muletas de Rehabilitación en dos órdenes sucesivas y contabilizó ambas. |
| Producción | Puesto docente envió una mesa y una silla que llegaron a fabricarse. El gestor evitó el segundo encargo y rechazó un conjunto sin su tecnología. Higiene subió de cuatro a seis cubos y Piezas alcanzó tres mecanismos. |
| Plan y política | El plan mostró 4/5 en pantalla y acabó con nueve descubrimientos confirmados en el diario. Se aprobó Jornada protegida en la república centralizada tras el debate. Los consejos minero y artesano pidieron investigaciones y reconocieron el cumplimiento de los pactos. |
| Memoria | Aulas registró cinco coautores. El archivo mostró investigadores, se encargó un retrato histórico y se terminó una estatua de piedra. |
| Sistemas anteriores | Se nombró al secretario, se asignó un dormitorio, se completaron camisa, pantalones y zapatos y el horno automatizado procesó hematita. El plan anotó la fundición. |
| Persistencia | Se releyeron los datos de DFHack y se simuló la desconexión y reconexión de los controladores en el mismo mapa. La comprobación final verificó nueve registros, seis ramas y nueve entradas científicas en el plan. |

## Simulaciones y comprobaciones automáticas

Desde la raíz del repositorio con Lua 5.3, ejecuta `lua pruebas/ciencia.lua` y `lua pruebas/plan.lua`. Se recorren las 18 tecnologías sin saltarse requisitos, los seis conjuntos de producción, las prioridades y pausas, la capacidad por mesa, la tutoría, el reparto de autoría, la secuencia de muestras, los pactos, las cuotas, la nivelación, las raciones, el registro sin duplicados y cinco aniversarios simulados. También se ejecutaron los casos anteriores de campaña, reservas, memoria, política, interfaz, sindicatos, fundición, constitución y bienestar. Los atlas se comprueban con `python pruebas/graficos.py` y Pillow.

Para repetir la comprobación dentro del juego, pausa una fortaleza con el mod activo, abre la consola de DFHack y ejecuta `lua dofile([[C:/ruta/al/repositorio/pruebas/integracion.lua]])` ajustando la ruta al repositorio local. Comprueba los proyectos existentes, las referencias nativas, el reparto de puntos, las texturas en modo gráfico, las sedes y el diario. No crea proyectos ni fuerza resultados.

## Pendiente de verificación en partida

- Crear un mundo con la distribución definitiva y volver a cargar una partida guardada tras cerrar el proceso completo.
- Completar las nueve investigaciones restantes y observar en juego una evaluación anual y el cierre de un quinquenio completo.
- Fabricar los otros cinco conjuntos y probar las reservas restantes, el segundo turno de hornos, la tutoría, las raciones y los cambios de prioridad en una fortaleza grande.
- Probar la navegación con ratón, otras resoluciones y el modo clásico dentro del juego. La cobertura automática de la interfaz usa dobles de prueba.
