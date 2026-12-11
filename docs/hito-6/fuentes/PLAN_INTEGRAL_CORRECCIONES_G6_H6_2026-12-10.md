# G6 Productos y Ofertas — ORDEN INTEGRAL DE CORRECCIÓN CON CONTINUIDAD ENTRE AGENTES (Hito 6)

**Fecha de corte:** 10/12/2026 (Perú)
**Origen principal:** `IncidenciasEncontradas.md`, reporte QA de la versión desplegada del 09/12/2026.
**Alcance ampliado:** certificación y diagnóstico de **importación masiva de productos**, exportación PDF y requisito transversal de cierre de mensajes.
**Naturaleza:** especificación **integral, autocontenida y acumulativa** que **Leonardo Vera, Gabriel Poma o Axel Cueva pueden continuar indistintamente**, incluso si el agente anterior agotó sus tokens o interrumpió su sesión. **NO hay asignación de módulos ni tickets por persona.** El trabajo avanza en **los mismos PR abiertos de cada repositorio**, sobre los mismos branches, hasta que todo el alcance esté integrado. **Única atribución nominal exclusiva: Axel Cueva ejecuta el despliegue de Azure y Vercel y los rollbacks de producción**; cualquier persona puede preparar el release, revisar y completar código.
**Objetivo:** implementar **todo el alcance disponible sin cierres ni PR por incidencia**: once hallazgos abiertos del QA, requisito X-01, diagnóstico/corrección y certificación de importación masiva, y regresión de exportación Bulk ya certificada. Permitir **relevo ilimitado entre agentes** sin perder el estado técnico, seguido de **un único release final** a cargo de Axel, con todas las evidencias y sin comprometer datos ni integraciones de terceros.

> **Regla de interpretación:** `CONFIRMADO` significa que hay evidencia de código, base de datos, configuración o una prueba comunicada; `PENDIENTE DE VALIDACIÓN` significa que el hallazgo del tester todavía no tiene cierre en la versión desplegada. Un error reportado no se declara corregido solo porque existe un test o un PR. Las decisiones técnicas de este plan ya están tomadas; cualquier condición no demostrada se convierte en un *gate verificable*, no en una suposición.

---

## 0. MANDATO PRIORITARIO — TODO EL ALCANCE EN LOS MISMOS PR, RELEVOS SIN REPARTO

**Esta sección tiene prioridad sobre cualquier referencia histórica a responsables, frentes, fases o entregas parciales.** Los IDs QA/IMP identifican requisitos, **no propietarios**. **Vera, Poma y Axel son completamente intercambiables para análisis, backend, frontend, tests, contratos e integración.** La única excepción es **la ejecución del despliegue/rollback productivo, exclusiva de Axel**.

1. **Una orden, backlog completo.** El encargo incluye QA-01…QA-12 (QA-04 solo regresión), X-01, IMP-00…IMP-04, correcciones de backend/frontend, documentación/contratos y pruebas. El agente activo debe trabajar cuanto pueda sobre **todos los pendientes**, sin reservar archivos, áreas o incidencias para una persona concreta.
2. **Un PR vivo por repositorio afectado**, como objetivo: un PR Backend, uno Frontend y uno Docs **solo si es necesario**. Cada PR se abre una vez, permanece **Draft** mientras falten correcciones, y **los siguientes agentes continúan exactamente en la misma rama y el mismo PR**. No crear PR/ramas nuevos por cambiar de agente, agotar tokens o abordar otro hallazgo. Se permiten varios commits sucesivos en el mismo PR.
3. **Relevo por contexto/tokens, no por módulos.** Si Vera se detiene, Poma o Axel retoman **cualquier pendiente**; si Poma se detiene, Vera o Axel continúan; si Axel está implementando, Vera o Poma también pueden retomar los mismos PR. La identidad del agente nunca condiciona el alcance.
4. **Estado duradero de continuidad.** Cada PR mantiene un bloque `ESTADO DE CONTINUIDAD` en su descripción o un documento versionado `docs/hito-6/CONTINUIDAD_CORRECCIONES.md` en esa misma rama (si el archivo se conserva en el repo, usarlo como registro técnico y no como contenido visible del producto). Registrar: HEAD, PR, trabajos **COMPLETADOS / EN CURSO / PENDIENTES / BLOQUEADOS**, archivos cambiados, últimas pruebas, errores reales, próxima acción exacta, decisiones fijas y riesgos. Actualizarlo **antes de agotar contexto, interrumpir la sesión o entregar el turno**, incluso si todavía no hay CI completa.
5. **Retomar sin reiniciar.** El nuevo agente abre **este MD**, los PR y el registro más reciente; comprueba `git status`, rama, HEAD remoto y últimos commits/diffs; reanuda desde el primer pendiente o trabajo a medio hacer. **No repite auditorías completas ni reescribe soluciones ya implementadas** salvo regresión o contradicción demostrada. No debe esperar a que el usuario vuelva a narrar el proyecto.
6. **Trabajo secuencial sobre la misma rama como predeterminado.** Para evitar pisar commits entre agentes, permitir un **único agente que haga `push` simultáneamente por rama/PR**. Si trabajan en paralelo, coordinar ramas/worktrees efímeros y **consolidarlos de inmediato en el PR original**, sin abrir entregas separadas. Antes de cada `push`, sincronizar con el remoto; prohibido `force-push`, sobrescribir commits ajenos o modificar `master` directamente.
7. **Implementación integral, controles breves.** Cambiar todo lo que esté al alcance dentro del conjunto de PR, con tests rápidos focalizados durante el desarrollo y **CI integral del HEAD final**. No detenerse a pedir un prompt por hallazgo o montar un proceso Draft→Ready→Deploy por cada corrección.
8. **Bloqueos acotados; desarrollo continuo.** Investigar IMP-00 y corregir PDF/UI de manera independiente del gate de importación productiva. Si una acción requiere autorización (crear bucket, costos, mutar datos comerciales, replay de eventos históricos, cambio incompatible de contrato/seguridad), anotarla como **BLOQUEADO POR AUTORIZACIÓN** y avanzar con el resto; ninguna cláusula del documento autoriza esa escritura por sí sola.
9. **Un gate final, un release.** Cuando **todos** los componentes permitidos estén integrados en los mismos PR, efectuar revisión cruzada, CI integral, pruebas aisladas y evidencia. Solo entonces pedir revisión/merge final y pasar el paquete a **Axel** para el despliegue coordinado de Azure/Vercel y su rollback si fuera necesario.
10. **Informe único, actualizable.** El resultado de cada turno no es una entrega nueva sino una actualización del estado compartido: `PRs/HEAD | trabajo incorporado | tests | pendientes | bloqueos | siguiente acción`. El informe de cierre final contiene la matriz QA/IMP/X, SHAs, CI, revisiones/digests, pruebas de testers, evidencias y riesgos residuales.

### 0.1. Contrato de continuidad que debe cumplir CUALQUIER agente

**Al iniciar una sesión de continuación:**

```text
1. Leer PLAN_INTEGRAL_CORRECCIONES_G6_H6_2026-12-10.md completo.
2. Recuperar PR Backend / Frontend / Docs existente y su HEAD, sin crear otro PR.
3. Leer ESTADO DE CONTINUIDAD del PR o docs/hito-6/CONTINUIDAD_CORRECCIONES.md.
4. Verificar git status / branch / upstream / nuevos commits, conflictos y checks.
5. Tomar el próximo requisito pendiente prioritario, aunque lo haya comenzado otro agente.
6. Implementar y probar tanto alcance como permita la sesión en el mismo PR.
7. Commit y push normales (sin force), actualizar el checkpoint, informar nuevo HEAD.
8. Si se agota el contexto, documentar la acción exacta para que otro continúe.
```

**Plantilla obligatoria del checkpoint (actualizarla, no apilar respuestas inconexas):**

