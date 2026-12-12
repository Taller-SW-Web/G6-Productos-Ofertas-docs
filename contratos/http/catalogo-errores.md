# Catálogo canónico de errores — Productos y Ofertas

**Fuente HTTP:** [`openapi.yaml`](./openapi.yaml)
**Versión HTTP de referencia:** OpenAPI `0.6.0-rc.3` (candidata); `0.5.0` se conserva como antecedente histórico.

Los consumidores deben ramificar por `Problem.code`, nunca por `title` o `detail`.

## Formato

```json
{
  "type": "/errores/ejemplo",
  "title": "Descripción legible",
  "status": 409,
  "detail": "Detalle opcional",
  "code": "VERSION_CONFLICT",
  "correlationId": "..."
}
```

## Códigos

| `code` | Semántica |
|---|---|
| `VALIDACION` | Solicitud inválida o incumplimiento de formato/regla de entrada. |
| `TOKEN_INVALIDO` | Token ausente, inválido, expirado o no utilizable. |
| `SCOPE_INSUFICIENTE` | Identidad autenticada sin autorización requerida. |
| `VERSION_CONFLICT` | La versión enviada quedó obsoleta frente al estado persistido. |
| `IDEMPOTENCY_CONFLICT` | La misma identidad idempotente fue reutilizada para otra intención. |
| `ERROR_INTERNO` | Fallo no controlado del servicio. |
| `SERVICIO_NO_DISPONIBLE` | Dependencia o servicio temporalmente no disponible. |
| `EXPORTACION_NO_ADMITIDA` | Solo POST de exportación de Auditoría, HTTP 503 previo al INSERT: no se creó trabajo. Permite un nuevo intento manual posterior. Un 503 genérico, timeout o respuesta perdida conserva resultado incierto. |
| `OPERACION_MAESTRA_NO_ENCONTRADA` | Operación maestra no encontrada. |
| `AUDITORIA_PRECIO_NO_ENCONTRADA` | Auditoría de precio no encontrada. |
| `LIMITE_EXPORTACION_AUDITORIA_EXCEDIDO` | Límite de exportación de auditoría excedido. |
| `PRODUCTO_NO_ENCONTRADO` | Producto no encontrado. |
| `SKU_DUPLICADO` | SKU duplicado. |
| `CATEGORIA_INVALIDA` | Categoría inválida. |
| `TIPO_PRODUCTO_INVALIDO` | Tipo de producto inválido. |
| `TIPO_PRODUCTO_NO_ENCONTRADO` | Tipo de producto no encontrado. |
| `MARCA_INVALIDA` | Marca inválida. |
| `DATOS_INCOMPLETOS` | Datos incompletos. |
| `CAMBIO_ESTRUCTURAL_NO_PERMITIDO` | Cambio estructural no permitido. |
| `PERFIL_FISICO_INVALIDO` | Perfil físico inválido. |
| `DATOS_FISICOS_INCOMPLETOS` | HTTP `422` de `consultarDatosFisicos` cuando un SKU existente carece de peso, dimensión o `actualizadoEn`, o algún valor incumple contrato. `details.skusAfectados` contiene todos y únicamente los SKU con perfil incompleto, en orden de solicitud, sin duplicados. En lotes mixtos esta condición tiene precedencia después de `SKU_INVALIDO` por SKU base no físico. Es error de datos, no indisponibilidad técnica. |
| `VARIANTE_NO_ENCONTRADA` | Variante no encontrada. |
| `PRODUCTO_NO_ADMITE_VARIANTES` | Producto no admite variantes. |
| `COMBINACION_DUPLICADA` | Combinación duplicada. |
| `SKU_INVALIDO` | SKU inválido. En `consultarDatosFisicos`, SKU base de producto con variantes tiene identidad de catálogo pero no es unidad física: rechaza el lote completo y exige `details.skusAfectados` no vacío, único, literal y en orden de solicitud, con todos y únicamente los SKU base no físicos afectados. Los errores estructurales ordinarios no requieren este detalle. Precede a `DATOS_FISICOS_INCOMPLETOS` en lotes mixtos. |
| `ATRIBUTO_IDENTIFICADOR_INVALIDO` | Atributo identificador inválido. |
| `IMAGEN_INVALIDA` | Imagen inválida. |
| `TIPO_ARCHIVO_NO_SOPORTADO` | El tipo MIME o formato del archivo enviado no está soportado por la operación (HTTP 415). |
| `SKU_NO_ENCONTRADO` | SKU no encontrado. |
| `UBICACION_NO_ENCONTRADA` | Ubicación no encontrada. |
| `CANTIDAD_INVALIDA` | Cantidad inválida. |
| `SKU_INACTIVO` | SKU inactivo. |
| `STOCK_INSUFICIENTE` | No existe disponibilidad suficiente para completar la operación. |
| `RESERVA_NO_ENCONTRADA` | Reserva no encontrada. |
| `OPERACION_INVENTARIO_NO_ENCONTRADA` | Operación de inventario inexistente o no visible para el consumidor. |
| `OPERACION_CUPON_NO_ENCONTRADA` | Operación de cupón inexistente o no visible para la identidad y pedido consultados. |
| `CONTEXTO_ABASTECIMIENTO_INVALIDO` | Contexto o referencia de cumplimiento comercial inválido. |
| `RESERVA_NO_ACTIVA` | Reserva no activa. |
| `RESERVA_EXPIRADA` | Reserva expirada. |
| `PRECIO_NO_ENCONTRADO` | Precio no encontrado. |
| `PRECIO_INVALIDO` | Precio inválido. |
| `OFERTA_INVALIDA` | Oferta inválida. |
| `MOTIVO_CAMBIO_REQUERIDO` | Motivo cambio requerido. |
| `VIGENCIA_SUPERPUESTA` | Vigencia superpuesta. |
| `ACCION_OFERTA_INVALIDA` | Acción de oferta inválida. |
| `SCOPE_PRECIO_INVALIDO` | Scope precio invalido. |
| `PROMOCION_NO_ENCONTRADA` | Promoción no encontrada. |
| `PROMOCION_INVALIDA` | Promoción inválida. |
| `PROMOCION_INACTIVA` | Promoción inactiva. |
| `ALCANCE_PROMOCION_INVALIDO` | Alcance de promoción inválido. |
| `CUSTOMER_REF_REQUERIDO` | La regla requiere identificar al cliente y customer_ref es nulo. |
| `LIMITE_CUPON_INVALIDO` | Límite de cupón inválido. |
| `CUPON_DUPLICADO` | Cupón duplicado. |
| `COMBO_NO_ENCONTRADO` | Combo no encontrado. |
| `COMBO_ANIDADO_NO_PERMITIDO` | Combo anidado no permitido. |
| `COMBO_COMPONENTES_INSUFICIENTES` | Combo componentes insuficientes. |
| `COMBO_COMPONENTE_DUPLICADO` | Combo componente duplicado. |
| `COMBO_PRECIO_INVALIDO` | Combo precio invalido. |
| `REGLA_RECOMENDACION_NO_ENCONTRADA` | Regla de recomendación no encontrada. |
| `REGLA_RECOMENDACION_INVALIDA` | Regla de recomendación inválida. |
| `PRODUCTO_RECOMENDADO_INVALIDO` | Producto recomendado inválido. |
| `CATEGORIA_NO_ENCONTRADA` | Categoría no encontrada. |
| `CATEGORIA_DUPLICADA` | Categoría duplicada. |
| `PROFUNDIDAD_CATEGORIA_EXCEDIDA` | Profundidad de categoría excedida. |
| `CICLO_CATEGORIA` | Ciclo de categoría. |
| `CATEGORIA_PADRE_INACTIVA` | Categoría padre inactiva. |
| `CATEGORIA_CON_SUBCATEGORIAS_ACTIVAS` | Categoria con subcategorias activas. |
| `ENTIDAD_MAESTRA_CON_PRODUCTOS_ACTIVOS` | Entidad maestra con productos activos. |
| `BAJA_MAESTRA_EN_PROCESO` | Baja maestra en proceso. |
| `MARCA_NO_ENCONTRADA` | Marca no encontrada. |
| `MARCA_DUPLICADA` | Marca duplicada. |
| `LOGO_INVALIDO` | Logo invalido. |
| `LOGO_EXCEDE_LIMITE` | Logo excede limite. |
| `CARACTERISTICA_NO_ENCONTRADA` | Característica no encontrada. |
| `TIPO_CARACTERISTICA_INMUTABLE` | Tipo de característica inmutable. |
| `VALOR_LISTA_LIMITE_EXCEDIDO` | Valor lista limite excedido. |
| `TEXTO_ATRIBUTO_EXCEDE_LIMITE` | Texto atributo excede limite. |
| `VALOR_NUMERICO_INVALIDO` | Valor numerico invalido. |
| `VALOR_LISTA_EN_USO` | Valor lista en uso. |
| `ASOCIACION_NO_ENCONTRADA` | Asociación no encontrada. |
| `ASOCIACION_DUPLICADA` | Asociación duplicada. |
| `LIMITE_CARACTERISTICAS_EXCEDIDO` | Límite de características excedido. |
| `ASOCIACION_EN_USO` | Asociación en uso. |
| `SLUG_NO_ENCONTRADO` | Slug no encontrado. |
| `SLUG_DUPLICADO` | Slug duplicado. |
| `METADATOS_SEO_INVALIDOS` | Metadatos SEO inválidos. |
| `ARCHIVO_INVALIDO` | Archivo inválido. |
| `ARCHIVO_NO_ENCONTRADO` | Contenido interno de claim-check inexistente o no visible para el cliente autenticado; respuesta uniforme. |
| `ARCHIVO_EXCEDE_LIMITE` | Archivo excede el límite. |
| `PLANTILLA_INCOMPATIBLE` | Plantilla incompatible. |
| `CONTENIDO_ACTIVO_NO_PERMITIDO` | Contenido activo no permitido. |
| `LOTE_NO_ENCONTRADO` | Lote no encontrado. |
| `CUPON_NO_ENCONTRADO` | Cupón no encontrado. |
| `INCIDENCIA_NO_ENCONTRADA` | No existe la incidencia de inventario solicitada. |
| `INCIDENCIA_NO_ACTIVA` | La incidencia ya no admite la transición solicitada. |
| `RESOLUCION_INCIDENCIA_INVALIDA` | La resolución no cumple sus precondiciones. |
| `REINTEGRO_NO_APLICABLE` | El retorno no cumple las condiciones de reintegro. |
| `TRASLADO_NO_ENCONTRADO` | No existe el traslado solicitado. |
| `TRASLADO_NO_RECIBIBLE` | El traslado ya está cerrado o no admite nuevas recepciones. |
| `CANTIDAD_RECIBIDA_EXCEDE_TRASLADO` | La recepción supera la cantidad aún pendiente. |
| `DISPOSICION_RECEPCION_INVALIDA` | La disposición de recepción no es válida para la operación. |
| `STOCK_INICIAL_YA_REGISTRADO` | El SKU y la ubicación ya tienen existencias o historial de movimientos. |
| `PRODUCTO_NO_BORRADOR` | El producto indicado dejó de estar en borrador. |
| `SKU_NO_PREPARADO` | Inventario aún no confirmó la preparación del SKU. |
| `SKU_NO_ELEGIBLE_STOCK_INICIAL` | Catálogo indica que el producto tiene variantes. |
| `VERSION_STALE` | El saldo cambió desde la última lectura; recargar y reconfirmar con una nueva clave de idempotencia. |
| `TARGET_BELOW_COMMITTED_UNITS` | El stock físico solicitado es inferior a la suma de unidades reservadas y bloqueadas. |
| `SKU_NO_ELEGIBLE_AJUSTE` | El estado del producto o variante, el uso de un SKU padre con variantes o la ausencia de entrada inicial impide el ajuste manual. |
| `AJUSTE_SIN_CAMBIOS` | El nuevo stock físico solicitado es igual al saldo físico actual. |

