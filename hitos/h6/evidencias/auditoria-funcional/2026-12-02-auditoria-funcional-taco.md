# Auditoría Funcional Integral H6 — Issue #335

**Responsable:** Miguel Taco (`@MiguelTacoZavala`)  
**Fecha de sesión:** 2026-12-02  
**Referencia:** Backend [#335](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/issues/335) · Requisitos `H6-04` (25%) y `H6-05` (15%) · Guía [`ENTORNO_LOCAL_PARA_PRUEBAS.md`](../../ENTORNO_LOCAL_PARA_PRUEBAS.md)

## SHAs participantes en esta sesión

- **Backend:** `5f2d633745f29f39deae97fd59ffdb047187a5e5` (rama `taco` actualizada con `origin/master` `3ca8e561`)
- **Frontend:** `d4416268d6d0c0840e4e5a45101bb6104001e5f6` (rama `taco` actualizada con `origin/master` `d2ee80e`)
- **Docs:** `a73f373812e4d6c5f32af09de88556f7098f0915` (rama `taco` actualizada con `origin/master` `d853722`)

## Entorno y límites de ejecución observados

- **Sistema operativo / runtime:** Windows 11, Node.js `v22.16.0`, npm `11.12.1`, Python `3.12.7`.
- **Bloqueos locales reales:**
  - **Docker Desktop Linux Engine:** no disponible en esta sesión (`//./pipe/dockerDesktopLinuxEngine` inexistente), por lo que no se pudo iniciar `g6-pg17-local` ni el Service Bus Emulator.
  - **PowerShell 7 (`pwsh`):** no instalado en `PATH` (solo Windows PowerShell 5.1), por lo que `ops/local-db/instalar-local.ps1` rechaza ejecución por `#requires -Version 7.0`.
  - **Node.js `v22.16.0` vs `engines` (`^22.22.3 || >=24.15.0`):** `npm ci`, `oxlint`, `tsc --build` y `3018` pruebas Vitest pasaron, pero `apps/api-gateway/test/generate-routes.spec.ts` falló en un caso al importar `contract-routes.ts` sin `--experimental-strip-types`.
- **Separación de alcance:** Se distingue explícitamente entre verificación **compilación/unitaria local**, **runtime HTTP local sin BD**, **UI en modo `mock`** y **pendiente de PostgreSQL 17 / Service Bus / G7 / Azure**. Ningún mock o test unitario se presenta como integración real.

---

## Matriz de los 9 componentes y funcionalidades auditadas

| Componente | Función / Alcance verificado | Resultado | Observación (distinguiendo modo local / mock / bloqueo) |
|---|---|---|---|
| **API Gateway** (`:3000` / probado en `:3199`) | Compilación (`tsc --build`) y arranque local en `SIMULATED_AUTH` | **FUNCIONA** | Arrancó localmente (`APPLICATION_STARTED`); `GET /api/v1/productos` y `GET /api/v1/inventario/disponibilidad/comercial` sin token devuelven `401 TOKEN_INVALIDO` con `X-Correlation-Id`; ruta inexistente devuelve `404`. |
| **API Gateway** | `GET /health/ready` sin upstreams configurados | **FUNCIONA** | Devuelve `503 {"status":"not_ready","coverage":"partial"}` detallando los 8 servicios como `not_configured`, sin falso saludable. |
| **API Gateway** | Suite unitaria/contractual (`vitest run apps/api-gateway`) | **FALLA (entorno Node)** | `137/138` PASS. **1 falla reproducible:** `apps/api-gateway/test/generate-routes.spec.ts:232` (`adds only the approved Bulk correlation route from OpenAPI rc.3`). Causa raíz confirmada: `generate-routes.mjs` ejecuta `import('.../contract-routes.ts')` sobre Node `v22.16.0` (`ERR_UNKNOWN_FILE_EXTENSION`), mientras `package.json` exige `^22.22.3 || >=24.15.0`. |
| **API Gateway** | Enrutamiento autenticado HTTP con G7 (`AUTH_ISSUER`/JWKS) y CORS real hacia upstreams | **NO PROBADO** | Sin `AUTH_ISSUER`/JWKS local de G7 ni upstreams de negocio conectados por falta de PostgreSQL local. |
| **Catalog** (`catalog-svc`) | Compilación (`tsc --build`), lint (`oxlint`) y pruebas unitarias/contractuales | **FUNCIONA** | `54/54` archivos, `728/728` tests PASS. |
| **Catalog** | Arranque sin PostgreSQL ni TLS | **FUNCIONA** | Falla rápido de forma segura (`APPLICATION_START_FAILED`) cuando faltan variables de BD/TLS. |
| **Catalog** | UI en Frontend (`VITE_DATA_MODE=mock`: listado, filtros, detalle, preparación, variantes) | **FUNCIONA (mock)** | Playwright `@smoke` PASS (`catalog.spec.ts`, `admin-performance.spec.ts`). |
| **Catalog** | Endpoints HTTP contra PostgreSQL con `PGSSLMODE=verify-full` y Service Bus | **NO PROBADO** | Sin PostgreSQL TLS ni Docker activo en esta sesión. |
| **Taxonomy** (`taxonomy-svc`) | Compilación (`tsc --build`), lint y suite unitaria (`vitest run apps/taxonomy-svc`) | **FUNCIONA** | `34/34` archivos, `377/377` tests PASS; arranque sin BD falla rápido (`APPLICATION_START_FAILED`). |
| **Taxonomy** | UI en Frontend (`VITE_DATA_MODE=mock`: categorías, marcas, características, tipos, SEO) | **FUNCIONA (mock)** | Playwright `@smoke` PASS (`taxonomy-ui.spec.ts`, `g6-mock-persistence.spec.ts`). |
| **Taxonomy** | Endpoints HTTP reales y cola Service Bus | **NO PROBADO** | Requiere PostgreSQL TLS/CA y broker activo. |
| **Pricing** (`pricing-svc`) | Compilación (`tsc --build`), lint y suite unitaria (`vitest run apps/pricing-svc`) | **FUNCIONA** | `26/26` archivos, `364/364` tests PASS; arranque sin `DATABASE_URL` falla rápido con mensaje estructurado de configuración. |
| **Pricing** | UI en Frontend (`VITE_DATA_MODE=mock`: consulta vigente, herencia/override, importación) | **FUNCIONA (mock)** | Playwright `@smoke` PASS (`pricing.spec.ts`). |
| **Pricing** | Runtime HTTP local contra `g6_local` (`54329`) y Service Bus Emulator | **NO PROBADO** | Docker Desktop Linux Engine no disponible en esta sesión (`//./pipe/dockerDesktopLinuxEngine`). |
| **Price Audit** (`price-audit-svc`) | Compilación (`tsc --build`), lint y suite unitaria (`vitest run apps/price-audit-svc`) | **FUNCIONA** | `14/14` archivos, `170/170` tests PASS; arranque sin `DATABASE_URL` falla rápido de forma controlada. |
| **Price Audit** | UI en Frontend (`VITE_DATA_MODE=mock`: bitácora readonly, paginación, filtros, export CSV/PDF) | **FUNCIONA (mock)** | `tests/price-audit.spec.ts`: **27/27 PASS**. |
| **Price Audit** | Consumo Service Bus desde `pricing-svc` en `g6_local` | **NO PROBADO** | Sin Docker Desktop ni `pwsh 7` disponibles en esta sesión (cubierto previamente por López en `2026-12-01-pricing-price-audit.md`). |
| **Promotions** (`promotions-svc`) | Compilación (`tsc --build`), lint y suite unitaria (`vitest run apps/promotions-svc`) | **FUNCIONA** | `43/43` archivos, `498/498` tests PASS; arranque sin `PG*`/TLS falla rápido listando las 9 variables requeridas (`CONFIGURATION_INVALID`). |
| **Promotions** | UI en Frontend (`VITE_DATA_MODE=mock`: campañas, cupones, recomendaciones) | **FUNCIONA (mock)** | Playwright `@smoke` PASS (`campaigns.spec.ts`). |
| **Promotions** | Persistencia PostgreSQL TLS y mensajería Service Bus | **NO PROBADO** | Requiere PostgreSQL TLS y Service Bus activo. |
| **Inventory** (`inventory-svc`) | Compilación (`tsc --build`), lint y pruebas unitarias/H5 (`INV-03`, `INT-02` mock, `PERF-03`, `TAC-A04`) | **FUNCIONA** | `38/38` archivos no-Docker PASS (`450` tests PASS, `68` skipped que requieren Docker/PG17); `apps/inventory-svc/test/h5/` `26/26` PASS. |
| **Inventory** | Arranque HTTP local aislado (`:3205`) sin BD | **FUNCIONA** | `GET /health` responde `200 {"status":"ok","service":"inventory-svc"}`; mapea todas las rutas HTTP/internas; reporta en log que PostgreSQL no está configurado para readiness (`/health/readiness`) ni RabbitMQ/AMQP en `5675`. |
| **Inventory** | UI en Frontend (`VITE_DATA_MODE=mock`: stock, alertas, dashboard, umbrales, traslados) | **FUNCIONA (mock)** | Playwright `@smoke` PASS (`inventory.spec.ts`). |
| **Inventory** | Persistencia real PG17 (`inventory.real.integration.spec.ts`) y Service Bus | **NO PROBADO (local)** | Omitido localmente por falta de Docker Desktop (validado en CI PG17 en el repo Backend). |
| **Combos** (`combos-svc`) | Compilación (`tsc --build`), lint y suite unitaria (`vitest run apps/combos-svc`) | **FUNCIONA** | `13/13` archivos, `99/99` tests PASS; arranque sin env falla rápido indicando variables inválidas (`Configuración combos-svc inválida`). |
| **Combos** | UI en Frontend (`VITE_DATA_MODE=mock`: listado, detalle, disponibilidad informativa) | **FUNCIONA (mock)** | Playwright `@smoke` PASS (`combos.smoke.spec.ts`). |
| **Combos** | Persistencia PostgreSQL TLS y comunicación real con Catalog/Pricing | **NO PROBADO** | Requiere PostgreSQL TLS y servicios upstream levantados. |
| **Bulk** (`bulk-svc`) | Compilación (`tsc --build`), lint, arranque HTTP local (`:3208`) y pruebas unitarias | **FUNCIONA** | `26/26` archivos no-Docker PASS (`188` PASS, `39` skipped por PG/Docker). Arranca HTTP local: `GET /health` → `200 {"status":"ok","service":"bulk-svc"}`, `GET /health/ready` → `503 {"status":"not_ready","reason":"DATABASE_NOT_CONFIGURED"}`. |
| **Bulk** | UI en Frontend (`VITE_DATA_MODE=mock`: selección, revisión, admisión `202`, progreso) | **FUNCIONA (mock)** | Playwright `@smoke` PASS (`bulk.spec.ts`). |
| **Bulk** | Importación/exportación real E2E con PostgreSQL, Storage y Service Bus | **NO PROBADO** | Sin Docker Desktop ni bucket/Storage local. |
| **Transversal (Observabilidad)** | Pruebas `@g6/observability` (`npm run test:observability`) | **FUNCIONA** | `8/8` tests PASS (sanitizador, Workbook, alertas 5xx, 19 colas). |

---

## Detalle de hallazgo reproducible (Gateway CLI / Node `v22.16.0`)

- **Componente:** `api-gateway` (`apps/api-gateway/test/generate-routes.spec.ts:232`).
- **Esperado:** `spawnSync(process.execPath, [scriptPath, specPath, 'conciliarImportacionGeneralPorCorrelacion', '--add'])` termina con `exit 0`.
- **Obtenido:** Termina con `exit 1` (`ERR_UNKNOWN_FILE_EXTENSION` al importar `apps/api-gateway/src/routing/contract-routes.ts` desde `generate-routes.mjs` en Node `v22.16.0`).
- **Reproducción:**
  1. En Windows con Node `v22.16.0`, ejecutar `npx vitest run apps/api-gateway/test/generate-routes.spec.ts`.
  2. El caso `adds only the approved Bulk correlation route from OpenAPI rc.3` falla porque el script ejecuta `await import(pathToFileURL(output).href)` sobre un `.ts` sin `--experimental-strip-types`.
- **Recomendación (para responsables en `#332` o entorno):** Validar con Node `22.22.3` exacto (según `ENTORNO_LOCAL_PARA_PRUEBAS.md`) o evaluar pasar `--experimental-strip-types` / evitar importar `.ts` directo desde `.mjs` en `generate-routes.mjs` si se desea compatibilidad con Node `22.16`.

## Resumen de verificación ejecutada en esta sesión

- Backend: `npm ci` (`0`), `npm run lint` (`0 warnings, 0 errors`, 918 archivos), `npm run build:all` (`exit 0`), `npm run test:observability` (`8/8 PASS`), `npx vitest run` (`262` archivos PASS, `1` FAIL en `generate-routes.spec.ts` por Node `22.16.0`, `2` skipped PG/Docker; `3018` tests PASS, `1` FAIL, `107` skipped).
- Frontend (`VITE_DATA_MODE=mock`): `npm ci` (`0`), `npm run typecheck` (`exit 0`), `npm run lint` (`exit 0`), `npm run test` (suites unitarias Combos `299`, Bulk `101`, Inventory, Pricing, Taxonomy, Release Policy — todas PASS), `npx playwright test --grep "@smoke"` (`10/10 PASS`), `npx playwright test tests/price-audit.spec.ts` (`27/27 PASS`).

## Próximos pasos sugeridos para completar el recorrido local real

1. Iniciar Docker Desktop (WSL2 Linux Engine) e instalar PowerShell 7 (`pwsh`) en el equipo de prueba para ejecutar `ops/local-db/instalar-local.ps1` y levantar `pricing-svc` + `price-audit-svc` + `Service Bus Emulator`.
2. Para `catalog-svc`, `taxonomy-svc`, `promotions-svc` y `combos-svc`, coordinar con los responsables principales (`#332`) la disponibilidad de PostgreSQL local con TLS/CA para validar arranque HTTP completo en local.
3. Realizar la inspección UI/UX de los flujos P0 (`Frontend #114`) sobre los módulos auditados.
