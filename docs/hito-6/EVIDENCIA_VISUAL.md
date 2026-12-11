# Evidencia visual local H6

Capturas Playwright de código en `correcciones-posteriores`, modo mock explícito, tema claro. Revisadas a 390 y 1440px; 360/768 también verifican ausencia de overflow y posición responsive. No acreditan producción ni modo oscuro (el producto fuerza tema claro).

![Característica 390px](evidencias/caracteristicas-390.png)

![Característica 1440px](evidencias/caracteristicas-1440.png)

Fuente: `tests/h6-correcciones.spec.ts` de Frontend. En escritorio campo y botón se alinean; en móvil el botón se apila; valores usan texto oscuro sobre superficie neutral. La regresión comprueba que el error no desplaza la alineación. Capturas actualizadas después del ajuste de wrap para valores largos; CI genera evidencia nueva por HEAD.

## Ampliación P1-03 / reauditoría

Fuente reproducible: `tests/h6-reauditoria.spec.ts`, cuatro pruebas PASS. Tema claro, Chromium, anchos 390 y 1440, altura inicial 900. Capturas fullPage; las tablas anchas mantienen scroll dentro de su contenedor, sin overflow del documento. Dashboard espera indicadores y alertas cargados, no skeleton. Datos de Catálogo/Bulk/Inventario/Taxonomía son mock explícito. Auditoría usa adaptador HTTP real con respuestas interceptadas; no es G7 ni API productiva. Los PNG se corresponden con el código del mismo PR de Frontend; CI vuelve a generarlos sobre su HEAD.

| Incidencia / evidencia | 390 px | 1440 px |
|---|---|---|
| QA-01: validación, edición y foco sin salto continuo | [Ver](evidencias/qa01-foco-validacion-390.png) | [Ver](evidencias/qa01-foco-validacion-1440.png) |
| QA-02/03: reactivación, medidas y preparación legible | [Ver](evidencias/qa02-03-reactivacion-390.png) | [Ver](evidencias/qa02-03-reactivacion-1440.png) |
| QA-05: título Plantillas de importación | [Ver](evidencias/qa05-plantillas-390.png) | [Ver](evidencias/qa05-plantillas-1440.png) |
| QA-06/X-01: incertidumbre con asistencia legible | [Ver](evidencias/qa06-x01-incertidumbre-390.png) | [Ver](evidencias/qa06-x01-incertidumbre-1440.png) |
| X-01: mensaje cerrado, resumen y POST bloqueado | [Ver](evidencias/x01-cerrado-con-bloqueo-390.png) | [Ver](evidencias/x01-cerrado-con-bloqueo-1440.png) |
| P1-02: recuperación por GET/exportId sin reenviar | [Ver](evidencias/qa06-recuperacion-get-390.png) | [Ver](evidencias/qa06-recuperacion-get-1440.png) |
| QA-07: Dashboard con indicadores, alertas y distribución | [Ver](evidencias/qa07-dashboard-390.png) | [Ver](evidencias/qa07-dashboard-1440.png) |
| QA-10: confirmación de baja en detalle | [Ver](evidencias/qa10-confirmacion-baja-390.png) | [Ver](evidencias/qa10-confirmacion-baja-1440.png) |
| QA-11: conteo directo sin Consultar cantidad | [Ver](evidencias/qa11-conteos-390.png) | [Ver](evidencias/qa11-conteos-1440.png) |
| QA-12: paginación compartida visible, ancho menor de 45px y alto mínimo 32px | [Ver](evidencias/qa12-paginacion-390.png) | [Ver](evidencias/qa12-paginacion-1440.png) |
| QA-12: Control de stock | [Ver](evidencias/qa12-control-stock-390.png) | [Ver](evidencias/qa12-control-stock-1440.png) |