| `CODIGO_BARRAS_NO_ENCONTRADO` | El código de barras recibido no puede resolverse a un SKU vendible para la integración autorizada. |

| `RATE_LIMIT_EXCEDIDO` | La identidad o cliente excedió temporalmente la política de solicitudes permitida; la respuesta HTTP es 429 y puede incluir `Retry-After`. |
| `PREPARACION_NO_REINTENTABLE` | La preparación existe pero el estado actual no admite recuperación manual. |

Las consultas `GET /api/v1/productos/{productoId}/variantes` y `GET /api/v1/productos/{productoId}/variantes/{variantId}` responden `400 VALIDACION` (Problem JSON) para UUID sintácticamente inválido o query inválida. Un ID válido inexistente conserva `404 PRODUCTO_NO_ENCONTRADO` o `404 VARIANTE_NO_ENCONTRADA`.

## Recepción de traslados

Códigos específicos:

```text
TRASLADO_NO_ENCONTRADO
TRASLADO_NO_RECIBIBLE
CANTIDAD_RECIBIDA_EXCEDE_TRASLADO
DISPOSICION_RECEPCION_INVALIDA
```

## Códigos retirados

`SIN_AUTORIZACION` no se utiliza en contratos nuevos. Para una identidad autenticada sin autorización se usa `SCOPE_INSUFICIENTE`.

