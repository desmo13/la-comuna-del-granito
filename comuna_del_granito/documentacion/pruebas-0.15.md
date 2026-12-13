# Pruebas de la versión 0.15.0

## Comprobado en Dwarf Fortress

Se usaron Dwarf Fortress 53.17 y DFHack 53.17-r1 en una copia aislada de una fortaleza con siete ciudadanos. Se cargaron los scripts desde la carpeta de pruebas y se volvió a explorar el registro de overlays durante el desarrollo. La partida original permaneció intacta. Esta prueba no cubre la generación de un mundo nuevo ni una campaña completa.

| Área | Resultado observado |
| --- | --- |
| Relaciones | Se leyeron la corona y otra civilización. Se comprobaron los vínculos de 34 asentamientos con sus entidades. Se ensayaron amistad, misión, comercio y cooperación con la corona. |
| Inventario | Doce familias de recursos. Se comprobaron el saldo, las reservas y la persistencia por sitio. Se rechazó el envío de barriles aún en el carro. |
| Interfaz | Se probaron clic y teclado para cambiar de pestaña. La barra de residentes quedó junto al buscador y el clic en Población abrió el informe. También se leyeron las barras en Órdenes, depósito y trueque. Se corrigió la ruta de Residentes y se movió la barra de comercio para despejar el beneficio y el peso. |
| Paneles anteriores | Se abrieron y cerraron secretaría, población, bienestar, sindicatos, Academia, archivo, facciones, plan, congreso, prensa y leyes. Memoria y reservas mostraron sus avisos en esta fortaleza. Esta comprobación cubre los accesos, sin recorrer cada acción. |
| Crisis | Se simuló la independencia siete días atrás para provocar el ultimátum. Se aceptó la concesión por el panel. Las dos actas quedaron guardadas y el cupo de cuatro lotes bajó a dos. |
| Transporte | Se construyó un depósito de prueba. Se adelantó la visita mediante `force Caravan player` de DFHack. El juego creó los mercaderes, sus bienes y el trueque. Con un acuerdo y madera autorizada, la Comuna encargó dos acarreos. Ambos troncos llegaron al depósito. El siguiente recuento respetó el cupo. |
| Intercambio | En la primera operación el mercader aceptó dos troncos por arcilla. La confirmación de DFHack interrumpía el registro. Tras corregir el observador y recargar el controlador en la copia, se amplió el cupo y se usó la pantalla nativa con selección asistida por el guion de prueba. El mercader aceptó cinco troncos por un bloque de piedra. Se comprobó el cambio real de propiedad y un único asiento de cinco salidas y una entrada, incluso tras cerrar la pantalla. |
| Acogida | La petición de una oleada con DFHack no produjo nuevos habitantes durante la prueba. Se inyectó una fecha de llegada y un corredor para un ciudadano real en la copia. Se comprobó su alta, protección y barra de integración. El origen como refugiado es una simulación. |

`pruebas/integracion.lua` se ejecutó en pausa antes y después de las operaciones. Verificó las referencias reales de civilizaciones, asentamientos y gráficos, los balances y la coherencia de las actas y el registro en la memoria persistente de DFHack. El último recuento devolvió seis actas y un intercambio. No se guardó ni recargó el mundo modificado en disco.

## Capturas reales

Las cuatro imágenes se guardaron desde la ventana gráfica de Dwarf Fortress a 1920 × 1080 durante las pruebas. [Relaciones](https://github.com/desmo13/la-comuna-del-granito/blob/v0.15.0/pruebas/capturas/juego-exterior.jpg), [Comercio](https://github.com/desmo13/la-comuna-del-granito/blob/v0.15.0/pruebas/capturas/juego-comercio.jpg), [Residentes](https://github.com/desmo13/la-comuna-del-granito/blob/v0.15.0/pruebas/capturas/juego-residentes.jpg) e [Informe político](https://github.com/desmo13/la-comuna-del-granito/blob/v0.15.0/pruebas/capturas/juego-poblacion.jpg) muestran el mod en castellano sobre el juego base en inglés. La captura de comercio es anterior a la llegada de la caravana. Los archivos históricos `vista-*.png` de otras versiones son reconstrucciones.

## Pruebas automáticas y límites

Desde la raíz, ejecuta `lua pruebas/exterior.lua` con Lua 5.3. Simula las condiciones de reconocimiento, el cambio de guerra y paz, la caducidad de los expedientes, las restricciones comerciales, el asilo y la ciudadanía. También prueba la prioridad de las peticiones, los límites ante varias caravanas, envases parciales o mixtos, la integración con el plan, los cambios de propiedad y la búsqueda y ordenación en varios tamaños. Una regresión reproduce la pérdida de foco al confirmar el trueque. Se ejecutaron además las pruebas de campaña, las once suites Lua anteriores y las comprobaciones gráficas y de referencias del paquete.

Queda por probar en una campaña larga la inmigración sin intervención, la entrega de ayuda y de envases completos, las crisis por guerras espontáneas, los convenios durante una investigación completa, la sede sobre el mapa y la persistencia después de cerrar y volver a cargar una partida. Otras resoluciones se evaluaron por geometría de celdas. La observación de intercambios depende de la pantalla nativa y de la identidad de cada pila, con los límites descritos en la [guía](exteriores.md).

## Corrección de la barra y los avisos de DFHack

Se probó en otra copia aislada a 192 × 67 celdas mediante las coordenadas del panel y la lectura de la pantalla en DFHack. La barra comenzaba en la fila 57 (contando desde cero). Al reducir temporalmente el umbral del recordatorio de guardado, el aviso real ocupó las filas 57 a 59. La barra pasó a las filas 52 a 55. Al hacer clic en la nueva posición se abrió el libro de actas. Una segunda línea simulada de comerciantes en el mismo panel desplazó la barra una fila más. Al desaparecer los avisos volvió a la fila 57. También se verificó la restauración de una posición personalizada.

Se adelantó la llegada de una caravana con DFHack. Mientras el juego mostraba el anuncio emergente de llegada, la barra dejó de dibujarse y rechazó el atajo de la Comuna. Al confirmar la llegada volvió a aparecer sin tapar el recordatorio. No se modificó la configuración de la instalación principal.

`lua pruebas/interfaz.lua` reproduce cambios de altura, avisos ocultos o desactivados, posiciones personalizadas, falta de espacio y bloqueo de los controles durante una ventana emergente.