```markdown
## ESTADO DE CONTINUIDAD — G6 H6
- Fecha UTC y última persona/agente que editó: ...
- Backend: rama ... / PR ... / HEAD ...
- Frontend: rama ... / PR ... / HEAD ...
- Docs (si aplica): rama ... / PR ... / HEAD ...
- Estado global: EN DESARROLLO / LISTO PARA REVISIÓN / LISTO PARA AXEL / BLOQUEADO
- Completados e integrados: QA-.., X-.., IMP-.. (archivos + commit + prueba)
- En curso: ID; archivo; cambio empezado; estado exacto / tests pendientes
- Pendientes: IDs restantes ordenados por prioridad, sin designar persona
- Bloqueos externos: condición, evidencia, autorización requerida; NO ejecutado
- CI / pruebas: comando, commit SHA, PASS/FAIL; no reciclar resultados de otro HEAD
- Decisiones intocables: QA-04 cerrado; PDF en Supabase privado; no replay histórico; ...
- SIGUIENTE ACCIÓN EXACTA: archivo/función/escenario y resultado esperado
- Riesgos y controles de rollback: ...
```

**Ejemplo de relevo correcto:** Vera trabaja sobre `PR Backend #X` y deja integrados PDF/Storage y un checkpoint. Al terminar sus tokens, Poma hace `git fetch` sobre **la misma rama**, revisa el checkpoint, continúa la investigación IMP-00 y añade commits al **mismo `#X`**. Si después Axel necesita corregir el worker de Price Audit, también lo hace en `#X`; **su intervención no crea otro PR ni convierte el ticket en suyo**. En frontend se sigue la misma regla para `PR Frontend #Y`. Los identificadores `#X/#Y` son marcadores; usar los PR reales, nunca inventar un número.

### 0.2. Exclusividad de despliegue (única responsabilidad nominal)

- **Vera, Poma o Axel:** pueden diagnosticar, programar cualquier módulo, cambiar tests y contratos, actualizar los PR, revisar, resolver conflictos, preparar release notes y evidencias.
- **Axel exclusivamente:** comprueba la preparación operativa de la ventana y las autorizaciones recibidas, **ejecuta** cambios/despliegues productivos en Azure Container Apps y Vercel, verifica revisiones/digests/tráfico y ejecuta rollback productivo si hace falta. La creación o modificación de recursos Supabase productivos sigue requiriendo la autorización de escritura correspondiente; este documento no la concede de forma implícita.
- La disponibilidad de Axel para desplegar **no obliga a reservarle ninguna corrección de código** ni impide que otros agentes terminen la implementación.

---

## 1. Estado del entorno y evidencias de referencia

| Componente | Estado verificado o comunicado | Implicación |
|---|---|---|
| Backend activo | Nueve Container Apps `Healthy`; SHA informado por Azure y auditoría: `12d206c432995bbb09f96802847136c5ecfa5bc2` | Validar el SHA/digest efectivo **otra vez antes de cada despliegue**. `Healthy` no certifica cada función. |
| Frontend de producción | Alias `https://g6-productos-ofertas.vercel.app`, deployment identificado `dpl_CF7XWKKUXpCiD6vzQB1NgEv1MinQ`, SHA frontend `78abae8b2b2cfa1e7b4afca638ab66234def97cc` | Los hallazgos UI afectan al bundle real; corregir en código y publicar vía Axel. |
| Enrutamiento | Vercel en modo `api`, apuntando al API Gateway ACA directamente, **sin APIM en el camino activo** | No reconfigurar APIM ni G7 para corregir estas incidencias. |
| Supabase | Proyecto `slzglmtiyrzygpkiuthf` (`ACTIVE_HEALTHY`); bucket `bulk-private`, `public=false` | Mantener credenciales privadas fuera del frontend y del repositorio. |
| Exportación Bulk | **1 trabajo CSV `COMPLETED` y 1 XLSX `COMPLETED`**, 2 manifiestos `RESULTADO_EXPORTACION`, 2 objetos en `bulk-private`; testers entregaron ambos archivos descargados | **QA-04 CERRADO funcionalmente**. Conservar los dos archivos, IDs y capturas. No volver a cambiar la configuración interna sin necesidad. |
| Importación Bulk histórica | **2 lotes `PROCESSING` desde el 28/11/2026**, con resultado de Inventario pendiente en Bulk | **Bloqueo de certificación end-to-end que debe analizarse antes de hacer nuevas altas con stock**. |
| Auditoría de precios | `price_audit.export_jobs` = **0**; revisión auditada de `price-audit-svc` sin `AUDIT_EXPORT_DIRECTORY` ni `AUDIT_EXPORT_FONT` | **QA-06 abierto P0**. La exportación PDF actualmente no está certificada. |
| Taxonomía | `taxonomy.master_deactivation_operations`: **0 operaciones `PRODUCT_TYPE`**; los tipos comerciales conocidos están vinculados a productos activos | **QA-10 no diagnosticado hasta localizar POST/rol y respuesta de negocio**. No forzar desactivaciones. |

**Fuentes:** reporte original de QA y auditoría de Codex del 10/12/2026; lectura directa de tablas `bulk.export_jobs`, `bulk.file_manifests`, `bulk.batch_jobs`, `bulk.batch_rows`, `bulk.row_domain_steps`, `bulk.outbox`, `bulk.outbox_delivery`, `bulk.inbox`, `inventory.inbox`, `inventory.outbox`, `inventory.outbox_delivery`, `price_audit.export_jobs`, `taxonomy.master_deactivation_operations` y `storage.objects`; código de los SHA de referencia. Las consultas fueron de **solo lectura**. La entrega física de CSV/XLSX y la operatividad percibida proceden de los testers; no se han calculado hashes de esos archivos en este documento.

### 1.1. Regla de participación: todos pueden hacer cualquier corrección

**No existe responsable preferente, titular de módulo ni división de QA/IMP por persona.** Vera, Poma o Axel pueden abrir el PR inicial, continuar una solución escrita por otro agente, añadir los tests faltantes, corregir otro módulo y actualizar el checkpoint. El siguiente turno retoma el último estado disponible, incluso si el anterior terminó por límite de tokens.

Los únicos límites son **técnicos y operativos**: (a) trabajar en la misma rama y PR por repositorio, sin sobrescribir trabajo ajeno; (b) revisión cruzada del conjunto antes de merge; (c) **solo Axel realiza el despliegue y rollback productivos**; (d) ninguna cuenta o agente realiza escrituras productivas no autorizadas.

No editar directamente `master`. Usar los PR integradores **ya existentes**; si todavía no existen, abrir **una sola vez** un PR Draft por repositorio realmente afectado y registrar su URL en `ESTADO DE CONTINUIDAD`. El cambio de agente, de tokens, de módulo o de incidencia **jamás es motivo para duplicar PR**.

---

## 2. Matriz maestra de los doce hallazgos QA

| ID | Evidencia del reporte del 09/12 | Prioridad | Dictamen a 10/12 | Decisión adoptada |
|---|---|---|---|---|
| **QA-01** | Catálogo: después de un input erróneo/negativo + `Enter`, el foco queda bloqueado en ese campo | **P1** | Reportado; causa de UI/form pendiente de reproducción exacta | No impedir navegación entre campos; validar sin secuestrar foco y realizar enforcement al enviar |
| **QA-02** | Reactivación de variantes muestra `COMPLETED` en inglés | **P2** | **Confirmado en frontend de producción**: literal en `VariantReactivationDialog.tsx` | Mostrar `Completo` y mapear todos los estados técnicos a español |
| **QA-03** | Mensajes rojos de requisitos de reactivación son técnicos | **P1** | Texto técnico confirmado en vista; alcance exacto según QA | Redacción comprensible, preservando condiciones reales y bloqueo seguro |
| **QA-04** | Bulk: «Solicitar exportación» no admitida | **P0 → CERRADO** | **CSV y XLSX completados y descargados; persistencia/objetos confirmados** | **No corregir nuevamente ni tocar el firmante**; solo archivar certificación y regresión |
| **QA-05** | «Plantillas de importación (v2)» | **P2** | **Confirmado** en `BulkDownloadsPage.tsx` | Título visible «Plantillas de importación», preservando la versión técnica 2 del archivo |
| **QA-06** | Precio histórico: «Exportar PDF» bloqueado por «Solicitud pendiente de reconciliación» | **P0** | **Causa backend y frontend confirmada**; no hay jobs | Implementar **Supabase Storage privado** para PDF/CSV de auditoría, fuente TTF y tratamiento selectivo del error de preadmisión |
| **QA-07** | Inventario: bloque «Inventario analítico por SKU» duplica Control de Stock | **P2** | Componente existente en código; requiere comprobar vista final por modo | Quitar del Dashboard **solo la tabla SKU duplicada**, conservar KPIs, alertas y distribución |
| **QA-08** | Taxonomía: «Agregar valor» desalineado | **P2** | Layout en `CharacteristicCreatePage.tsx` identificado | Ajustar layout responsive y baseline visual en pantalla estrecha/ancha |
| **QA-09** | Taxonomía: badges naranjas poco legibles | **P1** | Problema visual reportado; badges `variant="light"` en código | Reemplazar por estilo semántico de alto contraste, no por colores arbitrarios locales |
| **QA-10** | Tipo de producto: no se logra desactivar | **P1** | **Causa exacta no demostrada**; 0 operaciones PRODUCT_TYPE y restricciones IN_USE plausibles | Recuperar acción en UI API, verificar guard/POST y distinguir autorización, operación asíncrona y rechazo legítimo |
| **QA-11** | Tipo de producto: botón «Consultar cantidad» en vez de conteo inmediato | **P2** | **Confirmado**: fallback N+1 bajo demanda cuando `caracteristicasAsignadas` es null | Agregar conteo en backend/DTO paginado con SQL agregado eficiente; quitar botón |
| **QA-12** | Paginación numérica demasiado grande | **P2** | Componente común identificado | Reducir tamaño visual desde shared/theme sin sacrificar objetivo táctil, foco ni accesibilidad |