---

<!-- HOMOLOGACION-HTTP-0.5.0:START -->
## Cambios HTTP 0.5.0

Los códigos incorporados por HTTP 0.5.0 son `CODIGO_BARRAS_NO_ENCONTRADO`, `RATE_LIMIT_EXCEDIDO` y `PREPARACION_NO_REINTENTABLE`.

`CODIGO_BARRAS_NO_ENCONTRADO` no revela si existió una asociación histórica/inactiva; solo comunica que no hay una resolución comercial válida.

`RATE_LIMIT_EXCEDIDO` se origina en Ingress/API Gateway, no en el dominio, y es distinto de `TOKEN_INVALIDO`, `SCOPE_INSUFICIENTE` e `IDEMPOTENCY_CONFLICT`.

`PREPARACION_NO_REINTENTABLE` indica que la preparación técnica existe pero su estado actual no admite una recuperación manual (p. ej. continúa bajo recuperación técnica ordinaria, ya concluyó con éxito o ya fue admitido un reintento).
<!-- HOMOLOGACION-HTTP-0.5.0:END -->

## Addendum contractual 0.6.0-rc.1 — Cuatro bloqueantes G6

**Decisión interna aprobada; objetivo 0.6.0-rc.1 (no desplegado).**

- `order_id` es la referencia textual opaca de Ventas; `operation_id` y `reservation_id` son UUID. No convertir `PED-*` a UUID.
- `POST /inventario/reservas`, `/confirmar` y `/liberar` responden `202` solamente cuando aceptan el comando. El éxito o rechazo se determina por resultado persistido y evento.
- Nuevos contratos provisionales: `GET /inventario/operaciones/{operationId}` (solo Ventas; scope `inventario:operaciones:leer`) y `POST /inventario/disponibilidad/comercial/verificar` (canales, consulta sin efectos).
- Nuevo evento `inventory.reservation.rejected`; resultados de reserva/consumo/liberación/expiración con datos tipados y correlación obligatoria.
- `D-INV-01`: no se suman saldos de ubicaciones independientes por defecto. Un canal obtiene `INDETERMINADO` cuando el punto único de cumplimiento no se puede resolver. `SUFICIENTE` exige una fuente de abastecimiento realizable para la cantidad completa; no supone reserva.
- Cupones: después de reserva confirmada, Ventas envía `reservation_id` y `commercial_snapshot_ref` al solicitar consumo. Los resultados de consumo se tipan y la restauración se vincula a la operación previamente consumida.
- Misma identidad/operación/payload semántico => mismo resultado y cero efectos nuevos; identidad reutilizada con payload distinto => `IDEMPOTENCY_CONFLICT`. Los eventos tienen `message_id` propio para deduplicación de transporte.
- Las transiciones pagar/expirar/liberar se serializan por reserva; se respeta `expires_at` emitido por Inventario.
- Estos contratos siguen **provisionales** hasta que la implementación, migraciones y pruebas integradas sean verificadas. No anunciar disponibilidad real antes del cierre.

