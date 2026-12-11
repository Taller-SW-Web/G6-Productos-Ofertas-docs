# Revalidación de Inventario y Bulk del 7 de diciembre

Miguel Taco · [Auditoría funcional #335](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/issues/335)

La [auditoría de los nueve componentes](2026-12-02-evaluacion-local-nueve-componentes.md) y la [revalidación de Gateway e Inventario](2026-12-04-revalidacion-gateway-inventario.md) conservan los resultados y limitaciones de cada sesión.

| Función | Resultado | Entorno y evidencia |
| --- | --- | --- |
| Dashboard, control de stock, umbrales y traslados | FUNCIONA | El árbol publicado en Frontend `5f01d293d14719fc817ef028e0b16a18b7bfb81c` registró 148 pruebas unitarias de Inventario y 54 casos Playwright de Inventario y UX P0 con datos simulados. |
| Contrato HTTP de Inventario y operaciones de Ventas/Postventa | FUNCIONA | Backend local `a2183e7116b942a22a40ddcb1ab079f6c5820c1e`, 50 pruebas con Nest, repositorios en memoria y tokens de prueba. El SHA está verificado localmente y su consulta en GitHub devuelve HTTP 422. La [revalidación del 4 de diciembre](2026-12-04-revalidacion-gateway-inventario.md) documenta la procedencia del checkout. |
| Leer stock, modificar umbral global, recargar y recepcionar un traslado | FUNCIONA | El escenario 6 de la CI del merge verificó el umbral tras recarga y el traslado completado con cinco unidades recibidas y cinco de saldo en destino en PostgreSQL 17. |
| Importación terminal CSV y XLSX | FUNCIONA | Los escenarios 8b observaron `COMPLETED` tras 9546 ms y 5681 ms respectivamente y comprobaron los resultados en los tres dominios. Son tiempos observados en el entorno aislado. |

[Resultado integral del merge](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/actions/runs/47866539075) · [Log de la integración HTTP con PostgreSQL](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/actions/runs/47866539075/job/146794259876) · [Escenarios de la revisión ejecutada](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/blob/5f01d293d14719fc817ef028e0b16a18b7bfb81c/tests/e2e-real/eight-modules.real.spec.ts)

## Recorrido autenticado en el despliegue

El 7 de diciembre, el navegador abrió el panel publicado de Vercel y completó el inicio de sesión de G7 con verificación por correo. El cliente consultó el Gateway mediante el proxy del despliegue. Se observaron los siguientes resultados en la red del navegador.

| Función | Resultado | Evidencia |
| --- | --- | --- |
| Abrir Dashboard, alertas y ubicaciones | FUNCIONA | GET de dashboard, alertas y ubicaciones devolvieron HTTP 200. |
| Control de stock y Umbrales | FUNCIONA para lectura | GET de saldos administrativos y umbrales devolvieron HTTP 200. |
| Listar traslados con la cuenta de prueba | HTTP `403` observado. Permiso efectivo por verificar. | Abrir Inventario → Traslados tras autenticarse. Para una cuenta con `INVENTARIO_TRASLADOS_LEER` se espera HTTP `200`, incluso si la lista está vacía. La sesión observó `403` para Traslados y `200` para Ubicaciones. El resultado se registra como una denegación observada de causa pendiente, sin atribuirla a un defecto de G6. |
| Escrituras de umbral y recepción en el despliegue | NO PROBADO | La sesión consultó datos compartidos. Las escrituras de prueba y su persistencia se comprobaron en el entorno aislado indicado arriba. |

Quedan pendientes la verificación autenticada por acceso directo al Gateway de Chile, la identificación del SHA desplegado durante esa sesión y la verificación de los grants G7 efectivos por operación. Los SHA de las pruebas aisladas pertenecen a sus respectivas ejecuciones de CI.

### Evidencia disponible del navegador

Transcripción sanitizada de la salida de consola de la sesión Playwright del 7 de diciembre, sin artefacto original adjunto. Las líneas transcritas consignan método, ruta y estado HTTP.

```text
GET /api/v1/inventario/alertas 200
GET /api/v1/inventario/ubicaciones 200
GET /api/v1/inventario/traslados 403
GET /api/v1/inventario/ubicaciones 200
```

El material disponible permite identificar la fecha de la sesión, el trayecto Vercel → Gateway y los estados HTTP observados. La revisión de los artefactos conservados dejó sin recuperar la captura de Network, el HAR, el cuerpo de la respuesta, el identificador de correlación (`correlationId`) y la hora exacta con zona horaria. El permiso efectivo `INVENTARIO_TRASLADOS_LEER` de la cuenta sigue pendiente de comprobación con el responsable del entorno. Si se confirma que la cuenta tenía ese permiso en aquella sesión, corresponde investigar la denegación con la evidencia del Gateway.