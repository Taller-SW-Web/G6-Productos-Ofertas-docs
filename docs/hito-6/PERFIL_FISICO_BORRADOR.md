# Corrección adicional P0-04 — Perfil físico administrativo en BORRADOR

Fecha: 12/12/2026 (America/Lima). Continuación de [reactivación comercial](CORRECCION_REACTIVACION_COMERCIAL.md), en las mismas ramas y [Backend #371](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/371) / [Docs #177](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/pull/177), confirmados OPEN y Draft antes de editar. Sin ramas ni PR nuevos. Backend probado: `e94529ad01f6d938999174968c9860d27fed54fd`. El commit previo `74c0990960d4f3b1616bd2fcbcdd8f7ca85eb24e` y sus pruebas se conservan.

## Causa y evidencia

**P0-04A y P0-04B confirmados.** La consulta administrativa `adminVariantsSnapshot()` y el helper de mutaciones `physical()` descartaban perfiles completos únicamente por el estado BORRADOR. Por eso alta, detalle, listado, edición y recarga devolvían `physical_profile:null` aunque las cuatro medidas ya estuvieran persistidas. El helper también ocultaba el perfil del producto simple en la respuesta de creación; su detalle administrativo ya mostraba las medidas correctamente.

**Persistencia inicial: correcta en la reproducción local.** Antes de tocar producción se creó un fixture descartable con las dos tallas: M 0.185 kg, 32×23×3 cm; L 0.200 kg, 34×25×3 cm. Un SELECT real que une `sku_physical_profiles` con `sku_identity` comprobó los cuatro números inmediatamente después del POST inicial; las respuestas HTTP de alta, detalle y lista fallaron después porque el perfil era null. No se basa la conclusión en fechas: `replaceProfile()` elimina/reinserta al editar y la escritura inicial sí conserva los números. No se identificó otro defecto de escritura.

**Supabase productivo: evidencia aportada por el usuario, no revalidada por esta sesión.** Producto Arsenal `f46d5c3f-1ac5-4898-b411-4e807fb73081`, variantes `0a045efb-ad5c-4847-bc9e-2196289d8bca` y `59eb610e-793b-4d2b-96ba-f87eeaff5867`, con medidas según la tabla anterior. El usuario reporta perfiles vinculados, imágenes ASOCIADA e Inventory COMPLETED. No se consultaron, editaron ni activaron esas filas durante esta corrección. El fixture local usa identidades nuevas y ninguna condición específica para esos SKU o IDs.

**P0-04C: mapper y validación correctos.** Se auditaron `httpCatalogMapper.ts`, `httpCatalogRepository.ts`, `useVariantForm.ts`, `catalogPresentation.ts`, `VariantPreparationPage.tsx`, `VariantActivationDialog.tsx` y `VariantReactivationDialog.tsx`. El mapper convierte `pesoKg`/`dimensionesCm` a los cuatro campos de presentación; el formulario los conserva; preparación y modales exigen valores positivos completos. Al corregir el HTTP, Chromium real reconoce las dos tallas sin cambiar Frontend ni su validación.

## Cambio mínimo y contrato preservado

[OpenAPI](../../contratos/http/openapi.yaml), schema `DatosFisicosSku`, ya admite `estado: BORRADOR`; `Variante.physical_profile` y `ProductoResumen.perfil_fisico` ya lo referencian. No se requiere nueva representación, DTO, ruta ni actualización contractual.

- `catalog-aggregate.ts`, líneas 34 y 44: devolver perfiles completos persistidos también en borrador; conservar explícitamente su estado BORRADOR. Aplica a respuestas de alta/edición de variante y producto simple. Sin perfil o con alguna medida incompleta/no positiva sigue devolviendo null.
- `catalog-query.repository.ts`, líneas 789 y 793: el materializador administrativo conserva perfiles completos y etiqueta BORRADOR fielmente; no transforma un borrador en ACTIVO o INACTIVO. Listado y detalle administrativos comparten este materializador.
- `catalog-query.repository.spec.ts`, línea 294: extender la regresión de hidratación existente a BORRADOR e INACTIVA conservando el número fijo de SELECT y los casos de 0/1/24/100/200 variantes activas.
- `test/postgres.persistence.e2e-spec.ts`, línea 7758: caso integrado FIS-01..16 con SQL real, HTTP real Gateway/Catalog, validaciones negativas, dos tallas, padre, ciclo de reactivación y producto simple.
- `test/support/fis-frontend-browser.mjs`, línea 1: comprobación opt-in de Frontend sin modificar, mediante Vite/Chromium a 1440 px contra la API local descartable. Verifica recarga, preparación y modal de ambas tallas. El runner exige origen HTTP loopback y se invoca con `CATALOG_REAL_FRONTEND_ROOT`; sin esa variable FIS-16 no se ejecuta y no debe inferirse de CI ordinaria.

Las rutas anteriores son relativas a `apps/catalog-svc/` de [Backend al SHA probado](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/tree/e94529ad01f6d938999174968c9860d27fed54fd/apps/catalog-svc); los dos archivos de producción están en `src/`.

**Criterios administrativos:** un perfil completo guardado debe leerse con sus cuatro medidas reales en BORRADOR; alta, edición y lecturas deben concordar; persistir medidas no activa la variante ni el padre. Un perfil incompleto sigue incompleto y no satisface activación. Se mantienen todas las validaciones, imágenes gestionadas, preparaciones y reglas comerciales.

La consulta comercial sigue filtrando padre ACTIVO/hijo ACTIVA. El test comprueba 404 para el padre BORRADOR desde Marketplace. El método `physicalData()` y el endpoint físico de Despacho no se modifican; el contrato físico ya contempla borradores y no es una prueba de elegibilidad comercial. No se tocan Pricing, Inventory, Combos, Promotions, stock, precios, autenticación, Azure, APIM ni mensajería por P0-04.

## Resultados FIS-01 a FIS-16

Todos los PASS son de fixtures descartables locales. Catalog, Gateway y PostgreSQL son reales; G7/JWKS, Taxonomy y resultados de preparación son pares explícitos de prueba, sin atribuir autenticación ni despliegue productivo.

| ID | Resultado | Evidencia |
|---|---|---|
| FIS-01 | PASS | POST de M y L persiste desde el alta los cuatro números; SELECT por identidad y respuesta BORRADOR coinciden. |
| FIS-02 | PASS | GET administrativo de cada variante devuelve peso y dimensiones reales con estado BORRADOR. |
| FIS-03 | PASS | Listado filtrado BORRADOR conserva los perfiles de ambas tallas. |
| FIS-04 | PASS | PATCH M a 0.190 kg y 33×24×4 devuelve el perfil actualizado. |
| FIS-05 | PASS | Nuevo GET y recarga real de Chromium conservan las medidas. |
| FIS-06 | PASS | Variante sin perfil permanece BORRADOR; activar responde 422 aun con Inventory completado e imagen gestionada. |
| FIS-07 | PASS | Variante solo con peso conserva perfil incompleto; activar responde 422, sin autocompletar dimensiones. |
| FIS-08 | PASS | Cero y -1 en cada uno de peso/largo/ancho/alto mantienen 422 PERFIL_FISICO_INVALIDO. |
| FIS-09 | PASS | Ambas variantes con perfil completo, imagen verificada e Inventory COMPLETED pasan a ACTIVA por HTTP. |
| FIS-10 | PASS | Tallas M/L conservan sus propios perfiles; editar M no altera L. |
| FIS-11 | PASS | El padre pasa a ACTIVO después de sus dos variantes. |
| FIS-12 | PASS | Desactivar ambas variantes inactiva padre; reactivar hijos y luego padre conserva las cuatro medidas. Regresión anterior de eventos también PASS. |
| FIS-13 | PASS | Consulta Marketplace de padre BORRADOR responde 404; los filtros comerciales no cambian. |
| FIS-14 | PASS | Consulta física HTTP con identidad de prueba de Despacho devuelve ambos SKU ACTIVO con el formato y medidas existentes. |
| FIS-15 | PASS | Simple con perfil completo devuelve BORRADOR con medidas y se activa correctamente después de preparación. |
| FIS-16 | PASS | Chromium 1440×1000 usa el Frontend real sin cambios; recarga ambos detalles, abre los modales con Medidas: Completo y verifica preparación completa. |

Salida observada del navegador: `FIS-16 PASS: Chromium 1440px, recarga, mapper, preparación y modal completos para M/L; Frontend sin cambios.` El paso de activación efectiva posterior se comprueba vía HTTP real; no se afirma haber pulsado el botón de confirmación de activación en Chromium.

## Ejecución y regresión

Desde Backend, con `CATALOG_POSTGRES_ONLY=1` y OpenSSL en PATH:

- `CATALOG_REAL_FRONTEND_ROOT=<Frontend h6-final> npm run test:e2e -- apps/catalog-svc/test/postgres.persistence.e2e-spec.ts -t 'FIS-01..16'`: **PASS**, caso integral con navegador habilitado; 108 casos no seleccionados.
- Ocho suites focalizadas de `catalog-query.repository`, `catalog-mutation.service`, `catalog-mutation.input`, `catalog-messages`, `catalog-service-bus`, Inventory `messaging/service-bus`, `combos-svc.service` y Promotions `commercial-http`: **217 PASS** en la ejecución final de las ocho suites; la suite `catalog-query.repository.spec.ts` incluye **43 PASS**, con BORRADOR/INACTIVA.
- Regresión Catalog: selección `REACT-09|serializes last-variant|creates simple and variant products|persists product and sellable|keeps a partial simple|ignores unprepared|OPEN-09: reads|HTTP-50: Catalog operations|OPEN-09-PROVIDER`: **9 PASS**; la hidratación administrativa adicional `reads contractual preparation` pasó en su ejecución focalizada. Los perfiles incompletos de esa prueba conservan null; no se eliminó su cobertura.
- `node tests/h5/run-catalog-bulk-inventory-postgres.mjs ../G6-Productos-Ofertas-docs-h6-final`: **4 PASS**, incluido retorno de disponibilidad comercial mediante Outbox/Inventory y preservación del ciclo simple/variantes.
- Con `INVENTORY_REAL_INTEGRATION=1 INVENTORY_POSTGRES_ONLY=1 G6_DOCS_ROOT=<Docs>`, `npm test -- apps/inventory-svc/test/inventory.real.integration.spec.ts -t 'REACT reproduce|evento Catalog tipado'`: **2 PASS**, conservando saldo, stock_version, reservas y Kardex ante duplicados/desorden.
- `npm run build:catalog-svc`, `npm run typecheck`, `npm run lint`, Prettier de los cinco archivos del incremento, `git diff --check`: **PASS**.
- Frontend: `npm ci --ignore-scripts --no-audit --no-fund` para ejecutar el navegador, sin diff de dependencias/lockfile. Host Node 24.16.0 emitió advertencia frente al engine Node 22 del Frontend; no se modificó esa restricción. La prueba de Chromium pasó con ese entorno. CI usa su runtime versionado.

## Contratos, CI y criterio de merge

OpenAPI permanece idéntico al master original, blob `7689d5488d09d25a53e4c0bd46822966b4c426d2`. No se cambia AsyncAPI por P0-04: solo conserva la adición interna del trabajo anterior. El endpoint y método físico de Despacho permanecen intactos. No se necesita migración de datos por P0-04.

Se solicitó explícitamente CI completa conservando Draft: [ejecución Backend 48952376148](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/actions/runs/48952376148), `gh workflow run ci.yml --ref trabajo/castilla/corregir-reactivacion-comercial -f mode=ci`, al SHA indicado. Los resultados definitivos se registran en la descripción del PR y sus checks, distinguiendo esta ejecución de los checks diferidos del evento Draft. No se cambia a Ready, no se hace merge ni despliegue.

**Veredicto de merge al publicar: NO APTO hasta completar CI obligatoria y revisión independiente de los PR.** La corrección P0-04 está probada localmente, incluido Frontend real. Esto no cambia el veredicto NO APTO de demo integrada del informe anterior: siguen sin certificar Azure/Service Bus productivo, G7 real y checkout externo.

Riesgos residuales: perfil ausente/incompleto sigue requiriendo corrección real de datos; disponibilidad de imagen/preparación continúa siendo obligatoria; aún no hay verificación posterior al despliegue del Arsenal original. Después de un despliegue autorizado de Catalog, las filas completas ya existentes deben recuperarse al recargar, sin recrearlas ni reintroducir medidas. El rollback específico de P0-04 es revertir su commit y recuperar la imagen anterior de Catalog; eso volvería a ocultar perfiles BORRADOR pero no modifica sus datos. La reversión de la corrección de mensajería previa conserva el procedimiento coordinado ya documentado.
