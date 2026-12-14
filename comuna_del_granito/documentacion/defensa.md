# Comisariado de Defensa

Consulta la [prueba del arsenal de la 0.19.1](yunque.md) y las [novedades de la 0.19.0](fronteras.md), incluidos los niveles de dificultad y el puesto de socorro.

Abre **Comuna → Gobierno → Comisariado de Defensa** o escribe `comuna defensa`. Las flechas laterales y Tab cambian de sección. La tecla O cambia la ordenación y la barra inclinada abre el buscador. Para esta entrega usa un mundo nuevo con La Comuna activada.

| Pestaña | Acceso directo | Qué puedes hacer |
| --- | --- | --- |
| Frentes | `comuna defensa` | Ver asedios, informes por civilización, ultimátums y partes de campaña |
| Escuadras | `comuna escuadras` | Consultar la plantilla de DF, cambiar el régimen de servicio y organizar la instrucción |
| Intendencia | `comuna intendencia` | Consultar reservas, movilizar la economía y cursar encargos |
| Refugios | `comuna refugios` | Configurar la alerta civil, revisar el censo y encargar reposiciones |
| Veteranos | `comuna veteranos` | Consultar historiales, reconocer servicios y celebrar funerales |

Los accesos contextuales aparecen en Escuadras, Calendario, Equipo, Órdenes de trabajo, Administración y las vistas generales de civilizaciones y misiones del mapa mundial. Si mueves los botones, DFHack conserva su posición.

## Qué hace Dwarf Fortress

El juego dirige los ejércitos del mapa y decide sus rutas, invasiones, composición, combate, heridas, recuperación y resultados. Defensa lee una vez al día los asedios anunciados y activos. Solo contabiliza invasores activos, visibles, vivos y libres. Puede pasar por alto una incursión que empiece y termine entre lecturas. El máximo visible es simultáneo. Un final de asedio no demuestra una victoria.

El informe distingue civilizaciones y asentamientos conocidos, recoge el estado de guerra de DF y, tras una observación local, indica efectivos visibles, animales, armadura, experiencia y disciplina. Para atribuir una batalla se exige que el historial identifique al bando ganador y vincule uno de los bandos con el asentamiento, el grupo o figuras conocidas. El Archivo y *La Voz del Granito* reciben acontecimientos del frente y del censo. Los artículos siguen las reglas editoriales de la campaña.

