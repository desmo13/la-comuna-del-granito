# Comisariado de Asuntos Exteriores

Pulsa **Ctrl+L → Exterior**. El Comisariado funciona desde la etapa colonial. Para darle una sede, dibuja una zona de reunión libre y elige **Relaciones → Asignar sede del comisariado**. El emblema aparece al seleccionar la zona. La sede es opcional.

## Un primer acuerdo

1. Abre **Relaciones** y elige una civilización. Entra en **Asentamientos vinculados** si prefieres negociar con una localidad concreta. La primera fila identifica a la corona de origen.
2. Acerca el ratón a una medida para ver sus requisitos. Una delegación aporta diez puntos de relación cada 84 días. La amistad exige 45 y suma diez mientras esté vigente. Con 50 se puede firmar un acuerdo comercial.
3. Con amistad y 60 de relación puedes pactar cooperación científica. La Academia aprovecha un 10 % más de estudio efectivo por jornada con los requisitos habituales de personal, sala y muestras. Varios convenios mantienen la cooperación si uno cae, sin acumular porcentajes.
4. Tras la independencia se habilita el reconocimiento a partir de 60. Los reconocimientos de civilizaciones influyen en la satisfacción y en la respuesta de la corona. Los reconocimientos de asentamientos son locales.
5. Consulta el **Registro** para ver el balance de cada intercambio y las actas del archivo para seguir los cambios diplomáticos.

Los contactos proceden del reino de origen, sus relaciones diplomáticas y las caravanas conocidas. Las localidades se resuelven por identificador y se comprueba su civilización. Una localidad puede abrir comercio a la caravana de su civilización, ya que el mercader se identifica por entidad. Un embargo nacional suspende también los pactos locales. Un embargo local no veta otros acuerdos nacionales o de otra ciudad. Guerra, embargo y suspensión detienen los envíos automáticos afectados. Las órdenes ya cursadas se revisan a mano en el depósito.

## Comercio exterior

Abre **Comercio** desde un depósito o desde Órdenes con **Ctrl+M**. También puedes ejecutar `comuna comercio`. En la tabla, el saldo es la diferencia entre las existencias accesibles y la reserva efectiva. El saldo negativo en rojo indica cuántas unidades conviene importar. Con **O** puedes ordenar alfabéticamente y después por déficit.

- Selecciona un recurso para elevar su mínimo o autorizar sus excedentes. La reserva más alta entre el mínimo manual y la protección automática prevalece. Los permisos empiezan desactivados.
- El inventario cubre doce familias. Alimentación y bebida protegen dos unidades por habitante, tres con **Raciones por habitante**. La acogida y el plan elevan la reserva. Si hay hambre o sed, se bloquea el excedente correspondiente. Las prioridades de sectores con cuota añaden dos unidades por nivel a las reservas asociadas, salvo la artesanía. La industria también incrementa el mínimo de madera.
- Activa **Preparación automática** y revisa el límite por visita. El recuento diario y **Recontar y preparar ahora** buscan una caravana comercial en aproximación o en el depósito. Con dos caravanas activas se requiere preparación manual. Se usa el primer depósito terminado.
- Se priorizan peticiones de los mercaderes. El sistema pide a DFHack que transporte lotes completos y comprueba mandatos, propiedad, disponibilidad, equipo asignado y restricciones de origen animal o vegetal. No divide pilas. Un recuento de existencias puede superar el volumen realmente transportable.
- Para bebidas o comida envasada, permite expresamente **Barriles y vasijas**. También se ofrece el envase. Solo se admite si todas las pilas son de la misma categoría autorizada y comerciables. Quedan fuera el contenido mixto, las cajas anidadas y los recipientes todavía en el carro.
- Una petición de ayuda autoriza una remesa especial de hasta cinco alimentos sobrantes. Requiere preparación activada y tiene preferencia incluso sin acuerdo comercial ordinario. La orden consume el compromiso. La relación mejora cuando se observa la entrega. Solo se admite un compromiso pendiente.
- Solicita un comerciante en el depósito, elige qué quieres recibir y confirma el trueque en el juego. El registro cuenta unidades que cambian de posesión, incluidos los envases detectados. Conserva el desglose por familia. El plan registra entradas y salidas por separado de sus cuotas productivas.

