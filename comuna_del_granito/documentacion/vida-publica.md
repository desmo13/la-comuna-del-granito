# La vida pública de la comuna · 0.14.0

Construye la imprenta obrera y encarga una hoja. El primer número permite convocar el congreso. El archivo, el censo y las facciones se pueden consultar desde el embarque, incluso sin sede. Para esta versión crea un mundo nuevo.

| Desde el juego | Atajo contextual | Comando DFHack |
| --- | --- | --- |
| Imprenta → La Voz | Ctrl+V | `comuna prensa` |
| Imprenta → Congreso | Ctrl+J | `comuna congreso` |
| Ciudadanos → Facciones | Ctrl+F | `comuna facciones` |
| Zona de reunión → Archivo | Ctrl+H | `comuna archivo` |

Las cuatro entradas también están en **Comuna** (Ctrl+L). Las imágenes de esta guía son reconstrucciones a partir de las celdas dibujadas por DFHack en la prueba. El fondo y la tipografía son ilustrativos.

## La Voz del Granito

![Reconstrucción del segundo número y su portada](vista-prensa.png)

Elige a un adulto para dirigir la redacción. Si está ausente o dejas el puesto libre, firma quien imprime la hoja si aparece en el censo. En los demás casos figura la redacción colectiva.

Cada tirada obrera reúne las actas pendientes desde el último número. El edicto real, el llamamiento a testigos y el manifiesto mantienen sus turnos propios. Una orden cancelada o sin producto no crea una edición. Si no hay novedades se publica el número de adultos presentes. Cada noticia enlaza con su fuente.

La línea del comité relega las noticias de conflicto y las identifica como partes oficiales. Con libertad de prensa, las carencias y los conflictos pueden ocupar la portada y se distingue la opinión del redactor. Una redacción centralista destaca el plan y los descubrimientos. Una consejista da preferencia a los talleres y sus demandas. La autonomía sindical y la prioridad de subsistencia cambian el orden de las noticias. La jornada protegida y el derecho de acogida aportan contexto a los artículos correspondientes.

![Reconstrucción del primer ejemplar con libertad de prensa](vista-tribuna.png)

El número conserva la firma, la corriente, la fecha, los titulares y el tratamiento que tuvieron al imprimirse. Las decisiones posteriores no reescriben los ejemplares anteriores.

## Facciones

![Reconstrucción de las agrupaciones de siete adultos](vista-facciones.png)

Los grupos se forman en función de las preferencias del censo. El número entre paréntesis indica el cambio de afiliación desde el día anterior. Al abrir la ficha del grupo verás el programa, el objetivo, el portavoz y los afiliados.

| Facción | Interés principal | Sector preferido |
| --- | --- | --- |
| Consejos Unidos | Autonomía sindical | Industria |
| Bloque de la Forja | Coordinación del suministro | Metalurgia |
| Talleres Libres | Rotación de los cargos | Agricultura |
| Tribuna Social | Libertad de prensa y derechos | Sanidad |
| Liga de la Corona | Tradiciones y culto | Vivienda |
| Pan y Techo | Necesidades materiales | Bebidas |

El hambre, la sed o una satisfacción inferior a 37 pueden movilizar a los apolíticos y a los menos convencidos en Pan y Techo. Al recuperarse el suministro necesitan alcanzar 48 para abandonar el grupo. El resto puede afiliarse por ideología o quedar sin afiliación. Cada adulto conserva su corriente personal.

La influencia depende de los afiliados, su conciencia política y su convicción. La habilidad de liderazgo también cuenta para elegir al portavoz. Si hay empate se conserva el orden por identificador. Los portavoces pueden optar a la secretaría.

## Congreso del partido

![Reconstrucción de la sesión constitutiva del pleno anual](vista-congreso.png)

