# Ensayos en la arena de DF 53.17 con DFHack 53.17-r1

Estos datos proceden del motor. El [informe del catálogo](../comuna_del_granito/documentacion/yunque.md) describe la preparación de cada ensayo y sus límites.

## Primera carga · Archivos en la copia de prueba

[Unidades](capturas/guardianes-0.19.1.png) · [Objetos](capturas/objetos-0.19.1.png) · [Combate](capturas/combate-0.19.1.png)

Se registraron cuatro clases de proyectil y los siguientes recuentos hasta el fotograma 3832. El nombre corto Coloso corresponde al artillero.

| Unidad | Invocaciones |
|---|---|
| Ametralladora Gatling de luciérnagas | 5 |
| Autómata ametrallador | 5 |
| Bastión ambulante | 1 |
| Bestia lanzavirotes | 1 |
| Cañón de campaña del alba | 2 |
| Cañón pesado de asedio | 1 |
| Coloso | 1 |
| Coloso umbrío | 1 |
| Lanzavirotes industrial | 3 |
| Mortero de los sueños | 1 |
| Ogro bombardero | 1 |

## Segunda carga · Selector de mods

[Mapa inicial](capturas/pueblos-0.19.1.png) · [Combate](capturas/arena-0.19.1.png)

La prueba de lectura de un mapa en pausa está en [integracion_yunque.lua](integracion_yunque.lua). Los índices de textura corresponden a esta sesión.

| Especie | Ataques | Interacciones | Icono |
|---|---|---|---|
| CG191_GATLING | 4 | 1 | 154451 |
| CG191_CAMPO | 4 | 1 | 154452 |
| CG191_MORTERO | 4 | 1 | 154453 |
| CG191_PESADO | 4 | 1 | 154454 |
| CG191_VIROTES | 4 | 1 | 154455 |
| CG191_ARIETE | 4 | 0 | 154456 |
| CG191_ARTILLERO | 4 | 1 | 154457 |
| CG191_AUTOMATA | 4 | 1 | 154458 |
| CG191_BASTION | 4 | 1 | 154459 |
| CG191_GOLEM | 4 | 0 | 154460 |
| CG191_OGRO | 7 | 1 | 154461 |
| CG191_BESTIA | 1 | 1 | 154462 |
| CG191_UMBRIO | 4 | 1 | 154463 |
| CG191_ESCARABAJO | 1 | 0 | 154464 |

| Entidad | Especies añadidas | Objetos individuales añadidos |
|---|---|---|
| MOUNTAIN | 2 | 4 |
| FOREST | 1 | 0 |
| PLAINS | 2 | 1 |
| EVIL | 3 | 0 |
| CG19_ORCO | 1 | 0 |
| CG19_RATA | 1 | 1 |
| CG19_UMBRIO | 2 | 2 |
| CG19_KOBOLD | 1 | 1 |
| CG19_SAURIO | 1 | 0 |

El resultado fue de 14 cuerpos, 11 interacciones, 9 permisos de entidad y 18 trabajos. La tabla siguiente recoge posiciones finales y recuentos del fotograma 291. Se filtraron mensajes de DF por nombre al inicio del texto y por verbos de combate. Solo se incluyen las unidades con nombre único de la serie CG191. El recuento incluye intentos fallidos y no equivale al número de impactos.

| Unidad | Especie | X | Y | Mensajes de contacto | Invocaciones |
|---|---|---|---|---|---|
| 1 | CG191_GATLING | 19 | 26 | 30 | 3 |
| 2 | CG191_CAMPO | 19 | 23 | 26 | 0 |
| 3 | CG191_MORTERO | 20 | 23 | 32 | 1 |
| 4 | CG191_PESADO | 20 | 25 | 30 | 0 |
| 5 | CG191_VIROTES | 26 | 20 | 31 | 2 |
| 6 | CG191_ARIETE | 24 | 18 | 27 | 0 |
| 7 | CG191_ARTILLERO | 20 | 24 | 28 | 0 |
| 8 | CG191_AUTOMATA | 20 | 26 | 27 | 3 |
| 9 | CG191_BASTION | 21 | 29 | 27 | 0 |
| 10 | CG191_GOLEM | 24 | 20 | 33 | 0 |
| 11 | CG191_OGRO | 23 | 18 | 26 | 1 |
| 12 | CG191_BESTIA | 26 | 22 | 19 | 1 |
| 13 | CG191_UMBRIO | 21 | 28 | 33 | 1 |
| 14 | CG191_ESCARABAJO | 24 | 18 | 5 | 0 |

## Reproducción de las verificaciones sin juego

Desde la raíz, con Python 3, Pillow y Lua 5.3, ejecutar `python -B pruebas/arsenal.py`, `python -B pruebas/graficos.py`, `lua pruebas/yunque.lua` y `lua pruebas/ciencia.lua`. Los ensayos de Lua simulan la sede y las llamadas a DFHack. Los generadores originales se encuentran en `arte/yunque.py`, `arte/talla.py` y `arte/fronteras.py`. Ejecutar `python -B arte/talla.py` regenera el catálogo y los dos atlas de esta revisión.
