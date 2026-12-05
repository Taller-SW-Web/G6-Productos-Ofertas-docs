# Entorno local para pruebas H6

Guía operativa para levantar solo los componentes que necesita cada prueba. La prueba local de Pricing → Service Bus Emulator → Price Audit se ejecutó con el commit validado [`7c82f55`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/commit/7c82f55dd2332fe6b277b5cabe488b1660f5f72e); la [evidencia sanitizada](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/7c82f55dd2332fe6b277b5cabe488b1660f5f72e/ops/local-service-bus/backend/evidencia-piloto-h6-2026-12-01.md) detalla el recorrido. El modo Frontend `mock` es independiente del Backend. API local autenticada con G7 no está acreditada.

## 1. Requisitos y carpetas

Windows 10/11, PowerShell 7 (`pwsh`), Node.js **22.22.3** y npm, Docker Desktop con contenedores Linux/WSL2, Git y Python **3.10+**. El PostgreSQL kit usa Python para sus validadores. Reserva al menos 2 GB de RAM y 5 GB de disco para el emulador; Backend y PostgreSQL requieren recursos adicionales. Comprueba `node --version`, `npm --version`, `$PSVersionTable.PSVersion`, `python --version` y `docker version` antes de instalar.

Clona los repositorios oficiales donde prefieras:

```powershell
git clone https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend.git
git clone https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend.git
git clone https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs.git
```

Abre una terminal por proceso y cambia a la raíz correspondiente. La guía técnica de [PostgreSQL](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-db/README.md) y la de [Service Bus](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-service-bus/README.md) conservan detalles del kit. Usa Node 22.22.3 para ambos monorepos.

## 2. PostgreSQL local

Desde la raíz de Backend, con Docker Desktop iniciado:

```powershell
pwsh -NoProfile -File .\ops\local-db\instalar-local.ps1
```

El kit instala/valida PostgreSQL 17.11, base `g6_local`, loopback `127.0.0.1:54329`, esquemas y datos sintéticos. En una segunda terminal Backend carga las credenciales privadas ignoradas por Git y elige el rol del servicio:

```powershell
Set-Location C:\ruta\G6-Productos-Ofertas-backend
. .\ops\local-db\salida\conexion_local_privada.ps1
$env:PGUSER = 'pricing_dev_login' # o price_audit_dev_login para Price Audit
$env:DATABASE_URL = 'postgresql://{0}:{1}@127.0.0.1:54329/g6_local?sslmode=disable' -f $env:PGUSER, [uri]::EscapeDataString($env:PGPASSWORD)
```

Comprueba readiness con `docker exec g6-pg17-local pg_isready -U postgres -d g6_local`. El harness de la sección 4 verifica la conexión de cada login con `SELECT current_user, current_database()`. Nunca imprimas ni compartas el archivo privado, su contraseña ni `DATABASE_URL`. No uses estas credenciales contra Supabase.

Para detener únicamente el contenedor estándar cuando su etiqueta confirma que es del kit:

```powershell
$kit = docker inspect g6-pg17-local --format '{{ index .Config.Labels "org.g6.kit" }}' 2>$null
if ($LASTEXITCODE -eq 0 -and $kit -ceq 'db-local-h5') { docker stop g6-pg17-local }
else { throw 'Contenedor no identificado como PostgreSQL local G6; no se detuvo.' }
```

Reinicia sin borrar datos con `docker start g6-pg17-local` después de volver a verificar la etiqueta. No uses `-Recrear` salvo que hayas comprobado que es un contenedor descartable del kit y aceptes perder sus datos. Para pruebas OWASP aisladas y descartables se permite `g6_local`; nunca conectes el plan OWASP a una base compartida, remota o con datos que deban conservarse.

## 3. Service Bus Emulator

Desde `Backend\ops\local-service-bus`:

```powershell
Set-Location C:\ruta\G6-Productos-Ofertas-backend\ops\local-service-bus
.\scripts\Inicializar-G6Bus.ps1 # solo primera vez; lee y acepta tú las licencias
.\scripts\Validar-G6Bus.ps1       # valida las 19 colas
.\scripts\Iniciar-G6Bus.ps1
.\scripts\Estado-G6Bus.ps1
Invoke-WebRequest http://127.0.0.1:5300/health
```

Health esperado: HTTP 200. AMQP escucha en `127.0.0.1:5672`; health en `127.0.0.1:5300`. El SDK smoke de una cola (`.\scripts\Probar-G6Bus.ps1`) prueba transporte. Usa `-TodasLasColas` solo con todos los consumidores desconectados, pues el smoke consume mensajes. Para apagar: `.\scripts\Detener-G6Bus.ps1`. El emulador limita a 10 conexiones, pierde mensajes al detenerse y usa TTL de una hora; no valida Managed Identity/RBAC ni certificación cloud.

