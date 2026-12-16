# La Comuna del Granito

**[Equilibrio y pruebas de la 0.19.3](documentacion/equilibrio-193.md)** · [Arte y verificación](documentacion/renovacion.md) · [Arsenal, alcance y comprobaciones pendientes](documentacion/yunque.md)

Versión 0.19.3 para el modo Fortaleza de Dwarf Fortress 53.17 con DFHack 53.17-r1. Fundas una colonia enana bajo la corona. Los mismos ciudadanos que eligen a la dirección del partido pueden acabar votando por la independencia.

## Fronteras y socorro

En **Defensa → Frentes** consulta las especies de tu mundo y elige una dificultad. En la Academia, descubre **Censo de almacenes** y abre la cuarta rama. Construye el puesto de socorro y designa responsables en **Intendencia**. [Guía de la 0.19.0 y pruebas realizadas](documentacion/fronteras.md).

## Comisariado de Defensa

En **Comuna → Gobierno** abre **Comisariado de Defensa**. Consulta los frentes, la preparación de tus escuadras, los encargos de Intendencia, los refugios y los historiales. También puedes ejecutar `comuna defensa`. [Guía, diferencias entre DF y la simulación y pruebas](documentacion/defensa.md).

## Tribunal Popular y Comisión de Control Obrero

Tras la independencia y la constitución, abre **Gobierno** en el libro de actas. [Guía de justicia, administración y crisis](documentacion/justicia.md) · [Pruebas y límites](documentacion/pruebas-0.16.md)

## Instalar y empezar

1. Usa el instalador de la versión 0.19.2 o extrae el ZIP en una carpeta temporal y copia solo `comuna_del_granito` dentro de `mods`. Para instalar Urist, sigue la guía INSTALACION.md incluida en el paquete. Si usas **Code → Download ZIP** de GitHub, abre la carpeta del repositorio extraído y copia la subcarpeta `comuna_del_granito` dentro de `mods`. El archivo debe quedar en `Dwarf Fortress\mods\comuna_del_granito\info.txt`.
2. Al crear un **mundo nuevo**, abre **Mods**, activa **La Comuna del Granito** y colócalo después de los módulos del juego base. Embarca con una civilización enana.
3. En el mapa de la fortaleza, pulsa **Comuna** para abrir el libro de actas. Los botones admiten clic y teclado. Para mover u ocultar la barra, abre `gui/overlay` en DFHack y busca `comuna-secretaria.barra`. Si la barra coincide con los avisos de `gui/notify`, se apartará mientras estén visibles y después volverá a la posición elegida. Los mensajes emergentes del juego tienen prioridad sobre la barra y sus atajos.

| Acceso | Tecla | También aparece en |
| --- | --- | --- |
| Tribunal | Ctrl+T | Justicia y residentes |
| Control | Ctrl+A | Justicia, administración y órdenes de trabajo |
| Administración | Ctrl+Q | Administración y órdenes de trabajo |
| Exteriores | Ctrl+D | Zona de reunión libre, depósito y comercio |
| Comercio | Ctrl+M | Depósito, comercio, órdenes y nobles |
| Acogida | Ctrl+N | Residentes |
| Comuna | Ctrl+L | Imprenta obrera |
| La Voz | Ctrl+V | Imprenta obrera |
| Congreso | Ctrl+J | Imprenta obrera |
| Facciones | Ctrl+F | Ciudadanos |
| Archivo | Ctrl+H | Zona de reunión libre |
| Academia | Ctrl+G | Mapa y zona de reunión libre |
| Secretaría | Ctrl+E | Órdenes de trabajo y nobles |
| Población | Ctrl+P | Lista de ciudadanos |
| Memoria | Ctrl+O | Zona de reunión libre. Una sala dedicada abre la ficha del homenajeado |
| Reservas | Ctrl+R | Cocina o destilador terminado, órdenes y nobles |
| Sindicatos | Ctrl+Y | Ciudadanos y zonas de reunión libres |
| Fundición automática | Ctrl+U | Horno de fundición normal o de magma |
| Leyes | Ctrl+I | Órdenes de trabajo y nobles |
| Bienestar | Ctrl+B | Lista de ciudadanos |
| Producción automática | Ctrl+X | Taller de agricultor, telar o sastrería |

