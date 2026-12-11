# Plan de evidencias y demostraciones H6

La evidencia principal es en vivo. El respaldo GitHub será pequeño, reproducible y ligado a SHA/entorno. No crear colecciones masivas de capturas o reportes vacíos. No presentar mocks como integraciones reales.

Para cualquier prueba o corrección H6, registrar lo mínimo necesario para demostrar qué se hizo y qué resultado se obtuvo: versión/commit probado, flujo, resultado, defecto y reproducción si falla, evidencia cuando aporte valor. Preferir un único reporte Markdown por sesión. No exigir automáticamente matrices, reportes HTML/JSON simultáneos, hashes SHA-256 de todos los artefactos, capturas de éxitos sencillos, snapshots por consulta, versiones irrelevantes de herramientas, informes extensos de cobertura ni issues nuevos por hallazgos menores. Mantener SHA de Git, CI/protecciones y distinción entre mock, ejecución local, integración externa y despliegue. Evidencia de seguridad conserva sus controles propios.

## Demo funcional general

Recorrer procesos principales de la aplicación y servicios reales con usuarios/datos de prueba. Preparar prerequisitos, estado inicial, operación, estado final y ruta de recuperación. Para cada paso identificar servicio/API/evento. Si una parte usa mock, declararlo antes de la operación.

## UI/UX

El backlog conserva los 21 identificadores: ocho P0, ocho P1 y cinco P2. Priorizar P0 funcional, luego P1 relevante para demo y P2 cuando lo principal esté estable. No bloquear flujos demostrables por IDs secundarios pendientes. Mantener GIF obligatorio del skeleton loading completo, GIF para interacciones/transiciones y PNG para resultados estáticos. Un GIF puede cubrir varias mejoras relacionadas; reutilizar pruebas existentes y crear automatización focalizada cuando corresponda. No exigir capturas duplicadas, Playwright por ID ni certificación WCAG completa por mejora puntual. Ninguna mejora se declara implementada por este plan.

La extensión UI/UX aprobada se especifica en una única [fuente canónica](EXTENSION_REQUISITOS_UI_UX_H6.md): matriz futura [T-01…T-44](MATRIZ_VERIFICACION_UI_UX_EXTENSION_H6.csv) y evidencias [E-01…E-07](EXTENSION_REQUISITOS_UI_UX_H6.md#6-evidencias-de-la-implementacion-posterior). Complementa los 21 IDs existentes; no implica ejecución. Las E-01…E-07 son evidencias requeridas para el PR posterior de Frontend, no para este expediente documental. Se mantiene el GIF obligatorio del skeleton y la política de artefactos reutilizables; no se requieren 44 videos/capturas ni 44 pruebas independientes.

## OWASP y desarrollo seguro

Seguir el [Plan de pruebas OWASP H6](PLAN_PRUEBAS_OWASP_H6.md), a cargo de Leonardo López, con auditoría de código de Marco. Ejecutar como mínimo dos pruebas OWASP distintas, reales y reproducibles, en entorno local aislado y con datos de prueba; registrar SHA, procedimiento, resultado y evidencia. Los escenarios adicionales dependen de disponibilidad y pertinencia. No ejecutar pruebas activas contra Azure o sistemas compartidos. El plan no afirma que se hayan ejecutado.

Respaldo mínimo: procedimiento, resultado y evidencia suficiente ligados a SHA; no conservar secretos ni datos reales.

## Integraciones con otros grupos

Demostración preferida: observar dato inicial en consumidor externo, realizar una operación real en G6, volver al consumidor y verificar el cambio sin intervención manual; identificar API/evento. Candidatas a verificar: Pricing↔Marketplace, Inventory↔Marketplace, Pricing↔Chatbot, Promotions↔módulo compatible. Una prueba local o fixture no prueba integración autenticada; integración real no prueba homologación externa. Registrar owner, SHA, ambiente, grant y homologación por separado. Puede mostrarse operación legítima iniciada externamente si se confirma el flujo.

## Observabilidad

Seguir el [Plan de observabilidad y alertas H6](PLAN_OBSERVABILIDAD_ALERTAS_H6.md), responsable Marco Castilla. Priorizar una solicitud real correlacionada entre componentes, consultas de señales útiles, un dashboard operativo sencillo y las dos alertas internas acordadas con notificación y recuperación en entorno autorizado. Ese número es objetivo interno, no atribución literal a la rúbrica. Evitar dashboards múltiples e inventarios exhaustivos. Revalidar recursos antes de operar; la guía documental no autoriza cambios Azure.

## Arquitectura y transición APIM

El diagrama editable draw.io se finalizará después de verificar arquitectura desplegada. Base preferida Mermaid. Documentar modo temporal directo a Gateway y restaurar APIM poco antes de la presentación mediante encargo operativo separado. Tras restauración, probar políticas, prefijos, JWT/G7, CORS, correlación y retorno temporal a Gateway directo. Este plan no autoriza cambios Azure ni acredita que APIM esté activo.