Convoca una sesión por año del calendario enano. Puedes volver a ella sin perder lo acordado. La convocatoria y las resoluciones quedan en el archivo. Las votaciones usan mayoría simple hasta que se apruebe una constitución. Después se aplican [las reglas del modelo de gobierno](../README.md#constitución-y-leyes), incluido el voto de los consejos, los escaños o la mayoría reforzada cuando corresponda.

- **Candidaturas.** Si la secretaría está vacante, elige una facción y presenta a su portavoz o propone a cualquier adulto. Los afiliados apoyan a los suyos. Fuera del bloque y de sus pactos se ponderan la afinidad ideológica, la convicción y la satisfacción. Tras un rechazo hay que esperar a la siguiente estación.
- **Evaluación.** Registra la satisfacción media y los casos graves de hambre o sed. Después podrás votar la confianza en el titular electo una vez ese año. Los afines y aliados tienen mayor disposición a respaldarlo. Si pierde, cesa el mandato y el titular queda en funciones hasta la siguiente elección. Se conservan las órdenes de trabajo.
- **Reformas y acuerdos.** Tras la independencia se puede abrir el constituyente y, después, la legislatura. Sin un proyecto pendiente puedes pactar con otra facción la presentación de su demanda. Se exige una causa común o suficiente cercanía entre ambas valoraciones del gobierno. La influencia de la primera delegación permite salvar de 20 a 45 puntos de diferencia. El acuerdo orienta el voto sobre ese proyecto y el apoyo electoral mutuo de quienes tienen menos de 75 de convicción. El respaldo electoral dura hasta fin de año si la ley sigue en debate o está vigente. Una retirada o un rechazo lo deja sin efecto.
- **Economía.** El pleno puede votar una vez por año que un objetivo activo reciba prioridad alta. No cambia la cuota. La revisión libre sigue requiriendo el descubrimiento de la Academia.
- **Investigación.** Se puede votar una vez al año para iniciar o reanudar un proyecto elegible con prioridad alta. La escasez favorece las propuestas de abastecimiento. Se mantienen los requisitos de personal, sala, tiempo y muestras.

## Archivo histórico de la república

![Reconstrucción del archivo con sede asignada](vista-archivo.png)

Elige una zona de reunión libre en **Asignar o cambiar la sede**. El distintivo aparece al seleccionarla. La Academia, la Casa de los Sindicatos y las salas dedicadas de la Casa de la Memoria se reservan para sus propias funciones. Se puede liberar la sala sin perder el archivo.

Abre un acta para consultar a sus protagonistas. Las fichas políticas enlazan con el historial individual, incluidas las ediciones firmadas. Los dirigentes y autores de descubrimientos tienen acceso a los homenajes de la Casa de la Memoria. Las personas ausentes conservan sus menciones.

### Procedencia de los hechos

| Hecho | Registro |
| --- | --- |
| Elecciones, constitución, leyes, pactos, mociones y cambios de gobierno | Escrutinio o resolución efectiva del sistema correspondiente |
| Ciencia y plan | Autores acreditados por la Academia, aprobación, balances anuales y cierre del quinquenio |
| Reivindicaciones y huelgas | Apertura, resolución y paros que comunican los consejos |
| Posible accidente laboral | Herida nueva sin atacante ni síndrome tras actividad laboral reciente. Se señala que la causa es incierta |
| Abastecimiento | Inicio y fin del déficit de comida o bebida según el inventario accesible y las necesidades graves |
| Materiales | Una orden automática del plan encuentra una falta de mena, combustible, madera, cuero, plantas o recipientes. No se repite el mismo bloqueo a diario |
| Nacimientos e inmigración | Avisos del juego agrupados por observación diaria. Los nombres de bebés proceden del censo y la fecha de nacimiento |
| Fallecimientos | Un ciudadano desaparece del censo y DFHack confirma su muerte. Se indica la fecha de comprobación |
| Victorias | Batalla concluida en el historial del mundo con una escuadra del asentamiento, su entidad o una figura local en el bando vencedor |

El seguimiento comienza con la primera observación. Puede perder avisos que el juego haya retirado entre recuentos, muertes de unidades ya inaccesibles y combates sin registro de batalla. No se atribuyen automáticamente las victorias del reino a la fortaleza.

### Ampliación

El módulo `archivo.lua` conserva actas numeradas y ediciones en la clave por fortaleza `comuna_del_granito/archivo`. Los artículos apuntan al identificador de su acta. Mantén ese orden de almacenamiento y ordena una copia al consultar. `cronista.lua` lee los cambios del mundo. `facciones.lua` contiene las reglas de afiliación, negociación y votación. `congreso.lua` y `hemeroteca.lua` presentan los menús. Para añadir un tipo de noticia, registra el hecho en su origen, asígnale una categoría de consulta y revisa las preferencias de portada y las pruebas.

[Pruebas realizadas y límites](pruebas-0.14.md)
