# Operación local de Azure Service Bus Emulator para G6

## Alcance y estado de evidencia

Este procedimiento levanta el emulador oficial de Azure Service Bus en una máquina de desarrollo. No aprovisiona ni cambia Azure, Supabase, identidades, RBAC o infraestructura. El emulador permite validar transporte protocolo de mensajería con el SDK real; no acredita por sí mismo la integración funcional de los ocho microservicios.

La topología mantiene la cola piloto `g6.price-audit.from.pricing` y las 18 entradas `topologyQueues` de `ops/azure/service-bus/main.bicep`: 19 colas, sin topics. Todas usan `MaxDeliveryCount=10`, `LockDuration=PT1M` y cola de mensajes no entregados al expirar. El TTL local es máximo de una hora (`PT1H`); Azure Service Bus Basic usa 14 días (`P14D`). La diferencia impide usar estas pruebas para certificar expiración cloud.

## Requisitos

- Docker Desktop en modo Linux y Compose v2, con imágenes oficiales disponibles en Microsoft Container Registry.
- PowerShell 5.1 o superior.
- Node.js 20+ y npm para smoke SDK.
- Aceptar las licencias del emulador y Azure SQL Edge antes de inicializar. El script crea una contraseña SQL aleatoria local.
- El paquete se ubica en Backend bajo `ops/local-service-bus/` (cambio propuesto en [Backend #339](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/pull/339)). PostgreSQL del backend es independiente y no se instala aquí.

## Instalación y configuración

Desde la raíz del repositorio Backend:

```powershell
Set-Location .\ops\local-service-bus
.\scripts\Inicializar-G6Bus.ps1
.\scripts\Validar-G6Bus.ps1
```

El inicializador pide aceptación explícita de las dos licencias y genera `.env`, ignorado por Git. No reutilices ni publiques ese archivo. `compose.yml` monta `config/Config.json` en solo lectura, enlaza protocolo de mensajería y health solamente a loopback (`127.0.0.1`) y no envía el puerto SQL.

## Ejecución

```powershell
.\scripts\Iniciar-G6Bus.ps1
.\scripts\Estado-G6Bus.ps1
```

La readiness se comprueba en `http://127.0.0.1:5300/health`; protocolo de mensajería escucha en `127.0.0.1:5672`. El Compose utiliza Azure SQL Edge como dependencia privada del emulador. Los contenedores y sus datos son locales y no persistentes.

Para detener sin borrar la configuración local:

```powershell
.\scripts\Detener-G6Bus.ps1
```

Para recrear conscientemente, descartando mensajes/estado local:

```powershell
.\scripts\Recrear-G6Bus.ps1 -ConfirmarBorrado
```

## Pruebas

```powershell
.\scripts\Validar-G6Bus.ps1
.\scripts\Probar-G6Bus.ps1 -Cola 'g6.price-audit.from.pricing'
.\scripts\Probar-G6Bus.ps1 -TodasLasColas
```

El smoke usa `@azure/service-bus` 7.10.0 y envía mensajes sintéticos, recibe con Peek-Lock y confirma mediante `completeMessage`. No lo ejecutes a la vez que consumers G6, porque compiten por mensajes. Cada corrida guarda un informe JSON bajo `resultados/`, ruta ignorada por Git. Para validar envíación, recepción y confirmación a nivel del broker están cubiertas; cola de mensajes no entregados/redelivery requiere escenarios aislados adicionales descritos en `ops/local-service-bus/docs/ESCENARIOS_DE_PRUEBA.md`.

## Adaptador de microservicios

El ZIP incluye una propuesta de factoría y un instalador para 11 constructores de SDK en ocho servicios. No forma parte de la instalación de infraestructura. Su adopción necesita PR Backend separado, revisión de cada ubicación, pruebas negativas en producción y verificación de que el camino Azure conserva Managed Identity/RBAC. No se deben alterar las interfaces, contratos ni lógica Outbox/Inbox, reintentos o deduplicación. Variables de ejemplo y los controles del adaptador están en `ops/local-service-bus/backend/`.

No actives cupones o endpoints de negocio por el mero hecho de conectar el emulador. Mantén desactivados consumidores no involucrados; el emulador limita las conexiones concurrentes (10) y no implementa Entra ID ni RBAC.

## Diferencias frente a Azure Service Bus Basic

| Área | Emulador local | Azure Basic |
|---|---|---|
| Credenciales | Cadena de desarrollo local | Managed Identity y RBAC en los runtimes G6 |
| TTL de mensaje | Máximo 1 hora | 14 días |
| Topics/subscriptions | No | No |
| Conexiones | Hasta 10 concurrentes por namespace | Cuotas del servicio Azure |
| Persistencia | Estado efímero local | Servicio administrado durable |
| Seguridad | Loopback; no valida grants G7 | Identidad, RBAC, políticas y controles cloud |
| Certificación | Transporte y pruebas locales | Requerida para permisos, resiliencia y condiciones cloud |

Basic no tiene topics/subscriptions; G6 modela una entrega por destinatario con Outbox, Inbox e idempotencia. El emulador no prueba homologación externa ni autorización G7.

## Seguridad

- No exponer los puertos fuera de loopback ni envíar el puerto SQL.
- No subir `.env`, cadenas de conexión, contraseñas, volúmenes o resultados temporales.
- Permitir la cadena del emulador solo en desarrollo/pruebas mediante configuración opt-in; rechazarla con `NODE_ENV=production`.
- El namespace ficticio local no debe resolver a un namespace Azure. Producción mantiene Managed Identity y RBAC.
- No imprimir mensajes comerciales sensibles en logs ni usar datos productivos en pruebas.

## Troubleshooting

- **Sin readiness:** `docker compose --env-file .env logs --tail 100 mssql emulator`; confirma que SQL Edge está saludable y que `SQL_SERVER` resuelve al servicio `mssql`.
- **Puerto ocupado:** `Get-NetTCPConnection -LocalPort 5672,5300 -State Listen`; libera el puerto local antes de iniciar.
- **Smoke sin recepción:** detén otros consumers de esa cola y confirma `/health`.
- **Configuración no aplicada:** valida JSON y recrea solo con `-ConfirmarBorrado`.
- **SDK falla por autenticación:** revisa que el modo local esté expresamente habilitado, `NODE_ENV=development` y que la cadena de conexión apunte únicamente a localhost.

## Fuentes normativas

- [ADR hito de mensajería Service Bus Basic](decisiones/ADR-hito de mensajería-SERVICE-BUS-BASIC.md)
- [Topología Service Bus Basic hito de mensajería](../contratos/eventos/TOPOLOGIA-SERVICE-BUS-BASIC-hito de mensajería.md)
- [Plan de migración hito de mensajería](../integraciones/PLAN-MIGRACION-MENSAJERIA-hito de mensajería.md)
- [Matriz de implementación hito de mensajería](../integraciones/MATRIZ-IMPLEMENTACION-SERVICE-BUS-hito de mensajería.md)
- [Documentación Microsoft del emulador](https://learn.microsoft.com/en-us/azure/service-bus-messaging/overview-emulator)
- [Operación del paquete en Backend](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-service-bus/README.md)

## Decisión temporal de motor SQL

Se intentó mcr.microsoft.com/mssql/server:2022-latest en Docker Engine 29.9.3 linux/amd64 (16 CPU y ~3.64 GiB asignados). El contenedor salió con código 1 y log Can't find package [system]; el emulador no alcanzó readiness SQL. Con la imagen disponible no se identificó alternativa SQL Server vigente que pudiera verificarse. Azure SQL Edge se probó como fallback y permitió readiness HTTP 200 y smoke 19/19, pero está retirado/depreciado. Se conserva provisionalmente por compatibilidad observada, sin afirmar soporte oficial; debe reemplazarse con una dependencia SQL vigente cuando pueda probarse. El puerto SQL permanece interno a Compose.
