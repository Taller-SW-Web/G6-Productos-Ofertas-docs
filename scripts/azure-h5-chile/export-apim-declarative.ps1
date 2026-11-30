[CmdletBinding()]
param(
    [string]$SubscriptionId = 'fef42188-accd-4470-ae88-78f583eb4906',
    [string]$ResourceGroup = 'rg-g6-aca-chile',
    [string]$ServiceName = 'apim-g6-productos-chile',
    [string]$OutputDirectory = (Join-Path $env:TEMP 'g6-apim-declarative')
)
$ErrorActionPreference = 'Stop'
$apiVersion = '2024-05-01'
az account set --subscription $SubscriptionId
if ($LASTEXITCODE -ne 0) { throw 'No se pudo seleccionar la suscripción Azure.' }
$token = (az account get-access-token --resource 'https://management.azure.com/' -o json | ConvertFrom-Json).accessToken
$base = "https://management.azure.com/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.ApiManagement/service/$ServiceName"
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Save-Json([string]$Path, $Value) {
    $json = ConvertTo-Json -InputObject $Value -Depth 100
    [System.IO.File]::WriteAllText($Path, $json + "`n", $utf8)
}
function Get-Arm([string]$Url, [switch]$Optional) {
    $script:token = (az account get-access-token --resource 'https://management.azure.com/' -o json | ConvertFrom-Json).accessToken
    $response = Invoke-WebRequest -Method Get -Uri $Url -Headers @{ Authorization = "Bearer $script:token"; Accept = 'application/json' } -SkipHttpErrorCheck
    if ($response.StatusCode -eq 404 -and $Optional) { return $null }
    if ($response.StatusCode -lt 200 -or $response.StatusCode -ge 300) { throw "ARM GET $Url devolvió HTTP $($response.StatusCode)." }
    if (-not $response.Content) { return $null }
    return ($response.Content | ConvertFrom-Json)
}
function Get-Collection([string]$Path) {
    $all = [System.Collections.Generic.List[object]]::new()
    $url = "$base/$Path`?api-version=$apiVersion"
    while ($url) {
        $page = Get-Arm $url
        foreach ($item in @($page.value)) { $all.Add($item) }
        $url = $page.nextLink
    }
    return $all.ToArray()
}
function Save-Policy([string]$Path, [string]$FileBase, [System.Collections.Generic.List[object]]$Records, [System.Collections.Generic.List[object]]$TemplateResources) {
    $url = "$base/$Path`?api-version=$apiVersion"
    $policy = Get-Arm $url -Optional
    if ($null -eq $policy) { return }
    $file = Join-Path $OutputDirectory "policies/$FileBase.xml"
    [System.IO.File]::WriteAllText($file, [string]$policy.properties.value, $utf8)
    $Records.Add([pscustomobject]@{ scope = $Path; file = "policies/$FileBase.xml"; sha256 = (Get-FileHash -Algorithm SHA256 $file).Hash; bytes = (Get-Item $file).Length })
    $TemplateResources.Add($policy)
}
New-Item -ItemType Directory -Force -Path $OutputDirectory,(Join-Path $OutputDirectory 'apis'),(Join-Path $OutputDirectory 'policies') | Out-Null
$resourceCollections = @('apis','products','backends','namedValues','groups','subscriptions','authorizationServers','identityProviders','loggers','diagnostics','certificates','policyFragments','gateways','apiVersionSets','tags')
$collections = @{}
foreach ($name in $resourceCollections) {
    try {
        $items = @(Get-Collection $name)
        $collections[$name] = $items
        Save-Json (Join-Path $OutputDirectory "$name.json") $items
    } catch {
        $collections[$name] = @()
        Save-Json (Join-Path $OutputDirectory "$name.UNAVAILABLE.json") ([pscustomobject]@{ collection = $name; error = $_.Exception.Message })
    }
}
$service = Get-Arm "$base`?api-version=$apiVersion"
Save-Json (Join-Path $OutputDirectory 'service.json') $service
$apiOperations = [System.Collections.Generic.List[object]]::new()
$templateResources = [System.Collections.Generic.List[object]]::new()
$policyRecords = [System.Collections.Generic.List[object]]::new()
foreach ($api in $collections.apis) {
    $apiId = [uri]::EscapeDataString([string]$api.name)
    $apiFolderName = ([string]$api.name -replace '[^A-Za-z0-9._-]','_')
    $apiFolder = Join-Path $OutputDirectory "apis/$apiFolderName"
    New-Item -ItemType Directory -Force -Path $apiFolder | Out-Null
    Save-Json (Join-Path $apiFolder 'api.json') $api
    $ops = @(Get-Collection "apis/$apiId/operations")
    Save-Json (Join-Path $apiFolder 'operations.json') $ops
    foreach ($op in $ops) { $apiOperations.Add([pscustomobject]@{ api = $api.name; operation = $op }) }
    $format = 'openapi%2Bjson-link'
    $export = Get-Arm "$base/apis/$apiId`?format=$format&export=true&api-version=$apiVersion"
    if (-not $export.properties.value.link) { throw "Export OpenAPI ausente para API $($api.name)." }
    $specResponse = Invoke-WebRequest -Uri $export.properties.value.link -Method Get
    [System.IO.File]::WriteAllText((Join-Path $apiFolder 'openapi.json'), $specResponse.Content, $utf8)
    Save-Policy "apis/$apiId/policies/policy" "$apiFolderName-api" $policyRecords $templateResources
    foreach ($op in $ops) {
        $opId = [uri]::EscapeDataString([string]$op.name)
        Save-Policy "apis/$apiId/operations/$opId/policies/policy" "$apiFolderName-operation-$($op.name -replace '[^A-Za-z0-9._-]','_')" $policyRecords $templateResources
    }
}
foreach ($product in $collections.products) {
    $productId = [uri]::EscapeDataString([string]$product.name)
    $links = @(Get-Collection "products/$productId/apis")
    Save-Json (Join-Path $OutputDirectory "product-$($product.name)-apis.json") $links
    Save-Policy "products/$productId/policies/policy" "product-$($product.name)" $policyRecords $templateResources
}
Save-Policy 'policies/policy' 'global' $policyRecords $templateResources
Save-Json (Join-Path $OutputDirectory 'operations.json') $apiOperations.ToArray()
Save-Json (Join-Path $OutputDirectory 'policies-manifest.json') $policyRecords.ToArray()

