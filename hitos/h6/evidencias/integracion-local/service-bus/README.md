# Evidencias de integración local — Service Bus Emulator

## Transporte local verificado

Fecha de ejecución: 2026-11-30 21:37 America/Lima. Commit Backend probado: `fb267428165066303e4a30da8dcd65262178e1bf` (SHA del checkout antes de actualizar la documentación). El reporte sanitizado por cola está en [smoke-2026-12-01.json](smoke-2026-12-01.json); no contiene cadena SAS, contraseña, rutas locales ni metadatos del host.

- `node --test ops/local-service-bus/tests/paquete.test.mjs`: 5/5 PASS en el checkout del paquete.
- Validación JSON contra Bicep: 19 colas exactas (18 topologyQueues + cola piloto), sin duplicados; TTL `PT1H`, MaxDeliveryCount 10 y cola de mensajes no entregados activa: PASS.
- `docker compose --env-file .env -f docker-compose.yml config --quiet`: PASS.
- `scripts/Validar-G6Bus.ps1`: PASS.
- Docker Engine 29.9.3, Compose v5.7.1, Linux/amd64; Docker asignado: 16 CPU, ~3.64 GiB.
- Imagen emulador `mcr.microsoft.com/azure-messaging/servicebus-emulator:latest`, digest `sha256:5a96d893b245031740f7d46e0fe5ff282d24b78c4b7d761dd57590f3f010a9b3`.
- Fallback SQL `mcr.microsoft.com/azure-sql-edge:latest`, digest `sha256:902628a8be89e35dfb7895ca31d602974c7bafde4d583a0d0873844feb1c42cf`; readiness HTTP 200.
- SDK `@azure/service-bus` 7.10.0, Node v24.3.0, npm 11.4.2.
- `node smoke/probar-colas.mjs --todas`: 19/19 PASS; envía mensaje sintético, recibe por bloqueo de recepción y confirma con `completeMessage`.

## Investigación del motor SQL

Se ejecutó Compose con `mcr.microsoft.com/mssql/server:2022-latest` (`linux/amd64`, imagen local digest `sha256:4525e3efac9f3e241cb003bb2ff2a82818b502f37e12049d788b1a9fa7e13b7f`). El contenedor terminó con código 1. Log literal: `/opt/mssql/bin/sqlservr: Can't find package [system]; searched in the following locations: /opt/mssql/bin /opt/mssql/bin/../lib /`. Por tanto, la instancia no llegó a estar disponible y el emulador no pasó su health check SQL. La limitación no fue falta de RAM observada: Docker tenía aproximadamente 3.64 GiB/16 CPU; el contenedor falló inmediatamente.

Azure SQL Edge inició correctamente y permitió health + smoke. Está retirado/depreciado; se conserva provisionalmente como fallback local por compatibilidad observada, sin declarar soporte oficial de Microsoft para esta combinación. Debe retirarse cuando exista alternativa SQL vigente compatible, validada repitiendo todo el smoke. El puerto SQL no se publica al host.

## Pendiente / no acreditado

- Reintentos de aplicación y cola de mensajes no entregados al agotar 10 entregas: NOT_RUN.
- Integración entre los ocho microservicios, PostgreSQL, Outbox/Inbox y efectos comerciales: NOT_RUN.
- Producción negativa del adaptador, Managed Identity/RBAC, G7, homologación externa y Azure real: NOT_RUN.
- TTL local máximo una hora frente a P14D Azure Basic. El smoke no implica conformidad cloud ni integración completa.

No se declara `READY_FOR_DEPLOY`.

### Reejecución posterior a investigar SQL Server 2022

En 2026-11-30 21:37 America/Lima, sobre Backend HEAD b267428165066303e4a30da8dcd65262178e1bf, se volvió a correr el smoke con SQL Edge: health 200 y 19/19 PASS. Se comprobó Compose y las pruebas estáticas 5/5. Reporte: [smoke-2026-12-01.json](smoke-2026-12-01.json). La prueba con SQL Server 2022 falló (Can't find package [system]), detallada en la guía operativa. CI del Backend está en Draft y muestra los jobs pesados como SKIPPED; no es CI integral PASS. CI Docs también SKIPPED.
