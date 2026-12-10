# Cierre de la auditoría funcional del Hito 6

Miguel Taco · 10 de diciembre de 2026 (Lima) · [Backend #335](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/issues/335)

Este corte reúne la [auditoría local de los nueve componentes](2026-12-02-auditoria-funcional-taco.md), la [revalidación de Gateway e Inventario](2026-12-04-revalidacion-gateway-inventario-taco.md) y la [prueba autenticada del 7 de diciembre](2026-12-07-inventario-y-bulk-taco.md). Cada informe conserva el alcance y el entorno de su sesión.

## Verificación integrada en GitHub Actions

El job **API real aislada con PostgreSQL 17** ejecutó 24 escenarios funcionales, 6 de exportación de Bulk y 1 de rechazo con la fuente de exportación sin configurar. Los escenarios usaron una instancia aislada, datos de prueba y autenticación G7 del entorno de CI. [Log del job](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/actions/runs/48620638373/job/149419893062)

| Repositorio participante | SHA de la ejecución |
| --- | --- |
| Frontend | `cbc7384c988577631cbf81ef4bc79755abdfd22c` |
| Backend | `12d206c432995bbb09f96802847136c5ecfa5bc2` |
| Docs | `9885c84e62283f79259e333cfbf41b697e5277f7` |

| Componente | Resultado | Flujo verificado en CI aislada |
| --- | --- | --- |
| API Gateway | FUNCIONA | Matriz positiva y negativa de acceso a los ocho proveedores, navegación con sesión, resiliencia y controles `401`/`403`. |
| Catalog | FUNCIONA | Alta de producto borrador desde la SPA y lectura de preparación tras restaurar sesión. |
| Taxonomy | FUNCIONA | Alta de categoría desde la SPA y consulta por ID tras recargar. |
| Pricing | FUNCIONA | Edición de precio con confirmación y persistencia tras recargar. |
| Price Audit | FUNCIONA | Cambio en Pricing propagado por Service Bus aislado y exportado a CSV hasta completar. |
| Promotions | FUNCIONA | Creación de promoción de cupón y de cupón asociado desde el formulario. |
| Inventory | FUNCIONA | Persistencia de umbral y recepción de traslado desde React, con comprobación del saldo de destino. |
| Combos | FUNCIONA | Alta de combo con dos SKU y comprobación de su composición tras recargar. |
| Bulk | FUNCIONA | Admisión `202`, procesamiento terminal CSV y XLSX, rechazo de CSV inválido y pruebas de exportación. |

## Alcance de UX entregado

| Prioridad | Entregado y fusionado | Seguimiento |
| --- | --- | --- |
| [P0 #114](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/issues/114) | Estados de carga con estructura contextual, manejo de errores, protección de borradores y de envíos duplicados, filtrado y estados terminales de Bulk. #124 amplía el alcance a recepción de Inventario y edición de precios. | La matriz conserva los formularios secundarios por cubrir y la comprobación visual con latencia de servicios desplegados. |
| [P1 #115](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/issues/115) | #124 cubre vacíos, navegación y foco por teclado, tabla de Inventario y protección al descartar recepción. #125 incorpora confirmaciones descartables y protege comprobantes y estados de conciliación en Taxonomía. | El recorrido por teclado cuenta con regresiones. La revisión humana con lector de pantalla queda pendiente de acreditación. |
| [P2 #116](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/issues/116) | #124 entrega favoritos y recuperación de filtros de Inventario. #125 añade el orden completo de los cuatro grupos de KPI, migración de preferencias, persistencia y restablecimiento con teclado. | La personalización se aplica a Inventario, guarda preferencias de la pestaña y ordena grupos de indicadores. |

[PR Frontend #119](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/119) · [PR Frontend #124](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/124) · [PR Frontend #125](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/125) · [Matriz de evidencias en el merge `0ed8d71`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/blob/0ed8d71d108eed2558097311ef29722baf0d91cd/docs/h6/evidencias-ui-ux/MATRIZ_EVIDENCIAS_UI_UX_H6.md)

## Verificación del merge y despliegue

Frontend #125 quedó fusionado en `0ed8d71d108eed2558097311ef29722baf0d91cd`. La integración aislada con PostgreSQL del merge terminó en éxito. También terminó la verificación del evento de Vercel asociado al SHA fusionado. [API aislada del merge](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/actions/runs/48652030851/job/149529741053) · [Verificación de Vercel](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/actions/runs/48652230490)

| Función | Resultado | Observación |
| --- | --- | --- |
| Lecturas administrativas en el despliegue | FUNCIONA para el alcance probado el 7 de diciembre | Dashboard, saldos y umbrales devolvieron HTTP `200` con la cuenta G7 en ese recorrido. |
| Lectura de Traslados en el despliegue | FALLA en la sesión del 7 de diciembre | `GET /api/v1/inventario/traslados` devolvió `403`. Para una cuenta habilitada con `INVENTARIO_TRASLADOS_LEER`, se espera HTTP `200` con la lista o una lista vacía. Queda confirmar la asignación efectiva con el responsable del entorno. |
| Revalidación autenticada de Traslados del 10 de diciembre | NO PROBADO | El inicio de sesión llegó al desafío MFA de G7. El plazo para introducir el código terminó antes de completar la autenticación y la consulta. Se conserva el último resultado de la sesión del 7 de diciembre. |