Desde el mapa puedes elegir **Secretaría → Reservas de cocinas y destiladores**. Los talleres se distinguen por nombre, identificador y coordenadas. Al guardar un mínimo vuelves a la lista de recetas. Pulsa Esc para retroceder. Si tienes la barra oculta, abre el lanzador de DFHack con **Ctrl + Mayús + P** y ejecuta `comuna` o `comuna reservas`.

## Comisariado de Asuntos Exteriores

Entra por **Ctrl+L → Exterior**. Abre una civilización o uno de sus asentamientos, negocia un acuerdo y revisa la pestaña **Comercio**. Activa solo las categorías que quieras enviar. En **Acogida** puedes atender solicitudes de asilo y conceder ciudadanía municipal. Revisa **Crisis** antes de que venza el plazo de 14 días. Las relaciones internacionales se simulan sobre contactos reales.

[Guía de relaciones, reservas y ciudadanía](documentacion/exteriores.md) · [Pruebas y límites de la versión 0.15.0](documentacion/pruebas-0.15.md)

## Vida pública

Tras imprimir la primera hoja, convoca el congreso anual. En **Facciones** puedes leer los programas y presentar portavoces. Desde la imprenta, abre **La Voz** para designar a quien escribe y leer los ejemplares anteriores. El **Archivo** permite recorrer las actas por tema, consultar las personas implicadas y asignar una sede.

[Guía de facciones, prensa, congreso y archivo](documentacion/vida-publica.md) · [Pruebas y límites de la versión 0.14.0](documentacion/pruebas-0.14.md)

## Academia de Ciencias

Abre **Academia** (Ctrl+G) o ejecuta `comuna academia`. Elige una zona de reunión libre con mesa, designa investigadores y selecciona un proyecto. Prueba primero **Conservación de cosechas** y encarga el barril de muestra. La Academia cuenta con quince tecnologías, cinco ramas y tres recetas de conjunto. Crea un mundo nuevo para esta versión. Los registros de investigación anteriores no se migran.

[Catálogo y cuatro vistas reconstruidas](documentacion/academia.md) · [Pruebas y lista de comprobación visual](documentacion/pruebas-0.13.md)

## Constitución y leyes

Tras proclamar la independencia, abre **Comuna → Convocar el congreso constituyente** o ejecuta `comuna leyes`. Revisa las reglas de un modelo y confirma la convocatoria. Cada ciudadano adulto presente emite un voto. Los apolíticos y quienes tienen menos de 25 puntos de convicción siguen tu propuesta. Los monárquicos convencidos prefieren el modelo centralizado. Las demás corrientes respaldan su modelo afín. Gana la opción más votada. Tu propuesta desempata si está entre las primeras. La constitución es definitiva en esta campaña.

| Gobierno | Mandato siguiente | Debate público | Regla para aprobar o derogar |
| --- | --- | --- | --- |
| República de consejos obreros | 4 estaciones | 7 días | Mayoría ciudadana y mayoría de consejos con votantes. Cuando no hay consejos basta la primera. |
| República socialista centralizada | 6 estaciones | 3 días | Mayoría ponderada. La secretaría electa presente añade un voto por cada cinco votantes. |
| Comuna libertaria y autogestionada | 2 estaciones | 10 días | Al menos el 60 % del voto directo. |
| República socialista parlamentaria | 4 estaciones | 5 días | Mayoría de escaños. Cada corriente dispone de tantos escaños como votantes y decide en bloque por mayoría interna. |

Abre **Leyes** y selecciona una ley para ver su efecto. Presenta un solo proyecto a la vez. Abre la tribuna pública para convencer a los indecisos o convoca una audiencia sindical de dos días adicionales para centrar el debate en los afiliados. La previsión cambia con los ciudadanos presentes, su convicción, el sector, las reivindicaciones pendientes y las condiciones de vida. En caso de empate interno de un sindicato decide el voto de su representante. Consulta las posturas y vuelve al terminar el plazo para **Celebrar la votación**. Puedes retirar el proyecto antes de votar.

