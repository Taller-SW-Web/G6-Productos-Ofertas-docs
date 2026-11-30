[CmdletBinding()]
param(
    [string]$SubscriptionId = 'fef42188-accd-4470-ae88-78f583eb4906',
    [string]$ResourceGroup = 'rg-g6-aca-chile',
    [int]$TimeoutMinutes = 15
)
$ErrorActionPreference = 'Stop'
$apps = @('bulk-svc','price-audit-svc','inventory-svc','taxonomy-svc','promotions-svc','catalog-svc','pricing-svc','combos-svc','api-gateway')
az account set --subscription $SubscriptionId
if ($LASTEXITCODE -ne 0) { throw 'No se pudo seleccionar la suscripción.' }
foreach ($app in $apps) {
    Write-Host "Escalando a cero: $app"
    az containerapp update -g $ResourceGroup -n $app --min-replicas 0 --max-replicas 1 -o none
    if ($LASTEXITCODE -ne 0) { throw "Falló scale-to-zero de $app" }
}
$deadline = (Get-Date).AddMinutes($TimeoutMinutes)
do {
    $allStopped = $true
    foreach ($app in $apps) {
        $revs = @(az containerapp revision list -g $ResourceGroup -n $app --all -o json | ConvertFrom-Json)
        if ($LASTEXITCODE -ne 0) { throw "No se pudieron consultar revisiones de $app" }
        $active = @($revs | Where-Object { $_.properties.active -eq $true })
        $replicas = ($active | ForEach-Object { [int]$_.properties.replicas } | Measure-Object -Sum).Sum
        if ($null -eq $replicas) { $replicas = 0 }
        if ($replicas -gt 0) { $allStopped = $false }
    }
    if ($allStopped) { break }
    Start-Sleep -Seconds 15
} while ((Get-Date) -lt $deadline)
if (-not $allStopped) { throw 'Timeout: todavía hay revisiones activas o réplicas.' }
foreach ($app in $apps) {
    $revs = @(az containerapp revision list -g $ResourceGroup -n $app --all -o json | ConvertFrom-Json)
    foreach ($revision in @($revs | Where-Object { $_.properties.active -eq $true })) {
        az containerapp revision deactivate -g $ResourceGroup -n $app --revision $revision.name -o none
        if ($LASTEXITCODE -ne 0) { throw "No se pudo desactivar $($revision.name)" }
    }
}
$allStopped = $true
foreach ($app in $apps) {
    $revs = @(az containerapp revision list -g $ResourceGroup -n $app --all -o json | ConvertFrom-Json)
    $active = @($revs | Where-Object { $_.properties.active -eq $true })
    $replicas = ($active | ForEach-Object { [int]$_.properties.replicas } | Measure-Object -Sum).Sum
    if ($null -eq $replicas) { $replicas = 0 }
    if ($active.Count -gt 0 -or $replicas -gt 0) { $allStopped = $false }
}
if (-not $allStopped) { throw 'Quedó alguna revisión activa después del apagado.' }
Write-Host 'Verificado: 9 apps, 0 revisiones activas, 0 réplicas.'
Write-Warning 'Azure Container Apps exige maxReplicas >= 1; el apagado se logra con minReplicas=0 y cero revisiones/réplicas activas.'
