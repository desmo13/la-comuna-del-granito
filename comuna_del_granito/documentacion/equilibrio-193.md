# Equilibrio y verificación · 0.19.3

**Se necesita un mundo nuevo con la edición 22.** Los gráficos coinciden byte a byte con la 0.19.2. La actualización conserva los sistemas de campaña, las 23 reacciones, los tres talleres y las especies existentes.

## Economía y progresión

Los recuentos se refieren a los objetos del juego. En las reacciones una barra entera representa 150 unidades. Se ha cotejado el catálogo con las definiciones de DF Premium 53.17 de Steam y se ha contrastado el consumo con los inventarios de la fortaleza de prueba.

| Trabajo o edificio | 0.19.2 | 0.19.3 | Oficio y criterio |
|---|---|---|---|
| Imprenta | 1 tronco y 1 mecanismo | Igual | Carpintería. Debe estar disponible al empezar la campaña. |
| Hoja | 10 000 unidades de lámina por ejemplar | Igual | Encuadernación. Conserva el material de la lámina y el valor base 10. |
| Destilador, dos recetas | 1 planta, recipiente vacío reutilizable | Igual | Destilación. El hongo o trigo de cueva produce cinco bebidas y una semilla por planta, como la tanda ordinaria. |
| Puesto de socorro | 2 troncos y 1 bloque | Igual | Carpintería. La reposición requiere el estudio de socorro y personal disponible. |
| Arsenal | 2 bloques y 1 mecanismo | 4 bloques y 2 mecanismos | Mecánica. Cuatro bloques equivalen a una tanda de cantería ordinaria. |
| Milicia, modelo inicial | 1 barra de hierro y 1 bloque | 3 barras de hierro y 1 mecanismo | Mecánica. Se alinea el coste de la reacción con el tamaño de material declarado. |
| Lote inicial | 1 barra de hierro por 15 | Igual | Mantiene un rendimiento inferior a la tanda de 25 virotes metálicos. |

Las sedes institucionales reutilizan zonas y edificios existentes. No tienen una segunda receta de construcción. En particular, la Academia exige una zona de reunión libre con mesas terminadas. Se conserva el coste de mobiliario de DF. Las órdenes de Intendencia para vestuario, protección, mochilas y férulas siguen usando trabajos de confección, cuero y carpintería. No se asigna un valor de venta ficticio a los cargos ni a las zonas.

### Academia y arsenal

La Academia mantiene los requisitos encadenados de la rama del arsenal. Alba exige Intendencia, Eco requiere además Piezas normalizadas y Ánima requiere Relevos. Sus presupuestos son 4, 6 y 10 jornadas de estudio, con una, dos y tres muestras de mecánica respectivamente. La presencia, habilidad y estrés de los investigadores afectan al calendario. Cada receta conserva su sello y consume el resto de los ingredientes. El valor base de cada sello baja de 20 a 1 y el de cada corazón de 20 a 8. El precio final sigue dependiendo del material y la calidad.

| Catálogo de DF | Sello | Bloques anteriores | Barras de hierro actuales, más 1 mecanismo | Lote anterior por bloque | Lote actual por barra de cobre |
|---|---|---:|---:|---:|---:|
| Ecos | Alba | 1 | 2 | 20 | 14 |
| Aurora | Alba | 2 | 3 | 16 | 12 |
| Runas | Eco | 3 | 4 | 12 | 8 |
| Centellas | Eco | 4 | 5 | 24 | 18 |

Se conserva el oficio de mecánica. No se impone una habilidad mínima adicional. El tiempo de acarreo, la habilidad del trabajador y las reservas determinan el tiempo total de fabricación. Los talleres a medida siguen sin encadenar nuevas fábricas. El cobre y el hierro están disponibles por fundición o comercio. El bronce exige aleación o aprovisionamiento comercial, lo que retrasa la producción numerosa. La falta de un metal local puede obligar a importar.

### Corazones y criaturas

| Modelo | Bloques anteriores | Bronce, mecanismos y bloques actuales | Espera anterior → actual en ticks |
|---|---:|---|---|
| Luciérnagas | 5 | 5, 2, 2 | 85 → 127 |
| Campo | 6 | 6, 2, 3 | 185 → 277 |
| Mortero | 6 | 6, 2, 3 | 210 → 315 |
| Pesado | 10 | 10, 3, 5 | 370 → 555 |
| Lanzavirotes | 6 | 6, 2, 3 | 130 → 195 |
| Ariete | 7 | 7, 2, 3 | Sin interacción a distancia |
| Artillero | 8 | 8, 3, 4 | 240 → 360 |
| Autómata | 4 | 4, 2, 2 | 73 → 109 |
| Bastión | 10 | 10, 3, 5 | 350 → 525 |
| Gólem | 7 | 7, 2, 3 | Sin interacción a distancia |
| Ogro | — | Sin receta | 185 → 277 |
| Bestia | — | Sin receta | 150 → 225 |
| Umbrío | — | Sin receta | 270 → 405 |
| Escarabajo | — | Sin receta | Sin interacción a distancia |

