#requires -Version 7.0
[CmdletBinding()]
param([Parameter(Mandatory)][string]$BackendPath, [int]$Port = 31879)
$ErrorActionPreference = 'Stop'
$expectedSha = 'e46939fd9185e40ecb2d2f2102a3175382f75e7c'
$root = (Resolve-Path -LiteralPath $BackendPath).Path
$sha = (& git -C $root rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0 -or $sha -ne $expectedSha) { throw "Backend SHA no coincide con $expectedSha" }
$entry = Join-Path $root 'dist/apps/api-gateway/main.js'
if (-not (Test-Path -LiteralPath $entry)) { throw 'Compila primero con npm run build:api-gateway.' }
$listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $Port)
try { $listener.Start() } catch { throw "Puerto local $Port ocupado o no disponible." } finally { $listener.Stop() }
$start = [Diagnostics.ProcessStartInfo]::new()
$start.FileName = (Get-Command node -ErrorAction Stop).Source
$start.ArgumentList.Add($entry)
$start.WorkingDirectory = $root
$start.UseShellExecute = $false
$start.CreateNoWindow = $true
$start.Environment['API_GATEWAY_PORT'] = [string]$Port
$start.Environment['G6_SECURITY_MODE'] = 'G7_AUTHENTICATED'
$start.Environment['AUTH_ISSUER'] = 'https://127.0.0.1:31999'
$start.Environment['AUTH_JWKS_URL'] = 'https://127.0.0.1:31999/jwks'
$start.Environment['GATEWAY_CORS_ALLOWED_ORIGINS'] = ''
$start.Environment['GATEWAY_G5_H5_ENABLED'] = 'false'
foreach ($service in @('CATALOG','TAXONOMY','PRICING','PRICE_AUDIT','PROMOTIONS','COMBOS','INVENTORY','BULK')) {
  $start.Environment["GATEWAY_${service}_SVC_URL"] = 'http://127.0.0.1:31998'
}
$process = [Diagnostics.Process]::Start($start)
$base = "http://127.0.0.1:$Port"
try {
  $ready = $false
  for ($i=0; $i -lt 40; $i++) {
    if ($process.HasExited) { throw 'Gateway terminó antes de readiness.' }
    try { if ((Invoke-WebRequest "$base/health" -TimeoutSec 1).StatusCode -eq 200) { $ready=$true; break } } catch { }
    Start-Sleep -Milliseconds 250
  }
  if (-not $ready) { throw 'Gateway no respondió en /health.' }
  Write-Output 'PASS health HTTP 200'
  $failed = 0
  foreach ($case in @('sin-token','bearer-malformado','identidad-falsificada')) {
    $headers = @{}
    if ($case -eq 'bearer-malformado') { $headers.Authorization = 'Bearer token-malformado' }
    if ($case -eq 'identidad-falsificada') { $headers['x-user-id']='h6-sintetico'; $headers['x-user-roles']='GESTOR_COMERCIAL' }
    $response = Invoke-WebRequest "$base/api/v1/productos/administracion" -Headers $headers -SkipHttpErrorCheck -TimeoutSec 5
    if ($response.StatusCode -eq 401) { Write-Output "PASS $case HTTP 401" } else { Write-Output "FAIL $case HTTP $($response.StatusCode), esperado 401"; $failed++ }
  }
  $response = Invoke-WebRequest "$base/api/v1/productos" -Method Options -Headers @{Origin='https://sitio-no-autorizado.example';'Access-Control-Request-Method'='GET'} -SkipHttpErrorCheck -TimeoutSec 5
  if (-not $response.Headers.ContainsKey('Access-Control-Allow-Origin')) { Write-Output "PASS CORS sin Access-Control-Allow-Origin HTTP $($response.StatusCode)" } else { Write-Output 'FAIL CORS permitió origen'; $failed++ }
  foreach ($path in @('/api','/api/v1','/api/v1/productos','/api/v1/productos/administracion')) {
    $r = Invoke-WebRequest "$base$path" -SkipHttpErrorCheck -TimeoutSec 5
    $power = ($r.Headers['X-Powered-By'] -join ',')
    $cache = ($r.Headers['Cache-Control'] -join ',')
    $content = ($r.Headers['X-Content-Type-Options'] -join ',')
    Write-Output "CABECERAS $path HTTP=$($r.StatusCode) X-Powered-By=$power Cache-Control=$cache X-Content-Type-Options=$content"
  }
  if (Get-Command docker -ErrorAction SilentlyContinue) {
    & docker info --format '{{.ServerVersion}}' *> $null
    if ($LASTEXITCODE -eq 0) {
      $image='ghcr.io/zaproxy/zaproxy@sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c'
      & docker run --rm $image zap-baseline.py -t "http://host.docker.internal:$Port/api/v1/productos/administracion" -m 2
      $zapExit=$LASTEXITCODE
      Write-Output "ZAP_EXIT=$zapExit (0=sin alertas; 2=advertencias; otros=fallo)"
      if ($zapExit -notin @(0,2)) { $failed++ }
    } else { Write-Output 'ZAP NO EJECUTADO: Docker no disponible; cabeceras revisadas arriba.' }
  } else { Write-Output 'ZAP NO EJECUTADO: Docker no instalado; cabeceras revisadas arriba.' }
  if ($failed -gt 0) { throw "$failed aserciones o ejecuciones fallidas." }
} finally {
  if ($process -and -not $process.HasExited) { $process.Kill($true); $process.WaitForExit() }
  if ($process) { $process.Dispose() }
  Write-Output 'Gateway detenido.'
}
