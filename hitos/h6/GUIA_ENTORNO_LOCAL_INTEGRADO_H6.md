# Entorno local integrado H6 (Windows)

**Corte de auditoría:** 2026-11-30. **Revisión:** Backend `5579d5d1fe366e8cb53f971f90d7e5649975b44f`; Docs `8da5172b2bf629c4a44fc26152148f5c6cc8669f`; Frontend `a438da897a8d803d970ed928a8f2557718250850`. Esta guía es una receta auditable, no una declaración de sistema integrado ni homologación.

## Alcance y estados

`PASS` significa ejecución comprobada en el corte indicado; `NOT_RUN` no se ha ejecutado; `BLOCKED` tiene una dependencia concreta; `NOT_APPLICABLE` no aplica. Infraestructura creada, conectividad, arranque, health, HTTP, flujo funcional, autenticación, homologación externa y despliegue son niveles separados.

| Componente | PostgreSQL local | Bus local | Arranca | Health | HTTP | Integración | Bloqueos al corte |
|---|---|---|---|---|---|---|---|
| API Gateway | NOT_APPLICABLE | NOT_APPLICABLE | NOT_RUN | NOT_RUN | NOT_RUN | BLOCKED | Requiere upstreams, issuer/JWKS G7 y CORS explícito; rutas por sí solas no bastan. |
| Catalog | BLOCKED | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | TLS verify-full/CA estrictos para DB local; Storage/Auth remotos en capacidades que los requieren. |
| Taxonomy | BLOCKED | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | TLS verify-full/CA estrictos. |
| Pricing | PASS infraestructura/esquema solamente | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | No ejecutada conexión autenticada del servicio ni flujo de negocio. |
| Price Audit | PASS infraestructura/esquema solamente | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | No ejecutada conexión autenticada, Inbox ni efecto del consumidor. |
| Promotions | BLOCKED | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | BLOCKED | TLS estricto y configuración G7/servicios externos; no habilitar cupones por el emulador. |
| Inventory | PASS compatibilidad de configuración local | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | Sin ejecución del servicio; confirmar esquema/rol en prueba del servicio. |
| Combos | BLOCKED | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | TLS verify-full/CA estrictos. |
| Bulk | PASS compatibilidad de URL local | NOT_RUN | NOT_RUN | NOT_RUN | NOT_RUN | BLOCKED | Operaciones de archivos dependen de Supabase Storage; DB no sustituye Storage. |
| Frontend (todos los módulos) | NOT_APPLICABLE | NOT_APPLICABLE | NOT_RUN | NOT_RUN | NOT_RUN | BLOCKED | Mock aislado sí está disponible; API real necesita Gateway y sesión/issuer G7. |

**Evidencia ejecutada:** el kit PostgreSQL validó estructura, 8 esquemas, 44 migraciones y seed sintético contra el contenedor etiquetado `org.g6.kit=db-local-h5`; no se usó `-Recrear`. El validador Service Bus reportó 19 colas y health local HTTP 200. No se ejecutó el smoke 19/19 ni se probó ningún productor/consumidor, servicio HTTP, autenticación, ZAP o Azure. El contenedor SQL Edge es provisional/depreciado. El emulador limita a 10 conexiones, TTL 1 hora y no valida Managed Identity/RBAC.

## Requisitos y preparación

Windows 10/11, PowerShell 7 (`pwsh`), Git, Docker Desktop con Compose, Python 3.10+ según kit local DB y Node/npm según `engines` de cada repositorio. En el equipo auditado: Node 24.3.0, npm 11.4.2, PowerShell 7.6.9, Python 3.13.7 y Docker Engine 29.9.3/Compose 5.7.1; Node 24.3.0 **no cumple** Backend `>=24.15.0` ni la alternativa `^22.22.3`. Usa una versión admitida por `package.json`/lock antes de certificar.

```powershell
$root = "$HOME\source\g6"
git clone https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend.git "$root\backend"
git clone https://github.com/Taller-SW-Web/G6-Productos-Ofertas-frontend.git "$root\frontend"
git clone https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs.git "$root\docs"
Set-Location "$root\backend"
git status --short
```

Si ya existen clones, conserva cambios locales; verifica `git status` y sincroniza en rama de trabajo de forma segura. No pegues credenciales en tickets o commits.

## PostgreSQL

Desde la raíz Backend, instala/valida el kit existente:

```powershell
pwsh -NoProfile -File .\ops\local-db\instalar-local.ps1
```

Escucha solo en `127.0.0.1:54329`, DB `g6_local`. Credenciales privadas de desarrollo se generan localmente; no se reutilizan contra Supabase ni se publican. No usar `-Recrear` salvo que se verifique la etiqueta/propiedad del contenedor y que los datos son descartables. Para parar, sigue el README del kit y confirma el nombre/label antes de afectar un contenedor.

Variables son específicas por servicio; la configuración observada usa `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`, `PGSSLMODE` y a veces `PGSSLROOTCERT`, o `DATABASE_URL`. Roles: `catalog_dev_login`, `taxonomy_dev_login`, `pricing_dev_login`, `price_audit_dev_login`, `promotions_dev_login`, `inventory_dev_login`, `combos_dev_login`, `bulk_dev_login`. No todas las aplicaciones aceptan la conexión sin cambios: Catalog, Taxonomy, Promotions y Combos exigen TLS/CA incompatible con el listener local; no relajes producción ni inventes un bypass. Pricing, Price Audit, Inventory y Bulk parecen admitir loopback sin TLS por configuración, pero siguen pendientes de prueba real por servicio. Auth, Storage, buckets y Realtime no vienen con PostgreSQL local.

## Service Bus local

Lee primero `ops/local-service-bus/README.md`; la inicialización presenta licencias que cada usuario debe aceptar personalmente. No automatices aceptación. No apuntes a Azure.

