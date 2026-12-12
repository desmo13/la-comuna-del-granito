# La Comuna del Granito

Versión 0.9.0 para el modo Fortaleza de Dwarf Fortress 53.17 con DFHack 53.17-r1. Fundas una colonia enana bajo la corona. Los mismos ciudadanos que eligen a la dirección del partido pueden acabar votando por la independencia.

## Instalar y empezar

1. Extrae el ZIP de la versión en la carpeta `mods` de Dwarf Fortress. Si usas **Code → Download ZIP** de GitHub, abre la carpeta del repositorio extraído y copia la subcarpeta `comuna_del_granito` dentro de `mods`. El archivo debe quedar en `Dwarf Fortress\mods\comuna_del_granito\info.txt`.
2. Al crear un **mundo nuevo**, abre **Mods**, activa **La Comuna del Granito** y colócalo después de los módulos del juego base. Embarca con una civilización enana.
3. En el mapa de la fortaleza, pulsa **Comuna** para abrir el libro de actas. Los botones admiten clic y teclado. Para mover u ocultar la barra, abre `gui/overlay` en DFHack y busca `comuna-secretaria.barra`.

| Acceso | Tecla | También aparece en |
| --- | --- | --- |
| Comuna | Ctrl+L | Imprenta obrera |
| Secretaría | Ctrl+E | Órdenes de trabajo y nobles |
| Población | Ctrl+P | Lista de ciudadanos |
| Memoria | Ctrl+O | Zona de reunión libre. Una sala dedicada abre la ficha del homenajeado |
| Reservas | Ctrl+R | Cocina o destilería terminada, órdenes y nobles |

Desde el mapa puedes elegir **Secretaría → Reservas de cocinas y destilerías**. Los talleres se distinguen por nombre, identificador y coordenadas. Al guardar un mínimo vuelves a la lista de recetas. Pulsa Esc para retroceder. Si tienes la barra oculta, abre el lanzador de DFHack con **Ctrl + Mayús + P** y ejecuta `comuna` o `comuna reservas`.

## Estado político de la población

Abre el libro de actas con `comuna` y elige **Estado político de la población**, o ejecuta `comuna politica`. Está disponible desde el embarque. Verás cuántos adultos se identifican con el comunismo consejista, el comunismo centralista, el anarcocomunismo, el socialismo reformista, el monarquismo y el apoliticismo. Elige un nombre para ver su ficha. En fortalezas con más de doce adultos puedes buscar por nombre o corriente.

- **Convicción** mide hasta qué punto una corriente destaca entre las preferencias personales. **Conciencia política** mide la implicación del ciudadano. Alguien puede seguir con atención los asuntos públicos y dudar entre dos corrientes.
- **Satisfacción** expresa cómo valora al gobierno en funciones. De 56 a 100 cuenta como apoyo, de 0 a 44 como descontento y de 45 a 55 como posición intermedia. Las actas muestran los porcentajes sobre el censo adulto presente y la conciencia media en una escala de 0 a 100.
- **La ficha** muestra los valores y rasgos más marcados, el estado de ánimo, las necesidades desatendidas y las señales individuales de hambre y sed graves. También recoge experiencias de la última estación, como dormir sobre piedra, disfrutar de un dormitorio o presenciar una muerte. El último acontecimiento político indica cuánto cambió la satisfacción en aquel momento.

El censo lee los valores personales de Dwarf Fortress y completa los que falten con los de la cultura o la civilización. Las afinidades y los pesos son reglas de la campaña. Una requisa puede agradar a quien valora la autoridad y disgustar a quien prefiere la autonomía. En condiciones estables, la satisfacción recorre la mitad del cambio en siete días, la conciencia en catorce y las afinidades en veintiocho. Los edictos, los resultados electorales y las publicaciones producen reacciones inmediatas. Consultar el libro varias veces el mismo día conserva las cifras.

Los perfiles se guardan por fortaleza y acompañan al ciudadano si se ausenta y regresa. Los menores entran en el censo al alcanzar la edad adulta. Al abrir una campaña anterior con los scripts actualizados se crean las fichas a partir de la situación presente y se conservan el régimen, los mandatos y las votaciones registradas.

