# Plan de evidencias y demostraciones H6

La evidencia principal es en vivo. El respaldo GitHub será pequeño, reproducible y ligado a SHA/entorno. No crear colecciones masivas de capturas o reportes vacíos. No presentar mocks como integraciones reales.

## Demo funcional general

Recorrer procesos principales de la aplicación y servicios reales con usuarios/datos de prueba. Preparar prerequisitos, estado inicial, operación, estado final y ruta de recuperación. Para cada paso identificar servicio/API/evento. Si una parte usa mock, declararlo antes de la operación.

## UI/UX

El backlog ejecutable está en [Plan de mejoras UI/UX H6](PLAN_MEJORAS_UI_UX_H6.md): ocho tareas P0, ocho P1 y cinco P2, a cargo de Miguel Taco. Recorridos: (1) inicio y personalización; (2) Catalog e Inventory; (3) Pricing; (4) Bulk; (5) accesibilidad y responsive. El plan toma el Design System y las decisiones UX internas; la referencia externa [build-for-good-ux-skill](https://github.com/alper-dev/build-for-good-ux-skill) inspira la calidad de estados y recuperación, sin copiar código ni cambiar contratos. La interacción en vivo es evidencia principal; Playwright/a11y/CI son respaldo. Las mejoras implementadas deben adjuntar evidencia visual en Frontend, enlazada desde issue/PR y registrada en la [matriz de evidencias](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/blob/master/docs/h6/evidencias-ui-ux/MATRIZ_EVIDENCIAS_UI_UX_H6.md): GIF para criterios dinámicos (skeleton loading exige la secuencia completa en GIF; PNG aislado no es suficiente) y PNG para resultados estáticos, combinando ambos cuando corresponda. Esto no sustituye pruebas automatizadas ni demostración en vivo. La matriz se integra mediante PR documental de Frontend aún pendiente; no declarar mejoras implementadas o verificadas por el plan.

## OWASP y desarrollo seguro

Seguir el [Plan de pruebas OWASP H6](PLAN_PRUEBAS_OWASP_H6.md), a cargo de Leonardo López, con auditoría de código de Marco. Ejecutar en local con base descartable, datos artificiales y credenciales de test; incluye autenticación, autorización, SQLi, XSS y ZAP con alcance controlado. Mostrar también CodeQL, Gitleaks y análisis de dependencias con sus resultados CI. Elegir al menos dos pruebas OWASP distintas para demostrar. El plan no afirma que se hayan ejecutado.

Respaldo mínimo: instrucciones reproducibles, matriz de casos/esperados/resultado, colección/configuración de ejecución, resumen y enlaces a artefactos CI existentes. Registrar SHA, entorno y alcance. No conservar payloads destructivos ni datos reales.

## Integraciones con otros grupos

Demostración preferida: observar dato inicial en consumidor externo, realizar una operación real en G6, volver al consumidor y verificar el cambio sin intervención manual; identificar API/evento. Candidatas a verificar: Pricing↔Marketplace, Inventory↔Marketplace, Pricing↔Chatbot, Promotions↔módulo compatible. Una prueba local o fixture no prueba integración autenticada; integración real no prueba homologación externa. Registrar owner, SHA, ambiente, grant y homologación por separado. Puede mostrarse operación legítima iniciada externamente si se confirma el flujo.

## Observabilidad

Seguir el [Plan de observabilidad y alertas H6](PLAN_OBSERVABILIDAD_ALERTAS_H6.md), responsable Marco Castilla. Demostrar en Azure trazas entre servicios, logs/métricas y correlación, dashboard operativo, al menos dos alertas reales con notificación y recuperación de incidente. Preferir OTel Distro/integración Azure Monitor y recursos verificados; evitar SDK duplicado. El corte Chile 29/11/2026 documenta ACA scale-to-zero, Service Bus Basic Active y APIM retirado; revalidar estado antes de operar. Hasta ejecución, toda instrumentación, panel y alerta permanece como diseño H6 pendiente. No crear recursos ni alterar configuración como parte del expediente documental.

## Arquitectura y transición APIM

El diagrama editable draw.io se finalizará después de verificar arquitectura desplegada. Base preferida Mermaid. Documentar modo temporal directo a Gateway y restaurar APIM poco antes de la presentación mediante encargo operativo separado. Tras restauración, probar políticas, prefijos, JWT/G7, CORS, correlación y retorno temporal a Gateway directo. Este plan no autoriza cambios Azure ni acredita que APIM esté activo.


## Preparación local

Usar la [Guía de entorno integrado H6](GUIA_ENTORNO_LOCAL_INTEGRADO_H6.md) como procedimiento único. Las evidencias deben identificar SHA y distinguir mock, API local, autenticación real, flujo integrado y despliegue.