**Además:** `X-01` = requisito transversal de QA ya planteado por coordinación: mensajes informativos, advertencias y errores **descartables con «×» o «Cerrar»** donde sea seguro. No forma parte de los doce hallazgos escritos del MD del 09/12; se agrega explícitamente como requisito adicional del Hito 6.

**Estados:** cerrado: **1/12** (QA-04); pendientes de cierre probado: **11/12**. El que una fila diga «confirmado en código» no equivale a «corregido».

---

## 3. Especificaciones de corrección por ticket

### QA-01 — Foco atrapado en formularios de Catálogo (P1)

- **Código a inspeccionar:** `src/features/catalog/components/ProductFormFields.tsx`, `src/features/catalog/hooks/useProductForm.ts`, `src/features/catalog/pages/ProductCreatePage.tsx`, `ProductEditPage.tsx` y componentes de variante si comparten controles.
- **Decisión:** la validación local debe mostrar un mensaje junto al campo sin impedir tabulación, clic en otro input ni edición posterior; `Enter` no debe reenfocar en bucle ni forzar un submit que secuestre el foco. Al **confirmar/guardar**, sí se mantiene la validación y el foco puede ir al primer error de manera accesible.
- **No hacer:** desactivar validaciones de backend, aceptar valores negativos inválidos, eliminar avisos o permitir un guardado inconsistente.
- **Pruebas:** crear/editar producto, escribir número negativo, `Enter`, mover a otro campo con mouse/Tab, editar los demás, corregir antes de guardar; probar teclado, botón Guardar y mensajes. Agregar Playwright y unitarias del formulario concreto.
- **Aceptación:** ninguna navegación entre inputs queda bloqueada por un valor todavía no corregido; Guardar sigue rechazando datos inválidos.

### QA-02 y QA-03 — Reactivación y activación de variantes (P2/P1)

- **Código comprobado:** `src/features/catalog/components/VariantReactivationDialog.tsx` (muestra literalmente `COMPLETED` para preparación de inventario y exhibe `inventoryStatus` raw), `VariantActivationDialog.tsx`, `ProductActivationDialog.tsx`, helpers de presentación y tests.
- **Decisión QA-02:** introducir una función central `estadoPreparacionLegible()` o reutilizar mapper existente. `COMPLETED → Completo`; `PENDING/IN_PROGRESS → Pendiente/En proceso` según contrato; estados no reconocidos → mensaje neutro sin exponer código bruto. Los **DTO y estados internos no cambian**.
- **Decisión QA-03:** sustituir fórmulas como «Identidad y combinación de atributos válidas e inmutables», «Perfil físico completo en kg/cm» o códigos internos por instrucciones de usuario: «Completa las medidas (peso, largo, ancho y alto)», «Sube una imagen válida», «Espera a que Inventario termine la preparación», etc. Asegurar que cada requisito fallido explique **qué falta** y **qué acción está permitida**. No sugerir reemplazar una imagen si falló solo la consulta de disponibilidad: ofrecer **Reintentar consulta**.
- **UX:** los mensajes se pueden cerrar sin habilitar botones de activación indebidamente; los checklists deben conservar condiciones en tiempo real. En `loading/error` no mostrar marca verde obsoleta.
- **Aceptación:** ningún texto `COMPLETED`, `PENDING`, `IN_USE`, código técnico o UUID aparece en la interfaz normal cuando existe una traducción funcional; tests para estados favorable, pendiente, fallo y red/Storage indisponible.

### QA-05 — Título de plantillas (P2)

- **Archivo preciso:** `src/features/bulk/pages/BulkDownloadsPage.tsx`, título `Plantillas de importación (v2)` (línea 146 en SHA auditado); ajustar aserciones de `tests/h6-incidencias.spec.ts` y otras suites.
- **Decisión:** reemplazar **solo el título visible** por **«Plantillas de importación»**. Mantener `template_version=2`, headers CSV/XLSX, descargas, validación y nombre técnico de archivo si el contrato lo exige.
- **Aceptación:** el usuario no ve `(v2)` en el encabezado; ambas plantillas oficiales siguen descargándose y admitiendo la versión requerida.

### QA-06 — Restaurar exportación PDF en Price Audit (P0)

**Causas confirmadas:** revisión activa sin `AUDIT_EXPORT_DIRECTORY` ni `AUDIT_EXPORT_FONT`; `AuditFileExportWorker.supports('PDF')` devuelve falso y el controller responde `503` **antes del INSERT**. En el frontend `httpAuditRepository.ts` clasifica **todo POST 5xx** como `unknown`; `useAuditExport.ts` conserva un latch de `sessionStorage`, y la UI muestra reconciliación aunque el 503 de preadmisión no generó job. `price_audit.export_jobs` sigue vacío al corte.

**Decisión de arquitectura ya aprobada:** **NO utilizar Azure Files**; persistir PDF/CSV de Auditoría en **Supabase Storage**, separado del bucket de Bulk. Los archivos de auditoría permanecen privados y **solo Price Audit** descarga para el usuario autenticado.

**Implementación backend (la realiza quien continúe el PR):**

1. Preparar en el mismo trabajo integral la creación mediante procedimiento autorizado del bucket **privado** `price-audit-exports` en el proyecto `slzglmtiyrzygpkiuthf`; no usar `catalog-products` (público) ni mezclar con `bulk-private`. Verificar cuotas, tamaño máximo y acceso de servicio. La creación requiere autorización de escritura; **este documento no la ejecuta**.
2. Crear adaptador `AuditExportStorage`/`SupabaseAuditExportStorage` con `put`, `get`, `remove`, `ready`, timeouts, límites de bytes, referencias privadas validadas e idempotencia/objetos inmutables. Reutilizar patrones seguros del `BulkStorageService`, **no copiar sus credenciales** ni exponerlas a cliente.
3. Refactorizar `apps/price-audit-svc/src/exports/audit-file-worker.ts`: conservar `renderPdf()`/`renderCsv()` y la lógica de procesamiento con PostgreSQL; reemplazar `writeFile/rename/readFile` por el adaptador durable. El `COMPLETED` debe producirse **solo después de subida confirmada**. Descargar únicamente el objeto de ese job; limpiar huérfanos con reglas seguras y sin borrar un archivo por fallo ambiguo de `COMMIT`.
4. Revisar `apps/price-audit-svc/src/persistence/audit.repository.ts` y `apps/price-audit-svc/src/http/audit.controller.ts`. **Preferencia:** mantener esquema y contrato existente (`export_id`, `download_url=null`, ruta `GET /exportaciones/:exportId/archivo`), almacenando una referencia opaca reversible por `jobId`/`artifactId` si el contrato interno actual lo permite. Si una migración fuese inevitable, documentar aprobación separada y compatibilidad de históricos; nunca modificar tablas productivas por ensayo y error.
5. Incluir fuente TTF/OTF con licencia y cobertura de caracteres en imagen de Price Audit; el `Dockerfile.service` corre como `USER node` y no aporta explícitamente una fuente. Validar legibilidad y procedencia. Desacoplar `supports()`/`ready()` de `AUDIT_EXPORT_DIRECTORY` cuando Storage remoto esté habilitado. Mantener soporte para despliegues antiguos si es necesario para rollback.
6. Configurar en `price-audit-svc` URL y credencial de servidor hacia Supabase, bucket privado y ruta real de fuente; **no `VITE_`, no log de secretos**. No establecer `AUDIT_EXPORT_DIRECTORY` a una carpeta efímera como solución definitiva.
7. Conservar autorización `GESTOR_COMERCIAL` y propiedad del trabajo para consultar/descargar; no crear URLs públicas ni presigned URLs persistentes.
8. Probar que fallo de subida, timeout, objeto ausente, reemplazo de revisión, job ajeno, caracteres latinos, CSV y PDF devuelven estados correctos sin un falso `COMPLETED`.

