# El yunque de la Academia · 0.19.1 en pruebas

> Documento histórico. Consulta los [costes y las pruebas de la 0.19.3](equilibrio-193.md) para jugar con la edición 22.

**Usa un mundo nuevo con La Comuna activada y DFHack 53.17-r1.** Hay dos ensayos reales en la arena. Faltan una partida completa en fortaleza, la persistencia tras guardar y una invasión espontánea. Conserva tus partidas de la 0.19.0 con su versión original.

## De la Academia al taller

En la Academia de Ciencias hay una quinta fila, **Arsenal de la milicia**. Comparte las prioridades del plan para la milicia. Los requisitos cruzados figuran en la ficha de cada proyecto y en la [guía de investigación](academia.md).

Al terminar un proyecto, **Emitir o localizar el sello** comprueba que la Academia conserve su mesa. El sello es un objeto de la partida. Si ya existe, la ficha indica su posición. Si se destruye, la Academia permite reponerlo. El taller conserva el sello tras cada encargo. Los trabajos están definidos desde la creación del mundo y pueden verse antes del descubrimiento. El requisito se aplica a los materiales de las recetas propias. No se restringen los objetos obtenidos en el exterior ni se ha comprobado si otro taller nativo ofrece trabajos equivalentes.

En la ficha **Ánima** aparece una fila por tipo de corazón disponible. El despertar requiere una casilla visible, seca, transitable y libre. El sistema ignora objetos reservados por trabajos, prohibidos, transportados o en contenedores. El mapa recibe una unidad domesticada de la civilización local y el corazón desaparece. La acción es manual y no se ejecuta en segundo plano.

## Qué se comprobó

Las seis máquinas son criaturas de fantasía autónomas. Ocupan casillas, se desplazan, tienen cuerpo y el motor de DF resuelve sus acciones. No tienen operador, suministro individual, emplazamiento fijo ni comportamiento de un edificio de asedio. Los nombres de las máquinas designan constructos con interacciones mágicas. No se reproduce el funcionamiento de maquinaria real. El ariete, el gólem y el bastión tienen el atributo de destrucción de edificios. Falta observar su efecto en una fortificación.

Los archivos de la tabla son enlaces relativos al paquete.

- **O** corresponde a [objetos](../objects/item_comuna_yunque.txt), **R** a [recetas](../objects/reaction_comuna_yunque.txt) y **C** a [criaturas](../objects/creature_comuna_yunque.txt).
- **A** corresponde al [despertar en la Academia](../scripts_modactive/internal/comuna/yunque.lua) y **E** a [permisos por entidad](../objects/entity_comuna_yunque.txt).
- Todas las filas usan [referencias gráficas](../graphics/graphics_comuna_yunque.txt), [páginas](../graphics/tile_page_comuna_yunque.txt), [objetos](../graphics/images/talla.png) y [guardianes](../graphics/images/guardianes.png). La columna de código indica el sufijo del identificador del catálogo.

| Elemento | Código | Archivos | Estado observado en DF 53.17 |
|---|---|---|---|
| Revólver de ecos | REVOLVER | O R E | Equipado en arena. El registro recoge el eco de sal en vuelo. |
| Carabina de aurora | CARABINA | O R E | Equipada en arena. Chispa de aurora en vuelo. |
| Fusil avanzado de runas | FUSIL | O R E | Equipado en arena. Runa de zafiro en vuelo. |
| Ametralladora de centellas | AMETRALLADORA | O R E | Equipada en arena. Centella violeta en vuelo. |
| Ametralladora Gatling | GATLING | C O R A E | Constructo móvil. Despertar e interacción a distancia en arena. |
| Cañón de campaña | CAMPO | C O R A E | Constructo móvil. Despertar e interacción a distancia en arena. |
| Mortero de los sueños | MORTERO | C O R A | Constructo móvil. Despertar e interacción a distancia en arena. |
| Cañón pesado de asedio | PESADO | C O R A | Constructo móvil. Despertar e interacción a distancia en arena. |
| Lanzavirotes industrial | VIROTES | C O R A | Constructo móvil. Despertar e interacción a distancia en arena. |
| Ariete reforzado | ARIETE | C O R A E | Constructo móvil. Despertar y combate de contacto en arena. |
| Coloso artillero | ARTILLERO | C O R A E | Despertar, movimiento y fragmentos en arena. |
| Autómata ametrallador | AUTOMATA | C O R A E | Despertar, movimiento y fragmentos en arena. |
| Bastión ambulante | BASTION | C O R A E | Despertar, movimiento y fragmentos en arena. |
| Gólem de asedio | GOLEM | C O R A E | Despertar, movimiento y combate de contacto en arena. |
| Ogro bombardero | OGRO | C E | Movimiento, contacto y fragmentos en arena. |
| Bestia lanzavirotes | BESTIA | C E | Movimiento, embestida y fragmentos en arena. |
| Coloso umbrío | UMBRIO | C E | Movimiento, contacto y fragmentos en arena. |
| Escarabajo blindado | ESCARABAJO | C E | Movimiento y combate de contacto con cuerpo de quitina en la segunda arena. |