La [API de escuadras de DFHack](https://github.com/DFHack/dfhack/blob/53.17-r1/library/modules/Military.cpp) permite altas y bajas. Crea la escuadra en DF y designa allí al mando. Defensa cubre plazas de tropa con confirmación, sin modificar la primera posición. Con servicio voluntario se exige disposición según satisfacción, sentido del deber y ánimo. La baja en paz solo corresponde a altas de la Comuna cuyo puesto, identidad y escuadra siguen coincidiendo. Se excluyen expediciones y órdenes activas.

En **Refugios** elige áreas restringidas dibujadas previamente. Los cambios se comparten con [gui/civ-alert](https://docs.dfhack.org/en/stable/docs/tools/gui/civ-alert.html). Activar la alerta restringe el movimiento civil. No garantiza una ruta segura. El recuento comprueba la posición de menores y heridos, las peticiones médicas y la pérdida de sangre. Las cicatrices por sí solas no bastan. El indicador hospitalario cuenta centros con zonas, sin certificar personal ni medicamentos.

Las invasiones solapadas comparten un censo. Una ausencia puede deberse a una misión o traslado. Solo una muerte confirmada aparece como fallecimiento. Al terminar la última ola se comparan identificadores de talleres, hornos, camas, puertas, puentes, depósitos comerciales, mesas, asientos y cofres. El listado incluye posibles demoliciones voluntarias. Se puede solicitar una reposición de carpintería para cinco tipos de mueble. El jugador comprueba las coordenadas y coloca el reemplazo.

## Qué simula la Comuna

La [orden force](https://docs.dfhack.org/en/stable/docs/tools/force.html) no ofrece un método para convocar asedios de una civilización concreta. Por estabilidad el mod mantiene las campañas políticas separadas del mapa. No crea invasores, modifica el comportamiento de sus unidades ni escribe tratados en la diplomacia nativa. El tamaño y la frecuencia adaptativos afectan a los **frentes simulados**.

- En dificultad ordinaria, tras la independencia se requieren 20 habitantes y al menos 84 días de república y de seguimiento. Una estación tras un asedio queda libre de nuevos ultimátums militares. Esto no bloquea invasiones de DF.
- La corona debe seguir sin reconocer la independencia tras el rechazo de su demanda. Para un conflicto de frontera se requiere otra civilización con asentamientos conocidos y una guerra de DF, o un embargo con relación de 20 o inferior.
- Población, riqueza, hornos, metal, hostilidad e historial de conflictos determinan presión y espera. Hay un único frente local. El tamaño estimado se limita a un tercio de la población. Las diferencias iniciales de volumen, cohesión y logística entre enanos, goblins, elfos, humanos y otros pueblos son hipótesis de diseño. Las observaciones de DF actualizan esos valores.
- Dispones de 14 días para responder. El silencio acepta la reducción de exportaciones automáticas por 84 días. Rechazar interrumpe el comercio bilateral del mod y abre balances cada 28 días. Un aliado con amistad vigente y relación de 55 o superior puede aportar apoyo logístico a cambio de 5 de relación.
- El balance considera efectivos, preparación, falta de víveres, ayuda, movilización y capacidad sostenida del rival. Tres avances netos o tres retrocesos netos resuelven el conflicto. La derrota acarrea 168 días de concesiones comerciales. No se fabrican muertes. Una tregua dura 42 días. La paz local dura 336 y puede exigir concesiones. Si DF sigue en guerra, persisten sus restricciones.
- La milicia cuenta durante el conflicto, los profesionales permanentemente y los reservistas durante la movilización. Un enlace sano mejora la coordinación. El entrenamiento previsto se lee del horario de DF. La reserva de instrucción aparta a la escuadra del frente simulado hasta observar siete días de prácticas, salvo movilización o asedio. Puedes cancelarla. El usuario controla los horarios nativos.
- La moral combina ánimo, satisfacción, fatiga, tiempo juntos, duelo, salud y confianza en el mando. La preparación suma experiencia y equipo y se limita a 100. Un herido queda fuera del cómputo. Las medallas se conceden tras una estación de servicio o actividad de combate registrada. El funeral alivia el duelo de los compañeros. Ambos reconocimientos habilitan homenajes en la Casa de la Memoria.
- La constitución regula la votación de movilización. Un asedio o una guerra de al menos diez efectivos estimados o con un balance realizado permite movilizar la economía. Se protegen existencias frente a exportaciones automáticas, se priorizan sanidad, metalurgia y milicia y se aplaza la industria civil del plan en días alternos. Durante la reconstrucción se prioriza vivienda durante 28 días. Se conservan las órdenes manuales y las restricciones por escasez. La carga acumulada afecta a los sindicatos, las preferencias individuales, las reivindicaciones de las facciones y el apoyo al gobierno.

## Encargos de Intendencia

Son programas de suministro con insignias propias. Cada encargo produce una unidad del catálogo nativo en el taller correspondiente. El mod comprueba la tecnología, los materiales y los trabajos pendientes. Bloquea de forma conservadora cualquier orden del mismo tipo de trabajo. El gestor, los trabajadores y la asignación del equipo siguen en manos de DF.

| Programa | Investigación | Insumo y taller | Función |
| --- | --- | --- | --- |
| Capote de brigada | Intendencia de campaña | Tela vegetal en confección | El capote vestido aporta 3 de preparación |
| Coraza de la comuna | Piezas normalizadas | Piel curtida en marroquinería | La armadura equipada aporta 8 de preparación |
| Equipo de marcha | Intendencia de campaña | Piel curtida en marroquinería | La mochila equipada aporta 4 de preparación |
| Reserva de férulas | Puestos de socorro | Madera en carpintería | Provisión para la atención hospitalaria de DF |

Los beneficios de preparación son locales. No cambian el daño ni las estadísticas de los objetos de DF. El distintivo identifica el programa en el panel y el objeto fabricado conserva el aspecto nativo.

## Verificación histórica de la 0.18.0

**Dentro del juego.** Dwarf Fortress 53.17 de Windows con DFHack 53.17-r1, sin Urist, copia portátil de una partida con siete habitantes en pausa y scripts de desarrollo cargados desde DFHack. Se comprobaron las cinco pestañas, las texturas, dos civilizaciones, los datos de reservas, la negativa a activar la alerta sin zonas y la lectura del historial en la persistencia del asentamiento. DFHack registró los dos overlays nuevos. Se preparó una escuadra temporal sin mando mediante la API de DFHack. Se probaron la incorporación mediante esa API y la baja desde el adaptador del mod con el registro del puesto preparado. El gestor aceptó nueve especificaciones como órdenes generales con requisitos preparados para la prueba. La copia se cerró sin guardar.

Las [siete capturas de la versión](https://github.com/desmo13/la-comuna-del-granito/tree/v0.18.0/pruebas/capturas) proceden de esa sesión, sin reconstrucciones gráficas. Escuadras y Veteranos muestran la plantilla preparada. No se representó un ataque ficticio.

**Simulaciones en Lua 5.3.** Desde la raíz, ejecuta `lua pruebas/defensa.lua`. Cubre los plazos, los límites de presión, la escasez de suministros, victorias y derrotas políticas, protección tras el asedio, votos, moral, prácticas, dos invasiones solapadas, ausencias, funeral y encargos. Las pruebas de interfaz, vida pública, campaña, memoria, política, plan y exterior cubren las integraciones. `python pruebas/graficos.py` compara los atlas con los originales.

**Pendiente en una campaña larga.** Invasiones reales, combates y rendimiento en fortalezas grandes, rutas civiles durante una alerta, tratamientos hospitalarios, cambios de mando y de horario, altas a través del panel con mando, fabricación completa y reposición, recarga desde disco, resolución de una guerra completa, colocación de cada overlay en todas las resoluciones y convivencia con Urist. La compilación y verificación de los paquetes no comprueba una instalación completa de Windows.