**Implementación frontend (la realiza quien continúe el PR):**

- Archivos: `src/features/price-audit/adapters/httpAuditRepository.ts`, `src/features/price-audit/hooks/useAuditExport.ts`, `src/features/price-audit/pages/AuditExportPage.tsx` y sus pruebas.
- Distinguir explícitamente **rechazo de preadmisión garantizado por contrato** (respuesta tipada y documentada que certifica ausencia de trabajo) de **timeout, desconexión, pérdida de respuesta y 5xx genérico incierto**. **No convertir indiscriminadamente todo `503` en seguro para reintentar**: ese mismo código puede aparecer en otras etapas. Si el contrato actual no diferencia inequívocamente preadmisión, acordar una variante tipada mínima con backend/docs.
- En un rechazo confirmado de preadmisión: mostrar explicación corta, descartable y permitir nuevo intento **manual** posterior; limpiar solamente el marcador asociado cuando la ausencia de trabajo esté acreditada.
- En un resultado incierto: preservar latch y prohibir reenvío automático. No eliminar masivamente marcas antiguas de `sessionStorage` sin trazabilidad. Dado que Auditoría hoy solo busca por `export_id`, documentar recuperación asistida y **resolver dentro de este mismo corte**, si el contrato puede ampliarse de forma compatible y aprobada, un mecanismo durable de correlación/idempotencia; de no ser viable sin romper contrato, mantener bloqueo seguro y dejar un riesgo residual explícito con recuperación asistida. **No convertir esto en una excusa para postergar el resto del fix**.
- Probar 202, 400/401/403/422, 503 tipado preadmisión, 503 sin tipo fiable, 500, timeout, respuesta perdida, cambio de filtros, cambio de usuario y sesión previamente bloqueada.

**Criterio de cierre:** CSV y PDF autorizados reciben `202`, crean fila en `price_audit.export_jobs`, llegan a `COMPLETED`, generan objeto privado durable, se descargan desde Gateway y siguen descargables tras **reemplazo controlado de revisión**. El `503` de preadmisión no deja el mensaje erróneo de reconciliación en una sesión nueva; los verdaderos inciertos siguen protegidos. Axel ejecuta y verifica el despliegue real.

### QA-07 — Eliminar tabla redundante de inventario (P2)

- **Código:** `src/features/inventory/pages/InventoryDashboardPage.tsx`, `src/features/inventory/components/DashboardStockPanel.tsx` (título «Inventario analítico por SKU»).
- **Decisión:** retirar la **tabla por SKU del Dashboard** o reemplazarla por un enlace **«Ir a Control de Stock»**. **Conservar** KPI, alertas, distribución por ubicación, filtros válidos, marcas de actualización y contenido original de Control de Stock.
- **Importante:** `tests/h6-incidencias.spec.ts` ya contiene una expectativa de ausencia que contradice el componente montado en parte del código. Ejecutar pruebas reales en `api` y con el mismo pathname/estado del tester; no concluir que el ticket está cerrado por la sola existencia del test.
- **Aceptación:** Dashboard sin duplicado en desktop/móvil; Control de Stock conserva tabla, filtros, paginación y navegación accesible.

### QA-08 y QA-09 — Taxonomía: campo «Agregar valor» y contraste (P2/P1)

- **Código:** `src/features/taxonomy/pages/CharacteristicCreatePage.tsx`: `Group align="flex-end"`, `TextInput` con `description/error`, botón lateral, `Badge variant="light"`.
- **Decisión QA-08:** crear fila responsive predecible con alturas de alineación consistentes; en pantallas estrechas apilar botón a ancho completo en lugar de recortar campo. Contemplar `error` que aumenta la altura del control.
- **Decisión QA-09:** usar tokens semánticos del design system con contraste legible en tema claro/oscuro; ningún naranja sobre fondo casi naranja. No depender solo del color para distinguir estado.
- **Aceptación:** capturas a 360/390/768/1440 px, con errores de validación y listas largas; texto claramente legible, botón alineado, sin overflow.

### QA-10 — Desactivar tipo de producto (P1)

**Datos relevantes:** existe `POST /api/v1/tipos-producto/:id/desactivar` con autorización comercial y seguimiento asíncrono `GET /api/v1/taxonomia/operaciones/:operationId`. La tabla `taxonomy.master_deactivation_operations` no registra ninguna operación `PRODUCT_TYPE` al corte. La lista `src/features/taxonomy/pages/ProductTypeListPage.tsx` en modo `api` abre **`/tipos-producto/:id/esquema`** (pantalla de lectura), mientras la página `ProductTypeDetailPage.tsx` contiene la acción de baja: **ruta/UI candidata concreta a corregir**.

**Decisiones:**

1. **Restablecer acceso visible a la acción** para usuario G7 con rol `GESTOR_COMERCIAL`: desde listado de modo `api`, mostrar detalle/acción real, sin desviar a pantalla exclusivamente de esquema. No mostrar acción habilitada a quien carece de permiso.
2. Conservar el proceso asíncrono: `202` significa **solicitud recibida**, no baja terminada; consultar operationId hasta `COMPLETED`, `REJECTED` o `FAILED`; refrescar estado desde backend sin inventarlo.
3. **No modificar las reglas de negocio**: Catalog debe responder `CLEAR` o `IN_USE`; si el tipo tiene productos o variantes activos, el rechazo es correcto. Mostrar explicación útil («No se puede desactivar porque tiene productos activos asociados») con opción de cerrar mensaje.
4. Diagnóstico de QA original: recuperar request/response/actor/rol/correlationId (si existe). Si `POST` nunca salió, corregir UI; si fue 401/403, permisos/guard; si `202`, auditar operación y mensajería; si `IN_USE`, **no es fallo de servicio** sino expectativa de prueba errónea.
5. Probar baja efectiva exclusivamente sobre un **tipo QA sin productos ni variantes activos** y con autorización expresa; idealmente en ambiente aislado. No desactivar maestros comerciales usados por otros equipos.

**Aceptación:** flujo positivo termina `INACTIVO` en un registro permitido; flujo `IN_USE` mantiene `ACTIVO` e informa motivo; no hay dobles POST; estado reproducible tras recarga; permisos probados. No abrir un bypass de guard.

### QA-11 — Conteo de características asociadas en listado (P2)

- **Código:** `ProductTypeListPage.tsx` usa `ProductTypeAttributeCount.tsx`: cuando `caracteristicasAsignadas=null`, aparece **«Consultar cantidad»** y se consulta el esquema para cada fila bajo demanda.
- **Decisión:** extender el **listado paginado** o un endpoint agregado oficial con un **`COUNT`/`GROUP BY` por tipo** en una única consulta acotada; no disparar una consulta de esquema por fila (**N+1**) ni descargar todas las asociaciones en React. Definir con precisión si se cuentan asociaciones activas o todas; **decisión:** mostrar **características actualmente asociadas/activas** y documentar este significado en DTO y UI.
- **Contrato:** reflejar el nuevo campo entero (no null para registros válidos) en OpenAPI y adapters, verificar consultas para diferentes tamaños de página. Mantener compatibilidad con clientes anteriores si el campo nuevo es aditivo.
- **Frontend:** mostrar directamente `2 asociadas`, `1 asociada`, `0 asociadas` en todas las filas; eliminar el botón y estados de carga individuales. El contador se actualiza después de asociar/desasociar.
- **Aceptación:** una página con 20 tipos no emite 20 GET de esquema; resultado coincide con SQL real, no cambia con paginación ni aparece conteo hardcodeado.

