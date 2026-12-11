# Observabilidad Integral Hito 6 — G6 Productos y Ofertas

## 1. Alcance y servicios cubiertos

Los nueve servicios backend comparten el runtime `ops/observability/runtime.mjs` (`@g6/observability`):

| Servicio | HTTP | PostgreSQL | Service Bus | Correlación W3C | Métricas | Logs |
|---|---|---|---|---|---|---|
| `api-gateway` | Sí | N/A | N/A | Sí (`trust=true` por defecto) | Sí (`g6.http.server.request.*`) | Sí |
| `catalog-svc` | Sí | Sí | Sí | Sí | Sí | Sí |
| `taxonomy-svc` | Sí | Sí | Sí | Sí | Sí | Sí |
| `pricing-svc` | Sí | Sí | Sí | Sí | Sí | Sí |
| `price-audit-svc` | Sí | Sí | Sí | Sí | Sí | Sí |
| `promotions-svc` | Sí | Sí + diagnóstico SQLSTATE | Sí + settlement explícito | Sí | Sí | Sí |
| `inventory-svc` | Sí | Sí | Sí | Sí | Sí | Sí |
| `combos-svc` | Sí | Sí | Sí | Sí | Sí | Sí |
| `bulk-svc` | Sí | Sí | Sí | Sí | Sí | Sí |

## 2. Esquema canónico de eventos operacionales

`emitOperationalEvent(event)` emite eventos estructurados a `g6.operational` independientemente del sampling de spans (`G6_OTEL_SAMPLING_RATIO=0.1`):

- `service`, `revision`, `environment`, `version`
- `event_name`, `operation_id`, `operation_stage`, `outcome`
- `http_status`, `duration_ms`, `upstream_service`
- `correlation_id`, `trace_id`, `span_id`, `message_id`
- `error_category`, `sqlstate` (5 caracteres válidos), `settlement_type` (`complete` | `abandon` | `dead_letter`), `delivery_count`

## 3. Correcciones clave implementadas

1. **OBS-01 / OBS-09 (Promotions y Service Bus):**
   - `classifyPostgresError` clasifica errores PostgreSQL sin exponer SQL ni parámetros (`connection_error`, `pool_exhausted`, `timeout`, `lock_conflict`, `query_error`, `transaction_error`, `permission_error`, `persistence_error`).
   - `observeReceiver` y `recordServiceBusSettlement` registran `message_received`, `message_processing_completed`, `message_processing_failed`, `message_completed`, `message_abandoned` y `message_dead_lettered`.
2. **OBS-03 (GET externo a G5 en Promotions):**
   - `InternalHttpReader` (`apps/promotions-svc/src/infrastructure/http/internal-http.ts`) y `G5CouponSnapshot` (`apps/promotions-svc/src/coupons/g5-coupon-snapshot.ts`) emiten eventos individuales con `upstream_service: "G5"`, `http_status`, `duration_ms` y distinción entre respuesta HTTP exitosa y fallo de validación del snapshot.
3. **OBS-04 (Correlación W3C APIM → Gateway → microservicios):**
   - `api-gateway` confía en `traceparent` W3C entrante por defecto (`G6_OTEL_TRUST_INCOMING ?? 'true'`), preservando `OperationId` / `trace_id` de extremo a extremo.
4. **OBS-05 (Métrica HTTP personalizada):**
   - `g6.http.server.request.count` y `g6.http.server.request.duration` se inicializan después de `useMicrosoftOpenTelemetry(...)` y se registran en `finish` / `writableFinished`.
5. **OBS-06 / OBS-10 (Logs y KQL):**
   - `env-g6-phase1-chile` configurado con destino `log-analytics` hacia `law-g6-apim-chile`.
   - Consultas KQL versionadas en `ops/observability/queries/operational-events.kql`.

## 4. Estado de colas DLQ (conciliación de solo lectura)

No se realizó purga ni reprocesamiento masivo:

- `g6.promotions.commands`: 15 mensajes en DLQ (requieren conciliación individual contra almacenamiento durable antes de cualquier reprocesamiento).
- `g6.combos.from.inventory`: 2 mensajes en DLQ.
- `g6.promotions.from.inventory`: 2 mensajes en DLQ.
- `g6.promotions.from.pricing`: 1 mensaje en DLQ.

## 5. Limitaciones de Azure for Students

- `az monitor action-group test-notifications create` devuelve `Conflict: Free subscription not supported`; la verificación de entrega de correo no puede ejecutarse por CLI en esta suscripción.
