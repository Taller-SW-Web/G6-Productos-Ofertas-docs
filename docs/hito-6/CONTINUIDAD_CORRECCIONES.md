# Integración posterior a R2 — 2026-12-10

## P1-01 — Frontend y master

Frontend #127 integra `master` `7cfe4cbf603080f1cebdd114e8f7a66cbb1532f1` mediante merge normal, HEAD `d1534e06bb393614bfcdc2e857cfb90aa6ff6d8b`. Conserva ambas líneas: `onDismiss` y foco accesible de master; `dismissBehavior`, avisos protegidos, preparación, idempotencia, conteos y contraste de H6. Se revisan también los solapamientos automáticos en BatchStatusPanel, ExportJobPanel, ProductTypeDetailPage y pruebas de catálogo/inventario. No se descartan cambios de otros integrantes ni se usa force-push.

38 unitarias focalizadas y 25 E2E PASS; TypeScript y lint PASS. Los tests de conciliación ahora cierran/restauran el detalle y verifican que permanezcan resumen, recuperación y bloqueo, sin repetir mutaciones. Capturas 390/1440 regeneradas desde el merge e inspeccionadas: véase [evidencia visual](EVIDENCIA_VISUAL.md). CI integral sobre HEAD publicado en el mismo PR.

## P1-02 — MK-001 Bulk

Backend #364 incorpora `a9324ca6be53b6d5b90b6c6ce497154cfadeb546`. El run fallido `48667279814` terminó en arranque de Supabase antes de ejecutar pruebas comerciales; su salida interna estaba redirigida y no se conservó como artefacto, por lo que no se afirma una causa raíz sin evidencia. El nuevo arnés usa puertos libres, servicios necesarios para Storage con health checks vigentes, valida bucket privado, conserva diagnóstico sanitizado si falla y detiene su stack temporal. El arranque local real y consulta de privacidad PASS.

Se corrige además la selección cruzada: Backend #364 usa PR #127 fijado por SHA y rechaza cambios del candidato durante el run. Las suites originales de navegador real, recuperación, almacenamiento, migraciones, performance e idempotencia permanecen intactas. La ejecución definitiva y CI integral se registran por URL en los mismos PR.

## P2-01 — Supabase ya aplicado

Proyecto `slzglmtiyrzygpkiuthf`, bucket `price-audit-exports`, `public=false`, límite `33554432` bytes (32 MiB), MIME exclusivamente `text/csv` y `application/pdf`. Migración productiva **ya aplicada por el solicitante**: `20261210224257`, nombre `g6_h6_price_audit_private_exports_bucket_20261210`. Lecturas de historial y `storage.buckets` confirmadas. [SQL exacto archivado](evidencias/supabase/20261210224257.aplicada.sql), fuera de migradores: **no ejecutar nuevamente**.

El runbook Backend y las referencias históricas se actualizan. Los documentos fuente del plan permanecen como antecedente, no como estado operativo actual. Esta ronda no ejecutó migraciones ni escrituras productivas. Faltan las variables privadas Azure y certificación PDF/CSV con G7, a cargo de Axel. Los dos lotes históricos PROCESSING no se modifican ni reenvían.

Los tres PR se mantienen Draft, sin merge ni despliegue; se espera dictamen final y autorización coordinada. HEAD, CI integral y mergeable definitivos quedan registrados en sus PR para evitar SHAs autorreferentes.

## Cierre integral posterior — filtros y Características asociadas

Frontend #127 mantiene el merge normal previo de `master` (`7cfe4cb`); Backend #364 se reconcilió con `master` (`9d4898d`) mediante merge normal en el checkout de esta campaña. Docs #173 ya contiene `master` (`774eff6`) como ancestro. Backend `ci.yml` conserva restauración APIM, controles H6, Storage, contratos y checks cruzados con PR #127/#173; se revisó el diff semántico y el merge no tuvo conflicto textual.

En `src/features/catalog/components/ProductFilters.tsx`, P1-01 elimina el span fijo de dos columnas, hace el buscador de una columna en móvil y de dos columnas desde desktop (992px), y presenta todos los filtros en una cuadrícula coherente. Se conserva la paginación y la lógica de filtros/URL/modos. `tests/h6-responsive-corrections.spec.ts` comprueba cajas, anchuras mínimas, proporción del buscador en escritorio, overflow del documento y recorrido Tab/Shift+Tab/Enter a 360/390/768/1440.

P2-01 fija a 920px la tabla de asociaciones: columnas Característica 190px, Tipo 100px, Regla 180px, Estado 120px, Condición 210px y Acciones 120px. El scroll sigue dentro de la región enfocada por teclado. `EntityTable` admite clases específicas para ancho fijo y envoltura normal solo en esta tabla; no se cambian las demás tablas. Se verifica texto no fragmentado, ancho útil, scroll interno sin overflow de documento y operación/cierre del diálogo de baja en 390/1440.