QA-04 conserva cierre histórico; no se cambió su almacenamiento. QA-08/09 están en las cuatro capturas anteriores. La captura QA-12 de Inventario tiene 16 filas y por ello no muestra paginación. Las capturas nuevas de Productos usan tamanio=1, muestran el paginador compartido y miden su tamaño mediante aserciones obligatorias; se eliminó la comprobación condicional que podía omitirlo. Tres regresiones focalizadas PASS tras el refuerzo. X-01 también verifica cierre/restauración en la ayuda de Características; el cierre nunca modifica estado, permisos ni protección de idempotencia. Una captura no sustituye las aserciones ni certifica importación o PDF reales en producción.

## Evidencias de reauditoría final R2

Regeneradas desde `tests/h6-reauditoria.spec.ts` en Chromium, tema claro, 390/1440px. El helper espera fuentes y animaciones finitas del diálogo, exige opacity=1 y captura con `animations: 'disabled'`. Inspección visual: reactivación y baja opacas tras la transición, sin modificar el componente modal. Las capturas fullPage muestran el fondo fuera del modal, como corresponde al overlay; no se ve a través de su superficie.

| Hallazgo R2 | Evidencia 390px | Evidencia 1440px |
|---|---|---|
| P1-01 Distribución legible, inicio del scroll | [Ver](evidencias/p101-distribucion-390.png) | [Ver](evidencias/p101-distribucion-1440.png) |
| P1-01 Extremo derecho con disponibilidad y estados | [Ver](evidencias/p101-distribucion-desplazada-390.png) | La tabla completa cabe en la captura anterior |
| P1-02 Informativo cerrado completamente | [Ver](evidencias/p102-informativo-cerrado-390.png) | [Ver](evidencias/p102-informativo-cerrado-1440.png) |
| P1-02 Incertidumbre cerrada conserva resumen y bloqueo | [Ver](evidencias/x01-cerrado-con-bloqueo-390.png) | [Ver](evidencias/x01-cerrado-con-bloqueo-1440.png) |
| P2-01 Reactivación tras transición | [Ver](evidencias/qa02-03-reactivacion-390.png) | [Ver](evidencias/qa02-03-reactivacion-1440.png) |
| P2-01 Desactivación tras transición | [Ver](evidencias/qa10-confirmacion-baja-390.png) | [Ver](evidencias/qa10-confirmacion-baja-1440.png) |

La tabla conserva seis columnas y cuatro ubicaciones de la fixture. A 390px el scroll se limita a una región de tabla accesible por teclado; la indicación permite descubrir el desplazamiento. A 1440px todos los campos caben. Las pruebas comprueban ancho de ubicación, filas, desplazamiento a la última columna y que el documento no desborde. Las seis pruebas unitarias de cierre cubren info/success, warning/error, recuperación, contenido nuevo y ausencia de callbacks de dominio. La regresión de Auditoría conserva dos marcas de sesión y no envía otro POST al cerrar/restaurar o recuperar por GET.

Las capturas de Catálogo/Inventario/Taxonomía usan mocks; Auditoría usa HTTP interceptado. Son evidencia de interfaz y protección del cliente, sin certificación productiva ni G7. Azure, Storage productivo y lotes históricos quedan para los responsables operativos, fuera del cierre R2 de código.

Código de las capturas R2: Frontend `0728636af93126f0a7d1cdce1e6c0390d9b4297c`; generado con las dos suites H6 (19 PASS) antes del commit, sin cambios de interfaz posteriores; una corrección posterior del arnés API real sirve los bytes persistidos de imagen bajo su hostname de prueba y no altera estas capturas.

## Verificación tras integrar master en Frontend #127

Capturas regeneradas desde el merge de `7cfe4cb` en `d1534e06` (las imágenes sin diferencias conservan sus mismos bytes). 25 E2E focalizadas PASS y 38 unitarias PASS. La inspección confirma distribución horizontal a 390px, modal opaco a 1440px y resumen/recuperación con solicitud PDF bloqueada. Se conserva toda la matriz 390/1440 anterior. [Catálogo con adaptador alternativo](evidencias/alternate-1440.png) acredita también la regresión de inyección del adaptador y carga de imagen de la fixture. Datos mock o HTTP aislado explícitos: no certifican producción.
