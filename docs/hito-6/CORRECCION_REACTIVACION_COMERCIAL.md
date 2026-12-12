# Corrección H6 de activación y reactivación comercial

Fecha: 12/12/2026, America/Lima. **Estado: PARTIAL. Veredicto: NO APTO para certificar la demo integrada.**

## Control de cambios

Tarea recibida del usuario, SIN ISSUE específico. Alcance `IMPLEMENTAR_AHORA` interno; certificación Azure/G1/G2/G4/G5/G7 `BLOQUEADO_ESPECÍFICO` por falta de entorno autenticado verificable. Sin merge, despliegue, migraciones remotas, compras ni cambios al SKU productivo Adidas.

- Backend base master: `026a91c27b48f6445fa132010325c5a5c67deaed`.
- Backend corregido: `74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e`; rama `trabajo/castilla/corregir-reactivacion-comercial`; [PR Draft #371](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/371).
- Docs base master: `2ad479811153c3faf95ab449a3f8ceb04b263ea8`; rama `trabajo/castilla/documentar-reactivacion-comercial`. El SHA de entrega y enlace de PR son los del encabezado de su PR, sin autorreferencia circular en este archivo.
- Frontend auditado: `d14268f74c15e24fd34cb2852542da7bb7bde813`, limpio, sin cambios ni PR.
- Se consultaron AGENTS de los tres repositorios y PR abiertos. No se identificó un PR abierto que corrija este mismo ciclo. Las ramas parten de master actualizado y se preservaron las ramas previas.

## Causas confirmadas y hallazgos descartados

**P0-01, rechazo confirmado; debilitamiento descartado.** `state()` llama a `validate()` sin excepción histórica al reactivar. Una URL sin fila gestionada puede producir `422 DATOS_INCOMPLETOS`. La [ADR de imágenes](../../arquitectura/decisiones/ADR-H6-IMAGENES-CATALOGO-STORAGE.md), decisión 3, exige evidencia `ASOCIADA` y disponibilidad física antes de activar/reactivar. Conservar legibilidad histórica no acredita publicación. Se conserva la política; no se añaden excepciones basadas solo en `INACTIVO`, versiones o publicación del padre, que no prueban qué imagen fue aceptada. Prueba nueva con simple y padre/variante: rechazo histórico, subida oficial, asociación, reactivación y rechazo tras eliminar el archivo gestionado. Storage real local, no Supabase remoto.

**P0-02, confirmado.** Catalog publica bajas de producto/SKU; no había recuperación equivalente. Inventory persiste `sku_lifecycle.active=false`, utilizado tanto por disponibilidad como por admisión comercial existente. Con stock positivo puede retornar `INDETERMINADO`. No hay reconciliador Inventory→Catalog reutilizable para esta proyección. El handler está condicionado por `INVENTORY_CATALOG_SKU_DEACTIVATION_ENABLED` (default deshabilitado en código; esto NO demuestra el valor Azure).

Se añade un único mensaje interno propuesto `catalog.sku.commercial-state.changed`, no dos reactivaciones redundantes. Lleva `product_id`, `sku`, `product_version`, `active`, `changed_at`. Se emite tras transiciones efectivas bajo bloqueo del padre, para todos los SKU hijos o el simple; el padre incrementa su versión también al cambiar un hijo. La versión de variante nunca se compara con la del padre. `active` representa padre ACTIVO y, si corresponde, hijo ACTIVA. Se conservan eventos previos y el runtime RabbitMQ H4; el nuevo emisor opera solo con el proveedor H5.

Inventory añade `product_version` nullable, sin modificar `sku_version` legado. Un snapshot se ordena únicamente contra su reloj de padre. Una baja legada posterior al primer snapshot queda procesada sin sobrescribirlo, pues su versión no pertenece al mismo reloj. Antes del primer snapshot se mantiene el comportamiento legado. Mensajes con identidad reutilizada y distinto contenido o misma versión con estado/timestamp contradictorio son inválidos. Inbox, lock `sku-active`, estado y marca procesada comparten transacción. Errores SQL conservan redelivery/reintentos existentes.

**Entrega durable.** Se utiliza `g6.inventory.from.catalog`, sin cola nueva. El evento y su entrega se insertan en la transacción de mutación, respetando `catalog.messaging_provider` y `catalog.messaging_destinations`. Las migraciones históricas quedan intactas. El relay existente conserva MessageId y confirma después de publicar; el consumidor conserva Inbox/settlement. El estado final consultado por Inventory se aplicó efectivamente en PostgreSQL, no se dedujo del HTTP 200 de Catalog.

**P0-03, Combos confirmado y Promotions descartado como bloqueo comercial de este ciclo.** Combos evaluaba la proyección `catalog_deactivated=true` sin volver a Catalog. Ahora, cuando está autorizada la integración ya existente (`COMBOS_CATALOG_URL`, `COMBOS_CATALOG_CONTEXT_AUTHORIZED=true`), reutiliza el cliente de contexto por SKU y consulta su estado efectivo. No borra ni reescribe la proyección histórica: la lectura autoritativa prevalece sobre ella; errores técnicos resultan `INDETERMINADO`. Sin configuración autorizada conserva el modo previo de proyecciones, que NO certifica recuperación. Un combo administrativamente INACTIVO sigue INELEGIBLE. Su disponibilidad conjunta ya devuelve `NO_VERIFICABLE` por falta de fuente ejecutable de cumplimiento simultáneo; no se amplía ese alcance ni se declara comprable por esta corrección.

En Promotions la proyección de baja puede seguir históricamente en falso, pero no es la fuente del recorrido comercial actual: `HttpCommercialContext` consulta Catalog bajo demanda. No se encontró uso comercial de `PromotionsRepositories.catalog()`; no se añade evento/consumidor redundante ni se activa ninguna campaña/cupón. Prueba de dos consultas HTTP consecutivas demuestra recuperación tras desaparecer la inelegibilidad del proveedor. Es evidencia del consumidor con proveedor sintético, no integración productiva.

## Archivos y líneas de Backend

Líneas iniciales de cada bloque del diff al SHA indicado. Cada cambio de producción sirve al snapshot/consumo/versionado o a la lectura autoritativa de Combos; los demás son regresiones focalizadas.

| Archivo | Líneas del diff |
|---|---|
| [apps/catalog-svc/src/catalog-messages.spec.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/catalog-svc/src/catalog-messages.spec.ts#L14) | 14 |
| [apps/catalog-svc/src/catalog-messages.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/catalog-svc/src/catalog-messages.ts#L56) | 56, 98, 284 |
| [apps/catalog-svc/src/catalog-mutation.service.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/catalog-svc/src/catalog-mutation.service.ts#L1) | 1, 10, 249, 1251 |
| [apps/catalog-svc/src/catalog-service-bus.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/catalog-svc/src/catalog-service-bus.ts#L20) | 20 |
| [apps/catalog-svc/test/postgres.persistence.e2e-spec.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/catalog-svc/test/postgres.persistence.e2e-spec.ts#L7758) | 7758 |
| [apps/combos-svc/src/combos-svc.service.spec.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/combos-svc/src/combos-svc.service.spec.ts#L142) | 142 |
| [apps/combos-svc/src/combos-svc.service.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/combos-svc/src/combos-svc.service.ts#L731) | 731, 742 |
| [apps/inventory-svc/migrations/20261212_0002_commercial_state_version.sql](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/inventory-svc/migrations/20261212_0002_commercial_state_version.sql#L1) | 1 |
| [apps/inventory-svc/src/drizzle/schema.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/inventory-svc/src/drizzle/schema.ts#L590) | 590 |
| [apps/inventory-svc/src/inbox/inventory-command.service.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/inventory-svc/src/inbox/inventory-command.service.ts#L22) | 22, 78, 420, 431, 438, 446, 458, 470, 488, 492, 502, 508, 519, 525, 547 |
| [apps/inventory-svc/src/messaging/service-bus-consumer.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/inventory-svc/src/messaging/service-bus-consumer.ts#L50) | 50 |
| [apps/inventory-svc/src/messaging/service-bus.spec.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/inventory-svc/src/messaging/service-bus.spec.ts#L487) | 487 |
| [apps/inventory-svc/test/inventory.real.integration.spec.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/inventory-svc/test/inventory.real.integration.spec.ts#L444) | 444, 2230 |
| [apps/promotions-svc/src/infrastructure/http/commercial-http.spec.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/apps/promotions-svc/src/infrastructure/http/commercial-http.spec.ts#L591) | 591 |
| [tests/h5/catalog-bulk-inventory.postgres.e2e-spec.ts](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e/tests/h5/catalog-bulk-inventory.postgres.e2e-spec.ts#L1) | 1, 88, 452 |

Docs modifica únicamente este informe y `contratos/eventos/asyncapi.yaml` (canal Inventory, operaciones de envío/recepción, schema y mensaje nuevo). El incremento figura `PROPOSED_G6_H6`; no se atribuye aprobación definitiva a la nueva adición.

## Pruebas ejecutadas

Todos los PostgreSQL fueron contenedores descartables en loopback. No se consultó ni modificó Supabase productivo. Taxonomy/G7/Pricing que se simulan en arneses están identificados explícitamente; los servicios Catalog/Inventory y sus persistencias son código productivo.

| ID | Estado | Evidencia y límite |
|---|---|---|
| REACT-01 | PASS local | Alta BORRADOR, preparación y activación en persistencia Catalog y recorrido conjunto. |
| REACT-02 | PASS local | Stock 20; desactivar/reactivar recupera DISPONIBLE y conserva todas las columnas del saldo. |
| REACT-03 | PASS local | Stock 0; reactivación admitida y estado AGOTADO, sin exigir stock positivo. |
| REACT-04 | PASS local | Dos variantes: una baja deja la otra habilitada en Inventory. |
| REACT-05 | PASS local | Última variante activa desactiva al padre, probado SQL. |
| REACT-06 | PASS local | Reactivar hijo con padre inactivo mantiene ambos SKU efectivos inactivos en Inventory. |
| REACT-07 | PASS local | Reactivar padre recupera solo el hijo ACTIVA. |
| REACT-08 | PASS local | Baja/alta directa del padre conserva filas y estados propios de variantes. |
| REACT-09 | PASS local | Política oficial: histórico rechazado, subida gestionada y asociación recuperan simple y padre/variante; archivo ausente vuelve a rechazarse. |
| REACT-10 | PASS focal | Activación nueva con URL no gestionada rechazada; seguridad de imágenes existente conservada. |
| REACT-11 | PASS local | Mismo message_id se procesa una vez; la segunda entrega devuelve duplicate=true. |
| REACT-12 | PASS local | Baja legada versión 900 y snapshot padre 4 no se comparan; bajas legadas posteriores y snapshot antiguo 3 no revierten el activo. |
| REACT-13 | PASS local | Disponibilidad real Inventory para MARKETPLACE y RETAIL después de reactivar, con saldo 20 y 0. Clientes G1/G4 reales NO EJECUTADOS. |
| REACT-14 | NO EJECUTADO integral | Perfil físico persistido en tres estados y HTTP firmado PASS; conservación de precio real y lectura G2 desplegada no verificadas. Pricing no se modificó. |
| REACT-15 | PASS focal | Combos con proyección inactiva consulta Catalog HTTP; INACTIVO administrativo se conserva. Promotions reconsulta estado. Runtime multiservicio desplegado NO EJECUTADO. |
| REACT-16 | PASS | OpenAPI idéntico byte a byte respecto a master; no se alteran endpoints, DTO, scopes ni Gateway/APIM. |

### Comandos y resultados

Ejecutados desde Backend:

- `npm ci --ignore-scripts --no-audit --no-fund`: PASS; lockfile sin cambios.
- `npm test -- apps/catalog-svc/src/catalog-mutation.service.spec.ts apps/catalog-svc/src/catalog-messages.spec.ts apps/catalog-svc/src/catalog-service-bus.spec.ts apps/inventory-svc/src/messaging/service-bus.spec.ts apps/combos-svc/src/combos-svc.service.spec.ts apps/promotions-svc/src/infrastructure/http/commercial-http.spec.ts`: **146 PASS**; después se añadió la validación contractual nueva y se ejecutó de nuevo `npm test -- apps/catalog-svc/src/catalog-messages.spec.ts`: **38 PASS**. Total de casos focales distintos: 147.
- `INVENTORY_REAL_INTEGRATION=1 INVENTORY_POSTGRES_ONLY=1 G6_DOCS_ROOT=<Docs local> npm test -- apps/inventory-svc/test/inventory.real.integration.spec.ts -t 'REACT reproduce|evento Catalog tipado'`: **2 PASS**, 67 no seleccionados.
- `node tests/h5/run-catalog-bulk-inventory-postgres.mjs ../G6-Productos-Ofertas-docs-h6-final`: **4 PASS**, incluye el caso nuevo Catalog→Outbox→Inventory; transporte local explícito, Pricing fixture.
- Con `CATALOG_POSTGRES_ONLY=1` y OpenSSL en PATH, `npm run test:e2e -- apps/catalog-svc/test/postgres.persistence.e2e-spec.ts -t 'REACT-09|serializes last-variant|creates simple and variant products|persists product and sellable|keeps a partial simple|ignores unprepared|OPEN-09: reads'`: **7 PASS**, 101 no seleccionados.
- Mismo entorno, `npm run test:e2e -- apps/catalog-svc/test/postgres.persistence.e2e-spec.ts -t 'HTTP-50: Catalog operations|OPEN-09-PROVIDER'`: **2 PASS**, 106 no seleccionados. Gateway/Catalog HTTP real, JWT criptográfico de prueba; no G7 productivo.
- `npm run build:catalog-svc`, `npm run build:inventory-svc`, `npm run build:combos-svc`, `npm run typecheck`, `npm run lint`, `git diff --check`: **PASS**.
- Docs: parseo PyYAML y resolución de **232 referencias internas** AsyncAPI: PASS; `git diff --check`: PASS.

Reproducción previa al cambio productivo: el caso nuevo Inventory dejó el SKU en `active=false` tras la baja y falló con `INVALID_MESSAGE` al intentar recuperar por un snapshot no soportado. Se confirmó además por inspección la ausencia de emisor de reactivación. Los fallos intermedios de preparación de arneses/selección fueron corregidos: OpenSSL fuera de PATH inicialmente omitió Catalog; posteriormente los casos se ejecutaron realmente. Las selecciones omitidas no se cuentan como aprobadas. No se ejecutó suite local integral ni se certifica CI integral; el PR sigue Draft y algunos checks pesados quedan diferidos según AGENTS. Los checks automáticos que sí corren se consultan por separado en GitHub.

### Conservación y recuperación comprobadas

- Snapshot SQL de todas las columnas de `stock_balance` antes/después: igualdad, incluidos físico/reservado/bloqueado/disponible, `stock_version` y timestamps.
- Inventory aislado: se creó una reserva real antes de los eventos; igualdad de filas de reservas y Kardex después. No se cambian motores de reserva, consumo o cálculo de stock.
- Disponibilidad pasa de `INDETERMINADO` a `DISPONIBLE` o `AGOTADO` según saldo; no se altera dicho saldo para reactivar.
- Identidad de producto/variante se conserva durante la recuperación de imágenes; los SKU se preservan en las filas SQL de saldo y lifecycle. Los estados individuales de hijos se comparan completos antes/después de reactivar al padre.
- Se comprueba entrega confirmada del evento nuevo sin pendientes y preparación terminal conservada (dos checks de simple, sin reinicialización). Sin prueba de precio real: no afirmar conservación operativa de un precio productivo solo por no haber cambiado Pricing.

## Configuración Azure y fronteras pendientes

**Flag efectivo Azure Chile Central: NO VERIFICADO.** No hay Azure CLI en PATH, paquete Azure CLI Python ni contexto Azure autenticado disponible en esta sesión. No se imprimieron secretos ni se modificaron recursos. La configuración versionada y los snapshots históricos no se usan para inferir el flag desplegado.

Responsables y condiciones de desbloqueo:

- Operación Azure G6 (Axel): consultar revisión/imagen/flag y destinos efectivos de Inventory/Catalog y autorización HTTP de Combos; probar Service Bus, Inbox, Outbox, DLQ y reintentos con fixtures descartables. Registrar SHA/digest y revisar que todos los productores activos soporten el nuevo snapshot.
- G7: entorno/identidades/grants válidos para la prueba integrada. Los JWT de los tests no acreditan esos grants.
- G1/G4/G5/G2: ejecutar sus clientes reales sobre fixtures preparados, checkout cantidad 1 y perfil físico/precio, sin compras/reservas productivas ni cambios al Adidas original.
- Revisión interna G6: aceptar incremento AsyncAPI y migración antes de habilitar productor; PR permanece Draft, no aprobado ni fusionado.

## Recuperación oficial de imágenes históricas

1. Con gestor autenticado, abrir la edición del producto/variante inactivo. Conservar sus IDs/SKU y preparaciones completadas.
2. Subir el archivo local autorizado mediante `POST /api/v1/productos/imagenes`, multipart `archivo` (JPEG/PNG/WebP válido, máximo 5 MiB). No pedir al servidor descargar la URL externa.
3. Asociar el `imageId` devuelto con el PATCH ya publicado: `imagenes: [{imageId, principal:true}]` en producto; `imageId` en variante. Respetar versión del producto cuando el contrato la requiera. Para padre con variantes, corregir también cada hijo activo cuya imagen no esté gestionada.
4. Reactivar variante si procede; luego reactivar padre mediante las rutas existentes. Ninguna reactivación sustituye a la otra. Un gestor mantiene inactivos los hijos que no deban comercializarse.
5. Verificar Storage/metadata, preparación, evento comercial, entrega confirmada, Inbox y disponibilidad por canal. Un 200 aislado no certifica recuperación.

La prueba `REACT-09` ejecuta el servicio real de subida, validación binaria, Storage local y asociaciones SQL. La subida multipart HTTP específica y Supabase Storage remoto no se ejecutaron en esta corrección; no se presentan como comprobados.

## Contratos, integración y rollback

OpenAPI sin cambios (diff contra master vacío). SHA-256 del archivo local: `C0AEFA2BA9C75D9CED9725300B26D511AC56248CB666311023306C1C4CB610E5`. Blob Git idéntico antes/después: `7689d5488d09d25a53e4c0bd46822966b4c426d2`. El hash depende de los saltos de línea del checkout; la igualdad Git de blob es la comparación contractual autoritativa. AsyncAPI añade solo el snapshot interno propuesto; conserva mensajes previos y no crea canal ni cola nuevos.

Orden recomendado, sujeto a revisión y autorización de despliegue:

1. Revisar/integrar Docs; integrar Backend después, sin confundir merge con despliegue.
2. Aplicar **solo con autorización** la migración aditiva `20261212_0002_commercial_state_version.sql` en Inventory. No modifica saldo ni precios; no se ejecuta en bootstrap.
3. Desplegar Inventory consumidor y verificar schema/flag; después Catalog productor con entrega Inventory habilitada. Actualizar todas sus revisiones productoras antes de habilitar mutaciones en el corte. El consumidor nuevo requiere la columna incluso al procesar bajas legadas.
4. Desplegar Combos y comprobar su configuración HTTP autorizada. No se necesita desplegar Pricing, Gateway o Frontend para este diff.
5. Probar con fixtures descartables el recorrido integrado, desorden, reintentos y conservación. No emitir snapshots sintéticos de producción ni hacer backfill automático. Un SKU histórico ya inconsistente necesita una transición real controlada/autorizada o una reconciliación operativa revisada; el POST idempotente sobre un ACTIVO no emite evento nuevo.

Rollback coordinado: detener admisión de cambios de estado durante el corte autorizado, registrar/drenar entregas y restaurar las imágenes compatibles de Catalog, Inventory y Combos al SHA base. Conservar columna nullable, Inbox/Outbox y evidencia; no borrar ni editar stock. **No volver solo Catalog a productor legado mientras Inventory nuevo ya tiene snapshots:** sus bajas legadas se descartan después del primer snapshot. Los mensajes nuevos pendientes tampoco deben entregarse ciegamente a un consumidor antiguo que no los reconoce; drenar o mantenerlos para recuperación revisada. No basta un downgrade individual para certificar rollback.

Riesgos residuales: entrega eventual (no exactly-once), disponibilidad de HTTP Catalog para Combos, autorización/configuración efectiva no verificada, consistencia de revisiones durante el corte, incremento AsyncAPI pendiente de revisión, imágenes históricas requieren operación del gestor y ausencia de certificación de precio/checkout real.

**Veredicto final: NO APTO para la demo integrada hasta completar las verificaciones runtime y externas indicadas. Corrección interna local: PASS; entrega global: PARTIAL. Cambios fuera del alcance: ninguno.**

## Corrección adicional P0-04

Se conserva íntegra la evidencia anterior. La continuación sobre los mismos PR y las pruebas FIS-01 a FIS-16 se documentan en [Perfil físico administrativo en BORRADOR](PERFIL_FISICO_BORRADOR.md).
