# Retiro de APIM Chile — 2026-11-29

## Resultado

APIM `apim-g6-productos-chile` fue eliminado de `rg-g6-aca-chile`. `az apim wait --deleted` terminó con éxito; `az resource list` ya no devuelve el tipo `Microsoft.ApiManagement/service` ni ese ResourceId, y `az apim show` responde `ResourceNotFound`.

El Gateway continúa conservado en `env-g6-phase1-chile`. Su ingress es público HTTPS (`external=true`, puerto 8080, `allowInsecure=false`), sin restricciones IP y con CORS configurado para `https://g6-productos-ofertas.vercel.app`. Los ocho microservicios conservan `external=false`.

Las nueve apps están apagadas: `minReplicas=0`, `maxReplicas=1` (ACA no acepta máximo 0), 0 revisiones activas y 0 réplicas. No se encendieron para pruebas ni se enviaron solicitudes HTTP/JWT/CORS/integración.

## Evidencia de respaldo persistente

Storage Account `g6h5backchile261128`, contenedor privado `g6-h5-backups`:

| Blob | Tamaño | SHA-256 | Verificación |
|---|---:|---|---|
| `apim-g6-productos-chile-20261128.apimbackup` | 5,516,492 bytes | `9f5606633bdad8cc0e6bb51f491f7d116d7f38fb2ef8012b9a3d55c42c3fc4df` | Descargado desde Blob y hash igual al original. |
| `apim-declarative-recovery-20261129-final.zip` | 1,910,887 bytes | `CAB06BC9D98930A0C9C33384CB9CE557972D3AE25A42FFDEAF963F88CB55A259` | ZIP subido, descargado de nuevo y hash igual al archivo local. Manifiesto con 348 archivos payload verificados por SHA-256. |

El storage mantiene `allowBlobPublicAccess=false`, firewall con `defaultAction=Deny`, sin IP permitidas y bypass limitado a Azure Services. Se retiraron los dos role assignments huérfanos de la identidad de APIM ya eliminada (`Monitoring Metrics Publisher` en App Insights y `Storage Blob Data Contributor` en Storage). El Storage Account y ambos blobs se conservaron.

## Contenido del respaldo declarativo

- Snapshot ARM completo del servicio y de los recursos hijos; el snapshot monolítico mide aproximadamente 9.7 MB y se conserva como evidencia de estado.
- Plantillas ARM pequeñas para servicio base, cada definición de API/revisión, operaciones, políticas, productos y configuración común. Las plantillas de despliegue quedan bajo 2.04 MB cada una y su secuencia está en el paquete y en [guía de restauración](AZURE_APIM_CHILE_RESTORE_2026-11-29.md).
- 3 APIs (incluida `echo-api` y ambas revisiones de `g6-productos-ofertas`), 300 operaciones, 2 productos, asociaciones y 301 políticas XML globales/API/operación/producto.
- 6 Named Values (3 no secretas y 3 secretas), 0 backends, 3 grupos, 3 suscripciones como metadatos, 13 tags y 1 logger.
- Exportaciones OpenAPI 3 JSON por API/revisión, definiciones ARM, reglas CORS y políticas JWT G7.
- Dependencias: subnet `snet-g6-apim` (`10.0.1.0/28`), NSG `nsg-g6-apim`, VNet `vm-g6-backendVNET`, App Insights `appi-g6-apim-chile` y workspace `law-g6-apim-chile`.

Los valores secretos de Named Values, las claves de las suscripciones, credenciales de backend/logger y material privado de certificados no están en el ZIP. No se detectaron certificados personalizados ni backends configurados. En una restauración hay que recuperar los tres secretos desde la fuente autorizada, rotar las tres claves de suscripción, crear una identidad administrada nueva, reponer roles de App Insights/Storage y revisar red/diagnósticos. El respaldo nativo de APIM tiene garantía de restore de 30 días y no incluye VNet, identidad, diagnósticos, certificados ni portal de desarrolladores; el paquete declarativo preserva el resto de configuración capturada.

La validación ARM del servicio base devolvió `Succeeded`. La validación ARM de las definiciones APIM individuales quedó sin respuesta y fue interrumpida; no se desplegó ni restauró APIM para validar en vivo. Los JSON y las plantillas se parsearon localmente; el manifiesto terminó con cero diferencias de hash. No se afirma que se haya ejecutado una restauración completa.

