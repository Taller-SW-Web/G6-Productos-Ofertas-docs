# Revalidación de Inventario y Bulk del 7 de diciembre

Miguel Taco · [Auditoría funcional #335](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/issues/335)

La [auditoría de los nueve componentes](2026-12-02-auditoria-funcional-taco.md) y la [revalidación de Gateway e Inventario](2026-12-04-revalidacion-gateway-inventario-taco.md) conservan los resultados y limitaciones de cada sesión.

| Función | Resultado | Entorno y evidencia |
| --- | --- | --- |
| Dashboard, control de stock, umbrales y traslados | FUNCIONA | El árbol publicado en Frontend `5f01d293d14719fc817ef028e0b16a18b7bfb81c` registró 148 pruebas unitarias de Inventario y 54 casos Playwright de Inventario y UX P0 con datos simulados. |
| Contrato HTTP de Inventario y operaciones de Ventas/Postventa | FUNCIONA | Backend local `a2183e7116b942a22a40ddcb1ab079f6c5820c1e`, 50 pruebas con Nest, repositorios en memoria y tokens de prueba. |
| Leer stock, modificar umbral global, recargar y recepcionar un traslado | FUNCIONA | El escenario 6 de la CI del merge verificó el umbral tras recarga y el traslado completado con cinco unidades recibidas y cinco de saldo en destino en PostgreSQL 17. |
| Importación terminal CSV y XLSX | FUNCIONA | Los escenarios 8b observaron `COMPLETED` tras 9546 ms y 5681 ms respectivamente y comprobaron los resultados en los tres dominios. Son tiempos observados en el entorno aislado. |

[Resultado integral del merge](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/actions/runs/47866539075) · [Log de la integración HTTP con PostgreSQL](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/actions/runs/47866539075/job/146794259876) · [Escenarios de la revisión ejecutada](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/blob/5f01d293d14719fc817ef028e0b16a18b7bfb81c/tests/e2e-real/eight-modules.real.spec.ts)

## Recorrido autenticado en el despliegue

El 7 de diciembre, el navegador abrió el panel publicado de Vercel y completó el inicio de sesión de G7 con verificación por correo. El cliente consultó el Gateway mediante el proxy del despliegue. Se observaron los siguientes resultados en la red del navegador.

| Función | Resultado | Evidencia |
| --- | --- | --- |
| Abrir Dashboard, alertas y ubicaciones | FUNCIONA | GET de dashboard, alertas y ubicaciones devolvieron HTTP 200. |
| Control de stock y Umbrales | FUNCIONA para lectura | GET de saldos administrativos y umbrales devolvieron HTTP 200. |
| Listar traslados con la cuenta de prueba | FALLA para este recorrido | Abrir Inventario → Traslados tras autenticarse. Esperado para un gestor habilitado con la capacidad de lectura, respuesta 200 con la lista o un resultado vacío. Obtenido, HTTP 403 en GET /api/v1/inventario/traslados, mientras ubicaciones devolvió 200. El contrato exige INVENTARIO_TRASLADOS_LEER. Queda por verificar la asignación efectiva con el responsable del entorno. |
| Escrituras de umbral y recepción en el despliegue | NO PROBADO | La sesión consultó datos compartidos. Las escrituras de prueba y su persistencia se comprobaron en el entorno aislado indicado arriba. |

La CI identifica el árbol del merge. Durante este recorrido el despliegue no expuso un SHA verificado en la interfaz.