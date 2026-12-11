# Observabilidad Integral Hito 6 — G6 Productos y Ofertas

## 1. Matriz técnica 9/9 y estado real

| Servicio | HTTP entrante | HTTP saliente | PostgreSQL | Service Bus | Correlación W3C | Logs / Métricas | Pruebas locales | Estado Azure |
|---|---|---|---|---|---|---|---|---|
| `api-gateway` | `PASS` (`gateway-proxy.ts`) | `PASS` (`UndiciInstrumentation`) | `N/A` | `N/A` | `PARTIAL` (`trust=false` público; interno `PASS`) | `PASS` (`logFields`, `g6.http.*`) | `PASS` (`test:observability`) | Pendiente CD |
| `catalog-svc` | `PASS` (`runtime.mjs`) | `PASS` (`UndiciInstrumentation`) | `PASS` (`postgreSql`) | `PASS` (`observeReceiver`) | `PASS` | `PASS` | `PASS` (`test:observability`) | Pendiente CD |
| `taxonomy-svc` | `PASS` (`runtime.mjs`) | `PASS` (`UndiciInstrumentation`) | `PASS` (`postgreSql`) | `PASS` (`observeReceiver`) | `PASS` | `PASS` | `PASS` (`test:observability`) | Pendiente CD |
| `pricing-svc` | `PASS` (`pricing-http.error.ts`) | `PASS` (`UndiciInstrumentation`) | `PASS` (`postgreSql`) | `PASS` (`observeReceiver`) | `PASS` | `PASS` (`logFields`, `safe-logger.ts`) | `PASS` (`test:observability`) | Pendiente CD |
| `price-audit-svc` | `PASS` (`runtime.mjs`) | `PASS` (`UndiciInstrumentation`) | `PASS` (`postgreSql`) | `PASS` (`observeReceiver`) | `PASS` | `PASS` (`safe-logger.ts`) | `PASS` (`test:observability`) | Pendiente CD |
| `promotions-svc` | `PASS` (`runtime.mjs`) | `PASS` (`internal-http.ts` + G5) | `PASS` (`classifyPostgresError`) | `PASS` (`recordServiceBusSettlement`) | `PASS` | `PASS` (`emitOperationalEvent`) | `PASS` (`test:observability`) | Pendiente CD |
| `inventory-svc` | `PASS` (`runtime.mjs`) | `PASS` (`UndiciInstrumentation`) | `PASS` (`postgreSql`) | `PASS` (`observeReceiver`) | `PASS` | `PASS` (`sanitized-logger.ts`) | `PASS` (`test:observability`) | Pendiente CD |
| `combos-svc` | `PASS` (`runtime.mjs`) | `PASS` (`UndiciInstrumentation`) | `PASS` (`postgreSql`) | `PASS` (`observeReceiver`) | `PASS` | `PASS` | `PASS` (`test:observability`) | Pendiente CD |
| `bulk-svc` | `PASS` (`runtime.mjs`) | `PASS` (`UndiciInstrumentation`) | `PASS` (`postgreSql`) | `PASS` (`observeReceiver`) | `PASS` | `PASS` | `PASS` (`test:observability`) | Pendiente CD |

- **Instrumentación disponible por servicio:** implementada en los 9 servicios en rama `trabajo/castilla/h6-observabilidad-integral-v2` (PR #365).
- **Pruebas compartidas del SDK:** `npm run test:observability` (`22/22` tests compartidos sobre `runtime.mjs`, Workbook, sanitización y filtros). No equivale a 22 pruebas funcionales por microservicio.
- **Pruebas de integración específicas ejecutadas:** pendientes de ejecución completa en CI de GitHub Actions tras corrección de formato.
- **Evidencia histórica de Azure:** `env-g6-phase1-chile` configurado con `destination: "log-analytics"` hacia `law-g6-apim-chile`; alertas `ALT-H6-01..02C` verificadas habilitadas.
- **Nueva certificación Azure:** pendiente de merge a `master` y despliegue mediante CD oficial.

## 2. Correcciones implementadas

1. **P0-01 / OBS-09 (Service Bus):** `observeReceiver` no emite `message_processing_completed` por el mero retorno del callback; `CouponH5DeliveryHandler` emite `message_processing_completed` únicamente tras éxito del worker y `recordServiceBusSettlement` registra `complete`, `abandon` o `dead_letter`.
2. **P1-01 / P1-02 / OBS-01 (Promotions PostgreSQL):** `coupon-transactions.ts` y `coupon-h5-operations.ts` (`commandFor`, `processor.process`, `finish`) clasifican errores con `sqlstate` y `error_category` antes de `COUPON_COMMAND_FAILED`; `coupon-providers.ts` sustituye el listener silencioso del pool por eventos sanitizados con rate-limit.
3. **P1-03 / OBS-04 (Correlación W3C):** `api-gateway` mantiene `G6_OTEL_TRUST_INCOMING=false` por defecto para tráfico público directo (no confía en encabezados no autenticados como `x-g6-apim-trusted` u `ocp-apim-trace-location`); la continuidad exacta de `trace_id` desde APIM queda pendiente de un mecanismo de autenticación de origen. Los servicios internos preservan la propagación W3C desde `api-gateway`.
4. **P1-04 / OBS-02 (Telemetría segura):** `emitOperationalEvent` emite eventos independientes del sampling de spans y protege el flujo comercial ante fallos del exportador.
5. **P1-05 / OBS-03 / OBS-05 (HTTP y G5):** `recordOutgoingHttpEvent` y `G5CouponSnapshot` registran `upstream_service: "G5"`, `http_status`, `duration_ms` y fallos de validación; `g6.http.server.request.*` se inicializa tras `useMicrosoftOpenTelemetry(...)` cubriendo `finish` y `close` sin doble conteo.
6. **OBS-06 (Container Apps Logs):** `env-g6-phase1-chile` configurado con `destination: "log-analytics"` hacia `law-g6-apim-chile` (`customerId: 930e736b-ed6f-4e3a-b145-c60b3eeef893`).
7. **OBS-10 / OBS-11 (KQL y Alertas):** consulta ejecutable en `ops/observability/queries/operational-events.kql`; alertas `ALT-H6-01`, `ALT-H6-02`, `ALT-H6-02B`, `ALT-H6-02C` verificadas habilitadas (`enabled: true`).

## 3. Estado de colas DLQ (contadores observados, sin reprocesamiento)

- `g6.promotions.commands`: 15 mensajes en DLQ (pendiente conciliación individual).
- `g6.combos.from.inventory`: 2 mensajes en DLQ.
- `g6.promotions.from.inventory`: 2 mensajes en DLQ.
- `g6.promotions.from.pricing`: 1 mensaje en DLQ.

## 4. Limitaciones de Azure for Students

- `az monitor action-group test-notifications create` devuelve `Conflict: Free subscription not supported`.
