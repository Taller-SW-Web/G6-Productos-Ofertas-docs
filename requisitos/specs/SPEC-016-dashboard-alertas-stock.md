# SPEC-016 — Dashboard analítico y alertas de stock

**Responsable:** Miguel Ángel Taco Zavala  
**Rama:** taco  
**Trazabilidad:** HU [HU-016](../hu/HU-016-dashboard-alertas-stock.md) | Wireframe [WF-016](..\..\ux\wireframes\flows\WF-016-dashboard-alertas-stock.md)

---

## 1. Objetivo

Dashboard de solo lectura para monitorear inventario por SKU vendible y ubicación.

## 2. Indicadores

- total de SKU vendibles;
- unidades físicas;
- unidades reservadas;
- unidades bloqueadas;
- unidades disponibles;
- SKU Disponibles;
- Stock bajo;
- Agotados;
- traslados pendientes;
- traslados con discrepancia.

## 3. Estados de disponibilidad

```text
available = max(on_hand - reserved - blocked, 0)

available = 0
-> AGOTADO

0 < available <= umbral_efectivo
-> STOCK_BAJO

available > umbral_efectivo
-> DISPONIBLE
```

## 4. Actualización

El dashboard consume:

```text
inventory.stock.changed
```

y recalcula indicadores después de cambios confirmados por:

- reserva;
- consumo;
- liberación;
- incidencia/bloqueo;
- rehabilitación;
- merma;
- reintegro;
- conciliación offline;
- recepción de traslado.

No publica eventos de Inventario ni modifica saldos.

## 5. Distribución por ubicación

Mostrar:

```text
on_hand
reserved
blocked
available
```

y cantidad de SKU por estado.

## 6. Traslados

El dashboard puede mostrar conteos/enlaces operativos de:

```text
EN_TRANSITO
RECIBIDO_PARCIAL
COMPLETADO_CON_DISCREPANCIA
```

La recepción se realiza en el flujo WF-015; el dashboard no ejecuta la mutación directamente.

## 7. Filtros

Producto, categoría, marca, SKU, ubicación y estado.

## 8. Fuera de alcance

- ventas;
- ranking de productos;
- edición directa de saldos;
- creación de reservas;
- recepción desde el dashboard;
- decisiones de empaque/despacho.
# Trazabilidad de contrato H5 (propuesta SEMIFINAL_G6)

El endpoint operativo `GET /inventario/dashboard` acepta únicamente `sku` y `locationId`; no se deben enviar ni tratar como aplicados los filtros `productoId`, `categoriaId` o `marcaId`. La evolución de esos filtros depende de un adaptador backend a la población vendible de Catalog mediante `POST /interno/productos/skus/filtrar`, pendiente de implementación y autorización G7. Mientras tanto, parámetros desconocidos responden `400 VALIDACION`.

Backend ya implementa y enruta `GET /inventario/alertas` (H01) y `GET /inventario/ubicaciones` (H02). El [OpenAPI 0.7.0-rc.3](../../contratos/http/openapi.yaml) registra ambas operaciones como `IMPLEMENTADO_BACKEND_PENDIENTE_VERIFICACION`.

El 7 de diciembre de 2026 se observó HTTP `200` en ambas lecturas con una sesión G7 mediante el proxy de Vercel hacia el Gateway. Quedan pendientes la verificación autenticada por acceso directo al Gateway de Chile, la identificación del SHA desplegado durante esa sesión y la verificación de los grants G7 efectivos por operación. [Informe del 7 de diciembre](../../hitos/h6/evidencias/auditoria-funcional/2026-12-07-revalidacion-inventario-bulk-y-despliegue.md#recorrido-autenticado-en-el-despliegue)
