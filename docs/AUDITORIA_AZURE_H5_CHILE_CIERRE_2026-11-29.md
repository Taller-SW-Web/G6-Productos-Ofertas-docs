# Auditoría Azure G6 Chile y cierre Brasil — 2026-11-29

## Resultado ejecutivo

> **Actualización de cierre:** este archivo conserva observaciones de la auditoría previa al retiro. Para el estado final, prevalecen las secciones posteriores sobre Gateway/APIM y el reporte [`RETIRADA_APIM_CHILE_2026-11-29.md`](RETIRADA_APIM_CHILE_2026-11-29.md); las brechas iniciales descritas abajo fueron resueltas antes de eliminar APIM.

- Brasil (`brazilsouth`) está vacío en la suscripción accesible. `env-g6-h5-int`, los dos namespaces SB antiguos y sus cuatro alertas fueron eliminados y las consultas finales no muestran recursos en esa región ni namespaces/alertas antiguos.
- Se consolidó Service Bus en `g6-sb-h5-chile-261127`, namespace Basic, con 19 colas y las identidades/permisos principales conservados.
- Las nueve Container Apps permanecen apagadas. Azure Container Apps no acepta `maxReplicas=0` (mínimo permitido: 1); las apps tienen `minReplicas=0`, `maxReplicas=1`, cero revisiones activas y cero réplicas. Ninguna se encendió durante la auditoría.
- En el punto temporal de esta auditoría, APIM aún no se había eliminado y se registraron las brechas de ingress/CORS/frontend y pruebas runtime. Esas observaciones son históricas, no estado final. Posteriormente se amplió el ingress del Gateway de forma controlada, se configuró CORS, se verificó el rewrite del frontend publicado y APIM se eliminó respaldado; las pruebas runtime siguieron omitidas por mantener las apps apagadas.
- Se conservan observabilidad, entorno ACA, identidades, redes y GitHub Environments. PR backend [#326](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/326) está en Draft; al retirar Brasil del selector manual requiere revisión y merge antes de que el workflow publicado deje de ofrecer el destino obsoleto.

## Alcance de la auditoría

Suscripción visible: `Azure for Students`, `fef42188-accd-4470-ae88-78f583eb4906`. Solo se verificaron las suscripciones a las que el login Azure CLI actual tiene acceso; esta evidencia no afirma acceso a otras cuentas/tenants no visibles. Todas las lecturas y cambios se hicieron con Azure CLI/ARM. Los dos namespaces antiguos se borraron después de exportar sus definiciones, permisos RBAC y mensajes activos/DLQ y verificar integridad. No se eliminaron recursos compartidos ni dependencias chilenas.

## Service Bus

### Namespace principal preservado

`g6-sb-h5-chile-261127` (`rg-g6-aca-chile`, `chilecentral`, Basic, Active) es el namespace configurado en los ocho servicios de negocio. Se verificaron las variables `SERVICE_BUS_*` y referencias de las apps: todas apuntan al FQDN principal. Las 19 colas siguen presentes; TTL observado P14D, lock duration PT1M, `deadLetteringOnMessageExpiration=true` en general. No se modificaron definiciones, mensajes, TTL, DLQ ni RBAC. El conjunto de grants de envío/recepción de las identidades principales sobre el namespace/colas permanece.

Inventario de colas comprobado:

`g6.bulk.from.catalog`, `g6.bulk.from.inventory`, `g6.bulk.from.pricing`, `g6.catalog.from.bulk`, `g6.catalog.from.inventory`, `g6.catalog.from.pricing`, `g6.catalog.from.taxonomy`, `g6.combos.from.catalog`, `g6.combos.from.inventory`, `g6.inventory.from.bulk`, `g6.inventory.from.catalog`, `g6.price-audit.from-pricing`, `g6.pricing.from.bulk`, `g6.pricing.from.catalog`, `g6.promotions.commands`, `g6.promotions.from.catalog`, `g6.promotions.from.inventory`, `g6.promotions.from.pricing`, `g6.taxonomy.from.catalog`.

### Namespaces antiguos y evidencia de respaldo

| Recurso eliminado | Hallazgo de uso | Mensajes al respaldar | Diferencia/acción |
|---|---|---|---|
| `g6-sb-h5-int-32cdqgbnlk7ow` en `rg-g6-sb-h5-int-fork` | Ninguna app de `rg-g6-aca-chile` apuntaba aquí; configuración, smoke tests e historial antiguos únicamente. | `g6.catalog.from.taxonomy`: 2 DLQ. Otras colas: 0 activos/DLQ en la instantánea. | El valor `deadLetteringOnMessageExpiration` de `g6.promotions.commands` era false, distinto del principal; no se copió al principal. |
| `g6-sb-test-261116-axl01` en `rg-g6-sb-pilot-261116` | Piloto antiguo; ninguna app principal lo referenciaba. | `g6.price-audit.from-pricing`: 2 DLQ; 0 activos. | Piloto se retiró después de verificar el archivo. |

La copia está en el Storage Account `g6h5backchile261128`, contenedor privado `g6-h5-backups`, prefijo `servicebus/`. Incluye descripción de namespaces, cada cola, reglas de autorización, role assignments originales, recursos/alertas de los grupos y captura individual de mensajes activos/DLQ. El manifiesto de integridad SHA-256 es `c2f30d3d1ed690a7c09ef865fc6a8ce3fa216e4865e563b4fd42225d0ceb2417`; tamaño y SHA-256 se verificaron descargando de vuelta cada blob y comparando con el archivo fuente antes de borrar los namespaces. El almacenamiento no es público; firewall con denegación por defecto, excepción Azure Services y acceso de APIM por su identidad administrada. Se agregó `Storage Blob Data Contributor` a esa identidad para las operaciones respaldadas. La IP temporal de la estación se retiró del firewall al finalizar la carga.

**Mensajes:** Azure Service Bus Peek no elimina ni cambia el estado de mensajes; se preservaron body y propiedades examinables durante la captura. El respaldo no captura mensajes que se publiquen después del punto de lectura ni contenido de transacciones/estado de lock no expuesto por Peek. Conserva el manifiesto y payloads como copia de evidencia, no como restauración automática a colas activas.

### Identidades y dependencia

Se conservan las 9 user-assigned managed identities históricas de `rg-g6-sb-h5-int-fork` y las 3 identidades del grupo piloto, además de las identidades principales. Las apps principales y sus grants en el namespace principal se mantienen. Los grants al namespace eliminado desaparecieron con el recurso. No hay dependencia runtime activa observada de las apps principales hacia identidades o namespaces antiguos; siguen existiendo referencias históricas en pruebas/documentos de integración y debe evitarse reutilizarlas en nuevos despliegues. No borrar identidades antiguas hasta comprobar repositorios/pipelines externos y respaldar su inventario de principal IDs/role assignments.

## Gateway directo y retiro de APIM

La restricción `57.156.40.55/32` fue retirada y el Gateway quedó con ingress HTTPS público. `GATEWAY_CORS_ALLOWED_ORIGINS` se configuró para el frontend autorizado; JWT G7, roles, scopes, correlación y configuración existente se conservaron. Los ocho microservicios continúan con ingress interno.

El frontend de producción READY en el commit `02ada63217bfd448c7be621fbadfa6e48a325f64` enruta `/api/v1/*` directamente al Gateway ACA. El checkout local inspeccionado era de otro commit; no se modificó ni redesplegó el frontend.

APIM se eliminó tras el respaldo declarativo y nativo. La guía de restauración está en [`AZURE_APIM_CHILE_RESTORE_2026-11-29.md`](AZURE_APIM_CHILE_RESTORE_2026-11-29.md), y el resultado en [`RETIRADA_APIM_CHILE_2026-11-29.md`](RETIRADA_APIM_CHILE_2026-11-29.md). Las pruebas runtime no se ejecutaron porque las nueve Container Apps permanecen apagadas; queda pendiente validar rutas, autenticación, CORS e integraciones al próximo encendido controlado.
## Apps, revisiones y reactivación

| App | latestReadyRevision verificada | Modo |
|---|---|---|
| `api-gateway` | `api-gateway--0000006` | Multiple |
| `bulk-svc` | `bulk-svc--0000003` | Single |
| `catalog-svc` | `catalog-svc--0000005` | Single |
| `combos-svc` | `combos-svc--0000004` | Single |
| `inventory-svc` | `inventory-svc--0000003` | Single |
| `price-audit-svc` | `price-audit-svc--0000002` | Multiple |
| `pricing-svc` | `pricing-svc--0000009` | Single |
| `promotions-svc` | `promotions-svc--0000008` | Single |
| `taxonomy-svc` | `taxonomy-svc--0000006` | Single |

Estas revisiones estaban Healthy al verificar su estado y tenían la misma configuración de contenedor/imagen que la última revisión enrutada/lista. Al escalar a mínimo 1 ACA puede crear una nueva revisión que solo refleje el cambio de escala; el script comprueba `latestReadyRevisionName` antes de continuar y falla cerrado si la revisión esperada cambió. No elimina ni modifica revisiones, imágenes o secretos.

Scripts Azure CLI reproducibles:

- [Apagar las 9 apps](../scripts/azure-h5-chile/stop-9-apps.ps1): establece mínimo 0/máximo 1, conserva tráfico, espera cero revisiones activas/réplicas.
- [Reactivar las 9 apps](../scripts/azure-h5-chile/start-9-apps.ps1): valida las 19 colas, revisiones esperadas, arranca servicios antes del Gateway, ajusta tráfico de las apps Multiple al nuevo latest, deja `g5-h5=0` y comprueba Healthy/replicas.

Ejecutar desde PowerShell con Azure CLI autenticado y permiso sobre la suscripción:

```powershell
./scripts/azure-h5-chile/start-9-apps.ps1
./scripts/azure-h5-chile/stop-9-apps.ps1
```

El apagado puede dejar el estado `active` de una revisión mientras está en scale-to-zero según el comportamiento de ACA; el script verifica además que el número de réplicas sea cero. No usar `maxReplicas=0`: Azure lo rechaza. APIM fue eliminado y el Gateway quedó preparado para acceso HTTPS directo. Las pruebas HTTP de llamadas externas quedan pendientes hasta una futura reactivación controlada de las nueve Container Apps; no requieren mantener APIM.

## Recursos de Chile preservados y costo residual

| Componente | Estado/decisión | Cargo que puede continuar |
|---|---|---|
| 9 ACA Consumption apps | Scale-to-zero, configuración/revisiones/secretos/ingress retenidos | Sin cargo de consumo de CPU/memoria con cero réplicas; pueden quedar cargos por solicitudes/telemetría/logs. ACA documenta que cero réplicas no incurre en consumo de recursos ([billing](https://learn.microsoft.com/azure/container-apps/billing)). |
| APIM Developer | Eliminado y ausencia verificada | Sin cargo recurrente de APIM desde su eliminación; restore/recreación futura tendría cargos. |
| Service Bus Basic principal | Active; 19 colas | Cobro por operaciones/mensajes; los permisos/colas no deben borrarse. La tarifa vigente depende de región, operaciones y moneda ([pricing](https://azure.microsoft.com/en-us/pricing/details/service-bus/)). |
| Storage backups Standard LRS | Private, mantiene snapshots | Capacidad almacenada, operaciones y transferencia. Mantenerlo hasta definir retención/recuperación; no borrar la única copia. |
| Log Analytics `law-g6-apim-chile` | Conservado, retención 30 días | Ingesta y retención facturable según volumen/tier; App Insights workspace-based usa ese workspace. |
| Container Apps Environment `env-g6-phase1-chile` | Conservado | Consumo de apps cero; logs/otros componentes subyacentes según uso/plan. |
| VM `rg-g6-productos-azure`, disco y Public IP | Conservados por dependencia de red/backup | VM deallocated evita compute, pero disco y Public IP Standard pueden facturar. |
| VNet, NSG, subred, managed identities, alert rules | Conservados | VNet/NSG/identidades/reglas ordinarias no suelen tener tarifa propia; Public IP, logs/action receivers y servicios asociados sí pueden facturar. |

No se obtuvo detalle de costos/Cost Management export ni un precio contractual, por lo que no se reportan importes. Revisar Cost Analysis por ResourceId y medidores de facturación antes del cierre final; disco/IP, Log Analytics y storage son los focos residuales claros; APIM ya no genera costos tras su eliminación.

## GitHub y despliegues

Se conservaron `azure-h5`, `azure-h5-chile` y `azure-h5-pilot-234`, sus secrets/variables y workflows. `AZURE_CHILE_DEPLOY_ENABLED=false`; los despliegues son manuales (workflow_dispatch). No se modificaron secrets ni variables. Hay URLs viejas de smoke test Brasil en `azure-h5`, pero el cambio backend PR #326 elimina Brasil como target seleccionable, preserva el gate Chile e impide que deploy/resolver acepten Brasil. El workflow publicado no cambia hasta merge de ese Draft; no habilitar el gate sin actualizar el workflow.

## Brasil y lista de eliminación

| Elemento | Estado | Acción |
|---|---|---|
| `env-g6-h5-int` | No existe | Verificado ausente. |
| Recursos en `brazilsouth` | Ninguno en la suscripción Azure CLI accesible | Verificado con `az resource list`; confirmar en otros tenants si existen. |
| `g6-sb-h5-int-32cdqgbnlk7ow` y cuatro alertas | Eliminados | Backup con integridad verificada; ya no quedan namespaces/alertas en los dos grupos antiguos. |
| `g6-sb-test-261116-axl01` y alertas piloto | Eliminados | Backup con integridad verificada. |
| Storage de respaldo APIM | Conservado privado | Contiene copias verificadas; conservar hasta terminar la retención aprobada. |
| Identidades H5 de integración/piloto | Conservadas | Verificar consumidores/pipelines ajenos y respaldar IDs/permisos antes de borrar. |
| APIM `apim-g6-productos-chile` | Eliminado | Ausente verificado; restaurable desde el respaldo documentado. |

No hay más recursos brasileños que eliminar en el ámbito de la única suscripción visible. El inventario no autoriza borrar ningún recurso adicional sin revisar ResourceId, tags y dependencias compartidas.

## Comprobaciones reproducibles y límites

Comandos Azure CLI clave usados:

```powershell
az account list --all -o table
az resource list --query "[?location=='brazilsouth']" -o table
az containerapp list -g rg-g6-aca-chile -o table
az containerapp revision list -g rg-g6-aca-chile -n api-gateway --all -o json
az servicebus namespace list -o table
az servicebus queue list -g rg-g6-aca-chile --namespace-name g6-sb-h5-chile-261127 -o table
az resource list -g rg-g6-aca-chile -o json | ConvertFrom-Json | Where-Object { $_.type -eq 'Microsoft.ApiManagement/service' }  # debe devolver vacío
```

Las consultas finales confirman el namespace principal Active con 19 colas, 9 apps configuradas en min0/max1, Brasil vacío, APIM eliminado y los recursos antiguos de SB ausentes. No se encendieron apps; por lo tanto quedan pendientes las pruebas runtime de rutas, JWT G7 positivo/negativo, CORS, Supabase y conectividad Gateway→servicios. Estado final: APIM eliminado, Gateway directo; las nueve Container Apps apagadas (0 revisiones activas y 0 réplicas). **PASS documental; validación runtime pendiente.** La limpieza Brasil, consolidación SB y retiro APIM constan como operaciones terminadas. Las pruebas HTTP e integración se difieren hasta el siguiente encendido autorizado; las nueve apps permanecen en cero réplicas.