Playwright focalizado: **6/6 PASS**. Chromium, modo mock. Capturas finales inspeccionadas y guardadas en este repositorio. Typecheck/lint y CI integral se registran con su resultado y SHA una vez completados. No se ejecutaron migraciones ni se accedió a producción. Supabase conserva la migración ya aplicada `20261210224257`; pendientes operativos Azure/G7 y lotes históricos siguen sin cambios.

# Reauditoría final de código — R2 (2026-12-10)

Alcance autorizado: mismos PR Backend #364, Frontend #127 y Docs #173, rama `correcciones-posteriores`, todos Draft y sin merge. Backend y contratos son aprobables a nivel de código según la revisión recibida; no se necesita nueva migración SQL ni acceso Azure para este cierre.

| Hallazgo R2 | Corrección / evidencia | Estado de código |
|---|---|---|
| P1-01 Distribución móvil | Scroll horizontal nativo contenido, tabla mínima 840px, ubicación y estados con ancho legible; conserva las seis columnas y todas las filas. Región enfocada por teclado e indicación móvil. Pruebas 390/1440 verifican ausencia de overflow del documento, ancho de ubicación y desplazamiento hasta estados. | Implementado y probado localmente |
| P1-02 Cierre de avisos | `dismissBehavior`: informativos/éxitos desaparecen por completo; errores/advertencias conservan resumen y recuperación. Se marcan explícitamente también avisos informativos de operación pendiente, datos antiguos y lectura requerida. Cerrar no ejecuta onClose de dominio, no borra marcas ni desbloquea POST. | 6 pruebas unitarias y regresión de incertidumbre |
| P2-01 Diálogos | Capturas esperan animaciones finitas, confirman opacidad 1 y usan animations: disabled. Reactivación y baja comprobadas a 390/1440: fondo opaco, sin modificar el modal. | Capturas regeneradas e inspeccionadas |

Evidencias en Docs `docs/hito-6/EVIDENCIA_VISUAL.md`. Pruebas focalizadas de interfaz: 19 PASS. Tipos, lint, CI integral y HEAD definitivos se registran en los mismos PR; no se introduce un SHA autorreferente en este archivo. El cierre de código queda sujeto al dictamen final del auditor.

## Certificación operativa separada

Por instrucción expresa de la reauditoría, Azure, pruebas reales G7 y Storage productivo no bloquean este cierre de correcciones de código. Axel diagnosticará cola, DLQ, permisos y revisiones de los dos lotes históricos; no se modifican ni reenvían. El bucket `price-audit-exports` ya está creado y verificado en `slzglmtiyrzygpkiuthf` por la migración productiva `20261210224257`: privado, 33554432 bytes, MIME CSV/PDF. Pendientes variables privadas Azure y certificación operativa a cargo de Axel. Axel realizará despliegue Azure/Vercel y rollback después de la revisión y los controles aplicables. No se certifica importación masiva ni PDF productivos por pruebas simuladas.

## Registro anterior R1 (contexto histórico)


