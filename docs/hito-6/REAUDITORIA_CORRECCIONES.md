# Reauditoría final de código R2 — correcciones de interfaz y evidencias

La revisión más reciente considera Backend y contratos aprobables a nivel de código. Se implementan en Frontend #127 las correcciones R2 P1-01 (distribución móvil), P1-02 (cierre según propósito) y P2-01 (capturas tras transición). Evidencias y registro vigente: [matriz visual](EVIDENCIA_VISUAL.md) y [continuidad R2](CONTINUIDAD_CORRECCIONES.md).

Se solicita el dictamen final de **código** con CI del conjunto sobre HEAD finales; se mantienen los tres PR Draft, sin merge. La certificación operativa de Azure/G7/Supabase se gestiona por separado y no es una condición para terminar las correcciones de código, por instrucción expresa del auditor. No se accede a Azure ni se modifican los lotes antiguos.

## Hallazgos responsive posteriores

La revisión de `qa12-paginacion-390.png` confirmó que Gestión de productos aún tenía `gridColumn: "span 2"` con una columna móvil y un selector Estado fijo fuera de la cuadrícula. Se implementó layout responsive, buscador a una columna en móvil y cinco columnas desde escritorio; filtros API/mock, parámetros y paginación permanecen. Nueva prueba geométrica sin aserciones opcionales: **4/4 viewports PASS**, sin colisiones ni overflow, con Tab/Shift+Tab/Enter.

`ProductTypeDetailPage.tsx` fijaba la tabla compartida a 700px aunque sus columnas requieren 920px. `EntityTable.module.css` aplicaba `overflow-wrap:anywhere`, partiendo nombres normales. La tabla de esta pantalla ahora conserva scroll local con columnas legibles y wrapping normal; el ajuste es específico y no altera otras tablas. La regresión de tabla y modal pasó a **2/2 viewports (390/1440)**; el diálogo abre y cierra con teclado y las acciones quedan visibles.

Evidencia nueva: `qa12-filtros-{360,390,768,1440}.png`, `qa10-caracteristicas-asociadas-{390,1440}.png` y `qa10-dialogo-desactivacion-{390,1440}.png`, generadas desde el código probado e inspeccionadas visualmente. La captura anterior mostraba el problema de ancho útil de la primera columna y provocó el ajuste de 180 a 190px; la ejecución final quedó 6/6 PASS.

## Auditoría R1 preservada como antecedente

# Respuesta a auditoría cruzada H6 — 2026-12-10

Conjunto único: Backend #364, Frontend #127 y Docs #173; rama `correcciones-posteriores`. Se mantienen Draft, sin merge ni despliegue. La auditoría del usuario prevalece sobre propuestas anteriores del plan. No se divide en PR por incidencia.

| Hallazgo | Cambio y evidencia | Estado |
|---|---|---|
| P0-01 | Extensión contractual H6 de Gateway para POST `crearExportacionAuditoriaPrecios`: conserva 503 `EXPORTACION_NO_ADMITIDA` del provider. No habilita el código para otros endpoints ni errores originados por Gateway. E2E con Price Audit y Gateway HTTP reales, JWKS local y adaptador real de Frontend: rechazo previo a INSERT recuperable, error genérico posterior incierto. 2 E2E y 24 pruebas de problemas PASS. | Implementado; CI del HEAD registrado en PR |
| P0-02 | Sin acceso Azure, confirmado por Gabriel. Resultados SQL y `sent_at` no prueban consumo. Procedimiento de diagnóstico de solo lectura adjunto. No se reanudaron ni modificaron los lotes históricos. | BLOQUEADO; importación masiva no certificada |
| P1-01 | Bucket privado probado en Supabase local descartable y posteriormente creado en producción mediante `20261210224257` (sin certificación funcional productiva). Adaptador usa `apikey`; `sb_secret_` no se envía como Bearer JWT. Dos pruebas CSV/PDF por cada tipo de clave real (opaque y JWT), PostgreSQL 17, acceso privado, objeto inmutable, permisos, descarga y reinicio Nest PASS. Script reproducible en CI, sin credenciales publicadas. | Laboratorio real PASS; bucket productivo creado y verificado (migración `20261210224257`); variables privadas ACA y cambio de revisión pendientes de Axel |
| P1-02 | Recuperación asistida documentada: buscar job por propietario/filtros, recuperar por GET con exportId; nunca repetir POST por ausencia de respuesta ni limpiar todas las marcas. Regresión 390/1440 conserva marca histórica `1`, otra marca y cero POST adicionales al recuperar. | Laboratorio PASS; caso original del tester PENDIENTE por falta de sesión/telemetría originales |
| P1-03 | Evidencias adicionales de Catálogo, plantillas Bulk, Auditoría, Inventario, baja y conteos de Taxonomía en 390/1440, más Características previa en cuatro anchos. Cerrar incertidumbre conserva el bloqueo. Detalle de variante también traduce estado de preparación. | Evidencia local; ver matriz visual y límites |
| P1-04 | Workflows principales mediante `workflow_dispatch` sobre ramas actuales mientras los PR siguen Draft, conforme a la petición expresa de auditoría. CI enlaza Docs #173, Backend #364 y Frontend #127; incorpora E2E Gateway, Storage real y regresiones visuales H6. | Resultado y HEAD exactos en PR; no sustituir por checks Draft skipped |

