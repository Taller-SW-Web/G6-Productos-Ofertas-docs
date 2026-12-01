# Evidencias de integración local — Service Bus Emulator

Fecha de ejecución: 2026-11-30 (hora local America/Lima). Checkout Backend: rama `trabajo/vera/emulador-service-bus-local`; SHA se registrará al publicar el PR.

## Evidencia ejecutada

- `node --test ops/local-service-bus/tests/paquete.test.mjs`: 5/5 PASS.
- Validación JSON comparada con `ops/azure/service-bus/main.bicep`: 19 colas exactas (18 `topologyQueues` más cola piloto), sin duplicados; TTL `PT1H`, MaxDeliveryCount 10, DLQ activada: PASS.
- `docker compose config --quiet`: PASS.
- Arranque local con Docker Desktop, emulador oficial y Azure SQL Edge: health `/health` respondió correctamente: PASS.
- Smoke del SDK real `@azure/service-bus` 7.10.0 sobre las 19 colas: envío, recepción y complete: 19/19 PASS. Reporte generado localmente en Backend bajo `ops/local-service-bus/resultados/` y excluido de Git; no se copia aquí porque contiene timestamp del host y es reproducible.

## Alcance y pendientes

Estas pruebas validan transporte local, no integración entre microservicios, efectos de negocio, Outbox/Inbox en bases de datos, retry/DLQ al agotar entregas, Managed Identity/RBAC, autorización G7, homologación externa o producción. El adaptador ZIP de los ocho servicios no se aplicó. Smoke individual por servicio: NOT_RUN. Pruebas de expiración/DLQ: NOT_RUN. Validaciones cloud: NOT_RUN.

El TTL local máximo de una hora difiere de `P14D` en Azure Service Bus Basic. No inferir integración completa ni READY_FOR_DEPLOY a partir de estas evidencias.
