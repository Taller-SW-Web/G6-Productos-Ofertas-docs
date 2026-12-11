#requires -Version 7.0
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$BackendPath,
  [int]$Port = 3000,
  [string]$OutputPath = (Join-Path ([IO.Path]::GetTempPath()) ("g6-h6-zap-" + [guid]::NewGuid().ToString("N"))),
  [string]$ExpectedSha = '9d4898d9484ecd17fa5a2c62eb96f66812f761f7'
)
$ErrorActionPreference = 'Stop'
$expectedSha = $ExpectedSha
$root = (Resolve-Path -LiteralPath $BackendPath).Path
$sha = (& git -C $root rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0 -or $sha -ne $expectedSha) { throw "Backend SHA no coincide con $expectedSha" }
$tracked = @(& git -C $root status --porcelain)
if ($LASTEXITCODE -ne 0 -or $tracked.Count -ne 0) { throw 'Backend contiene cambios versionados; no acredita el SHA.' }
$entry = Join-Path $root 'dist/apps/api-gateway/main.js'
$before = if (Test-Path -LiteralPath $entry) { (Get-Item -LiteralPath $entry).LastWriteTimeUtc } else { [datetime]::MinValue }
Push-Location $root
try { & npm run build:api-gateway; if ($LASTEXITCODE -ne 0) { throw 'FAIL: compilación Gateway.' } } finally { Pop-Location }
if (-not (Test-Path -LiteralPath $entry) -or (Get-Item -LiteralPath $entry).LastWriteTimeUtc -le $before) { throw 'FAIL: dist no fue regenerado por la compilación actual.' }
$shaAfter = (& git -C $root rev-parse HEAD).Trim()
$trackedAfter = @(& git -C $root status --porcelain)
if ($LASTEXITCODE -ne 0 -or $shaAfter -ne $expectedSha -or $trackedAfter.Count -ne 0) { throw 'Backend cambió durante la compilación.' }
Write-Output "PASS compilación Gateway SHA=$shaAfter"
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
  if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'NO EJECUTADO / FAIL: Docker no instalado.' }
  & docker info --format '{{.ServerVersion}}' *> $null
  if ($LASTEXITCODE -ne 0) { throw 'NO EJECUTADO / FAIL: Docker no responde.' }
  New-Item -ItemType Directory -Path $OutputPath -Force -ErrorAction Stop | Out-Null
  $output = (Resolve-Path -LiteralPath $OutputPath).Path
  $image='ghcr.io/zaproxy/zaproxy@sha256:d0fa70b1d435b883ed66ab97f8b50a5406dc75e9fbaeef80a8884293c8f9437c'
  & docker run --rm --mount "type=bind,source=$output,target=/zap/wrk" $image zap-baseline.py -t "http://host.docker.internal:$Port/api/v1/productos/administracion" -m 2 -r zap-baseline-2026-12-10.html -J zap-baseline-2026-12-10.json -w zap-baseline-2026-12-10.md
  $zapExit=$LASTEXITCODE
  Write-Output "ZAP_EXIT=$zapExit; artefactos=$output"
  if ($zapExit -notin @(0,2)) { throw "FAIL: ZAP terminó con código $zapExit." }
  foreach ($name in @('zap-baseline-2026-12-10.json','zap-baseline-2026-12-10.html','zap-baseline-2026-12-10.md')) {
    $artifact = Join-Path $output $name
    if (-not (Test-Path -LiteralPath $artifact) -or (Get-Item -LiteralPath $artifact).Length -eq 0) { throw "FAIL: falta artefacto $name." }
  }
  try { $report = Get-Content -Raw -LiteralPath (Join-Path $output 'zap-baseline-2026-12-10.json') | ConvertFrom-Json } catch { throw 'FAIL: JSON ZAP inválido.' }
  if (-not $report.site -or -not $report.'@version') { throw 'FAIL: reporte ZAP incompleto.' }
  if ($zapExit -eq 2) { Write-Output 'ZAP EJECUTADO CON ADVERTENCIAS; no es PASS limpio.' }
  if ($failed -gt 0) { throw "$failed aserciones o ejecuciones fallidas." }
} finally {
  if ($process -and -not $process.HasExited) { $process.Kill($true); $process.WaitForExit() }
  if ($process) { $process.Dispose() }
  Write-Output 'Gateway detenido.'
}




