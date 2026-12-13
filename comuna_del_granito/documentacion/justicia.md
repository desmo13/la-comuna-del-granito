# Justicia y control público · 0.16.0

Proclama la independencia y aprueba una constitución. En **Comuna → Gobierno** abre el **Tribunal Popular**, la **Comisión de Control Obrero** o **Administración pública**. Las tres entradas llevan a una misma mesa. Usa Tab para cambiar de pestaña, Intro para abrir, O para ordenar, / para buscar y Esc para volver. El panel lateral muestra el detalle y el pie explica la acción seleccionada. Puedes reservar una zona de reunión libre para cada institución.

| Comando | Función |
| --- | --- |
| `comuna tribunal` | Expedientes administrativos, pruebas, juicio y recurso |
| `comuna justicia` | Registro de causas descubiertas de DF en el asentamiento |
| `comuna control` | Auditorías, transparencia, reformas y denuncias |
| `comuna administracion` | Titulares, revocaciones, indicadores y series semanales |
| `comuna crisis` | Decisiones pendientes e historial de crisis |

## Primer expediente

1. Desde **Cargos**, cubre Judicatura y Control con personas distintas. En la república centralizada nombra la secretaría electa. En los demás sistemas se vota con las reglas vigentes de consejos, asamblea o escaños. El mérito considera sentido del deber, altruismo, ley, equidad y liderazgo. Se requiere ciudadanía municipal cuando se aplica el sistema de acogida.
2. Elige un cargo y pulsa **Investigar al titular** o abre un indicio que ya se haya registrado. La denuncia manual queda limitada a una por titular y estación. La instrucción requiere un responsable de Control imparcial. La sede de Control ahorra un día y la eficiencia acorta el plazo.
3. Presenta cada documento. Las declaraciones administrativas son simulaciones vinculadas a ciudadanos que intervinieron en una adjudicación o nombramiento. Una denuncia sin más pruebas admite sobreseimiento. Se necesitan al menos dos registros distintos y una infracción documentada para condenar.
4. Si hay acusación, la defensa puede impugnar la prueba o solicitar atenuantes. La vista se celebra al cabo de tres días, uno si hay sede judicial. El juez se aparta por interés personal, parentesco, amistad, intervención como testigo o participación en la instrucción.
5. Hay 14 días para recurrir. El recurso suspende la firmeza y exige otro juez. Puedes renovar la judicatura en Cargos. Un descargo o la falta de ratificación cuando hay testigos pueden revocar el fallo. Las absoluciones y los sobreseimientos quedan en el expediente.
6. La condena firme suspende las competencias públicas durante 84 días. La rectificación pública reduce el plazo en 21 días, o 42 con atenuantes, sin alargar condenas a punto de terminar. Cumplidas todas las suspensiones se recupera la elegibilidad. Los cargos revocados requieren nuevo nombramiento.

El cargo político de secretario y el gerente que valida las órdenes de DF son distintos. Cuando procede un relevo se intenta designar un suplente elegible con el mecanismo de la campaña. Si falta candidato se conserva el gerente técnico para no dejar bloqueada la producción. La revocación se vota con el escrutinio constitucional y bloquea nuevas designaciones durante 28 días.

## Límites de la jurisdicción

El adaptador consulta [la estructura de delitos de DFHack 53.17-r1](https://github.com/DFHack/df-structures/blob/611369f12c5f214e0f8114900398ba74e8a2dd2f/df.crime.xml) por sitio e identificador. Solo lee causas descubiertas, acusaciones visibles, testimonios registrados y resoluciones. Nunca consulta el autor oculto, modifica una causa, interroga en nombre de DF ni aplica penas físicas. La justicia penal sigue en el menú original. Las referencias de soborno y malversación figuran en los informes sin abrir causas administrativas automáticas. Si falla la lectura, se conserva la última consulta y se muestra un aviso.

## Qué se fiscaliza

- **Vivienda.** Cada casilla suma un punto y cada mueble dos. Una vivienda de al menos 18 puntos, con el doble de la mediana o más, genera un indicio después de siete días acumulados si otros adultos carecen de dormitorio. La puntuación desciende al desaparecer el privilegio. La igualdad material usa el índice de Gini de Bienestar, que incluye la ropa. Puede haber igualdad y carencia general a la vez.
- **Favoritismo y apropiación.** En el reparto automático, la personalidad, el poder, el privilegio y la supervisión influyen en el riesgo de que se adelante al titular o a un allegado en la cola de vivienda. Solo se registra la desviación tras asignar realmente una habitación libre. No se desaloja a nadie ni se desplaza a la primera persona si tiene protección de asilo. La reforma de turnos impide la alteración. La apropiación propia se limita a este recurso. No se simulan robos de almacén.
- **Nombramientos.** Una autodesignación, un vínculo familiar directo o una amistad abren una revisión del baremo. Una diferencia de al menos 15 puntos a favor de una alternativa elegible sin vínculos acredita el trato de favor. Para la autodesignación basta una alternativa mejor. Las elecciones se rigen por el voto.
- **Programa y leyes.** La nueva secretaría asume la demanda pendiente de su facción. Se comprueba a los 56 días si se promovió la ley. Una derrota parlamentaria no prueba incumplimiento. El pleno ocupado puede justificar la demora. Se registran desvíos de la prioridad de acogida y se indican permisos pendientes por jornada, culto o servicio, que pueden deberse a tareas incompatibles.
- **Plan.** Control contrasta la producción acumulada, las metas, la escasez y el balance del plan activo o el último cerrado. Con escasez en al menos una cuarta parte de los días observados, hay 28 días para impulsar un debate sindical sobre subsistencia.

## Administración y crisis

Intervención permite auditar cada siete días en lugar de catorce y evita retrasos por saturación. Vivienda asume el reparto. Registro publica un parte cada 28 días. Población, organismos, sindicatos activos, leyes y expedientes generan carga. Si supera el doble de la capacidad, sin interventor se aplazan en días alternos los encargos automáticos no esenciales del plan. Alimentos, bebidas, sanidad y órdenes manuales quedan protegidos.

La mesa conserva doce observaciones semanales de los ocho indicadores. La prensa libre y las publicaciones elevan la transparencia. Las condenas vigentes, la satisfacción y la respuesta a las crisis afectan a la confianza. La concentración cuenta las competencias sin delegar de la secretaría. La independencia atiende a la constitución, el juez, los vínculos y Control.

En la república centralizada, revocar exige condena firme o fiscalización abierta. Publicar sin secretaría requiere prensa libre o esa reforma. La fiscalización abierta y la rotación se someten al escrutinio del modelo político. La rotación separa cargos acumulados y protege el reparto.

Una semana de baja confianza, tres de concentración excesiva o cuatro de vacantes con causas abiertas pueden desencadenar crisis. También cuentan las condenas, las huelgas con demandas, el peso de la Liga de la Corona y las divisiones entre facciones. Una dimisión depende de la actitud del titular. El movimiento monárquico ejerce presión política local y no reescribe las civilizaciones de DF.

Cada crisis ofrece respuestas según las circunstancias. El congreso extraordinario vota la confianza sin consumir el pleno anual. También cabe dimisión, reforma o debate legislativo. Tras 14 días sin acuerdo se pierde confianza y hay retrasos durante otros 14 días. Cada causa tiene una espera de 84 días después de resolverse. Las consecuencias entran en la opinión individual, las elecciones, el archivo y la siguiente tirada de La Voz del Granito. Los indicios sin acusación quedan en el expediente.