Para el piloto #340 el harness exige `G6_SERVICE_BUS_EMULATOR_ENABLED=true`, `G6_SERVICE_BUS_EMULATOR_CONNECTION_STRING` con el valor fijo del emulador `Endpoint=sb://localhost;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=SAS_KEY_VALUE;UseDevelopmentEmulator=true;`, `G6_SERVICE_BUS_PRODUCTION_ENABLED=false`, `G6_SERVICE_BUS_PILOT_ENABLED=true`, `MESSAGING_PROVIDER=AZURE_SERVICE_BUS` y `SERVICE_BUS_NAMESPACE_FQDN=g6-local-emulator.servicebus.windows.net`. No uses credenciales Azure ni `G6_ISOLATED_SERVICE_BUS_URL`; el adaptador local solo se acepta en `NODE_ENV=development`. Primero asegúrate de que nadie más consume `g6.price-audit.from.pricing`.

## 4. Backend: instalar y arrancar

Desde la raíz de Backend ejecuta una vez:

```powershell
npm ci
```

Para el piloto real, usa dos terminales Backend independientes. En cada una carga el archivo privado PostgreSQL, escoge el usuario indicado y configura `DATABASE_URL` en esa sesión (no crees un `.env` con secretos). Pricing usa `pricing_dev_login`, puerto `PRICING_SVC_PORT=3003`; Price Audit usa `price_audit_dev_login`, puerto `PRICE_AUDIT_SVC_PORT=3002`. Ambos admiten `sslmode=disable` únicamente para loopback de desarrollo. El mismo kit sirve los demás roles, pero eso no implica que todos los servicios sean compatibles con PostgreSQL plano.

Terminal Pricing:

```powershell
Set-Location C:\ruta\G6-Productos-Ofertas-backend
. .\ops\local-db\salida\conexion_local_privada.ps1
$env:NODE_ENV='development'; $env:PRICING_SVC_PORT='3003'; $env:PGUSER='pricing_dev_login'
$env:DATABASE_URL="postgresql://pricing_dev_login:$([uri]::EscapeDataString($env:PGPASSWORD))@127.0.0.1:$($env:PGPORT)/g6_local?sslmode=disable"
$env:MESSAGING_PROVIDER='AZURE_SERVICE_BUS'; $env:G6_SERVICE_BUS_PILOT_ENABLED='true'; $env:G6_SERVICE_BUS_PRODUCTION_ENABLED='false'
$env:G6_SERVICE_BUS_EMULATOR_ENABLED='true'; $env:G6_SERVICE_BUS_EMULATOR_CONNECTION_STRING='Endpoint=sb://localhost;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=SAS_KEY_VALUE;UseDevelopmentEmulator=true;'
$env:SERVICE_BUS_NAMESPACE_FQDN='g6-local-emulator.servicebus.windows.net'
npm run start:dev:pricing-svc
```

Terminal Price Audit:

```powershell
Set-Location C:\ruta\G6-Productos-Ofertas-backend
. .\ops\local-db\salida\conexion_local_privada.ps1
$env:NODE_ENV='development'; $env:PRICE_AUDIT_SVC_PORT='3002'; $env:PGUSER='price_audit_dev_login'
$env:DATABASE_URL="postgresql://price_audit_dev_login:$([uri]::EscapeDataString($env:PGPASSWORD))@127.0.0.1:$($env:PGPORT)/g6_local?sslmode=disable"
$env:MESSAGING_PROVIDER='AZURE_SERVICE_BUS'; $env:G6_SERVICE_BUS_PILOT_ENABLED='true'; $env:G6_SERVICE_BUS_PRODUCTION_ENABLED='false'
$env:G6_SERVICE_BUS_EMULATOR_ENABLED='true'; $env:G6_SERVICE_BUS_EMULATOR_CONNECTION_STRING='Endpoint=sb://localhost;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=SAS_KEY_VALUE;UseDevelopmentEmulator=true;'
$env:SERVICE_BUS_NAMESPACE_FQDN='g6-local-emulator.servicebus.windows.net'
npm run start:dev:price-audit-svc
```

Los `start:dev` observan cambios y mantienen consumidores activos; para el recorrido integral ejecuta el harness local de #340 con procesos Pricing/Audit detenidos para evitar competir por mensajes. Desde Backend, con PostgreSQL y emulador arriba:

