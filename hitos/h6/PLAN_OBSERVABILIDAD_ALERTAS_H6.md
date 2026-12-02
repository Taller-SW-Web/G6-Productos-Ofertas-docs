# Plan de observabilidad y alertas — H6-07

**Responsable:** Marco Castilla. **Responsables de componentes:** owners técnicos del servicio; auditoría funcional: Miguel Taco/Leonardo López. **Estado:** diseño H6 pendiente de implementación y pruebas. No se declara instrumentación, alertas o dashboard habilitados por este plan ni se crean recursos.

Referencias oficiales de diseño: [Microsoft OpenTelemetry Distro para JavaScript](https://learn.microsoft.com/en-us/javascript/api/overview/azure/monitor-opentelemetry-readme?view=azure-node-latest), [Azure Service Bus end-to-end tracing](https://learn.microsoft.com/en-us/azure/service-bus-messaging/service-bus-end-to-end-tracing), [tablas de Application Insights en Log Analytics](https://learn.microsoft.com/en-us/azure/azure-monitor/app/opentelemetry-filter) y [métricas Azure Service Bus](https://learn.microsoft.com/en-us/azure/service-bus-messaging/monitor-service-bus-reference). Confirmar compatibilidad con SDK/SKU actuales antes de implementación.

## 1. Corte y decisiones de diseño

El objetivo demostrable de H6 es seguir una solicitud real y su correlación entre componentes, consultar logs/trazas/métricas útiles, mostrar un dashboard operativo sencillo y configurar/demostrar en un entorno autorizado las dos alertas internas acordadas. Las dos alertas son objetivo interno H6; no se afirma que la rúbrica académica indique literalmente ese número. Preferir Microsoft OpenTelemetry Distro compatible con Azure Monitor, Application Insights workspace-based, Log Analytics, Azure Monitor Workbooks y Action Groups. Evitar instrumentar dos veces un mismo proceso con SDKs distintos.

La arquitectura de decisión no implica recursos activos. El cierre operativo Chile del 29/11/2026 documenta que las nueve Container Apps estaban scale-to-zero, Service Bus Basic principal Active con 19 colas, `law-g6-apim-chile` conservado con retención documentada de 30 días y App Insights workspace-based ligado al workspace. APIM fue retirado; el Gateway HTTPS directo es temporal. La disponibilidad de cada recurso, vínculo/diagnostic setting, permisos, retención actual, cuota, ingestion y destino de telemetría se revalidan por resource ID antes de diseñar despliegue. No declarar el workspace como backend confirmado para los nueve servicios ni APIM restaurado. Contrastar [`auditoría operativa Chile`](../../docs/AUDITORIA_AZURE_H5_CHILE_CIERRE_2026-11-29.md), [`retiro APIM`](../../docs/RETIRADA_APIM_CHILE_2026-11-29.md) y [`Arquitectura §24`](../../arquitectura/Arquitectura.md).

## 2. Instrumentación según el flujo demostrado

El universo posible comprende `api-gateway`, `catalog-svc`, `taxonomy-svc`, `pricing-svc`, `price-audit-svc`, `promotions-svc`, `inventory-svc`, `combos-svc` y `bulk-svc`. Priorizar la instrumentación útil para un flujo real disponible; no es requisito de este plan instrumentar absolutamente todas las operaciones o certificar los nueve componentes a la vez. Registrar el SHA, los componentes y señales observados y qué quedó pendiente.

### Enfoque y registro

1. En cada proceso NestJS, inventariar SDKs/exporters/instrumentations actuales y versión runtime. Si no hay OpenTelemetry, evaluar `@azure/monitor-opentelemetry` (Microsoft OpenTelemetry Distro para Node.js) y su instrumentación HTTP, PostgreSQL y Azure SDK soportada para las versiones reales. Confirmar primero compatibilidad, entry point CJS/ESM y orden de carga; su inicialización debe preceder a imports instrumentados. No instalarlo aquí.
2. Una instancia SDK/exporter por proceso. Autoinstrumentación HTTP/HTTPS, driver de PostgreSQL y Azure SDK se habilita una sola vez; custom spans solo para operaciones de negocio sin generar spans duplicados para la misma llamada. No combinar Application Insights SDK clásico y distro en paralelo salvo migración aprobada con corte, prueba y política de deduplicación.
3. Configurar `service.name` estable igual al componente; `service.version` = SHA/image tag desplegado; `deployment.environment.name` = ambiente real; `cloud.region` y `cloud.resource_id` solo si se verifica. Usar `APPLICATIONINSIGHTS_CONNECTION_STRING`/identidad autorizada desde secretos gestionados, nunca literal en repository/logs. Verificar si exporter usa identidad administrada o connection string admitida, derechos mínimos de ingestión y salida de red; no volver a conceder roles a recursos APIM retirados.
4. Mantener logs JSON existentes. Crear spans/metrics personalizados únicamente para flujo/outbox/handler cuando auto-instrumentation no aporte evento suficiente, usando API/semconv estable compatible con versión elegida. El trace no reemplaza bitácora/auditoría de negocio.

### Métricas, logs y spans

| Señal | Instrumentación propuesta | Tags/dimensiones de baja cardinalidad | Exclusiones |
|---|---|---|---|
| HTTP servidor/cliente | Conteo requests, duración histogram, status, llamadas dependientes; default instrumentation. | `service.name`, ruta normalizada/template (no URL con SKU), método, status class/code, resultado, dependencia normalizada, environment, version/SHA. | Query string, path IDs/SKU, user ID/email, headers completos, cuerpo, token. |
| PostgreSQL | Duración/resultado de dependencias, pool utilization/error si la librería lo expone y overhead es aceptable. | Nombre lógico de dependencia/operación normalizada, outcome. | SQL textual con literales, connection string, row contents. Preferir query fingerprint sanitizado solo tras validación. |
| Mensajería interna | Envío/recepción/proceso, latency/retry/reject/dead-letter y backlog/outbox durables cuando exista métrica observable. | `messaging.system=azure_service_bus`, namespace/entity pseudonimizada si privacidad/consumo lo permite, operation, outcome, retry reason limitado, service. | Body, PII, SAS/keys, correlation IDs como metric dimensions, IDs de mensaje en dimensiones métricas. IDs pueden estar en logs/spans con acceso controlado y retención aprobada. |
| Logs aplicación | timestamp, level, service, environment, version, route/event normalizado, `trace_id`, `span_id`, `X-Correlation-Id`, `operation_id`, `message_id` donde no sensible, código, duración, outcome. | Campos indexables limitados y structured JSON. | JWT, secreto, passwords, payload/CSV completo, datos personales, SKU si es dato sensible operacional, stack trace en respuesta HTTP; logging de excepción internamente sanitizado. |
| Negocio | Métrica de bulk procesado/resultado, reserva confirmada/rechazada/expirada, mensaje procesado/rechazado, backlog. | Nombre fijo de operación y códigos de outcome enumerados. | No registrar dimensiones ilimitadas de clientes/SKU/identidad. Métricas comerciales solo si regla del dominio lo autoriza. |

Instrumentar cada operación solo si su estado existe realmente en implementación. No mapear `202 Accepted` a éxito terminal. Evitar doble conteo entre instrumentación automática y métricas custom; usar histogramas/contadores sin atributos ilimitados.

### Propagación de correlación

- HTTP: continuar W3C Trace Context (`traceparent`, `tracestate`) con instrumentación compatible. `X-Correlation-Id` de Arquitectura se acepta si viene validado; si no viene, generar un ID aleatorio opaco. Propagar el mismo correlation id en log scope/contexto, conservar trace-id/span-id propios de OTel y establecer relación padre-hijo solo con contexto trace válido. No aceptar un ID arbitrario como credencial ni trust boundary. En el modo temporal Frontend→Gateway directo, validar CORS/headers en el despliegue actual y no cambiar ruta/APIM como parte de telemetría.
- Service Bus Basic: propagar contexto según soporte probado de la Azure SDK/versión instalada. La documentación de Azure define `Diagnostic-Id` como propiedad de `ServiceBusMessage.ApplicationProperties` con formato compatible con W3C Trace Context; verificar en el SDK real si autoinyecta/extracta y produce spans. Cuando no lo haga, mapear explícitamente trace context en `Diagnostic-Id`/formato documentado y probar productor→cola→consumer con `trace_id`, `correlation_id`, `causation_id`, `operation_id`; no copiar body ni enviar claims. Basic tiene entrega independiente por cola; representar cada destino como dependencia separada bajo operación causal común, sin presuponer topics.
- Error: span status/error code semántico y excepción sanitizada; mantener status de transporte y resultado de negocio distintos. Reintentos con backoff tienen spans vinculados/correlacionados y contador de attempt sin tormenta; poison/dead-letter captura motivo enumerado, no body. Timeout/resultado incierto se conserva como incierto hasta reconciliar.
- Validación: traza sintética local/aislada HTTP Gateway→servicio→PostgreSQL; otro escenario de mensajería emisor→Service Bus→consumidor; comprobar un trace id común, spans parent/links, logs correlacionables y errores sin secretos. No utilizar colas productivas para generar errores.

## 3. Dashboard operativo y consultas

Primero verificar recursos, permisos, esquema workspace-based, tablas/columnas y flujo de ingestión. Las consultas siguientes son plantillas KQL condicionadas a encontrar tablas Application Insights compatibles (`AppRequests`, `AppDependencies`, `AppTraces`, `AppExceptions`, `AppMetrics`); adaptar esquema/dimensiones después de comprobar metadata y devolver evidencia de query test. No se afirma que las tablas estén pobladas para cada servicio.

### Dashboard operativo sencillo

Un Workbook o dashboard puede mostrar solicitud/traza/correlación, errores o latencia útil y el estado de señales disponibles, con rango de tiempo y servicio cuando aplique. Cada consulta debe usar señales reales del runtime, mostrar su período/fuente y distinguir falta de datos de salud. No se requieren ocho dashboards/paneles ni catálogo de métricas completo. Las mediciones p50/p95/p99, ingestión, sampling y costos quedan como referencias técnicas opcionales cuando aporten a una decisión.

Ejemplos de forma, **no ejecutados ni validados contra workspace**:

```kusto
// Requiere confirmar columnas de la tabla AppRequests en el workspace destino.
AppRequests
| where TimeGenerated > ago(1h)
| summarize requests=count(), failures=countif(Success == false)
  by AppRoleName, bin(TimeGenerated, 5m)
| extend failureRate=iff(requests == 0, real(null), 100.0 * failures / requests)
| order by TimeGenerated asc
```

```kusto
// Dependencias y distribución de latencia; validar nombres/tipos de columnas primero.
AppDependencies
| where TimeGenerated > ago(6h)
| summarize calls=count(), failed=countif(Success == false),
            p50=percentile(DurationMs, 50), p95=percentile(DurationMs, 95)
  by AppRoleName, Target, Name, bin(TimeGenerated, 15m)
| order by p95 desc
```

```kusto
// Diagnóstico por trace/correlation id redactado; no usar IDs de usuario.
union AppRequests, AppDependencies, AppTraces, AppExceptions
| where TimeGenerated > ago(24h)
| where OperationId == "<TRACE_ID_DE_EJEMPLO>"
| project TimeGenerated, AppRoleName, OperationId, ParentId, Name, ResultCode,
          Success, SeverityLevel, Message
| order by TimeGenerated asc
```

## 4. Alertas propuestas (configuración futura separada)

Los nombres indicados son designadores propuestos, no recursos existentes. Destinatarios finales serán el grupo operativo del G6 definido al aprobar la configuración; Action Group ilustrativo `ag-g6-h6-operacion` debe verificarse y crearse en una tarea operativa aparte. No incluir teléfonos/emails personales en repo. Canal: correo/grupo Teams según disponibilidad y ownership confirmado. Antes de crear reglas, ejecutar baseline de tráfico/errores/colas, calcular umbrales con el comportamiento observado, volúmenes mínimos y coste de evaluación. Alertas en este documento no están configuradas ni son prueba completada.

### ALT-H6-01 — Elevación anormal de 5xx

| Propiedad | Diseño |
|---|---|
| Detecta / recurso | Proporción de solicitudes server-error por componente de ACA/Application Insights. Excluir respuestas 4xx de negocio; particionar por AppRoleName, no por ruta con IDs. |
| Métrica/consulta | `AppRequests`: failures 5xx / requests en ventana, si tabla/campos verificados; alternativamente Azure Monitor metric HTTP requests failed si existe diagnóstico compatible. KQL requiere revisar `ResultCode`, `Success`, `AppRoleName`. |
| Umbral/ventana | Primero medir al menos un periodo representativo del uso controlado y carga normal, por servicio. Configurar umbral sobre percentil/rango de error baseline más margen aprobado, con mínimo de solicitudes y dos ventanas consecutivas para reducir ruido. Documentar el valor resultante, intervalo/evaluation frequency, lookback y supresión; no hay porcentaje numérico definitivo antes de la baseline. La alerta de prueba puede usar umbral bajo temporal sólo en RG de pruebas y se elimina al terminar mediante procedimiento autorizado. |
| Severidad/destino | Sev 2 si impacto de servicio crítico y persistencia confirmada; Sev 3 para degradación acotada, según escala G6 acordada. Action Group propuesto `ag-g6-h6-operacion`; destinatario operativo por confirmar. |
| Provocación segura | En entorno aislado H6, usar una ruta/handler de test ya existente que permita respuesta 5xx y limitarla por volumen bajo; si no existe, no introducir ruta de negocio/flag solo para alertar: validar regla por test de query y alert simulation. Nunca degradar una ACA compartida. |
| Comprobar notificación | Confirmar activación de alert rule, historial de instancia/estado fired y entrega registrada por Action Group/test receiver; guardar hora, alert ID y receptor redaccionado. |
| Recuperación | Retirar condición de prueba, observar dos ventanas de recuperación requeridas por regla, instancia resuelta y acción de notificación de resolución; reconfirmar error baseline. |
| Estado y owner | Diseño pendiente de resource check, baseline, regla/notificación/recuperación. Marco Castilla. |

### ALT-H6-02 — Mensajes muertos/delivery fallida en Service Bus

| Propiedad | Diseño |
|---|---|
| Detecta / recurso | Conteo distinto de cero o aumento sostenido de `DeadletteredMessages` en una cola de prueba aprobada; namespace/cola realmente en uso verificados. No asumir que cada una de las 19 colas forma parte de flujos implementados. |
| Métrica/consulta | Azure Monitor metric Service Bus `DeadletteredMessages` por entity si la métrica está disponible para SKU/entidad; en alternativa, métricas/logs de error de cliente en Application Insights. Validar granularidad/retardo/retención antes de diseñar alerta. No inferir DLQ desde conteo de outbox. |
| Umbral/ventana | Umbral inicial semántico `>0` durante la granularidad mínima confiable, sujeto a baseline y a que la cola soporte dead-letter; se confirma por entidad y falso positivo de mensajes expirados/reprocesos. Evaluación/ventana se elige con latencia de métrica observada. Evitar notificación repetitiva: auto-resolve, suppression/alert processing rule o mute window solo tras fijar seguridad y alcance. |
| Severidad/destino | Sev 2 para dead-letter de flujo de negocio en ejecución; Sev 3 para cola de demo/volumen aislado; política final requiere owner operativo. Action Group propuesto `ag-g6-h6-operacion`; destinatario y canal por confirmar. |
| Provocación segura | Namespace, queue de prueba y productor/consumer desechables en RG aislado. Si DLQ comprobada por la implementación, enviar un mensaje artificial mínimo inválido por el harness documentado y verificar dead-letter; si no hay consumer/ruta segura que dead-letter, no fabricar un evento productivo: usar métricas sintéticas en workbook/alert test y dejar demostración real bloqueada por la capacidad faltante. |
| Comprobar notificación | Capturar metric chart con resource ID/queue/intervalo, alert instance fired, Action Group delivery/test receiver y log sanitizado con correlation id; nunca registrar cuerpo/secreto. |
| Recuperación | Con el harness aislado, resolver causa, reparar/reprocesar según contrato, comprobar métrica vuelve a cero, alert resuelta y notificación de resolución; limpiar queue de test. No purgar cola real. |
| Estado y owner | Diseño pendiente de validar SKU/métrica/instrumentación y canal. Marco Castilla; owner técnico del flujo a confirmar antes de prueba. |

## 5. Costos, cardinalidad y continuidad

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

1. Identificar en el reporte los componentes y SHA que participaron en el flujo observado y anotar qué quedó pendiente; no se requiere un inventario/certificación simultánea de los nueve.
2. Ejecutar flujo HTTP trazable Gateway→servicio→PostgreSQL en ambiente aprobado; abrir la traza end-to-end y relacionarla con log/correlation id sanitizado.
3. Si mensajería se demuestra como operativa en ese corte, enviar/procesar mensaje en entorno aislado y abrir send→receive→handler bajo contexto correlacionado; presentar fallos/retries/DLQ solo si ocurrieron realmente.
4. Abrir Workbook y filtrar tiempo, servicio, estado, dependencia y versión; distinguir sin datos de saludable.
5. Configurar y demostrar ALT-H6-01 y ALT-H6-02 en entorno y recursos autorizados, verificando notificación y recuperación real. Si alguna capacidad necesaria no está disponible, registrar el límite observado sin presentar una señal simulada como real; conservar separada la autorización para operar Azure.
6. Registrar SHA, flujo/señal, entorno, resultado y evidencia suficiente. Para alertas, incluir configuración/recurso, notificación y recuperación observadas; costos/baseline solo cuando sean pertinentes.

Estados de recurso, configuración, ejecución, alert evaluation, entrega de notificación, recuperación y aceptación académica se registran por separado. Ninguna parte de esta planificación es evidencia de ejecución.