| Ley | Efecto al entrar en vigor |
| --- | --- |
| Jornada protegida | Concede dos días de descanso por estrés grave. |
| Libertad de culto | Da un día libre para rezar o meditar cuando la necesidad es acuciante. Cada enano conserva sus creencias y decide cómo usar su tiempo. |
| Parque colectivo de vivienda | Pone los dormitorios disponibles bajo reparto común y activa las mejoras de viviendas gestionadas. Respeta las asignaciones particulares. |
| Autonomía sindical | Acorta las elecciones de 84 a 42 días y permite negociar 28 días incluso con baja satisfacción. |
| Prioridad de subsistencia | Si faltan raciones o bebidas para la población o hay hambre o sed graves, el plan aplaza nuevos encargos automáticos salvo alimentación, bebidas y sanidad. Las órdenes existentes siguen su curso. |
| Mandatos breves | Limita a dos estaciones los siguientes mandatos de la secretaría. |
| Servicio voluntario y licencia civil | Deja en manos del jugador los encargos militares del plan y concede un día de licencia civil a los miembros de escuadras fuera de servicio. Se conservan las escuadras y sus horarios. |
| Derecho de acogida | Da prioridad para un dormitorio a los recién llegados sin vivienda durante los primeros 84 días registrados. Funciona incluso con el reparto general desactivado. |
| Libertad de prensa | Cada hoja impresa durante el debate anticipa la votación dos días, como máximo hasta hoy. Una investigación abierta pasa al llamamiento público a testigos. |

La afinidad con la constitución influye en la satisfacción con el gobierno. Cada votación afecta más a quienes tienen convicciones fuertes. **Constitución y actas legislativas** conserva el reparto de votos fundacionales y los resultados. Para derogar, elige una ley vigente y sigue el mismo procedimiento. Al derogarla se recuperan los ajustes voluntarios del comisariado. Se respetan los permisos concedidos, las habitaciones asignadas y los mandatos en curso.

## Comisariado de Bienestar Social

Disponible desde el embarque en **Ciudadanos → Bienestar**, la secretaría, el libro de actas o `comuna bienestar`. El censo diario incluye ciudadanos presentes con alma, salvo bebés. Filtra por falta de dormitorio, estrés, ropa o permisos. La ficha muestra las necesidades ordenadas por enfoque y marca las que llegan a −1000 o menos. La asignación de viviendas, las mejoras, los descansos automáticos y la reposición general empiezan desactivados.

- **Vivienda.** Crea una zona de dormitorio activa con cama terminada. Los cónyuges pueden compartirla. Para reservar una habitación libre, ponle nombre. Quedan fuera del reparto las ubicaciones públicas, las zonas militares y las habitaciones con dueño o propietario retenido. El reparto atiende a adultos sin dormitorio antes de mejorar alojamientos. Entre iguales tiene preferencia quien más estrés sufre. Las mejoras solo cambian asignaciones anteriores del comisariado y buscan la habitación libre de menor tamaño y equipamiento que supere a la actual.
- **Permisos.** El sistema limita temporalmente las labores civiles y mantiene las de asistencia sanitaria. Respeta a quienes están de servicio. Los permisos automáticos comparten una espera de siete días desde su inicio. Las labores se restauran al vencer el plazo o desde la ficha. Para evitar que un minero suelte el pico durante la excavación, el comisariado aplaza el permiso si sigue en una tarea con herramienta como excavar o talar. La revisión automática lo reevalúa al día siguiente. Un permiso manual aplazado debe pedirse de nuevo. Al reincorporarse puede ser necesario volver a recoger la herramienta.
- **Indicadores.** La cobertura de vivienda mide la proporción con dormitorio. La satisfacción material se estima a partir de la categoría de estrés del juego, de 0 a 6. La cobertura básica cuenta por separado ausencia de hambre grave, ausencia de sed grave y vestuario suficiente. Bienestar es la media de los indicadores de vivienda, satisfacción y cobertura básica. La desigualdad se calcula con el índice de Gini del confort individual, expresado de 0 a 100. Cada hogar aporta un punto por casilla y dos por mueble terminado, y cada ciudadano suma hasta cuatro puntos por su vestuario básico. Un índice de 0 expresa igualdad, incluso si todos carecen de lo mismo.

## Producción textil automática

Selecciona un taller de agricultor, un telar o una sastrería y pulsa **Producción automática** o ejecuta `comuna textil`. Cada taller puede estar activo, inactivo o seguir el ajuste general del comisariado. Ajusta la reserva adicional de cada etapa entre 0 y 999. Se comparte entre talleres de la misma etapa. En confección se aplica por separado a camisas, pantalones y pares de zapatos.

