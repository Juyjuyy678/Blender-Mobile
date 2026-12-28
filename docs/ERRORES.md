# Errores reportados en el proyecto original

Repaso de los 100 issues de dshawshank/APP-android_arm64 al 28 de diciembre de 2026. La mayoría se
clasificó por el título; solo #84 y #98 se leyeron completos. Nada de esto se ha confirmado todavía
en un teléfono: **los de las dos primeras tablas necesitan prueba** antes de darlos por cerrados.

## Corregidos por los parches de este repositorio

| Issues | Problema | Cambio |
| --- | --- | --- |
| #97 | El teclado ocupa demasiado | Botones de altura (100, 80, 62 %) y transparencia. Se recuerdan hasta cerrar la app |
| #79 | Con teclado Bluetooth, los campos de texto bloquean la app | Con un teclado físico conectado no se abre el de pantalla |
| #23, #48 | No hay forma de hacer clic derecho | Mantener el dedo quieto medio segundo |

Encontrados al revisar el código de la base, sin issue: no salía teclado al tocar un campo de texto, los
renders a la ruta por defecto se perdían y otras apps podían ejecutar Python dentro de Blender.

## Atendidos por el cambio de base

| Issues | Problema | Por qué debería cambiar |
| --- | --- | --- |
| #3, #6, #7, #12, #13, #17, #19, #22, #34, #45, #46, #55, #63, #66, #68, #69, #70, #77, #80, #81, #82, #86, #91, #94, #95, #99 | Mallas negras; textos, iconos, rejilla, gizmos o curvas que no se ven; EEVEE | El dibujo ya no es el de la 3.6: es Vulkan, con arreglos por fabricante de GPU |
| #71 | Grease Pencil | La base corrige los trazos en GPU Mali |
| #30, #73, #74, #85 | Ventanas que no se pueden cerrar | Android solo da una ventana; ahora se abren dentro de la misma |
| #2, #20, #32, #58, #76, #98 | Pantalla negra o trabajo perdido al cambiar de app | La superficie se recrea al volver y se guarda la sesión al salir. Si Android cierra la app: **Archivo > Recuperar > Última sesión** |
| #53, #84 | No se podía escribir la letra «t» | El teclado es otro |
| #1, #8, #25, #31 | Lápiz, selección y pinceles de esculpido | Entrada de lápiz con presión y modo dibujar con el dedo |
| #4, #10, #11, #16, #24, #26, #29, #54, #57, #83, #87 | Cierres al arrancar, editar, importar o renderizar | Código distinto; hay que comprobar uno por uno |
| #59, #75 | La barra no cabe en la pantalla | Las barras se desplazan con el dedo |
| #14, #36, #41, #61, #65, #89, #90, #93 | Versión antigua | Blender 5.3.1 |
| #15, #27, #103 | Falta código o no se puede compilar | Todo sale de este repositorio en GitHub Actions |
| #33, #35, #37, #42, #43, #56, #60, #92 | La descarga o la instalación fallan | APK nuevo con su SHA-256 en cada release |
| #9, #39, #50 | Un antivirus lo marca | APK compilado a la vista, desde cero |

## Pendientes

| Issues | Problema | Situación |
| --- | --- | --- |
| #51, #88, #100 | Complementos que no se instalan | Los escritos solo en Python deberían ir. Los que traen binarios necesitan una versión para Android |
| #38, #47 | Equipos de gama baja | Sin Vulkan no puede arrancar |
| #49 | libadrenotools | La base puede usar Mesa Turnip, pero esta compilación no lo incluye |
| #52, #79 | Teclados y ratones Bluetooth | Funcionan, pero el teclado físico escribe como si fuera inglés de EE. UU.: sin ñ ni acentos |
| #67 | 3Dconnexion SpaceMouse | Sin soporte |
| #28 | 32 bits | Blender no lo admite |
| #21, #64 | Blender 2.79, tabletas con Windows | Fuera de este proyecto |

El resto (#5, #18, #40, #62, #72, #78, #96) son agradecimientos o no dicen en el título qué falla.
