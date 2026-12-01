# Plan de pruebas OWASP y desarrollo seguro — H6-03

**Responsable del plan y ejecución:** Leonardo López. **Auditoría de código:** Marco Castilla. **Estado:** diseño aprobado para ejecutar; todos los escenarios, herramientas y resultados de ejecución permanecen **PENDIENTES** hasta quedar ligados a SHA, entorno y evidencia real. Este documento no registra pruebas ya realizadas.

## 1. Fuentes y límites

- Rúbrica H6-03: mínimo dos pruebas distintas de seguridad ejecutadas y reproducibles; peso académico 15%.
- Taxonomía: [OWASP Top 10:2021](https://owasp.org/Top10/2021/); la categoría etiqueta el riesgo cubierto por cada caso y no equivale a una certificación OWASP.
- Contrato vigente consultado: [`contratos/http/openapi.yaml`](../../contratos/http/openapi.yaml), OpenAPI `0.7.0-rc.3`, base `/api/v1`. La versión de contrato no acredita implementación, grant ni despliegue. Operación administrativa real del contrato: `GET /productos/administracion`, protegida con `userBearer` y rol `GESTOR_COMERCIAL`, admite `q` (máx. 200 caracteres). El backend objetivo es `catalog-svc` detrás de `api-gateway` cuando se prueba el borde HTTP.
- Arquitectura y permisos dependen del estado publicado por SHA. Resolver cualquier discrepancia entre contrato y runtime antes de ejecutar; no inventar claims, usuarios, rutas, respuestas ni permisos.
- Obligatorio: al menos dos pruebas OWASP distintas, reales y reproducibles, en entorno local aislado con datos de prueba. Registrar SHA, procedimiento, resultado y evidencia suficiente. No usar producción, Azure compartido, cuentas reales, grants ajenos ni datos personales. No ejecutar pruebas activas contra Azure o sistemas compartidos.
- Los casos AUTH, AUTHZ, SQLi, XSS y ZAP de este plan son candidatos adicionales según disponibilidad y pertinencia; no son cinco requisitos adicionales para cerrar H6-03 una vez acreditado el mínimo. Mantener las restricciones de cada escenario elegido.
- Consultar primero `README.md` y `AGENTS.md` del Backend; generar `BASE_URL` desde la configuración del entorno local. Nunca guardar tokens, connection strings ni secretos en evidencia.

## 2. Preparación reproducible común

1. Registrar el commit SHA de cada repositorio que participe en la prueba, la fecha, el entorno, el flujo/escenario y el procedimiento. Añadir versiones de herramientas solo cuando sean pertinentes para reproducirla. Nunca guardar tokens, connection strings ni secretos en evidencia.
2. Usar un entorno local aislado y datos de prueba. Puede utilizarse la base `g6_local` creada por el [kit PostgreSQL local oficial](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-db/README.md) y `ops/local-db/instalar-local.ps1`, siempre que el contenedor sea local, verificablemente descartable y se destine exclusivamente a pruebas. No exigir el sufijo `*_h6_security_test`: el kit crea `g6_local` y sus restricciones no se modifican. Tomar conteos/snapshot únicamente cuando el escenario necesite comprobar integridad o ausencia de mutaciones.
3. Levantar únicamente el servicio/API Gateway que requiera el caso siguiendo el README del Backend; comprobar `/health/live` y `/health/ready` según existan en el SHA probado. El modo directo Gateway no elimina validaciones de autenticación propias del servicio.
4. Sembrar SKU, productos, usuario/claims y valores con prefijo artificial `H6SEC-<run-id>`; registrar fixture y comando de limpieza de la BD descartable. No usar payload destructivo.
5. Obtener tres credenciales distintas a través del proveedor local de pruebas configurado: sin token, token inválido/expirado y token válido con rol autorizado. Para autorización, token válido de usuario de prueba autenticado pero sin `GESTOR_COMERCIAL`. No firmar JWT artesanalmente ni alterar scopes de G7.
6. Preparar el cliente necesario para el caso y evitar targets remotos. Registrar resultado y evidencia suficiente, redactando secretos.
7. Al finalizar, comprobar ausencia de mutaciones si forma parte del criterio de seguridad. Eliminar el entorno descartable conforme a su procedimiento; no se requieren snapshots antes/después para escenarios que no evalúan integridad.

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
| Evidencia mínima | SHA, procedimiento, requests/respuestas necesarias redactados y resultado; comprobar estado de datos si la prueba evalúa mutaciones. |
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
| Evidencia / demo | SHA, payload inocuo, pasos y resultados redactados. Comparar datos antes/después solo si se comprueba integridad; no mostrar herramientas de explotación destructiva. |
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

**Categoría:** OWASP Top 10:2021 A05 Security Misconfiguration como foco de configuración; ZAP no asigna por sí solo una categoría completa ni certifica seguridad.

**Detecta:** hallazgos pasivos de cabeceras/configuración, rutas expuestas accidentalmente y errores HTTP en el scope seleccionado. Servicio: API Gateway local y `catalog-svc`; rutas permitidas `/api/v1/productos/administracion` y `/api/v1/productos`, contrastadas con OpenAPI local `0.7.0-rc.3`. La prueba baseline no autentica; si el endpoint devuelve 401 se registra como respuesta observada, no como cobertura autenticada. Para sesiones autenticadas se usaría un contexto ZAP local con usuario de prueba, sin exportar token.

**Límites de seguridad:** Windows PowerShell y el navegador/curl del host utilizan la URL publicada en Windows (por ejemplo, `http://localhost:3000`). El proceso ZAP corre dentro de un contenedor; allí `localhost` designa el propio contenedor. Por ello se le pasa otra URL alcanzable desde su red Docker. Las siguientes instrucciones son para documentar una futura ejecución controlada; no se ejecutaron durante esta corrección.

### Backend ejecutándose en Windows host

Asignar el puerto real usado por el Gateway/servicio local. `curl.exe` consulta desde Windows; ZAP usará `host.docker.internal` para llegar al host desde Docker Desktop:

```powershell
$HostBaseUrl = 'http://localhost:3000'
$ZapBaseUrl = 'http://host.docker.internal:3000'

$hostCode = curl.exe --silent --show-error --output NUL --write-out '%{http_code}' "$HostBaseUrl/health/live"
if ($LASTEXITCODE -ne 0 -or $hostCode -ne '200') { throw "Backend no responde desde Windows: HTTP $hostCode" }

# Comprobación desde un contenedor, previa a ZAP. Debe imprimir HTTP 200.
$containerCode = docker run --rm curlimages/curl:8.12.1 --silent --show-error --output /dev/null --write-out '%{http_code}' "$ZapBaseUrl/health/live"
if ($LASTEXITCODE -ne 0 -or $containerCode -ne '200') { throw "Backend no es alcanzable desde Docker: HTTP $containerCode" }
```

El endpoint de health debe corresponder al Gateway local y responder sin credenciales. Si el proceso escucha únicamente en loopback, Docker Desktop no logra alcanzarlo o Windows Firewall lo bloquea, detenerse y corregir el binding/regla solo en el entorno local autorizado; no abrir puertos a redes públicas. No iniciar ACA ni cambiar recursos compartidos para resolver conectividad.

### Backend ejecutándose en otra red Docker

Usar una red **de prueba aislada** definida por Compose o creada para este propósito, compartida por Backend y contenedor temporal de ZAP. Desde Windows PowerShell, el navegador puede seguir usando el puerto publicado (`$HostBaseUrl`). Desde el contenedor, usar el DNS/alias del servicio y su puerto **interno**, no `localhost` ni la URL del host:

```powershell
$TestNetwork = 'g6-h6-security-test'
$BackendService = 'api-gateway'
$BackendPort = '3000' # sustituir por el puerto interno configurado en el Compose de prueba
$HostBaseUrl = 'http://localhost:3000' # puerto publicado en Windows, si Compose lo expone
$ZapBaseUrl = "http://${BackendService}:$BackendPort"

docker network inspect $TestNetwork | Out-Null
if ($LASTEXITCODE -ne 0) { throw "No existe la red aislada $TestNetwork" }

$containerCode = docker run --rm --network $TestNetwork curlimages/curl:8.12.1 --silent --show-error --output /dev/null --write-out '%{http_code}' "$ZapBaseUrl/health/live"
if ($LASTEXITCODE -ne 0 -or $containerCode -ne '200') { throw "Backend no es alcanzable en ${TestNetwork}: HTTP $containerCode" }
```

Sustituir alias/puerto por los del Compose efectivamente probado; comprobar que el servicio escucha en una interfaz accesible dentro de esa red y que ZAP se conectará a la misma. Si la red está aislada de Docker Desktop, crear una red de prueba dedicada y unir únicamente los contenedores desechables necesarios; no reconfigurar una red compartida.

### Baseline pasivo desde PowerShell

Una vez que **la comprobación de conectividad dentro de Docker terminó con HTTP 200**, ejecutar desde el directorio de trabajo donde se guardarán los informes. Fijar el digest de imagen cuando sea un control técnico pertinente para reproducir/atribuir el resultado; no es requisito genérico de cada prueba H6:

```powershell
$ZapImage = 'ghcr.io/zaproxy/zaproxy:stable'
docker pull $ZapImage
if ($LASTEXITCODE -ne 0) { throw 'No se pudo descargar la imagen ZAP' }
$ZapImage = docker image inspect $ZapImage --format '{{index .RepoDigests 0}}'
if ($LASTEXITCODE -ne 0 -or $ZapImage -notmatch '@sha256:[0-9a-f]{64}$') { throw 'No se pudo fijar el digest de la imagen ZAP' }

docker run --rm -t --mount "type=bind,source=$($PWD.Path),target=/zap/wrk" $ZapImage zap-baseline.py `
  -t "$ZapBaseUrl/api/v1/productos/administracion" -m 2 `
  -r /zap/wrk/zap-baseline.html
```

Si se eligió red Docker dedicada para Backend, añadir `--network $TestNetwork` a `docker run`; si Backend corre en el host, omitirlo para usar la red predeterminada de Docker Desktop y `host.docker.internal`. Confirmar que `--mount` apunta al directorio intencional de informes. El baseline ZAP hace spider y análisis pasivo, no envía ataques activos; ver [ZAP Baseline Scan](https://www.zaproxy.org/docs/docker/baseline-scan/). Aun así, mantener el alcance local y el entorno descartable de este expediente.

### Active scan opcional, condicionado y no ejecutado

Un active scan solamente procede con autorización operativa independiente del owner, Backend local aislado, datos artificiales/base descartable, allowlist revisada y rate/límite bajo. Prohibido dirigirlo a Azure compartido, producción, APIM/Gateway compartido o servicios de terceros. Preparar una especificación de trabajo `openapi-h6-readonly.yaml` derivada del OpenAPI normativo y revisada por el owner: incluir **solo** los `GET` autorizados y reemplazar en esa copia el servidor relativo `/api/v1` por la base alcanzable desde el contenedor (`$ZapBaseUrl/api/v1`). No editar el contrato fuente. Añadir archivo de contexto ZAP con include-regex limitado a esas rutas; excluir cualquier operación mutante, carga masiva, idempotencia, seguridad y administración. Revisar manualmente servidor, paths, métodos y contexto antes del comando y después verificar que reportes no contienen otras rutas.

Con `$ZapImage` fijada por digest según el paso anterior, `$ZapBaseUrl` comprobada desde contenedor y `$PWD` apuntando a la carpeta con ambos archivos:

```powershell
docker run --rm -t --mount "type=bind,source=$($PWD.Path),target=/zap/wrk" $ZapImage zap-api-scan.py `
  -t /zap/wrk/openapi-h6-readonly.yaml -f openapi `
  -n /zap/wrk/zap-h6-readonly.context -c /zap/wrk/zap-api-readonly.conf `
  -J /zap/wrk/zap-api.json -r /zap/wrk/zap-api.html
```

Añadir `--network $TestNetwork` solo para la red de prueba dedicada. El API Scan importa OpenAPI y luego hace active scan; inspeccionar la allowlist/contexto y configurar el perfil de reglas antes. Registrar imagen/digest, versión/policy, URLs y métodos de scope, recuento de requests y falsos positivos. Para referencias de uso de imagen/mount, parámetros (`-n`, `-c`, `-J`) y modo seguro, consultar [ZAP API Scan](https://www.zaproxy.org/docs/docker/api-scan/); el modo `-S` de esa herramienta es baseline, no active scan.

**Resultado seguro esperado:** baseline genera el reporte seleccionado en el directorio montado y no altera estado; las respuestas 401 se registran, no se califican como prueba de auth aprobada. No se exige producir HTML y JSON simultáneamente. Un active scan solo puede tocar recursos de lectura de prueba dentro de allowlist. Clasificar hallazgos por validez/impacto; no ocultarlos por threshold. Asociar el resultado a SHA, scope, entorno y evidencia suficiente. Registrar imagen/digest cuando sea un control pertinente para reproducibilidad. ZAP `PASS` no equivale a ausencia de vulnerabilidades.

**Evidencia y demostración:** informar conectividad host y contenedor por separado, HTTP status, imagen/digest, SHA, allowlist/contexto, request count, reportes redactados y clasificación. En vivo, mostrar primero las dos comprobaciones de conectividad y luego el baseline; el active scan requiere autorización separada. Owner: Leonardo López; auditoría de código: Marco Castilla. **Estado: PENDIENTE, no ejecutado.**

## 4. Evidencias complementarias de desarrollo seguro

No sustituyen las dos pruebas OWASP distintas exigidas por H6-03 ni prueban runtime:

| Control | Evidencia a enlazar por ejecución/SHA | Lo que demuestra / no demuestra |
|---|---|---|
| CodeQL | Check y workflow de análisis estático de Backend y Frontend para SHA probado; registrar versión/configuración y alertas abiertas relevantes. | Análisis estático del código cubierto; no demuestra explotación runtime ni cobertura absoluta. |
| Gitleaks | Check CI del SHA, configuración y resultado; no exportar secretos en reporte. | Detección de patrones de secretos en el alcance del scanner; no certifica que nunca existió filtración. |
| Dependencias | Check audit High/Critical y lockfile SHA de ambos repositorios; registrar advisories, alcance y excepciones justificadas. | Estado de advisories conocidos para el corte; no certifica todo el software ni transitive supply-chain. |

## 5. Registro de ejecuciones y rúbrica de demo

Por sesión registrar el mínimo necesario: SHA de los repositorios participantes, escenario/procedimiento, resultado observado y evidencia suficiente. Para fallas, añadir pasos de reproducción; para bloqueos, indicar la capacidad/operación afectada y condición verificable para probarla. Registrar herramienta, versión, permisos, artefacto u otros detalles solo cuando sean pertinentes para reproducir la prueba o interpretar su resultado. No llenar resultados esperados como resultados reales.

Para exposición elegir dos o más pruebas diferentes entre auth, authz, SQLi, XSS y ZAP. Orden sugerido: 401 sin/invalid token; 403 con token insuficiente; luego XSS o SQLi; mostrar CodeQL/Gitleaks/dependencias como evidencia complementaria. Preparar base/reseteo antes, mostrar SHA y resultado sin exponer credenciales, y finalizar probando que los fixtures no cambiaron inesperadamente.