El comisariado busca una prenda de torso, una de piernas y dos zapatos útiles por ciudadano. El desgaste de nivel 2 o superior deja de contar para la cobertura. Se descuentan las prendas libres aptas para la civilización. El déficit determina cuánta tela hace falta y, después, cuánto hilo. Se procesan plantas textiles o se hila lana, se tejen madejas completas de fibra vegetal, lana o seda y se confeccionan las prendas más necesarias. Hace falta un responsable que valide las órdenes y trabajadores disponibles. Los ciudadanos se cambian de ropa mediante el sistema normal del juego.

La revisión diaria respeta materiales prohibidos, ocupados o en propiedad y evita duplicar trabajos u órdenes del mismo tipo en toda la fortaleza. Una orden manual suspendida del mismo tipo también puede frenar la automatización. El panel muestra las existencias, la demanda y el último motivo de espera. Las tandas terminadas cuentan para industria y artesanía en el quinquenio.

## Carga de partidas

Abre **Continuar** y pasa el ratón sobre una fila. En la selección de mundos se muestra el archivo más reciente del mundo. En la lista de partidas se consulta cada guardado por separado. Sin puntero se muestra la primera fila visible. El nombre de la carpeta identifica el archivo consultado.

La fecha de guardado corresponde a la modificación de `world.sav` en la hora local del equipo. Copiar o restaurar el archivo puede cambiarla. La sesión registra cuándo se jugó en ese equipo, aunque se saliera sin guardar. Si falta el registro, el panel lo indica y calcula el tiempo desde el guardado. La versión solo se muestra si la Comuna estaba activa en la sesión registrada.

DFHack carga `scripts_modinstalled/comuna-carga.lua` incluso en la pantalla de título. El historial local se guarda en `dfhack-config/mods/comuna_del_granito/sesiones.json`, separado por mundo y carpeta. Se actualiza al entrar al mapa, periódicamente durante la simulación y al salir. No viaja con el ZIP ni se escribe en la partida. Se puede desactivar el recuadro en `gui/overlay` buscando `comuna-carga.fechas`.

## Casa de los Sindicatos

Entra desde **Comuna**, **Secretaría**, la lista de ciudadanos o una zona de reunión. También puedes ejecutar `comuna sindicatos`. En **Establecer la sede sindical** puedes elegir una zona libre, trasladarla o retirarla. Al seleccionar la zona se dibuja su insignia. Una sede retirada recupera su antiguo nombre si el jugador no lo ha cambiado. Los templos, las tabernas y las salas dedicadas permanecen separados.

Los consejos representan a mineros, metalúrgicos, agricultores, artesanos, constructores, transportistas, sanitarios y milicia. El censo diario combina la profesión y el trabajo observado en los últimos siete días. Un acarreo ocasional conserva la profesión especializada. El servicio militar tiene precedencia. Un adulto sin oficio ni actividad reconocible puede quedar sin afiliación.

Cada consejo elige un representante cada 84 días (42 con autonomía sindical) y cubre las vacantes antes si hace falta. Los votantes consideran la cercanía política, la satisfacción y las habilidades de liderazgo y persuasión entre hasta ocho candidatos. El número de afiliados, su conciencia política, el respaldo electoral y la prioridad del sector determinan la influencia. Esta amplifica el efecto de los acuerdos y los incumplimientos en la satisfacción con el gobierno.

La ficha incluye el reparto ideológico, el voto, la satisfacción, las carencias y los plazos. El estrés, las necesidades materiales, la prioridad del plan y las lesiones recientes influyen en las reivindicaciones. Se considera accidente probable una nueva herida sin atacante ni síndrome detectada durante una actividad laboral o al día siguiente. Es una estimación a partir de las observaciones del censo.

| Decisión | Plazo y consecuencia |
| --- | --- |
| Atender la petición directamente | 12 días para resolverla. Aumenta la confianza si se cumple. |
| Firmar un compromiso | 14 días. Mayor recompensa y mayor coste si se incumple. |
| Negociar una prórroga | 28 días con una recompensa menor. Requiere al menos 30 puntos de satisfacción salvo con autonomía sindical. |
| Rechazar | El consejo adelanta el vencimiento al día siguiente. |

El indicador exigido debe cumplirse tres días consecutivos. Según la petición, repón alimentos o bebidas, reduce el estrés, evita nuevas lesiones o recupera el bienestar. Un sector con meta y prioridad baja puede solicitar una subida a media desde el propio consejo. Las metas se conservan.