### QA-12 — Paginación de tablas (P2)

- **Código:** `src/components/shared/EntityTable.tsx`, `EntityTable.module.css`, tokens Mantine/theme y cualquier paginación fuera del shared.
- **Decisión:** reducir **escala visual** de números/bordes/espaciado en todos los módulos, sin perder foco visible ni dimensión clicable razonable. No introducir un cambio CSS que reduzca controles accesibles por debajo del mínimo de interacción.
- **Aceptación:** capturas responsive en Control de Stock, Catálogo, Taxonomía y Auditoría; paginación no domina la tabla, teclas y controles anterior/siguiente funcionan, lector de pantalla conserva etiquetas.

### X-01 — Mensajes cerrables en todo el frontend (requisito adicional P1)

- **Decisión:** inventariar `Alert`, `Notification`, `FeedbackAlert`, banners, errores persistentes y toasts en módulos afectados. Cada mensaje informativo, exitoso, advertencia o error **que no represente un bloqueo obligatorio permanente** debe ofrecer «×» o «Cerrar» visible/accessible (`aria-label`).
- **Regla de seguridad:** cerrar un aviso **solo oculta el texto**; no elimina la validación, no confirma operaciones, no resetea estados inciertos, no habilita acciones prohibidas, no borra un error de servidor sin recuperación acreditada. Los mensajes críticos ligados a un paso obligatorio deben conservar un resumen del bloqueo si el banner se oculta.
- **Pruebas:** clic/tap/Escape si procede; enfoque y lector de pantalla; al reintentar un error reaparece solo si el fallo persiste; evitar avisos de éxito que queden indefinidamente en pantalla.

---

## 4. Trabajo nuevo — Certificación integral de importación masiva de productos

### IMP-00 — Diagnosticar dos lotes históricos bloqueados (P0 operativo antes de nuevas importaciones con stock)

**Evidencia SQL directa (10/12/2026, solo lectura):**

| Batch ID | Creación UTC | Estado lote | Paso pendiente | Hallazgo |
|---|---|---|---|---|
| `f11aaf4f-2866-4ea8-acf8-e4d1f4b5170c` | 28/11 07:12:48 | `PROCESSING` (1 fila) | INVENTARIO | El comando de inventario tiene entrega marcada publicada; resultado no aparece procesado en Bulk. |
| `5afc2a53-5a18-4b86-b57a-69dacdf14abd` | 28/11 07:18:10 | `PROCESSING` (1 fila) | INVENTARIO | CATALOGO `COMPLETED`; INVENTARIO `PROCESSING`. |

**Correlación más precisa:**

- `bulk.outbox_delivery`: los dos comandos `inventory.bulk.stock.adjust.requested` hacia **`g6.inventory.from.bulk`** aparecen con `published_at` presente y sin error.
- `inventory.inbox`: existen **dos** comandos `inventory.bulk.stock.adjust.requested` con estado `PROCESSED`; los identificadores coinciden con los del outbox de Bulk. Por tanto, **Inventario sí recibió/procesó esos comandos**.
- `inventory.outbox`: existen **dos** eventos `inventory.bulk.stock.adjust.completed`; su `status` general es `PENDING`, pero en `inventory.outbox_delivery` ambos tienen destino **`g6.bulk.from.inventory`**, `sent_at` poblado, `attempts=1` y `last_error=null`. **El campo `status=PENDING` por sí solo NO demuestra que el evento no se enviara**, porque hay recibo de entrega al transporte.
- `bulk.inbox`: **0 registros**; no existe resultado registrado por Bulk para esos lotes. La discontinuidad observada está **después de que Inventario registró/envió el resultado y antes de que Bulk lo persistiera**. No está demostrado si el mensaje llegó a la cola, fue consumido y rechazado, expiró, está en DLQ o falló su correlación/validación.

**Dictamen y decisión:** priorizar **auditoría del camino de retorno Inventory → Azure Service Bus → Bulk**, no repetir el comando de ajuste de stock ni tocar balances. La versión del 28/11 puede no tener la misma configuración que el 10/12; comparar revisiones y tiempos al interpretar el caso.

**Pasos obligatorios (los ejecuta cualquier agente con acceso autorizado; Axel conserva exclusividad del despliegue productivo):**

1. En Azure Service Bus consultar **solo lectura** de la cola `g6.bulk.from.inventory`: mensajes activos, diferidos, DLQ, `DeliveryCount`, TTL, sesiones si aplica, métricas de entrada/salida y último error. Comparar la ventana **28/11 07:12–07:19 UTC**. Si mensajes ya expiraron, registrar la limitación; **no inferir éxito por cola vacía**.
2. Comparar los `messageId`, `correlationId`, `operationId`, `eventName`, `subject`, `contentType` y campos del envelope entre `inventory.outbox`, `inventory.outbox_delivery`, la cola y `CatalogBulkResultConsumer.consumeServiceBusMessage()` / `BulkServiceBusRuntime`.
3. Confirmar `MESSAGING_PROVIDER=AZURE_SERVICE_BUS`, identidad administrada de Bulk, permisos de receiver, configuración de las tres colas de resultados y estado de `BulkServiceBusRuntime.getOperationalState()` en revisión **actual**; inspeccionar logs sanitizados y `AppTraces`, `AppExceptions`, `AppDependencies` (sampling 0.1: ausencia de traza no prueba ausencia de entrega).
4. Verificar errores de validación, `abandonMessage`, `DeliveryCount`, DLQ, routing y deduplicación. Revisar `apps/bulk-svc/src/messaging/catalog-bulk-result-consumer.ts`, `bulk-service-bus.ts`, `bulk-service-bus.runtime.ts`, `bulk-contract-result-dispatcher.ts`; `apps/inventory-svc/src/messaging/service-bus-relay.ts`, `service-bus-deliveries.ts`, consumer/outbox y los contratos AsyncAPI.
5. Identificar **una causa concreta** con correlación. Corregir en código o configuración según corresponda y añadir test integración realista con respuesta de Inventario `completed/rejected` y persistencia de filas/lote.
6. Sobre los **dos lotes de noviembre**, **no** hacer `UPDATE` SQL manual, reiniciar lote, reenviar mensajes ni forzar `COMPLETED`. Diagnosticar la reconciliación histórica y dejar implementados/ensayados en ambiente aislado los controles que evitan doble aplicación; **la ejecución de replays, ajustes SQL o cambios sobre esos dos lotes productivos está excluida de esta autorización**. Si se precisa intervenirlos, entregar una acción puntual para aprobación sin frenar los demás cambios.

**Aceptación IMP-00:** evidencia de que un resultado real de Inventario alcanza y actualiza `bulk.inbox`, `row_domain_steps`, `batch_rows` y `batch_jobs`; respuesta de cadena terminada, sin duplicaciones. Los lotes históricos pueden seguir pendientes si su recuperación no está aprobada, pero deben quedar **diagnosticados y aislados**, sin afectar nuevos lotes.

### IMP-01 — Probar descarga y validación de plantillas CSV/XLSX (P1)

- **Endpoint real:** `GET /api/v1/carga-masiva/productos/plantilla?formato=CSV|XLSX&tipo=vacia|ejemplo` por Gateway con G7.
- **Código:** `apps/bulk-svc/src/bulk-svc.controller.ts`, `apps/bulk-svc/src/domain/bulk-template-v2.ts`; frontend `src/features/bulk/pages/BulkDownloadsPage.tsx` y `src/features/bulk/adapters/httpBulkRepository.ts`.
- **Decisión:** mantener versión interna **2** y 16 encabezados oficiales, sin `(v2)` en el título. La plantilla ejemplo puede contener **UUID ilustrativos**: los testers **deben reemplazarlos** por UUID activos reales. No importar el ejemplo sin editarlo.
- **Pruebas:** descargas vacía/ejemplo en ambos formatos, apertura local, campos/encabezados en orden, CSV UTF-8 y CRLF, XLSX legible; rechazo de columnas extras, formato no admitido, vacío, duplicados, invalidaciones numéricas y fichero excesivo.
- **Aceptación:** plantilla y parser concuerdan sin cambios de contrato; errores claros; archivos malformados no crean lotes comerciales.

