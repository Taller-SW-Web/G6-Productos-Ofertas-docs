# Plan de evidencias y demostraciones H6

La evidencia principal es en vivo. El respaldo GitHub será pequeño, reproducible y ligado a SHA/entorno. No crear colecciones masivas de capturas o reportes vacíos. No presentar mocks como integraciones reales.

## Demo funcional general

Recorrer procesos principales de la aplicación y servicios reales con usuarios/datos de prueba. Preparar prerequisitos, estado inicial, operación, estado final y ruta de recuperación. Para cada paso identificar servicio/API/evento. Si una parte usa mock, declararlo antes de la operación.

## UI/UX

Recorridos: (1) inicio y personalización; (2) Catalog e Inventory; (3) Pricing; (4) Bulk; (5) accesibilidad y responsive. Mostrar P0: errores contextuales recuperables, skeletons, carga/éxito/fallo, validación y foco, protección contra pérdida/duplicación, eficiencia de solicitudes y progreso Bulk. P1: microinteracciones, estados vacíos, jerarquía/navegación, tablas/búsquedas/filtros/paginación, accesibilidad/responsive y confirmaciones. P2: dashboard configurable, accesos rápidos, favoritos y persistencia de preferencias no sensibles. La interacción en vivo es evidencia principal; Playwright/a11y/CI son respaldo. No exigir capturas comparativas.

## OWASP y desarrollo seguro

Realizar pruebas activas localmente con bases descartables: auth sin JWT, JWT inválido y válido; autorización sin permisos; entradas SQLi verificando integridad; salida XSS segura; ZAP dinámico solo en entorno autorizado. Mostrar también los controles existentes CodeQL, Gitleaks y análisis de dependencias con sus resultados CI. Elegir al menos dos pruebas OWASP distintas para demostrar; el material no afirma que se hayan ejecutado.

Respaldo mínimo: instrucciones reproducibles, matriz de casos/esperados/resultado, colección/configuración de ejecución, resumen y enlaces a artefactos CI existentes. Registrar SHA, entorno y alcance. No conservar payloads destructivos ni datos reales.

## Integraciones con otros grupos

Demostración preferida: observar dato inicial en consumidor externo, realizar una operación real en G6, volver al consumidor y verificar el cambio sin intervención manual; identificar API/evento. Candidatas a verificar: Pricing↔Marketplace, Inventory↔Marketplace, Pricing↔Chatbot, Promotions↔módulo compatible. Una prueba local o fixture no prueba integración autenticada; integración real no prueba homologación externa. Registrar owner, SHA, ambiente, grant y homologación por separado. Puede mostrarse operación legítima iniciada externamente si se confirma el flujo.

## Observabilidad

Demostrar en Azure trazas entre servicios, logs/métricas y correlación, dashboard operativo, al menos dos alertas reales con notificación y recuperación de incidente. Preferir OTel Distro/integración Azure Monitor y recursos existentes; evitar SDK duplicado. Hasta la ejecución, todo se mantiene como objetivo H6 pendiente. Respaldo: configuración pertinente y enlaces a alertas/consultas/ejecuciones sin secretos.

## Arquitectura y transición APIM

El diagrama editable draw.io se finalizará después de verificar arquitectura desplegada. Base preferida Mermaid. Documentar modo temporal directo a Gateway y restaurar APIM poco antes de la presentación mediante encargo operativo separado. Tras restauración, probar políticas, prefijos, JWT/G7, CORS, correlación y retorno temporal a Gateway directo. Este plan no autoriza cambios Azure ni acredita que APIM esté activo.
