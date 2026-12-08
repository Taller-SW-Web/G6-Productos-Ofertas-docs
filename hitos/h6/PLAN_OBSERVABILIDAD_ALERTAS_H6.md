# Plan de observabilidad y alertas — H6-07

**Responsable:** Marco Castilla. **Responsables de componentes:** owners técnicos del servicio; auditoría funcional: Miguel Taco/Leonardo López. **Estado:** implementación Backend preparada en rama temporal y validada localmente; despliegue, ingesta y notificación Azure siguen pendientes. La matriz H6 y su estado académico no se cambian por este plan.

Referencias normativas de implementación: [Microsoft OpenTelemetry Distro para JavaScript](https://learn.microsoft.com/en-us/javascript/api/overview/azure/monitor-opentelemetry-readme?view=azure-node-latest), [Azure Service Bus end-to-end tracing](https://learn.microsoft.com/en-us/azure/service-bus-messaging/service-bus-end-to-end-tracing), [tablas de Application Insights en Log Analytics](https://learn.microsoft.com/en-us/azure/azure-monitor/app/opentelemetry-filter) y [métricas Azure Service Bus](https://learn.microsoft.com/en-us/azure/service-bus-messaging/monitor-service-bus-reference). La compatibilidad del runtime se valida con la CI enlazada; la ingesta y certificación de Azure siguen pendientes de despliegue autorizado.

## 1. Corte, evidencia y decisiones de diseño

La implementación Backend está en [PR #357](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/357), rama `trabajo/castilla/observabilidad-diagnostica-h6`, HEAD `f49ae97a2b270c86ec55a1ddee3011a69131f2f0`. La CI aislada de observabilidad terminó PASS para este SHA: [run 48182990728](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/actions/runs/48182990728), con runtime 17/17, parseo/políticas PowerShell, validación Bicep/ARM, mock del aplicador (sin escrituras, drift, idempotencia y recuperación) y laboratorio PostgreSQL 17/Service Bus Emulator. La CI integral del mismo HEAD terminó PASS: [run 48182983344](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/actions/runs/48182983344), incluyendo las pruebas integrales y Docker. La validación local de este corte pasó `npm run test:observability` (17/17), política PowerShell de umbral/lookback/revisión, pruebas de orden CD (2/2), parseo PowerShell, sintaxis Bash y `git diff --check`. Los checks de `pull_request` siguen omitidos mientras el PR está Draft; el PR permanece Draft a la espera de revisión técnica conforme a Backend AGENTS. La ingesta Azure real, notificación y homologación externa siguen pendientes y no se infieren de pruebas locales. La consulta de solo lectura del 2026-12-02 observó `appLogsConfiguration.destination=null` en `env-g6-phase1-chile`; las nueve apps constaban Running y latestReadyRevision coincidía con latestRevision. En 24 h, `_APPRESOURCEPREVIEW_` registró 54.041 filas; AppDependencies estuvo dominado por PostgreSQL: Catalog 117.556, Taxonomy 58.150 y Pricing 48.450 filas. Estos agregados no permiten atribuir cada llamada a un poller/health check concreto. La suma actual de `_BilledSize` en las tablas Application Insights fue 309.342.923 bytes/24 h (~0,309 GB decimal): dependencias 191.725.494, métricas 93.132.773, trazas 23.003.567, requests 1.479.145 y excepciones 1.944. `law-g6-apim-chile` reporta retención 30 días y `dailyQuotaGb=-1` (sin cap diario). `az consumption usage` devolvió campos meter/quantity nulos para ese resourceId; no se informa importe. Un `az deployment group what-if` de solo lectura (2026-12-02, alertsEnabled=true) predijo crear el diagnostic setting ACA y ALT-H6-03 y actualizar Workbook/ALT-H6-01; 21 recursos fueron ignorados, incluidas las nueve apps, el Action Group y alertas DLQ. No se aplicaron cambios.

El objetivo demostrable de H6 es seguir una solicitud real y su correlación entre componentes, consultar logs/trazas/métricas útiles, mostrar un dashboard operativo sencillo y configurar/demostrar en un entorno autorizado las dos alertas funcionales internas acordadas; la guardia adicional de ingesta es operacional. Las dos alertas son objetivo interno H6; no se afirma que la rúbrica académica indique literalmente ese número. Preferir Microsoft OpenTelemetry Distro compatible con Azure Monitor, Application Insights workspace-based, Log Analytics, Azure Monitor Workbooks y Action Groups. Evitar instrumentar dos veces un mismo proceso con SDKs distintos.

La arquitectura de decisión no implica recursos activos. El cierre operativo Chile del 29/11/2026 documenta que las nueve Container Apps estaban scale-to-zero, Service Bus Basic principal Active con 19 colas, `law-g6-apim-chile` conservado con retención documentada de 30 días y App Insights workspace-based ligado al workspace. APIM fue retirado; el Gateway HTTPS directo es temporal. La disponibilidad de cada recurso, vínculo/diagnostic setting, permisos, retención actual, cuota, ingestion y destino de telemetría se revalidan por resource ID antes de diseñar despliegue. No declarar el workspace como backend confirmado para los nueve servicios ni APIM restaurado. Contrastar [`auditoría operativa Chile`](../../docs/AUDITORIA_AZURE_H5_CHILE_CIERRE_2026-11-29.md), [`retiro APIM`](../../docs/RETIRADA_APIM_CHILE_2026-11-29.md) y [`Arquitectura §24`](../../arquitectura/Arquitectura.md).

## 2. Arquitectura implementada

El runtime OpenTelemetry del Backend se inicializa antes de imports de aplicación en las nueve Container Apps. Usa Microsoft OpenTelemetry Distro, ratio parent-based configurable (Chile conserva `0.1` por defecto), identidad del servicio/revisión y exportación OTLP o Azure. El Gateway público crea una raíz de trace y no confía en flags de muestreo entrantes; los servicios internos continúan W3C Trace Context. El `X-Correlation-Id` UUID validado o generado se asocia a span/log/evento y se reenvía por HTTP. Service Bus lleva `Diagnostic-Id` W3C, `correlationId`, `causationId` y operación en la instrumentación local, con spans/links para publicación, consumo y settlement.

Los eventos estructurados admiten solo una lista acotada de atributos: `timestamp`, `service`, `environment`, `version`, `revision`, `trace_id`, `span_id`, `correlation_id`, `operation_id`, `client_id` validado por JWT, método, owner, scope requerido, autenticación/autorización, estado HTTP, estado upstream, duración, fase, origen, categoría y transporte. Las excepciones conservan clase/categoría sanitizada, no mensaje ni stack. Los 5xx se emiten como error desde cada respuesta, independientemente de sampling; contadores/duración HTTP se observan desde respuesta. Pricing reserva el único evento de fallo 5xx a su filtro diagnóstico para no duplicar el evento genérico.

La categoría operativa separa DNS, conexión rechazada, TLS, timeout, cancelación de cliente, respuesta inválida, G7/JWKS no disponible, JWT/autorización, scope insuficiente, persistencia/SQLSTATE permitido, timeout de consulta y pool agotado. La falta de evidencia produce categoría interna no clasificada; no se infiere la causa. No se cambian contratos HTTP, transacciones, ACK, retries ni reglas comerciales. Nunca se registran JWT, credenciales, connection strings, SQL, headers, payload/CSV ni datos personales.

`AppRequests` y spans de dependencia continúan muestreados. La métrica auxiliar repetitiva `_APPRESOURCEPREVIEW_` se deshabilita en el exporter Azure, manteniendo `service.name/version/revision` en logs, trazas y métricas propias. Los pollers/workers existentes de 1–5 segundos pueden generar actividad PostgreSQL; la lectura agregada de AppDependencies no separa llamadas comerciales, health checks y tareas periódicas. No se altera su frecuencia ni se atribuyen conteos a un timer concreto. AppExceptions y volumen se monitorizan; el Workbook calcula bytes facturables estimados desde `_BilledSize` y no fija límites monetarios o cuotas que apaguen señal crítica.
## 3. Dashboard operativo y consultas

El Workbook existente conserva una única fuente generada por Backend y reutiliza ocho vistas KQL para señales, HTTP, dependencias, Service Bus, trazas, logs, incidentes sin correlation ID inicial e ingesta/bytes facturables. Las 16 consultas de esquema, vistas, alertas y baseline se validaron en solo lectura contra Azure el 2026-12-02.

### Workbook operativo

Se conserva un Workbook compartido único con filtros por tiempo, servicio, resultado, trace/correlation ID, cliente, operación, revisión, estado y categoría. Incluye señales por servicio, HTTP, dependencias, mensajería, trazas, logs, incidentes sin correlation ID inicial y volumen/consumo facturable estimado. Las métricas HTTP custom se producen desde respuestas y no dependen de spans muestreados; latencias `AppRequests`/`AppDependencies` se identifican como muestras observadas.

Las consultas KQL ejecutables viven en `ops/observability/queries` del Backend, fuente canónica de implementación y filtros del Workbook. Este plan conserva las decisiones, no duplica el código KQL.

No registrar identificadores personales, SQL, URLs con queries ni payloads.

## 4. Alertas y certificación

Cuando `observability_alerts_enabled=true`, Backend configura ALT-H6-01 (errores HTTP 5xx no muestreados, ventana/evaluación de 5 minutos, umbral >0, auto-resolve y mute 1 h) y ALT-H6-03 (bytes facturables G6 de las últimas 24 h, evaluación horaria, umbral inicial 500.000.000 bytes ≈0,5 GB y mute 24 h). Ambas usan el Action Group existente `ag-g6-h6-observabilidad`; no se leen ni reemplazan destinatarios. ALT-H6-03 es una alerta informativa, no cap ni mecanismo de corte, equivale a ~1,6x el corte de ingesta medido y se revisa tras siete días. ALT-H6-02, 02B y 02C se preservan y no se consolidan. La certificación comprueba consultas/ingesta, las reglas habilitadas, mute/auto-resolve y las tres reglas DLQ. El input protegido `verify_action_group_notification=true` envía una notificación de prueba al Action Group existente y registra solo el estado de Azure; no imprime receptores. La activación real de alertas, supresión y recuperación no se inducen en este alcance; la certificación Azure queda PARTIAL hasta un ejercicio aprobado. No hay endpoint de fallo deliberado en producción.

### ALT-H6-01 — Elevación anormal de 5xx

| Propiedad | Diseño |
|---|---|
| Detecta / recurso | Proporción de solicitudes server-error por componente de ACA/Application Insights. Excluir respuestas 4xx de negocio; particionar por AppRoleName, no por ruta con IDs. |
| Métrica/consulta | Conteo de eventos `http.server.request.failed` con estado 500–599, emitidos desde cada respuesta sin depender de spans; 4xx quedan excluidos. El contador/duración HTTP custom también se toma desde respuesta, no spans. `AppRequests` sigue muestreado y no es fuente de errores/alerta. |
| Umbral/ventana | Cualquier evento 5xx (conteo >0), ventana/evaluación 5 min; no requiere tráfico mínimo ni `AppRequests`. Mute 1 h y auto-resolve limitan repetición. La query se validó con fixture KQL sintético en el motor Azure; no se creó alert instance real. |
| Severidad/destino | Sev 2 si impacto de servicio crítico y persistencia confirmada; Sev 3 para degradación acotada, según escala G6 acordada. Action Group existente `ag-g6-h6-observabilidad`; destinatarios permanecen protegidos y no se consultan/reemplazan en esta tarea. |
| Provocación segura | La prueba Azure posterior exige ambiente aislado y autorización específica; en esta tarea solo se valida la consulta por fixture no mutante contra KQL. No se induce error en ACA compartida ni se agrega endpoint de fallo en producción. |
| Comprobar notificación | El paso optativo protegido prueba notificación del Action Group y registra el estado devuelto por Azure. Fire real, supresión y recuperación requieren una ventana aislada aprobada; este trabajo no dispara la alerta. No se escriben datos de receptores. |
| Recuperación | Retirar condición de prueba, observar dos ventanas de recuperación requeridas por regla, instancia resuelta y acción de notificación de resolución; reconfirmar error baseline. |
| Estado y owner | Regla preparada; disparo, notificación, supresión y recuperación Azure pendientes de ventana y evidencia reales. Marco Castilla. |

### ALT-H6-02 — Mensajes muertos/delivery fallida en Service Bus

**Estado normativo actualizado:** las reglas existentes `ALT-H6-02`, `ALT-H6-02B` y `ALT-H6-02C` se preservan y no se consolidan en esta implementación. Revisar sus resource IDs, condición, Action Group y entrega en la certificación Azure; no reemplazarlas por el diseño orientativo de esta sección.

| Propiedad | Diseño |
|---|---|
| Detecta / recurso | Conteo distinto de cero o aumento sostenido de `DeadletteredMessages` en una cola de prueba aprobada; namespace/cola realmente en uso verificados. No asumir que cada una de las 19 colas forma parte de flujos implementados. |
| Métrica/consulta | Azure Monitor metric Service Bus `DeadletteredMessages` por entity si la métrica está disponible para SKU/entidad; en alternativa, métricas/logs de error de cliente en Application Insights. Validar granularidad/retardo/retención antes de diseñar alerta. No inferir DLQ desde conteo de outbox. |
| Umbral/ventana | Umbral inicial semántico `>0` durante la granularidad mínima confiable, sujeto a baseline y a que la cola soporte dead-letter; se confirma por entidad y falso positivo de mensajes expirados/reprocesos. Evaluación/ventana se elige con latencia de métrica observada. Evitar notificación repetitiva: auto-resolve, suppression/alert processing rule o mute window solo tras fijar seguridad y alcance. |
| Severidad/destino | Sev 2 para dead-letter de flujo de negocio en ejecución; Sev 3 para cola de demo/volumen aislado; política final requiere owner operativo. Action Group existente `ag-g6-h6-observabilidad`; se preservan destinatarios. |
| Provocación segura | Namespace, queue de prueba y productor/consumer desechables en RG aislado. Si DLQ comprobada por la implementación, enviar un mensaje artificial mínimo inválido por el harness documentado y verificar dead-letter; si no hay consumer/ruta segura que dead-letter, no fabricar un evento productivo: usar métricas sintéticas en workbook/alert test y dejar demostración real bloqueada por la capacidad faltante. |
| Comprobar notificación | Capturar metric chart con resource ID/queue/intervalo, alert instance fired, Action Group delivery/test receiver y log sanitizado con correlation id; nunca registrar cuerpo/secreto. |
| Recuperación | Con el harness aislado, resolver causa, reparar/reprocesar según contrato, comprobar métrica vuelve a cero, alert resuelta y notificación de resolución; limpiar queue de test. No purgar cola real. |
| Estado y owner | Diseño pendiente de validar SKU/métrica/instrumentación y canal. Marco Castilla; owner técnico del flujo a confirmar antes de prueba. |

## 5. Costos, cardinalidad y continuidad

### Runbook: investigar un 503 externo sin correlation ID inicial

1. Fijar ventana UTC/Lima del reporte y ruta/operación contractual. No pedir ni registrar datos personales, token o payload.
2. En el Workbook existente, abrir `incidents` y acotar tiempo y servicio; añadir cliente técnico si se conoce, operación y estado 503. La consulta no necesita inicialmente correlation ID.
3. Revisar el evento `gateway.request.completed`: `client_id` aparece solo si el JWT fue validado; `operation_id`, `owner`, `scope_required`, `authn_result`, `authz_result`, `status`, `upstream_status`, `upstream_reached`, `transport_state`, `failure_origin`, `failure_phase` y `failure_category` ubican la frontera del fallo. Si la categoría es desconocida, mantener `unclassified`; no inferir DNS/TLS/timeout.
4. Si `upstream_reached=false`, investigar Gateway, ruta, authn/G7/JWKS, scope, DNS/conexión/TLS/timeout o cancelación a partir de fase/categoría registrada. Si `upstream_reached=true`, comparar estado recibido y revisar evento/span del owner (`pricing-svc` incluido), dependencias PostgreSQL/HTTP y logs centralizados por revisión.
5. Copiar el correlation ID opaco/trace ID del resultado y abrir trazas relacionadas, spans/links Service Bus y eventos ACA por revisión. AppRequests puede faltar por sampling; el evento 5xx y contador HTTP no dependen de él.
6. Anotar hipótesis y evidencia observada por separado. Para pool agotado/timeout SQL revisar categoría/SQLSTATE sanitizado, conexión y señales de pool disponibles; no ejecutar consultas mutantes ni reintentos manuales.
7. Confirmar alcance temporal y recuperación con el equipo owner. Guardar reporte sanitizado con SHA, revisión, consulta y conclusión; nunca el contenido de headers o respuesta.

No hay guarantees de entrega durable durante caída brusca/exporter offline; un evento emitido no garantiza ingesta. Contrastar el estado de ingesta y las revisiones durante la ventana de evidencia histórica (30 días por defecto) y hasta 15 minutos para esperar su ingesta asíncrona.

- Establecer baseline por servicio y ambiente de cantidad de requests/spans, bytes ingeridos por tabla, tamaño promedio, retención, sampling rate, costo facturado por resource id y límite presupuestario autorizado. No consignar precio ni volumen asumido; Cost Management/Azure Monitor son la fuente real en fase operativa.
- Empezar con muestreo distribuido coherente entre servicios (parent-based/rate-limited o ratio probado); respetar errores/eventos raros sin muestreo o con porcentaje superior si la distro permite política; medir cobertura. Nunca samplear métricas agregadas de forma que distorsione contadores; sampling afecta principalmente trazas.
- Controlar ingestión con atributos de baja cardinalidad, sampling y excluir health checks repetitivos de telemetry detallada solo tras comprobar sus requisitos de SLO. No descartar exceptions/errores que soporte necesita. Retención mínima necesaria definida por sensibilidad, rúbrica y costo; comparar con el corte observado de workspace (30 días reportados) sin cambiar la retención actual.
- Query de costo/uso orientativa, verificar tabla/columnas con el workspace antes:

```kusto
union AppRequests, AppDependencies, AppExceptions, AppTraces, AppMetrics
| where TimeGenerated > ago(7d)
| summarize billedBytes=sum(_BilledSize) by _ResourceId, Type, bin(TimeGenerated, 1d)
| order by TimeGenerated desc
```

- Alertas con periodo mínimo, agregación, dimensión de servicio y supresión de duplicados; una notificación por incidente con resolución clara. No usar estados flapping como acciones automáticas de escala sin baseline y análisis de costo.
- Resguardar Connection String, tokens y destinos de Action Group en Key Vault/secrets/identidad administrada acordados. Acceso a workbooks y trazas con mínimo privilegio; revisar no exposición de datos personales.
- Activación, DCR, conexión, dashboards y Action Groups reales requieren autorización operativa independiente. Las apps de Chile estaban scale-to-zero al corte; una prueba con Azure no debe iniciar recursos compartidos como efecto incidental.

## 6. Plan de aceptación y demostración H6

La automatización, opciones Bicep, limitación de `ContainerAppHTTPLogs` por privacidad, procedimiento de preflight/what-if/rollback y formato de reporte PASS/FAIL/PARTIAL son canónicos en [Backend `ops/observability`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/tree/master/ops/observability). Su workflow de validación no escribe Azure. `apply-azure.sh` y `certify-azure.ps1` solo se ejecutan desde un deployment autorizado después de aprobar la operación.

**Secuencia protegida corregida (Backend HEAD f2e4395e):** el workflow espera la aprobación del GitHub Environment y verifica la ventana Chile; autentica mediante OIDC; revalida SHA solicitado, HEAD actual de master, CI y servicio seleccionado; solo entonces ejecuta `apply-azure.sh` y despliega imagen. Un SHA no válido falla antes del aplicador y una prueba verifica ese orden. apply-azure.sh ejecuta what-if en cada corrida; si no hay drift omite el deployment ARM. Solo reconcilia cambios de los recursos declarados (diagnostic setting ACA reservado, Workbook, ALT-H6-01 y ALT-H6-03); bloquea Delete/Unsupported y cambios fuera de ese alcance. Su rollback automático restaura únicamente el destino de logs ACA que cambió el script; no revierte recursos ARM que pudieron aplicarse parcialmente, Workbook/alertas ni imágenes/revisiones. Estos requieren inspección y recuperación separada. La certificación verifica nueve servicios, versión SHA, imagen con digest, secretRef por nombre sin leer su valor, revisión saludable, tráfico efectivo y consumidor activo único R16 de Price Audit. ALT-H6-03 compara bytes (500000000), no GB decimales; las pruebas cubren este umbral y los valores incorrectos.

1. La certificación posterior al despliegue valida las nueve aplicaciones y asocia cada exportación `G6_OTEL_STARTED` con el SHA y nombre de su revisión efectiva. Los servicios desplegados antes en la misma oleada conservan su evidencia histórica; no se exige reiniciarlos ni volver a desplegarlos. El límite de espera por ingesta es independiente de la retención consultada.
2. Ejecutar flujo HTTP trazable Gateway→servicio→PostgreSQL en ambiente aprobado; abrir la traza end-to-end y relacionarla con log/correlation id sanitizado.
3. Si mensajería se demuestra como operativa en ese corte, enviar/procesar mensaje en entorno aislado y abrir send→receive→handler bajo contexto correlacionado; presentar fallos/retries/DLQ solo si ocurrieron realmente.
4. Abrir Workbook y filtrar tiempo, servicio, estado, dependencia y versión; distinguir sin datos de saludable.
5. Configurar y demostrar ALT-H6-01 y ALT-H6-02 en entorno y recursos autorizados, verificando notificación y recuperación real. Si alguna capacidad necesaria no está disponible, registrar el límite observado sin presentar una señal simulada como real; conservar separada la autorización para operar Azure.
6. Registrar SHA, flujo/señal, entorno, resultado y evidencia suficiente. Para alertas, incluir configuración/recurso, notificación y recuperación observadas; costos/baseline solo cuando sean pertinentes.

Estados de recurso, configuración, ejecución, alert evaluation, entrega de notificación, recuperación y aceptación académica se registran por separado. Ninguna parte de esta planificación es evidencia de ejecución.