### IMP-02 — Probar alta real de productos QA con CSV y XLSX (P0/P1)

**Gate solo para las escrituras productivas de QA:** el desarrollo de IMP-01/02/03/04, fixtures CSV/XLSX y sus E2E aislados **se ejecuta en paralelo con IMP-00**, sin esperas. **Antes de subir archivos válidos a producción** debe demostrarse que el retorno de Inventario funciona en la revisión objetivo, que no existe incidencia activa de mensajería que afecte nuevos lotes y contar con **tester G7 autorizado**. La exportación probada **no certifica** importación.

**Decisiones para los archivos:**

- Usar exactamente **un producto simple QA por archivo**, dos SKUs distintos, por ejemplo `G6-H6-QA-CSV-<ID>` y `G6-H6-QA-XLSX-<ID>`, tras comprobar que no existen. Nombres y descripciones claramente de prueba.
- `operacion=ALTA`, `catalog_version` vacío, `tiene_variantes=false`, precio regular positivo, `stock_inicial=0` inicialmente. Elegir `categoria_id`, `marca_id` y `tipo_producto_id` **activos y compatibles**, con IDs consultados y aprobados. No usar imágenes de terceros ni referencias inexistentes; comprobar si el producto debe quedar en borrador hasta completar preparación.
- **No usar SKU comercial** ni productos de otros equipos. No llamar a altas múltiples masivas para «ver si sale».
- Cada archivo recibe **`X-Correlation-Id` UUID único**; registrar `batch_id`, correlation, usuario QA (sin token), hora UTC, ruta, estado HTTP. En estado incierto NO repetir automáticamente; primero consultar el lote y, si está habilitada, la ruta de conciliación autorizada.
- El controller acepta archivos CSV/XLSX de hasta **10 485 760 bytes**, versión técnica 2, máximo **5 000 filas**. La certificación utiliza **solo 1 fila** por formato.

**Pruebas por archivo:**

1. Descargar plantilla; completar con valores QA que pasen las validaciones locales; revisión de otro integrante antes de subir.
2. Enviar desde el **frontend Vercel real** con identidad G7, observar `202` y `batch_id`.
3. Consultar `GET /api/v1/carga-masiva/productos/importaciones/:batchId` hasta **estado terminal correcto** o un tiempo máximo definido para la prueba (si se agota, no reintentar: preservar evidencia).
4. Comprobar `bulk.batch_jobs`, `batch_rows`, `row_domain_steps`, outbox/inbox, registros de Catalog y Pricing según dominios requeridos; verificar el producto en listado/detalle administrativo y su SKU/importe, **sin activarlo** si sus requisitos no están cumplidos.
5. Si alguna fila falla, descargar `GET /.../importaciones/:batchId/reporte`, registrar `failed_domain/code/detail` y determinar si hay efectos parciales; **no declarar éxito por un `202` solamente**.
6. Comprobar que producto y precio no se duplican al consultar de nuevo; no hacer otro POST para demostrar idempotencia salvo prueba explícitamente autorizada y segura.

**Aceptación:** los dos lotes finalizan sin filas pendientes/ambiguas; productos QA creados una sola vez, precio coherente y trazabilidad durable. Si `PROCESSING` persiste, detener la segunda prueba y abrir incidencia nueva con ID.

### IMP-03 — Probar stock inicial y flujo completo Catalog → Pricing → Inventory (P1 condicionado)

- **Decisión:** preparar los fixtures y tests en paralelo con todas las correcciones, pero **ejecutar la escritura productiva** solo tras certificar IMP-02 e IMP-00. Preparar un **tercer producto QA** con `stock_inicial=1`, ubicación UUID real validada y habilitación explícita del responsable de inventario. El parser exige ubicación válida (`BULK_DEFAULT_LOCATION_ID` o ubicación aprobada); no inventar UUID.
- Verificar una única operación de Inventario y resultado durable `COMPLETED` del dominio; comparar `onHand`, `reserved`, `blocked` antes/después y que no se haya ajustado ningún SKU ajeno.
- **No** repetir, compensar ni «probar» el mismo SKU si el estado queda incierto. Cualquier reversión de datos de QA exige plan y autorización separados.
- **Aceptación:** SKU QA y precio disponibles en sus dominios; inventario registra **exactamente 1 unidad** en ubicación aprobada; lote terminal y sin doble aplicación.

### IMP-04 — Probar errores, seguridad e idempotencia (P1)

- Archivo inválido (UUID maestro inexistente, campos obligatorios vacíos, SKU duplicado, encabezado cambiado, formato/versión incompatible): rechazo claro o fallo por fila, sin modificar productos comerciales ni ejecutar stock.
- Acceso: sin G7 401, sin permiso 403; usuario diferente no puede ver el lote ni bajar su reporte. **No imprimir JWT** en capturas.
- Observabilidad: misma correlación en Gateway/Bulk/Catalog/Pricing/Inventory/Service Bus. Verificar que las filas terminales no se reprocesan.
- Reanudación: rutas `POST /importaciones/:batchId/reanudar` existen, pero pueden estar condicionadas por flags/protocolo de versión. **No activar flags experimentales ni reanudar lotes históricos en producción como parte de QA**.
- Reporte: descarga de resultados fallidos legible y con `code`/`detail` saneados para usuario. Si hay timeout/pérdida de respuesta, correlación antes de cualquier segundo POST.

---

## 5. Implementación transversal: contratos, errores, tests y recursos

### 5.1. Contratos y compatibilidad

- Preferencia **sin cambios de rutas públicas**. Para el conteo en tipo de producto, extender **aditivamente** el DTO paginado aprobado, con docs/OpenAPI y tests de consumidores.
- Para PDF, conservar `POST /api/v1/auditoria-precios/exportaciones`, `GET .../:exportId`, `GET .../:exportId/archivo` y el mismo control G7; el almacenamiento es detalle interno.
- No cambiar APIM/G7, HTTP externo JWT, scopes existentes, mensajería Azure Service Bus ni nombre de colas sin prueba del defecto y aprobación de contrato.
- No exponer secretos Supabase en frontend, archivos `.env`, PR o logs. No reusar directamente `bulk-private` para Auditoría de Precios.
- Conservar garantías de no duplicación, transacción, integridad del inventario, estados de operación y restricciones `IN_USE`. Las reglas no se sacrifican para que un test «pase».

### 5.2. Pruebas automatizadas obligatorias por el conjunto integrado (con tests rápidos por cambio)

- **Frontend**: unit/component de estados y strings, Playwright `api` con credenciales mock válidas en laboratorio y capturas reales a 390 y 1440 px; verificar tema claro/oscuro, accesibilidad y mensaje cerrable.
- **Price Audit**: tests unitarios del adaptador Storage y worker; integración con Postgres + Storage aislado para `202→QUEUED→PROCESSING→COMPLETED→download`; tests de fallo de upload, rollback ambiguo y lectura tras reinicio; tests 503 preadmisión vs timeout real.
- **Taxonomía**: tests `POST` y seguimiento, `CLEAR/IN_USE`, guard comercial y consulta agregada paginada; revisar performance para evitar N+1.
- **Bulk import**: E2E realista con PostgreSQL 17, Storage aislado y Service Bus o simulación fiel **con recibos y resultados completos**; pruebas de eventos Inventory `completed/rejected`, inbox/dedupe y dos formatos; no etiquetar CI local como certificación Azure.
- **CI**: mantener `lint`, `typecheck`, tests unit/E2E, build, validación OpenAPI/AsyncAPI y controles de seguridad de cada repositorio. Adjuntar URLs de runs, SHA de HEAD probado y capturas. **Correr la batería completa cuando Backend+Frontend+Docs estén integrados, y repetirla solo si se corrige un fallo**, no por cada incidencia.

### 5.3. SQL de auditoría — SOLO LECTURA

