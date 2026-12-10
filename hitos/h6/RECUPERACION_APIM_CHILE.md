# Recuperación comercial de APIM Chile

**Verificación de infraestructura iniciada el 8 de diciembre de 2026, hora de Lima.** La instancia Developer de una unidad está aprovisionada en Chile Central. La revisión 2 sirve las 154 operaciones comerciales bajo <code>/api/v1</code> desde el 10 de diciembre de 2026 a las 11:45 PET.

| Control | Evidencia |
| --- | --- |
| Instancia | Azure informó <code>Succeeded</code>, VNet externa e identidad <code>SystemAssigned</code>. El DNS del hostname original resuelve a la IP pública asignada al APIM. |
| Conectividad APIM | El endpoint HTTPS agotó el tiempo de conexión. La lectura ARM de loggers devolvió <code>ManagementApiRequestFailed</code> hacia el endpoint de administración en el puerto <code>3443</code>. Resource Health informó <code>Unavailable</code> debido a una actualización de la plataforma. Azure registró el comienzo del mantenimiento a las 21:18 PET y el evento de salud a las 21:21 PET. Al cerrar la auditoría, Resource Health volvió a <code>Available</code>, la lectura ARM de loggers respondió correctamente con inventario vacío y <code>/api/v1</code> devolvió <code>404</code>. |
| Inventario Azure inicial | Durante el aprovisionamiento, la lista de APIs devolvió únicamente <code>echo-api</code>, creada por Azure y protegida por suscripción. Diagnósticos ARM del APIM devolvió una lista vacía. |
| Observabilidad | Azure confirmó la asignación <code>Monitoring Metrics Publisher</code> a la identidad administrada de APIM en el recurso existente <code>appi-g6-apim-chile</code>. Azure confirma el logger <code>g6-apim-recovery-insights</code> y el diagnóstico de servicio <code>applicationinsights</code>, con muestreo del 10 %, registro de errores y cero bytes de cuerpo. La prueba sin credenciales a <code>GET /echo/resource</code> devolvió <code>401</code> el 10 de diciembre de 2026 a las 09:59 PET. Application Insights registró una solicitud con la misma correlación <code>6b6ca8fa-5bbd-4007-b2d4-d5ccaec86f44</code>. La verificación posterior corroboró las solicitudes, decisiones de JWT y dependencia del Gateway mediante Azure Monitor. Las pruebas funcionales autenticadas se registran por separado. |
| Continuidad | La revisión <code>api-gateway--0000009</code> recibió 100 % del tráfico. El health del Gateway respondió <code>200</code>. Las dos consultas administrativas de Pricing rechazaron llamadas sin token con <code>401</code>. |
| Paridad estática | 148 operaciones base, cuatro G5 con la bandera habilitada y cinco exclusiones internas. <code>conciliarExportacionGeneralPorCorrelacion</code> consta en la revisión hoy activa. |
| Gateway vigente | Azure sirve el 100 % del tráfico en <code>api-gateway--0000010</code> y el health devuelve <code>200</code>. Esta revisión ya contiene <code>reactivarCombo</code> y <code>subirImagenProducto</code> de H6. |
| Tarifa | USD 0,0658 por hora para una unidad Developer en Chile Central, aproximadamente USD 1,58 por 24 horas. La tarifa es de lista y la factura depende del consumo y la suscripción. |

La imagen de la revisión anterior <code>api-gateway--0000009</code> usaba el digest <code>sha256:514d06f1967cd5729e1b2c4f13d2a8b967a4223ba4305a4fab4cd393e611f545</code>. GitHub Packages registra ese digest con el tag <code>8af13e43191ecbf023cab58583849f872c96fb08</code>. Las columnas de esa revisión y sus exclusiones se reproducen en la [matriz histórica de permisos](evidencias/apim/MATRIZ_GATEWAY_APIM_CHILE_2026-12-08.md). El [OpenAPI de G6](../../contratos/http/openapi.yaml) sigue rigiendo el contrato y el [kit de integración](../../contratos/http/kit-integracion.md) presenta sus convenciones.