El incumplimiento provoca tres días de huelga, o cinco si había un pacto. Se suspenden los trabajos pendientes que se pueden atribuir al sector. Los trabajadores ocupados terminan su tarea. Se mantienen los cuidados clínicos y el transporte de pacientes. En transporte solo se interrumpe el traslado ordinario al almacén. Al terminar el paro se reactivan los trabajos detenidos por el consejo. Las pausas previas del jugador se respetan.

## Fundición automática

1. Termina un horno de fundición normal o de magma y pulsa **Fundición automática**. También puedes ejecutar `comuna fundicion` con el horno seleccionado. Nombra un secretario para que valide los encargos.
2. En **Minerales y reservas**, incluye o excluye minerales y fija mínimos de 0 a 99999. En modo selección solo se usan los marcados. El modo general incluye los nuevos minerales que queden disponibles. En **Priorizar metales** elige los productos preferentes.
3. Pulsa **Activar este horno**. El panel muestra existencias libres, minerales pendientes, combustible, trabajos, órdenes y tandas terminadas. Vuelve a abrirlo o pulsa **Actualizar el informe** para consultar los cambios.

Cada 600 ticks de simulación, los fundidores activos comparten un recuento de rocas y barras. Se descuentan las órdenes existentes, se excluyen artículos prohibidos, ocupados o inaccesibles y se respetan los almacenes enlazados. La reserva común es el mayor mínimo de los hornos activos para ese mineral. Con 12 hematitas y dos mínimos de 4 y 7 quedan hasta cinco disponibles para el reparto. Un horno normal requiere combustible para la fundición ordinaria. Un horno de magma necesita calor bajo una abertura.

El primer turno rota entre hornos. Cada horno libre recibe como máximo una tanda por revisión. Los cambios de configuración y la desactivación afectan a nuevos encargos. Puedes gestionar una orden ya emitida en el gestor habitual. La comisión cede el reparto de minerales mientras haya fundidores automatizados. Cada tanda terminada cuenta una vez en Metalurgia, independientemente de las barras obtenidas.

El catálogo lee los productos metálicos de `metal_ore`, incluidos los minerales de otros mods. También admite reacciones explícitas del horno que conviertan un único tipo de roca concreta en barras metálicas. Las aleaciones de varios reactivos, los catalizadores y las recetas ambiguas se dejan al jugador. Para los materiales externos se usa el nombre definido por su autor.

## Estado político de la población

Abre el libro de actas con `comuna` y elige **Estado político de la población**, o ejecuta `comuna politica`. Está disponible desde el embarque. Verás cuántos adultos se identifican con el comunismo consejista, el comunismo centralista, el anarcocomunismo, el socialismo reformista, el monarquismo y el apoliticismo. Elige un nombre para ver su ficha. En fortalezas con más de doce adultos puedes buscar por nombre o corriente.

- **Convicción** mide hasta qué punto una corriente destaca entre las preferencias personales. **Conciencia política** mide la implicación del ciudadano. Alguien puede seguir con atención los asuntos públicos y dudar entre dos corrientes.
- **Satisfacción** expresa cómo valora al gobierno en funciones. De 56 a 100 cuenta como apoyo, de 0 a 44 como descontento y de 45 a 55 como posición intermedia. Las actas muestran los porcentajes sobre el censo adulto presente y la conciencia media en una escala de 0 a 100.
- **La ficha** muestra los valores y rasgos más marcados, el estado de ánimo, las necesidades desatendidas y las señales individuales de hambre y sed graves. También recoge experiencias de la última estación, como dormir sobre piedra, disfrutar de un dormitorio o presenciar una muerte. El último acontecimiento político indica cuánto cambió la satisfacción en aquel momento.

El censo lee los valores personales de Dwarf Fortress y completa los que falten con los de la cultura o la civilización. Las afinidades y los pesos son reglas de la campaña. Una requisa puede agradar a quien valora la autoridad y disgustar a quien prefiere la autonomía. En condiciones estables, la satisfacción recorre la mitad del cambio en siete días, la conciencia en catorce y las afinidades en veintiocho. Los edictos, los resultados electorales y las publicaciones producen reacciones inmediatas. Consultar el libro varias veces el mismo día conserva las cifras.

Los perfiles se guardan por fortaleza y acompañan al ciudadano si se ausenta y regresa. Los menores entran en el censo al alcanzar la edad adulta.

