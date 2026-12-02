# Cierre H6-07 — Observabilidad, Alertas y Evidencias en Azure Chile

**Fecha de corte:** 2026-12-02 UTC (2026-12-01 PET)  
**Repositorio Backend desplegado:** `Taller-SW-Web/G6-Productos-Ofertas-backend`  
**SHA desplegado en `master`:** `95cb5fcaf90ea0c46a77109d6a1292d069508a66` (PR #354)  
**Resource Group:** `rg-g6-aca-chile` (`chilecentral`)  
**ACA Environment:** `env-g6-phase1-chile`  
**Estado H6-07:** `PARTIAL` (telemetría 9/9, Workbook y alertas desplegadas/habilitadas; pendiente verificación humana de recepción de correo y prueba con tráfico autenticado/Service Bus si se requiere traza E2E completa antes del 12/12/2026)

---

## 1. Arquitectura de Observabilidad Desplegada

```text
  [Cliente / Smoke / Gateway Directo]
                  │ HTTPS
                  ▼
     api-gateway (Caddy + OTel)
                  │
     ┌────────────┴────────────┐
     ▼                         ▼
[8 Microservicios ACA]   [Service Bus Basic]
 (OTel Distro 0.1)       g6-sb-h5-chile-261127 (19 colas)
     │                         │
     │ W3C Trace / AppInsights │ Métricas Azure Monitor
     ▼                         │ (DeadletteredMessages)
appi-g6-apim-chile             │
 (retention: 90d)              │
     │                         │
     ▼                         ▼
law-g6-apim-chile ◄────────────┘
 (retention: 30d, dailyQuotaGb: -1)
     │
     ├──► Workbook: h6-workbook-chile ("G6 H6 Observabilidad")
     ├──► Alerta ALT-H6-01 (scheduledQueryRules: HTTP 5xx > 5%)
     └──► Alerta ALT-H6-02 (metricAlerts: DLQ > 0 en 16 colas limpias)
               │
               ▼
     ag-g6-h6-observabilidad (2 correos aprobados, redactados aquí)
```

### Recursos Azure Monitor / Observabilidad en `rg-g6-aca-chile`

| Recurso | Nombre | Tipo ARM | Resource ID / Estado |
|---|---|---|---|
| Application Insights | `appi-g6-apim-chile` | `Microsoft.Insights/components` | `ingestionMode: LogAnalytics`, `retentionInDays: 90` |
| Log Analytics | `law-g6-apim-chile` | `Microsoft.OperationalInsights/workspaces` | Workspace ID `930e736b-ed6f-4e3a-b145-c60b3eeef893`, `retentionInDays: 30` |
| Workbook H6 | `h6-workbook-chile` | `Microsoft.Insights/workbooks` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/workbooks/3249dd56-6c4d-5278-b40a-b8806142c7c1` (`Succeeded`) |
| Action Group | `ag-g6-h6-observabilidad` | `Microsoft.Insights/actionGroups` | `/subscriptions/FEF42188-ACCD-4470-AE88-78F583EB4906/resourceGroups/rg-g6-aca-chile/providers/microsoft.insights/actionGroups/ag-g6-h6-observabilidad` (`enabled: true`) |
| Alerta HTTP 5xx | `ALT-H6-01` | `Microsoft.Insights/scheduledQueryRules` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/scheduledQueryRules/ALT-H6-01` (`enabled: true`) |
| Alerta Service Bus DLQ | `ALT-H6-02` | `Microsoft.Insights/metricAlerts` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/metricAlerts/ALT-H6-02` (`enabled: true`) |

---

## 2. Tabla 9/9 de Despliegues Oficiales (SHA `95cb5fcaf90ea0c46a77109d6a1292d069508a66`)

Todos los despliegues se ejecutaron con `otel_enabled=true`, `otel_sampling_ratio=0.1`, `gateway_route_profile=standard`, `pilot_self_review=false` y runner JIT efímero (`CLEANUP_VERIFIED`). Los artefactos `azure-receipt-*` y `azure-image-*` fueron descargados y consolidados en [`expediente-despliegues-9-servicios.json`](expediente-despliegues-9-servicios.json). La variable `AZURE_CHILE_DEPLOY_ENABLED` permanece en `false`.

| # | Servicio | Run ID | Smoke Job | Revisión Previa | Revisión Activa (100 %) | Digest (`sha256:...`) | Estado ACA |
|---:|---|---|---|---|---|---|---|
| 1 | `catalog-svc` | `46775538982` | `143103562512` | `catalog-svc--0000007` | `catalog-svc--0000008` | `7b90db0f9cfb95247264ad6201339002de89685e9d186eac0d6b25e68d4c0bb8` | `Healthy` / `Running` |
| 2 | `taxonomy-svc` | `46782498887` | `143126818772` | `taxonomy-svc--0000008` | `taxonomy-svc--0000009` | `11d0bb01206d3b817d32dceb7f957013f2976ed0d75945e0b08c88c1eb0cb07c` | `Healthy` / `Running` |
| 3 | `pricing-svc` | `46783797746` | `143130346369` | `pricing-svc--0000010` | `pricing-svc--0000011` | `44863391e2e99f33ead07fc1d79d47a5fe24931161ba4b4a227891b4cb07ae71` | `Healthy` / `Running` |
| 4 | `price-audit-svc` | `46786526173` | `143141500664` | `price-audit-svc--0000004` | `price-audit-svc--0000005` | `45372cc91f12ff16d5ac0695d00e837c5567d765e853770d6bcf823e0834c6fc` | `Healthy` / `Running` |
| 5 | `inventory-svc` | `46788227270` | `143145570337` | `inventory-svc--0000005` | `inventory-svc--0000006` | `7fc54119ffee4a8d2359c4330be219cf1ecdfcae25e234487757f76610b461bd` | `Healthy` / `Running` |
| 6 | `promotions-svc` | `46789433149` | `143149480779` | `promotions-svc--0000012` | `promotions-svc--0000013` | `c9a6ed70d902f505f93c15f145a969364e991c6207f88f9a3b0beabf9af7d540` | `Healthy` / `Running` |
| 7 | `combos-svc` | `46790488426` | `143153468362` | `combos-svc--0000006` | `combos-svc--0000007` | `049f6ee0a51f59cb6690b4bca8678341236ef120155363da336d0956573ed9a0` | `Healthy` / `Running` |
| 8 | `bulk-svc` | `46791595825` | `143158424170` | `bulk-svc--0000005` | `bulk-svc--0000006` | `914d03709505d2b98f7715e26f182c5753f2b1bb1e38d528342f1503e89d2302` | `Healthy` / `Running` |
| 9 | `api-gateway` | `46793195849` | `143162583864` | `api-gateway--0000007` | `api-gateway--0000008` | `0498d3ef5cde03dc8dd9718bb6abdbefbe035b9ceecc1015b3c3a881e3570125` | `Healthy` / `Running` |

*Nota operativa R16:* Antes del despliegue `46786526173`, se desactivó de forma controlada la revisión duplicada `price-audit-svc--0000002` (0 % tráfico), quedando `price-audit-svc--0000005` como única revisión activa y consumidora R16 tras el CD. En `api-gateway` se preservó el label `g5-h5` (`api-gateway--0000002`, peso `0`).

---

## 3. Evidencias de OpenTelemetry y Consultas KQL Reproducibles

### 3.1 Cobertura real en `law-g6-apim-chile` (`ago(4h)`, corte `2026-12-02T02:32:10Z`)

| `AppRoleName` | `AppRequests` | `Errors5xx` | `AppTraces` | `AppMetrics` | `AppDependencies` | Ventana UTC observada (`AppTraces`) |
|---|---:|---:|---:|---:|---:|---|
| `api-gateway` | 3 | 0 | 39 | 37 | 0 | `02:15:22Z` – `02:32:05Z` |
| `bulk-svc` | 11 | 0 | 55 | 436 | 417 | `02:06:22Z` – `02:31:40Z` |
| `catalog-svc` | 28 | 0 | 620 | 2915 | 13602 | `00:10:05Z` – `02:31:58Z` |
| `combos-svc` | 9 | 0 | 78 | 188 | 0 | `01:55:09Z` – `02:31:58Z` |
| `inventory-svc` | 5 | 0 | 150 | 907 | 1244 | `01:37:22Z` – `02:32:10Z` |
| `price-audit-svc` | 9 | 0 | 150 | 317 | 0 | `01:28:17Z` – `02:32:05Z` |
| `pricing-svc` | 19 | 0 | 207 | 1583 | 3617 | `01:04:29Z` – `02:31:47Z` |
| `promotions-svc` | 5 | 0 | 98 | 269 | 92 | `01:46:16Z` – `02:32:04Z` |
| `taxonomy-svc` | 17 | 0 | 306 | 2028 | 4741 | `00:57:21Z` – `02:32:09Z` |

### 3.2 Consultas KQL verificadas

```kusto
// 1. Cobertura, volumen y errores 5xx por servicio
AppRequests
| where TimeGenerated > ago(4h)
| summarize Requests=count(), Errors5xx=countif(toint(ResultCode) >= 500), AvgMs=round(avg(DurationMs), 1) by AppRoleName
| order by AppRoleName asc

// 2. Dependencias registradas (PostgreSQL, HTTP, Microsoft.AAD)
AppDependencies
| where TimeGenerated > ago(4h)
| summarize Deps=count() by AppRoleName, DependencyType, Target
| order by AppRoleName asc, Deps desc

// 3. Verificación sanitizada de ausencia de secretos en telemetría
union AppTraces, AppRequests, AppDependencies
| where TimeGenerated > ago(4h)
| where tostring(Properties) has "InstrumentationKey=" or tostring(Properties) has "Bearer eyJ"
| summarize Count=count()
// Resultado observado: Count = 0
```

### 3.3 Alcance real y límites de correlación observados

- **Correlación verificada:** Se registraron `OperationId` válidos en `AppRequests` (ej. `daf6a6f2ebd0aef72c7c3ccd0b793d99` en `api-gateway GET /health`) y registros `G6_OPERATION` en `AppTraces` con `service`, `version` (`95cb5fc...`) y `environment: azure-chile`.
- **Límite declarado (sin exageración):** Con tráfico de smoke sin JWT de usuario G7 (`GET /health` `200`, `GET /api/v1/productos/administracion` `400 VALIDACION` / `401`) y sampling `0.1`, **no se observó** un `OperationId` compartido extremo a extremo `api-gateway -> microservicio -> postgresql` ni trazas de `ServiceBus` en `AppDependencies`. El chequeo de secretos cubrió `InstrumentationKey=` y `Bearer eyJ` en `AppTraces`, `AppRequests` y `AppDependencies` durante las últimas 4 horas (`Count = 0`).

---

## 4. Workbook H6 (`h6-workbook-chile`)

- Desplegado mediante `ops/observability/workbook.bicep` (`provisioningState: Succeeded`).
- Resource ID: `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/workbooks/3249dd56-6c4d-5278-b40a-b8806142c7c1`.
- Propiedades verificadas por ARM: `displayName: "G6 H6 Observabilidad"`, `kind: "shared"`, `location: "chilecentral"`.
- Las capturas visuales del Portal Azure para la presentación del 12/12/2026 pueden tomarse directamente abriendo este Workbook en `appi-g6-apim-chile` / `law-g6-apim-chile`.

---

## 5. Action Group y Alertas Reales (`ALT-H6-01` y `ALT-H6-02`)

### 5.1 Action Group `ag-g6-h6-observabilidad`

- **Estado:** `enabled: true`, `shortName: G6H6`.
- **Destinatarios aprobados (redactados en repositorio público):**
  - `axel`: `a***@gmail.com` (`status: Enabled`, `useCommonAlertSchema: true`)
  - `marco`: `m***@unmsm.edu.pe` (`status: Enabled`, `useCommonAlertSchema: true`)
- **Prueba oficial `az monitor action-group test-notifications create`:** Bloqueada por la suscripción Azure (`ERROR: (Conflict) Free subscription not supported`). No se ha confirmado aún recepción de correo en bandeja.

### 5.2 Alerta `ALT-H6-01` (Errores HTTP 5xx)

- **Fuente:** `law-g6-apim-chile` (`Microsoft.Insights/scheduledQueryRules@2023-12-01`).
- **Condición:** `ErrorRate > 5` (5 %) por `AppRoleName`, evaluado cada `PT5M` en ventana `PT5M`, `2` de `2` períodos consecutivos, `severity: 2`, `autoMitigate: true`.
- **Filtro de volumen:** `Requests >= 10` muestreados por ventana de 5 minutos.
- **Justificación de baseline (provisional):** En el baseline real de 4 horas (`AppRequests`), el máximo por bin de 5 minutos fue de `6` requests (`api-gateway`, `0` errores 5xx, `0 %`). El umbral `>= 10` requests y `> 5 %` es **explícitamente provisional** para evitar falsas alarmas por bajo volumen de health/smoke; se recalibrará tras tráfico productivo sostenido.
- **Estado:** `enabled: true`, `0` alertas disparadas en `Microsoft.AlertsManagement/alerts`.

### 5.3 Alerta `ALT-H6-02` (Service Bus DLQ)

- **Fuente:** `g6-sb-h5-chile-261127` (`Microsoft.Insights/metricAlerts@2018-03-01`, métrica `DeadletteredMessages`, agregación `Maximum`, `threshold > 0`, `PT1M` / `PT5M`, `severity: 2`, `autoMitigate: true`).
- **Limitación técnica verificada:** Las métricas nativas de `Microsoft.ServiceBus/namespaces` exponen `DeadletteredMessages` como conteo acumulado (gauge), no como delta de mensajes nuevos.
- **Preservación de los 4 DLQ históricos:** Actualmente existen 4 mensajes DLQ históricos preservados en 3 colas (`g6.combos.from.inventory`: `1`, `g6.promotions.from.inventory`: `2`, `g6.promotions.from.pricing`: `1`) y `0` en las otras 16 colas.
- **Diseño aplicado:** `ALT-H6-02` filtra `EntityName` sobre las **16 colas limpias** (baseline `0`), evitando falsas alarmas repetitivas sobre los 4 DLQ históricos.
- **Alternativa soportada más sencilla:** Una vez revisados/drenados los 4 mensajes históricos con autorización operativa, ampliar `EntityName` a `*` (todas las 19 colas) sin crear infraestructura adicional ni Diagnostic Settings de pago.

---

## 6. Procedimiento de Respuesta ante Alertas

- **Ante `ALT-H6-01` (HTTP 5xx > 5 %):**
  1. Identificar `AppRoleName` afectado en `ag-g6-h6-observabilidad` / `h6-workbook-chile`.
  2. Consultar `AppRequests` (`ResultCode >= 500`), `AppExceptions` y `AppDependencies` filtrando por `OperationId` en `law-g6-apim-chile`.
  3. Verificar salud de revisiones en `rg-g6-aca-chile` (`az containerapp revision list`) y, si corresponde a un despliegue reciente, ejecutar el procedimiento de rollback con el recibo del artefacto correspondiente.
- **Ante `ALT-H6-02` (Service Bus DLQ > 0):**
  1. Identificar la cola (`EntityName`) afectada en `g6-sb-h5-chile-261127`.
  2. Inspeccionar de forma no destructiva (`peek`) el `DeadLetterReason` y `DeadLetterErrorDescription` sin purgar ni alterar mensajes.
  3. Verificar salud del consumidor ACA y corregir la causa raíz antes de reencolar/procesar manualmente.

---

## 7. Costos Incrementales Estimados, Riesgos y Pendientes

- **Costos incrementales:**
  - `ag-g6-h6-observabilidad`: sin costo fijo relevante (notificaciones por correo dentro de cuota gratuita).
  - `h6-workbook-chile`: sin costo adicional de recurso (consulta sobre `law-g6-apim-chile`).
  - `ALT-H6-01` (`scheduledQueryRules` cada 5 min) y `ALT-H6-02` (`metricAlerts` 16 series de dimensión): costo mensual marginal estimado bajo (orden de pocos dólares/mes en Azure Monitor; sujeto a créditos de suscripción).
  - `samplingRatio = 0.1` en los 9 servicios mantiene controlado el volumen de ingestión en `law-g6-apim-chile`.
- **Pendientes reales:**
  1. Confirmar recepción de correo cuando ocurra una evaluación real o al migrar de suscripción gratuita (debido a `Conflict: Free subscription not supported` en `test-notifications`).
  2. Capturar pantallazos del Workbook `h6-workbook-chile` en Azure Portal para las diapositivas del 12/12/2026.
  3. Ejecutar una prueba autenticada Gateway → microservicio → PostgreSQL/Service Bus con JWT G7 si se desea acreditar una traza distribuida multi-salto completa.
