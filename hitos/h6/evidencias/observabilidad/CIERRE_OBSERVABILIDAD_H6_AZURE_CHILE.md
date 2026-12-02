# Cierre H6-07 — Observabilidad, Alertas y Evidencias en Azure Chile

**Fecha de corte:** 2026-12-02 UTC (2026-12-01 PET)  
**Repositorio Backend desplegado:** `Taller-SW-Web/G6-Productos-Ofertas-backend`  
**SHA desplegado en `master`:** `95cb5fcaf90ea0c46a77109d6a1292d069508a66` (PR #354)  
**Resource Group:** `rg-g6-aca-chile` (`chilecentral`)  
**ACA Environment:** `env-g6-phase1-chile`  
**Estado H6-07:** `PARTIAL` (9/9 despliegues, telemetría 9/9, Workbook H6, `ALT-H6-01` dual, cobertura DLQ `19/19` con `ALT-H6-02`/`02B`/`02C` y destinatarios verificados `2/2` completados; pendiente únicamente la recepción de una alerta real por bloqueo de `test-notifications` en suscripción gratuita, además de capturas del Workbook / traza autenticada G7 opcionales antes del 12/12/2026)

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
     └──► Alertas DLQ (cobertura conjunta 19/19 colas):
            ├─ ALT-H6-02  (> 0, 16 colas limpias)
            ├─ ALT-H6-02B (> 1, 2 colas con 1 DLQ histórico)
            └─ ALT-H6-02C (> 2, 1 cola con 2 DLQ históricos)
               │
               ▼
     ag-g6-h6-observabilidad (2/2 destinatarios verificados, redactados aquí)
```

### Recursos Azure Monitor / Observabilidad en `rg-g6-aca-chile`

| Recurso | Nombre | Tipo ARM | Resource ID / Estado |
|---|---|---|---|
| Application Insights | `appi-g6-apim-chile` | `Microsoft.Insights/components` | `ingestionMode: LogAnalytics`, `retentionInDays: 90` |
| Log Analytics | `law-g6-apim-chile` | `Microsoft.OperationalInsights/workspaces` | Workspace ID `930e736b-ed6f-4e3a-b145-c60b3eeef893`, `retentionInDays: 30` |
| Workbook H6 | `h6-workbook-chile` | `Microsoft.Insights/workbooks` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/workbooks/3249dd56-6c4d-5278-b40a-b8806142c7c1` (`Succeeded`) |
| Action Group | `ag-g6-h6-observabilidad` | `Microsoft.Insights/actionGroups` | `/subscriptions/FEF42188-ACCD-4470-AE88-78F583EB4906/resourceGroups/rg-g6-aca-chile/providers/microsoft.insights/actionGroups/ag-g6-h6-observabilidad` (`enabled: true`) |
| Alerta HTTP 5xx | `ALT-H6-01` | `Microsoft.Insights/scheduledQueryRules` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/scheduledQueryRules/ALT-H6-01` (`enabled: true`) |
| Alerta Service Bus DLQ (16 limpias) | `ALT-H6-02` | `Microsoft.Insights/metricAlerts` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/metricAlerts/ALT-H6-02` (`enabled: true`) |
| Alerta Service Bus DLQ (2 con DLQ=1) | `ALT-H6-02B` | `Microsoft.Insights/metricAlerts` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/metricAlerts/ALT-H6-02B` (`enabled: true`) |
| Alerta Service Bus DLQ (1 con DLQ=2) | `ALT-H6-02C` | `Microsoft.Insights/metricAlerts` | `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/metricAlerts/ALT-H6-02C` (`enabled: true`) |

---

## 2. Tabla 9/9 de Despliegues Oficiales y Artefactos Originales (SHA `95cb5fcaf90ea0c46a77109d6a1292d069508a66`)

Todos los despliegues se ejecutaron con `otel_enabled=true`, `otel_sampling_ratio=0.1`, `gateway_route_profile=standard`, `pilot_self_review=false` y runner JIT efímero (`CLEANUP_VERIFIED`). La variable `AZURE_CHILE_DEPLOY_ENABLED` permanece en `false`.

### 2.1 Resumen de despliegues y smokes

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

### 2.2 Integridad y distinción de artefactos originales vs. resumen público

- **ZIP originales (`azure-receipt-*` / `azure-image-*`):** `gh run download` extrae automáticamente los archivos del contenedor ZIP al descargarlos y no conserva los `.zip` crudos en disco; por tanto, **no existen archivos `.zip` crudos en disco local**.
- **Archivos originales extraídos conservados en dos directorios locales (fuera del repositorio público):** Los **18 archivos originales extraídos** (9 `*.receipt` + 9 `image-*.txt`) se conservan localmente en `C:\Users\marec\G6-H6-Evidencias\h6-artifacts\` y en `scratch/h6-artifacts/` con sus tamaños y hashes SHA-256 verificados (no existe respaldo independiente adicional fuera del equipo local):
- **Resumen sanitizado público:** [`expediente-despliegues-9-servicios.json`](expediente-despliegues-9-servicios.json) consolida únicamente los metadatos públicos no sensibles de los 9 recibos.

| Run ID | Archivo extraído | Bytes | SHA-256 |
|---|---|---:|---|
| `46775538982` | `image-catalog-svc.txt` | 135 | `8eb6b1d36f258b07caf5fc535452cdbcb62fe1c9b8a332c73003b8a7f4bcf852` |
| `46775538982` | `catalog-svc.receipt` | 2076 | `03fd100ed612f714f09910b74aca20d7c2d5713bca352fbe2f1e579860deccf8` |
| `46782498887` | `image-taxonomy-svc.txt` | 136 | `3d47a5fb36d5060d7c7c5f05ab48012d1ef8e4e756737a8f44ef9b5b1d6c0f6f` |
| `46782498887` | `taxonomy-svc.receipt` | 2084 | `4be89efe301c3a935c00fb56f8925f5f6573f8d5e9ca6d00d153a0fce7c7df57` |
| `46783797746` | `image-pricing-svc.txt` | 135 | `79a5278d1e42359d4ae7494d454a7c265a34be41b9a5941eda4e22c4f2ec15bf` |
| `46783797746` | `pricing-svc.receipt` | 2076 | `f4f11f11284170ba7ac4953aa3e8c3453dae72df8f6fe350c0ca37158c428d47` |
| `46786526173` | `image-price-audit-svc.txt` | 139 | `553f5df2a6f3a27970cd88d3ea05c7156ffd64ee5ee5beb50df8339c84a8ed96` |
| `46786526173` | `price-audit-svc.receipt` | 2163 | `998b76c2f8fc29f983bda2558a30be742c0f9a2d6996dbe5b639c3f253b013a7` |
| `46788227270` | `image-inventory-svc.txt` | 137 | `57e6792f99ba751db41289201fb31b27c2bc8a348917eb0e369c16bcf3fe2dd2` |
| `46788227270` | `inventory-svc.receipt` | 2092 | `af6b8e629d581fbe4dff51548f1b80d605f929a85ea33a49cf03c46e031ade2f` |
| `46789433149` | `image-promotions-svc.txt` | 138 | `0733a9d3c0252e0f33c7620632c0171629ec47ed998a338dd480eca7bfe6d245` |
| `46789433149` | `promotions-svc.receipt` | 2100 | `09e8e177b4a8db4f7983762aa9d125c4e211ec9f92f55428ca76da2121ba3fb0` |
| `46790488426` | `image-combos-svc.txt` | 134 | `aab4cbf5c13b7d37546582f3d181b6d2903261adacf5025c529b6b400b41d4c3` |
| `46790488426` | `combos-svc.receipt` | 2068 | `87d03ebc3146d1bbbccd5281e639458ebd0e70c69630ce1a5b6e1e265bbf87ce` |
| `46791595825` | `image-bulk-svc.txt` | 132 | `5949d2e37fcaec1dde4762fc2d979123dbb3fe3049bd9791afa409762f3810b3` |
| `46791595825` | `bulk-svc.receipt` | 2052 | `ff8fa0d7b096e59b5c70b1702484b01c835af2fbf3c9561b16765845eb7be803` |
| `46793195849` | `image-api-gateway.txt` | 135 | `23daa425056b80e18809db8a7a68cd0c729c584c9151f4edef698e174a91f443` |
| `46793195849` | `api-gateway.receipt` | 2170 | `9a0d986607e8915abb6f547601fdf9e153d51690fab6d42b6c1a0955cc668c23` |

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
- **Límite declarado:** Con tráfico de smoke sin JWT de usuario G7 (`GET /health` `200`, `GET /api/v1/productos/administracion` `400 VALIDACION` / `401`) y sampling `0.1`, **no se observó** un `OperationId` compartido extremo a extremo `api-gateway -> microservicio -> postgresql` ni trazas de `ServiceBus` en `AppDependencies`. El chequeo de secretos cubrió `InstrumentationKey=` y `Bearer eyJ` en `AppTraces`, `AppRequests` y `AppDependencies` durante las últimas 4 horas (`Count = 0`).

---

## 4. Workbook H6 (`h6-workbook-chile`)

- Desplegado mediante `ops/observability/workbook.bicep` (`provisioningState: Succeeded`).
- Resource ID: `/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.Insights/workbooks/3249dd56-6c4d-5278-b40a-b8806142c7c1`.
- Propiedades verificadas por ARM: `displayName: "G6 H6 Observabilidad"`, `kind: "shared"`, `location: "chilecentral"`.
- Las capturas visuales del Portal Azure para la presentación del 12/12/2026 se obtienen directamente desde este Workbook en `appi-g6-apim-chile` / `law-g6-apim-chile`.

---

## 5. Action Group y Estado Real de Notificaciones

- **Action Group:** `ag-g6-h6-observabilidad` (`enabled: true`, `shortName: G6H6`), vinculado a `ALT-H6-01` y `ALT-H6-02`.
- **Destinatarios configurados (`status: Enabled`, `useCommonAlertSchema: true`, redactados en repositorio público):**
  - `axel`: `a***@gmail.com`
  - `marco`: `m***@unmsm.edu.pe`
- **Estado diferenciado:**
  - **VERIFICACIÓN DE DESTINATARIOS:** **COMPLETADA (2/2)** — Ambos propietarios aceptaron y completaron la verificación de sus direcciones (confirmado expresamente por el responsable G6; la API ARM de Azure no expone un campo separado de aceptación por correo más allá de `status: Enabled`, por lo que se registra la confirmación humana como evidencia diferenciada).
  - **PRUEBA OFICIAL DE NOTIFICACIONES (`az monitor action-group test-notifications create`):** **BLOQUEADA POR SUSCRIPCIÓN** — Azure devolvió `ERROR: (Conflict) Free subscription not supported` (Azure for Students). Este bloqueo de la API de prueba sintética no invalida la verificación ya completada de ambos correos ni exige migrar a suscripción de pago para cerrar el expediente.
  - **RECEPCIÓN DE UNA ALERTA REAL:** **NO CERTIFICADA** aún.

---

## 6. Diagnóstico y Propuestas Técnicas para `ALT-H6-01` y `ALT-H6-02`

### 6.1 `ALT-H6-01` (Errores HTTP 5xx) — Sensibilidad ante tráfico bajo e `ItemCount` real

- **Configuración ARM real aplicada:** `scheduledQueryRules@2023-12-01`, `enabled: true`, `severity: 2`, `evaluationFrequency: PT5M`, `windowSize: PT5M`, `2` de `2` períodos, `autoMitigate: true`, `metricMeasureColumn: "AlertScore"`, `operator: "GreaterThan"`, `threshold: 5.0`, `timeAggregation: "Maximum"`, dimensión `AppRoleName = *`, vinculada a `ag-g6-h6-observabilidad`.
- **Verificación real de `ItemCount` en `law-g6-apim-chile` (`ago(4h)`):**
  - `TotalStoredRows = 148`, `TotalWeightedRequests = 148`, `TotalStored5xx = 0`, `TotalWeighted5xx = 0`, `GlobalMinItemCount = 1`, `GlobalMaxItemCount = 1`.
  - En la instrumentación actual (`@azure/monitor-opentelemetry`, `G6_OTEL_SAMPLING_RATIO=0.1`), cada registro almacenado en `AppRequests` tiene **`ItemCount = 1`** (sin reescritura de peso a `10`). Por ello `sum(toint(ItemCount))` coincide exactamente con `count()` en el baseline observado (máximo de `6` registros/solicitudes ponderadas en 5 minutos en `api-gateway`).
- **Consulta KQL definitiva aplicada en Azure:** Evalúa conteos almacenados (`StoredRows`, `Stored5xx >= 2`) en tráfico bajo (`< 10` ponderadas) y tasa ponderada (`WeightedRequests >= 10`, `RawRate > 5 %`) en tráfico sostenido (evaluada en real con `AlertScore = 0` para los servicios activos):
  ```kusto
  AppRequests
  | extend Is5xx = toint(ResultCode) between (500 .. 599)
  | summarize
      StoredRows = count(),
      Stored5xx = countif(Is5xx),
      WeightedRequests = sum(toint(ItemCount)),
      Weighted5xx = sumif(toint(ItemCount), Is5xx)
    by bin(TimeGenerated, 5m), AppRoleName
  | extend RawRate = iff(WeightedRequests > 0, 100.0 * Weighted5xx / WeightedRequests, 0.0)
  | extend AlertScore = case(
      WeightedRequests >= 10, RawRate,
      StoredRows >= 1 and Stored5xx >= 2, 100.0,
      0.0
    )
  | project TimeGenerated, AppRoleName, AlertScore
  ```
- **Validación sintética local (5 escenarios con `ItemCount = 1`):**
  1. Cero tráfico (`0 req, 0 err` x2): **No alerta** (`False`).
  2. Un error aislado en tráfico bajo (`3 req, 1 err`, luego `4 req, 0 err`): **No alerta** (`False`, evita ruido).
  3. Varios errores en tráfico bajo (`4 req, 2 err` x2): Regla actual **No alerta** (falso negativo); regla propuesta **Sí alerta** (`AlertScore = 100.0 > 5.0`, `True`).
  4. Tráfico elevado sano (`100 req, 2 err` -> `2 %`): **No alerta** (`False`).
  5. Tráfico elevado con 5xx consecutivos (`20 req, 3 err` -> `15 %` x2): **Sí alerta** (`AlertScore = 15.0 > 5.0`, `True`).

### 6.2 `ALT-H6-02`, `ALT-H6-02B` y `ALT-H6-02C` (Service Bus DLQ) — Cobertura `19/19` aplicada (Opción B)

- **Baseline revalidado de las 19 colas (`g6-sb-h5-chile-261127`):** `16` colas con `dlq = 0` y `3` colas con `4` DLQ históricos preservados (`g6.combos.from.inventory`: `1`, `g6.promotions.from.inventory`: `2`, `g6.promotions.from.pricing`: `1`).
- **Configuración ARM real aplicada (unión verificada `19/19` colas, `0` alertas disparadas):**
  - `ALT-H6-02` (intacta): `enabled: true`, `16` colas limpias (`> 0`), `Maximum`, `PT1M` / `PT5M`, `autoMitigate: true`, `ag-g6-h6-observabilidad`.
  - `ALT-H6-02B`: `enabled: true`, `EntityName Include ["g6.combos.from.inventory", "g6.promotions.from.pricing"]`, `DeadletteredMessages > 1`, `Maximum`, `PT1M` / `PT5M`, `autoMitigate: true`, `ag-g6-h6-observabilidad`.
  - `ALT-H6-02C`: `enabled: true`, `EntityName Include ["g6.promotions.from.inventory"]`, `DeadletteredMessages > 2`, `Maximum`, `PT1M` / `PT5M`, `autoMitigate: true`, `ag-g6-h6-observabilidad`.
  - **Comportamiento stateful:** Detectan el cruce inicial del umbral (`1 -> 2` en B, `2 -> 3` en C), pero no garantizan avisos sucesivos mientras la alerta continúe en estado `Fired`.
  - **Costos de catálogo y cuotas (Azure for Students):** Según la tarifa pública de Azure Monitor Metric Alerts, las primeras `10` series temporales/mes son gratuitas y cada serie adicional cuesta `US$ 0.10/mes`. Con `ALT-H6-02` (`16` series) ya existen `6` series sobre la cuota gratuita; añadir `ALT-H6-02B` (`2` series) y `ALT-H6-02C` (`1` serie) suma `3` series (`~US$ 0.30/mes` estimado según tarifa de catálogo, cubierto por créditos estudiantiles; no constituye factura emitida).
  - **Plan de recuperación / reversión exacto:** Para revertir `ALT-H6-01`, restaurar desde la copia ARM previa (`alt-h6-01-backup.json`). Para revertir `ALT-H6-02B`/`C`, ejecutar `az monitor metrics alert delete -g rg-g6-aca-chile -n ALT-H6-02B` y `az monitor metrics alert delete -g rg-g6-aca-chile -n ALT-H6-02C` (sin afectar `ALT-H6-02` ni las colas).

---

## 7. Procedimiento de Respuesta ante Alertas

- **Ante `ALT-H6-01` (HTTP 5xx):** Identificar `AppRoleName` en `ag-g6-h6-observabilidad`/`h6-workbook-chile`, consultar `AppRequests` (`ResultCode >= 500`), `AppExceptions` y `AppDependencies` por `OperationId`, revisar revisiones ACA (`az containerapp revision list`) y aplicar rollback con el recibo correspondiente si procede.
- **Ante `ALT-H6-02` (Service Bus DLQ):** Identificar `EntityName` afectado, inspeccionar de forma no destructiva (`peek`) `DeadLetterReason` y `DeadLetterErrorDescription` sin purgar mensajes, verificar salud del consumidor ACA y corregir causa raíz antes de reencolar.

---

## 8. Costos, Riesgos, CI Docs y Pendientes Reales

- **CI oficial de Docs (`swagger-docs.yml`):** El PR `#168` se encuentra en **Ready for Review** y la ejecución oficial [`46798905819`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/actions/runs/46798905819) finalizó en **`SUCCESS`** (`Validar contrato y ambas alternativas Swagger`, `Verificar y empaquetar candidato Pages` y `validate-docs` en verde). *(Antecedente histórico: mientras el PR estuvo en Draft, la condición `if: github.event_name != 'pull_request' || github.event.pull_request.draft == false` omitió los checks como `SKIPPED` hasta pasarlo a Ready).*
- **Pendientes reales antes del 12/12/2026:**
  1. Recepción comprobada de una notificación real por correo (pendiente por bloqueo de `test-notifications` en suscripción gratuita).
  2. Complementarios para la presentación: capturas visuales del Workbook `h6-workbook-chile` en Azure Portal y traza autenticada con JWT G7.
