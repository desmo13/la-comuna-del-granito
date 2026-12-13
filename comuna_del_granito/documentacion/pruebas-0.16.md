# Comprobaciones de la 0.16.0

## Dentro del juego

Se abrió una copia aislada de una fortaleza con siete ciudadanos en Dwarf Fortress 53.17 de Steam para Windows y DFHack 53.17-r1. Los scripts se cargaron desde la carpeta de pruebas de DFHack y las texturas desde el mod local. Para probar en pausa se fijaron la independencia, una tirada y una constitución de consejos en la copia. La partida original y la instalación de Steam no se modificaron.

- Se abrieron las cinco pestañas y el informe gráfico semanal. Se comprobaron los dos identificadores de textura y la navegación con teclado.
- Se votó la designación de Control y Judicatura. El escrutinio registró siete votos y cuatro consejos. Se rechazó una incompatibilidad y se nombró a otra persona para Intervención del plan.
- Se abrió una denuncia y se iniciaron diligencias. Se comprobó el bloqueo por plazo. Para completar la causa se adelantó la fecha en el contexto de prueba del Tribunal, sin cambiar el reloj del juego. La impugnación de una simple denuncia terminó en absolución.
- Se publicó un informe. La lectura de datos persistentes del sitio devolvió los titulares, el expediente en instrucción y el informe en la misma sesión.
- Se comprobó el censo inicial de vivienda al constituir la república el mismo día. El menú nativo devolvió cero causas. El registro de solo lectura se abrió vacío.

Las cuatro imágenes del repositorio en `pruebas/capturas/*-0.16.0.png` son capturas de la ventana del juego en esa sesión, sin reconstrucciones. Se tomaron durante el desarrollo, antes de los últimos ajustes de texto. La base aparece en inglés porque la copia aislada se ejecutó sin el módulo de traducción.

## Simulaciones y compilación

Desde la raíz, con Lua 5.3, ejecuta `lua pruebas/justicia.lua`. Comprueba los cuatro escrutinios, la separación de funciones, las fases del proceso, la revisión, rehabilitación y revocación, las causas nativas simuladas, el reparto de vivienda, la acogida, compromisos, auditoría, transparencia y diez detonantes políticos. Los datos se construyen en memoria.

Las pruebas complementarias son `pruebas/interfaz.lua`, `pruebas/vida_publica.lua`, `pruebas/plan.lua` y `pruebas/bienestar.lua`. Cubren accesos, avisos de DFHack, actas, escrutinio, retrasos del plan y vivienda. Se comprueba el atlas con `python pruebas/graficos.py`. El paquete manual y el ejecutable x64 se generan siguiendo la guía del instalador.

## Pendiente

Quedan por verificar una partida nueva completa, la persistencia tras salir y volver a cargar el mundo, las condenas y los testigos de una causa nativa real, el relevo efectivo del gerente por condena, los atajos sobre cada pantalla nativa, las sedes físicas y las crisis surgidas tras varias estaciones. Tampoco se validaron conjuntamente el instalador, la restauración y Urist dentro del juego.
