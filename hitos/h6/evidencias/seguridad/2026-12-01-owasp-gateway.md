# Issue #337 — Evidencia de seguridad OWASP local

**Fecha:** 2026-12-03 (revalidación)
**Backend:** `1e7448ad319571ccbc167643cfcd7d8f7f6f0207`
**Docs:** `6ec7253771e55967c63c2732c87a59bb8efab1f9`
**Estado:** PARCIAL; análisis ZAP ejecutado con advertencias y autenticación negativa incompleta.

## Entorno

Gateway real temporal en localhost, modo `G7_AUTHENTICATED`, sin issuer/JWKS ni upstream activo; CORS deshabilitado. Se dispone de PostgreSQL 17.11 descartable `g6_local` y Service Bus Emulator local para la sesión de integración, pero **estas pruebas de seguridad no consultaron la base ni usaron el emulador**. No se usaron datos reales ni sistemas compartidos.

## 1. OWASP-H6-ZAP-05: baseline pasivo

**Procedimiento:** comprobar `GET /health` desde el host y desde un contenedor; ambos respondieron HTTP 200. Después ejecutar ZAP Baseline contra `http://host.docker.internal:31879/api/v1/productos/administracion`, con imagen oficial fijada por digest `sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c`:

```text
docker run --rm --mount <directorio-de-evidencia>:/zap/wrk <imagen-zap-por-digest> zap-baseline.py -t http://host.docker.internal:31879/api/v1/productos/administracion -m 2 -r zap-baseline.html -J zap-baseline.json
```

**Resultado:** ejecutado con advertencias, salida `2`; 8 URL observadas, `FAIL-NEW=0`, `WARN-NEW=2`, `PASS=66`. El JSON registra divulgación mediante `X-Powered-By` (riesgo bajo, 4 instancias), `Non-Storable Content` (informativo, 2) y `Storable and Cacheable Content` (informativo, 5). La relevancia y política de caché requieren revisión. La ruta protegida devolvió `401`; no se probó una sesión autenticada. La primera ejecución no generó los reportes por una ruta incorrecta; se repitió y generó HTML y JSON. No es un PASS limpio ni una certificación de ausencia de vulnerabilidades.

**Evidencia:** [Informe HTML](zap-baseline.html) y [resultados JSON](zap-baseline.json), generados en la ejecución local.

## 2. OWASP-H6-AUTH-01: autenticación negativa — PARCIAL

**Procedimiento:** mediante `Invoke-WebRequest` se consultó `GET /api/v1/productos/administracion?q=H6SEC-local` en el Gateway local: sin autorización; con bearer sintéticamente inválido; y con cabeceras ficticias de identidad sin token.

**Resultado:** sin token `401`; cabeceras ficticias sin token `401`; bearer malformado `503` con issuer/JWKS ausentes. La guía espera `401` para token inválido y un control positivo autorizado; este caso **no está acreditado como PASS**. Se requiere repetirlo con issuer/JWKS permitidos y una identidad de prueba autorizada. El `503` es una discrepancia observada en esa configuración, sin atribuir una causa definitiva.

## Pendientes y límites

G7/owner del issuer debe facilitar configuración e identidad de prueba permitidas para el control positivo y la prueba de rol insuficiente. SQL Injection HTTP **NO EJECUTADA**: requiere identidad autorizada y servicio/base disponibles. No se ejecutó active scan ni se verificaron G7, RBAC o Azure reales. Se realizaron dos actividades de seguridad distintas, pero no se declara cerrado H6-03 hasta evaluar los hallazgos y completar los criterios pendientes.

## Diagnóstico adicional 2026-12-01 — 401 / 503 y hallazgo ZAP

Backend `1e7448ad319571ccbc167643cfcd7d8f7f6f0207`. Gateway temporal local en G7_AUTHENTICATED, sin upstream real; todas las solicitudes se hicieron en localhost. No se usaron credenciales reales.

| Configuración local | Bearer malformado | JWT sintético con firma ficticia |
|---|---:|---:|
| Sin issuer ni JWKS configurados | 503 | 503 |
| Issuer configurado y JWKS HTTPS local inaccesible | 401 | 503 |

