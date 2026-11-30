# Operación Azure G6

Índice de snapshots y evidencia operativa. No reemplaza contratos, ADR, workflows ni matrices normativas.

- Último corte histórico de esta serie: 23/11/2026 (America/Lima). El estado posterior de APIM se registra en los documentos fechados del 29/11/2026; este índice aún no sustituye una verificación runtime actual.
- [Checkpoint Azure G6 H5 al 23/11/2026](checkpoints/CHECKPOINT-AZURE-G6-H5-2026-11-23.md).
- [Ejecución real N01 Azure del 23/11/2026](checkpoints/EJECUCION-N01-AZURE-2026-11-23.md).
- [Checkpoint histórico al 22/11/2026](checkpoints/CHECKPOINT-AZURE-G6-H5-2026-11-22.md).
- Estado histórico del corte 23/11: H5 PARTIAL. El objetivo académico vigente es H6; consulta [HITO_6.md](../../hitos/HITO_6.md). No se infiere certificación H5 ni H6 de los snapshots.

Fuentes: [Hito 5](../../hitos/HITO_5.md), [índice H5](../../hitos/h5/README.md), [ADR Service Bus](../../arquitectura/decisiones/ADR-H5-SERVICE-BUS-BASIC.md), [topología](../../contratos/eventos/TOPOLOGIA-SERVICE-BUS-BASIC-H5.md), [matriz SB](../../integraciones/MATRIZ-IMPLEMENTACION-SERVICE-BUS-H5.md), OpenAPI y AsyncAPI.

El checkpoint es histórico. Revalida Azure/GitHub, suscripción, SHA, recurso y aprobación antes de operar. Running no prueba readiness; merge no prueba deployment; cola no prueba consumer; benchmark local no prueba Azure. Cada actualización crea archivo fechado nuevo, conserva el anterior y actualiza este índice. No publicar secretos, IDs de suscripción/tenant, object IDs, IPs administrativas ni datos personales.