## Release coordinado obligatorio

El release incluye **api-gateway**, price-audit-svc y Frontend de los HEAD aprobados. Publicar solo Price Audit dejaría el contrato runtime antiguo y convertiría el rechazo en 500. Verificar por Gateway el 503 tipado y el 503 genérico antes de cerrar QA-06. Mantener objetos y referencia privada `audit-storage:` durante cualquier rollback.

Axel es el único autorizado para despliegue y rollback productivos después del cierre de revisión y controles operativos. Estas pruebas no certifican producción, cambio de revisión ACA, identidad G7 ni transporte Service Bus real.

## Condiciones operativas de R1 (separadas del cierre de código R2)

CI integral satisfactoria sobre HEAD finales, diagnóstico Azure verificable de P0-02 y corrección probada si hay causa de código, comprobación asistida del caso original y evidencias operativas Storage autorizadas. Estas condiciones siguen pendientes de certificación operativa por sus responsables; por la instrucción R2 no bloquean solicitar el dictamen final de código.

## Diagnóstico pendiente de P0-02: solo lectura

1. Operador con acceso al entorno identifica namespace, resource group, identidad administrada, revisión activa y digest de bulk-svc e inventory-svc. Registrar hora UTC y alcance; no extraer secretos ni connection strings.
2. Leer metadatos y métricas de `g6.bulk.from.inventory`: estado, contadores active/deadletter/scheduled/transfer, recepción/errores/throttling durante 2026-11-28 07:12–07:19 UTC y ventana actual. No deducir pérdida por cola vacía.
3. Usar exclusivamente **peek** en cola y DLQ, acotado y sin lock/settlement. Registrar message_id, correlation_id, subject, content_type, applicationProperties, enqueue/deadletter time, delivery_count y deadletter reason/error sanitizados. No receive, complete, abandon, defer, replay, purge ni cambio de maxDeliveryCount.
4. Leer asignaciones RBAC efectivas y su ámbito: identidad real del consumidor debe tener Data Receiver; publicador Data Sender. Comprobar existencia/estado de credencial administrada y variables de nombres de cola sin mostrar secretos. Considerar propagación y asignaciones heredadas.
5. Revisar logs de inicio/recepción/errores y trazas de revisiones históricas y actual. Correlacionar ambos batch_id, `payload.message_id`, outbox.event_id y correlation_id; distinguir ID de envelope de ID de outbox. Verificar si consumer está habilitado, transport=service-bus y revisión efectiva contiene handler Inventory→Bulk.
6. Contrastar Inbox/resultado Bulk y commit SQL con entrega recibida y ACK. `sent_at` solo acredita publicación reconocida por broker; no acredita handler ni commit del consumidor. Si faltan logs por retención, dejar explícito el intervalo sin evidencia.
7. Si aparece causa de código/configuración corregible, reproducir en entorno descartable con Service Bus real, corregir y probar éxito/deduplicación/fallo antes de ACK en Backend #364. No alterar los dos lotes históricos: `f11aaf4f-2866-4ea8-acf8-e4d1f4b5170c` y `5afc2a53-5a18-4b86-b57a-69dacdf14abd`.

Entregable mínimo: revisión/digest, cola/DLQ/metadatos sanitizados, RBAC efectivo, trazas correlacionadas y causa probada o límite de observabilidad. La prueba SQL con transporte simulado existente sigue siendo una regresión de laboratorio.
