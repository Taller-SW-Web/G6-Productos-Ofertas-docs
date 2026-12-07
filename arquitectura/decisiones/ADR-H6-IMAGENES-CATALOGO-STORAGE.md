# ADR-H6 — Almacenamiento administrado de imágenes de Catálogo en Storage

- **Estado:** Adoptado internamente (implementación H6; verificación de bucket remoto pendiente de despliegue autorizado)
- **Ámbito:** `catalog-svc`, `api-gateway`, `frontend` (Catálogo productos y variantes)
- **Motivación (G6-04 / G6-18):** El ingreso libre de URLs externas en Catálogo generaba enlaces rotos, fallos CORS en el navegador, riesgo SSRF si el servidor validase URLs arbitrarias y aceptación optimista en el checklist de publicación.

## Decisión

1. **Carga binaria controlada por G6 (`POST /api/v1/productos/imagenes`):**
   - Solo gestores autenticados (`userBearer`, rol `GESTOR_COMERCIAL`) pueden subir imágenes mediante `multipart/form-data` (campo `archivo`).
   - `catalog-svc` valida tamaño máximo (**5 MiB** -> `413`), tipo MIME permitido (`image/jpeg`, `image/png`, `image/webp` -> `415` si otro), firma binaria real y decodificación completa de PNG, JPEG y WebP con límites seguros de memoria, dimensiones (`<= 8192`) y píxeles (`<= 40 MP`, `422 IMAGEN_INVALIDA` si el flujo está truncado, corrupto o disfrazado).
   - El nombre del objeto se genera en el servidor con UUID (`products/<actorHash>/<uuid>.<ext>`), sin confiar en el nombre original ni ejecutar descargas desde URLs externas.

2. **Almacenamiento y consistencia:**
   - En entorno conectado a Supabase, los archivos se almacenan en el bucket público **`catalog-products`** (`public: true`, límite 5 MiB; **verificación del bucket remoto pendiente de despliegue autorizado**) usando credenciales server-side (`SUPABASE_SERVICE_ROLE_KEY`, nunca expuestas al navegador ni en logs).
   - En pruebas locales aisladas (donde PostgreSQL 17 local no provee Supabase Storage), `catalog-svc` admite un adaptador de almacenamiento local explícito (`CATALOG_IMAGE_LOCAL_DIR` y `CATALOG_IMAGE_PUBLIC_BASE_URL`).
   - Cada subida persiste primero una intención durable en `catalog_managed_images` con estado transitorio `SUBIENDO` (transacción SQL breve **antes** del `POST` remoto a Storage), idempotente por `(actor_sub, idempotency_key)`. Una vez confirmada la subida por Storage, otra transacción breve finaliza `SUBIENDO -> PENDIENTE`. Los registros en `SUBIENDO` nunca pueden asociarse (`422 IMAGEN_INVALIDA`), no devuelven `verified: true`, y un reintento idempotente mientras la subida es incierta responde `409 IDEMPOTENCY_CONFLICT`. Si el `POST` sufre timeout o caída del proceso (con objeto creado o sin crear en Storage), la fila `SUBIENDO` queda trazable para reconciliación.
   - Solo el actor propietario puede asociar un `imageId` en estado `PENDIENTE` al crear o actualizar un producto o variante, pasando a `ASOCIADA` en la misma transacción. No se permite vincular nuevas URLs arbitrarias ni claves `PENDIENTE` sin `imageId` propietario (`422 IMAGEN_INVALIDA`).
   - La limpieza de huérfanas se ejecuta en dos fases con lease (`SUBIENDO`/`PENDIENTE` expiradas `-> ELIMINANDO` con `cleanup_claimed_at` y `cleanup_lease_id` `-> HUERFANA_ELIMINADA`), manteniendo el `DELETE` remoto a Storage **fuera** de toda transacción SQL (si el objeto no llegó a crearse en Storage, `404` confirma `HUERFANA_ELIMINADA`). Ante fallos o timeouts ambiguos de `DELETE`, la fila **permanece en `ELIMINANDO`** (nunca revierte a `PENDIENTE`) hasta que expire el lease y un reintento confirme la eliminación por `2xx` o `404`; los registros en `SUBIENDO`, `ELIMINANDO` o `HUERFANA_ELIMINADA` nunca se devuelven en replays (`409 IDEMPOTENCY_CONFLICT`) ni pueden asociarse (`422 IMAGEN_INVALIDA`).

3. **Compatibilidad con consumidores externos y datos históricos:**
   - Los endpoints de lectura para G1–G5 (`GET /productos`, `GET /productos/{productoId}`, `GET /productos/por-slug/{slug}`) continúan exponiendo `images: string[]` con URLs HTTPS estables.
   - Las referencias históricas válidas ya persistidas pueden conservarse legibles al editar borradores sin reemplazarlas, mientras `images_metadata` y `image_verified` exponen evidencia booleana autoritativa y estricta. El checklist UI y la activación en servidor exigen evidencia explícita verificada (`verified === true` vía fila `ASOCIADA`), sin admitir URLs arbitrarias por `isUri()`.
   - Antes de activar o reactivar, Catalog toma una instantánea de las referencias `ASOCIADA` en una transacción breve y verifica la existencia de sus objetos fuera de la transacción de mutación. La mutación vuelve a validar asociación, ámbito y URL; una referencia nueva no presente en la instantánea no acredita disponibilidad. Archivo ausente o almacenamiento no verificable impiden la activación. La comprobación se limita a objetos administrados, sin obtener URLs externas. El adaptador remoto consulta `HEAD /storage/v1/object/{bucket}/{path}` autenticado, en lugar de basarse en la URL pública cacheada; la comprobación remota sigue `PENDIENTE_AUTORIZACION`.
   - La verificación acredita disponibilidad en el instante consultado, no una garantía permanente: una eliminación externa posterior puede romper una referencia. No se mantiene una transacción PostgreSQL abierta durante las llamadas a Storage.
   - La plantilla Bulk v2 mantiene la columna `imagen_url`; para nuevas altas masivas debe referenciar URLs previamente administradas por G6.

4. **Mantenimiento operativo de imágenes huérfanas:**
   - Dado que Azure Container Apps puede escalar a cero (`minReplicas = 0`), un temporizador interno por sí solo no garantiza ejecución periódica.
   - El mecanismo operativo autoritativo es un job programado externo (Azure Container Apps Job / cron, sin aprovisionar recursos compartidos hasta despliegue autorizado) que invoque `npm run catalog:cleanup-images` en `catalog-svc` usando el módulo mínimo aislado `CatalogImageMaintenanceModule` (sin listeners de Service Bus, AMQP ni H4), complementado opcionalmente por el runner en proceso cuando `CATALOG_IMAGE_CLEANUP_ENABLED=true`.