Código: [`gateway-identity.ts:169`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/1e7448ad319571ccbc167643cfcd7d8f7f6f0207/apps/api-gateway/src/routing/gateway-identity.ts#L169). `GatewayIdentity.authorize` valida el formato Bearer; `authenticate` comprueba primero que exista issuer y responde 503 si falta. Con issuer, `SignedIdentityVerifier.verify` valida estructura antes de pedir claves: malformado produce 401; un JWT que supera esa fase consulta claves, y `keys()` transforma la indisponibilidad JWKS en 503. No se validó identidad G7 ni firma real.

El JSON ZAP de la ejecución anterior identifica `X-Powered-By: Express` en cuatro solicitudes GET locales: `/api`, `/api/v1`, `/api/v1/productos` y `/api/v1/productos/administracion`. Son rutas observadas por el spider local; la relevancia para el entorno desplegado requiere validación. Hallazgo listo para revisión en #332; no se modificó código.

El control positivo autorizado de AUTH-01 sigue bloqueado por identidad/issuer válidos; ZAP conserva advertencias y SQLi permanece NO EJECUTADO.

## Ensayo reproducible — 2026-12-01

Desde Docs, con el Backend en el SHA indicado y Gateway compilado (`npm run build:api-gateway`), ejecutar:

```powershell
pwsh -NoProfile -File ./hitos/h6/evidencias/seguridad/ensayo-owasp-gateway.ps1 -BackendPath <ruta-del-checkout-backend>
```

El script usa `G6_SECURITY_MODE=G7_AUTHENTICATED`, issuer/JWKS sintéticos locales, upstreams locales inactivos y detiene el Gateway en `finally`. Recompila el Backend limpio del SHA indicado y ejecuta ZAP por digest; si Docker o ZAP fallan, el ensayo falla. Conserva JSON y HTML de cada ejecución en un directorio nuevo. No modifica seguridad ni demuestra G7 real.

Resultado del ensayo limpio: health 200; sin token, bearer malformado e identidad falsificada: **401 / 401 / 401**; origen ajeno: HTTP 404 sin `Access-Control-Allow-Origin` (cuatro aserciones PASS). Las cuatro rutas inspeccionadas mostraron `X-Powered-By: Express`; `Cache-Control` y `X-Content-Type-Options` no estaban presentes en esas respuestas. ZAP: exit 2, 8 URL, 0 FAIL, 2 WARN, 66 reglas PASS; avisos `X-Powered-By` y `Non-Storable Content`. El proceso Gateway se detuvo al terminar.

El ensayo demuestra A05 y los casos negativos A07 solo en esta configuración local. El control positivo HTTP 200 y el 403 con permisos insuficientes requieren identidades QA autorizadas y permanecen pendientes. Las alertas ZAP requieren revisión; no se declara un PASS limpio ni se cierra H6-03 automáticamente.
## Actualización del ensayo — 2026-12-01

La revalidación del 2026-12-03 recompiló `api-gateway` desde `1e7448ad319571ccbc167643cfcd7d8f7f6f0207`, verificó que `dist` se regenerara y ejecutó ZAP obligatoriamente. Resultado: compilación PASS; health 200; tres rechazos HTTP 401 y comprobación CORS PASS; ZAP exit 2, 0 FAIL, 2 WARN y 66 reglas PASS. `X-Powered-By: Express` sigue presente en `/api`, `/api/v1`, `/api/v1/productos` y `/api/v1/productos/administracion`; #332 continúa abierto. Gateway detenido al final. Los artefactos de esta corrida se conservan como `zap-baseline-ensayo-2026-12-03.json` y `zap-baseline-ensayo-2026-12-03.html`.

El plan aprobado identifica AUTH-01, AUTHZ-02, INJ-03, XSS-04 y ZAP-05; no define un caso CORS-02 independiente. AUTH-01, AUTHZ-02 e INJ-03 requieren identidades permitidas; XSS-04 requiere la interfaz y su escenario autorizado. CORS y rechazos son evidencia adicional, no un segundo caso completo del plan. La segunda prueba completa y el cierre de #337 siguen pendientes.
