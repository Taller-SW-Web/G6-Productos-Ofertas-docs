# Recuperación comercial de APIM Chile

**8 de diciembre de 2026, hora de Lima.** La instancia Developer de una unidad está aprovisionada en Chile Central. La API comercial sigue pendiente de publicación integral.

| Control | Evidencia |
| --- | --- |
| Instancia | Azure informó <code>Succeeded</code>, VNet externa e identidad <code>SystemAssigned</code>. El DNS del hostname original resuelve a la IP pública asignada al APIM. |
| Conectividad APIM | El endpoint HTTPS agotó el tiempo de conexión. La lectura ARM de loggers devolvió <code>ManagementApiRequestFailed</code> hacia el endpoint de administración en el puerto <code>3443</code>. Resource Health informó <code>Unavailable</code> debido a una actualización de la plataforma. Azure registró el comienzo del mantenimiento a las 21:18 PET y el evento de salud a las 21:21 PET. Al cerrar la auditoría, Resource Health volvió a <code>Available</code>, la lectura ARM de loggers respondió correctamente con inventario vacío y <code>/api/v1</code> devolvió <code>404</code>. |
| Inventario Azure | La lista de APIs devolvió únicamente <code>echo-api</code>, creada por Azure y protegida por suscripción. Diagnósticos ARM del APIM devolvió una lista vacía. |
| Observabilidad | Azure confirmó la asignación <code>Monitoring Metrics Publisher</code> a la identidad administrada de APIM en el recurso existente <code>appi-g6-apim-chile</code>. La instalación del logger y la validación de trazas de transacciones quedan ligadas a la revisión comercial protegida. |
| Continuidad | La revisión <code>api-gateway--0000009</code> recibió 100 % del tráfico. El health del Gateway respondió <code>200</code>. Las dos consultas administrativas de Pricing rechazaron llamadas sin token con <code>401</code>. |
| Paridad estática | 148 operaciones base, cuatro G5 con la bandera habilitada y cinco exclusiones internas. <code>conciliarExportacionGeneralPorCorrelacion</code> consta en la revisión hoy activa. |
| Compatibilidad H6 | La vista previa coordinada contempla 154 operaciones. <code>reactivarCombo</code> y <code>subirImagenProducto</code> se preparan para después de su integración y despliegue. |
| Tarifa | USD 0,0658 por hora para una unidad Developer en Chile Central, aproximadamente USD 1,58 por 24 horas. La tarifa es de lista y la factura depende del consumo y la suscripción. |

La imagen de la revisión activa usa el digest <code>sha256:514d06f1967cd5729e1b2c4f13d2a8b967a4223ba4305a4fab4cd393e611f545</code>. GitHub Packages registra ese digest con el tag <code>8af13e43191ecbf023cab58583849f872c96fb08</code>. Las columnas por operación y sus exclusiones se reproducen en la [matriz de permisos](evidencias/apim/MATRIZ_GATEWAY_APIM_CHILE_2026-12-08.md). El [OpenAPI de G6](../../contratos/http/openapi.yaml) sigue rigiendo el contrato y el [kit de integración](../../contratos/http/kit-integracion.md) presenta sus convenciones.

## Condiciones específicas de publicación

| Owner | Pendiente | Evidencia de cierre |
| --- | --- | --- |
| G6 Infraestructura | Revalidar la conectividad HTTPS y de administración antes de publicar | El preflight final acreditó una lectura ARM válida y respuesta HTTPS del hostname. Conservar la evidencia al momento de publicar. |
| Pricing y arquitectura G6 | Marco aprobó por mensaje el 8 de diciembre de 2026 la regularización contractual y exposición por APIM de los dos GET administrativos de Pricing, exclusivamente con <code>userBearer</code> y rol <code>GESTOR_COMERCIAL</code>. | Docs #172 incorpora el cambio acotado de [Docs #153](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/pull/153). [Backend #309](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/309) se conserva como antecedente. Queda pendiente probar en Azure los casos positivos y negativos. |
| G7 y consumidores | El OpenAPI marca 34 operaciones. [Matriz para Poma](evidencias/apim/DEPENDENCIAS_G7_POMA.md) con el cruce del Gateway y las pruebas históricas. Los grants técnicos y G5 requieren evidencia de la revisión que se vaya a publicar. | Confirmación trazable de los scopes, audiencia y clientes por operación. Probar los permisos reales de G7 y los flujos autorizados de G5 desde el APIM preparado. |
| G7 y G6 | El TXT de las claves no se identificó por nombre en este Escritorio y el mapeo de «G6 Productos» y «G6 Promociones» sigue pendiente. | G7 confirma el cliente OAuth asociado a cada clave APIM. Aprovisionar en los almacenes de servidor y probar ambos clientes con respuestas sanitizadas. |

El issuer y el JWKS de G7 son parámetros de confianza distintos del host de transporte. Gateway usa <code>modulo-productos</code> para las credenciales de introspección. Promociones emite llamadas con identidades distintas según el flujo, incluidas <code>modulo-productos</code> y <code>promotions-svc</code>. G7 confirma la asignación efectiva antes de envolver ese transporte con <code>Ocp-Apim-Subscription-Key</code>. La cabecera pertenece únicamente al host HTTPS autorizado de G7, con secretos OAuth separados. La emisión, los grants y la homologación quedan pendientes de validación real.

