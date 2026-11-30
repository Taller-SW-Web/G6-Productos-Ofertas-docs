# Respaldo y restauración declarativa de APIM Chile

Paquete: `apim-declarative-recovery-20261129-final.zip` en el contenedor privado `g6-h5-backups` del Storage Account `g6h5backchile261128`. Capturado el 2026-11-29 desde Azure Resource Manager API `2024-05-01`. El paquete contiene el snapshot ARM completo, plantillas ARM divididas por debajo del límite de tamaño, recursos JSON, OpenAPI 3 por API/revisión, 300 operaciones, todas las políticas XML descubiertas y metadatos de dependencias. Cada archivo se incluye en `sha256-manifest.txt`.

## Orden de restauración

Ejecutar con Azure CLI en `fef42188-accd-4470-ae88-78f583eb4906`; inspeccionar primero cada template y sus diferencias:

```powershell
az deployment group validate -g rg-g6-aca-chile -f .\apim-base-template.json
az deployment group create -g rg-g6-aca-chile -f .\apim-base-template.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-echo-api-definition.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-g6-productos-ofertas-definition.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-g6-productos-ofertas_rev_1-definition.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-echo-api-operations.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-g6-productos-ofertas-operations.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-g6-productos-ofertas_rev_1-operations.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-echo-api-policies.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-g6-productos-ofertas-policies.json
az deployment group create -g rg-g6-aca-chile -f .\apim-api-g6-productos-ofertas_rev_1-policies.json
az deployment group create -g rg-g6-aca-chile -f .\apim-products-and-shared-config-template.json --parameters @C:\secure\apim-params.json
```

El orden conserva las dependencias entre el servicio APIM, las APIs, sus operaciones, sus políticas y los productos. El snapshot monolítico es evidencia; se usan templates por API/ámbito para mantener cada archivo bajo el límite de tamaño ARM. `apim-products-and-shared-config-template.json` incluye productos, asociaciones, políticas global/producto, Named Values, logger, grupos y tags. Las suscripciones se recrean con claves nuevas desde `subscriptions.json`.

Antes del despliegue:

1. Verificar/recrear la VNet `vm-g6-backendVNET`, la subred `snet-g6-apim` (`10.0.1.0/28`), NSG `nsg-g6-apim`, rutas y reglas para modo VNet External. El template no crea VNet ni NSG.
2. Desplegar APIM Developer, capacidad 1, Chile Central, con el nombre `apim-g6-productos-chile` si se necesita recuperar el hostname `apim-g6-productos-chile.azure-api.net`.
3. El ARM requiere tres parámetros `secureString` para Named Values. Los tres IDs son `6b0991ab4634611c9c5f8cdf`, `6b09922e4634611c9c5f8ceb` y `6b09926c4634611c9c5f8cf7`; sus parámetros ARM son `secret_6b0991ab4634611c9c5f8cdf`, `secret_6b09922e4634611c9c5f8ceb` y `secret_6b09926c4634611c9c5f8cf7`. Reingresar valores desde la fuente autorizada; no están en el paquete ni deben agregarse a GitHub. Rotar claves primarias/secundarias de las 3 suscripciones, que tampoco fueron exportadas.
4. APIM tendrá un nuevo principal de identidad administrada de sistema. Reasignar `Monitoring Metrics Publisher` sobre `appi-g6-apim-chile` y `Storage Blob Data Contributor` sobre `g6h5backchile261128` a ese principal.
5. Los metadatos del logger de Application Insights están exportados. La consulta no encontró recursos de diagnóstico activos en APIM; si se requieren, configurar diagnósticos para `law-g6-apim-chile` y App Insights y verificar su ingesta.
6. Revisar dominio incorporado `azure-api.net`, TLS, acceso de red, IP pública actual, políticas de JWT G7, roles/scopes, correlación, CORS, productos, asociaciones, grupos, tags y suscripciones. El hostname/deployment IP puede cambiar.
7. El despliegue de producción verificado por el equipo está en estado READY, commit `02ada63217bfd448c7be621fbadfa6e48a325f64`; su `vercel.json` enruta `/api/v1/:path*` directamente a `https://api-gateway.calmgrass-aec0b33c.chilecentral.azurecontainerapps.io/api/v1/:path*`. No se necesita cambiar ni redesplegar ese frontend para el Gateway directo. Si en una restauración de APIM se desea volver a enrutar clientes por APIM, debe prepararse un cambio frontend separado y aprobado.

## Contenido y límites