El despertar consume un solo corazón. Hay una plaza inicial y otra por cada 25 adultos hasta ocho. El cupo se calcula a partir de unidades activas, vivas y domesticadas de la civilización. Se revisa al abrir la ficha y al despertar. Una baja libera su plaza. Un corazón en el arsenal necesita una casilla contigua accesible, libre y seca. Si no la hay o falla la creación, se conserva. Los objetos prohibidos, reservados y artefactos quedan excluidos.

Los once cuerpos derivados del coloso conservan los tamaños de juego anteriores, de 65 000 a 355 000 frente a los 20 millones del original. Se eliminan la inmunidad al aturdimiento, la exención de cansancio, la visión extraordinaria y la estatua magistral heredada. Al caer dejan bloques de microclina. El primer parámetro de la marcha bípeda pasa de 900 a 1350 o 1800 según el tamaño. Desaparecen las marchas heredadas de escalada y natación. El valor de mascota de las 14 unidades baja de 900 a 200. Ariete, bastión y gólem conservan el indicador de destrucción de edificios de nivel 2. Falta observar su efecto en un asedio.

## Civilizaciones y asedios

Las condiciones alternativas de producción y comercio podían activar asedios antes de alcanzar la población deseada. Se desactivan en los cinco pueblos y se iguala el contacto inicial al umbral de población de asedio. Es el patrón de umbral por población observado en los archivos originales. Los niveles son internos de DF y dependen de la dificultad. No garantizan años de paz ni fijan un número de oleadas. Véase la [referencia de entidades de DF](https://dwarffortresswiki.org/index.php/Entity_token).

| Pueblo | Población, producción y comercio anteriores | Nuevos | Lista militar observada en el mundo de prueba |
|---|---|---|---|
| Kobolds | 3, 1, 1 | 3, 0, 0 | Bestia |
| Hombres rata | 3, 1, 2 | 4, 0, 0 | Sin civilización en esta semilla |
| Orcos | 4, 1, 1 | 4, 0, 0 | Ogro y ariete |
| Hombres lagarto | 4, 2, 1 | 5, 0, 0 | Escarabajo y lanzavirotes |
| Enanos oscuros | 5, 2, 2 | 5, 0, 0 | Umbrío, luciérnagas, pesado y mortero |

Se añaden permisos de fundición, piedra y madera exterior. Las entradas de criaturas especiales de las cuatro civilizaciones originales dejan de forzar su inclusión como animales de asedio. Se mantienen los permisos de equipo de los pueblos de frontera. Los registros del mundo contienen varias castas para algunas especies. Los datos de la tabla son especies distintas en las listas de la civilización.

**No se observó una invasión espontánea.** Las listas de criaturas, las combinaciones autorizadas de equipo y los enfrentamientos de Arena acreditan cosas distintas. Quedan por medir la decisión de atacar, la selección automática de equipo, la frecuencia, la composición de una oleada y los FPS durante un asedio natural. Las campañas de Defensa son una simulación independiente y no se contabilizan como invasiones.

## Método de combate

Se ejecutaron cuatro series en Arena de DF 53.17 con DFHack 53.17-r2. La base, el piloto y el ajuste final contienen 120 duelos cada uno. La serie adicional contiene 64 a nueve casillas. Se reiniciaron los participantes entre rondas, con separación por muros, habilidades de prueba de nivel 8 para los enanos, un solo rival por sala y registros cada dos ticks. Las características físicas individuales varían. Al reutilizar salas quedan restos en el suelo. El piloto sustituyó parte del bronce por cobre o microclina. Los once modelos ganaron 44/44 al inicio, 4/44 en el piloto y 35/44 tras recuperar el bronce y mantener los cambios de inmunidad y marcha. Las medianas de duración fueron 425, 49 y 958 ticks.

Los valores del catálogo son unidades internas de DF. La ballesta y el arco originales tienen tamaños 400 y 300 y dificultades de puntería 2 y 5. El modelo inicial conserva 550 y 2. Ecos, Aurora, Runas y Centellas conservan los tamaños 260, 380, 640 y 980. La dificultad de puntería cambia de 4, 3, 2 y 5 a 4, 3, 3 y 6. La recuperación de las cuatro entradas pasa de 0, 1, 4 y 0 a 1, 2, 5 y 1. También se ajustan las gemas y el perfil de Runas. El tamaño declarado no equivale por sí solo al peso. Los ensayos fijan materiales y no reproducen la economía anterior de los bloques. No se obtuvo un alcance máximo, una probabilidad de acierto ni una medida independiente de penetración.

La muestra corta favoreció a menudo al rival de contacto. Algunos perfiles avanzados tuvieron pocas victorias y Centellas ninguna a cinco casillas en la serie final. Con cuatro repeticiones por condición, los datos permiten detectar casos extremos, pero no demuestran una ventaja general ni un equilibrio definitivo. Los recuentos de heridas son instantáneas de la lista de DF. Puede vaciarse al morir. La serie final añade máximos para reducir esa pérdida de información.

## Duelos de la Arena

Cada celda de resultados indica victorias de A / victorias de B / límite sin muerte. Cada grupo incluye cuatro duelos por condición. B es un enano con hacha de hierro. En las filas de unidades especiales lleva cota y casco de acero. Los tiempos y los máximos de heridas visibles son medianas de la serie final, incluidos los duelos que alcanzan 1800 ticks.

| Unidad A | 0.19.2 | Piloto | 0.19.3 | Ticks | Heridas A · B |
|---|---|---|---|---|---|
| ARIETE | 4/0/0 | 0/4/0 | 4/0/0 | 654 | 14 · 4,5 |
| ARTILLERO | 4/0/0 | 0/4/0 | 3/1/0 | 896 | 22 · 6 |
| AUTOMATA | 4/0/0 | 0/4/0 | 4/0/0 | 896 | 16,5 · 22,5 |
| BASTION | 4/0/0 | 2/2/0 | 4/0/0 | 578 | 8,5 · 4 |
| BESTIA | 0/4/0 | 0/4/0 | 0/4/0 | 48 | 4,5 · 0 |
| CAMPO | 4/0/0 | 0/4/0 | 2/2/0 | 1054 | 29,5 · 3,5 |
| ESCARABAJO | 1/3/0 | 0/4/0 | 0/4/0 | 40 | 3 · 0 |
| GATLING | 4/0/0 | 0/4/0 | 3/1/0 | 952 | 23 · 12,5 |
| GOLEM | 4/0/0 | 0/4/0 | 3/1/0 | 660 | 13 · 6 |
| MORTERO | 4/0/0 | 0/4/0 | 2/2/0 | 1255 | 37,5 · 5,5 |
| OGRO | 0/4/0 | 0/4/0 | 0/4/0 | 35 | 2 · 0 |
| PESADO | 4/0/0 | 2/2/0 | 4/0/0 | 931 | 19,5 · 1,5 |
| UMBRIO | 4/0/0 | 0/4/0 | 2/2/0 | 612 | 20,5 · 4 |
| VIROTES | 4/0/0 | 0/4/0 | 4/0/0 | 981 | 23,5 · 6 |

Las filas siguientes corresponden a enanos. Se indica la protección de B. El gasto representa unidades que faltan de la pila inicial de 20. Se mide al final del duelo a cinco casillas y puede incluir pérdidas al morir. Las acciones de ataque registradas por el motor no cubren todos los disparos.

| Perfil A | Protección B | 0.19.2 a 5 | 0.19.3 a 5 | 0.19.3 a 9 | Ticks a 5 | Gasto a 5 |
|---|---|---|---|---|---|---|
| AXE_BATTLE | Sin protección | 2/2/0 | 3/1/0 | 1/3/0 | 122 | — |
| AXE_BATTLE | Hierro | 3/1/0 | 2/2/0 | 2/2/0 | 158 | — |
| BOW | Sin protección | 2/2/0 | 3/1/0 | 0/3/1 | 65 | 3,5 |
| BOW | Hierro | 1/3/0 | 0/2/2 | 1/3/0 | 991 | 11,5 |
| CG191_AMETRALLADORA | Sin protección | 0/4/0 | 0/4/0 | 1/2/1 | 133 | 5 |
| CG191_AMETRALLADORA | Hierro | 0/3/1 | 0/4/0 | 0/3/1 | 241 | 9,5 |
| CG191_CARABINA | Sin protección | 1/2/1 | 0/3/1 | 1/2/1 | 893 | 13 |
| CG191_CARABINA | Hierro | 0/3/1 | 0/2/2 | 0/3/1 | 956 | 11,5 |
| CG191_FUSIL | Sin protección | 1/3/0 | 1/3/0 | 1/2/1 | 245 | 10 |
| CG191_FUSIL | Hierro | 1/2/1 | 0/3/1 | 1/3/0 | 783 | 15 |
| CG191_REVOLVER | Sin protección | 0/4/0 | 1/3/0 | 0/4/0 | 275 | 13 |
| CG191_REVOLVER | Hierro | 0/4/0 | 0/4/0 | 0/2/2 | 184 | 8 |
| COMUNA_FUSIL | Sin protección | 3/1/0 | 2/2/0 | 2/2/0 | 254 | 7,5 |
| COMUNA_FUSIL | Hierro | 2/1/1 | 2/1/1 | 0/2/2 | 1045 | 19,5 |
| CROSSBOW | Sin protección | 3/1/0 | 2/2/0 | 4/0/0 | 225 | 11 |
| CROSSBOW | Hierro | 0/0/4 | 0/1/3 | 1/3/0 | 1800 | 19,5 |

## Rendimiento

| Prueba | FPS simulación | FPS gráficos | Memoria del proceso en MiB |
|---|---:|---:|---:|
| Arena 0.19.2 | 59,5 | 15 | 1618 |
| Piloto | 33,5 | 3 | sin muestra |
| Arena 0.19.3 | 72 | 17,5 | 1577 |
| Serie adicional | 81 | 15 | 1607 |
| Primera fortaleza de siete ciudadanos | 99–103 | 43–50 | 2081 |

Las cifras de Arena son medianas de las lecturas al terminar cada duelo. Cada ronda de tamaño completo empezó con 60 participantes, 14 de ellos especiales. La memoria es una lectura puntual del conjunto de trabajo de Windows, no el máximo. El equipo soportaba cargas distintas y hubo momentos con dos procesos del juego. Tampoco se regeneró el mapa entre todas las rondas. Estas mediciones no demuestran una mejora de FPS atribuible al parche.

### Coste del parte diario de Defensa

Se midió por separado la captura de datos de una fortaleza **simulada** en paz con 20 contactos, sin escuadras ni automatización de Defensa. Mediana de siete tandas de 500 llamadas en Lua 5.3, en microsegundos por parte. Los tiempos dependen del equipo.

| Habitantes simulados | 0.19.2 | 0.19.3 |
|---:|---:|---:|
| 50 | 122 | 16 |
| 100 | 178 | 30 |
| 200 | 490 | 58 |

Se evitan una traducción de nombre por ciudadano y 20 consultas históricas por parte en este escenario. La ficha completa sigue consultando los perfiles y el servicio conserva los datos necesarios cuando hay escuadras o automatización. La Academia y el plan agrupan búsquedas de edificios y mantienen sus propios saldos de materiales al preparar encargos. Intendencia reutiliza el inventario diario. Economía filtra las herramientas antes de examinar contenedores. El cupo de guardianes se consulta bajo demanda. No se ha añadido un sondeo gráfico por fotograma.

## Modo Fortaleza

Se usó una copia portátil de DF 53.17 con DFHack 53.17-r1 y Urist Habla Español. Se comprobó el arranque en castellano y la carga del diccionario del corrector. El mundo de cinco años se generó durante el piloto y se reutilizó en las pruebas, con los archivos del mod actualizados en la copia aislada. Esto no valida la migración de partidas ni garantiza la presencia de las cinco civilizaciones en cualquier semilla.

**Condiciones del ensayo.** Se facilitó el terreno de prueba con DFHack, incluidas materias primas de partida, encargos, designaciones de obra, zona y asignación del equipo investigador. Los enanos ejecutaron los trabajos en el motor, incluidas las muestras y la producción del arsenal. No se crearon directamente los productos finales. Este ensayo comprueba las reacciones seleccionadas y omite el tiempo que llevaría extraer y fundir los metales en una partida ordinaria.

En la primera expedición se construyeron los talleres, el arsenal y tres mesas. Se completaron Censo, Intendencia, Alba, Series, Eco, Socorro, Relevo y Ánima. Se registraron los sellos 710, 724 y 784. El hierro pasó de 12 a 10 barras al producir el objeto 716. El cobre pasó de 12 a 11 al producir el lote 719 de 14 unidades. Al fabricar el corazón 794, el bronce pasó de 12 a 8 barras, los mecanismos de 5 a 3 y los bloques de 8 a 6.

La escuadra 12 recibió equipo desde la pantalla nativa. El integrante 838 llevaba el objeto 716 y el carcaj 175. No se confirmó que recogiera el lote 719. El ensayo detectó que un corazón terminado podía seguir dentro del taller y quedar invisible para el despertar. Con la corrección se observó al guardián 927 domesticado y en movimiento. El segundo intento no lo duplicó. La primera sesión se interrumpió antes de poder verificar su guardado.

### Repetición y persistencia

En Porrasecamas se repitió la secuencia con siete enanos. El registro comienza en el tick 1. La Academia pudo usarse en el 6701. En el 31301 se habían completado ocho investigaciones y se emitieron los sellos. En el 37601 el corazón 765 dio lugar al guardián 927 y el segundo intento se rechazó. Estas duraciones corresponden al ensayo dirigido.

Se guardó desde el menú de DF, se volvió al título y se cargó la misma línea temporal. Se verificaron los siguientes datos tras la carga.

- Los tres sellos 748, 749 y 750, el producto 755 y el lote 759 de 14 unidades conservaron sus identificadores y cantidades.
- El guardián 927 estaba vivo y domesticado. Ocupaba una plaza de una disponible. No había otro corazón utilizable.
- Al abrir la Academia se recuperaron ocho de quince descubrimientos, las tres mesas y el arsenal terminado. Una consulta directa de prueba al estado Lua antes de abrir la interfaz había devuelto un valor nulo. La validación corresponde a la interfaz ya inicializada.

![Academia de Porrasecamas tras cargar la partida](https://raw.githubusercontent.com/desmo13/la-comuna-del-granito/v0.19.3/pruebas/evidencia193/recarga193.png)

### Encuentros provocados tras la carga

Con el juego en modo Fortaleza se introdujeron rivales de prueba mediante DFHack. La simulación se detuvo sin volver a guardar. Los tres intervalos son consecutivos y no son duelos aislados.

| Ticks desde la carga | Rival introducido | Resultado observado |
|---|---|---|
| 0–3000 | Orco 928 | Con marca de invasor y después también de saqueador. Sin acciones de ataque registradas para la pareja. |
| 3000–5500 | Bestia 929 | Fauna agitada. Se alejó sin acciones de ataque registradas para la pareja. |
| 5500–8000 | Gólem 930 | Invasor y saqueador con bando hostil asignado. El guardián 927 registró 36 acciones de ataque. El diario confirma el contacto con el gólem. También intervinieron ciudadanos. Ambos constructos seguían vivos al terminar. |

Los 36 registros no son 36 impactos. No se verificó el uso de una interacción especial ni el disparo de la escuadra en la fortaleza. El encuentro demuestra que el guardián pudo combatir después de la carga. No acredita que el motor pueda reclutar o enviar al rival por iniciativa propia.

## Alcance y reproducción

El [paquete de ensayos](https://github.com/desmo13/la-comuna-del-granito/releases/download/v0.19.3/Ensayos-0.19.3.zip) contiene el informe, las tablas reproducibles y la carpeta de evidencias. Las capturas son del juego. Los registros de la interfaz y del diario conservan las traducciones originales, con sus posibles errores gramaticales.

- `academia193.png`, `escuadra193.png`, `final193.png` y `recarga193.png` son capturas reales. `fortaleza.txt` recoge las fases de la segunda expedición. Los tres archivos de encuentro incluyen identificadores, coordenadas, heridas y acciones. `combate.txt` recoge las líneas del diario que mencionan a ambos constructos.
- Ejecuta `python pruebas/informe193.py` en el repositorio o `python informe193.py` junto a la carpeta extraída. Los CSV usan punto y coma. Las columnas de acciones cuentan entradas distintas de ataque detectadas. Los tamaños son los observados durante el encuentro, distintos de los tamaños nominales del catálogo.
- `pruebas/equilibrio193.py` admite como argumento el ZIP manual de la 0.19.2 y compara los gráficos. `pruebas/arena193.lua` altera el terreno y solo debe usarse en una Arena de prueba vacía de 48 × 48. La configuración de prueba usa cuatro rondas. `pruebas/carga193.lua` mide únicamente la captura de datos de Defensa.
- Se comprobó la carga de Lua y se ejecutaron pruebas focalizadas de Yunque, Defensa, planes, ciencia, fundición, reservas, catálogo, materiales y gráficos. La integración con los planes, la automatización y Defensa se cubrió principalmente con pruebas de módulos. No se completó un quinquenio ni una campaña política entera.
- Quedan pendientes las demás reacciones en manos de trabajadores, las invasiones naturales, la selección autónoma de equipo, la destrucción de edificios, partidas prolongadas con 50, 100 y 200 ciudadanos reales, la distribución completa de tiempos de trabajo y la ejecución interactiva del instalador. Se verificó el contenido de los paquetes por separado. El ensayo con Urist no cubre todas las traducciones ni todos los complementos.