El flag <code>GATEWAY_INVENTORY_LOCAL_GRANTS_ENABLED</code> no figuró en la revisión activa y su valor por defecto es <code>false</code>. Gateway conserva su rechazo de las operaciones de traslado condicionadas. Confirmar esa respuesta por APIM en la certificación.

## Preparación del catálogo y pruebas

Ejecutar <code>ops/azure/apim/filter-openapi.py</code> del PR Backend con <code>--gateway-proxy</code> apuntando al <code>gateway-proxy.ts</code> del commit servido y <code>--openapi</code> al OpenAPI aprobado. Pasar ambos SHAs explícitos. Con <code>--enable-g5</code> el inventario incluye el overlay observado. El modo efectivo exige la autorización independiente de G5 y rechaza operaciones omitidas y diferencias. Las anotaciones G7 se contrastan por separado con los grants y la evidencia. Los archivos que produce el inventario son artefactos de análisis. El carril oficial usa una revisión protegida bajo <code>api/v1</code>, con artefactos externos al manifiesto histórico H5.

La validación focalizada pasó 38 pruebas Python/ARM, cinco pruebas Node y la compilación Bicep. Pasaron también 70 pruebas focalizadas de configuración y transporte del Gateway, con observabilidad simulada. Se reprodujeron el inventario de 152 operaciones, el de 148 con G5 deshabilitado y la vista previa de 154. La promoción requiere la evidencia vigente de las identidades técnicas y la certificación real de toda la revisión. El runtime de las operaciones comerciales requiere una revisión completa y certificada en Azure.

## Aprobación y conciliación de Pricing

Marco autorizó expresamente mediante mensaje del 8 de diciembre de 2026 <code>GET /api/v1/precios/administracion/productos/{productoId}</code> y <code>GET /api/v1/precios/administracion/skus/{sku}</code>. Ambas conservan <code>userBearer</code>, <code>GESTOR_COMERCIAL</code>, selección de canal y vigencia nullable. Docs #172 aplica el diff acotado de Docs #153. Backend #363 obtiene las dos operaciones del registro actual y conserva la autorización del Gateway. Los PRs originales quedan abiertos para la coordinación de sus responsables.

## Publicación y reversión

1. Exportar el estado de APIM antes de la mutación, incluidas APIs, revisiones, políticas y diagnóstico. Tomar el SHA, el digest y las banderas de la revisión ACA activa. El [respaldo histórico](../../docs/AZURE_APIM_CHILE_RESTORE_2026-11-29.md) documenta el archivo privado. Desde este host el firewall impidió su lectura. El estado actual de ARM constituye la primera referencia para el rollback de esta intervención.
2. Preparar el conjunto efectivo con las políticas de identidad y los perfiles de tasa aprobados en una revisión con acceso de prueba restringido. Antes de importar las operaciones, comprobar que la revisión queda protegida aunque alguien conozca su URL específica. Confirmar que APIM apunta a la base del Gateway con un solo prefijo <code>/api/v1</code>.
3. Comparar la revisión resultante con la matriz y ejecutar las pruebas autenticadas de consumidor, JWT, roles, scopes, cliente, CORS, correlación, 429, multipart, exportaciones y trazas. Las pruebas positivas con mutaciones pertenecen a un entorno de pruebas autorizado o a datos de homologación preparados para ese fin.
4. Promover el conjunto completo a la ruta oficial una vez superados los controles y verificar de nuevo las respuestas de APIM y del Gateway directo. Guardar el identificador de la revisión, el conjunto de operaciones y las correlaciones sanitizadas. La transición de los consumidores y Vercel pertenece a sus respectivos responsables.
5. Ante fallo, volver a la revisión previa verificada y retirar de servicio la revisión fallida. Para el primer alta comercial, restaurar la política de bloqueo o retirar de publicación exclusivamente la API comercial de esta intervención y comprobar el estado previo. Conservar la instancia APIM y verificar nuevamente <code>/health</code> del Gateway directo.

[Revisiones y reversión en Azure API Management](https://learn.microsoft.com/azure/api-management/api-management-revisions)

## Handoff para Vercel

1. Tras certificar la revisión oficial, Marco puede establecer <code>VITE_GATEWAY_ORIGIN=https://apim-g6-productos-chile.azure-api.net</code> en Production y desplegar nuevamente el frontend Vite. El cliente agrega <code>/api/v1</code>. Validar CORS con el dominio real de Vercel porque un origen APIM explícito usa conexión directa desde el navegador.
2. Si se conserva el proxy del mismo origen en Vercel, actualizar la regla de <code>vercel.json</code> que sirve <code>/api/v1/:path*</code> a <code>https://apim-g6-productos-chile.azure-api.net/api/v1/:path*</code> y verificar que las llamadas del navegador siguen usando el dominio de Vercel. Conservar la ruta de autenticación <code>/g7/api/v1/:path*</code>.
3. Validar sesión, una lectura protegida y el identificador de correlación en el frontend desplegado. Para revertir, restaurar la configuración previa y redesplegar con el origen HTTPS del Gateway <code>https://api-gateway.calmgrass-aec0b33c.chilecentral.azurecontainerapps.io</code>. Las solicitudes de G2 continúan por el Gateway directo hasta que la consulta física quede certificada en APIM.