```powershell
npm ci
# Obtén el código del PR #340 y fija la revisión que se validó:
git fetch origin pull/340/head:pr-340-local-pilot
git switch --detach 7c82f55dd2332fe6b277b5cabe488b1660f5f72e
npm run build:pricing-svc
npm run build:price-audit-svc
# El archivo privado contiene un password local y el rol se cambia por servicio.
. .\ops\local-db\salida\conexion_local_privada.ps1
$password = [uri]::EscapeDataString($env:PGPASSWORD)
$env:G6_H6_PRICING_DATABASE_URL = "postgresql://pricing_dev_login:$password@127.0.0.1:$($env:PGPORT)/g6_local?sslmode=disable"
$env:G6_H6_PRICE_AUDIT_DATABASE_URL = "postgresql://price_audit_dev_login:$password@127.0.0.1:$($env:PGPORT)/g6_local?sslmode=disable"
$env:NODE_ENV='development'; $env:MESSAGING_PROVIDER='AZURE_SERVICE_BUS'
$env:G6_SERVICE_BUS_EMULATOR_ENABLED='true'; $env:G6_SERVICE_BUS_EMULATOR_CONNECTION_STRING='Endpoint=sb://localhost;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=SAS_KEY_VALUE;UseDevelopmentEmulator=true;'
$env:G6_SERVICE_BUS_PRODUCTION_ENABLED='false'; $env:G6_SERVICE_BUS_PILOT_ENABLED='true'; $env:SERVICE_BUS_NAMESPACE_FQDN='g6-local-emulator.servicebus.windows.net'; $env:G6_H6_REAL_PILOT='1'
node .\ops\local-service-bus\backend\pricing-audit-piloto-local.mjs
```

El [harness en el commit validado](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/7c82f55dd2332fe6b277b5cabe488b1660f5f72e/ops/local-service-bus/backend/pricing-audit-piloto-local.mjs) requiere tener también las dependencias instaladas. El archivo privado exporta `PGHOST`, `PGPORT`, `PGDATABASE`, `PGSSLMODE`, `PGPASSWORD` y `PGUSER`; para el harness el password se codifica localmente y se construyen ambas URLs en memoria. No escribas ni muestres esas URLs. El harness valida loopback/base/rol exactos, requiere que la cola esté vacía, invoca clases compiladas reales, relay y consumidor, y comprueba Inbox/Audit tras replay duplicado. Este es un harness de integración local, no E2E HTTP/G7. Los health endpoints (con el server iniciado) son `http://127.0.0.1:3003/health/ready` y `http://127.0.0.1:3002/health/ready`.

Scripts reales disponibles para iniciar componentes, cada uno en su terminal y raíz Backend:

```powershell
npm run start:dev:api-gateway
npm run start:dev:catalog-svc
npm run start:dev:taxonomy-svc
npm run start:dev:pricing-svc
npm run start:dev:price-audit-svc
npm run start:dev:promotions-svc
npm run start:dev:inventory-svc
npm run start:dev:combos-svc
npm run start:dev:bulk-svc
```

Puertos predeterminados/configurados en el Backend: Gateway 3000, Catalog 3001, Price Audit 3002, Pricing 3003, Promotions 3004, Inventory 3005, Taxonomy 3006, Combos 3007 y Bulk 3008. Define el `*_SVC_PORT` específico si el servicio no tiene default y comprueba la ruta `/health/ready` de cada servicio antes de llamarla; Pricing y Price Audit publican readiness en esa ruta. Solo Pricing y Price Audit tienen aquí el procedimiento local PostgreSQL + bus ejecutado. Catalog/Taxonomy/Promotions/Combos requieren TLS/CA PostgreSQL estricto y no aceptan el `sslmode=disable` plano del kit; Inventory, Bulk y Catalog pueden necesitar Storage u otros servicios externos. Bulk puede depender además de token/endpoints de servicios. No inicies consumidores con configuración incompleta o Azure real.

Gateway requiere URLs upstream explícitas, CORS de origen exacto, rutas/readiness configuradas y autenticación G7 (`AUTH_ISSUER`, JWKS y grants/scopes aplicables). Su puerto predeterminado es 3000; no hay una configuración local de G7 autorizada verificada en esta guía. No rebajes JWT, roles o scopes ni envíes tráfico a URLs productivas.

## 5. Frontend

Desde la raíz de Frontend:

```powershell
npm ci
$env:VITE_DATA_MODE = 'mock'
npm run dev -- --host 127.0.0.1
```

Abre `http://127.0.0.1:5173`. Mock permite recorrer la interfaz aislada según el código actual; identifica capturas como mock. Detén con `Ctrl+C`. El modo API requiere `VITE_DATA_MODE=api`, `VITE_GATEWAY_ORIGIN` y, donde aplique, `VITE_G7_API_BASE` configurados con Gateway local real, upstreams, CORS y una sesión/proveedor G7 autorizado. Revisa `.env.example`; no reutilices URLs productivas. El modo API no se considera operativo localmente mientras no se prueben autenticación y rutas reales.