El árbol figura en [ciencia.lua](../scripts_modactive/internal/comuna/ciencia.lua). El catálogo distingue tallas, cuerpos, tiempos y materiales de fantasía. Los constructos de bronce heredan las resistencias del coloso. El autómata es el más pequeño de ellos. El bastión es el mayor y su interacción tiene una espera larga. Las dos especies de insectos heredan su anatomía del escarabajo gigante. El ogro conserva su anatomía orgánica. Los costes y frecuencias son provisionales.

## Civilizaciones y límites

| Entidad | Permisos añadidos |
|---|---|
| Reino enano y Comuna | Comparten MOUNTAIN, su equipo tradicional, cuatro objetos y 18 trabajos. Gólem y ariete. |
| Enanos oscuros | Equipo de malla, fusil avanzado, centellas, coloso umbrío y Gatling. |
| Orcos | Equipo pesado y ogro. |
| Hombres rata | Equipo ligero, revólver y autómata. |
| Kobolds de las postas | Equipo de cuero, carabina y bestia. |
| Hombres lagarto | Equipo de malla y escarabajo. |
| Goblins | Conservan su catálogo e incorporan ogro, bestia y bastión. |
| Elfos | Conservan sus arcos y animales. Incorporan el escarabajo. |
| Humanos | Conservan su equipo variado e incorporan carabina, coloso artillero y carro del alba. |

La independencia no crea otra entidad nativa. El reino comparte los permisos del jugador. La investigación controla los sellos de la Academia local. El grupo original de kobolds SKULKING permanece intacto. Los [umbrales del juego](../objects/entity_comuna_fronteras.txt) distinguen el progreso de población, producción y comercio para cada pueblo de frontera. La dificultad de las campañas políticas de Frentes sigue siendo independiente de la configuración de invasiones de DF.

Los permisos de animales de asedio se han leído en nueve entidades. El motor decide la composición de una expedición y si la civilización llega a existir. Los permisos no garantizan la presencia de cada especie. No se crean invasores mediante scripts. Queda por medir frecuencia, composición, número de tropas y selección autónoma del equipo.

## Evidencias y límites de las pruebas

1. Primera arena pequeña en una copia aislada de DF 53.17 y DFHack 53.17-r1. Se cargaron los archivos en las carpetas de datos de esa copia para probarlos. La creación y equipamiento inicial se hicieron con DFHack. Los 14 cuerpos se desplazaron. En el fotograma de simulación 3832 había 967 registros. Se observaron las cuatro clases de proyectil y las 11 interacciones de fragmentos. Esta prueba reveló un problema de orden de carga y dos especies de insecto sin ataques de contacto.
2. Segunda arena con el juego restaurado y la campaña seleccionada desde **Mods**. Se validaron los ataques de contacto de las 14 especies, 11 interacciones, nueve entidades y 18 reacciones. La comprobación nativa de ingredientes aceptó un único sello de los tres para cada receta y el material previsto. Las unidades y objetos de prueba se introdujeron mediante DFHack. Hubo cuatro asignaciones de inventario entre rateros, kobolds y enanos oscuros. Solo se observaron tres clases de proyectil en esta segunda muestra.
3. En la segunda arena se usaron los objetos y operaciones reales del módulo de despertar con sede, descubrimientos, ciudadanía y pertenencia a la fortaleza simulados. Pasaron la emisión y la localización del sello y los diez despertares. Cada corazón se consumió una vez. Los bandos de la arena se fijaron aparte para observar el combate. En el fotograma 291 había 1016 registros y se detectaron acciones de combate de las 14 especies.
4. La invocación directa del método interno de producción rechazó el tipo de argumento. El mod no utiliza ese método. Solo se verificaron los ingredientes y la resolución del producto. **Queda pendiente** que un trabajador complete el encargo en el taller, que los constructos conserven su pertenencia al guardar y volver a cargar, y que una expedición natural seleccione estas unidades. Tampoco se verificaron el instalador ejecutado ni la traducción en marcha. Las capturas son de la interfaz original en inglés, sin Urist, y los nombres propios aparecen en castellano.
5. Tras la carga se retocaron cuatro marcas de corazón y los umbrales de progreso de los pueblos. La comprobación de esos ajustes finales fue estática. Los paquetes conservan Urist y sus licencias.

## Referencias técnicas

El [enumerado de DF 53.17-r1](https://github.com/DFHack/df-structures/blob/53.17-r1/df.building.xml#L1415) contempla tres subtipos de edificio de asedio. Crear un taller personalizado no proporciona un subtipo adicional. La alternativa aplicada usa las [unidades de DFHack](https://docs.dfhack.org/en/stable/docs/dev/Lua%20API.html#dfhack-units), los [permisos de las entidades](https://dwarffortresswiki.org/index.php/Entity_token) y las [interacciones del motor](https://dwarffortresswiki.org/index.php/Interaction_examples). Los archivos de objetos se generan con codificación CP437 y los módulos Lua con UTF-8.