## Integración interna G6 H4 — errores de dependencias

Se reutilizan los códigos existentes: `SERVICIO_NO_DISPONIBLE` para fallo técnico, timeout, respuesta inválida o dependencia sin fuente autoritativa; `TOKEN_INVALIDO`/`SCOPE_INSUFICIENTE` para autenticación/autorización; `VALIDACION` para contradicción de `product_id` y entrada mal formada; `COMBO_PRECIO_INVALIDO` solo cuando los precios autoritativos existen y no cumplen la desigualdad; `SKU_NO_ENCONTRADO` para ausencia autoritativa de SKU en `skuContext`. No se agrega código nuevo. Un 404 comercial de producto se interpreta como no visible/elegible para la regla y no demuestra inexistencia administrativa. Ningún fallo técnico se transforma en ausencia, precio cero o `AGOTADO`.

Para Bulk, se reutiliza `IDEMPOTENCY_CONFLICT` ante misma identidad de fila con payload semántico diferente. `catalog.bulk.upsert.rejected` detalla el rechazo del comando antes de resultados por fila; no filtra SQL, secretos ni trazas. Un `completed` puede contener filas rechazadas y no afirma éxito de Pricing/Inventory.


En `consultarDatosFisicos`, conexión, timeout, PostgreSQL o dependencia temporalmente indisponible corresponde a HTTP `503 SERVICIO_NO_DISPONIBLE`. No se exponen errores SQL, nombres de tablas, credenciales ni detalles internos. Un perfil físico incompleto no se presenta como respuesta `200` parcial.

## Lecturas administrativas de inventario H5 (`0.7.0-rc.3`, `APPROVED_G6`)

Las rutas de saldos, alertas y ubicaciones responden `400 VALIDACION` ante filtros desconocidos, tipos inválidos o paginación fuera de rango; estado `DISPONIBLE` no es válido para `GET /inventario/alertas`. Un listado sin coincidencias devuelve `200` con `items: []` y `meta.total: 0`, nunca un `404`. Respuestas de autenticación conservan `401 TOKEN_INVALIDO` y `403 SCOPE_INSUFICIENTE`; limitación temporal usa `429 RATE_LIMIT_EXCEDIDO`; fallos internos/dependencia usan `500 ERROR_INTERNO` / `503 SERVICIO_NO_DISPONIBLE`. Estas rutas y permisos humanos aún requieren verificación de runtime/G7.