**Para actualizar un mundo que ya tenía el mod**, haz una copia de seguridad de la partida. El ZIP actualiza la copia de `mods`. Un mundo anterior puede seguir usando su versión en `data/installed_mods`. Compruébalo con `lua print(dfhack.findScript('comuna'))` en esa fortaleza. Si sigue en una versión antigua, cierra el juego y conserva una copia de esa carpeta. Puedes actualizar los paneles copiando `scripts_modactive` y los PNG `instituciones.png` y `mapa_instituciones.png` de `graphics/images` a sus respectivas rutas en la versión activa. Evita mezclar los atlas de los talleres y la milicia con definiciones anteriores. Para probar todo el arte y el nuevo equilibrio de los objetos, crea un mundo con la versión 0.9.0. Se conservan las claves de guardado y los identificadores. [Cómo carga los scripts DFHack](https://docs.dfhack.org/en/stable/docs/Core.html#scripts-in-installed-mods)

## Secretaría del partido

Abre **Órdenes de trabajo** o **Nobles y administradores** y pulsa **Secretaría** o **Ctrl + E**. También puedes ejecutar `comuna secretario` desde el lanzador de DFHack o entrar por el libro de actas.

Desde el embarque puedes **nombrar un titular provisional**. Si la fortaleza ya tiene gerente, esa persona ocupa la secretaría. Después de imprimir la primera hoja, el **Congreso del partido** puede ratificar al titular o elegir a otra persona por cuatro estaciones. Si la candidatura pierde, el provisional sigue en el cargo. Cuando termina el mandato, el titular que siga disponible queda en funciones. Las órdenes y las reservas pertenecen a la fortaleza y se conservan al cambiar de secretario.

| Control del panel | Qué hace |
|---|---|
| **Pesca** | Introduce dos cifras. Por ejemplo, reanudar por debajo de 15 peces y parar al llegar a 30. DFHack regula la labor de pesca. Necesitas pescadores asignados y acceso al agua. Escribe 0 en la primera casilla para desactivar el control y ajustar la labor a mano. |
| **Ordeño** | Pulsa para activar o pausar los trabajos. Hace falta un animal apto, un taller de granjero y un cubo vacío. Puedes activar el ordeño aunque ya uses la esquila de DFHack. |
| **Cubos y barriles vacíos** | Elige un mínimo para cada recipiente. Por ejemplo, 3 cubos y 5 barriles. Cada orden revisa a diario las existencias de la fortaleza y puede encargar una unidad de madera en la carpintería si hay troncos. El 0 desactiva esa reserva. |
| **Órdenes manuales** | Abre el gestor habitual para encargar cualquier trabajo, ajustar su cantidad o darle prioridad. La secretaría conserva la responsabilidad de validar las órdenes y necesita despacho cuando el juego lo exige. |

## Comisión Estatal de Planificación

Tras proclamar la independencia, abre **Secretaría del partido → Comisión Estatal de Planificación**. También puedes entrar desde el libro de actas o con `comuna plan`. Una fortaleza que ya era independiente puede preparar su primer plan al actualizar los scripts.

1. Consulta las existencias antes de redactar el borrador. En **Elaborar un plan quinquenal**, fija una meta total y una prioridad baja, media o alta para cada sector. Una meta de cero permite seguir la producción sin exigir una cuota.
2. Aprueba el borrador. Empiezan cinco ejercicios de 336 días completos. Por ejemplo, una meta de 50 tandas de bebida tiene hitos acumulados de 10, 20, 30, 40 y 50. Las prioridades ponderan la evaluación y dan preferencia al sector al repartir trabajo. Las metas y prioridades quedan fijadas al aprobarlas.
3. Entra en cada sector para activar o desactivar sus encargos automáticos. Cada día la comisión comprueba el avance, los talleres y las órdenes. Cede el turno a las reservas activas, las órdenes manuales y los trabajos pendientes de ese sector. Puede encargar tandas finitas en talleres distintos a la vez. Ante un taller compartido atiende primero la prioridad más alta y, a igual prioridad, el sector más rezagado. Una orden ya emitida sigue disponible en el gestor habitual.

| Sector | Qué suma una unidad de producción | Encargo opcional |
|---|---|---|
| Agricultura y alimentación | Una cosecha, captura de pesca o tanda alimentaria terminada, incluida la cocina | Comida sencilla |
| Producción de bebidas | Una tanda que produce bebida | Bebida de plantas |
| Minería | Una excavación o extracción de arena o arcilla | Recogida de arcilla en una zona designada |
| Metalurgia | Una fundición o trabajo de metal, como fabricar un yunque | Fundición de una mena disponible |
| Industria y artesanía | Una tanda de manufactura, decoración o artesanía | Barril de madera |
| Construcción y vivienda | Una construcción o instalación terminada, o una cama fabricada | Cama de madera |
| Sanidad | Un acto clínico o una tanda de férulas, muletas o bancos de tracción | Férula de madera |
| Producción militar | Una tanda de armas, armadura, munición u otro equipo militar | Carcaj de cuero |

El panel cuenta los trabajos que DFHack comunica como terminados desde la aprobación, incluidos los que encargues a mano. Una tanda de cerveza suma un trabajo aunque produzca varias raciones. Las compras y el consumo aparecen en las existencias. La cocina y la destilería usan los mismos requisitos de ingredientes y recipientes que las reservas de los talleres.

**Balance anual.** El acta conserva la producción del ejercicio, el acumulado frente al hito y las existencias de la última observación. Cada sector puede aportar hasta el 100 % de su peso al balance. Un día cuenta como escasez si hay menos de una ración de alimento o bebida por ciudadano, o si alguien sufre hambre o sed graves. Si ocurre durante al menos una cuarta parte de los días observados, el resultado es **Crisis de abastecimiento**, incluso con toda la producción industrial cumplida. La ficha de cada adulto recoge cómo influyó el balance en su satisfacción según su corriente, su profesión y sus necesidades.

**Cierre del quinquenio.** El quinto aniversario archiva los cinco balances, los días con escasez, los totales y el informe final. Puedes consultarlos en **Historial de planes anteriores** y aprobar otro plan. Las actas indican cuántos días se observaron cuando la fortaleza estuvo retirada o los scripts permanecieron inactivos.

## Casa de la Memoria

1. Abre **Casa de la Memoria** en el libro de actas o ejecuta `comuna memoria` en DFHack. Elige un dirigente actual o anterior de tu fortaleza. El archivo incluye a los provisionales y recupera nombramientos que ya figuren en la historia local.
2. Pulsa **Encargar una estatua de piedra**. Un taller de cantería necesita piedra y un trabajador disponible. Puedes consultar o cancelar el encargo en las órdenes de trabajo. Mientras esté pendiente, la ficha te lo indica. Cuando termine podrás encargar otra copia.
3. Dibuja una **zona de reunión** en la sala que quieres dedicar. Desde la ficha del dirigente, pulsa **Dedicar una sala a este dirigente**, elige la zona y confirma su nuevo nombre. Solo aparecen zonas libres de otra institución. La sala puede dedicarse mientras el cantero trabaja.
4. Cuando la estatua esté tallada, constrúyela como mobiliario dentro de esa zona. En la selección de objetos puedes consultar a quién representa. La ficha de la Casa de la Memoria muestra el nombre de la sala, el año de la dedicatoria y **Retrato instalado en la sala** cuando encuentra allí una estatua del dirigente elegido.

La Casa funciona como espacio de reunión de la fortaleza. Puedes dedicar varias salas y consultar a un secretario después de que termine su mandato. Para volver a dedicar una sala, elígela desde la ficha del nuevo homenajeado y confirma el cambio.

## Jugar la primera campaña

- **Construye la imprenta obrera** con un tronco y un mecanismo. Para sacar un número de *La Voz del Granito*, añade el trabajo **imprimir una hoja para la colonia**. Consume una hoja de papel, papiro o pergamino, produce una hoja impresa y cuenta una tirada. Conviene preparar varias hojas. Puedes fabricar papel con plantas aptas para papel, un molino y una prensa de tornillo.
- **Elige la secretaría del partido.** Tras el primer número, abre **Congreso del partido**. Junto al nombre de cada candidato aparece su corriente. La candidatura vota a favor de sí misma. Los demás ponderan su afinidad con esa corriente, su propia convicción y su satisfacción con el titular. Hace falta más de la mitad de los votos. Si pierde, se admite otra candidatura la estación siguiente. El mandato dura cuatro estaciones y queda vacante si su titular deja de estar disponible.
- **Firma un manifiesto de autogobierno.** La secretaría puede encargar uno por mandato. Ordena imprimir una hoja. Los edictos reales comprometidos y los llamamientos a testigos pendientes salen primero. El manifiesto publicado aumenta el apoyo al autogobierno mientras dure el mandato.
- **Investiga la desaparición de las actas** tras el primer número. En `comuna`, abre **Expediente: Las actas desaparecidas**. Puedes confiar el caso a la policía secreta, elegir un ciudadano adulto por su nombre y leer su informe tres días después. Si el agente deja de estar disponible, la asamblea puede nombrar a otro. También puedes reservar la próxima tirada libre para pedir testigos. Ordena imprimir otra hoja para publicar la circular. Un edicto real ya comprometido conserva la prioridad.
- **Decide cómo informar al pueblo.** Un informe reservado puede agradar a quien valora el poder y la ley. El llamamiento público puede ganar apoyo entre quienes valoran la cooperación y la equidad. El expediente se conserva en las actas y puedes celebrar la votación aunque la investigación siga abierta.
- **Responde al edicto de invierno** desde `comuna`. El rey quiere utilizar la imprenta para publicar su orden de requisar cerveza. Si aceptas, la siguiente tirada será para la corona. Si rechazas, el comité conserva la prensa y gana apoyo. La disputa afecta al uso de la imprenta. El inventario de bebida se gestiona por los medios habituales del juego.
- **Convoca la asamblea** después de resolver el edicto y publicar al menos un número obrero. Votan los ciudadanos adultos presentes. Cada papeleta combina la postura de su corriente ante la independencia, la convicción personal, la satisfacción con el gobierno colonial y el manifiesto vigente. Puedes consultar la intención de voto antes de decidir.
- **Obtén mayoría absoluta** para proclamar la comuna. Un empate mantiene la colonia en el reino. Tras una derrota puedes volver a imprimir y convocar otra votación la estación siguiente. Mientras sigas bajo la corona, cada invierno podrá llegar otro edicto cuando hayas resuelto el anterior.
- **Consulta el acta al volver a cargar**. El régimen local, las decisiones, el último escrutinio y las tiradas se guardan por fortaleza. Al independizarte, la imprenta vuelve a ser de uso local y dejan de llegar edictos.

## Mantener reservas de comida y bebida

Selecciona una cocina o destilería terminada y pulsa **Reservas** o **Ctrl + R**. Si prefieres usar el lanzador de DFHack, selecciona el taller y ejecuta `comuna-reservas`. Puedes empezar desde el primer día de la colonia. Cada receta conserva su propio ajuste por taller y fortaleza.

- **Cocina.** Elige comida sencilla (dos ingredientes), elaborada (tres) o suntuosa (cuatro). El mínimo cuenta todos los platos preparados disponibles en la fortaleza. Por ejemplo, con **comida sencilla** y **30**, al bajar a 29 el gestor puede encargar una tanda de comida sencilla. Si activas varias recetas de cocina, cada una compara su mínimo con el mismo total.
- **Destilería.** El vino enano de casco regordete, la cerveza enana de trigo cavernario y la hidromiel tienen contadores separados. Si pides mantener 50 de vino, la cerveza almacenada no cubre esa reserva. Las opciones genéricas **Bebida de plantas** y **Bebida de fruta** toman como referencia toda la bebida disponible.
- **Cambiar o parar.** Vuelve a abrir la receta para cambiar su mínimo. Introduce **0** para desactivarla. Una tanda que ya haya comenzado puede terminar. Puedes seguir dando trabajos manuales y consultar las órdenes de reserva en el gestor habitual.

El juego revisa las condiciones cada día y encarga una tanda por orden cuando hay ingredientes y se está por debajo del mínimo. Para elaborar bebidas hace falta además un barril o una vasija de almacenamiento vacíos. Ten un secretario que pueda validar las órdenes y un enano disponible para trabajar en el taller. Para probar todas las recetas, crea un mundo con la versión 0.9.0 activa.

## Equipar a la milicia

Construye el **Arsenal de la milicia** con dos bloques y un mecanismo. En su lista de trabajos puedes encargar un **fusil de cerrojo** o un lote de **15 cartuchos de la milicia**. Asigna el fusil como arma a distancia en el uniforme de una escuadra, prepara munición, carcajes y un campo de tiro. El mod usa la habilidad de ballesta y la recarga del sistema de tiro de Dwarf Fortress. El fusil admite la clase de munición de la milicia.

## Alcance de la versión

La independencia pertenece a la campaña. La civilización de origen sigue gestionando las relaciones del mapa mundial, las caravanas y la migración. El agente pertenece a la campaña y la secretaría ocupa el puesto de producción del juego. La interfaz propia, los nombres de los objetos, las acciones y esta guía están en castellano. El idioma de los menús generales depende de tu instalación del juego y de DFHack.

La imprenta y el arsenal tienen imágenes propias de obra y taller terminado. También se han renovado la hoja impresa, el fusil, los cartuchos y los distintivos de las instituciones. [Muestrario, guía gráfica y equilibrio de la milicia](documentacion/arte-y-equilibrio.md)