Para usar todas las funciones de la versión 0.19.2 crea un mundo nuevo. La carpeta `mods` contiene la versión disponible para generar mundos. Una campaña anterior puede seguir usando su copia de `data/installed_mods`. La actualización deja intactas esas copias y las partidas guardadas.

## Secretaría del partido

Abre **Órdenes de trabajo** o **Nobles y administradores** y pulsa **Secretaría** o **Ctrl + E**. También puedes ejecutar `comuna secretario` desde el lanzador de DFHack o entrar por el libro de actas.

Desde el embarque puedes **nombrar un titular provisional**. Si la fortaleza ya tiene gerente, esa persona ocupa la secretaría. Después de imprimir la primera hoja, el **Congreso del partido** puede ratificar al titular o elegir a otra persona por cuatro estaciones antes de la constitución. Después se aplica el mandato establecido por la legislación. Si la candidatura pierde, el provisional sigue en el cargo. Cuando termina el mandato, el titular que siga disponible queda en funciones. Las órdenes y las reservas pertenecen a la fortaleza y se conservan al cambiar de secretario.

| Control del panel | Qué hace |
|---|---|
| **Pesca** | Introduce dos cifras. Por ejemplo, reanudar por debajo de 15 peces y parar al llegar a 30. DFHack regula la labor de pesca. Necesitas pescadores asignados y acceso al agua. Escribe 0 en la primera casilla para desactivar el control y ajustar la labor a mano. |
| **Ordeño** | Pulsa para activar o pausar los trabajos. Hace falta un animal apto, un taller de granjero y un cubo vacío. Puedes activar el ordeño aunque ya uses la esquila de DFHack. |
| **Cubos y barriles vacíos** | Elige un mínimo para cada recipiente. Por ejemplo, 3 cubos y 5 barriles. Cada orden revisa a diario las existencias de la fortaleza y puede encargar una unidad de madera en la carpintería si hay troncos. El 0 desactiva esa reserva. |
| **Órdenes manuales** | Abre el gestor habitual para encargar cualquier trabajo, ajustar su cantidad o darle prioridad. La secretaría conserva la responsabilidad de validar las órdenes y necesita despacho cuando el juego lo exige. |

## Comisión Estatal de Planificación

Tras proclamar la independencia, abre **Secretaría del partido → Comisión Estatal de Planificación**. También puedes entrar desde el libro de actas o con `comuna plan`. Una fortaleza que ya era independiente puede preparar su primer plan al actualizar los scripts.

1. Consulta las existencias antes de redactar el borrador. En **Elaborar un plan quinquenal**, fija una meta total y una prioridad baja, media o alta para cada sector. Una meta de cero permite seguir la producción sin exigir una cuota.
2. Aprueba el borrador. Empiezan cinco ejercicios de 336 días completos. Por ejemplo, una meta de 50 tandas de bebida tiene hitos acumulados de 10, 20, 30, 40 y 50. Las prioridades ponderan la evaluación y dan preferencia al sector al repartir trabajo. Las metas quedan fijas. Con Revisión del quinquenio se pueden ajustar las prioridades. El consejo de un sector con prioridad baja puede solicitar que la subas a media.
3. Entra en cada sector productivo para activar o desactivar sus encargos automáticos. Cada día la comisión comprueba el avance, los talleres y las órdenes. Cede el turno a las reservas activas, las órdenes manuales y los trabajos pendientes de ese sector. Puede encargar tandas finitas en talleres distintos a la vez. Ante un taller compartido atiende primero la prioridad más alta y, a igual prioridad, el sector más rezagado. Una orden ya emitida sigue disponible en el gestor habitual.

| Sector | Qué suma una unidad de producción | Encargo opcional |
|---|---|---|
| Agricultura y alimentación | Una cosecha, captura de pesca o tanda alimentaria terminada, incluida la cocina | Comida fácil |
| Producción de bebidas | Una tanda que produce bebida | Bebida de plantas |
| Minería | Una excavación o extracción de arena o arcilla | Recogida de arcilla en una zona designada |
| Metalurgia | Una fundición o trabajo de metal, como fabricar un yunque | Fundición de un mineral disponible |
| Industria y artesanía | Una tanda de manufactura, decoración o artesanía | Barril de madera |
| Construcción y vivienda | Una construcción o instalación terminada, o una cama fabricada | Cama de madera |
| Sanidad | Un acto clínico o una tanda de férulas, muletas o bancos de tracción | Férula de madera |
| Producción militar | Una tanda de armas, armadura, munición u otro equipo militar | Carcaj de cuero |
| Ciencia y educación | Un descubrimiento terminado durante el plan | Selección de proyectos en la Academia |

