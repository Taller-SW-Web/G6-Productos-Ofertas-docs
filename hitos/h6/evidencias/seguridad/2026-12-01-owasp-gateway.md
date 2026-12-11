# Issue #337 — Evidencia de seguridad OWASP local

**Fecha de actualización:** 2026-12-10 (auditoría QA local, rama `leo/h6-evidencias-integracion-owasp`)  
**Backend (master, SHA vigente):** `9d4898d9484ecd17fa5a2c62eb96f66812f761f7`  
**Frontend (master, SHA vigente):** `7cfe4cbf603080f1cebdd114e8f7a66cbb1532f1`  
**Docs (rama de trabajo):** `leo/h6-evidencias-integracion-owasp` (evidencia consolidada para PR #167)  
**Estado global:** PARCIAL. Se ejecutaron ZAP-05 y XSS-04 en local aislado; AUTH-01/AUTHZ-02/INJ-03 quedan NOT_RUN por dependencia de cuentas/issuer QA G7.

> Nota de trazabilidad: las secciones históricas de 2026-12-01/2026-12-03 se conservan abajo como antecedente. Esas ejecuciones usaron el SHA antiguo de Backend `1e7448ad319571ccbc167643cfcd7d8f7f6f0207`; el SHA vigente para esta auditoría es el indicado arriba.

## Resumen de ejecución (2026-12-10)

| ID | Categoría OWASP | Estado | Evidencia |
|---|---|---|---|
| OWASP-H6-ZAP-05 | A05 Security Misconfiguration (baseline pasivo; ZAP no certifica ausencia de vulnerabilidades) | **FAIL** (hallazgo confirmado) | `hitos/h6/evidencias/seguridad/zap-baseline-2026-12-10.html`, `zap-baseline-2026-12-10.json`, `zap-baseline-2026-12-10.md` |
| OWASP-H6-XSS-04 | A03 Injection / Cross-Site Scripting (XSS) | **PASS** | `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10-creada.png`, `xss-categoria-2026-12-10-arbol.png`, `xss-categoria-2026-12-10.log` |
| OWASP-H6-AUTH-01 | A07 Identification and Authentication Failures | **NOT_RUN** | Pendiente activación de cuentas/issuer QA G7 para control positivo autorizado. |
| OWASP-H6-AUTHZ-02 | A01 Broken Access Control | **NOT_RUN** | Pendiente activación de cuentas/issuer QA G7 (actor sin rol vs. actor autorizado). |
| OWASP-H6-INJ-03 | A03 Injection (SQL injection) | **NOT_RUN** | Pendiente identidad autorizada + servicio/base local con ruta autenticada disponible para el caso. |

## 1. OWASP-H6-ZAP-05 — Baseline pasivo (Gateway local aislado)

- **Categoría:** OWASP Top 10:2021 A05 Security Misconfiguration (foco de configuración). ZAP baseline es pasivo y no equivale a certificación de seguridad.
- **SHA/versión probada:** Backend `9d4898d9484ecd17fa5a2c62eb96f66812f761f7` (master), build/dist local existente (`dist/apps/api-gateway/main.js`).
- **Entorno local:** Windows host, Node v24.22.0, Docker Desktop 29.9.1. Gateway levantado en `http://127.0.0.1:3000` con configuración mínima aislada (sin G7 real, sin upstreams reales, sin Azure): `G6_SECURITY_MODE=G7_AUTHENTICATED`, `AUTH_ISSUER=https://127.0.0.1:31999`, `AUTH_JWKS_URL=https://127.0.0.1:31999/jwks` (issuer/JWKS sintéticos locales inaccesibles, solo para sostener el modo autenticado), `GATEWAY_CORS_ALLOWED_ORIGINS=''`, `GATEWAY_G5_H5_ENABLED=false`, `GATEWAY_*_SVC_URL=http://127.0.0.1:31998` (upstreams dummy no usados). No se usaron tokens, credenciales reales ni datos personales.
- **Procedimiento reproducible:**
  1. Verificar que no hay dependencia de G7/BD/Service Bus para el arranque del gateway (solo proceso HTTP local).
  2. Levantar gateway: `API_GATEWAY_PORT=3000` + env anteriores + `node dist/apps/api-gateway/main.js` (desde `G6-Productos-Ofertas-backend`).
  3. Comprobar salud desde host: `GET http://127.0.0.1:3000/health` → HTTP 200 `{"status":"ok","service":"api-gateway"}`.
  4. Comprobar cabeceras reales desde host (PowerShell `Invoke-WebRequest -SkipHttpErrorCheck`):
     - `GET /health` → 200, `X-Powered-By: Express`, sin `Cache-Control`, sin `X-Content-Type-Options`, sin `Content-Security-Policy`, sin HSTS.
     - `GET /api` → 404, `X-Powered-By: Express`, mismos faltantes.
     - `GET /api/v1` → 404, `X-Powered-By: Express`, mismos faltantes.
     - `GET /api/v1/productos` → 401, `X-Powered-By: Express`, mismos faltantes.
     - `GET /api/v1/productos/administracion` → 401, `X-Powered-By: Express`, mismos faltantes.
  5. Comprobar alcance desde contenedor: `docker run --rm curlimages/curl:8.12.1 ... http://host.docker.internal:3000/health` → HTTP 200.
  6. Ejecutar ZAP baseline (imagen fijada por digest):
     ```powershell
     $out='.../G6-Productos-Ofertas-docs/hitos/h6/evidencias/seguridad'
     $image='ghcr.io/zaproxy/zaproxy@sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c'
     docker run --rm --mount "type=bind,source=$out,target=/zap/wrk" $image \
       zap-baseline.py -t "http://host.docker.internal:3000/api/v1/productos/administracion" -m 2 \
       -r zap-baseline-2026-12-10.html -J zap-baseline-2026-12-10.json -w zap-baseline-2026-12-10.md
     ```
  7. Detener gateway y confirmar puerto 3000 liberado.
- **Resultado esperado (seguro):** sin divulgación de tecnología innecesaria (`X-Powered-By` ausente); cabeceras de endurecimiento definidas según política del borde; baseline sin hallazgos de configuración accionables; respuestas 401 sin fuga de datos.
- **Resultado obtenido:** ZAP ejecutado (exit code 2 por warnings). Resumen: `FAIL-NEW=0, WARN-NEW=2, PASS=66`. Alertas:
  - WARN (risk=Low, confidence=Medium, 4 instancias): `Server Leaks Information via "X-Powered-By" HTTP Response Header Field(s)` — observado en `http://host.docker.internal:3000/` (404), `/api` (404), `/api/v1/productos` (401), `/robots.txt` (404). Confirmación manual adicional en `/health`, `/api/v1`, `/api/v1/productos/administracion`.
  - INFO (risk=Informational): `Non-Storable Content` (2 instancias: 401 en `/api/v1/productos` y `/api/v1/productos/administracion`).
  - INFO (risk=Informational): `Storable and Cacheable Content` (5 instancias, incluye 404/sitemap/robots). Requiere revisión de política de caché.
  - Spider registró 401/404 esperados para ruta protegida/recursos no existentes; no hubo cobertura autenticada.
- **Cabeceras de seguridad observadas (host):** `X-Powered-By: Express` **presente** en todas las rutas muestreadas. Ausentes en respuestas muestreadas: `X-Content-Type-Options`, `Content-Security-Policy`, `Cache-Control` (en respuestas 401/404 observadas), `Strict-Transport-Security` (la prueba fue HTTP local; HSTS aplica a despliegue HTTPS y no se valida como faltante en localhost HTTP). `Access-Control-Allow-Origin` no apareció (CORS deshabilitado por configuración, coherente).
- **Hallazgo (confirmado):** divulgación de fingerprinting por `X-Powered-By: Express`.
  - **Reproducción:** levantar gateway local con config anterior; `Invoke-WebRequest http://127.0.0.1:3000/health` (o cualquier ruta muestreada) y observar header `X-Powered-By: Express`; corroborar con ZAP baseline 2026-12-10.
  - **Ubicación probable en código (Backend, no modificado):** `apps/api-gateway/src/application.ts` (bootstrap Nest/Express) no deshabilita la cabecera; falta una llamada equivalente a `app.getHttpAdapter().getInstance().disable('x-powered-by')` (o `app.disable('x-powered-by')`) antes de `listen()`. También revisar si otros servicios Nest exponen el mismo default.
  - **Comportamiento esperado:** el gateway no debe exponer `X-Powered-By`; idealmente definir política explícita de cabeceras de seguridad en el borde (CSP/HSTS/nosniff/cache) según el contrato de despliegue.
  - **Riesgo/impacto:** bajo (fingerprinting), pero accionable y ya rastreado históricamente (#332). No se evidencia explotación.
- **Estado real:** **FAIL** (hallazgo de configuración confirmado; baseline ZAP sin FAIL de regla pero con WARN accionable y cabecera sensible presente). No es PASS limpio ni certificación.

## 2. OWASP-H6-XSS-04 — XSS reflejado/almacenado en interfaz (Frontend local mock)

- **Categoría:** OWASP Top 10:2021 A03 Injection / Cross-Site Scripting (XSS).
- **SHA/versión probada:** Frontend `7cfe4cbf603080f1cebdd114e8f7a66cbb1532f1` (master). Backend no requerido (modo mock).
- **Entorno local:** Windows host, Node v24.22.0, Vite dev server en `http://127.0.0.1:5173` con `VITE_DATA_MODE=mock`, `VITE_G6_READ_DEMO=false`, `VITE_G6_ADMIN_API_ENABLED=false`. Datos artificiales en memoria (mock taxonomy). Navegador Playwright Chromium headless (Playwright 1.64.0).
- **Superficie probada:** formulario existente de creación de categoría (`/categorias/nueva`, `CreateCategoryPage`), campo "Nombre" (texto controlado) que se renderiza luego en la confirmación/alerta de creación y en el árbol/listado de categorías (`/categorias`). Flujo real de UI: completar nombre + confirmar slug SEO + crear + volver al árbol.
- **Datos de prueba (benignos, no ejecutables como prueba de control):** payload `"<img src=x onerror=window.__h6xss=1><svg data-h6xss=\"RUN_ID\">"` (marcador DOM + bandera JS no autorizada). No se accedió a cookies/localStorage ni a red externa.
- **Procedimiento reproducible:**
  1. Levantar frontend: `$env:VITE_DATA_MODE='mock'; npm run dev -- --host 127.0.0.1 --port 5173` (desde `G6-Productos-Ofertas-frontend`).
  2. Abrir `http://127.0.0.1:5173/categorias/nueva`.
  3. Ingresar payload en "Nombre" y texto benigno en descripción; click "Crear categoría".
  4. En diálogo "Confirmar slug SEO", confirmar "Crear categoría".
  5. Observar pantalla de resultado "Categoría creada": verificar que el payload aparece como texto visible y que no se crean nodos `img[src="x"]` ni `svg[data-h6xss]`; verificar `window.__h6xss !== 1` y ausencia de `dialog`.
  6. Navegar "Volver al árbol de categorías" (`/categorias`): verificar que el payload aparece como texto en la lista y no se ejecuta.
  7. Capturar screenshots y log de ejecución.
- **Resultado esperado:** la cadena se trata como texto literal (escapado por React), no crea nodos HTML activos, no ejecuta JS, no dispara diálogos/handlers.
- **Resultado obtenido:** **PASS**. Ejecución Playwright (2026-12-10) con resultado:
  - `dialogSeen=false`
  - pantalla de creación: `injectedImg=0`, `injectedSvg=0`, `xssFlag=false`, payload visible como texto (`bodyHasPayloadText=true`).
  - árbol `/categorias`: `injectedImg2=0`, `injectedSvg2=0`, `xssFlag2=false`, payload visible como texto.
  - URL final: `http://127.0.0.1:5173/categorias`.
- **Evidencia:**
  - Captura creación: `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10-creada.png`
  - Captura árbol/listado: `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10-arbol.png`
  - Log: `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10.log`
- **Estado real:** **PASS** para este flujo UI mock (escape de texto en creación y renderizado en listado). No sustituye pruebas de otros campos/endpoints ni pruebas autenticadas/API.

## 3. Casos NO ejecutados (bloqueados)

- **OWASP-H6-AUTH-01 (A07): NOT_RUN.** Motivo: requiere control positivo con token/identidad QA autorizada por issuer G7 permitido y entorno con issuer/JWKS válidos; no hay cuentas QA G7 activadas en este entorno local. No se inventaron tokens.
- **OWASP-H6-AUTHZ-02 (A01): NOT_RUN.** Motivo: requiere actor autenticado con rol insuficiente y actor autorizado (G7 QA). Depende de activación de cuentas/roles QA en G7.
- **OWASP-H6-INJ-03 (A03 SQLi): NOT_RUN.** Motivo: requiere identidad autorizada `GESTOR_COMERCIAL` y ruta administrativa operativa con datos/servicio local compatible para comparar baseline/inyección/estado BD. Sin identidad G7 QA no se ejecuta el caso autenticado.

## Hallazgos pendientes / seguimiento

1. **`X-Powered-By: Express` expuesto en gateway** (confirmado 2026-12-10, SHA backend `9d4898...`). Seguimiento: #332 / issue de hardening backend. Acción esperada: deshabilitar header en bootstrap del gateway (y revisar otros servicios).
2. **Cabeceras de endurecimiento ausentes en respuestas observadas** (nosniff/CSP/cache policy). Definir política en borde/gateway según despliegue; validar en HTTPS real.
3. **AUTH-01/AUTHZ-02/INJ-03 bloqueados por G7 QA** (issuer/JWKS/cuentas/roles de prueba). Sin esto no se cierra H6-03.
4. **ZAP con warnings (exit 2)**: no es PASS limpio; requiere triage y decisión de aceptación/riesgo.

## Limitaciones

- Pruebas ejecutadas solo en entorno local aislado (127.0.0.1 / Docker local). Sin Azure, sin APIM, sin Service Bus real, sin G7 real, sin datos reales.
- ZAP baseline es pasivo y limitado al alcance spiderado; no se ejecutó active scan.
- XSS-04 validado en flujo UI mock de Categorías; no cubre todos los formularios/campos/renderizados ni modo API autenticado.
- No se modificó código de Backend/Frontend; no se hicieron commits/push.

---
