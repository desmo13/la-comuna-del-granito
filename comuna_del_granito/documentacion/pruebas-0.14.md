# Comprobaciones de vida pública · 0.14.0

## Dentro de Dwarf Fortress

Se usaron Dwarf Fortress 53.17 y DFHack 53.17-r1 en una copia temporal con una copia de una fortaleza existente. Los scripts se incorporaron al proceso de prueba desde el directorio del mod. Se prepararon la independencia, la constitución, un plan con meta científica, una zona de reunión y la apertura de los debates. Se simularon entradas de teclado en los paneles de DFHack.

| Recorrido | Resultado observado |
| --- | --- |
| Censo y facciones | Siete adultos en cuatro facciones. Consejos Unidos tuvo un afiliado, Bloque de la Forja dos, Tribuna Social tres y Liga de la Corona uno |
| Congreso anual | Se abrió el pleno del año 100. La satisfacción media fue 60/100. Los siete votantes eligieron a Rimtar, portavoz de Tribuna Social |
| Confianza | Ratificación por siete votos ciudadanos y ocho votos finales en la república centralizada |
| Plan y Academia | La votación elevó a alta la prioridad científica del plan y puso en marcha Piezas normalizadas con la misma prioridad |
| Acuerdo | Consejos Unidos y Bloque de la Forja registraron la propuesta de prioridad de subsistencia. Se aprobó tras tres días de juego y quedó archivada |
| Legislación | Se abrió otro debate. La libertad de prensa se aprobó con cinco de siete votos ciudadanos y seis de ocho en el escrutinio final |
| Archivo | Se asignó una zona libre, se consultó la elección, se abrió la ficha de Rimtar y se comprobó su historial y su homenaje en la Casa de la Memoria |
| Periódico | Se leyó la segunda portada de Asmel y se abrió su acta original. Tras la ley, una circular conservó el turno y la tercera edición obrera publicó la opinión de Rimtar. El segundo número conservó su tratamiento anterior |
| Persistencia | Se descargó el controlador y se ejecutó otra vez en la misma fortaleza. Recuperó la sede, el mandato, diez actas y dos ediciones. La comprobación final contabilizó once actas y tres ediciones |

Las tiradas se probaron invocando el manejador de fin de reacción con un producto simulado y un trabajador de la fortaleza. La designación final de redactor se configuró directamente. Quedan por probar la fabricación física de la hoja de principio a fin, generar un mundo con este paquete, reabrir un guardado en un proceso nuevo y usar los botones contextuales con el ratón a distintas resoluciones.

Las [cinco vistas de los menús](vida-publica.md) son **reconstrucciones de interfaz**. La captura de la ventana oculta mediante PrintWindow devolvió píxeles negros. DFHack permitió leer los textos, posiciones, colores y distintivos mediante `readTile`. Las imágenes reproducen esas celdas con tipografía y fondo ilustrativos. No hay capturas directas de la ventana en esta entrega.

## Pruebas automatizadas

Desde la raíz del repositorio con Lua 5.3, ejecuta `lua pruebas/vida_publica.lua`, `lua pruebas/campana.lua` y `lua pruebas/interfaz.lua`. Para los atlas, ejecuta `python pruebas/graficos.py` con Pillow. En una fortaleza en pausa con el mod activo, ejecuta `lua dofile([[ruta completa a pruebas/integracion.lua]])` en la consola de DFHack. El script de integración consulta el estado y comprueba referencias, persistencia, afiliaciones y exclusividad de las sedes.

Las pruebas de Lua cubren los cuatro escrutinios, afiliaciones y cambios de grupo, pacto, confianza perdida, límites anuales, publicación sin novedades, avisos demográficos, victorias, crisis, materiales y el cierre de un plan. Se ejecutaron además las pruebas de campaña, reservas, memoria, ideología, planificación, interfaz, instituciones, fundición, constitución, bienestar, investigación y gráficos de versiones anteriores.

En esta prueba dentro del juego no se presenciaron nacimientos, fallecimientos, accidentes, oleadas migratorias, victorias, huelgas, una crisis completa, un descubrimiento nuevo ni un cierre quinquenal. La cobertura de esos casos depende de las simulaciones y de los registros que el juego expone. Las pruebas de investigación dentro del juego de la versión anterior se detallan [por separado](pruebas-0.13.md).
