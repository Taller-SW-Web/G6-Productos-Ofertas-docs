# Hito 6 — índice y reglas del expediente

**Regla común de evidencia:** Para cualquier prueba o corrección H6, registra lo mínimo necesario para demostrar qué se hizo y qué resultado se obtuvo: versión/commit probado, funcionalidad o flujo, resultado, defecto y reproducción si falla, y evidencia cuando sea necesaria. Conserva la distinción entre mock, ejecución local, integración externa y despliegue. No se exigen automáticamente matrices o reportes duplicados, hashes de artefactos, capturas de éxitos sencillos ni snapshots por cada consulta. SHA de Git sí; SHA-256 de artefactos solo si un control técnico pertinente lo requiere. La CI obligatoria, protecciones GitHub y evidencias de seguridad se mantienen.

## Fuente de verdad

[`../HITO_6.md`](../HITO_6.md) contiene la rúbrica, los pesos y el estado inicial. Docs es la fuente normativa; Backend y Frontend deben enlazar al expediente sin copiar definiciones completas. La [matriz de aceptación](MATRIZ_ACEPTACION_H6.md), el [reparto de trabajo](REPARTO_TRABAJO_H6.md) y el [plan de evidencias/demos](PLAN_EVIDENCIAS_Y_DEMOS_H6.md) desarrollan el alcance. Los requisitos H6-03, H6-06 y H6-07 tienen planes especializados: [OWASP](PLAN_PRUEBAS_OWASP_H6.md), [UI/UX P0/P1/P2](PLAN_MEJORAS_UI_UX_H6.md) y [observabilidad/alertas](PLAN_OBSERVABILIDAD_ALERTAS_H6.md). Son diseños/backlog; no certifican implementación ni ejecuciones. La [auditoría textual H5 de los tres repositorios](INVENTARIO_REFERENCIAS_H5.md) y su [inventario CSV por ruta, línea y decisión](INVENTARIO_REFERENCIAS_H5.csv) mantienen la trazabilidad de las referencias conservadas/corregidas.

## Alcance

H6 cubre resumen funcional, arquitectura final, seguridad OWASP, demo, integración entre módulos, UI/UX, observabilidad y repositorios. La auditoría de funcionalidad H6 abarca los ocho servicios de negocio y API Gateway. Hito 5 permanece histórico; se conservan sus contratos, pruebas, identificadores, actas y evidencias. La vigencia de contratos depende de su versión y aprobación técnica.

## Planes técnicos especializados

| Requisito | Fuente detallada | Responsable | Corte de estado |
|---|---|---|---|
| H6-03 OWASP y desarrollo seguro | [Plan de pruebas OWASP](PLAN_PRUEBAS_OWASP_H6.md) | Leonardo López; revisión de código Marco Castilla | Casos diseñados; todos pendientes de ejecución local reproducible. |
| H6-06 UI/UX | [Plan/backlog de 21 IDs](PLAN_MEJORAS_UI_UX_H6.md), [extensión canónica UIUX-01…05](EXTENSION_REQUISITOS_UI_UX_H6.md), [matriz T-01…T-44](MATRIZ_VERIFICACION_UI_UX_EXTENSION_H6.csv) | Miguel Taco; auditoría de código Marco Castilla | Backlog previo conservado; extensión acordada y pendiente de implementación/verificación. Documentación no equivale a ejecución. |
| H6-07 observabilidad y alertas | [Plan de observabilidad y alertas](PLAN_OBSERVABILIDAD_ALERTAS_H6.md) | Marco Castilla | Diseño pendiente; no se crean/activan recursos ni reglas en este PR. |

Los planes definen por separado acuerdo, diseño, implementación, ejecución de pruebas y evidencia. Toda aceptación de resultado requiere SHA/versión, entorno y alcance observados.

## Arquitectura y transición APIM

El diagrama de despliegue final será editable `.drawio`; crear una base Mermaid y reproducirla/editarla en draw.io. Debe incluir únicamente componentes y conexiones confirmados: Vercel, APIM restaurado, Gateway, ocho servicios, Container Apps/red, Service Bus Basic, Supabase PostgreSQL/Storage, identidad G7, consumidores externos, Application Insights, Log Analytics, Azure Monitor y alertas, según aplique y se verifique.

El [expediente de recuperación APIM Chile](RECUPERACION_APIM_CHILE.md) registra el estado efectivo verificado el 10/12/2026: la revisión `2` (`h6-a44cf3f23c86469bb4e7502c2d0562a2`) está publicada en `https://apim-g6-productos-chile.azure-api.net/api/v1` con 154 operaciones, el Gateway directo (`api-gateway--0000010`) conserva su ingress externo para continuidad/rollback, el PR de transición de proxy en Frontend ([Frontend #126](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/126)) está listo para revisión y la configuración/despliegue en Vercel queda bajo autorización de Marco. Las 133 pruebas positivas humanas constan como `NO_EJECUTADO_POR_DECISION_DEL_RESPONSABLE` y las 41 pruebas autenticadas M2M permanecen pendientes bajo coordinación de Gabriel Poma. Los procedimientos de [retiro](../../docs/RETIRADA_APIM_CHILE_2026-11-29.md) y [respaldo](../../docs/AZURE_APIM_CHILE_RESTORE_2026-11-29.md) conservan el corte histórico.

Criterios para transición: configuración del destino HTTP del frontend; lógica comercial inalterada; sin doble prefijo `/api/v1`; JWT G7, roles, scopes y CORS compatibles en ambos modos; correlación/observabilidad verificables; consumidores externos contractualmente compatibles; retorno temporal a Gateway directo sin revertir negocio; y verificación de autenticación, rate limiting, cuotas y demás políticas APIM aprobadas. Cada estado se registra como recurso disponible, configuración, despliegue, ejecución, resultado de pruebas o certificación funcional; no se infiere uno de otro.

## Entorno local

La guía breve [Entorno local para pruebas](ENTORNO_LOCAL_PARA_PRUEBAS.md) enlaza los kits PostgreSQL y Service Bus existentes y explica sus límites. PostgreSQL local permite probar esquemas/datos; existe un emulador local de Azure Service Bus para probar transporte y mensajería compatible. La conexión del emulador con microservicios requiere integrar su adaptador. Azure real sigue siendo necesario para validar Managed Identity/RBAC y el despliegue cloud. No se asume arranque automático de nueve componentes ni autenticación del Frontend sin G7.

## Política local/Azure

Preferir los kits locales para UI/UX, pruebas OWASP aisladas con datos descartables, PostgreSQL y pruebas de transporte con el emulador local de Service Bus. El emulador no certifica integración comercial, Managed Identity/RBAC ni comportamiento cloud; esas validaciones y el despliegue requieren Azure. Encender recursos Azure requerirá un encargo operativo separado.

## Estados

Cada criterio comienza pendiente salvo evidencia H6 comprobable. Mantener separados requisito académico, alcance G6, criterios internos, dependencias, evidencia prevista, implementación real y resultado real de pruebas. No usar PASS, COMPLETADO ni CERTIFICADO sin evidencia asociada a commit/versión, entorno y alcance.