```powershell
Set-Location "$root\backend\ops\local-service-bus"
.\scripts\Inicializar-G6Bus.ps1
.\scripts\Validar-G6Bus.ps1
.\scripts\Iniciar-G6Bus.ps1
.\scripts\Estado-G6Bus.ps1
Invoke-WebRequest http://127.0.0.1:5300/health
```

Solo cuando todos los consumidores G6 estén detenidos y tras comprobar que no hay procesos activos conectados:

```powershell
.\scripts\Probar-G6Bus.ps1 -TodasLasColas
```

Puertos locales: AMQP 5672 y health 5300. Transporte 19/19 no demuestra lógica comercial. No iniciar más consumidores simultáneos que el límite de 10 conexiones.

## Servicios, Gateway y autenticación

No existe todavía una receta certificada para iniciar los nueve componentes. Cada microservicio requiere su propio `.env.local`, rol PostgreSQL correcto, variables de identidad y configuración de bus específica; revisar `apps/<servicio>/README*`, `package.json`, configuración real y contratos antes de ejecutar. No existe un harness G7 local aprobado identificado en esta auditoría. No desactivar JWT, scopes, roles ni controles. Gateway requiere URLs de upstream, `AUTH_ISSUER`/`AUTH_JWKS_URL` y CORS explícito; readiness con ruta no configurada es `unverified`. `/health` es liveness, no readiness.

Service Bus adaptado en la rama de integración solo cubre Pricing y Price Audit como prueba candidata: requiere `NODE_ENV=development`, `MESSAGING_PROVIDER=AZURE_SERVICE_BUS`, namespace centinela `g6-local-emulator.servicebus.windows.net`, flag local explícito y la cadena fija documentada en kit. Nunca exportes esa cadena en ambientes compartidos ni habilites `G6_SERVICE_BUS_PRODUCTION_ENABLED`; el adaptador aún requiere typecheck, pruebas negativas y flujo real antes de considerarse certificado.

## Frontend: dos escenarios

**A. UI aislada/mock.** Desde Frontend, instala dependencias y usa el `.env.example`/README del checkout; `VITE_DATA_MODE=mock` debe permanecer explícito. Etiqueta capturas y GIF como MOCK. Para skeleton y transiciones dinámicas usa GIF; latencia artificial es evidencia de UI, no de backend.

**B. API local real.** `VITE_DATA_MODE=api` no basta: requiere Gateway local con rutas/upstreams activos, CORS permitido y sesión emitida por G7. No se halló issuer G7 local aprobado. Pruebas con fake contractual de Gateway/G7 no equivalen a autenticación real ni homologación. `VITE_G6_READ_DEMO=true` es otra ruta de lectura pública explícita y requiere allowlist `PUBLIC_READ_ONLY`; no habilita escritura ni sesión. Revisa `VITE_GATEWAY_ORIGIN`, `VITE_G7_API_BASE` y deja deshabilitado admin API salvo sesión real autorizada. Verifica que ningún `.env.local` apunte a hosts productivos.

El estado API por módulo debe tomarse del contrato y de las rutas implementadas en el SHA Frontend usado; no hay prueba local real ejecutada para ningún módulo en este corte.

## Orden, comprobaciones y evidencias

1. Revisar SHAs y `git status` de los tres repositorios.
2. Iniciar Docker y PostgreSQL; validar kit y conectividad local.
3. Aceptar licencia e iniciar Service Bus si el caso lo requiere.
4. Configurar y arrancar solo los servicios compatibles necesarios; mantener consumidores por debajo de 10 conexiones.
5. Iniciar Gateway solo con upstreams/auth configurados.
6. Iniciar Frontend en mock para pruebas visuales o en API únicamente tras habilitar Gateway y sesión real autorizada.
7. Registrar comando, fecha, SHA, configuración sin secretos, resultado y evidencia por nivel: infraestructura, conectividad, servicio, flujo, frontend, auth y homologación.

Pruebas básicas antes de flujo: kit PostgreSQL, `Validar-G6Bus.ps1`, health del emulador, health/readiness de cada servicio, HTTP contractual con autorización válida. Para una futura pareja Pricing → Price Audit, demostrar evento de lógica real, fila Outbox, publicación, recepción, Inbox/idempotencia, efecto verificable en PostgreSQL, correlation ID, reintento/error y cierre limpio. No declarar PASS hasta completar cada elemento.

Taco: probar componentes/UI, regresiones, latencia y capturar PNG/GIF etiquetados MOCK o API real. López: ejecutar contratos, mensajería e inventario Outbox/Inbox y el plan OWASP en laboratorio local expresamente autorizado; esta guía no inicia ZAP ni escaneos activos. Otros integrantes usan los mismos prerequisitos y evidencias ligadas a SHA.

## Apagado y limpieza

Detén primero procesos que tú iniciaste con sus mecanismos/documentación de servicio; luego detén únicamente los contenedores identificados del kit local. No uses `docker compose down -v` ni `-Recrear` de forma indiscriminada, no mates procesos ajenos y no borres volúmenes sin confirmar propiedad y descartabilidad. Conserva evidencia necesaria. Revisa `git status --short` antes de limpiar checkout.

## Bloqueos para demo integral

Faltan adaptación TLS local segura para cuatro servicios, ejecuciones de DB por servicio, dependencias Supabase Auth/Storage ausentes, integración/certificación del adaptador de bus, recorrido productor/consumidor con Outbox/Inbox, Gateway con upstreams y G7 real, Frontend API autenticado y validación de procesos. Azure es necesario para certificar nube, RBAC/Managed Identity y límites/retención cloud; no se usó ni se modificó en esta auditoría. Por estos bloqueos no hay estado global READY.