# Complete point-in-time ARM resource tree. Values that Azure marks secret, and credentials/keys,
# are replaced by explicit reconfiguration markers; no credentials are written to Git or this bundle.
$allResources = [System.Collections.Generic.List[object]]::new()
$allResources.Add($service)
foreach ($collection in $resourceCollections) { foreach ($item in $collections[$collection]) { $allResources.Add($item) } }
foreach ($pair in $apiOperations) { $allResources.Add($pair.operation) }
foreach ($r in $templateResources) { $allResources.Add($r) }
foreach ($product in $collections.products) {
    $productId = [uri]::EscapeDataString([string]$product.name)
    foreach ($link in @(Get-Collection "products/$productId/apis")) { $allResources.Add($link) }
}
$armResources = [System.Collections.Generic.List[object]]::new()
$secureNames = [System.Collections.Generic.List[string]]::new()
foreach ($r in $allResources) {
    if (-not $r.id -or -not $r.type) { continue }
    $providerPath = ([string]$r.id -split '/providers/Microsoft.ApiManagement/',2)[1]
    if (-not $providerPath) { continue }
    $segments = @($providerPath -split '/')
    $types = @(); $names = @()
    for ($i=0; $i -lt $segments.Count; $i+=2) { $types += $segments[$i]; if ($i+1 -lt $segments.Count) { $names += $segments[$i+1] } }
    $resourceType = 'Microsoft.ApiManagement/' + ($types -join '/')
    $resourceName = $names -join '/'
    $props = $r.properties
    if ($null -eq $props) { $props = @{} }
    $safeProps = [ordered]@{}
    foreach ($p in $props.PSObject.Properties) {
        if ($p.Name -in @('provisioningState','createdAtUtc','updatedAtUtc','etag','resourceState')) { continue }
        if ($p.Name -eq 'credentials') { $safeProps[$p.Name] = '[RECONFIGURE_CREDENTIALS]'; continue }
        if ($p.Name -match '(?i)^(primaryKey|secondaryKey|clientSecret|password|connectionString|certificatePassword|accessToken|refreshToken)$') { $safeProps[$p.Name] = '[RECONFIGURE_SECRET]'; continue }
        if ($p.Name -eq 'value' -and $props.secret -eq $true) {
            $paramName = 'secret_' + ($r.name -replace '[^A-Za-z0-9_]','_')
            $secureNames.Add($paramName)
            $safeProps[$p.Name] = "[parameters('$paramName')]"
            continue
        }
        $safeProps[$p.Name] = $p.Value
    }
    if ($resourceType -eq 'Microsoft.ApiManagement/service/namedValues' -and $props.secret -eq $true -and -not $safeProps.Contains('value')) {
        $paramName = 'secret_' + ($r.name -replace '[^A-Za-z0-9_]','_')
        $secureNames.Add($paramName)
        $safeProps.value = "[parameters('$paramName')]"
    }
    if ($resourceType -eq 'Microsoft.ApiManagement/service/apis') {
        $apiLeaf = ($resourceName -split '/')[-1]
        $apiFolderName = ($apiLeaf -replace '[^A-Za-z0-9._-]','_')
        $openApiPath = Join-Path $OutputDirectory "apis/$apiFolderName/openapi.json"
        if (-not (Test-Path $openApiPath)) { throw "No existe OpenAPI exportado para $apiLeaf." }
        $safeProps.format = 'openapi+json'
        $safeProps.value = [System.IO.File]::ReadAllText($openApiPath)
    }
    $resource = [ordered]@{ type = $resourceType; apiVersion = $apiVersion; name = $resourceName; properties = $safeProps }
    if ($resourceType -eq 'Microsoft.ApiManagement/service') { $resource.location = 'chilecentral'; $resource.sku = $service.sku; $resource.identity = @{ type = 'SystemAssigned' } }
    if ($resourceType -ne 'Microsoft.ApiManagement/service') {
        $resourceTypeParts = @($resourceType.Substring('Microsoft.ApiManagement/'.Length) -split '/')
        $resourceNameParts = @($resourceName -split '/')
        if ($resourceTypeParts.Count -gt 1) {
            $parentType = 'Microsoft.ApiManagement/' + ($resourceTypeParts[0..($resourceTypeParts.Count-2)] -join '/')
            $parentNameParts = @($resourceNameParts[0..($resourceNameParts.Count-2)])
            $parentArgs = ($parentNameParts | ForEach-Object { "'$_'" }) -join ', '
            $resource.dependsOn = @("[resourceId('$parentType', $parentArgs)]")
        }
        if ($resourceType -eq 'Microsoft.ApiManagement/service/products/apis' -and $resourceNameParts.Count -ge 3) {
            $resource.dependsOn += "[resourceId('Microsoft.ApiManagement/service/apis', '$($resourceNameParts[0])', '$($resourceNameParts[2])')]"
        }
    }
    $armResources.Add($resource)
}
$parameters = [ordered]@{ apimName = @{ type='string'; defaultValue=$ServiceName }; publisherEmail = @{ type='string'; defaultValue=[string]$service.properties.publisherEmail }; apimSubnetResourceId = @{ type='string'; defaultValue=[string]$service.properties.virtualNetworkConfiguration.subnetResourceId } }
foreach ($name in ($secureNames | Select-Object -Unique)) { $parameters[$name] = @{ type='secureString' } }
$template = [ordered]@{ '$schema'='https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#'; contentVersion='1.0.0.0'; parameters=$parameters; resources=$armResources.ToArray() }
Save-Json (Join-Path $OutputDirectory 'apim-restore-template.json') $template
$splitGroups = [ordered]@{
    'apim-base-template.json' = @($template.resources | Where-Object { $_.type -eq 'Microsoft.ApiManagement/service' })
    'apim-api-definitions-template.json' = @($template.resources | Where-Object { $_.type -eq 'Microsoft.ApiManagement/service/apis' })
    'apim-api-operations-template.json' = @($template.resources | Where-Object { $_.type -eq 'Microsoft.ApiManagement/service/apis/operations' })
    'apim-policies-template.json' = @($template.resources | Where-Object { $_.type -match '/policies$' })
    'apim-products-and-shared-config-template.json' = @($template.resources | Where-Object { $_.type -ne 'Microsoft.ApiManagement/service' -and $_.type -notin @('Microsoft.ApiManagement/service/apis','Microsoft.ApiManagement/service/apis/operations') -and $_.type -notmatch '/policies$' -and $_.type -ne 'Microsoft.ApiManagement/service/subscriptions' })
}
foreach ($entry in $splitGroups.GetEnumerator()) {
    $resources = @($entry.Value)
    foreach ($resource in $resources) {
        if (-not $resource.Contains('dependsOn')) { continue }
        $dependencies = @($resource.dependsOn)
        if ($entry.Key -in @('apim-api-operations-template.json','apim-policies-template.json')) { $dependencies = @() }
        elseif ($entry.Key -in @('apim-base-template.json','apim-api-definitions-template.json')) { $dependencies = @($dependencies | Where-Object { $_ -notmatch "Microsoft.ApiManagement/service'" }) }
        elseif ($resource.type -eq 'Microsoft.ApiManagement/service/products/apis') { $dependencies = @($dependencies | Where-Object { $_ -match 'service/products' }) }
        else { $dependencies = @($dependencies | Where-Object { $_ -notmatch "Microsoft.ApiManagement/service'" }) }
        if ($dependencies.Count) { $resource.dependsOn = $dependencies } else { $resource.Remove('dependsOn') }
    }
    $resourceJson = ConvertTo-Json -InputObject $resources -Depth 100
    $parametersForSplit = [ordered]@{}
    foreach ($name in $parameters.Keys) {
        if ($name -notlike 'secret_*' -or $resourceJson.Contains("[parameters('$name')]") ) { $parametersForSplit[$name] = $parameters[$name] }
    }
    $splitTemplate = [ordered]@{ '$schema'='https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#'; contentVersion='1.0.0.0'; parameters=$parametersForSplit; resources=$resources }
    Save-Json (Join-Path $OutputDirectory $entry.Key) $splitTemplate
}
$splitScript = Join-Path $PSScriptRoot 'split-apim-arm.ps1'
if (-not (Test-Path $splitScript)) { throw 'No se encuentra split-apim-arm.ps1 para generar plantillas pequeñas.' }
& $splitScript -Directory $OutputDirectory
foreach ($obsoleteName in @('apim-api-definitions-template.json','apim-api-operations-template.json','apim-policies-template.json')) {
    $obsoletePath = Join-Path $OutputDirectory $obsoleteName
    if (Test-Path -LiteralPath $obsoletePath) { Remove-Item -LiteralPath $obsoletePath -Force }
}
Copy-Item -LiteralPath $MyInvocation.MyCommand.Path -Destination (Join-Path $OutputDirectory 'export-apim-declarative.ps1') -Force
Copy-Item -LiteralPath $splitScript -Destination (Join-Path $OutputDirectory 'split-apim-arm.ps1') -Force
$manifest = [ordered]@{ createdUtc=(Get-Date).ToUniversalTime().ToString('o'); subscriptionId=$SubscriptionId; resourceGroup=$ResourceGroup; service=$ServiceName; apiCount=$collections.apis.Count; operationCount=$apiOperations.Count; productCount=$collections.products.Count; backendCount=$collections.backends.Count; namedValueCount=$collections.namedValues.Count; policyCount=$policyRecords.Count; secretParameters=@($secureNames|Select-Object -Unique); credentialsOmitted=@('secret Named Value values','APIM subscription primary/secondary keys','backend/logger credentials','certificate private material','system-assigned identity principal id'); apiVersions=@{ resourceManager=$apiVersion }; note='No secret values or access tokens are present. Reconfigure marked secret parameters and recreate identity/RBAC/network/diagnostic dependencies before deployment.' }
$manifest.deployableTemplates = @('apim-base-template.json') + @($collections.apis | ForEach-Object { $safeName = $_.name -replace '[^A-Za-z0-9._-]','_'; "apim-api-$safeName-definition.json"; "apim-api-$safeName-operations.json"; "apim-api-$safeName-policies.json" }) + @('apim-products-and-shared-config-template.json')
$manifest.templateNote = 'apim-restore-template.json is a point-in-time ARM state archive; use the split templates in the documented order for deployment.'
Save-Json (Join-Path $OutputDirectory 'manifest.json') $manifest
$hashes = Get-ChildItem -LiteralPath $OutputDirectory -Recurse -File | Where-Object { $_.Name -ne 'sha256-manifest.txt' } | Sort-Object FullName | ForEach-Object { $relative=$_.FullName.Substring($OutputDirectory.Length+1).Replace('\','/'); "$(Get-FileHash -Algorithm SHA256 $_.FullName | Select-Object -ExpandProperty Hash)  $relative" }
[System.IO.File]::WriteAllLines((Join-Path $OutputDirectory 'sha256-manifest.txt'), $hashes, $utf8)
Write-Host "APIM declarative export complete: $OutputDirectory"
Get-Content (Join-Path $OutputDirectory 'manifest.json')
