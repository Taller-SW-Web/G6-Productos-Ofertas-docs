# Plan de pruebas OWASP y desarrollo seguro — H6-03

**Responsable del plan y ejecución:** Leonardo López. **Auditoría de código:** Marco Castilla. **Estado:** diseño aprobado para ejecutar; todos los escenarios, herramientas y resultados de ejecución permanecen **PENDIENTES** hasta quedar ligados a SHA, entorno y evidencia real. Este documento no registra pruebas ya realizadas.

## 1. Fuentes y límites

- Rúbrica H6-03: mínimo dos pruebas distintas de seguridad ejecutadas y reproducibles; peso académico 15%.
- Taxonomía: [OWASP Top 10:2021](https://owasp.org/Top10/2021/); la categoría etiqueta el riesgo cubierto por cada caso y no equivale a una certificación OWASP.
- Contrato vigente consultado: [`contratos/http/openapi.yaml`](../../contratos/http/openapi.yaml), OpenAPI `0.7.0-rc.3`, base `/api/v1`. La versión de contrato no acredita implementación, grant ni despliegue. Operación administrativa real del contrato: `GET /productos/administracion`, protegida con `userBearer` y rol `GESTOR_COMERCIAL`, admite `q` (máx. 200 caracteres). El backend objetivo es `catalog-svc` detrás de `api-gateway` cuando se prueba el borde HTTP.
- Arquitectura y permisos dependen del estado publicado por SHA. Resolver cualquier discrepancia entre contrato y runtime antes de ejecutar; no inventar claims, usuarios, rutas, respuestas ni permisos.
- Solo entorno local/desarrollo aislado, base descartable poblada con registros artificiales y credenciales de prueba emitidas por el issuer de pruebas autorizado. No usar producción, Azure compartido, cuentas reales, grants ajenos ni datos personales. No ejecutar escaneo activo de ZAP en Azure ni contra servicios compartidos.
- Consultar primero `README.md` y `AGENTS.md` del Backend; generar `BASE_URL` desde la configuración del entorno local. Nunca guardar tokens, connection strings ni secretos en evidencia.

## 2. Preparación reproducible común

1. Registrar commit SHA de Docs, Backend y Frontend; versión de OpenAPI, fecha UTC, sistema operativo, versiones de Node, Docker y ZAP, comandos, owner del entorno y alcance.
2. Usar una copia local desechable de PostgreSQL del procedimiento oficial de pruebas de Backend. Confirmar que el hostname/puerto es local, el nombre de BD termina en sufijo inequívoco `*_h6_security_test` y no contiene datos compartidos. Tomar conteos/snapshot inicial de las tablas tocadas por el caso.
3. Levantar únicamente el servicio/API Gateway que requiera el caso siguiendo el README del Backend; comprobar `/health/live` y `/health/ready` según existan en el SHA probado. El modo directo Gateway no elimina validaciones de autenticación propias del servicio.
4. Sembrar SKU, productos, usuario/claims y valores con prefijo artificial `H6SEC-<run-id>`; registrar fixture y comando de limpieza de la BD descartable. No usar payload destructivo.
5. Obtener tres credenciales distintas a través del proveedor local de pruebas configurado: sin token, token inválido/expirado y token válido con rol autorizado. Para autorización, token válido de usuario de prueba autenticado pero sin `GESTOR_COMERCIAL`. No firmar JWT artesanalmente ni alterar scopes de G7.
6. Preparar cliente HTTP (curl/Postman/Newman) y navegador Playwright con consola abierta. Desactivar reintentos automáticos y cualquier target remoto. Guardar HAR redactado, logs sanitizados y resultados, no credenciales.
7. Al finalizar, capturar conteos/snapshot final; comprobar que payloads negativos no mutaron datos ni produjeron efectos secundarios; eliminar BD/containers locales conforme al procedimiento de test.

## 3. Casos negativos reproducibles

### OWASP-H6-AUTH-01 — Autenticación ausente e inválida

| Campo | Plan |
|---|---|
| Categoría | OWASP Top 10:2021 A07 Identification and Authentication Failures; control de autenticación de API. |
| Detecta | Endpoints administrativos expuestos sin bearer, aceptación de token malformado/expirado, validación solo en UI o respuestas que filtran información antes de autenticar. |
| Servicio y endpoint | `api-gateway` → `catalog-svc`; `GET ${BASE_URL}/api/v1/productos/administracion?q=H6SEC-${RUN_ID}`. Endpoint y query constan en OpenAPI. |
| Identidad/permisos | Primera solicitud sin `Authorization`; segunda con bearer sintácticamente inválido; control positivo con token de prueba autenticado `GESTOR_COMERCIAL`. No aceptar un JWT inventado localmente. |
| Preparación | Común §2; incluir un producto artificial coincidente con el término para detectar filtración. |
| Solicitudes | `curl -i --get "$BASE_URL/api/v1/productos/administracion" --data-urlencode "q=H6SEC-$RUN_ID"`; repetir con `-H 'Authorization: Bearer not-a-jwt'`; repetir con token autorizado cargado desde almacén local seguro. |
| Esperado | Sin token y token inválido: HTTP `401` Problem JSON de error de autenticación (no datos del producto). Token válido con rol: HTTP `200`; puede devolver cero elementos si fixture no está visible según estado real. No se impone código de error no definido en el contrato. |
| Comportamiento seguro | Rechazo antes de ejecutar consulta/efecto, sin stack trace, claims, secretos, tokens ni diferencias que permitan enumerar datos protegidos; registrar fallo sin registrar credencial. |
| Aceptación / rechazo | Aceptar si ambas variantes negativas dan 401 y no filtran fixture, y el control positivo con identidad permitida alcanza el resultado contractual. Rechazar si respuesta 2xx, datos aparecen, servicio falla con 5xx por validación ausente o los logs capturan bearer. |
| Evidencia mínima | SHA, URL local sin secretos, request/response redactados de las tres variantes, salida de aserciones automatizadas, log sanitizado y comparación de BD. |
| Demostración en vivo | Ejecutar consecutivamente no-token → inválido → autorizado y mostrar 401/401/resultado controlado; enseñar que el token no se imprime ni conserva. |
| Estado | PENDIENTE DE EJECUCIÓN. Owner: Leonardo López; revisión de código: Marco Castilla. |

### OWASP-H6-AUTHZ-02 — Autorización por rol insuficiente

| Campo | Plan |
|---|---|
| Categoría | OWASP Top 10:2021 A01 Broken Access Control. |
| Detecta | Bypass de control de rol en API, confianza en ocultamiento de botones o acceso a datos administrativos por cualquier usuario autenticado. |
| Servicio y endpoint | `api-gateway` → `catalog-svc`; `GET /api/v1/productos/administracion?q=H6SEC-${RUN_ID}`. OpenAPI requiere bearer humano y rol `GESTOR_COMERCIAL`. |
| Identidad/permisos | Token vigente del issuer de prueba para usuario autenticado de rol distinto/sin rol `GESTOR_COMERCIAL`; control positivo usa actor autorizado. No inventar roles/scopes; identificar claim conforme al middleware real de ese SHA. |
| Preparación | Datos artificiales del caso AUTH-01; verificar desde issuer que el principal de control carece de rol. |
| Pasos | Llamar al endpoint directo (no desde UI) con el bearer insuficiente; repetir con principal autorizado; revisar cuerpo, logs y estado de BD. |
| Esperado | Sin permiso: `403` conforme al contrato; no devolver la página/lista ni permitir inferir sus datos. Control positivo `200`. Una denegación por 401 se registra como discrepancia de autenticación/configuración y se resuelve antes de aceptar, no se maquilla como éxito. |
| Seguro | Autorización server-side sobre cada solicitud y denegación por defecto; no mutación; respuesta Problem sin datos restringidos. |
| Aceptación / rechazo | Aceptar con 403 limpio, sin datos y control positivo autorizado. Rechazar con 2xx, datos, llamadas directas que eludan el borde de autorización o logs con datos sensibles. |
| Evidencia / demo | SHA, claims no sensibles/roles (redactar subject), request/response, prueba de API y comparación; en vivo ejecutar actor insuficiente y autorizado. |
| Estado | PENDIENTE DE EJECUCIÓN. Owner: Leonardo López; auditoría: Marco Castilla. |

### OWASP-H6-INJ-03 — SQL Injection en filtro de consulta

| Campo | Plan |
|---|---|
| Categoría | OWASP Top 10:2021 A03 Injection (SQL injection). |
| Detecta | Concatenación insegura de `q`, errores SQL expuestos, bypass de filtros o alteración/lectura/escritura ajena. |
| Servicio y endpoint | `GET /api/v1/productos/administracion?q=...` → `api-gateway` / `catalog-svc`; el parámetro `q` está definido en OpenAPI. |
| Identidad/permisos | Token de prueba autorizado `GESTOR_COMERCIAL`; el caso mide manejo del dato, no bypass de auth. |
| Preparación | BD local descartable, snapshot/conteos de las tablas afectadas y registros `H6SEC-<run-id>` de dos propietarios artificiales. Revisar logs SQL locales y mecanismo parametrizado disponible en el SHA. |
| Pasos | Ejecutar baseline `q=H6SEC-${RUN_ID}`; repetir con entradas de prueba controladas `H6SEC-${RUN_ID}'` y `H6SEC-${RUN_ID}' OR '1'='1` codificadas como query string; limitar solicitudes a este endpoint. Comparar resultados, respuesta, consulta y snapshot. No usar `DROP`, comentarios de truncado ni extracción masiva. |
| Esperado | `200` filtrado como dato literal, o `400` de validación de entrada si la implementación lo define; nunca ampliar resultados a todos los registros por sintaxis inyectada. Sin error SQL en respuesta, sin alteraciones de BD, sin retrasos intencionales. |
| Seguro | Consulta parametrizada/ORM, límite de paginación contractual, autorización intacta, datos sin mutación. |
| Aceptación / rechazo | Aceptar si payload queda como dato, no produce expansión de resultados ni efecto, BD conserva snapshot y no se revela SQL. Rechazar ante bypass, lectura ajena, mutación, SQL error/stack trace o variación de acceso no justificada. |
| Evidencia / demo | Payloads inocuos, URL codificada, resultados baseline/negativos, fingerprint/snapshot antes/después, log SQL redactado y SHA. Live: comparar conteo restringido con control, no mostrar herramientas de explotación destructiva. |
| Estado | PENDIENTE DE EJECUCIÓN. Owner: Leonardo López; revisión: Marco Castilla. |

### OWASP-H6-XSS-04 — XSS reflejado/almacenado en interfaz de catálogo

| Campo | Plan |
|---|---|
| Categoría | OWASP Top 10:2021 A03 Injection; Cross-Site Scripting (XSS). |
| Detecta | Interpretación de una cadena controlada como HTML/script en lugar de texto, en respuesta o interfaz del backoffice. |
| Servicios y endpoints | UI Frontend de productos/administración; lectura `GET /api/v1/productos/administracion?q=...` y, solo si el contrato/fixture del SHA identifica un campo de nombre/descripción realmente renderizado, ruta de escritura de catálogo documentada en OpenAPI. No inventar campos ni usar el caso reflejado como prueba almacenada si no existe campo habilitado. |
| Identidad/permisos | Búsqueda con actor autorizado; para variante almacenada, principal de prueba con permiso contractual de edición/creación. |
| Preparación/datos | Navegador local con CSP/console observables; registro artificial aislado. Usar marcador no ejecutable como `<svg data-h6xss="RUN_ID">` primero; después payload benigno de prueba `"><img src=x onerror=window.__h6xss=1>` en la consulta y, solo en campo permitido, fixture persistente desechable. No acceder a cookies/localStorage ni red externa. |
| Pasos | Cargar pantalla real; enviar marcador por `q`; observar respuesta JSON y DOM; buscar valor en el árbol, comprobar `textContent` frente a nodos activos, revisar consola y `window.__h6xss`. Si hay campo de escritura apropiado, guardar solo el fixture desechable y abrir listado/detalle para XSS almacenado; luego eliminar BD. |
| Esperado | La cadena se trata como texto, no crea nodo ejecutable ni dispara el marcador; consola limpia; respuesta válida o validación contractual. El escape/encoding depende del contexto HTML/atributo/URL. |
| Seguro | Renderizado con escape contextual, evitar sinks HTML no seguros, validar/normalizar según contrato sin romper texto legítimo; CSP es defensa en profundidad, no reemplazo de escaping. |
| Aceptación / rechazo | Aceptar si marcador solo aparece como texto y nunca se ejecuta en carga/recarga. Rechazar si crea nodo activo, evento se dispara, datos del navegador son accesibles o una política CSP sola oculta un sink vulnerable. |
| Evidencia / demo | SHA, request, salida de test Playwright/DOM assertion, console limpia y captura sin datos reales; demostrar que la etiqueta aparece como texto. |
| Estado | PENDIENTE DE EJECUCIÓN. Owner: Leonardo López; coordinación UI: Miguel Taco; auditoría de código: Marco Castilla. |

### OWASP-H6-ZAP-05 — Baseline pasivo y active scan local acotado

| Campo | Plan |
|---|---|
| Categoría | OWASP Top 10:2021 A05 Security Misconfiguration como foco de configuración; ZAP no asigna por sí solo una categoría completa ni certifica seguridad. |
| Detecta | Hallazgos pasivos de cabeceras/configuración, rutas/documentación expuestas accidentalmente, errores HTTP y una superficie dinámica controlada que requiera seguimiento. |
| Servicios y endpoint | Solamente base local documentada, importando OpenAPI local `0.7.0-rc.3` y limitando el contexto a `/api/v1/productos/administracion` y `/api/v1/productos`; Gateway/servicio local iniciado en ambiente desechable. |
| Identidad | Baseline no autenticado; si se requiere sesión autenticada usar context/user de prueba sin almacenar token en reportes. No intentar grants reales. |
| Preparación | Common §2, ZAP estable fijado por tag/digest antes de correr, validar `BASE_URL` es loopback y no producción/Azure. Excluir operaciones mutantes/carga/operación e idempotencia; límite de solicitudes y rate bajo. |
| Pasos exactos (baseline, Bash) | `docker run --rm -t -v "${PWD}:/zap/wrk/:rw" ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t "$BASE_URL/api/v1/productos/administracion" -m 2 -J zap-baseline.json -r zap-baseline.html`. Primero comprobar manualmente que el target resuelve a loopback; el comando no se ejecuta como parte de este encargo. Ver [ZAP Baseline Scan](https://www.zaproxy.org/docs/docker/baseline-scan/). |
| Pasos exactos (activo opcional) | Solo tras autorización operativa del owner del entorno, BD aislada y revisión de scope: ZAP API import local, context con allowlist explícita, excluir operaciones `POST/PATCH/DELETE`, prueba activa solo de parámetros de lectura y límites bajos. Registrar versión/policy/alert threshold y ejecutar con `zap-api-scan.py -t openapi-local.yaml -f openapi -J zap-api.json`; revisar manualmente falsos positivos. No ejecutar sobre servicio compartido. |
| Esperado / seguro | El baseline produce informe legible JSON/HTML, no cambia estado; hallazgos se clasifican por validez/impacto y no se ocultan por threshold. Si el endpoint administrativo responde 401 sin token, capturar ese control; ZAP no lo cuenta automáticamente como aprobación. |
| Aceptación / rechazo | Aceptar escenario como evidencia ejecutada solo al guardar versión, scope, target local, SHA y reporte revisado; hallazgo High/Critical confirmado o una ruta fuera del allowlist rechaza la validación. ZAP `PASS` no equivale a ausencia de vulnerabilidades. |
| Demo, responsable y estado | Mostrar baseline reproducible y triage en vivo con datos artificiales. Leonardo López; auditoría de código Marco Castilla. PENDIENTE, no ejecutado. |

## 4. Evidencias complementarias de desarrollo seguro

No sustituyen las dos pruebas OWASP distintas exigidas por H6-03 ni prueban runtime:

| Control | Evidencia a enlazar por ejecución/SHA | Lo que demuestra / no demuestra |
|---|---|---|
| CodeQL | Check y workflow de análisis estático de Backend y Frontend para SHA probado; registrar versión/configuración y alertas abiertas relevantes. | Análisis estático del código cubierto; no demuestra explotación runtime ni cobertura absoluta. |
| Gitleaks | Check CI del SHA, configuración y resultado; no exportar secretos en reporte. | Detección de patrones de secretos en el alcance del scanner; no certifica que nunca existió filtración. |
| Dependencias | Check audit High/Critical y lockfile SHA de ambos repositorios; registrar advisories, alcance y excepciones justificadas. | Estado de advisories conocidos para el corte; no certifica todo el software ni transitive supply-chain. |

## 5. Registro de ejecuciones y rúbrica de demo

Mantener tabla por run: `ID | fecha UTC | repo/SHA | herramienta/versión | entorno | alcance | identidad/permisos | resultado observado | PASS/FAIL/BLOCKED | artefacto redactado | owner/revisor`. `PASS` exige criterio de aceptación completo; `FAIL` informa caso y reproducción; `BLOCKED` identifica owner, operación y condición concreta. No llenar resultados esperados como resultados reales.

Para exposición elegir dos o más pruebas diferentes entre auth, authz, SQLi, XSS y ZAP. Orden sugerido: 401 sin/invalid token; 403 con token insuficiente; luego XSS o SQLi; mostrar CodeQL/Gitleaks/dependencias como evidencia complementaria. Preparar base/reseteo antes, mostrar SHA y resultado sin exponer credenciales, y finalizar probando que los fixtures no cambiaron inesperadamente.
