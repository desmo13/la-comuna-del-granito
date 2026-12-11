# La Comuna del Granito

Versión 0.6.0 para el modo Fortaleza de Dwarf Fortress 53.17 con DFHack 53.17-r1. Fundas una colonia enana bajo la corona. Los mismos ciudadanos que eligen a la dirección del partido pueden acabar votando por la independencia.

## Instalar y empezar

1. Extrae el ZIP de la versión en la carpeta `mods` de Dwarf Fortress. Si usas **Code → Download ZIP** de GitHub, abre la carpeta del repositorio extraído y copia la subcarpeta `comuna_del_granito` dentro de `mods`. El archivo debe quedar en `Dwarf Fortress\mods\comuna_del_granito\info.txt`.
2. Al crear un **mundo nuevo**, abre **Mods**, activa **La Comuna del Granito** y colócalo después de los módulos del juego base. Embarca con una civilización enana.
3. En la fortaleza, abre el lanzador de DFHack con **Ctrl + Mayús + P**, escribe `comuna` y pulsa Entrar. El libro de actas muestra el estado de la colonia y las decisiones disponibles.

## Secretaría del partido

Abre **Órdenes de trabajo** o **Nobles y administradores** y pulsa **Secretaría** o **Ctrl + G**. También puedes ejecutar `comuna secretario` desde el lanzador de DFHack o entrar por el libro de actas.

Desde el embarque puedes **nombrar un titular provisional**. Si la fortaleza ya tiene gerente, esa persona ocupa la secretaría. Después de imprimir la primera hoja, el **Congreso del partido** puede ratificar al titular o elegir a otra persona por cuatro estaciones. Si la candidatura pierde, el provisional sigue en el cargo. Cuando termina el mandato, el titular que siga disponible queda en funciones. Las órdenes y las reservas pertenecen a la fortaleza y se conservan al cambiar de secretario.

| Control del panel | Qué hace |
|---|---|
| **Pesca** | Introduce dos cifras. Por ejemplo, reanudar por debajo de 15 peces y parar al llegar a 30. DFHack regula la labor de pesca. Necesitas pescadores asignados y acceso al agua. Escribe 0 en la primera casilla para desactivar el control y ajustar la labor a mano. |
| **Ordeño** | Pulsa para activar o pausar los trabajos. Hace falta un animal apto, un taller de granjero y un cubo vacío. Puedes activar el ordeño aunque ya uses la esquila de DFHack. |
| **Cubos y barriles vacíos** | Elige un mínimo para cada recipiente. Por ejemplo, 3 cubos y 5 barriles. Cada orden revisa a diario las existencias de la fortaleza y puede encargar una unidad de madera en la carpintería si hay troncos. El 0 desactiva esa reserva. |
| **Órdenes manuales** | Abre el gestor habitual para encargar cualquier trabajo, ajustar su cantidad o darle prioridad. La secretaría conserva la responsabilidad de validar las órdenes y necesita despacho cuando el juego lo exige. |

## Casa de la Memoria

1. Abre **Casa de la Memoria** en el libro de actas o ejecuta `comuna memoria` en DFHack. Elige un dirigente actual o anterior de tu fortaleza. El archivo incluye a los provisionales y recupera nombramientos que ya figuren en la historia local.
2. Pulsa **Encargar una estatua de piedra**. Un taller de cantería necesita piedra y un trabajador disponible. Puedes consultar o cancelar el encargo en las órdenes de trabajo. Mientras esté pendiente, la ficha te lo indica. Cuando termine podrás encargar otra copia.
3. Dibuja una **zona de reunión** en la sala que quieres dedicar. Desde la ficha del dirigente, pulsa **Dedicar una sala a este dirigente**, elige la zona y confirma su nuevo nombre. Solo aparecen zonas libres de otra institución. La sala puede dedicarse mientras el cantero trabaja.
4. Cuando la estatua esté tallada, constrúyela como mobiliario dentro de esa zona. En la selección de objetos puedes consultar a quién representa. La ficha de la Casa de la Memoria muestra el nombre de la sala, el año de la dedicatoria y **Retrato instalado en la sala** cuando encuentra allí una estatua del dirigente elegido.

La Casa funciona como espacio de reunión de la fortaleza. Puedes dedicar varias salas y consultar a un secretario después de que termine su mandato. Para volver a dedicar una sala, elígela desde la ficha del nuevo homenajeado y confirma el cambio.

## Jugar la primera campaña