> Actualización de reauditoría 2026-12-10: ver [respuesta consolidada en Docs #173](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/blob/correcciones-posteriores/docs/hito-6/REAUDITORIA_CORRECCIONES.md). Gateway preserva el rechazo tipado y se incluye obligatoriamente en release. Supabase real aislado pasó CSV/PDF con sb_secret y service_role JWT (4 casos), PostgreSQL 17, privacidad, permisos y reinicio Nest; esto no certifica ACA/producción. CI integral se solicita por workflow_dispatch manteniendo Draft, por instrucción expresa del auditor. P0-02 sigue BLOQUEADO: Gabriel confirmó que no hay acceso Azure. Caso original del tester PDF pendiente; recuperación asistida y regresión de marcas antiguas disponibles. No se tocaron lotes históricos ni producción.

# ESTADO DE CONTINUIDAD — G6 H6

- Backend: [PR #364](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/364), código validado `99f257531b21772de51b8ebd07d31db0ed957671`.
- Frontend: [PR #127](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/127), código validado `dd4dc33c885d0f71912310ff1372e92562fe744c`.
- Docs: [PR #173](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/pull/173), contrato validado `c228876efa1f0f71cef9500df90832c09f6487ff`.

Fecha: 2026-12-10. Rama de los tres repositorios: `correcciones-posteriores`.
Agente: Codex; encargo de Gabriel Poma, sin Issue independiente.
Estado de R1 histórico: **EN REVISIÓN / PENDIENTE DE VALIDACIÓN OPERATIVA**. La separación vigente entre código y operaciones está en R2, arriba.

Los HEAD y enlaces definitivos se registran en los PR integrales (no se introduce un SHA autorreferente en este archivo). Un PR por repositorio, sin merge ni deploy en esta sesión.

## Alcance implementado

| ID | Implementación / evidencia | Estado de cierre |
|---|---|---|
| QA-01 | Catálogo: Enter en input no envía implícitamente; foco al primer error una sola vez por intento de guardado. Validación conserva errores. Playwright crea producto con importe negativo y navega después de guardar. | Probado local; pendiente tester desplegado |
| QA-02/03 | Mapper central `preparationStatusLabel`, Completo y explicaciones de medidas, imagen e Inventario, sin estados raw desconocidos. | Implementado; prueba de presentación y regresión |
| QA-04 | Se conserva exportación Bulk; sin cambios de firmante, bucket ni credenciales. Regresión de formatos y Storage existente. | Cierre histórico conservado; sin nueva certificación productiva |
| QA-05 | Título sin `(v2)`; template_version sigue en 2 y mantiene 16 columnas. | Probado Playwright |
| QA-06 | Adaptador Supabase privado, objetos inmutables, descarga autenticada por propietario, fuente OFL empaquetada, limpieza segura, rechazo tipado previo al INSERT y latch incierto conservado. | PostgreSQL 17 + HTTP Storage aislado PASS; pendiente Supabase/ACA |
| QA-07 | Dashboard sin tabla SKU ni drawer duplicado; mantiene KPI, alertas, distribución y filtros; enlace a Control de stock. | Regresión Playwright PASS |
| QA-08/09 | Etiqueta/ayuda/error fuera de la fila de controles, botón responsive, badges neutrales legibles con ajuste de texto largo. | Capturas 360/390/768/1440 y teclado locales |
| QA-10 | Listado lleva al detalle en API; acciones limitadas a gestor, 202 conserva operación en sesión por usuario/tipo, polling y consulta tras recarga, rechazo IN_USE legible. | Regresión local CLEAR/IN_USE; pendiente G7 y registro QA real autorizado |
| QA-11 | SQL pagina primero y agrega asociaciones ACTIVO con característica ACTIVO; cero explícito; campo aditivo en listado, adapters sin GET por fila. Cliente antiguo sin campo muestra No disponible. | PostgreSQL y componentes/adapter PASS |
| QA-12 | Mantine Pagination size="sm" (32 era escala de fuente, no píxeles), separación menor y mínimo clicable de 32px. | Playwright y tema compartido |
| X-01 | `DismissibleAlert` reutilizado por FeedbackAlert y todos los Alert directos: cerrar oculta detalle, conserva resumen y permite restaurar. No invoca callbacks que reinician dominio. | Playwright: cerrar incertidumbre no habilita POST |
| IMP-00 | Lectura de Supabase confirma dos lotes históricos pendientes; test de retorno Inventory→Bulk completed/rejected y deduplicación con SQL real. | Parcial: falta telemetría Azure para causa histórica |
| IMP-01 | Regresión de parser/plantillas oficiales CSV/XLSX, errores, tamaños y columnas; test nuevo recibe ambos formatos con precio positivo y stock local. | Probado en laboratorio, no descarga G7 productiva |
| IMP-02/03 | Fixtures descartables: CSV/XLSX, SKU único, precio 49.90, stock=1, paso Catálogo, resultado Pricing y resultado Inventario, lote terminal e Inbox único. | Resultados downstream simulados; no certifica altas/precio/balance comerciales reales |
| IMP-04 | Dedupe SQL, errores de parser, límites, tests de guard; se conserva incertidumbre y bloqueo de reenvíos. | Local PASS; G7 runtime pendiente |

## Pruebas y límites

- Backend: 185 unitarias de Auditoría y mensajería/tipo de producto; 62 de Bulk/Storage/guard/reglas de baja; suites PostgreSQL 17 de exportaciones, Storage privado, conteo y retorno; tres pruebas existentes Catalog/Bulk/Inventory con persistencia real y transporte simulado.
- Frontend: 56 Playwright existentes (`h6-incidencias`, `price-audit`, `taxonomy-mk010`); 15 nuevas regresiones `h6-correcciones` y repetición focalizada de AUD-H4-02; 118 unitarias de Taxonomía iniciales, test agregado posterior, y dos componentes de conteo. Tipos, lint y build se informan por HEAD en PR.
- Contratos: `npm --prefix swagger run validate`: OpenAPI 0.7.0-rc.3, 159 operaciones, cero issues. Nuevos campos/código son aditivos, sin alterar versiones técnicas ni AsyncAPI.
- Los comandos exactos y resultados finales están en la descripción del PR. No sumar ejecuciones repetidas como pruebas distintas.
- Evidencia inicial con doble HTTP ampliada por Supabase real local descartable y ambas credenciales de servidor. Reiniciar Nest demuestra persistencia fuera del proceso; no sustituye reemplazo de revisión ACA.
- Las capturas históricas de esta ronda se tomaron en tema claro antes de integrar `UiPreferencesProvider` (`master` / PR #128, que habilita tema claro y oscuro). Mock UI y G7 de laboratorio no equivalen a producción.
- CI integral pendiente del HEAD y del flujo de revisión. Los PR permanecen Draft conforme a AGENTS.md; no marcar Ready, fusionar ni desplegar sin revisión/autorización aplicable.

## Evidencia operativa de solo lectura (2026-12-10)

- Proyecto Supabase `slzglmtiyrzygpkiuthf`: `bulk-private` privado, `price-audit-exports` no existía en la consulta histórica R1. Estado actualizado: creado por la migración `20261210224257`, verificado privado, 32 MiB y MIME CSV/PDF; véase el registro de esta ronda.
- Lotes `f11aaf4f-2866-4ea8-acf8-e4d1f4b5170c` y `5afc2a53-5a18-4b86-b57a-69dacdf14abd`: PROCESSING, Inventario PROCESSING, 0 filas terminales; en el segundo, Catálogo COMPLETED.
- Resultados Inventario `inventory.bulk.stock.adjust.completed`, schema_version=1, producer=inventory-svc, kind=result. Entregas a `g6.bulk.from.inventory` con sent_at el 28/11 07:12:51 y 07:18:13 UTC, attempts=1, last_error=null.
- `outbox.event_id` y `payload.message_id` son distintos. El relay actual usa payload.message_id, como exige el contrato. Esa diferencia por sí sola NO demuestra un defecto histórico ni autoriza modificar IDs.
- No se dispone de Azure CLI/telemetría autenticada en este entorno. Falta comprobar cola, DLQ, metadatos, revisión actual, RBAC y correlación con logs. No se infiere la causa de una cola vacía ni de ausencia de trazas.
- No se ejecutó escritura SQL, creación de bucket, importación, ajuste de balance, replay histórico ni deploy en producción.

## Decisiones y bloqueos operativos

1. QA-04 sigue cerrado funcionalmente por la evidencia histórica; no reconfigurarlo.
2. PDF/CSV privados en bucket exclusivo `price-audit-exports`; sin Azure Files ni claves de servidor en VITE.
3. Solo `EXPORTACION_NO_ADMITIDA` del POST (problem+json, HTTP503) garantiza no INSERT. 500/503 genérico, transporte y respuesta perdida conservan latch. No se borran marcas antiguas masivamente.
4. No se añadió búsqueda de exportaciones por correlación ni idempotencia durable pública: no existe contrato homologado. Una sesión con incertidumbre previa requiere recuperación asistida con su identidad/filtros/hora y SQL/telemetría de solo lectura; nunca repetir automáticamente. Riesgo residual explícito.
5. Bucket ya creado y verificado mediante la migración `20261210224257`; Axel debe completar las variables privadas del servicio y su certificación; testers G7 deben autorizar dos altas QA y, separadamente, inventario de una unidad en ubicación validada. Esos gates no bloquean el PR de código.
6. Axel ejecuta exclusivamente despliegue y rollback productivos, usando SHAs/digests de los PR aprobados. Sin merge/deploy en esta sesión.

## SIGUIENTE ACCIÓN EXACTA

Revisar el conjunto de PR y sus HEAD/checks. Completar la lectura Azure de `g6.bulk.from.inventory` y registrar causa histórica en este checkpoint sin replays. Con revisión favorable, ejecutar CI integral del HEAD, completar Storage/G7 en entorno autorizado y verificar caso original antes del release de Axel. Para Supabase/ACA seguir el runbook Backend `docs/hito-6/OPERACION_PRICE_AUDIT_STORAGE.md`.

## Rollback

No hay migración de esquema: las referencias `audit-storage:<artifactId>` se guardan en la columna privada existente, nunca en el DTO público. Conservar bucket/objetos y credenciales durante rollback. Una imagen anterior que desconoce esa referencia no puede descargar exportaciones nuevas: mantener backend compatible con Storage o deshabilitar nuevas admisiones y aplicar corrección focalizada; no borrar objetos ni reescribir filas para regresar a disco efímero. Los archivos locales antiguos solo son recuperables si existe su volumen/directorio anterior. Frontend admite backend previo sin conteo con texto No disponible y conserva 503 genérico como incierto.
