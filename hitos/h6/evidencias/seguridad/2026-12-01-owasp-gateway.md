# Issue #337 — Evidencia de seguridad OWASP local

**Fecha de actualización:** 2026-12-10 (auditoría QA local, rama `leo/h6-evidencias-integracion-owasp`, PR #167)  
**Base Docs (consolidación):** `8afe92b68f7041eb80d1e9bcd9d97a97408822ad` (`git rev-parse HEAD` de Docs al momento de esta corrección)  
**Backend (master, SHA vigente evaluado):** `9d4898d9484ecd17fa5a2c62eb96f66812f761f7`  
**Frontend (master, SHA vigente evaluado):** `7cfe4cbf603080f1cebdd114e8f7a66cbb1532f1`  
**Estado global:** PARCIAL. Se ejecutaron ZAP-05 y XSS-04 en local aislado; AUTH-01/AUTHZ-02/INJ-03 quedan NOT_RUN (dependencias G7/entorno autenticado).

> Trazabilidad: las secciones históricas (2026-12-01/2026-12-03) se conservan abajo como antecedente. Esas ejecuciones usaron Backend SHA antiguo `1e7448ad319571ccbc167643cfcd7d8f7f6f0207`; esta auditoría usa los SHAs vigentes indicados arriba.

## Resumen de ejecución (2026-12-10)

| ID | Categoría OWASP | Módulo / alcance | Estado | Evidencia |
|---|---|---|---|---|
| OWASP-H6-ZAP-05 | A05 Security Misconfiguration (baseline pasivo; ZAP no certifica ausencia de vulnerabilidades) | API Gateway local (`http://127.0.0.1:3000`), rutas observadas por spider | **FAIL** (hallazgo confirmado: `X-Powered-By: Express`) | `hitos/h6/evidencias/seguridad/zap-baseline-2026-12-10.html`, `zap-baseline-2026-12-10.json`, `zap-baseline-2026-12-10.md`, `zap.yaml`, `ensayo-owasp-gateway-2026-12-10.log` |
| OWASP-H6-XSS-04 | A03 Injection / Cross-Site Scripting (XSS) | **Frontend Taxonomy** (`/categorias/nueva` y árbol `/categorias`) en `VITE_DATA_MODE=mock` (escenario alternativo al de Catálogo del plan original) | **PASS** (flujo probado) | `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10-creada.png`, `xss-categoria-2026-12-10-arbol.png`, `xss-categoria-2026-12-10.log` |
| OWASP-H6-AUTH-01 | A07 Identification and Authentication Failures | Gateway/Catalog admin endpoint (contrato) | **NOT_RUN** | Bloqueado por G7 (ver detalle abajo). |
| OWASP-H6-AUTHZ-02 | A01 Broken Access Control | Gateway/Catalog admin endpoint (contrato) | **NOT_RUN** | Bloqueado por G7 (ver detalle abajo). |
| OWASP-H6-INJ-03 | A03 Injection (SQL injection) | `GET /api/v1/productos/administracion?q=` | **NOT_RUN** | Pendiente identidad autorizada + servicio/base local con ruta autenticada disponible. |

## 1. OWASP-H6-ZAP-05 — Baseline pasivo (Gateway local aislado)

- **Categoría:** OWASP Top 10:2021 A05 Security Misconfiguration (foco de configuración). ZAP baseline es pasivo y no equivale a certificación de seguridad.
- **SHA/versión probada:** Backend `9d4898d9484ecd17fa5a2c62eb96f66812f761f7` (master), gateway compilado desde checkout limpio por `ensayo-owasp-gateway.ps1` (`npm run build:api-gateway`, dist regenerado).
- **Entorno local:** Windows host, Node v24.22.0, Docker Desktop 29.9.1. Gateway en `http://127.0.0.1:3000` con configuración mínima aislada (sin G7 real, sin upstreams reales, sin Azure/Service Bus/BD): `G6_SECURITY_MODE=G7_AUTHENTICATED`, `AUTH_ISSUER=https://127.0.0.1:31999`, `AUTH_JWKS_URL=https://127.0.0.1:31999/jwks` (sintéticos locales), `GATEWAY_CORS_ALLOWED_ORIGINS=''`, `GATEWAY_G5_H5_ENABLED=false`, `GATEWAY_*_SVC_URL=http://127.0.0.1:31998` (dummy). No se usaron tokens/credenciales reales ni datos personales.
- **Script de ensayo (Docs):** `hitos/h6/evidencias/seguridad/ensayo-owasp-gateway.ps1` (actualizado para validar SHA vigente `9d4898d...` por defecto, compilar gateway limpio y ejecutar ZAP baseline con nombres `zap-baseline-2026-12-10.*`).
- **Comando PowerShell exacto y reproducible (ejecutado desde raíz del repo Docs):**
  ```powershell
  pwsh -NoProfile -File .\hitos\h6\evidencias\seguridad\ensayo-owasp-gateway.ps1 -BackendPath ..\G6-Productos-Ofertas-backend -Port 3000 -OutputPath .\hitos\h6\evidencias\seguridad
  ```
  Prerrequisitos: checkout Backend limpio en `9d4898d9484ecd17fa5a2c62eb96f66812f761f7`, Docker Desktop activo, Node/npm disponibles. El script recompila el gateway, levanta el proceso local, ejecuta checks HTTP + ZAP y detiene el gateway en `finally`.
- **Resultado esperado (seguro):** sin divulgación de tecnología innecesaria (`X-Powered-By` ausente); cabeceras de endurecimiento definidas según política del borde; baseline sin hallazgos de configuración accionables; respuestas 401 sin fuga de datos.
- **Resultado obtenido:** ensayo ejecutado. Compilación gateway PASS (SHA `9d4898d9`), health 200, auth negativa 401/401/401 PASS, CORS sin `Access-Control-Allow-Origin` PASS. ZAP ejecutado con advertencias (exit code 2): `FAIL-NEW=0, WARN-NEW=2, PASS=66`.

### (a) Alertas arrojadas por ZAP Baseline (automatizado)

Fuente: `zap-baseline-2026-12-10.json/html/md` (ejecución por script, 2026-12-10).

| Alerta ZAP | Riesgo/confianza | Instancias | Evidencia observada |
|---|---:|---:|---|
| Server Leaks Information via "X-Powered-By" HTTP Response Header Field(s) [10037] | Low (Medium) | 5 | `http://host.docker.internal:3000/` (404), `/api` (404), `/api/v1/productos` (401), `/robots.txt` (404), `/sitemap.xml` (404) |
| Non-Storable Content [10049] | Informational (Medium) | 2 | `/api/v1/productos` (401), `/api/v1/productos/administracion` (401) |
| Storable and Cacheable Content [10049] | Informational (Medium) | 5 | `/` (404), `/api` (404), `/api/v1` (404), `/robots.txt` (404), `/sitemap.xml` (404) |

Notas ZAP: spider reportó 401/404 esperados para ruta protegida/recursos inexistentes (`/api/v1/productos/administracion` y `/`). No hubo cobertura autenticada. ZAP exit 2 por warnings; no es PASS limpio.

### (b) Observaciones manuales sobre cabeceras HTTP (comprobación directa)

Fuente: salida del script `ensayo-owasp-gateway.ps1` (Invoke-WebRequest local, 2026-12-10) y verificación manual previa.

| Ruta | HTTP | `X-Powered-By` | `Cache-Control` | `X-Content-Type-Options` |
|---|---:|---|---|---|
| `/api` | 404 | `Express` | (ausente) | (ausente) |
| `/api/v1` | 404 | `Express` | (ausente) | (ausente) |
| `/api/v1/productos` | 401 | `Express` | (ausente) | (ausente) |
| `/api/v1/productos/administracion` | 401 | `Express` | (ausente) | (ausente) |

Observaciones:
- **`X-Powered-By: Express` presente** en todas las rutas muestreadas (confirmado por ZAP y por observación manual). Hallazgo accionable / fingerprinting.
- **`X-Content-Type-Options` ausente** en respuestas muestreadas (no hubo alerta ZAP específica equivalente en este baseline, pero la cabecera no se observa).
- **`Cache-Control` ausente** en respuestas 401/404 observadas; política de caché requiere definición explícita según tipo de respuesta.
- **CSP / HSTS** no se observaron en estas respuestas HTTP locales. HSTS solo aplica a HTTPS (no evaluable como faltante en localhost HTTP); CSP requiere política de despliegue/borde.
- **`Access-Control-Allow-Origin`** ausente para origen no autorizado (comprobación CORS del script: PASS).

- **Hallazgo (confirmado, estado FAIL):** divulgación de fingerprinting por `X-Powered-By: Express` en gateway local (Backend `9d4898d9`).
  - **Reproducción:** ejecutar el comando del script arriba; observar líneas `CABECERAS ... X-Powered-By=Express` y alerta ZAP 10037.
  - **Ubicación probable (Backend, no modificado):** `apps/api-gateway/src/application.ts` no deshabilita `x-powered-by` en el bootstrap Nest/Express (falta `app.getHttpAdapter().getInstance().disable('x-powered-by')` o equivalente antes de `listen()`). Revisar también otros servicios Nest.
  - **Comportamiento esperado:** no exponer `X-Powered-By`; definir política explícita de cabeceras de seguridad en borde/gateway según despliegue.
  - **Riesgo/impacto:** bajo (fingerprinting), accionable. Seguimiento histórico: #332.
- **Estado real:** **FAIL** (hallazgo de configuración confirmado). No es PASS limpio ni certificación.

## 2. OWASP-H6-XSS-04 — XSS reflejado/almacenado en interfaz (Frontend local mock)

- **Categoría:** OWASP Top 10:2021 A03 Injection / Cross-Site Scripting (XSS).
- **SHA/versión probada:** Frontend `7cfe4cbf603080f1cebdd114e8f7a66cbb1532f1` (master). Backend no requerido (modo mock).
- **Módulo/alcance ejecutado:** **Taxonomy** (UI de categorías). Rutas/pantallas: `/categorias/nueva` (creación) y `/categorias` (árbol/listado). **Escenario alternativo** al caso de Catálogo descrito en el plan original; se usó porque el módulo Taxonomy expone un formulario existente que guarda y renderiza texto controlado en pantalla en modo mock.
- **Entorno local:** Windows host, Node v24.22.0, Vite dev server en `http://127.0.0.1:5173` con `VITE_DATA_MODE=mock`, `VITE_G6_READ_DEMO=false`, `VITE_G6_ADMIN_API_ENABLED=false`. Datos artificiales en memoria (mock taxonomy). Navegador Playwright Chromium headless (Playwright 1.64.0).
- **Datos de prueba (benignos):** payload `"<img src=x onerror=window.__h6xss=1><svg data-h6xss=\"RUN_ID\">"`. No se accedió a cookies/localStorage ni a red externa.
- **Procedimiento reproducible:**
  1. Levantar frontend: `$env:VITE_DATA_MODE='mock'; $env:VITE_G6_READ_DEMO='false'; $env:VITE_G6_ADMIN_API_ENABLED='false'; npm run dev -- --host 127.0.0.1 --port 5173` (desde `G6-Productos-Ofertas-frontend`).
  2. Abrir `http://127.0.0.1:5173/categorias/nueva`.
  3. Ingresar payload en "Nombre" y descripción benigna; click "Crear categoría".
  4. En diálogo "Confirmar slug SEO", confirmar "Crear categoría".
  5. En pantalla "Categoría creada", verificar payload visible como texto y ausencia de ejecución/inyección DOM.
  6. Click "Volver al árbol de categorías" (`/categorias`).
  7. **Esperar explícitamente** a que desaparezca el skeleton de carga (`.mantine-Skeleton-root` = 0), a que se renderice contenido real del árbol (fila "Calzado" visible) y a que el texto literal del payload sea visible en el DOM del árbol; capturar screenshot solo después de esa espera (sin skeleton).
  8. Verificar aserciones DOM/JS en árbol renderizado.
- **Resultado esperado:** la cadena se trata como texto literal (escapado por React), no crea nodos HTML activos, no ejecuta JS, no dispara diálogos/handlers.
- **Resultado obtenido:** **PASS** (flujo probado).

### Aserciones Playwright (2026-12-10)

**Pantalla de creación (post-submit):**
- `dialogSeen=false`
- `payloadVisibleAsText=true` (`Se creó "<img src=x onerror=window.__h6xss=1><svg data-h6xss="RUN_ID">" ...`)
- `injectedImg=0` (`img[src="x"]`)
- `injectedSvg=0` (`svg[data-h6xss="RUN_ID"]`)
- `xssFlag=false` (`window.__h6xss !== 1`)

**Árbol de categorías (`/categorias`) tras espera explícita de carga completa:**
- `url=http://127.0.0.1:5173/categorias`
- `skeletonCount=0` (skeletons ausentes)
- `loadingBusyCount=0`
- `payloadVisibleAsText=true` (texto literal visible)
- `payloadTextInDom=true` (`document.body.innerText` contiene el payload)
- `payloadInTableTreeArea={tag:"div", textContainsPayload:true}` (el payload aparece como contenido de texto en el área del árbol/tabla)
- `tableRows=8` (árbol renderizado con filas reales)
- `injectedImgCount=0`
- `injectedSvgCount=0`
- `xssFlag=false` (`window.__h6xss !== 1`)
- `dialogSeen=false`

- **Evidencia:**
  - Captura creación: `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10-creada.png`
  - Captura árbol/listado (cargado, sin skeleton, payload como texto): `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10-arbol.png`
  - Log de ejecución con aserciones: `hitos/h6/evidencias/seguridad/xss-categoria-2026-12-10.log`
- **Estado real:** **PASS** para este flujo UI mock en Taxonomy. No sustituye pruebas de otros campos/endpoints ni modo API autenticado.

## 3. Casos NO ejecutados (bloqueados / dependencias)

- **OWASP-H6-AUTH-01 (A07): NOT_RUN.** Estado G7: las 2 cuentas QA fueron registradas y verificadas por correo, pero los roles (`GESTOR_COMERCIAL` / `CLIENTE`) siguen pendientes de confirmación por G7. Sin confirmación de roles/issuer usable para control positivo autorizado no se declara ejecutada la prueba.
- **OWASP-H6-AUTHZ-02 (A01): NOT_RUN.** Misma dependencia de G7: se requieren actor autenticado con rol insuficiente y actor autorizado (`GESTOR_COMERCIAL`) confirmados por G7. No se ejecuta ni se declara PASS.
- **OWASP-H6-INJ-03 (A03 SQLi): NOT_RUN.** Requiere identidad autorizada `GESTOR_COMERCIAL` y ruta administrativa operativa con datos/servicio local compatible para comparar baseline/inyección/estado BD. Sin identidad G7 QA no se ejecuta.

## Hallazgos pendientes / seguimiento

1. **`X-Powered-By: Express` expuesto en gateway** (confirmado 2026-12-10, Backend `9d4898d9`). Acción esperada (Backend): deshabilitar header en bootstrap gateway y revisar otros servicios Nest.
2. **Cabeceras de endurecimiento ausentes/no definidas en respuestas observadas** (`X-Content-Type-Options`, política `Cache-Control`; CSP/HSTS según despliegue HTTPS/borde). Definir política en borde/gateway.
3. **AUTH-01/AUTHZ-02/INJ-03 bloqueados**: cuentas QA registradas/verificadas por correo; faltan roles G7 confirmados (`GESTOR_COMERCIAL` / `CLIENTE`) y condiciones de entorno autenticado.
4. **ZAP con warnings (exit 2)**: no es PASS limpio; requiere triage/aceptación de riesgo.

## Limitaciones

- Pruebas ejecutadas solo en entorno local aislado (127.0.0.1 / Docker local). Sin Azure, sin APIM, sin Service Bus real, sin G7 real, sin datos reales.
- ZAP baseline es pasivo y limitado al alcance spiderado; no se ejecutó active scan.
- XSS-04 validado en flujo UI mock de Taxonomy (categorías); no cubre todos los formularios/campos/renderizados ni modo API autenticado.
- No se modificó código de Backend/Frontend; no se hicieron commits/push.

---
