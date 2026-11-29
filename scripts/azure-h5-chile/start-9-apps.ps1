[CmdletBinding()]
param(
    [string]$SubscriptionId = 'fef42188-accd-4470-ae88-78f583eb4906',
    [string]$ResourceGroup = 'rg-g6-aca-chile',
    [int]$TimeoutMinutes = 20
)
$ErrorActionPreference = 'Stop'
$apps = @('bulk-svc','price-audit-svc','inventory-svc','taxonomy-svc','promotions-svc','catalog-svc','pricing-svc','combos-svc','api-gateway')
az account set --subscription $SubscriptionId
if ($LASTEXITCODE -ne 0) { throw 'No se pudo seleccionar la suscripción.' }
$queues = @(az servicebus queue list -g $ResourceGroup --namespace-name g6-sb-h5-chile-261127 -o json | ConvertFrom-Json)
if ($LASTEXITCODE -ne 0 -or $queues.Count -ne 19) { throw "Service Bus principal no está disponible con 19 colas (detectadas: $($queues.Count))." }

# Falla cerrado si la última configuración lista para usar cambió desde esta auditoría.
$expectedImages = @{
  'api-gateway'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/api-gateway@sha256:50409c86bb51c978d20696d59e59c5a7f30f14a0fa58d31d2790167912760e69','caddy:2.11.6-alpine@sha256:d44355d3c2149dc580ce2cac735955d1c08d3d00882c30489c241aa51a5c10d9')
  'bulk-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/bulk-svc@sha256:3572edb36bb01946bd6709e741c0a255f0d5e159421aa20c81281fa287c93579')
  'catalog-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/catalog-svc@sha256:3250d6443be9c5038339c1508c000f7ece6c437b1b2d4536997966de50198159')
  'combos-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/combos-svc@sha256:db0bad63029a46f481f09269a44daf88cc777ac178f1c16279635837bb6178c8')
  'inventory-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/inventory-svc@sha256:a9658652e04c96048a882ef7d788f663f6b21406e43df5b12608caa69b5d28c4')
  'price-audit-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/price-audit-svc@sha256:e7bbdbad042c17f7757787aa42bbc1767e33dd5b02dd8a2d9c998e8b049ebfcf')
  'pricing-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/pricing-svc@sha256:71c5d4953305ac8bc23c011c57a34b58ad0b0eec64584d349489d4eca207ef83')
  'promotions-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/promotions-svc@sha256:7262ffb663524e1959fd36486bae49ab5e4bcf187a469fa0d057accbc7a4b665')
  'taxonomy-svc'=@('ghcr.io/taller-sw-web/g6-productos-ofertas-backend/taxonomy-svc@sha256:9985b160c275137efe427a2e1a6fee8089f17ae011f4f3bc9c1655b3da544ca3')
}
$gatewayState = az containerapp show -g $ResourceGroup -n api-gateway -o json | ConvertFrom-Json
$ipRestrictions = @($gatewayState.properties.configuration.ingress.ipSecurityRestrictions | Where-Object { $null -ne $_ })
if ($gatewayState.properties.configuration.ingress.external -ne $true -or $gatewayState.properties.configuration.ingress.allowInsecure -ne $false -or $ipRestrictions.Count -gt 0) {
    throw 'Gateway no tiene el ingress público HTTPS esperado o conserva restricciones IP.'
}
if (-not (@($gatewayState.properties.template.containers[0].env | Where-Object { $_.name -eq 'GATEWAY_CORS_ALLOWED_ORIGINS' }).value -contains 'https://g6-productos-ofertas.vercel.app')) {
    throw 'La revisión de Gateway no incluye el CORS del frontend aprobado.'
}
foreach ($app in $apps) {
    $state = az containerapp show -g $ResourceGroup -n $app -o json | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw "No se pudo leer $app" }
    $revisionName = $state.properties.latestReadyRevisionName
    $revision = az containerapp revision show -g $ResourceGroup -n $app --revision $revisionName -o json | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw "No se pudo inspeccionar $revisionName" }
    $actualImages = @($revision.properties.template.containers | ForEach-Object { $_.image } | Sort-Object)
    $wantedImages = @($expectedImages[$app] | Sort-Object)
    if (($actualImages -join "`n") -ne ($wantedImages -join "`n")) {
        throw "$app cambió sus digests de imagen; revisa el despliegue antes de reactivar."
    }
    if ($app -eq 'api-gateway') {
        # En la auditoría, latestReadyRevisionName resolvía api-gateway--0000006.
        # Se consulta dinámicamente para admitir futuras revisiones solo de escala.
        $readyCors = @($revision.properties.template.containers[0].env | Where-Object { $_.name -eq 'GATEWAY_CORS_ALLOWED_ORIGINS' }).value
        if ($revisionName -ne 'api-gateway--0000006' -and -not $readyCors) {
            throw "La nueva revisión lista de Gateway ($revisionName) no contiene CORS aprobado."
        }
        if (-not ($readyCors -contains 'https://g6-productos-ofertas.vercel.app')) {
            throw "La revisión lista de Gateway ($revisionName) no conserva el CORS aprobado."
        }
    }
    if ($app -ne 'api-gateway' -and $state.properties.configuration.ingress.external -ne $false) {
        throw "$app dejó de tener ingress interno; no se reactivará con exposición pública."
    }
}

