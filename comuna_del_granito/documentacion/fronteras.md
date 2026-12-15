# Pueblos de frontera y socorro · 0.19.0

Usa un mundo nuevo con La Comuna activada después de los datos base. La instalación sigue siendo una sola carpeta del mod. La generación de cada pueblo depende del mapa, el clima y la historia del mundo.

## Atlas de la frontera

Abre **Comuna → Gobierno → Comisariado de Defensa → Frentes → Pueblos y criaturas**. También puedes iniciar el panel con `comuna defensa`. Selecciona una especie para consultar su descripción. El atlas distingue el catálogo de especies de los avistamientos. En Fortaleza solo enumera los contactos conocidos de Asuntos Exteriores. Una entrada con cero contactos no prueba que ese pueblo se haya extinguido.

| Pueblo | Identificador | Región inicial | Rasgo de la simulación local |
| --- | --- | --- | --- |
| Orcos del pedregal | CG19_ORCO | Matorrales | Clanes de temporada, contingentes numerosos |
| Rateros de la sal, hombres rata | CG19_RATA | Praderas | Casas mercantes con capacidad de abastecimiento |
| Enanos de la escoria, enanos oscuros | CG19_UMBRIO | Tierra firme | Liga de fundidores con alta cohesión |
| Kobolds de las postas | CG19_KOBOLD | Sabanas | Consejos de correos, grupos pequeños |
| Saurios del estuario, hombres lagarto | CG19_SAURIO | Humedales | Ciudades fluviales con organización estable |

Cada pueblo puede fundar como máximo una civilización inicial. Las diferencias culturales, los límites de población, las estaciones y los hábitats forman parte de los datos de DF. El mundo puede generar rivales, contactos pacíficos o ningún contacto. No se fuerza la hostilidad. Los ogros de la turbera, gigantes de los riscos, colosos de cuerda y devoradores de pizarra completan el catálogo. El coloso es una criatura fantástica de bronce. Su reloj forma parte del aspecto y la descripción.

Los nombres de las civilizaciones y asentamientos proceden del mundo. Los perfiles políticos combinan tradición estimada, enclaves, diversidad de metales y especies de carga. El informe también señala los tipos de montura registrados. Un catálogo de materiales indica variedad, sin medir la riqueza almacenada. Las observaciones de una invasión local tienen prioridad sobre la estimación cultural.

## Dificultad

Abre **Frentes → Dificultad de los frentes**. La selección se guarda por asentamiento. Los cambios se aplican al siguiente ultimátum militar simulado. Puedes terminar una campaña abierta aunque selecciones Diplomática.

| Nivel | Habitantes mínimos | Gracia inicial | Tamaño estimado | Espera entre aperturas |
| --- | ---: | ---: | ---: | ---: |
| Diplomática | — | — | Sin nuevos frentes | — |
| Cauta | 35 | 168 días | 70 % | 252 días |
| Ordinaria | 20 | 84 días | 100 % | 168 días |
| Exigente | 20 | 84 días | 125 % | 112 días |

La gracia se cuenta desde la independencia y desde el comienzo del seguimiento. Se mantiene una estación de recuperación tras el último asedio observado y el límite de un tercio de la población. La política de Exteriores y los plazos del rival pueden retrasar la apertura. Consulta la [guía de Defensa](defensa.md) para los tratados, la movilización y los veteranos.

## Puesto de socorro

1. En la Academia, descubre Censo de almacenes y abre la fila **Defensa y logística militar**. El estudio aprovecha Liderazgo. La milicia puede reclamar un proyecto y el objetivo de producción de la milicia influye en el orden de investigación.
2. **Intendencia de campaña** habilita los encargos de capotes y mochilas. **Puestos de socorro** habilita las férulas y la reposición automática. **Turnos de retaguardia** requiere además Piezas normalizadas y permite suplencias y encargos automáticos de mochilas. [Costes y muestras](academia.md).
3. Construye el puesto en el menú de talleres con dos troncos y un bloque. Abre su botón contextual, usa `comuna socorro` o entra en **Intendencia → Puesto de socorro**. Designa al titular y activa la reposición. Los puestos terminados comparten la misma lista de encargos.
4. Si hay suplente, alterna con el titular por días y cubre sus ausencias. Para coordinar se exige disponibilidad, ánimo suficiente y estar fuera de una escuadra. Esta responsabilidad se comprueba en la lectura diaria. No crea una profesión nativa ni obliga al enano a desplazarse al puesto.