## 6. Inicio rápido y cierre

Para reproducir el piloto Pricing → Price Audit, en orden:

1. Inicia Docker Desktop; instala/valida PostgreSQL desde Backend y carga sus credenciales locales.
2. Inicializa (solo primera vez), valida e inicia Service Bus; verifica health y las 19 colas.
3. En Backend ejecuta `npm ci`; configura dos sesiones con roles PostgreSQL separados y flags del emulador anteriores.
4. Ejecuta el harness de #340 con cola piloto sin otros consumidores; conserva su salida sanitizada/evidencia y SHA.
5. Para UI mock, en Frontend ejecuta `npm ci`, selecciona mock e inicia Vite. No necesitas levantar Gateway ni los nueve servicios.
6. Detén procesos Backend/Frontend con `Ctrl+C`, luego ejecuta `Detener-G6Bus.ps1`. PostgreSQL se puede dejar activo o detener solo tras verificar su etiqueta.

## 7. Errores frecuentes

- **Node incompatible:** selecciona Node 22.22.3 y confirma `node --version`/`npm --version`; vuelve a ejecutar `npm ci` en el repositorio afectado.
- **Docker apagado o puertos ocupados:** inicia Docker Desktop; revisa `Get-NetTCPConnection -LocalPort 54329,54330,5672,5300 -State Listen`. No mates procesos desconocidos ni contenedores ajenos.
- **`DATABASE_URL`, contraseña o rol falla:** vuelve a cargar el archivo privado en esa terminal; elige el rol exacto del microservicio y confirma host loopback, puerto/base y `sslmode=disable` solo para Pricing/Audit local. No incluyas la URL en logs.
- **TLS PostgreSQL incompatible:** el PostgreSQL plano local no ofrece CA TLS para Catalog, Taxonomy, Promotions y Combos. Usa el entorno TLS aprobado del servicio o solicita adaptación local explícita; no desactives TLS.
- **Bus sin readiness:** valida la topología, mira `Estado-G6Bus.ps1` y logs del Compose desde la carpeta del kit. La aceptación de licencias es manual.
- **Emulador no conecta:** confirma `NODE_ENV=development`, flags opt-in del piloto y namespace local centinela; nunca suplantes credenciales Azure ni actives consumidores por accidente.
- **Gateway sin upstream o API sin G7:** configura solo servicios locales alcanzables y CORS de `http://127.0.0.1:5173`; si no hay issuer/JWKS/sesión G7 autorizados, usa Frontend mock para UI y reporta API como no probada.
- **CORS:** permite únicamente el origen de desarrollo exacto en Gateway; no uses wildcard ni alteres controles de autorización.

## 8. Almacenamiento local de imágenes de Catálogo (G6-18)

El kit PostgreSQL 17 local (`g6_local`) **no** emula Supabase Storage ni crea el bucket `catalog-products`. Para probar `POST /api/v1/productos/imagenes` y la asociación de imágenes en entorno local aislado sin tocar Supabase compartido:

- **Modo Supabase Storage (remoto/despliegue autorizado):** definir `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` (solo servidor, nunca en Frontend) y `CATALOG_IMAGE_BUCKET=catalog-products`.
- **Modo Storage local aislado (pruebas locales / Playwright real):** definir `CATALOG_IMAGE_LOCAL_DIR` (ruta absoluta escribible) y `CATALOG_IMAGE_PUBLIC_BASE_URL` (URL base HTTP/HTTPS terminada en `/`, p. ej. la ruta de activos local del entorno de prueba). Si no se configura ninguno de los dos modos, el endpoint responde `503 SERVICIO_NO_DISPONIBLE` de forma fail-closed.
- Límites por defecto: **5 MiB** (`5242880` bytes), formatos admitidos exclusivamente `image/jpeg`, `image/png` e `image/webp` verificados por firma binaria.

## Alcance de las pruebas H6

Taco puede probar funcionalidades de componentes disponibles, UI/UX en mock y reportar defectos. López puede probar contratos e integración entre servicios disponibles y realizar OWASP solo contra un entorno local aislado autorizado; no ejecutes escaneos activos contra recursos compartidos o remotos. Ambos empiezan sin esperar una integración local de nueve componentes. Reporta SHA probado, función, `FUNCIONA`/`FALLA`/`NO PROBADO` y pasos de reproducción cuando haya defecto. Una prueba de transporte, modo mock o piloto local no representa autenticación G7, homologación externa ni certificación Azure.