```sql
-- Resultados exportación Bulk (certificados funcionalmente)
SELECT format, status, COUNT(*) AS total
FROM bulk.export_jobs
GROUP BY format, status;
SELECT role, format, COUNT(*) AS total
FROM bulk.file_manifests
GROUP BY role, format;
SELECT bucket_id, COUNT(*) AS total
FROM storage.objects
WHERE bucket_id IN ('bulk-private', 'price-audit-exports')
GROUP BY bucket_id;

-- Estado de importación Bulk
SELECT batch_id, status, total_rows, completed_rows, failed_rows,
       needs_reconciliation, created_at, updated_at
FROM bulk.batch_jobs
ORDER BY created_at DESC LIMIT 20;

-- Pasos por dominio de los lotes históricos
SELECT j.batch_id, s.domain, s.status, s.error_code, s.updated_at
FROM bulk.batch_jobs j
JOIN bulk.batch_rows r ON r.batch_job_id = j.id
JOIN bulk.row_domain_steps s ON s.batch_row_id = r.id
WHERE j.batch_id IN (
  'f11aaf4f-2866-4ea8-acf8-e4d1f4b5170c',
  '5afc2a53-5a18-4b86-b57a-69dacdf14abd'
);

-- Auditoría de precios: nuevos trabajos tras el fix
SELECT status, formato, COUNT(*) AS total
FROM price_audit.export_jobs
GROUP BY status, formato;

-- Confirmar operación tipo de producto (no forzar su ejecución)
SELECT entity_type, status, COUNT(*) AS total
FROM taxonomy.master_deactivation_operations
GROUP BY entity_type, status;
```

> **Nota:** las consultas reflejan nombres de tablas/columnas observados en la base conectada. Antes de reutilizarlas tras migraciones, confirmar esquema efectivo y que la revisión ACA realmente usa este proyecto Supabase. No ejecutar DDL/DML como sustituto de pruebas de API.

---

## 6. EJECUCIÓN CONTINUA EN LOS MISMOS PR; RELEASE FINAL SOLO POR AXEL

**No se organiza el trabajo en turnos asignados, módulos por autor, olas, subentregas o PR por hallazgo.** Cualquier agente disponible retoma el estado real de los PR, implementa cualquier pendiente y deja el siguiente checkpoint. El backlog es **global e indivisible**; solo las acciones de producción con permiso especial constituyen gates operativos.

### 6.1. Arranque único del trabajo (independiente de quién comience)

1. Leer este documento y recuperar la fotografía real del branch/PR y su `ESTADO DE CONTINUIDAD`. Si todavía no existen los PR integrales, **abrir una única vez** el PR Draft Backend y el PR Draft Frontend; Docs únicamente si el contrato requiere modificación. **No crear PR adicionales por persona.**
2. Marcar todos los requisitos QA, X e IMP en **un solo checklist acumulativo**, con evidencia de código/ruta, no dueños personales. El agente elige el próximo pendiente por riesgo y dependencia, sin reservar QA-06 para Vera ni IMP-00 para Poma ni UI para Axel.
3. Trabajar sobre los **mismos HEAD/ramas**. Si se trabaja en distintos repositorios, coordinar los cambios de contrato sin usar versiones improvisadas; actualizar las referencias cruzadas de PR en cada checkpoint.
4. Corregir **todo lo que sea ejecutable con permisos disponibles**: los defectos de frontend, PDF Storage, idempotencia, retorno de mensajería, agregación de Taxonomía y pruebas. Investigar IMP-00 sin reenviar eventos; diseñar E2E local mientras se corrige la causa real.
5. Hacer commits pequeños y verificables **dentro del PR integral** (permiten revertir un cambio sin partir el release); agregar pruebas por cada solución. No convertir un commit en una solicitud nueva al usuario.
6. Si se agotan tokens o contexto, cumplir **sección 0.1** y entregar `PR + HEAD + checkpoint + siguiente acción concreta`. **El siguiente agente continúa**; no debe empezar otra auditoría completa ni otro PR.

### 6.2. Relevo de agente: procedimiento obligatorio

1. **Antes de tocar código:** `git fetch` y verificar nombre de rama del PR, último HEAD remoto, estado del árbol y CI. No trabajar desde una rama antigua ni declarar éxito sobre un SHA previo.
2. **Leer el diff y los commits recientes** desde el checkpoint anterior, reconocer cambios parcialmente implementados y contratos nuevos. El checkpoint describe el estado, **el repositorio y el diff son la fuente de verdad**.
3. **Continuar cualquiera de los requisitos pendientes**, preferiblemente los P0 y cambios de contrato que desbloquean otros escenarios. Si había una función a medio refactorizar, terminarla o dejar una razón técnica concreta para cambiar de tarea.
4. **Preservar todo el trabajo anterior:** no recrear scaffolding, no duplicar servicios, no revertir silenciosamente; sin `git push --force`. Resolver conflictos mediante commits normales y revisión del alcance agregado.
5. **Actualizar el mismo checkpoint** con nuevos HEAD, commits, pruebas y pendientes. Si queda trabajo sin terminar, indicar la **línea de continuación exacta** (archivo + función + error/test), no «falta implementar el resto».
6. Repetir el relevo tantas veces como sea necesario. **No existe dueño del PR por quién lo inició**; cualquier participante con permisos de rama puede completarlo. Si GitHub restringe la escritura, solicitar acceso a la rama/PR original en lugar de crear otro PR como primera opción.

### 6.3. Integración final de todos los cambios (sin fijar integrador por persona)

1. Unificar todas las correcciones en el **mismo PR Backend** y el **mismo PR Frontend** que vienen evolucionando entre sesiones; PR Docs solo si realmente cambió el contrato. No fusionar a `master` tickets aislados para abrir otro ciclo.
2. Revisar conjuntamente Backend↔Frontend↔Docs, incluidos PDF y Supabase, controles G7, Bulk↔Inventario Service Bus, conteo de Taxonomía, formularios, responsive y mensajes descartables.
3. Revisar que todos los IDs QA-01…12/X-01/IMP estén en el checklist con **código + tests + evidencia** o bloqueados por autorización externa claramente identificada. QA-04 conserva sus pruebas de regresión sin reconfigurar sus claves.
4. Ejecutar **CI integral del HEAD definitivo**: lint, types, unitarias, Postgres 17, E2E de mensajería, Storage aislado, importaciones CSV/XLSX, Auditoría PDF/CSV, frontend realista y pruebas visuales/accesibles. Corregir y repetir lo necesario en **los mismos PR**.
5. Realizar revisión cruzada de código, confirmar contratos compatibles, preparar matriz de SHA/digests y rollback, y pasar PR a **Ready** solo con todos los gates de desarrollo satisfechos. Solicitar una sola autorización consolidada para acciones productivas que aún la requieran (bucket privado, recursos/costos, migraciones, pruebas QA con escrituras).
6. **Cualquier agente** puede preparar el paquete y la matriz de release; **solo Axel ejecuta el deploy productivo**.

### 6.4. Release único coordinado, ejecutado SOLO por Axel

1. Validar autorizaciones, respaldos sanitizados, SHAs, digests, ingress, configuración/secretos, revisiones existentes, plan de reversión compatible y ventana coordinada con G1/G2/G5/G7.
2. Aplicar **solo** recursos, secretos y migraciones expresamente autorizados. Bucket `price-audit-exports` privado, sin Azure Files, sin credenciales Supabase en frontend.
3. Desplegar backend modificado en orden de compatibilidad de contratos y mensajería; no reconstruir ni actualizar servicios no afectados sin motivo acreditado.
4. Publicar **un solo frontend integrado** en Vercel y comprobar alias, Gateway directo, entorno API y SHA real.
5. Ejecutar la campaña final con testers G7: QA-01…QA-12/X-01, regresión de exportación Bulk, PDF/CSV Auditoría, importación CSV/XLSX QA (solo después de gates de seguridad) y, si se autorizó, stock QA. Validar HTTP, PostgreSQL, Storage y correlación con Service Bus; no repetir un POST incierto.
6. Ante fallo, detener escrituras dependientes, evaluar rollback focalizado o corrección en los PR **existentes** con nuevo HEAD/CI. Registrar el fallo y las decisiones; no publicar un resultado parcial como solución completa.
7. Axel entrega un único recibo final con QA/IMP/X, PR/SHAs, revisiones/digests y tráfico, resultados, pendientes explícitos y rollback.