- APIs exportadas: 3; operaciones: 300; productos: 2; Named Values: 6; backends: 0; políticas XML: 301.
- Se encontraron 294 políticas `validate-jwt`, 295 `rate-limit`, 295 `quota`, 296 con correlación y 2 de CORS. La eliminación de APIM elimina esos límites de rate/quotas; no se implementó un sustituto en Gateway según la instrucción operativa.
- CORS previo a la migración contenía el hostname APIM y `https://g6-productos-ofertas.vercel.app`. El Gateway queda configurado solo con el segundo origen.
- Los tres Named Values secretos son `6b0991ab4634611c9c5f8cdf`, `6b09922e4634611c9c5f8ceb` y `6b09926c4634611c9c5f8cf7`; sus parámetros ARM seguros son `secret_6b0991ab4634611c9c5f8cdf`, `secret_6b09922e4634611c9c5f8ceb` y `secret_6b09926c4634611c9c5f8cf7`. Al restaurar, recuperar cada valor de su fuente autorizada y suministrarlo en un archivo seguro local fuera del repositorio o por una entrada protegida del pipeline. No guardar esos valores en GitHub.
- Las tres suscripciones de APIM son `6b098abc6b00c60079070001`, `6b098abd6b00c60079070002` y `master`. Después de restaurarlas desde `subscriptions.json`, regenerar sus claves primaria y secundaria; las claves originales no se exportaron. Ejemplo Azure CLI/ARM (ejecutar en ambiente seguro y no registrar valores de claves):

  ```powershell
  $base = 'https://management.azure.com/subscriptions/fef42188-accd-4470-ae88-78f583eb4906/resourceGroups/rg-g6-aca-chile/providers/Microsoft.ApiManagement/service/apim-g6-productos-chile'
  $subscriptionIds = @('6b098abc6b00c60079070001','6b098abd6b00c60079070002','master')
  foreach ($sid in $subscriptionIds) {
      az rest --method post --url "$base/subscriptions/$sid/regeneratePrimaryKey?api-version=2024-05-01" -o none
      az rest --method post --url "$base/subscriptions/$sid/regenerateSecondaryKey?api-version=2024-05-01" -o none
  }
  ```

  Azure Resource Manager regenera cada clave mediante endpoints separados ([regenerar primary key](https://learn.microsoft.com/en-us/rest/api/apimanagement/subscription/regenerate-primary-key?view=rest-apimanagement-2024-05-01), [API de suscripción](https://learn.microsoft.com/en-us/rest/api/apimanagement/subscription?view=rest-apimanagement-2024-05-01)). Las claves nuevas deben entregarse a los consumidores por su almacén seguro, no imprimirse en logs.
- No se incluyen valores secretos, claves de suscripción, tokens, SAS, credenciales de backend/logger, claves privadas de certificado ni el principalId reutilizable de la identidad de APIM.
- No se encontró backend APIM, certificado personalizado, servidor de autorización, proveedor de identidad ni recurso diagnóstico configurado. El dominio era el hostname incorporado de Azure.
- El backup nativo complementario (`apim-g6-productos-chile-20261128.apimbackup`) tiene SHA-256 `9f5606633bdad8cc0e6bb51f491f7d116d7f38fb2ef8012b9a3d55c42c3fc4df`; Microsoft garantiza restauración solo 30 días y excluye VNet, identidad, diagnósticos, certificados y contenido del portal. El paquete declarativo en Blob constituye el respaldo duradero, con esos pasos manuales de dependencia.

El deployment publicado de producción, confirmado por el equipo como READY en el commit `02ada63217bfd448c7be621fbadfa6e48a325f64`, reescribe `/api/v1/:path*` al Gateway ACA, no a APIM. El checkout local disponible durante esta verificación estaba en otro commit (`5144ea6b99160251fbc7fdfac9d5b3d38030c551`) y no representa el frontend publicado. No se modificó ni redesplegó el frontend. El Gateway queda accesible directamente con HTTPS público y CORS exacto para la web de producción.

## Fuente canónica del script de encendido

La fuente canónica de `start-9-apps.ps1` es `scripts/azure-h5-chile/start-9-apps.ps1` del repositorio Backend. La copia distribuida aquí debe ser idéntica; verifica después de cambios con PowerShell:

```powershell
$backend = (Resolve-Path ..\..\..\..\backend\scripts\azure-h5-chile\start-9-apps.ps1).Path
$docs = (Resolve-Path .\scripts\azure-h5-chile\start-9-apps.ps1).Path
if ((Get-FileHash $backend -Algorithm SHA256).Hash -ne (Get-FileHash $docs -Algorithm SHA256).Hash) { throw 'Las copias start-9-apps.ps1 divergen.' }
```