El registro observa el identificador, tipo, cantidad y marca de pertenencia al mercader durante el comercio nativo. Una oferta cancelada o un acarreo no cuentan. Una donación o incautación también puede producir un cambio de posesión. Pueden omitirse pilas partidas, objetos desaparecidos e intercambios realizados fuera de esa pantalla. El registro requiere el acceso de comercio de DFHack activo.

## Crisis, asilo y ciudadanía

Las decisiones se toman desde **Crisis**. Los expedientes duran 14 días. El vencimiento equivale a rechazar la propuesta. La respuesta modifica las relaciones y repercute en el ánimo político durante 42 días según la ideología.

| Hecho | Aceptar | Rechazar |
| --- | --- | --- |
| Ultimátum siete días después de la independencia si faltan el reconocimiento real y tres reconocimientos nacionales | Reducir a la mitad el cupo de lotes durante 84 días | Suspender los pactos con la corona durante 84 días |
| Embargo contra un socio con acuerdo | Levantar el embargo | Romper el acuerdo y suspender los intercambios durante 42 días |
| Inicio de hostilidades detectado tras el primer censo | Abrir un corredor de acogida durante 84 días | Suspender las relaciones durante 84 días |

**Acogida** aparece en Residentes con **Ctrl+N**. El primer censo sirve de referencia. Se sigue a los ciudadanos adultos de nueva incorporación. Si hay guerra, un expediente abierto o un corredor, se simula una solicitud de refugio para quienes llegan. El corredor o el asilo automático conceden protección. También puedes decidir caso por caso. La protección da prioridad en el reparto de dormitorios libres y aumenta la reserva de provisiones durante la integración.

Se avanza una unidad por día observado, más una por vivienda, otra por acogida y otra por la ley de derechos de inmigrantes. El hambre, la sed o la falta de protección de quien solicita refugio limitan el avance a una unidad. Con 50 % puedes adelantar la ciudadanía. Al llegar al 100 % se concede automáticamente. Habilita la candidatura a la secretaría. Se conserva el voto ordinario. El padrón es municipal y respeta las afiliaciones internas de Dwarf Fortress.

## Interfaz y ampliaciones

**Tab** o las flechas laterales cambian de sección. **Intro** abre la fila y **Esc** vuelve. Usa **/** o **Ctrl+F** para filtrar, **O** para ordenar y las flechas verticales o la rueda para moverte. El pie muestra información de la fila bajo el ratón. En pantallas estrechas el informe pasa arriba. Los controles **− Inf** y **+ Inf** recorren informes largos. Los talleres usan paneles laterales. El retrato pequeño depende de las texturas que tenga cargadas el juego para cada unidad.

`tablero.lua` calcula la geometría, los filtros y el orden. `pizarra.lua` dibuja los paneles y conserva los índices de las acciones. `comuna-secretaria.lua` y `comuna-reservas.lua` integran los accesos. `cancilleria.lua` contiene las cinco secciones. `exterior.lua` e `intercambio.lua` representan las reglas sin depender de un mundo cargado. `exterior_df.lua` consulta entidades, el inventario y los cambios de propiedad. El estado se guarda por fortaleza en `foreign` y los acontecimientos se incorporan al archivo.

## Alcance de DFHack

[Diplomacy](https://docs.dfhack.org/en/latest/docs/tools/diplomacy.html) permite consultar y cambiar guerra y paz entre civilizaciones. Cambiar esas relaciones en nombre de una fortaleza afectaría al reino completo. Por eso el mod consulta ambos sentidos de la relación y guarda los pactos municipales por separado. La independencia, los reconocimientos y los ultimátums son parte de la simulación local. No se inventan socios, unidades ni caravanas para sostenerla.

La [API de Lua de DFHack](https://docs.dfhack.org/en/latest/docs/dev/Lua%20API.html) permite comprobar mandatos y condiciones comerciales y solicitar el acarreo mediante `dfhack.items.markForTrade`. También se revisaron las herramientas de [caravanas](https://docs.dfhack.org/en/latest/docs/tools/caravan.html) y sus módulos locales de la versión 53.17-r1. El acuerdo automático se limita a la preparación. El jugador controla las operaciones definitivas.