## Gateway, autenticación y seguridad

Se configuró solamente `GATEWAY_CORS_ALLOWED_ORIGINS=https://g6-productos-ofertas.vercel.app` en la revisión nueva `api-gateway--0000006`. Se retiró la restricción `57.156.40.55/32`; el endpoint directo del Gateway queda público con TLS obligatorio. No se modificaron el código, issuer/JWKS G7, secretos, URLs internas, identidades, Supabase ni Service Bus.

La configuración de autenticación JWT/roles/scopes y correlación propia del Gateway quedó sin cambios. El backup muestra que APIM además tenía 294 políticas `validate-jwt`, 296 con correlación, 295 `rate-limit` y 295 `quota`. Al retirar APIM desaparecen sus controles de rate limit/cuotas; no se añadió un reemplazo en Gateway, según la instrucción. CORS no autentica a clientes fuera de navegadores y no limita solicitudes automatizadas.

El despliegue de producción verificado por el equipo está READY en el commit `02ada63217bfd448c7be621fbadfa6e48a325f64`; su `vercel.json` enruta `/api/v1/:path*` directamente al Gateway ACA (`api-gateway.calmgrass-aec0b33c.chilecentral.azurecontainerapps.io`), no a APIM. Confirmé estáticamente el contenido de `vercel.json` en ese commit. El checkout local inspeccionado era otro commit (`5144ea6b99160251fbc7fdfac9d5b3d38030c551`) y no representa el frontend publicado. No cambié ni redesplegué frontend. La ruta pública quedó configurada en Azure, pero no se probó por instrucción.

Durante la actualización CORS, ACA creó `api-gateway--0000006` y observó temporalmente una réplica aunque su tráfico era 0. Se desactivó la revisión inmediatamente; no se hizo ninguna solicitud HTTP. El estado final se volvió a comprobar en las nueve apps: sin revisiones activas y sin réplicas.

## Procedimiento de reactivación y costos

Usar [start-9-apps.ps1](../scripts/azure-h5-chile/start-9-apps.ps1) para reactivar primero microservicios y luego Gateway, comprobar digests de imágenes/revisiones, validar las 19 colas y enrutamiento. Usar [stop-9-apps.ps1](../scripts/azure-h5-chile/stop-9-apps.ps1) para llevar escala a cero y desactivar todas las revisiones. Ambos scripts se actualizaron para la revisión de Gateway con CORS y para que apagado confirme cero revisiones.

El cargo fijo Developer de APIM deja de generarse una vez Azure eliminó la instancia. Permanecen costos de almacenamiento/operaciones del backup, operaciones del Service Bus principal, ingesta/retención de Log Analytics y App Insights, y los discos/IP de otros recursos conservados. Las nueve apps ACA están a cero; Azure no cobra consumo de recursos por réplicas inexistentes en plan Consumption, aunque otros medidores de telemetría/solicitudes pueden aplicar.

## Comprobaciones ejecutadas

- PASS: descarga/hash del backup nativo.
- PASS: 348 hashes internos del ZIP declarativo; descarga/hash del ZIP desde Blob.
- PASS: contenido ARM parseable, APIs/operaciones/políticas contadas y sin tokens/SAS/llaves privadas en el paquete.
- PASS: base ARM `az deployment group validate`.
- PASS: eliminación de APIM confirmada (`az apim wait --deleted`, ausencia por ResourceId/tipo, `ResourceNotFound`).
- PASS: identidad APIM sin grants residuales; firewall Storage sin excepciones IP, contenedor no público y `defaultAction=Deny`.
- PASS: 9 Container Apps `min=0`, 0 revisiones activas, 0 réplicas; 8 servicios con ingress interno; Gateway externo/TLS/CORS y 0 restricciones IP.
- PASS: Service Bus principal activo y 19 colas preservadas.
- NO EJECUTADO por solicitud: pruebas HTTP, JWT, CORS, Gateway a servicios, Supabase o Service Bus desde apps.
- LIMITACIÓN: la validación ARM de plantillas de APIs quedó sin respuesta; no se desplegó APIM como prueba de recuperación.