La meta de férulas es la mayor entre una por cada cuarenta habitantes, los heridos observados y una unidad, con máximo de doce. Después se revisa una mochila por cada cuatro efectivos disponibles, hasta diez. Se cuentan suministros libres. Se conservan cinco troncos y dos pieles para otras necesidades. El gestor recibe como máximo una orden automática al día. Comprueba el taller, los materiales y los trabajos pendientes. Un encargo manual del mismo tipo puede aplazar la reposición. Al detenerla se mantienen las órdenes existentes. La producción ocurre en carpintería y marroquinería.

## Integración y límites

Las [notas de Bay 12 para DF 53](https://www.bay12games.com/dwarves/) describen cambios en composición y comportamiento de invasiones. El sistema lee invasiones anunciadas y unidades visibles mediante las [estructuras de la versión 53.17-r1](https://github.com/DFHack/df-structures/tree/53.17-r1). La [lista de eventos de DFHack](https://docs.dfhack.org/en/stable/docs/tools/force.html) no ofrece un evento de asedio de una civilización concreta. No se inyectan unidades ni se altera la inteligencia artificial del mapa.

La 0.19.0 conserva el combate y los objetos anteriores. No incorpora las diez armas solicitadas, máquinas de asedio operativas, munición nueva ni equipamiento industrial de invasores. No se ha comprobado el uso de máquinas personalizadas por ejércitos enemigos. Los balances de campaña, la organización de los pueblos y las decisiones de movilización son cálculos locales.

Las nueve especies tienen identificadores propios y usan referencias a anatomías instaladas. No se han importado recursos de otros paquetes. Las fuentes consultadas están en [Créditos](https://github.com/desmo13/la-comuna-del-granito/blob/v0.19.0/CREDITS.md). Para ampliar el catálogo, edita `arte/fronteras.py`, prepara los PNG de mapa y ficha, regenera las referencias con Python y monta los atlas según la [guía de arte](renovacion.md) y actualiza las tablas de `pueblos.lua` y `frentes.lua`. Los datos de frontera se agrupan en archivos separados con el prefijo CG19. El puesto y los artículos de Intendencia conservan identificadores independientes para futuras cadenas productivas.

## Verificación

**Generación real.** En una copia portátil de DF 53.17 con DFHack 53.17-r1 se cargaron los dos archivos de pueblos y criaturas y sus gráficos en los directorios de datos de esa copia, sin modificar la instalación de Steam. El mundo Zilirsil alcanzó el año 5. DFHack leyó las nueve especies con nombres y castas, las cinco civilizaciones y un asentamiento bajo el control de cada una. El Atlas se abrió mediante DFHack en la pantalla de generación. [Mundo](https://github.com/desmo13/la-comuna-del-granito/blob/v0.19.0/pruebas/capturas/mundo-0.19.0.png) · [Atlas](https://github.com/desmo13/la-comuna-del-granito/blob/v0.19.0/pruebas/capturas/pueblos-0.19.0.png).

**Fortaleza real.** En una segunda sesión con una copia de una partida de siete ciudadanos y los scripts de desarrollo se abrió el árbol de doce proyectos, se seleccionó Cauta y se releyó el valor 2 en los datos persistentes de DFHack. El panel del puesto detectó tres férulas y bloqueó la reposición sin investigación. La comprobación de integración leyó la Academia, el archivo, dos civilizaciones, 34 asentamientos y doce categorías de comercio. Se cerró sin guardar. [Árbol](https://github.com/desmo13/la-comuna-del-granito/blob/v0.19.0/pruebas/capturas/arbol-0.19.0.png) · [Dificultad](https://github.com/desmo13/la-comuna-del-granito/blob/v0.19.0/pruebas/capturas/defensa-0.19.0.png) · [Puesto](https://github.com/desmo13/la-comuna-del-granito/blob/v0.19.0/pruebas/capturas/intendencia-0.19.0.png). Son capturas del juego sin Urist, sin reconstrucciones.

**Simulaciones y pruebas estáticas.** Lua 5.3 comprueba las cuatro dificultades, los perfiles, las campañas, el solapamiento de invasiones, el relevo de personal, los límites de existencias, el árbol y sus dependencias. Python comprueba los códigos, los nueve sprites, las dos fases de construcción y las referencias de los atlas. Desde la raíz ejecuta `lua pruebas/defensa.lua`, `lua pruebas/ciencia.lua`, `lua pruebas/interfaz.lua` y `python -B pruebas/graficos.py`.

**Pendiente.** Activación desde el selector de mods en una instalación limpia, construcción del puesto y ejecución de la cadena completa de reposición en una fortaleza, contactos y asedios reales de los pueblos generados, estabilidad a largo plazo, recarga desde disco y prueba conjunta del instalador y Urist.