# Reactiva primero microservicios y deja Gateway al final. ACA puede crear otra revisión al cambiar el escalado;
# por eso se identifica y valida la revisión efectiva después de minReplicas=1.
foreach ($app in @('bulk-svc','price-audit-svc','inventory-svc','taxonomy-svc','promotions-svc','catalog-svc','pricing-svc','combos-svc','api-gateway')) {
    $before = az containerapp show -g $ResourceGroup -n $app -o json | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw "No se pudo leer configuración de $app" }
    $readyBefore = $before.properties.latestReadyRevisionName
    if (-not $readyBefore) { throw "$app no tiene latestReadyRevisionName antes de escalar." }

    az containerapp revision activate -g $ResourceGroup -n $app --revision $readyBefore -o none
    if ($LASTEXITCODE -ne 0) { throw "No se pudo activar $readyBefore" }
    az containerapp update -g $ResourceGroup -n $app --min-replicas 1 --max-replicas 1 -o none
    if ($LASTEXITCODE -ne 0) { throw "No se pudo fijar mínimo 1 para $app" }

    $after = az containerapp show -g $ResourceGroup -n $app -o json | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw "No se pudo volver a leer $app luego del escalado" }
    $effectiveRevision = $after.properties.latestRevisionName
    if (-not $effectiveRevision) { throw "$app no reporta latestRevisionName luego del escalado." }
    $revision = az containerapp revision show -g $ResourceGroup -n $app --revision $effectiveRevision -o json | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw "No se pudo inspeccionar la revisión efectiva $effectiveRevision de $app" }
    if ($revision.properties.active -ne $true) {
        az containerapp revision activate -g $ResourceGroup -n $app --revision $effectiveRevision -o none
        if ($LASTEXITCODE -ne 0) { throw "No se pudo activar revisión efectiva $effectiveRevision de $app" }
        $revision = az containerapp revision show -g $ResourceGroup -n $app --revision $effectiveRevision -o json | ConvertFrom-Json
        if ($LASTEXITCODE -ne 0 -or $revision.properties.active -ne $true) { throw "La revisión efectiva $effectiveRevision de $app no está activa." }
    }

    $actualImages = @($revision.properties.template.containers | ForEach-Object { $_.image } | Sort-Object)
    $wantedImages = @($expectedImages[$app] | Sort-Object)
    if (($actualImages -join "`n") -ne ($wantedImages -join "`n")) {
        throw "La revisión efectiva $effectiveRevision de $app tiene imágenes distintas a las auditadas. No se reasignará tráfico."
    }
    if ($app -eq 'api-gateway') {
        $effectiveCors = @($revision.properties.template.containers[0].env | Where-Object { $_.name -eq 'GATEWAY_CORS_ALLOWED_ORIGINS' }).value
        if (-not ($effectiveCors -contains 'https://g6-productos-ofertas.vercel.app')) {
            throw "La revisión efectiva de Gateway ($effectiveRevision) no contiene CORS aprobado."
        }
        if ($effectiveRevision -eq 'api-gateway--0000006' -and -not $effectiveCors) {
            throw 'api-gateway--0000006 debe conservar GATEWAY_CORS_ALLOWED_ORIGINS.'
        }
    }
    if ($app -ne 'api-gateway' -and $after.properties.configuration.ingress.external -ne $false) {
        throw "$app dejó de tener ingress interno; no se reactivará con exposición pública."
    }

    if ($after.properties.activeRevisionsMode -eq 'Multiple') {
        $latest = $after.properties.latestRevisionName
        $labelArgs = @()
        if ($app -eq 'api-gateway') { $labelArgs = @('--label-weight','g5-h5=0') }
        az containerapp ingress traffic set -g $ResourceGroup -n $app --revision-weight "$latest=100" @labelArgs -o none
        if ($LASTEXITCODE -ne 0) { throw "No se pudo asignar tráfico al 100% a $latest de $app" }
        $trafficState = az containerapp show -g $ResourceGroup -n $app -o json | ConvertFrom-Json
        if ($LASTEXITCODE -ne 0) { throw "No se pudo comprobar tráfico en $app" }
        $targetWeight = @($trafficState.properties.configuration.ingress.traffic | Where-Object { $_.revisionName -eq $latest } | Measure-Object -Property weight -Sum).Sum
        if ([int]$targetWeight -ne 100) { throw "La revisión efectiva $latest de $app no recibió 100% del tráfico." }
    }
}
$deadline = (Get-Date).AddMinutes($TimeoutMinutes)
do {
    $healthy = $true
    foreach ($app in $apps) {
        $state = az containerapp show -g $ResourceGroup -n $app -o json | ConvertFrom-Json
        $rev = $state.properties.latestRevisionName
        $detail = az containerapp revision show -g $ResourceGroup -n $app --revision $rev -o json | ConvertFrom-Json
        if ($LASTEXITCODE -ne 0 -or $detail.properties.healthState -ne 'Healthy' -or [int]$detail.properties.replicas -lt 1) { $healthy = $false }
    }
    if ($healthy) { break }
    Start-Sleep -Seconds 15
} while ((Get-Date) -lt $deadline)
if (-not $healthy) { throw 'Timeout: alguna revisión no quedó Healthy con réplica.' }
Write-Host 'Verificado: 9 apps Healthy y al menos una réplica.'
Write-Warning 'El frontend de producción verificado (commit 02ada63217bfd448c7be621fbadfa6e48a325f64) enruta /api/v1 al Gateway ACA; este script no consulta Vercel ni ejecuta solicitudes HTTP.'