El panel cuenta los trabajos que DFHack comunica como terminados desde la aprobación, incluidos los que encargues a mano. Una tanda de cerveza suma un trabajo aunque produzca varias raciones. Las compras y el consumo aparecen en las existencias. La cocina y el destilador usan los mismos requisitos de ingredientes y recipientes que las reservas de los talleres.

**Balance anual.** El acta conserva la producción del ejercicio, el acumulado frente al hito y las existencias de la última observación. Cada sector puede aportar hasta el 100 % de su peso al balance. Un día cuenta como escasez si hay menos de una ración de alimento o bebida por ciudadano, o si alguien sufre hambre o sed graves. Si ocurre durante al menos una cuarta parte de los días observados, el resultado es **Crisis de abastecimiento**, incluso con toda la producción industrial cumplida. La ficha de cada adulto recoge cómo influyó el balance en su satisfacción según su corriente, su profesión y sus necesidades.

**Cierre del quinquenio.** El quinto aniversario archiva los cinco balances, los días con escasez, los totales y el informe final. Puedes consultarlos en **Historial de planes anteriores** y aprobar otro plan. Las actas indican cuántos días se observaron cuando la fortaleza estuvo retirada o los scripts permanecieron inactivos.

## Casa de la Memoria

1. Abre **Casa de la Memoria** en el libro de actas o ejecuta `comuna memoria` en DFHack. Elige un dirigente actual o anterior de tu fortaleza o un investigador que figure en un descubrimiento. El archivo incluye a los provisionales y recupera nombramientos que ya figuren en la historia local.
2. Pulsa **Encargar una estatua de piedra**. Un taller de cantería necesita piedra y un trabajador disponible. Puedes consultar o cancelar el encargo en las órdenes de trabajo. Mientras esté pendiente, la ficha te lo indica. Cuando termine podrás encargar otra copia.
3. Dibuja una **zona de reunión** en la sala que quieres dedicar. Desde la ficha del dirigente, pulsa **Dedicar una sala a este dirigente**, elige la zona y confirma su nuevo nombre. Solo aparecen zonas libres de otra institución. La sala puede dedicarse mientras el cantero trabaja.
4. Cuando la estatua esté tallada, constrúyela como mobiliario dentro de esa zona. En la selección de objetos puedes consultar a quién representa. La ficha de la Casa de la Memoria muestra el nombre de la sala, el año de la dedicatoria y **Retrato instalado en la sala** cuando encuentra allí una estatua del dirigente elegido.

La Casa funciona como espacio de reunión de la fortaleza. Puedes dedicar varias salas y consultar a un secretario después de que termine su mandato. Para volver a dedicar una sala, elígela desde la ficha del nuevo homenajeado y confirma el cambio.

## Jugar la primera campaña

