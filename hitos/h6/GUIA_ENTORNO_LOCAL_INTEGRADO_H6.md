# Entorno local para pruebas H6 (Windows)

Esta guía permite empezar pruebas H6 sin esperar que todos los servicios estén integrados. Usa los kits oficiales de Backend y distingue claramente UI mock, servicios locales y autenticación G7.

## Requisitos

- Windows 10/11, PowerShell 7 (`pwsh`), Git y Docker Desktop con Compose v2.
- Node.js **22.22.3** recomendado (cumple Backend y Frontend) y npm 10 o superior.
- Python 3.10+ para generar/validar el kit PostgreSQL.
- Docker Desktop iniciado; espacio y memoria suficientes para PostgreSQL y el emulador.
- Cada usuario acepta personalmente las licencias al inicializar Service Bus. No automatizar la aceptación.

Comprueba versiones:

```powershell
node --version
npm --version
pwsh --version
python --version
docker --version
docker compose version
```

## Preparar repositorios

Usa clones limpios/actualizados o worktrees propios y conserva cualquier cambio local. No guardes secretos en Git.

```powershell
$root = "$HOME\source\g6"
$backend = "$root\backend"
$frontend = "$root\frontend"
Set-Location $backend
git status --short
```

## PostgreSQL local

Procedimiento técnico y limitaciones: [README del kit PostgreSQL](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-db/README.md).

Desde la raíz de Backend:

```powershell
Set-Location $backend
pwsh -NoProfile -File .\ops\local-db\instalar-local.ps1
```

El kit crea/valida PostgreSQL 17 en `127.0.0.1:54329`, base `g6_local`, con datos sintéticos y credenciales de desarrollo privadas. Para validar otra vez ejecuta el mismo comando: valida estructura/ledger y no duplica el seed. Para detener solo el contenedor del kit tras revisar identidad/propiedad:

```powershell
docker inspect g6-pg17-local --format '{{ index .Config.Labels "org.g6.kit" }}'
docker stop g6-pg17-local
```

La etiqueta esperada es `db-local-h5`. Si no coincide o el contenedor no es el del kit, no lo detengas. No uses `-Recrear` salvo que hayas confirmado inequívocamente que es la base descartable del kit y que no contiene datos que deban conservarse. No apuntes el kit a Supabase ni uses esas credenciales fuera de localhost.

## Azure Service Bus local

Procedimiento técnico, topología y límites: [README del kit Service Bus](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-service-bus/README.md). Ejecuta los scripts desde el directorio del kit:

```powershell
Set-Location "$backend\ops\local-service-bus"
.\scripts\Inicializar-G6Bus.ps1  # primera vez; aceptar licencias personalmente
.\scripts\Validar-G6Bus.ps1
.\scripts\Iniciar-G6Bus.ps1
.\scripts\Estado-G6Bus.ps1
Invoke-WebRequest http://127.0.0.1:5300/health
```

La validación comprueba las 19 colas; health debe responder HTTP 200. Opcionalmente, para probar transporte con el SDK y consumidores G6 detenidos:

```powershell
.\scripts\Probar-G6Bus.ps1 -TodasLasColas
```

Ese smoke demuestra transporte, no integración comercial. El emulador permite hasta 10 conexiones, TTL máximo de una hora y no valida Managed Identity/RBAC de Azure. Detén el kit desde el mismo directorio:

```powershell
.\scripts\Detener-G6Bus.ps1
```

No detengas contenedores ajenos. No conectes clientes a namespaces Azure durante estas pruebas.

## Qué puede probar cada integrante

**Miguel Taco:** pruebas funcionales locales por componente cuando el servicio esté disponible, regresiones, UI/UX en mock, skeletons, navegación y reporte de defectos. Captura PNG para estado estático y GIF para skeleton/transiciones dinámicas. Identifica cada evidencia como `MOCK` o `BACKEND LOCAL`.

**Leonardo López:** pruebas de integración entre servicios que estén disponibles, contratos HTTP/mensajería y revisión de Outbox/Inbox cuando el flujo esté realmente ejecutable; pruebas OWASP en un entorno aislado y descartable expresamente autorizado. ZAP activo solo contra servicios locales permitidos por su plan, nunca contra recursos compartidos o producción.

**Ambos y demás integrantes:** pueden empezar con lo disponible; no esperen a que los nueve servicios estén conectados. Reporte mínimo por prueba: SHA probado, función, resultado `FUNCIONA` / `FALLA` / `NO PROBADO` y, si falla, pasos concretos para reproducirlo.

## Frontend en modo mock

Consulta el [README del Frontend](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend/blob/master/README.md). En otra terminal:

```powershell
Set-Location $frontend
npm ci
$env:VITE_DATA_MODE = 'mock'
npm run dev
```

Vite abre `http://127.0.0.1:5173`. Mantén el modo mock explícito y etiqueta sus capturas; no lo presentes como datos del backend. Para detener, `Ctrl+C` en la terminal del Frontend.

## Límites de Backend API y autenticación

Seleccionar `VITE_DATA_MODE=api` no levanta Gateway ni los microservicios. La API real necesita Gateway con upstreams configurados, CORS correcto y una sesión emitida por G7. No hay un issuer G7 local aprobado en este procedimiento; no desactives JWT, roles ni scopes y no dirijas variables locales a hosts productivos.

El kit PostgreSQL no provee Supabase Auth, Storage ni buckets. Algunos servicios necesitan esos componentes; además, Catalog, Taxonomy, Promotions y Combos exigen TLS/CA que no coincide con PostgreSQL local sin TLS. No modifiques TLS de producción para las pruebas. El PR Backend #340 propone el emulador para Pricing → Price Audit, pero hasta verificar el recorrido real no debe declararse una integración funcional. El modo local de Service Bus debe quedar limitado a development, namespace centinela y cadena fija; no usar connection strings del emulador en producción.

Para OWASP, `g6_local` es la base de desarrollo del kit y **no cumple** el sufijo exigido para un objetivo de seguridad descartable. No la uses para escaneos que puedan mutar datos. El plan OWASP requiere una base separada llamada `*_h6_security_test`, en PostgreSQL local aislado, con datos sintéticos y sin datos compartidos. Si no existe esa base aislada, marca la prueba `NO PROBADO`; nunca relajes el sufijo ni ejecutes contra una base compartida, remota o Azure.