- **Construye la imprenta obrera** con un tronco y un mecanismo. Para sacar un número de *La Voz del Granito*, añade el trabajo **imprimir una hoja para la colonia**. Consume una hoja de papel, papiro o pergamino, produce una hoja impresa y cuenta una tirada. Conviene preparar varias hojas. Puedes fabricar papel con plantas aptas para papel, un molino y una prensa de tornillo.
- **Elige la secretaría del partido.** Tras el primer número, abre **Congreso del partido** y presenta a un ciudadano adulto. La candidatura vota a favor de sí misma. Los demás adultos la apoyan según lo cerca que estén sus valores de cooperación y tradición de los de la persona propuesta. Hace falta más de la mitad de los votos. Si pierde, se admite otra candidatura la estación siguiente. El mandato dura cuatro estaciones y queda vacante si su titular deja de estar disponible.
- **Firma un manifiesto de autogobierno.** La secretaría puede encargar uno por mandato. Ordena imprimir una hoja. Los edictos reales comprometidos y los llamamientos a testigos pendientes salen primero. El manifiesto publicado aumenta el apoyo al autogobierno mientras dure el mandato.
- **Investiga la desaparición de las actas** tras el primer número. En `comuna`, abre **Expediente: Las actas desaparecidas**. Puedes confiar el caso a la policía secreta, elegir un ciudadano adulto por su nombre y leer su informe tres días después. Si el agente deja de estar disponible, la asamblea puede nombrar a otro. También puedes reservar la próxima tirada libre para pedir testigos. Ordena imprimir otra hoja para publicar la circular. Un edicto real ya comprometido conserva la prioridad.
- **Decide qué tipo de apoyo buscas.** El informe reservado convence a parte de quienes dan más peso a la tradición. El llamamiento público favorece a quienes valoran tanto o más la cooperación. El expediente se conserva en las actas y puedes celebrar la votación aunque la investigación siga abierta.
- **Responde al edicto de invierno** desde `comuna`. El rey quiere utilizar la imprenta para publicar su orden de requisar cerveza. Si aceptas, la siguiente tirada será para la corona. Si rechazas, el comité conserva la prensa y gana apoyo. La disputa afecta al uso de la imprenta. El inventario de bebida se gestiona por los medios habituales del juego.
- **Convoca la asamblea** después de resolver el edicto y publicar al menos un número obrero. Votan los ciudadanos adultos presentes que devuelve el censo de DFHack. El recuento tiene en cuenta sus valores de cooperación y tradición, la postura personal que les asigna el mod y las ediciones del periódico. Puedes consultar la intención de voto antes de decidir.
- **Obtén mayoría absoluta** para proclamar la comuna. Un empate mantiene la colonia en el reino. Tras una derrota puedes volver a imprimir y convocar otra votación la estación siguiente. Mientras sigas bajo la corona, cada invierno podrá llegar otro edicto cuando hayas resuelto el anterior.
- **Consulta el acta al volver a cargar**. El régimen local, las decisiones, el último escrutinio y las tiradas se guardan por fortaleza. Al independizarte, la imprenta vuelve a ser de uso local y dejan de llegar edictos.

## Mantener reservas de comida y bebida

Selecciona una cocina o destilería terminada y pulsa **Reservas** o **Ctrl + R**. Si prefieres usar el lanzador de DFHack, selecciona el taller y ejecuta `comuna-reservas`. Puedes empezar desde el primer día de la colonia. Cada receta conserva su propio ajuste por taller y fortaleza.

- **Cocina.** Elige comida sencilla (dos ingredientes), elaborada (tres) o suntuosa (cuatro). El mínimo cuenta todos los platos preparados disponibles en la fortaleza. Por ejemplo, con **comida sencilla** y **30**, al bajar a 29 el gestor puede encargar una tanda de comida sencilla. Si activas varias recetas de cocina, cada una compara su mínimo con el mismo total.
- **Destilería.** El vino enano de casco regordete, la cerveza enana de trigo cavernario y la hidromiel tienen contadores separados. Si pides mantener 50 de vino, la cerveza almacenada no cubre esa reserva. Las opciones genéricas **Bebida de plantas** y **Bebida de fruta** toman como referencia toda la bebida disponible.
- **Cambiar o parar.** Vuelve a abrir la receta para cambiar su mínimo. Introduce **0** para desactivarla. Una tanda que ya haya comenzado puede terminar. Puedes seguir dando trabajos manuales y consultar las órdenes de reserva en el gestor habitual.

El juego revisa las condiciones cada día y encarga una tanda por orden cuando hay ingredientes y se está por debajo del mínimo. Para elaborar bebidas hace falta además un barril o una vasija de almacenamiento vacíos. Ten un secretario que pueda validar las órdenes y un enano disponible para trabajar en el taller. Para probar todas las recetas, crea un mundo con la versión 0.6.0 activa.

## Equipar a la milicia

Construye el **Arsenal de la milicia** con dos bloques y un mecanismo. En su lista de trabajos puedes encargar un **fusil de cerrojo** o un lote de **15 cartuchos de la milicia**. Asigna el fusil como arma a distancia en el uniforme de una escuadra, prepara munición, carcajes y un campo de tiro. El mod usa la habilidad de ballesta y la recarga del sistema de tiro de Dwarf Fortress. El fusil admite la clase de munición de la milicia.

## Alcance de la versión

La independencia pertenece a la campaña. La civilización de origen sigue gestionando las relaciones del mapa mundial, las caravanas y la migración. El agente pertenece a la campaña y la secretaría ocupa el puesto de producción del juego. La interfaz propia, los nombres de los objetos, las acciones y esta guía están en castellano. El idioma de los menús generales depende de tu instalación del juego y de DFHack.

El arsenal, el fusil y los cartuchos tienen gráficos propios. La imprenta y las hojas usan referencias a gráficos de tu instalación del juego.