La revisión vigente usa el digest <code>sha256:382b4261106c798e17af114039a8e7a549b8b7cbdff76bd6f5f601d9ab762280</code>, con el commit <code>12d206c432995bbb09f96802847136c5ecfa5bc2</code>. Los PR de H6 [Backend #362](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/362) y [Docs #171](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/pull/171) ya estaban integrados al verificar Azure.

## Condiciones específicas de publicación

| Owner | Pendiente | Evidencia de cierre |
| --- | --- | --- |
| G6 Infraestructura | Revalidar la conectividad HTTPS y de administración antes de publicar | El preflight final acreditó una lectura ARM válida y respuesta HTTPS del hostname. Conservar la evidencia al momento de publicar. |
| Pricing y arquitectura G6 | Marco aprobó por mensaje el 8 de diciembre de 2026 la regularización contractual y exposición por APIM de los dos GET administrativos de Pricing, exclusivamente con <code>userBearer</code> y rol <code>GESTOR_COMERCIAL</code>. | Docs #172 incorpora el cambio acotado de [Docs #153](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/pull/153). [Backend #309](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/309) se conserva como antecedente. Queda pendiente probar en Azure los casos positivos y negativos. |


El flag <code>GATEWAY_INVENTORY_LOCAL_GRANTS_ENABLED</code> no figuró en la revisión activa y su valor por defecto es <code>false</code>. Gateway conserva su rechazo de las operaciones de traslado condicionadas. Confirmar esa respuesta por APIM en la certificación.

## Preparación del catálogo y pruebas

Ejecutar <code>ops/azure/apim/filter-openapi.py</code> del PR Backend con <code>--gateway-proxy</code> apuntando al <code>gateway-proxy.ts</code> del commit servido y <code>--openapi</code> al OpenAPI aprobado. Pasar ambos SHAs explícitos. Con <code>--enable-g5</code> el inventario incluye el overlay observado. El modo efectivo exige la autorización independiente de G5 y rechaza operaciones omitidas y diferencias. Las anotaciones G7 se contrastan por separado con los grants y la evidencia. Los archivos que produce el inventario son artefactos de análisis. El carril oficial usa una revisión protegida bajo <code>api/v1</code>, con artefactos externos al manifiesto histórico H5.

La validación focalizada pasó 38 pruebas Python/ARM, cinco pruebas Node y la compilación Bicep. El ensayo histórico registró 152 operaciones y 148 con G5 deshabilitado. La regeneración del inventario vigente confirmó 154 operaciones, incluidas cuatro de G5, cinco exclusiones internas y cero discrepancias estáticas. Su SHA-256 es <code>94767683dfb73dfffd9bcd6902ea374ce7d27547f364b45a69d4ce83159628b8</code>. Sus dos incorporaciones son la reactivación de combos y la carga multipart de imágenes. Las consultas administrativas de Pricing siguen en el inventario con su rol aprobado. La promoción requiere la evidencia vigente de las identidades técnicas y la certificación real de toda la revisión. El runtime de las operaciones comerciales requiere una revisión completa y certificada en Azure.

## Aprobación y conciliación de Pricing

Marco autorizó expresamente mediante mensaje del 8 de diciembre de 2026 <code>GET /api/v1/precios/administracion/productos/{productoId}</code> y <code>GET /api/v1/precios/administracion/skus/{sku}</code>. Ambas conservan <code>userBearer</code>, <code>GESTOR_COMERCIAL</code>, selección de canal y vigencia nullable. Docs #172 aplica el diff acotado de Docs #153. Backend #363 obtiene las dos operaciones del registro actual y conserva la autorización del Gateway. Los PRs originales quedan abiertos para la coordinación de sus responsables.

## Límites provisionales aprobados para H6

Marco aprobó estos valores por mensaje como configuración nueva para H6, sujetos a comprobar compatibilidad con el tráfico real de los consumidores. APIM aplica contadores por operación e identidad JWT validada. La concurrencia cero deja ese control desactivado en el perfil correspondiente.

| Perfil | Solicitudes por 60 segundos | Cuota por hora | Concurrencia |
| --- | ---: | ---: | ---: |
| <code>commercial_read</code> | 120 | 3600 | 0 |
| <code>admin_read</code> | 60 | 1200 | 0 |
| <code>business_write</code> | 30 | 600 | 0 |
| <code>multipart_import</code> | 6 | 60 | 2 |
| <code>expensive_export</code> | 10 | 100 | 2 |
| <code>g5_protected</code> | 60 | 1200 | 3 |

Los límites se aplican al APIM G6. La comparación con el tráfico y los ensayos de tasa preceden a la promoción. El verificador contrasta los resultados con las solicitudes, respuestas, decisiones JWT y dependencias de Azure Monitor. El ensayo de reversión emplea una API aislada sin operaciones comerciales.

Las identidades aún sin evidencia de homologación se gestionan en la [matriz para Poma](evidencias/apim/DEPENDENCIAS_G7_POMA.md).

## Criterio técnico de aceptación para H6

Marco aprobó por mensaje la publicación técnica sin sesiones humanas de QA ni datos nuevos de homologación. Las pruebas funcionales positivas humanas se registran como <code>NO_EJECUTADO_POR_DECISION_DEL_RESPONSABLE</code>. El plan de recuperación no realiza escrituras, importaciones ni modificaciones de datos de producción.

El promotor comprueba para las 154 operaciones el inventario del Gateway y Azure, las políticas desplegadas y ambos rechazos por JWT ausente o inválido con trazas reales. Una prueba local ejecuta la expresión de autorización de APIM con identidades sintéticas para tipos, roles, scopes, clientes y audiencias. CORS, las cinco exclusiones, la conectividad al Gateway mediante <code>/health</code> y el ensayo de reversión se corroboran en Azure. Esta evidencia acredita el borde y la rampa de publicación.

Las pruebas funcionales M2M pendientes se registran por separado. G5 conserva la bandera habilitada en el Gateway y sus cuatro controles de cliente y scope. La publicación no concede grants. La confirmación operativa de las identidades y grants sigue a cargo de Poma.

## Publicación y reversión

1. Exportar el estado de APIM antes de la mutación, incluidas APIs, revisiones, políticas y diagnóstico. Tomar el SHA, el digest y las banderas de la revisión ACA activa. El [respaldo histórico](../../docs/AZURE_APIM_CHILE_RESTORE_2026-11-29.md) documenta el archivo privado. Desde este host el firewall impidió su lectura. El respaldo sanitizado del estado ARM actual es la referencia de reversión. La aprobación para H6 permite continuar con el catálogo vigente y los límites provisionales.
2. Preparar el conjunto efectivo con las políticas de identidad y los perfiles de tasa aprobados en una revisión con acceso de prueba restringido. Antes de importar las operaciones, comprobar que la revisión queda protegida aunque alguien conozca su URL específica. Confirmar que APIM apunta a la base del Gateway con un solo prefijo <code>/api/v1</code>.
3. Comparar la revisión resultante con la matriz y ejecutar las pruebas autenticadas de consumidor, JWT, roles, scopes, cliente, CORS, correlación, 429, multipart, exportaciones y trazas. Las pruebas positivas con mutaciones pertenecen a un entorno de pruebas autorizado o a datos de homologación preparados para ese fin.
4. Promover el conjunto completo a la ruta oficial una vez superados los controles y verificar de nuevo las respuestas de APIM y del Gateway directo. Guardar el identificador de la revisión, el conjunto de operaciones y las correlaciones sanitizadas. La transición de los consumidores y Vercel pertenece a sus respectivos responsables.
5. Ante fallo, volver a la revisión previa verificada y retirar de servicio la revisión fallida. Para el primer alta comercial, restaurar la política de bloqueo o retirar de publicación exclusivamente la API comercial de esta intervención y comprobar el estado previo. Conservar la instancia APIM y verificar nuevamente <code>/health</code> del Gateway directo.

[Revisiones y reversión en Azure API Management](https://learn.microsoft.com/azure/api-management/api-management-revisions)

## Publicación verificada en Azure

| Evidencia | Resultado |
| --- | --- |
| API pública | <code>https://apim-g6-productos-chile.azure-api.net/api/v1</code>, revisión <code>2</code>, release <code>h6-a44cf3f23c86469bb4e7502c2d0562a2</code> registrado el 10 de diciembre de 2026 a las 11:45 PET (<code>2026-12-10T16:45:23.093Z</code>). |
| Operaciones | 154 comprobadas por método, ruta e identificador en ARM. Incluye ambos GET administrativos de Pricing (<code>userBearer</code> + <code>GESTOR_COMERCIAL</code>) y las cuatro operaciones G5 (<code>serviceBearer</code> + <code>modulo-ventas</code>). Cero exclusiones internas publicadas (5 excluidas). |
| Revalidación de solo lectura (10/12 17:04 UTC) | Lectura ARM directa sobre la revisión <code>2</code>: 154/154 operaciones y 154/154 políticas verificadas (0 discrepancias de método, ruta, exclusiones o políticas); distribución exacta de los 6 perfiles de tasa (<code>commercial_read</code>: 52, <code>admin_read</code>: 12, <code>business_write</code>: 75, <code>multipart_import</code>: 6, <code>expensive_export</code>: 5, <code>g5_protected</code>: 4); <code>OuterXml</code> de la política pública coincide con <code>ee51f515…</code>; Gateway directo <code>api-gateway--0000010</code> con ingress externo activo (100 % tráfico) y <code>/health</code> <code>200</code>. |
| Seguridad real en la revisión | 308 rechazos <code>401</code> por JWT ausente o inválido, cinco <code>404</code> de rutas internas y un preflight CORS <code>200</code>. Azure Monitor corroboró las 314 solicitudes. |
| Pruebas públicas posteriores | Cuatro rechazos <code>401</code>, cinco <code>404</code> de rutas internas y un preflight CORS <code>200</code> sobre la ruta oficial. |
| Claims y tasas | 1.023 casos sintéticos sobre la expresión de autorización. ARM verificó los seis perfiles por operación. El ensayo aislado devolvió <code>429</code> con <code>Retry-After: 57</code>. El Gateway directo registró máximos agregados de 194 solicitudes en un minuto y 2.050 por hora móvil durante 24 horas, sin desglose por cliente u operación. |
| Conectividad y reversión | La sonda interna de APIM llegó al <code>/health</code> del Gateway y Azure Monitor corroboró el <code>200</code>. El rollback <code>1 → 2 → 1</code> se probó con una API vacía independiente (<code>h6-0995b22f81e74d0f9b0be045ed58073b</code> / <code>h6-691cd482ef0d4721b1b25e2e5fd93fdc</code>). La revisión comercial anterior <code>1</code> queda como punto de retorno. |
| Cobertura funcional | 133 operaciones con pruebas positivas humanas <code>NO_EJECUTADO_POR_DECISION_DEL_RESPONSABLE</code>. 41 operaciones con pruebas autenticadas técnicas M2M pendientes bajo coordinación de Gabriel Poma. Ambos conjuntos se solapan. |
| Expediente sanitizado | [evidencia-h6-publicacion-apim.sanitizada.json](evidencias/apim/evidencia-h6-publicacion-apim.sanitizada.json) (sin secretos, cabeceras sensibles, IPs de homologación, identificadores de suscripción ni rutas temporales privadas). |

### Hashes, release y digest verificados

| Artefacto | Identificador / SHA |
| --- | --- |
| Release APIM activo | <code>h6-a44cf3f23c86469bb4e7502c2d0562a2</code> (revisión <code>2</code>; retorno revisión <code>1</code>) |
| Gateway ACA activo | <code>api-gateway--0000010</code> (ingress externo activo, 100 % tráfico) |
| Commit Gateway desplegado | <code>12d206c432995bbb09f96802847136c5ecfa5bc2</code> |
| Digest de imagen Gateway | <code>sha256:382b4261106c798e17af114039a8e7a549b8b7cbdff76bd6f5f601d9ab762280</code> |
| OpenAPI de origen (<code>contractSourceSha</code>) | <code>79649cbaf92609da897076ff7583205230b418a4</code> |
| Conjunto de operaciones (<code>operationSetSha256</code>) | <code>94767683dfb73dfffd9bcd6902ea374ce7d27547f364b45a69d4ce83159628b8</code> |
| OpenAPI canónico filtrado (<code>canonicalOpenApiSha256</code>) | <code>5ce0df408ffd04dff83004a1eb3058ab3c198d6f0318cd0d3663c9e25f482141</code> |
| Conjunto de políticas Stage (<code>protectedPolicySetSha256</code>) | <code>6d84b8e677f8f4ceb0acef0d12dd56945a9774182123bd9f1cbc12461bd0cdee</code> |
| Política API pública (<code>publicApiPolicySha256</code>, <code>OuterXml</code>) | <code>ee51f515d0debfec9123bf9df57f40686c8c00a8800f1b813709e8487b018fbe</code> |
| Línea base ARM (<code>armBaselineSha256</code>) | <code>aea7a455839e1ad3789a3f2b257f07dd8e57b7c686d03456ac6ead9e0535973f</code> |

La comparación posterior confirmó que la revisión pública usa la misma política global que Stage tras retirar la restricción de homologación.

## Matriz consolidada Gateway / APIM / Frontend

| Capa / PR | Referencia | Estado efectivo | Alcance verificado | Pendiente / propietario |
| --- | --- | --- | --- | --- |
| Gateway directo (Azure ACA) | <code>api-gateway--0000010</code> · <code>12d206c4</code> | Operativo (100 % tráfico, <code>/health</code> <code>200</code>) | 154 rutas activas (base + 4 G5 + 2 Pricing admin GET + <code>reactivarCombo</code> + <code>subirImagenProducto</code>), ingress externo preservado para continuidad y rollback. | Sin bloqueo. |
| APIM G6 (Azure Chile Central) | Revisión <code>2</code> · <code>h6-a44cf3f23c86469bb4e7502c2d0562a2</code> | Publicado y revalidado en solo lectura | 154 operaciones, 5 exclusiones internas ausentes, 6 perfiles de tasa, JWT/roles/scopes/clientes, CORS, streaming sin buffer para multipart/descargas, Application Insights (10 %, 0 bytes de cuerpo). | 41 operaciones M2M pendientes de prueba autenticada (Gabriel Poma); 133 humanas <code>NO_EJECUTADO_POR_DECISION_DEL_RESPONSABLE</code>. |
| Backend PR | [Backend #363](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/363) | En cierre (corrección P1 rollback + CI) | Inventario H6, generador/verificador ARM, políticas de borde y perfiles de tasa, scripts de publicación/reversión con preflight seguro (`Assert-RollbackTarget`) y pruebas sintéticas. | Merge autorizado por Marco sujeto a superar comprobaciones finales y CI en HEAD definitivo. |
| Frontend PR | [Frontend #126](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/126) · <code>3bfcb9e3</code> | Listo para revisión (CI aprobada) | Rewrite <code>vercel.json</code> de <code>/api/v1/:path*</code> a APIM G6 (prefijo único <code>/api/v1</code>), <code>scripts/build-vercel.mjs</code> valida APIM y exige alineación con el rewrite, <code>gatewayOrigin.ts</code> usa proxy mismo origen en <code>*.vercel.app</code> y dominio de producción configurado, G7 preservado sin secretos en bundle, rollback coordinado verificado. | Merge autorizado por Marco sujeto a comprobaciones finales; variables Vercel y validación en Production (Marco). |
| Docs PR | [Docs #172](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/pull/172) | En cierre (corrección P2 + CI) | Conciliación OpenAPI de 2 GET de Pricing, runbook de publicación/observabilidad/rollback, expediente sanitizado, matriz M2M para Poma y guía de Vercel. | Merge autorizado por Marco sujeto a superar comprobaciones finales y CI en HEAD definitivo. |

## Guía de transición y rollback en Vercel (para Marco)

### Variables exactas de entorno en Vercel

> No crear secretos ni claves de cliente G7 en variables <code>VITE_*</code>. El proyecto conserva <code>git.deploymentEnabled: { "**": false, "master": true }</code>; las ramas de PR no despliegan por sí solas.

| Variable | Valor en **Production** (<code>master</code>) | Valor en **Preview** (si se habilita manualmente) | Nota técnica |
| --- | --- | --- | --- |
| <code>VITE_DATA_MODE</code> | <code>api</code> | <code>api</code> (o <code>mock</code> para previews sin backend) | Selector único de modo de datos. |
| <code>VITE_GATEWAY_ORIGIN</code> | <code>https://apim-g6-productos-chile.azure-api.net</code> | <code>https://apim-g6-productos-chile.azure-api.net</code> | Origen HTTPS exacto sin <code>/api/v1</code> ni credenciales. Validado en build contra <code>vercel.json</code>. |
| <code>VITE_G7_API_BASE</code> | <code>https://g7-auth-service.onrender.com/api/v1</code> | <code>https://g7-auth-service.onrender.com/api/v1</code> | Base oficial de Seguridad G7 (el proxy <code>/g7/api/v1/:path*</code> se conserva intacto). |
| <code>VITE_G6_ADMIN_API_ENABLED</code> | <code>true</code> | <code>true</code> | Habilita contratos administrativos de Backend #222 sobre el origen verificado. |
| <code>VITE_G6_READ_DEMO</code> | <code>false</code> | <code>false</code> | Mantiene desactivada la demo pública aislada en producción. |
| <code>VITE_PRODUCTION_ORIGIN</code> | *(Opcional)* <code>https://&lt;dominio-produccion&gt;</code> | *(Omitir)* | Solo necesario si se usa un dominio personalizado distinto a <code>*.vercel.app</code> y se desea fijarlo explícitamente; en builds de Vercel, <code>scripts/build-vercel.mjs</code> deriva automáticamente <code>https://${VERCEL_PROJECT_PRODUCTION_URL}</code> si no se define. |

### Pasos de despliegue

1. Confirmar que CI está aprobada en [Backend #363](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/363), [Docs #172](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/pull/172) y [Frontend #126](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/126).
2. Autorizar y ejecutar el merge de Backend #363 y Docs #172.
3. En Vercel (**Project Settings → Environment Variables → Production**), establecer las variables exactas de la tabla anterior (en particular <code>VITE_GATEWAY_ORIGIN=https://apim-g6-productos-chile.azure-api.net</code>, <code>VITE_G7_API_BASE=https://g7-auth-service.onrender.com/api/v1</code>, <code>VITE_DATA_MODE=api</code>, <code>VITE_G6_ADMIN_API_ENABLED=true</code>, <code>VITE_G6_READ_DEMO=false</code>).
4. Autorizar y ejecutar el merge de Frontend #126 hacia <code>master</code>. La integración Git nativa de Vercel compilará <code>master</code> con <code>node scripts/build-vercel.mjs</code> y verificará la alineación entre <code>VITE_GATEWAY_ORIGIN</code> y el rewrite <code>/api/v1/:path*</code> de <code>vercel.json</code>.
5. Verificar el deployment en la URL inmutable y esperar a que pasen los checks configurados antes de promover el alias de producción.

### Validación posterior al despliegue

1. Abrir el dominio de producción (<code>https://g6-productos-ofertas.vercel.app</code> o el dominio personalizado configurado) y verificar en DevTools que:
   - La autenticación G7 sale al mismo origen por <code>/g7/api/v1/auth/*</code>.
   - Las llamadas de G6 salen al mismo origen por <code>/api/v1/*</code> (un solo prefijo <code>/api/v1</code>, sin llamadas directas a <code>calmgrass</code>).
   - Las respuestas de <code>/api/v1/*</code> incluyen <code>X-Correlation-Id</code> y <code>Cache-Control: private, no-store</code>.
   - Las rutas SPA profundas (<code>/productos</code>, <code>/precios</code>, <code>/inventario/umbrales</code>, <code>/carga-masiva</code>) responden <code>200</code> con <code>Content-Security-Policy</code> y <code>no-store</code>, mientras <code>/assets/*</code> conserva <code>immutable</code>.
2. Verificar al menos una lectura administrativa autenticada (por ejemplo catálogo o los dos GET de Pricing), una descarga adjunta y que no existan errores 4xx/5xx inesperados ni fallos de consola.
3. Confirmar en Application Insights (<code>appi-g6-apim-chile</code>, logger <code>g6-apim-recovery-insights</code>) la aparición de trazas de la revisión <code>2</code> con el mismo <code>X-Correlation-Id</code> observado en el navegador.

### Rollback coordinado (código, proxy y variables)

> <code>scripts/build-vercel.mjs</code> bloquea intencionalmente compilaciones donde <code>VITE_GATEWAY_ORIGIN</code> apunte al Gateway directo mientras <code>vercel.json</code> siga reescribiendo <code>/api/v1/:path*</code> hacia APIM (y viceversa). Esto impide que revertir solo la variable deje el proxy enviando tráfico al destino equivocado.

- **Opción A — Rollback inmediato en Vercel (minutos, sin nuevo build):**
  1. En Vercel (**Deployments**), ejecutar **Instant Rollback** al deployment previo sano (cuyo <code>vercel.json</code> y bundle ya apuntaban al Gateway directo).
  2. Restaurar en Vercel (**Production**) <code>VITE_GATEWAY_ORIGIN=https://api-gateway.calmgrass-aec0b33c.chilecentral.azurecontainerapps.io</code> para mantener consistencia en el siguiente redespliegue.
- **Opción B — Rollback por código y variables (nuevo build coordinado):**
  1. Revertir el PR [Frontend #126](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/pull/126) (restaurando en <code>vercel.json</code> el destino <code>https://api-gateway.calmgrass-aec0b33c.chilecentral.azurecontainerapps.io/api/v1/:path*</code>).
  2. Cambiar en Vercel (**Production**) <code>VITE_GATEWAY_ORIGIN=https://api-gateway.calmgrass-aec0b33c.chilecentral.azurecontainerapps.io</code> antes de fusionar el revert en <code>master</code>.
  3. Fusionar el revert en <code>master</code> y confirmar que el build pasa la verificación de alineación y que el tráfico fluye nuevamente por <code>api-gateway--0000010</code>.
- **Contingencia del lado Azure APIM (limitación de la revisión `1`):**
  1. La revisión `1` de APIM **no es un punto de recuperación funcional aceptable** si no conserva el inventario completo de 154 operaciones comerciales y sus políticas (el ensayo `1 → 2 → 1` se ejecutó sobre la API aislada `g6-h6-rollback-check`, no sobre la API comercial).
  2. `ops/azure/apim/scripts/Publicar-Revision.ps1` exige mediante `Assert-RollbackTarget` que la revisión destino conserve el inventario, rutas y políticas antes de mutar la revisión `2`; si `rev=1` está vacía o incompleta, el rollback aborta de forma segura sin alterar ni restringir la revisión `2`.
  3. Por lo tanto, ante un incidente en APIM revisión `2`, la contingencia inmediata debe priorizar la **Opción A (Instant Rollback en Vercel)** o la **Opción B** para que el frontend vuelva a consumir el Gateway directo (`api-gateway--0000010`), que permanece operativo con `200` en `/health`.
