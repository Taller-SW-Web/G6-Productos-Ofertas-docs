# Issue #337 — Evidencia de seguridad OWASP local

**Fecha de actualización:** 2026-12-11 (cierre técnico PR #167, rama `leo/h6-evidencias-integracion-owasp`)  
**Base Docs (consolidación):** `b6eaaaae1c1652f27b2e015a0ed0ccd589d886c9` (HEAD de Docs al momento de esta actualización)  
**Backend (master, SHA vigente evaluado):** `9d4898d9484ecd17fa5a2c62eb96f66812f761f7`  
**Frontend (master, SHA vigente evaluado):** `7cfe4cbf603080f1cebdd114e8f7a66cbb1532f1`  
**Estado global:** PARCIAL. ZAP-05 ejecutado (FAIL por hallazgo confirmado). XSS-04 ejecutado en Taxonomy mock (PASS limitado). AUTH-01/AUTHZ-02 ejecutados contra Gateway local + G7 real (JWS RS256): (a) 401 PASS, (b) 401 PASS, (c) 403 PASS (CLIENTE), (d) 503 bloqueo upstream Catalog local (no PASS global). INJ-03 NOT_RUN.

> Trazabilidad: se conservan evidencias históricas 2026-12-01/2026-12-03 (SHA backend antiguo `1e7448ad...`) como antecedente; esta consolidación usa SHAs vigentes arriba.

## Resumen

| ID | Categoría OWASP | Módulo / alcance | Estado | Evidencia |
|---|---|---|---|---|
| OWASP-H6-ZAP-05 | A05 Security Misconfiguration (baseline pasivo; ZAP no certifica ausencia de vulnerabilidades) | API Gateway local (`http://127.0.0.1:3000`), spider baseline | **FAIL** (hallazgo confirmado: `X-Powered-By: Express`) | `zap-baseline-2026-12-10.html`, `zap-baseline-2026-12-10.json`, `zap-baseline-2026-12-10.md`, `ensayo-owasp-gateway-2026-12-10.log` |
| OWASP-H6-XSS-04 | A03 Injection / XSS | **Frontend Taxonomy** (`/categorias/nueva` y árbol `/categorias`) en `VITE_DATA_MODE=mock` (escenario alternativo al de Catálogo del plan) | **PASS** (limitado al flujo probado) | `xss-categoria-2026-12-10-creada.png`, `xss-categoria-2026-12-10-arbol.png`, `xss-categoria-2026-12-10.log`, `reproducir-xss-categoria.mjs` |
| OWASP-H6-AUTH-01 | A07 Identification and Authentication Failures | Gateway `GET /api/v1/productos/administracion` (G7 real) | **PASS (controles negativos)** / caso positivo bloqueado por upstream | `auth-g7-2026-12-11.log` (redactado) |
| OWASP-H6-AUTHZ-02 | A01 Broken Access Control | Gateway `GET /api/v1/productos/administracion` (G7 real) | **PASS (control 403 CLIENTE)** / caso GESTOR_COMERCIAL bloqueado por upstream local | `auth-g7-2026-12-11.log` (redactado) |
| OWASP-H6-INJ-03 | A03 Injection (SQLi) | `GET /api/v1/productos/administracion?q=` | **NOT_RUN** | Pendiente ruta autenticada E2E disponible con datos/control de integridad. |

## 1. OWASP-H6-ZAP-05 — Baseline pasivo (Gateway local aislado)

- **Categoría:** OWASP Top 10:2021 A05 Security Misconfiguration. Baseline pasivo ZAP; no certifica ausencia de vulnerabilidades.
- **SHA/versión probada:** Backend `9d4898d9484ecd17fa5a2c62eb96f66812f761f7` (compilado limpio por script).
- **Entorno:** Windows local, Node v24.22.0, Docker Desktop 29.9.1, Gateway `http://127.0.0.1:3000` aislado (G7 no real para este ensayo ZAP; issuer/JWKS sintéticos locales; sin upstreams reales/Azure/Service Bus/BD; sin datos reales).
- **Script:** `hitos/h6/evidencias/seguridad/ensayo-owasp-gateway.ps1` (valida SHA `9d4898d...` por defecto, recompila gateway, ejecuta checks, ejecuta ZAP baseline, detiene gateway).
- **Comando PowerShell exacto ejecutado (misma ejecución que log/reportes):**
  `powershell
  pwsh -NoProfile -File .\hitos\h6\evidencias\seguridad\ensayo-owasp-gateway.ps1 -BackendPath ..\G6-Productos-Ofertas-backend -Port 3000 -OutputPath .\hitos\h6\evidencias\seguridad
  `
- **Resultado:** PASS compilación/health/401-negativos/CORS. ZAP: exit 2 (advertencias), `FAIL-NEW=0 WARN-NEW=2 PASS=66`.

### (a) Alertas arrojadas por ZAP Baseline
| Alerta | Riesgo/confianza | Instancias | Observado |
|---|---:|---:|---|
| Server Leaks Information via "X-Powered-By" HTTP Response Header Field(s) [10037] | Low (Medium) | 4 | `/` 404, `/api/v1/productos` 401, `/api/v1/productos/administracion` 401, `/sitemap.xml` 404 |
| Non-Storable Content [10049] | Informational (Medium) | 2 | `/api/v1/productos` 401, `/api/v1/productos/administracion` 401 |
| Storable and Cacheable Content [10049] | Informational (Medium) | 5 | `/` 404, `/api` 404, `/api/v1` 404, `/robots.txt` 404, `/sitemap.xml` 404 |

### (b) Observaciones manuales de cabeceras HTTP (misma ejecución del script)
| Ruta | HTTP | X-Powered-By | Cache-Control | X-Content-Type-Options |
|---|---:|---|---|---|
| /api | 404 | Express | (ausente) | (ausente) |
| /api/v1 | 404 | Express | (ausente) | (ausente) |
| /api/v1/productos | 401 | Express | (ausente) | (ausente) |
| /api/v1/productos/administracion | 401 | Express | (ausente) | (ausente) |

- **Hallazgo confirmado (FAIL):** `X-Powered-By: Express` expuesto. Ubicación probable (Backend, no modificado): `apps/api-gateway/src/application.ts` falta deshabilitar `x-powered-by` antes de `listen()`. Requiere además política explícita de cabeceras (nosniff/cache/CSP/HSTS según despliegue HTTPS).
- **Estado:** **FAIL** (no PASS limpio).

## 2. OWASP-H6-XSS-04 — XSS (Frontend Taxonomy mock)

- **Categoría:** OWASP Top 10:2021 A03 Injection / XSS.
- **SHA:** Frontend `7cfe4cbf603080f1cebdd114e8f7a66cbb1532f1`.
- **Módulo/alcance:** **Taxonomy** (`/categorias/nueva` y árbol `/categorias`) en `VITE_DATA_MODE=mock`. Escenario alternativo al de Catálogo del plan.
- **Payload benigno:** `<img src=x onerror=window.__h6xss=1><svg data-h6xss="RUN_ID">`
- **Resultado:** **PASS** (limitado al flujo probado).
- **Aserciones observadas (creación + árbol cargado, sin skeleton):** `dialogSeen=false`, `payloadVisibleAsText=true`, `payloadTextInDom=true`, `skeletonCount=0`, `loadingBusyCount=0`, `tableRows=8`, `injectedImgCount=0`, `injectedSvgCount=0`, `xssFlag=false`. El payload aparece como texto literal en el DOM del árbol.
- **Reproducción mínima ejecutable:** `hitos/h6/evidencias/seguridad/reproducir-xss-categoria.mjs` (resuelve `@playwright/test` desde `node_modules` del repo Frontend; no depende de node_modules en Docs).
- **Comando exacto (desde raíz del repo Frontend, con deps instaladas y frontend mock en 5173):**
  `powershell
  node ..\G6-Productos-Ofertas-docs\hitos\h6\evidencias\seguridad\reproducir-xss-categoria.mjs
  `
  Opcional: `='..\G6-Productos-Ofertas-frontend'` o `--frontend-root=...`; `='http://127.0.0.1:5173'`.
- **Verificación de ejecución real:** script ejecutado OK desde checkout Frontend (deps de Frontend instaladas) contra `http://127.0.0.1:5173` mock; devolvió PASS con las aserciones anteriores.

## 3. OWASP-H6-AUTH-01 / AUTHZ-02 — G7 real (Gateway local, JWS RS256)

- **Ruta probada:** `GET http://127.0.0.1:3000/api/v1/productos/administracion` (contract route `listarProductosAdministracion`: `security=['userBearer']`, `role='GESTOR_COMERCIAL'`, `introspection=false`).
- **Config gateway local (real G7, sin mock ZAP):** `G6_SECURITY_MODE=G7_AUTHENTICATED`, `AUTH_ISSUER=https://g7-auth-service.onrender.com/api/v1/auth`, `AUTH_JWKS_URL=https://g7-auth-service.onrender.com/api/v1/auth/.well-known/jwks.json` (OIDC discovery JWKS), `GATEWAY_CORS_ALLOWED_ORIGINS=''`, `GATEWAY_G5_H5_ENABLED=false`. `GATEWAY_SERVICE_CLIENT_SECRET` **no configurado**. Catalog upstream local **no levantado** (dummy `127.0.0.1:31998`) para mantener aislamiento.
- **Nota técnica (código/contrato):** para esta ruta `introspection=false` el gateway valida firma RS256 del JWT/JWS contra JWKS de G7 (`AUTH_JWKS_URL`/issuer) y exige claims del perfil G7 (`tipo=acceso`, `sub` UUID, `roles` incluye `GESTOR_COMERCIAL`). No usa introspección G7 ni `GATEWAY_SERVICE_CLIENT_SECRET` en esta ruta; por eso un 502/503 en el caso autorizado no debe atribuirse al client secret.
- **Resultados reales observados (2026-12-11, redactados; ver `auth-g7-2026-12-11.log`):**
  - (a) **Sin token** -> **HTTP 401** `TOKEN_INVALIDO`. **PASS**.
  - (b) **Token inválido** (`Bearer token-invalido`) -> **HTTP 401** `TOKEN_INVALIDO`. **PASS**.
  - (c) **Cuenta CLIENTE** (JWS real G7, `kxzasd1324@gmail.com`, rol `CLIENTE`, `formatoAcceso: JWS`, RS256, 3 partes) -> **HTTP 403**. **PASS** (rol insuficiente rechazado por gateway; firma/estructura JWS aceptadas por la capa de autenticación y autorización denegó por rol).
  - (d) **Cuenta GESTOR_COMERCIAL** (JWS real G7, `kjsafss123@gmail.com`, rol `GESTOR_COMERCIAL`, `formatoAcceso: JWS`, RS256, 3 partes) -> **HTTP 503**. **BLOQUEO CONCRETO DE UPSTREAM CATALOG LOCAL NO OPERATIVO (no PASS global, no 200)**.
    - Detalle: el token JWS superó la verificación de firma RS256/JWKS y el control de rol en gateway (ruta `introspection:false`). La respuesta 503 ocurre al enrutar hacia Catalog local no levantado (upstream dummy/no disponible). **No se atribuye a `GATEWAY_SERVICE_CLIENT_SECRET`.** No se declara PASS global porque no se obtuvo respuesta 200 de Catalog.

## 4. OWASP-H6-INJ-03
- **NOT_RUN**. Requiere identidad autorizada + ruta administrativa E2E funcional con datos/control de integridad (Catalog/BD local operativo).

## Hallazgos / pendientes

1. `X-Powered-By: Express` expuesto en gateway (FAIL ZAP-05, confirmado).
2. Cabeceras de endurecimiento ausentes/no definidas en respuestas observadas (`X-Content-Type-Options`, `Cache-Control`; CSP/HSTS según despliegue).
3. AUTH-01/AUTHZ-02: controles de authn/authz en gateway verificados (401/401/403). Caso positivo GESTOR_COMERCIAL bloqueado por Catalog local no operativo (503 upstream); para PASS E2E se requiere Catalog local disponible.
4. INJ-03 pendiente.

## Limitaciones
- Local aislado; sin Azure/APIM/Service Bus/G7 productivo compartido; sin datos reales.
- ZAP baseline pasivo, no active scan.
- XSS-04 limitado a flujo Taxonomy mock.
- No se modificó Backend/Frontend; no se hicieron commits/push.

---