- **Construye la imprenta obrera** con un tronco y un mecanismo. Para sacar un número de *La Voz del Granito*, añade el trabajo **imprimir una hoja para la colonia**. Consume una hoja de papel, papiro o pergamino, produce una hoja impresa y cuenta una tirada. Conviene preparar varias hojas. Puedes fabricar papel con plantas aptas para papel, un molino y una prensa de tornillo.
- **Elige la secretaría del partido.** Tras el primer número, abre **Congreso del partido** y convoca el pleno anual. Elige la candidatura de una facción o presenta a un adulto. Antes de la constitución se exige mayoría simple. Después rigen las reglas del modelo de gobierno. Si pierde, se admite otra candidatura la estación siguiente.
- **Firma un manifiesto de autogobierno.** La secretaría puede encargar uno por mandato. Ordena imprimir una hoja. Los edictos reales comprometidos y los llamamientos a testigos pendientes salen primero. El manifiesto publicado aumenta el apoyo al autogobierno mientras dure el mandato.
- **Investiga la desaparición de las actas** tras el primer número. En `comuna`, abre **Expediente: Las actas desaparecidas**. Puedes confiar el caso a la policía secreta, elegir un ciudadano adulto por su nombre y leer su informe tres días después. Si el agente deja de estar disponible, la asamblea puede nombrar a otro. También puedes reservar la próxima tirada libre para pedir testigos. Ordena imprimir otra hoja para publicar la circular. Un edicto real ya comprometido conserva la prioridad.
- **Decide cómo informar al pueblo.** Un informe reservado puede agradar a quien valora el poder y la ley. El llamamiento público puede ganar apoyo entre quienes valoran la cooperación y la equidad. El expediente se conserva en las actas y puedes celebrar la votación aunque la investigación siga abierta.
- **Responde al edicto de invierno** desde `comuna`. El rey quiere utilizar la imprenta para publicar su orden de requisar cerveza. Si aceptas, la siguiente tirada será para la corona. Si rechazas, el comité conserva la prensa y gana apoyo. La disputa afecta al uso de la imprenta. El inventario de bebida se gestiona por los medios habituales del juego.
- **Convoca la asamblea** después de resolver el edicto y publicar al menos un número obrero. Votan los ciudadanos adultos presentes. Cada papeleta combina la postura de su corriente ante la independencia, la convicción personal, la satisfacción con el gobierno colonial y el manifiesto vigente. Puedes consultar la intención de voto antes de decidir.
- **Obtén mayoría absoluta** para proclamar la comuna. Un empate mantiene la colonia en el reino. Tras una derrota puedes volver a imprimir y convocar otra votación la estación siguiente. Mientras sigas bajo la corona, cada invierno podrá llegar otro edicto cuando hayas resuelto el anterior.
- **Consulta el acta al volver a cargar**. El régimen local, las decisiones, el último escrutinio y las tiradas se guardan por fortaleza. Al independizarte, la imprenta vuelve a ser de uso local y dejan de llegar edictos.

## Mantener reservas de comida y bebida

Selecciona una cocina o un destilador terminado y pulsa **Reservas** o **Ctrl + R**. Si prefieres usar el lanzador de DFHack, selecciona el taller y ejecuta `comuna-reservas`. Puedes empezar desde el primer día de la colonia. Cada receta conserva su propio ajuste por taller y fortaleza.

- **Cocina.** Elige comida fácil (dos ingredientes), fina (tres) o lujosa (cuatro). El mínimo cuenta todos los platos preparados disponibles en la fortaleza. Por ejemplo, con **comida fácil** y **30**, al bajar a 29 el gestor puede encargar una tanda de comida fácil. Si activas varias recetas de cocina, cada una compara su mínimo con el mismo total.
- **Destilador.** El vino enano de casco regordete, la cerveza enana de trigo cavernario y la hidromiel tienen contadores separados. Si pides mantener 50 de vino, la cerveza almacenada no cubre esa reserva. Las opciones genéricas **Bebida de plantas** y **Bebida de fruta** toman como referencia toda la bebida disponible.
- **Cambiar o parar.** Vuelve a abrir la receta para cambiar su mínimo. Introduce **0** para desactivarla. Una tanda que ya haya comenzado puede terminar. Puedes seguir dando trabajos manuales y consultar las órdenes de reserva en el gestor habitual.

El juego revisa las condiciones cada día y encarga una tanda por orden cuando hay ingredientes y se está por debajo del mínimo. Para elaborar bebidas hace falta además un barril o una vasija de almacenamiento vacíos. Ten un secretario que pueda validar las órdenes y un enano disponible para trabajar en el taller. Para probar todas las recetas, crea un mundo con la versión 0.19.2 activa.

## Equipar a la milicia

Construye el **Arsenal de la milicia** con dos bloques y un mecanismo. En su lista de trabajos puedes encargar un **fusil de cerrojo** o un lote de **15 cartuchos de la milicia**. Asigna el fusil como arma a distancia en el uniforme de una escuadra, prepara munición, carcajes y un campo de tiro. El mod usa la habilidad de ballesta y la recarga del sistema de tiro de Dwarf Fortress. El fusil admite la clase de munición de la milicia.

## Alcance de la versión

La independencia pertenece a la campaña. La civilización de origen sigue gestionando las relaciones del mapa mundial, las caravanas y la migración. El agente pertenece a la campaña y la secretaría ocupa el puesto de producción del juego. La interfaz propia, los nombres de los objetos, las acciones y esta guía están en castellano. El idioma de los menús generales depende de tu instalación del juego y de DFHack.

La imprenta y el arsenal tienen imágenes propias de obra y taller terminado. También se han renovado la hoja impresa, el fusil, los cartuchos y los distintivos de las instituciones. [Muestrario, guía gráfica y equilibrio de la milicia](documentacion/arte-y-equilibrio.md)