### 6.5. Prohibiciones de fragmentación

- No abrir «PR de Poma», «PR de Vera» o «PR de Axel» ni un PR por QA; **los PR pertenecen al proyecto y al repositorio**.
- No dejar un módulo sin implementar «porque correspondía al otro». **Quien continúa puede corregir cualquier archivo**.
- No repetir diagnósticos anteriores sin evidencia nueva. Un agente que se queda sin tokens transfiere un checkpoint; **no crea otra fase**.
- No publicar PDF Storage sin frontend/TTF/tests, ni contar Taxonomía sin DTO/adapter/contrato, ni declarar IMP completa sin mensajería validada.
- No desplegar una parte y posponer otra por conveniencia; las excepciones por autorización/seguridad se explican de forma precisa.

---

## 7. Criterios de aceptación por prioridad y evidencia exigida

| Gate | Resultado exigido | Evidencia mínima |
|---|---|---|
| **G0 — Seguridad** | Cero secretos públicos, sin cambios no autorizados en G7/APIM, ingress interno y permisos conservados | Diff de PR, configuración sanitizada, auditoría RBAC |
| **G1 — QA-04** | CSV/XLSX exportados | Ya constan trabajos `COMPLETED`, manifiestos, objetos y archivos recibidos; archivar hashes/IDs cuando estén disponibles |
| **G2 — QA-06** | PDF/CSV Auditoría funcionales, durables y descargables; 503 tipado no bloquea indebidamente | `202`, fila, Storage, descarga, reinicio controlado, tests error incierto |
| **G3 — IMP-00** | Retorno Inventory→Bulk entendido y corregido/aislado, sin replays peligrosos | Mensaje/correlación, cola y DLQ, inbox/outbox, código/PR o informe de bloqueo preciso |
| **G4 — IMP-01/02** | Plantillas oficiales y dos altas QA CSV/XLSX completas | IDs, filas terminales, SKUs únicos, precio real, logs/DB, captura UI |
| **G5 — IMP-03** | Stock QA de 1 unidad aplicado exactamente una vez | Ubicación, antes/después, mensajes, lote terminal y aprobación |
| **G6 — QA-01/02/03/05/07/08/09/11/12/X-01** | UX clara, consistente, responsive y accesible | Antes/después, pruebas React/Playwright, tester marca RESUELTO |
| **G7 — QA-10** | Baja permitida funcional e `IN_USE` legitimado, sin afectar catálogos comerciales | 202/operationId/terminal, caso QA, rol correcto y capturas |
| **G8 — Release** | Azure/Vercel ejecutados por Axel, sin regresiones en integración | Matriz SHA/digest/revisiones/URLs/CI/hora UTC y rollback preparado |

**Definición de terminado:** ticket = **integrado junto a todos los demás** en los HEAD definitivos + CI integral PASS + release coordinado aplicado por Axel + smoke real + evidencia del tester + DB/telemetría pertinente + corrección reflejada en la matriz final. Un avance individual no habilita un cierre parcial ni una nueva ronda de trabajo. No marcar completado por PR abierto, compilación o salud de ACA solamente.

### Formato de filas para el **único informe final consolidado** (no informes/entregas por ticket)

```text
ID:
Autor / revisor:
Repo / PR / commit SHA:
Qué defecto se corrigió y en qué archivo/líneas:
Contrato afectado: sí/no; versión:
Pruebas unitarias/E2E: ejecución URL y PASS/FAIL:
Deploy de Axel: fecha UTC, app, revisión previa→nueva, digest, tráfico:
Evidencia UI: captura antes/después:
Evidencia HTTP: método, ruta, status, correlationId (sanitizado):
Evidencia DB/Storage: filas/objeto sin secretos ni PII:
Rollback documentado:
Resultado: RESUELTO / BLOQUEADO / PENDIENTE QA:
```

---

## 8. Reglas de ejecución y decisiones ya tomadas

**Primera regla de método:** TODO se implementa de forma **acumulativa, sin repartir por personas**, en **los mismos PR por repositorio**, mediante tantos relevos de agente como hagan falta; integración y release son **un solo corte final**. La ejecución puede ser secuencial por límites de tokens sin convertirse en entregas incrementales. **Ver secciones 0 y 6: prevalecen ante redacciones anteriores.**

1. **No más trabajo en la exportación Bulk salvo regresión/evidencias**: QA-04 está resuelto; el nuevo riesgo operativo es **importación y retorno Inventory→Bulk**.
2. **Price Audit usará Supabase Storage privado**, no Azure Files; mantener endpoints y autorización. Esta decisión exige cambios de código y despliegue, no solo variables.
3. **No habilitar reenvíos indiscriminados** de importación, ajuste de inventario o PDF de estado incierto; priorizar correlación e idempotencia.
4. **No desactivar un tipo comercial en uso** para demostrar QA-10; validar tanto un caso permitido como un `IN_USE` correctamente rechazado.
5. **No generar N+1** en conteos de Taxonomía; backend agregado y contrato aditivo.
6. **No alterar versiones técnicas** al eliminar «(v2)» de un texto UI.
7. **No eliminar reglas de validación** para arreglar foco/mensajes. Las notificaciones cerrables no deben borrar estados de dominio.
8. **No crear recursos de pago, mutar producción o cambiar infraestructura compartida** fuera del alcance autorizado. Antes de cada escritura real de importación y de la creación del bucket Price Audit se requiere la aprobación operativa correspondiente.
9. **Vera, Poma y Axel pueden implementar, probar, revisar y continuar cualquier PR/módulo sin asignación fija**. **Axel ejecuta exclusivamente todos los despliegues y rollbacks productivos.** Las pruebas finales las hacen testers con cuenta G7 legítima, nunca tokens inventados para producción.
10. **No confundir CI/laboratorio con producción**: el `SHA` de CI, el digest de imagen y el alias Vercel deben corresponder al runtime examinado.

---

## 9. Referencias de código (SHA de auditoría)

- **Backend:** [`12d206c...`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/tree/12d206c432995bbb09f96802847136c5ecfa5bc2)
  - [Bulk controller](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/bulk-svc/src/bulk-svc.controller.ts)
  - [Bulk import service](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/bulk-svc/src/bulk-import.service.ts)
  - [Bulk template v2](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/bulk-svc/src/domain/bulk-template-v2.ts)
  - [Bulk Service Bus runtime](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/bulk-svc/src/messaging/bulk-service-bus.runtime.ts)
  - [Bulk result consumer](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/bulk-svc/src/messaging/catalog-bulk-result-consumer.ts)
  - [Inventory Service Bus relay](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/inventory-svc/src/messaging/service-bus-relay.ts)
  - [Price Audit controller](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/price-audit-svc/src/http/audit.controller.ts)
  - [Price Audit worker](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/price-audit-svc/src/exports/audit-file-worker.ts)
  - [Price Audit repository](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/apps/price-audit-svc/src/persistence/audit.repository.ts)
  - [Contrato exportación interna de G6](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/12d206c432995bbb09f96802847136c5ecfa5bc2/docs/auditoria-funcional/CONTRATO_EXPORTACION_INTERNA_G6.md)
- **Frontend producción auditado:** [`78abae8...`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/tree/78abae8b2b2cfa1e7b4afca638ab66234def97cc)
  - `src/features/catalog/{components,hooks,pages}`
  - `src/features/price-audit/{adapters,hooks,pages}`
  - `src/features/bulk/pages/BulkDownloadsPage.tsx`
  - `src/features/inventory/pages/InventoryDashboardPage.tsx`
  - `src/features/taxonomy/{components,pages,hooks}`
  - `src/components/shared/EntityTable.tsx`
  - `tests/h6-incidencias.spec.ts`

**Última advertencia:** este documento define **una orden integral, transferible entre agentes en los mismos PR, y una única entrega coordinada** basada en la fotografía técnica del 10/12/2026, **no** una autorización universal para mutaciones de producción. La redacción/actualización del Markdown no crea PR, bucket, recurso Azure ni despliegue; se respetan los gates de seguridad y aprobación definidos.
