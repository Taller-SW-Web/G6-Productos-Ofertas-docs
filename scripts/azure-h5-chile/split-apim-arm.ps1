[CmdletBinding()]
param([string]$Directory = (Join-Path $env:TEMP 'g6-apim-declarative-20261129'))
$ErrorActionPreference = 'Stop'
$full = Get-Content (Join-Path $Directory 'apim-restore-template.json') -Raw | ConvertFrom-Json
$resources = @($full.resources)
function Save-Template([string]$Name, [object[]]$Items, [switch]$Secrets) {
    foreach ($item in $Items) {
        if ($item.PSObject.Properties['dependsOn']) {
            if ($item.type -eq 'Microsoft.ApiManagement/service/products/apis') {
                $deps = @($item.dependsOn | Where-Object { $_ -match 'service/products' })
                if ($deps.Count) { $item.dependsOn = $deps } else { $item.PSObject.Properties.Remove('dependsOn') }
            } else { $item.PSObject.Properties.Remove('dependsOn') }
        }
    }
    $resourceJson = ConvertTo-Json -InputObject $Items -Depth 100
    $params = [ordered]@{ apimName=$full.parameters.apimName; publisherEmail=$full.parameters.publisherEmail; apimSubnetResourceId=$full.parameters.apimSubnetResourceId }
    if ($Secrets) {
        foreach ($prop in $full.parameters.PSObject.Properties | Where-Object { $_.Name -like 'secret_*' }) {
            if ($resourceJson.Contains("[parameters('$($prop.Name)')]") ) { $params[$prop.Name] = $prop.Value }
        }
    }
    $template = [ordered]@{ '$schema'=$full.'$schema'; contentVersion=$full.contentVersion; parameters=$params; resources=$Items }
    [System.IO.File]::WriteAllText((Join-Path $Directory $Name),(ConvertTo-Json $template -Depth 100)+"`n",(New-Object System.Text.UTF8Encoding($false)))
}
Save-Template 'apim-base-template.json' @($resources | Where-Object { $_.type -eq 'Microsoft.ApiManagement/service' })
foreach ($api in @($resources | Where-Object { $_.type -eq 'Microsoft.ApiManagement/service/apis' })) {
    $apiName = ([string]$api.name -split '/')[-1]
    $folderName = $apiName -replace '[^A-Za-z0-9._-]','_'
    $prefix = [string]$api.name
    Save-Template "apim-api-$folderName-definition.json" @($api)
    Save-Template "apim-api-$folderName-operations.json" @($resources | Where-Object { $_.type -eq 'Microsoft.ApiManagement/service/apis/operations' -and $_.name.StartsWith("$prefix/") })
    Save-Template "apim-api-$folderName-policies.json" @($resources | Where-Object { $_.type -match '/policies$' -and $_.name.StartsWith("$prefix/") })
}
$shared = @($resources | Where-Object {
    $_.type -ne 'Microsoft.ApiManagement/service' -and
    $_.type -notin @('Microsoft.ApiManagement/service/apis','Microsoft.ApiManagement/service/apis/operations') -and
    $_.type -notmatch '^Microsoft.ApiManagement/service/apis/' -and
    $_.type -ne 'Microsoft.ApiManagement/service/subscriptions'
})
Save-Template 'apim-products-and-shared-config-template.json' $shared -Secrets
$summary = Get-ChildItem -LiteralPath $Directory -Filter 'apim-*-template.json' | ForEach-Object {
    $template = Get-Content $_.FullName -Raw | ConvertFrom-Json
    [pscustomobject]@{ name=$_.Name; bytes=$_.Length; resources=$template.resources.Count }
}
$summary | ConvertTo-Json -Depth 4
