# Issue #336 — Integración local Pricing → Price Audit

**Fecha:** 2026-12-01
**Backend:** `e46939fd9185e40ecb2d2f2102a3175382f75e7c`
**Docs:** `6ec7253771e55967c63c2732c87a59bb8efab1f9`
**Resultado:** PASS para el recorrido local descrito; otras integraciones permanecen pendientes.

## Entorno y procedimiento

PostgreSQL 17.11 en la base local descartable `g6_local`, con datos sintéticos y roles separados de Pricing y Price Audit. Service Bus Emulator local; Docker Engine 29.9.1 y Node v24.22.0 disponible en PATH; no se detectaron nvm ni fnm en PATH. La guía recomienda 22.22.3. Las compilaciones focalizadas y el piloto pasaron con la versión disponible; esto no certifica compatibilidad general. Sin acceso a Supabase compartido ni Azure.

1. `pwsh -NoProfile -File ops/local-db/instalar-local.ps1`: la instalación inicial pasó. En el reintento, el script falló al inspeccionar el puerto del contenedor detenido; se verificaron su etiqueta, imagen y puerto limitado a loopback y se inició con `docker start g6-pg17-local`.
2. `docker exec g6-pg17-local pg_isready -U postgres -d g6_local`: PostgreSQL aceptó conexiones. La consulta de comprobación de `catalog.products` devolvió 16 productos ficticios.
3. `pwsh -NoProfile -File ops/local-service-bus/scripts/Iniciar-G6Bus.ps1`: PASS; health HTTP 200.
4. `pwsh -NoProfile -File ops/local-service-bus/scripts/Probar-G6Bus.ps1 -TodasLasColas`: PASS, 19/19 colas con envío, recepción y confirmación usando el SDK local.
5. `node ops/local-service-bus/backend/pricing-audit-piloto-local.mjs`: PASS, código de salida 0 y duración total medida de 3646 ms (3,646 segundos), mediante cronómetro externo de PowerShell; el harness no imprime duración. Se suministraron las variables locales requeridas en memoria, sin publicar credenciales.

## Resultado observado

La lógica real de Pricing registró el cambio y su evento Outbox; el relay lo publicó en el emulador y el consumidor de Price Audit lo procesó. Se observó precio `49.95`, `sent_at=2026-12-01T18:41:13.934Z`, **Inbox=1 y Audit=1**. Tras repetir el mismo `messageId`, el handler terminó y los conteos continuaron en **Inbox=1 y Audit=1**, demostrando idempotencia en esta ejecución.

El smoke generó `ops/local-service-bus/resultados/smoke-2026-12-01T18-40-51-442Z.json`, una ruta local ignorada por Git: debe adjuntarse o publicarse por separado si se desea compartir el artefacto. Los fallos iniciales de Docker son antecedentes y fueron superados para esta ejecución.

## Pendientes y límites

La prueba usa el emulador y el SDK local; no acredita HTTP autenticado con G7, Azure/RBAC ni homologación externa. Otras parejas, por ejemplo Taxonomy ↔ Catalog y Catalog → Inventory, **NO PROBADAS** en esta sesión: necesitan verificar adaptadores, configuración y runtimes locales. Gateway → Catalog también queda pendiente de configuración local y autorización. La disponibilidad de G7/issuer y grants se verifica por separado.

## Segunda pareja evaluada — 2026-12-01

Taxonomy ↔ Catalog y Catalog ↔ Pricing: **NO PROBADO**. `docker info` falló: no existe el pipe `dockerDesktopLinuxEngine`; no se pudo verificar ni iniciar `g6_local` o el emulador en esta sesión. En el SHA revisado Catalog exige `PGSSLMODE=verify-full`, certificado CA y verificación del servidor; el kit PostgreSQL plano usa `sslmode=disable`. El adaptador local de Service Bus está incorporado para Pricing y Price Audit; la documentación del kit identifica el adaptador de los otros servicios como candidato, no habilitación acreditada. No se desactivó TLS ni se aplicaron parches de adaptador.

Para reproducir: iniciar Docker Desktop Linux, comprobar `docker info`, verificar etiqueta y estado del contenedor local y `/health` del emulador; preparar PostgreSQL local con TLS válido y revisar/adoptar el adaptador de Catalog/Taxonomy por los responsables antes de probar la pareja. No se atribuye una falla funcional del flujo sin ejecutarlo.

Pricing → Price Audit permanece PASS únicamente para la ejecución documentada arriba; no se volvió a ejecutar en esta sesión.
