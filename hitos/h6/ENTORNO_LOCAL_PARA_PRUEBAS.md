# Entorno local para pruebas H6

Usa los kits existentes. PostgreSQL local permite probar los esquemas/datos de negocio; el emulador Service Bus permite probar el transporte. El adaptador del emulador aún requiere integración con los microservicios, así que instalar el emulador no activa por sí solo su mensajería.

## PostgreSQL local

Guía y límites: [Backend `ops/local-db/README.md`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-db/README.md). Desde la raíz de un checkout limpio del Backend, en PowerShell 7:

```powershell
# Instalar o validar g6_local con datos ficticios
pwsh -NoProfile -File .\ops\local-db\instalar-local.ps1

# Detener solo el contenedor identificado del kit
$container = docker inspect g6-pg17-local --format '{{ index .Config.Labels "org.g6.kit" }}' 2>$null
if ($LASTEXITCODE -eq 0 -and $container -ceq 'db-local-h5') {
    docker stop g6-pg17-local
} else {
    Write-Error 'No se detuvo el contenedor: no se pudo verificar org.g6.kit=db-local-h5.'
}
```

Para reconstruir desde cero, lee antes el README y usa `pwsh -NoProfile -File .\ops\local-db\instalar-local.ps1 -Recrear`; destruye los datos de ese contenedor. PostgreSQL local no replica Supabase Auth/Storage ni provee identidad o grants G7.

## Emulador Service Bus local

Guía del paquete fusionado en Backend: [Backend `ops/local-service-bus/README.md`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/blob/master/ops/local-service-bus/README.md). Topología, límites y procedimiento: [operación Service Bus Emulator](../../arquitectura/operacion-service-bus-local.md). Ejecuta desde la carpeta del kit en PowerShell:

```powershell
# Primera vez: inicializa configuración y acepta licencias personalmente
.\scripts\Inicializar-G6Bus.ps1

# Verificar topología y empezar el emulador
.\scripts\Validar-G6Bus.ps1
.\scripts\Iniciar-G6Bus.ps1
.\scripts\Estado-G6Bus.ps1

# Smoke SDK opcional; no deben estar conectados otros consumidores
.\scripts\Probar-G6Bus.ps1

# Detener el kit
.\scripts\Detener-G6Bus.ps1
```

El emulador tiene un límite de 10 conexiones concurrentes. Prueba servicios individualmente o en parejas; no se asume que los nueve componentes arranquen juntos. `-TodasLasColas` requiere consumidores desconectados. El emulador demuestra transporte, no integración comercial del microservicio.

## Qué puede probarse

- Cada integrante puede levantar solo los servicios necesarios, uno por uno o en parejas, según sus dependencias y capacidades locales.
- Fixtures y modo mock sirven para probar la UI/comportamiento aislado; deben identificarse y no presentarse como integración real.
- API de Frontend puede requerir Gateway, upstreams y sesión de G7. No se asume autenticación local sin G7 ni se desactivan controles JWT, roles o scopes.
- Si una prueba depende de un adaptador/capacidad local que aún no existe, registra el bloqueo técnico y remite al issue funcional correspondiente.

## Reporte por sesión

Preferentemente un Markdown por integrante y sesión con responsable, fecha, SHA de cada repositorio que participó y una tabla `Función | Resultado | Observación`, usando `FUNCIONA`, `FALLA` o `NO PROBADO`. Para un fallo incluye pasos de reproducción, resultado esperado/real y evidencia suficiente. Para un éxito sencillo basta el resultado; `NO PROBADO` se explica en una frase. No registres SHA de repositorios que no participaron.
