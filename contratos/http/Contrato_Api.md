> **Transición H4→H5:** los ejemplos RabbitMQ/AsyncAPI y procedimientos físicos que conserva este contrato son antecedentes H4. Para mensajería nueva, Service Bus Basic está adoptado para tráfico interno G6; integraciones externas son HTTP autenticado, con homologación G5 y autorización G7 pendientes. No derivar de esta guía infraestructura H5.

# API Contract — Módulo de Productos y Ofertas

> **Corte documental original (2026-10-12):** OpenAPI `0.6.0-rc.3` y AsyncAPI `0.6.0-rc.4`, versiones candidatas referidas al momento de redacción.
> **Snapshots H4 conservados:** [OpenAPI H4](../historico/h4/http/openapi.yaml) `0.6.0-rc.5` y [AsyncAPI H4](../historico/h4/eventos/asyncapi.yaml) `0.6.0-rc.4`.
> **Contratos canónicos H5 vigentes:** [OpenAPI](../http/openapi.yaml) y [AsyncAPI](../eventos/asyncapi.yaml), ambos `0.7.0-rc.3`, aprobados internamente como `APPROVED_G6`. Esta identificación documental no acredita homologación externa, implementación, autorización G7 ni despliegue.


**Fecha de actualización:** 2026-10-12  
**Módulo propietario:** Productos y Ofertas  
**Documento de integración:** `Contrato_Api.md`  
**OpenAPI referido en el corte documental original:** `0.6.0-rc.3` (candidato del momento; no es la versión del snapshot H4).
**AsyncAPI referida en el corte documental original:** `0.6.0-rc.4` (candidato del momento).
**Catálogo de eventos:** `contratos/eventos/catalogo-eventos.md` (referencia humana; base histórica `0.5.0`, candidato de 40 mensajes)
**Catálogo de errores canónico:** `contratos/http/catalogo-errores.md` (vocabulario estable de códigos)
**Estado en el corte documental original:** `0.5.0` como línea base histórica/de compatibilidad; OpenAPI `0.6.0-rc.3` y AsyncAPI `0.6.0-rc.4` como candidatas. No reemplaza la identificación H5 vigente indicada arriba. La revisión `rc.3` reconcilia nombres físicos base observados en Oracle y conserva mensajes, operaciones y routing keys; no acredita despliegue, permisos de G7 ni pruebas de integración.

## Fuentes utilizadas

- `requisitos/specs/SPEC-001` a `requisitos/specs/SPEC-016`
- `requisitos/hu/HU-001` a `requisitos/hu/HU-016`
- `arquitectura/Arquitectura.md`
- `arquitectura/Modelo_Conceptual.md`
- `contratos/http/openapi.yaml`
- `contratos/eventos/asyncapi.yaml`
- `contratos/eventos/catalogo-eventos.md`
- `contratos/http/catalogo-errores.md`
- Lineamientos del Proyecto del Curso TCSW 2026-II
- Contrato de integración publicado por Seguridad y Usuarios:
  - `Taller-SW-Web/Modulo-de-Seguridad/specs/openapi.yaml`;
  - `Taller-SW-Web/Modulo-de-Seguridad/specs/kit-integracion.md`.
- Contrato de integración publicado por Despacho y Entrega
- Documentación de integración de Chatbot, Retail y Ventas/Postventa
- Acuerdo directo con Ventas/Postventa:
  - reserva al entrar el pedido en `CREADO`;
  - consumo definitivo al pasar a `PAGADO`;
  - liberación ante `PAGO_NO_COMPLETADO` o anulación aplicable;
  - M1/Ventas orquesta pedido, pago, reserva, consumo y liberación; M2/Postventa es owner de devoluciones y cambios e invoca directamente el reintegro físico F3 tras recepción y aptitud;
  - Marketplace y Chatbot únicamente consultan disponibilidad; Retail además puede reportar/resolver incidencias físicas, sin ejecutar mutaciones comerciales de venta.
- Acuerdo directo con Despacho:
  - Despacho es responsable del empaque.

> **Regla de autoridad documental:** las SPEC son la fuente de verdad de reglas de negocio.  
> `contratos/http/openapi.yaml` es la fuente de verdad de HTTP. `contratos/eventos/asyncapi.yaml` es la fuente de verdad de mensajería. `contratos/http/catalogo-errores.md` gobierna la semántica estable de `code`.  
> Este documento explica ownership, flujos, responsabilidades e integración entre módulos.

---

# 1. Propósito

Definir el contrato de integración del módulo **Productos y Ofertas** con:

- Marketplace;
- Chatbot;
- Retail;
- Ventas y Postventa;
- Despacho y Entrega;
- Seguridad y Usuarios.

El contrato busca evitar:

- acceso directo a bases de datos ajenas;
- duplicación de ownership;
- inconsistencias entre módulos;
- consumo duplicado de inventario;
- rutas inventadas por cada consumidor;
- uso de eventos como si fueran comandos;
- dependencias síncronas innecesarias;
- contradicciones entre SPEC, arquitectura y OpenAPI.

---

# 2. Principios de integración

## 2.1. Ownership

Cada entidad o dato de negocio tiene un único propietario.

| Dato / entidad | Owner |
|---|---|
| Producto / Variante / SKU | Productos y Ofertas — Catálogo |
| Categoría / Marca / Característica / Tipo de Producto | Productos y Ofertas — Taxonomía |
| Precio | Productos y Ofertas — Pricing |
| Promoción / Cupón / Recomendación | Productos y Ofertas — Promociones |
| Combo | Productos y Ofertas — Combos |
| Stock / Reserva / Kardex / Ubicación | Productos y Ofertas — Inventario |
| Auditoría de precios | Productos y Ofertas — Price Audit |
| Usuario / autenticación / roles | Seguridad y Usuarios |
| Pedido / pago / estado comercial | Ventas y Postventa |
| Devolución comercial / reembolso | Ventas y Postventa |
| Despacho / entrega / empaque | Despacho y Entrega |

No existen foreign keys ni acceso SQL entre bases de datos de módulos distintos.

---

## 2.2. Integración por APIs

Los módulos se integran exclusivamente mediante contratos publicados.

Se utilizarán:

- HTTP/HTTPS para consultas;
- HTTP `202 Accepted` para comandos que continúan de forma asíncrona;
- mensajería asíncrona para resultados, eventos y coordinación cross-module;
- OpenAPI para contratos HTTP;
- AsyncAPI + JSON Schema para contratos asíncronos.

---

## 2.3. Evento no es comando

Ejemplo:

```text
inventory.stock.changed
```

significa que el saldo **ya cambió y fue persistido**.

No significa:

```text
descuenta stock
```

De la misma forma:

```text
pricing.price.changed
```

es un hecho confirmado y no una instrucción de cambio de precio.

---

## 2.4. Consistencia

- ACID únicamente dentro del servicio propietario.
- Consistencia eventual entre módulos.
- Mutaciones externas críticas deben ser idempotentes.
- No se utilizarán transacciones SQL distribuidas.
- Los read models no sustituyen al owner.
- Una consulta de disponibilidad no constituye reserva.

---

# 3. Convenciones de la API

## 3.1. Prefijo

Todas las rutas del módulo usan:

```text
/api/v1
```

El `servers.url` de OpenAPI es:

```text
/api/v1
```

---

## 3.2. Idioma

Las rutas REST se publican en **español**.

Ejemplos:

```text
/productos
/categorias
/marcas
/precios
/promociones
/cupones
/recomendaciones
/combos
/inventario
/seo
```

---

## 3.3. Organización

Las rutas se organizan por **recurso/dominio**, no por nombre del microservicio.

Correcto:

```text
/api/v1/inventario/disponibilidad
```

No recomendado:

```text
/api/v1/inventory-svc/disponibilidad
```

---

## 3.4. Estados contractuales

| Estado | Significado |
|---|---|
| `stable` | Ruta y semántica ya definidas en OpenAPI P0 |
| `provisional` | Semántica suficientemente definida, pero todavía requiere cerrar algún detalle externo, permiso/scoping o homologación con otro módulo |
| `public` | Lectura pública sin autenticación |
| `internal` | Contrato interno del módulo, no consumible externamente sin publicación explícita |

La extensión OpenAPI utilizada es:

```yaml
x-status: stable
```

o:

```yaml
x-status: provisional
```

---

# 4. Resumen de APIs HTTP externas

La definición exacta de parámetros y schemas está en `contratos/http/openapi.yaml`.

| Método | Ruta | Estado | Consumidor principal |
|---|---|---|---|
| `GET` | `/api/v1/productos` | stable | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/productos/{productoId}` | stable | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/categorias` | stable | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/marcas` | stable | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/precios` | stable | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/precios/skus/{sku}` | stable | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/promociones` | stable | Marketplace / Chatbot / Retail |
| `POST` | `/api/v1/promociones/evaluar` | stable | Marketplace / Chatbot / Retail |
| `POST` | `/api/v1/cupones/validar` | stable | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/recomendaciones` | provisional | Marketplace / Chatbot / Retail |
| `GET` | `/api/v1/combos/{comboId}` | stable | Sin concesión externa inicial |
| `GET` | `/api/v1/inventario/disponibilidad` | stable | M1/Ventas y M2/Postventa; usuarios administrativos autorizados |
| `POST` | `/api/v1/inventario/reservas` | provisional | Solo M1/Ventas |
| `POST` | `/api/v1/inventario/reservas/{reservaId}/confirmar` | provisional | Solo M1/Ventas |
| `POST` | `/api/v1/inventario/reservas/{reservaId}/liberar` | provisional | Solo M1/Ventas |
| `POST` | `/api/v1/inventario/reintegros` | provisional | M2/Postventa para F3; M1/Ventas conserva otros motivos contractuales |
| `POST` | `/api/v1/inventario/conciliaciones-offline` | provisional | Solo Ventas/Postventa |
| `POST` | `/api/v1/inventario/incidencias` | provisional | Solo Retail |
| `POST` | `/api/v1/inventario/incidencias/{incidenciaId}/resolver` | provisional | Solo Retail |
| `POST` | `/api/v1/productos/datos-fisicos/consulta` | provisional | Despacho |
| `GET` | `/api/v1/seo/{slug}` | stable / público | Marketplace |
| `GET` | `/api/v1/seo/resoluciones/{slugAnterior}` | stable / público | Marketplace |

---

# 5. Catálogo

## 5.1. Listar productos

```http
GET /api/v1/productos
```

Permite filtrar mediante parámetros definidos en OpenAPI, entre ellos:

- texto;
- categoría;
- marca;
- canal;
- paginación.

Los canales reciben únicamente productos comercialmente elegibles.

Catálogo no es owner de:

- precio vigente;
- stock;
- promoción aplicada;
- cupón;
- disponibilidad de combo.

---

## 5.2. Detalle de producto

```http
GET /api/v1/productos/{productoId}
```

El detalle incluye sus variantes/SKU activas.

Esta decisión evita que Chatbot, Marketplace o Retail deban realizar una segunda llamada únicamente para resolver las variantes del producto.

### Identidades

- `productoId`: identidad del producto.
- `variantId`: identidad interna estable de una variante.
- `sku`: identidad comercial e integración.
- `skuBase`: SKU vendible del producto simple.

`variantId` y `sku` no son equivalentes.

---

## 5.3. Estado de preparación del producto

```http
GET /api/v1/productos/{productoId}/preparacion
```

Consulta administrativa del Gestor Comercial (autenticación `userBearer`). Permite a la interfaz conocer el estado real y detallado de preparación técnica sin inferirlo de los booleanos binarios de compatibilidad (`pricing_preparado`, `inventario_inicializado`).

Esta operación lee el estado de coordinación local mantenido por Catálogo; **no** realiza llamadas síncronas a Pricing ni a Inventario para construir la respuesta. Pricing e Inventario actualizan indirectamente este estado mediante los resultados asíncronos ya definidos en AsyncAPI (`*.completed`, `*.rejected`).

Respuesta: DTO `ProductoPreparacion`:
- `product_id`: identificador del producto.
- `tiene_variantes`: indica si el producto administra variantes.
- `pricing`: estado de preparación de Pricing a nivel producto (`EstadoPreparacionDependencia`).
- `inventario`: estado de inicialización de inventario para `sku_base` en producto simple (`EstadoPreparacionDependencia`). Si `tiene_variantes=true`, el padre no tiene saldo propio y este campo es `null`.
- `variantes`: lista de estados de preparación de inventario de las variantes (`VariantePreparacion`) si `tiene_variantes=true`; lista vacía si es producto simple.

Cada dependencia expone:
- `status`: `PENDING`, `COMPLETED` o `REJECTED`.
- `manual_retry_allowed`: booleano que indica si Catálogo admite una recuperación manual excepcional en el momento actual (calculado de forma autoritativa por Catálogo).
- `code`: código o causa de resultado funcional/rechazo disponible (o `null`).

No expone nombres físicos de RabbitMQ, colas, DLQ, contadores de retry, `operation_id`, `message_id` ni `causation_id`.

---

## 5.4. Reintentar preparación de producto

```http
POST /api/v1/productos/{productoId}/preparacion/reintentar
```

Operación administrativa del Gestor Comercial para solicitar la recuperación manual de la preparación de Pricing o del Inventario del `sku_base` (solo producto simple).

Body:
```json
{
  "dependencia": "PRICING",
  "motivo": "Corrección de causa o umbral operativo superado"
}
```

Reglas:
- `dependencia`: `PRICING` (aplica a nivel de producto) o `INVENTARIO` (aplica exclusivamente al `sku_base` de producto simple).
- Si el producto tiene variantes (`tiene_variantes=true`), el reintento de inventario debe realizarse a nivel de cada variante mediante el endpoint específico.
- El cliente no envía `operation_id` ni `message_id`: Catálogo reutiliza la `operation_id` de la preparación original.
- Respuesta exitosa: `202 Accepted` con schema `OperationAccepted`. Devuelve la `operation_id` original de la preparación. `202` formaliza admisión del reintento, **no** que la preparación haya concluido.
- La admisión de recuperación manual es **atómica por preparación**: exactamente una solicitud concurrente puede cambiar `manual_retry_allowed=true` a `PENDING` (`manual_retry_allowed=false`) y obtiene `HTTP 202 Accepted`. Las solicitudes que compitan después de que la primera haya adquirido la transición obtienen `HTTP 409 PREPARACION_NO_REINTENTABLE`. Nunca deben generarse dos publicaciones RabbitMQ ni dos efectos de negocio.
- Si la preparación no admite reintento manual (p. ej. continúa en recuperación técnica ordinaria, ya está `COMPLETED`, no cumple precondiciones funcionales, o ya fue admitida por una solicitud concurrente), devuelve HTTP `409 PREPARACION_NO_REINTENTABLE`.
- El endpoint vuelve a comprobar las precondiciones de forma autoritativa en backend para prevenir condiciones de carrera (TOCTOU) entre la lectura previa y la ejecución del POST.

---

## 5.5. Reintentar preparación de variante

```http
POST /api/v1/productos/{productoId}/variantes/{variantId}/preparacion/reintentar
```

Operación administrativa del Gestor Comercial para solicitar la recuperación manual de la inicialización de inventario de una variante específica.

Body opcional:
```json
{
  "motivo": "Corrección de configuración de almacén o umbral operativo superado"
}
```

Reglas:
- Recupera **únicamente INVENTARIO**. No admite ni ejecuta inicialización de Pricing, ya que las variantes heredan el precio del producto y nunca emiten `pricing.product.initialization.requested`.
- Respuesta exitosa: `202 Accepted` (`OperationAccepted`) conservando la `operation_id` original de la preparación de inventario de la variante.
- Aplica la misma regla de concurrencia atómica: la primera solicitud adquiere la transición y obtiene `202 Accepted`; las solicitudes concurrentes perdedoras obtienen HTTP `409 PREPARACION_NO_REINTENTABLE`.
- Si no admite reintento manual o fallan las precondiciones revalidadas en backend, devuelve HTTP `409 PREPARACION_NO_REINTENTABLE`.

---

## 5.6. Política empresarial de recuperación de preparación (FLOW-003 / FLOW-004)

1. **Recuperación técnica automática:** Los fallos técnicos transitorios (timeouts, indisponibilidad momentánea de broker o base de datos) se recuperan automáticamente mediante la infraestructura y política RabbitMQ existente de cada servicio consumidor (hasta 3 reintentos automáticos con 30 s de espera antes de DLQ). La UI y el Gestor Comercial nunca gestionan retries técnicos individuales ni interactúan con colas.
2. **PENDING ordinario:** Tras solicitar la preparación, el estado permanece `PENDING` con `manual_retry_allowed=false`. Un `PENDING` normal representa trabajo en curso o recuperación técnica automática; no requiere ni admite intervención del Gestor Comercial.
3. **Ausencia prolongada de resultado:** Catálogo mantiene `PENDING` y **no inspecciona directamente la DLQ** del servicio consumidor. Si transcurre un umbral operativo configurable sin confirmación concluyente y Catálogo determina que la preparación admite recuperación, Catálogo actualiza `manual_retry_allowed=true` manteniendo `PENDING`.
4. **REJECTED de negocio y transición autoritativa:** Al recibir `REJECTED`, Catálogo registra `status=REJECTED` y el código recibido en `code`. El producto permanece en `BORRADOR` o la variante como no publicable; no se reintenta automáticamente por infraestructura. El indicador `manual_retry_allowed` es calculado y autoritativo en Catálogo (la UI nunca es la autoridad). Catálogo evalúa si la causa puede corregirse mediante una capacidad actualmente publicada:
   - **No publicada:** Si la causa no admite corrección mediante operaciones publicadas de la API (p. ej., rechazo de Pricing que exija modificar el precio base inicial, dado que `ProductoUpdateRequest` no incluye `precioBaseInicial`), se conserva `REJECTED` con `manual_retry_allowed=false`. El paso del tiempo nunca convierte en reintentable un rechazo que exige mutaciones no expuestas.
   - **Publicada:** Si la causa es subsanable con capacidades publicadas, el Gestor Comercial efectúa la modificación en el borrador de Catálogo; Catálogo revalida autoritativamente las precondiciones locales de esa preparación. Si la preparación vuelve a ser elegible para un nuevo intento: Catálogo establece `manual_retry_allowed=true`; si las precondiciones siguen siendo inválidas: permanece en `manual_retry_allowed=false`.
5. **Comprobación autoritativa en POST (anti-TOCTOU):** El POST de recuperación vuelve a comprobar autoritativamente las precondiciones y el estado de la preparación. Si entre la consulta y el POST la preparación dejó de ser reintentable o fue tomada por otra solicitud concurrente, devuelve `HTTP 409 PREPARACION_NO_REINTENTABLE`.
6. **Conservación de identidades y nuevo intento:** Toda recuperación manual admitida conserva estrictamente la `operation_id` original (que identifica la preparación lógica de larga vida). Catálogo genera una **nueva `message_id`** para la nueva publicación del comando a través de Outbox hacia RabbitMQ. El consumidor debe reconocer que una nueva `message_id` con la misma `operation_id` tras un `REJECTED` autorizado representa un nuevo intento de la misma preparación y no una segunda entidad de negocio. Las entregas técnicas repetidas del mismo mensaje conservan su `message_id` original y se deduplican en el consumidor.
7. **Correlación por intento con `causation_id` y descarte de resultados stale:**
   - Cada comando `*.requested` tiene su propia `message_id`.
   - El resultado asíncrono correspondiente (`*.completed` o `*.rejected`) emitido por el servicio dependiente debe portar `causation_id = message_id` del `*.requested` que originó ese resultado.
   - Catálogo conserva internamente cuál es la `message_id` del intento actualmente activo.
   - Catálogo solo puede modificar el estado actual de la preparación con un resultado cuyo `causation_id` coincida con la `message_id` del intento activo.
   - Un resultado tardío de un intento anterior se registra/ignora idempotentemente como stale y NO puede reemplazar ni alterar el estado del intento actual.
   - `operation_id` identifica la preparación lógica de larga vida; `message_id` identifica cada publicación/intento; `causation_id` conecta resultado ↔ intento concreto.
8. **Reconstrucción del comando con estado actual validado:** Cuando la recuperación ocurre después de que el gestor corrigió datos en el borrador (atributos, perfil físico, clasificación), el nuevo comando `*.requested` se construye usando el **estado actual validado** del borrador (no se republica ciegamente el payload antiguo rechazado). Si la causa de rechazo de pricing exigiese alterar el precio base inicial, `manual_retry_allowed` permanece en `false` dado que la API de Catálogo no ofrece un endpoint de mutación para modificar el precio base inicial en el borrador (`ProductoUpdateRequest` no incluye `precioBaseInicial`). Conservar `operation_id` no significa congelar el payload rechazado.
9. **Concurrencia atómica e idempotencia:** La admisión de reintento es atómica por preparación. Exactamente una solicitud concurrente pasa `manual_retry_allowed=true` a `PENDING` / `manual_retry_allowed=false` y recibe `202 Accepted`. Las solicitudes concurrentes competidoras reciben `409 PREPARACION_NO_REINTENTABLE`. Se garantiza que nunca se duplican publicaciones RabbitMQ ni efectos de negocio (sin duplicar producto, precio, SKU ni inicializaciones).
10. **Inmutabilidad de COMPLETED:** Una dependencia que ya alcanzó el estado `COMPLETED` es terminal: nunca vuelve a ejecutarse ni reintentarse, y publicaciones posteriores con la misma `operation_id` se descartan idempotentemente sin reejecutar efectos.
11. **Aislamiento de mensajería y consulta desacoplada:** La UI del Gestor Comercial interactúa exclusivamente mediante los endpoints HTTP de la API de Catálogo; nunca se comunica directamente con RabbitMQ. La consulta de estado (`GET /preparacion`) lee exclusivamente el estado local de Catálogo sin acoplarse sincrónicamente a los servicios dependientes.

---

# 6. Taxonomía

## 6.1. Categorías

```http
GET /api/v1/categorias
```

Expone categorías activas para navegación y filtros.

La creación administrativa usa un flujo de dos pasos con SEO: primero se resuelve el slug propuesto y luego se crea la categoría con el `slugConfirmado`. La unicidad se revalida al persistir.

---

## 6.2. Marcas

```http
GET /api/v1/marcas
```

Expone marcas activas.

Catálogo referencia la marca, pero Taxonomía conserva el ownership.

---

## 6.3. Tipos de producto y esquema de características

El OpenAPI administrativo publica:

```text
GET  /api/v1/tipos-producto
POST /api/v1/tipos-producto
GET  /api/v1/tipos-producto/{tipoProductoId}

POST /api/v1/tipos-producto/{tipoProductoId}/desactivar
POST /api/v1/tipos-producto/{tipoProductoId}/reactivar

GET   /api/v1/tipos-producto/{tipoProductoId}/caracteristicas
POST  /api/v1/tipos-producto/{tipoProductoId}/caracteristicas
PATCH /api/v1/tipos-producto/{tipoProductoId}/caracteristicas/{caracteristicaId}
POST  /api/v1/tipos-producto/{tipoProductoId}/caracteristicas/{caracteristicaId}/desasociar
```

Semántica de error:

```text
TIPO_PRODUCTO_NO_ENCONTRADO -> 404
TIPO_PRODUCTO_INVALIDO      -> 422
```

El primer código representa un recurso de path inexistente. El segundo representa un tipo existente que no puede usarse por estado o incompatibilidad.

Toda modificación confirmada del esquema incrementa `schema_version` y se propaga a Catálogo mediante:

```text
taxonomy.product-type-schema.changed
```

Los renombres confirmados de valores `LISTA` se propagan mediante:

```text
taxonomy.characteristic-value.updated
```

---

## 6.4. Bajas seguras de entidades maestras

La desactivación/desasociación de entidades con dependencias usa el protocolo asíncrono genérico de baja segura. AsyncAPI `0.5.0` cubre también:

```text
PRODUCT_TYPE
PRODUCT_TYPE_CHARACTERISTIC
```

Cuando una baja queda pendiente, su estado puede consultarse mediante:

```http
GET /api/v1/taxonomia/operaciones/{operationId}
```

Una identidad de operación inexistente devuelve:

```text
404 OPERACION_MAESTRA_NO_ENCONTRADA
```

`202 Accepted` significa únicamente admisión; el resultado definitivo depende del flujo asíncrono.

---

# 7. Precios

`contratos/http/openapi.yaml` (contrato candidato vigente `0.6.0-rc.3`, con baseline histórico `0.5.0`; no desplegado) es la fuente de verdad HTTP de Pricing. La superficie distingue consultas estables para consumidores y operaciones administrativas internas derivadas de SPEC-013.

## 7.1. Consultas estables para consumidores

```http
GET /api/v1/precios
GET /api/v1/precios/skus/{sku}
```

`GET /api/v1/precios` resuelve precios de varios SKU y admite contexto de canal y fecha (`at`) según OpenAPI. La allowlist de esta operación y de `GET /api/v1/precios/skus/{sku}` incluye `modulo-productos` exclusivamente para lectura interna Catálogo→Pricing; ambas conservan `precios:leer`. No se amplían escrituras, programación ni endpoints de otros dominios.

Catálogo usa esta lectura con identidad G6 compartida `modulo-productos` y `precios:leer`; no reutiliza el token del consumidor. La allowlist interna solo aplica a estos dos GET de consulta. El grant y las credenciales de `modulo-productos` siguen pendientes de G7. Canales canónicos: `MARKETPLACE`, `CHATBOT`, `RETAIL`, `VENTAS`; global `channel_id=null`. Los consumidores comerciales conservan sus allowlists actuales. El parámetro `skus` sigue CSV; si un SKU opaco contiene coma se usa el GET individual existente con path codificado. En el filtro de catálogo, todos los lotes comparten `at` y el presupuesto operativo inicial total es 5 s incluyendo adquisición de token; pendiente de verificación E2E, no SLA.

`GET /api/v1/precios/skus/{sku}` resuelve el precio vigente o histórico de un SKU. Puede recibir `canal` y `at`; cuando existe un alcance específico de canal se aplica el fallback global definido por Pricing.

Estas rutas usan el contrato técnico `precios:leer` cuando son invocadas módulo-a-módulo por consumidores autorizados.

## 7.2. Administración de precio base y override

OpenAPI (`0.6.0-rc.3` candidato / baseline histórico `0.5.0`) publica además:

| Método | Ruta | Estado |
|---|---|---|
| `PATCH` | `/api/v1/precios/skus/{sku}` | `stable` |
| `GET` | `/api/v1/precios/skus/{sku}/programaciones` | `provisional-internal` |
| `POST` | `/api/v1/precios/skus/{sku}/programaciones` | `provisional-internal` |
| `GET` | `/api/v1/precios/productos/{productoId}` | `provisional-internal` |
| `PATCH` | `/api/v1/precios/productos/{productoId}` | `provisional-internal` |
| `GET` | `/api/v1/precios/productos/{productoId}/programaciones` | `provisional-internal` |
| `POST` | `/api/v1/precios/productos/{productoId}/programaciones` | `provisional-internal` |

El endpoint de producto devuelve el precio base administrativo del producto. En `0.4.0` no publica el parámetro `at`; el histórico temporal por `at` está definido en la consulta por SKU. Las rutas `/programaciones` permiten consultar las vigencias programadas del SKU o del producto.

Una variante sin override hereda el precio del producto. Un cambio específico del SKU crea o modifica el override administrado por Pricing.

## 7.3. Concurrencia y vigencias

Las actualizaciones de producto/SKU utilizan `priceVersion` de la lectura previa. Si la versión quedó obsoleta:

```text
409 VERSION_CONFLICT
```

No se admiten vigencias superpuestas para el mismo objetivo y canal:

```text
409 VIGENCIA_SUPERPUESTA
```

Las programaciones usan `validFrom` futuro y `validUntil` opcional. El contrato de programación no exige `priceVersion` en el request.

## 7.4. Carga masiva exclusiva de Pricing

La carga local de Pricing es distinta de la carga general coordinada por SPEC-001.

Prevalidación sin mutar precios:

```http
POST /api/v1/precios/importaciones/prevalidar
```

Admisión asíncrona:

```http
POST /api/v1/precios/importaciones
```

Una respuesta:

```text
202 Accepted
status = QUEUED
batch_id = <id del lote>
```

confirma únicamente que el lote fue admitido.

Seguimiento y reporte:

```http
GET /api/v1/precios/importaciones/{batchId}
GET /api/v1/precios/importaciones/{batchId}/reporte
```

Estados del lote:

```text
QUEUED
PROCESSING
COMPLETED
PARTIAL
FAILED
```

Las filas rechazadas no modifican precios ni publican `pricing.price.changed`.

## 7.5. Autorización de Pricing

La administración humana utiliza JWT de usuario y el rol global:

```text
GESTOR_COMERCIAL
```

Las lecturas administrativas y la prevalidación siguen la validación ordinaria local mediante JWKS.

Las mutaciones sensibles marcadas por OpenAPI requieren además introspección antes de ejecutar o admitir el cambio:

```http
PATCH /api/v1/precios/skus/{sku}
POST  /api/v1/precios/skus/{sku}/programaciones
PATCH /api/v1/precios/productos/{productoId}
POST  /api/v1/precios/productos/{productoId}/programaciones
POST  /api/v1/precios/importaciones
```

La introspección se realiza contra Seguridad y Usuarios con el scope técnico `tokens:introspeccion`.

`PRICING_READ`, `PRICING_WRITE`, `PRICING_BULK` y equivalentes, si existen en implementación, son capacidades internas de Productos y Ofertas; no son scopes externos que Seguridad deba publicar.

## 7.6. Publicación y auditoría

Toda mutación de precio confirmada persiste su cambio y Outbox en la transacción local. Después del commit, Pricing publica:

```text
pricing.price.changed
```

`price-audit-svc` consume el hecho de forma desacoplada. Pricing no escribe directamente la bitácora de auditoría.

Ventas debe conservar el snapshot comercial utilizado para el pedido.

---

# 8. Promociones y cupones

## 8.1. Promociones vigentes

```http
GET /api/v1/promociones
```

Expone promociones comercialmente vigentes para el canal solicitado.

---

## 8.2. Evaluación de beneficios

```http
POST /api/v1/promociones/evaluar
```

La evaluación recibe contexto de compra suficiente para determinar el beneficio aplicable.

No modifica el pedido y no consume un cupón.

---

## 8.3. Validación de cupón

```http
POST /api/v1/cupones/validar
```

Regla crítica:

```text
VALIDAR != CONSUMIR
```

La validación informa si el cupón puede utilizarse y cuál sería su efecto.

El consumo definitivo del cupón ocurre únicamente dentro del flujo de confirmación comercial acordado con Ventas/Postventa.

---

# 9. Recomendaciones

```http
GET /api/v1/recomendaciones
```

Expone candidatos de:

- cross-sell;
- upsell.

El servicio:

- filtra entidades inactivas;
- evita duplicados;
- usa disponibilidad comercial;
- no realiza interpretación conversacional.

La interpretación en lenguaje natural sigue siendo responsabilidad de Chatbot.

---

# 10. Combos

```http
GET /api/v1/combos/{comboId}
```

Un combo:

- contiene al menos dos SKU distintos;
- no admite combos anidados;
- mantiene precio propio;
- expone disponibilidad informativa;
- no garantiza stock hasta la operación autoritativa de Inventario.

---

# 11. Inventario

## 11.1. Unidad de inventario

La unidad autoritativa se identifica por:

```text
(sku, location_id)
```

Inventario mantiene:

```text
on_hand
reserved
blocked
available
stock_version
```

donde:

- `on_hand`: unidades físicamente contabilizadas;
- `reserved`: unidades comprometidas por reservas activas;
- `blocked`: unidades físicamente existentes pero temporalmente no vendibles por incidencia/cuarentena;
- `available`: unidades que pueden comprometerse en una nueva operación.

Regla:

```text
available = max(on_hand - reserved - blocked, 0)
```

Invariantes:

```text
on_hand >= 0
reserved >= 0
blocked >= 0
reserved + blocked <= on_hand
available >= 0
```

## 11.2. Consulta de disponibilidad

```http
GET /api/v1/inventario/disponibilidad
```

**Consumidores del GET detallado:** `modulo-ventas` y `modulo-postventa` con JWT de servicio, sujetos a `x-allowed-client-ids=[modulo-ventas, modulo-postventa]`, y usuarios administrativos autorizados mediante `userBearer`. M2 puede consultar disponibilidad informativa para CAMBIO; la consulta no reserva ni garantiza stock futuro. **No** corresponde a Marketplace, Chatbot ni Retail. Todos deben tener autorización efectiva; `inventario:disponibilidad:leer` por sí solo no elimina la allowlist.

**Consumidores comerciales externos:** Marketplace, Chatbot y Retail consultan `GET /api/v1/inventario/disponibilidad/comercial` (`sku + status`) y usan `POST /api/v1/inventario/disponibilidad/comercial/verificar` para cantidades solicitadas, con respuesta no vinculante. El consumidor funcional interno previsto para la autorización del GET aprobada el 2026-11-03 es Promotions, que usa la identidad compartida G6 `modulo-productos` exclusivamente con `canal=MARKETPLACE`. Inventory verifica operación GET, cliente, scope existente `inventario:disponibilidad:leer` y canal; el JWT identifica `modulo-productos` y no permite distinguir criptográficamente `promotions-svc` de otros bounded contexts G6. La red privada y la configuración de despliegue aíslan adicionalmente el origen. `client_id` identifica al servicio y `canal` al contexto comercial; no se suplanta `modulo-marketplace`. Esta aprobación no amplía la autorización funcional de Combos ni cambia DEC-G6-INT-11: conserva disponibilidad informativa con `verificable=false`, `cantidadInformativa=null` y `estadoActualizacion=INCOMPLETA` cuando falte fuente autoritativa suficiente; no concede nuevos canales, endpoints ni verificación de cantidades. El POST conserva únicamente `modulo-marketplace`, `modulo-chatbot` y `modulo-retail`, sin acceso para `modulo-productos`. Ambas operaciones comerciales requieren `inventario:disponibilidad:leer` y autorización por operación. El scope y la aprobación no acreditan grant o credenciales G7. Ninguna expone `on_hand`, `reserved`, `blocked`, `available`, `stock_version` ni `location_id`. La disponibilidad detallada es otra operación con allowlist propia (`modulo-ventas`, `modulo-postventa` y acceso humano autorizado); no queda habilitada para consumidores comerciales ni para `modulo-productos`.

La consulta detallada:

- no crea reserva;
- no garantiza unidades futuras;
- puede consultar una ubicación concreta;
- devuelve `blocked` en `0.4.0`;
- calcula el estado sobre `available`.

Estados mínimos:

```text
AGOTADO
STOCK_BAJO
DISPONIBLE
```

Marketplace y Chatbot son consumidores de lectura. Retail también puede reportar/resolver **incidencias físicas**, pero eso no lo autoriza a reservar, consumir, liberar o reintegrar unidades por una venta.

---

# 12. Flujo oficial de reserva, consumo y compensación

El ownership se mantiene:

```text
Pedido / pago / devolución comercial -> Ventas/Postventa
Saldo / reserva / Kardex             -> Productos y Ofertas
Hecho físico de tienda               -> Retail reporta; Inventario decide el saldo
```

Flujo normal:

```text
Canal
  -> Ventas crea pedido CREADO
      -> Ventas solicita reserva
  -> pago aprobado
      -> Ventas pasa a PAGADO
      -> Ventas confirma consumo
```

Flujo pre-consumo:

```text
CREADO + PAGO_NO_COMPLETADO/anulación aplicable
  -> Ventas libera reserva
```

Flujo post-consumo:

```text
PAGADO / reserva CONSUMIDA
  -> nunca se "libera" la reserva consumida
  -> si las unidades regresan físicamente y Postventa confirma recepción y aptitud:
       Postventa (M2) invoca directamente el reintegro F3
       Ventas (M1) conserva la allowlist para otros motivos contractuales
```

Venta Retail offline:

```text
Retail vende offline
  -> persiste ventaLocalUuid
  -> al recuperar conexión registra la venta en Ventas
  -> Ventas solicita conciliación offline a Inventario
```

Incidencia física:

```text
Retail detecta daño/no ubicación
  -> POST /inventario/incidencias
  -> Inventario incrementa blocked
  -> la unidad deja de estar disponible para todos los canales
```

## 12.1. Responsabilidad de los canales

Marketplace y Chatbot:

- consultan catálogo/beneficios/disponibilidad;
- crean el pedido mediante Ventas/Postventa;
- nunca mutan Inventario.

Retail:

- realiza lo anterior;
- puede reportar y resolver una incidencia física con scopes dedicados;
- no ejecuta reserva, consumo, liberación, reintegro ni conciliación comercial directamente.

## 12.2. Responsabilidad de Ventas (M1) y Postventa (M2)

M1/Ventas es responsable del pedido y el pago, y orquesta las operaciones de inventario asociadas al ciclo comercial del pedido:

- reserva al crear pedido `CREADO`;
- confirma consumo al pasar a `PAGADO`;
- libera reservas pre-consumo;
- conserva acceso al reintegro para los otros motivos contractuales, incluidos `ANULACION_POST_CONSUMO` y `RETORNO_LOGISTICO`;
- registra primero la venta offline y luego solicita conciliación.

M2/Postventa es responsable de las devoluciones y los cambios. Para F3, invoca directamente el reintegro únicamente después de confirmar recepción física y aptitud de las unidades. Esto no concede a M2 acceso a reserva, consumo ni liberación.

## 12.3. Responsabilidad de Productos y Ofertas

Inventario:

- es única autoridad de `on_hand`, `reserved`, `blocked`, `available` y `stock_version`;
- valida idempotencia y concurrencia;
- registra Kardex en toda mutación autoritativa;
- nunca permite saldo negativo;
- no decide política comercial de devolución;
- no interpreta una incidencia física como pedido ni pago.

---

# 13. Comandos HTTP de Inventario

## 13.1. Crear reserva

```http
POST /api/v1/inventario/reservas
scope: inventario:reservar
client_id: modulo-ventas
```

`202 Accepted` significa **comando admitido**, no reserva finalizada. El resultado definitivo se correlaciona mediante los eventos/resultados vigentes de AsyncAPI.

## 13.2. Confirmar consumo

```http
POST /api/v1/inventario/reservas/{reservaId}/confirmar
scope: inventario:consumir
client_id: modulo-ventas
```

Precondición comercial: pedido `PAGADO`.

Efecto:

```text
on_hand -= quantity
reserved -= quantity
blocked no cambia
available se recalcula
```

## 13.3. Liberar reserva

```http
POST /api/v1/inventario/reservas/{reservaId}/liberar
scope: inventario:liberar
client_id: modulo-ventas
```

Aplica mientras la reserva siga activa. Una reserva `CONSUMIDA` no se libera.

## 13.4. Reintegrar unidades postventa

Para F3, M2/Postventa invoca directamente el reintegro físico tras recepción y evaluación apta. Ventas/M1 conserva su allowlist para otros motivos contractuales, incluidos `ANULACION_POST_CONSUMO` y `RETORNO_LOGISTICO`; no se infieren políticas de autorización por motivo.

```http
POST /api/v1/inventario/reintegros
scope: inventario:reintegrar
client_id: modulo-postventa
```

Condición contractual:

```text
devolución/retorno aceptado
+
unidades físicamente recibidas
+
unidades declaradas reintegrables
```

Una devolución comercial aprobada por sí sola **no** incrementa stock.

Efecto exitoso:

```text
on_hand += quantity
available se recalcula
```

La respuesta `200` es autoritativa e idempotente.

## 13.5. Conciliar venta Retail offline

```http
POST /api/v1/inventario/conciliaciones-offline
scope: inventario:conciliar-offline
client_id: modulo-ventas
```

Ventas debe haber registrado primero la venta.

Inventario:

- aplica como máximo unidades actualmente `available`;
- no consume `reserved` ni `blocked`;
- nunca genera `on_hand < 0`;
- devuelve `COMPLETED` cuando todo pudo aplicarse;
- devuelve `REQUIRES_REVIEW` y `unresolved_quantity` cuando existe discrepancia.

La secuencia Ventas→Inventario refleja la posición documental actual de G6, no una homologación definitiva de G4/G5. La identidad estable de la venta física y la deduplicación entre reintentos técnicos siguen pendientes de homologación. También están pendientes la incompatibilidad entre `location_id` requerido por línea en el request candidato y la resolución interna segura de tienda, y la futura minimización destinada a Retail frente a los datos internos del response vigente. No se establece un nuevo orden entre venta, pedido, pago y conciliación. Para el alcance, estados y pendientes, véanse el [kit de integración §7.5](kit-integracion.md) y las [DEC-F-009 y DEC-F-013–015](../../arquitectura/decisiones/REGISTRO_DEC_F.md).

## 13.6. Reportar incidencia física

```http
POST /api/v1/inventario/incidencias
scope: inventario:incidencias:reportar
client_id: modulo-retail
```

Tipos iniciales:

```text
DANIO
NO_UBICADA
OTRO_FISICO
```

Efecto:

```text
blocked += quantity
on_hand no cambia
available se recalcula
```

Solo puede bloquearse cantidad actualmente disponible.

## 13.7. Resolver incidencia física

```http
POST /api/v1/inventario/incidencias/{incidenciaId}/resolver
scope: inventario:incidencias:resolver
client_id: modulo-retail
```

Resoluciones:

```text
REHABILITADO
MERMA
FALTANTE_CONFIRMADO
TRASLADO_ALMACEN_CENTRAL
```

Efectos:

```text
REHABILITADO:
  blocked -= quantity
  on_hand no cambia

MERMA / FALTANTE_CONFIRMADO:
  blocked -= quantity
  on_hand -= quantity

TRASLADO_ALMACEN_CENTRAL:
  salida de la ubicación origen;
  destino no aumenta hasta confirmación de recepción.
```

## 13.8. Recepción de traslado a almacén central

Cuando Retail resuelve una incidencia como:

```text
TRASLADO_ALMACEN_CENTRAL
```

Inventario crea un traslado interno y descuenta la unidad del origen:

```text
source.on_hand -= quantity
source.blocked -= quantity
source.available se mantiene/recalcula
```

El destino no aumenta todavía.

La recepción es una **operación humana de Inventario**, no de Retail ni de Despacho.

Rutas:

```http
GET  /api/v1/inventario/traslados
GET  /api/v1/inventario/traslados/{trasladoId}
POST /api/v1/inventario/traslados/{trasladoId}/recepciones
```

Autorización:

```text
userBearer
capacidad local INVENTARIO_TRASLADOS_LEER
capacidad local INVENTARIO_TRASLADOS_RECIBIR
```

No se crea un rol global nuevo en Seguridad. Productos vincula esas capacidades a un perfil local por `sub`.

Disposiciones de recepción:

```text
REINGRESAR_DISPONIBLE
REINGRESAR_BLOQUEADO
CONFIRMAR_MERMA
```

Efectos:

```text
REINGRESAR_DISPONIBLE:
  destino.on_hand += received_quantity
  destino.available += received_quantity

REINGRESAR_BLOQUEADO:
  destino.on_hand += received_quantity
  destino.blocked += received_quantity
  destino.available no aumenta

CONFIRMAR_MERMA:
  no se acredita stock en destino
  se registra Kardex/resultado de recepción
```

Recepción parcial:

```text
final_receipt = false
-> RECIBIDO_PARCIAL
```

Cierre con faltante:

```text
final_receipt = true
quantity_received < quantity_shipped
-> COMPLETADO_CON_DISCREPANCIA
missing_quantity > 0
```

Nunca se acredita una cantidad no recibida físicamente.

## 13.9. TTL de reserva

El TTL continúa configurable por entorno/canal. Expirar una reserva reduce `reserved`, no `blocked`.

---

# 14. Idempotencia de inventario

Toda mutación externa de Inventario utiliza:

```http
Idempotency-Key: <valor-estable>
X-Correlation-Id: <uuid>
```

y el request incluye:

```text
operation_id
```

Semántica contractual:

```text
misma identidad idempotente
+
mismo payload semántico
=
retry legítimo
=
se reutiliza el resultado conocido sin repetir efectos
```

Por tanto, un retry no debe:

- crear una segunda reserva;
- consumir dos veces;
- liberar dos veces;
- duplicar movimientos de Kardex.

Si la misma identidad idempotente se reutiliza para una intención diferente:

```text
409
IDEMPOTENCY_CONFLICT
```

sin ejecutar nuevos efectos.

No se utiliza:

```text
OPERACION_DUPLICADA
```

para representar un retry legítimo.

`correlation_id` sirve para trazabilidad y no sustituye `Idempotency-Key` ni `operation_id`.

La implementación puede persistir un fingerprint/hash semántico para detectar reutilización conflictiva, pero ese detalle no forma parte del contrato externo.

# 15. Retail

Retail **no** consume inventario por una venta.

Flujo comercial:

```text
Retail -> Ventas/Postventa -> Inventario
```

Por tanto, Retail no recibe:

```text
inventario:reservar
inventario:consumir
inventario:liberar
inventario:reintegrar
inventario:conciliar-offline
```

Sí recibe capacidades físicas acotadas:

```text
inventario:incidencias:reportar
inventario:incidencias:resolver
```

Estas capacidades no convierten a Retail en owner del saldo. Retail reporta el hecho y la resolución/acta; `inventory-svc` valida invariantes, aplica el movimiento y registra Kardex.

En modo offline:

```text
Retail bloquea localmente la UX de la tienda
-> encola la venta/incidencia
-> al recuperar conexión sincroniza
```

Una venta offline se envía primero a Ventas/Postventa y **Ventas** solicita la conciliación de Inventario. Una incidencia física puede sincronizarse directamente Retail -> Productos utilizando su identidad idempotente.

---

# 16. Chatbot

## Acuerdo y estado

A16 (respuesta de G6 y aceptación de G3) y A17 (aceptación expresa de G3 de D1–D3) están **ACEPTADOS DOCUMENTALMENTE**; véanse [Docs #87](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-docs/issues/87) y la [alineación consolidada](../../integraciones/ALINEACION_CHATBOT.md). Esto registra aceptación bilateral del acuerdo documental, pero no acredita implementación, despliegue, grants G7 ni homologación HTTP real. Docs #87 sigue abierto para auditar la propagación.

El corte incluye diez operaciones: `GET /productos`, `GET /productos/{productoId}`, `GET /categorias`, `GET /marcas`, `GET /precios`, `GET /promociones`, `POST /promociones/evaluar`, `POST /cupones/validar`, `GET /recomendaciones` y `GET /inventario/disponibilidad/comercial`. Se incluyen además `GET /precios/skus/{sku}` para consulta individual y `POST /inventario/disponibilidad/comercial/verificar` para cantidad. Catálogo, Pricing e Inventario se consultan separadamente; las variantes/SKU se resuelven desde el detalle y los batch respetan hasta 100 SKU según OpenAPI. El detalle interno de inventario y Combos quedan fuera del acceso Chatbot de este corte.

## Responsabilidades y límites comerciales

- **G3 Chatbot:** adapta las llamadas de su BFF, presenta precio y disponibilidad conforme al contrato y crea/continúa el pedido mediante G5. En este corte envía `channel_id=CHATBOT`, `fulfillment.mode=ENVIO_DOMICILIO` y no envía `fulfillment_ref` ficticio. La respuesta del POST usa `items[].result` y `binding=false`; es informativa y no reserva.
- **G6 Productos y Ofertas:** conserva ownership de catálogo, precios, promociones, cupones e inventario. El GET comercial no revela cantidades ni ubicaciones internas.
- **G5 Ventas:** conserva pedido, pago, checkout y orquestación de reserva efectiva. Evaluar promociones no crea pedido ni reserva; validar cupón no consume usos.
- **G7 Seguridad:** administra registro/grant de scopes y provisión de credenciales.

G6 ratificó siete scopes para `modulo-chatbot` con audiencia `api-productos`: `catalogo:leer`, `precios:leer`, `promociones:leer`, `promociones:evaluar`, `cupones:validar`, `recomendaciones:leer` e `inventario:disponibilidad:leer`. Ratificación no significa concesión efectiva. Llamadas reales usan `serviceBearer`, scope de la operación, allowlist y `X-Correlation-Id` con formato UUID.

El GET comercial usa los estados `DISPONIBLE`, `STOCK_BAJO`, `AGOTADO` e `INDETERMINADO`. Un `INDETERMINADO` válido nunca equivale a agotado o «pocas unidades». Una respuesta incompleta/incompatible se trata como disponibilidad no obtenida: no agregar al carrito ni continuar checkout. `401`, `403`, `422`, `429` y `503` conservan semántica contractual; respetar `Retry-After` en `429` cuando exista. La homologación HTTP real requiere `MODULES_MODE=http` separado de `fake` y evidencia reproducible que identifique entorno, servicios, versiones, SHA y autenticación. B3/B4/B6/B7/B8 y política de caché no son vigentes; matrices proveedor B9/B10 siguen pendientes.

---

# 17. Marketplace

Marketplace sigue el mismo patrón contractual de canal:

- consulta Productos y Ofertas;
- crea el pedido mediante Ventas/Postventa;
- no muta Inventario directamente.

La alineación operativa H4 de G1 se documenta en el [Acuerdo G1–G6](../../integraciones/ACUERDO_G1_G6_H4_2026-10-20.md) y [ALINEACION_MARKETPLACE](../../integraciones/ALINEACION_MARKETPLACE.md). G6 acepta M-01–M-09 y puede implementar capacidades de su ownership; el BFF/carrito/checkout/pedido/pago siguen bajo ownership G1/G5 según corresponda. Contrato ejecutable: OpenAPI; la documentación no acredita runtime, grant, despliegue ni E2E.

---

# 18. Integración con Despacho

## 18.1. Delimitación de responsabilidades

Productos y Ofertas es owner de los datos físicos propios del SKU.

Despacho es owner de:

- empaque;
- agrupación logística;
- cantidad de paquetes;
- volumen operativo del despacho;
- capacidad de transporte.

Productos no debe decidir ni persistir `tipoEmpaque` como parte del contrato logístico compartido.

---

## 18.2. Datos físicos por SKU

Campos mínimos:

```text
sku
estado
pesoKg
dimensionesCm.largo
dimensionesCm.ancho
dimensionesCm.alto
actualizadoEn
```

El volumen puede ser calculado por Despacho:

```text
volumenUnitarioM3 =
(dimensionesCm.largo / 100) *
(dimensionesCm.ancho / 100) *
(dimensionesCm.alto / 100)
```

---

## 18.3. Consulta en lote

```http
POST /api/v1/productos/datos-fisicos/consulta
```

Consumidor:

```text
modulo-despacho
```

Request:

```json
{
  "skus": [
    "POL-NEG-M",
    "ZAP-RUN-42"
  ]
}
```

Respuesta conceptual:

```json
{
  "productos": [
    {
      "sku": "POL-NEG-M",
      "estado": "ACTIVO",
      "pesoKg": 0.25,
      "dimensionesCm": {
        "largo": 30,
        "ancho": 25,
        "alto": 3
      },
      "actualizadoEn": "2026-09-27T12:00:00Z"
    }
  ],
  "noEncontrados": []
}
```

La semántica bilateral H-G2-01/02/03 quedó homologada el 2026-11-02; véase el [acuerdo G2–G6 H4](../../integraciones/ACUERDO_G2_G6_H4_2026-11-02.md). OpenAPI `0.6.0-rc.3` sigue siendo candidata y el endpoint conserva estado `provisional`; homologación no acredita implementación ni despliegue.

Seguridad: `serviceBearer`, cliente `modulo-despacho`, `aud=api-productos`, scope `productos:fisicos:leer` y `pending-security-registration` hasta evidencia de grant G7.

El request acepta de 1 a 100 SKU únicos. Los SKU son opacos y se preservan literalmente. En un `200`, cada solicitado aparece exactamente una vez entre `productos[]` y `noEncontrados[]`; esta última lista significa ausencia de identidad, no estado comercial. G6 admite `ACTIVO`, `INACTIVO` y `BORRADOR`; G2 aplica F-01/F-02 y conserva cantidades agrupadas. La consulta no cambia inventario, precio ni pedido.

Un perfil existente con peso, dimensión o `actualizadoEn` ausente/inválido produce `422 DATOS_FISICOS_INCOMPLETOS`, con `details.skusAfectados` requerido y sin éxito parcial. Consultar `sku_base` de un producto con variantes produce `422 SKU_INVALIDO` y rechaza el lote íntegro; solo para este caso el mismo detalle es obligatorio e identifica todos y únicamente los SKU base afectados, literales, únicos y en orden de solicitud. Un `SKU_INVALIDO` estructural ordinario no requiere dicho detalle. Fallos técnicos observables de conexión, timeout, PostgreSQL o dependencia responden `503 SERVICIO_NO_DISPONIBLE`, sin detalles internos.

F-01: solo `ACTIVO` y perfil válido da cotización exacta; G2 usa `422 DESP_ERROR_PRODUCTO_NO_ELEGIBLE` para `INACTIVO`/`BORRADOR`. F-02: esos estados no son rechazo automático cuando Ventas solicita despacho de pedido declarado pagado, preparado y listo, sujeto a perfil y demás validaciones logísticas; esto no habilita venta ni cambia activación G6. El padre con variantes no tiene perfil físico propio ni se vuelve despachable. D-G2-01 define el estado efectivo del SKU: variante `ACTIVA` refleja estado del padre (`ACTIVO`, `INACTIVO`, `BORRADOR`), variante `INACTIVA`/`BORRADOR` conserva su estado; no modifica persistencia o reglas de activación. D-G2-02 y su precedencia para lotes mixtos están homologadas bilateralmente; consultar [acuerdo G2–G6](../../integraciones/ACUERDO_G2_G6_H4_2026-11-02.md).

---

# 19. Seguridad y Usuarios

Productos y Ofertas adopta como fuente contractual de identidad el `specs/openapi.yaml` y el `specs/kit-integracion.md` publicados por **Seguridad y Usuarios**.

## 19.1. Identidad técnica del módulo

```text
client_id = modulo-productos
```

Scopes que Seguridad concede a `modulo-productos` para consumir la API de Seguridad:

```text
tokens:introspeccion
roles:leer
```

Estos scopes pertenecen a la API de Seguridad. No deben confundirse con los scopes que otros módulos utilizan para invocar `api-productos`.

---

## 19.2. Rol oficial del personal comercial

Seguridad publica el siguiente código de rol global:

```text
GESTOR_COMERCIAL
```

Su perfil contractual es:

```text
Administra catálogo, precios y promociones
```

Por tanto, Productos y Ofertas utiliza `GESTOR_COMERCIAL` como rol global para las operaciones administrativas de catálogo, taxonomía comercial, precios, promociones, cupones, combos, recomendaciones y SEO cuando corresponda.

Los roles viajan en el claim:

```text
roles
```

El claim `permisos` de Seguridad contiene permisos propios del módulo de Seguridad; Productos y Ofertas **no espera que Seguridad publique permisos de negocio internos como `PRICING_READ`, `PRICING_WRITE` o equivalentes**. La autorización de negocio se resuelve con `roles` y, cuando se requiera granularidad adicional, con datos/capacidades propias del módulo.

Un perfil que no forme parte de los seis roles globales de Seguridad —por ejemplo, un responsable operativo de inventario— puede mantenerse como perfil local asociado al `sub` del usuario, sin inventar un nuevo rol global.

---

## 19.3. Validación ordinaria de JWT de usuario

La validación normal de JWT se realiza **localmente** mediante JWKS cacheado.

Endpoints de Seguridad:

```http
GET /api/v1/auth/.well-known/openid-configuration
GET /api/v1/auth/.well-known/jwks.json
```

La aplicación valida firma, emisor y expiración de acuerdo con el contrato de Seguridad. Descargar el JWKS en cada request está prohibido; debe utilizarse caché y respetarse el `kid` durante rotaciones.

Para operaciones ordinarias del Gestor Comercial no se llama a introspección.

---

## 19.4. Introspección para cambios de precio

El kit de Seguridad establece que las operaciones sensibles usan introspección y documenta explícitamente **cambiar un precio** como operación sensible. Además, la tabla de scopes asigna `tokens:introspeccion` a Productos y Ofertas para **autorizar cambios de precio**.

En el contrato vigente de este módulo, las mutaciones que actualizan o programan precios, así como la admisión de la importación exclusiva de Pricing, deben introspeccionar el token de usuario antes de ejecutar/admitir el cambio:

```http
POST /api/v1/auth/introspeccion
```

La llamada se realiza con un token de servicio de `modulo-productos` que incluya:

```text
tokens:introspeccion
```

Si la respuesta contiene:

```json
{ "activo": false }
```

la operación se deniega.

Las lecturas y las operaciones administrativas no clasificadas como sensibles continúan con validación local mediante JWKS. Si Seguridad amplía en el futuro el conjunto de operaciones sensibles aplicables a Productos y Ofertas, este contrato y OpenAPI deben versionarse antes de exigir una nueva introspección.

---

## 19.5. Tokens de servicio emitidos por Seguridad

Productos obtiene su token para consumir APIs externas mediante:

```http
POST /api/v1/auth/token
```

con:

```text
grant_type=client_credentials
client_id=modulo-productos
```

Los secretos reales no forman parte de este repositorio.

Seguridad también emite scopes definidos por APIs de otros módulos. Para un token de servicio destinado a Productos y Ofertas, la audiencia contractual es:

```text
api-productos
```

El token técnico recibido por esta API debe validar, como mínimo:

```text
iss
aud contiene api-productos
tipo = servicio
exp vigente
scope requerido por la operación
```

Los scopes viajan en el claim `scope`, separados por espacios.

---

# 20. Autenticación de la API de Productos

OpenAPI define dos esquemas conceptuales:

```text
serviceBearer
userBearer
```

## `serviceBearer`

JWT técnico para comunicación módulo-a-módulo. Debe estar emitido por Seguridad, identificar al módulo cliente en `sub`, declarar `tipo=servicio`, incluir `api-productos` en `aud` y contener el scope exigido por la operación cuando exista `x-required-scope`.

## `userBearer`

JWT humano emitido por Seguridad. Para administración comercial se comprueba el rol `GESTOR_COMERCIAL`; los perfiles operativos locales se resuelven dentro de Productos y Ofertas usando el `sub`.

Las operaciones públicas SEO no requieren autenticación.

---

# 21. Scopes propios de `api-productos`

La consulta privada de contexto SKU para Pricing es `GET /api/v1/productos/skus/{sku}/contexto`, operación `obtenerContextoSku` de [OpenAPI](openapi.yaml). Reutiliza el DTO `PricingCatalogContext`, distingue SKU inexistente (`404 SKU_NO_ENCONTRADO`) de existente inactivo/inelegible (`200` con flags), y conserva `503` técnico y `401/403`. Identidad aprobada internamente por Marco: `modulo-productos`, tipo `servicio`, `aud=api-productos`, scope `catalogo:leer`; G7 debe confirmar grant y credenciales. La identidad es compartida por G6, no individualiza Catálogo ni Pricing. Transporte HTTP privado, red restringida, autorización por operación y JWT validado; no exponer mediante Gateway ni confiar en cabeceras arbitrarias. Las allowlists comerciales permanecen intactas y no se acredita implementación por esta documentación.

La audiencia técnica es:

```text
api-productos
```

La línea base conserva **16 scopes** técnicos. El candidato `0.6.0-rc.3` incluye el permiso propuesto `inventario:operaciones:leer` (uso exclusivo `modulo-ventas`) sin incluirlo artificialmente entre esos 16. Su registro y concesión efectivos continúan pendientes de G7. El cliente de servicio debe superar `iss`, `aud`, `tipo`, `exp`, scope y `x-allowed-client-ids` de la operación.

| Scope | Operaciones | Clientes previstos |
|---|---|---|
| `catalogo:leer` | Consultas comerciales y consulta privada `obtenerContextoSku`, con autorización por operación | Marketplace, Chatbot, Retail en comerciales; `modulo-productos` para `obtenerContextoSku`, pendiente de grant G7 |
| `precios:leer` | Solo consultas `GET`; no autoriza actualizar ni programar precios | Marketplace, Chatbot, Retail; lectura interna Catálogo (`modulo-productos`) aprobada, grant G7 pendiente |
| `promociones:leer` | Consultar promociones | Marketplace, Chatbot, Retail |
| `promociones:evaluar` | Evaluar promociones | Marketplace, Chatbot, Retail |
| `cupones:validar` | Validar cupón | Marketplace, Chatbot, Retail |
| `recomendaciones:leer` | `GET /recomendaciones` (`obtenerRecomendaciones`) | Allowlist de operación: Marketplace, Chatbot, Retail; registro pending-security: solo Chatbot |
| `combos:leer` | Detalle/disponibilidad informativa de combos | Sin concesión externa inicial |
| `inventario:disponibilidad:leer` | Consultar disponibilidad | Marketplace, Chatbot, Retail, M1/Ventas, M2/Postventa |
| `inventario:reservar` | Crear reserva | Ventas |
| `inventario:consumir` | Confirmar consumo | Ventas |
| `inventario:liberar` | Liberar reserva | Ventas |
| `inventario:reintegrar` | Reintegrar retorno físico aceptado | M2/Postventa (F3), M1/Ventas (otros motivos contractuales) |
| `inventario:conciliar-offline` | Conciliar venta Retail offline | Ventas |
| `inventario:incidencias:reportar` | Reportar cuarentena física | Retail |
| `inventario:incidencias:resolver` | Resolver incidencia/acta | Retail |
| `productos:fisicos:leer` | Consultar peso/dimensiones | Despacho |

**Scope adicional candidato fuera de la lista heredada:** `inventario:operaciones:leer` permite a `modulo-ventas` consultar `GET /api/v1/inventario/operaciones/{operationId}`. Estado `pending-security-registration` en OpenAPI; no constituye un grant emitido.

Matriz exacta solicitada:

```text
modulo-marketplace:
  catalogo:leer
  precios:leer
  promociones:leer
  promociones:evaluar
  cupones:validar
  inventario:disponibilidad:leer

modulo-chatbot:
  catalogo:leer
  precios:leer
  promociones:leer
  promociones:evaluar
  cupones:validar
  recomendaciones:leer
  inventario:disponibilidad:leer

modulo-retail:
  catalogo:leer
  precios:leer
  promociones:leer
  promociones:evaluar
  cupones:validar
  inventario:disponibilidad:leer
  inventario:incidencias:reportar
  inventario:incidencias:resolver

modulo-ventas:
  inventario:disponibilidad:leer
  inventario:reservar
  inventario:consumir
  inventario:liberar
  inventario:reintegrar
  inventario:conciliar-offline

modulo-postventa:
  inventario:disponibilidad:leer
  inventario:reintegrar

modulo-despacho:
  productos:fisicos:leer
```

Los scopes de `modulo-postventa` (`inventario:disponibilidad:leer` y `inventario:reintegrar`) están pendientes de registro y concesión efectiva de G7; esta matriz expresa el cliente previsto, no un grant emitido.

`combos:leer` existe contractualmente, pero permanece sin `client_id` externo hasta que exista un consumidor documentado.

Toda operación técnica declara:

```text
x-service-audience: api-productos
x-required-scope: <scope exacto>
x-scope-registration-status: pending-security-registration
```

Denegaciones:

```text
401 -> TOKEN_INVALIDO
403 -> SCOPE_INSUFICIENTE
```

---

# 22. SEO

## 22.1. Metadatos

```http
GET /api/v1/seo/{slug}
```

Lectura pública.

Productos y Ofertas conserva la metadata de negocio y SEO correspondiente.

---

## 22.2. Resolución de slug anterior

```http
GET /api/v1/seo/resoluciones/{slugAnterior}
```

Productos resuelve:

```text
slugAnterior -> slugActual
```

Marketplace decide cómo ejecutar el HTTP `301`.

---

## 22.3. Resolución previa del slug al crear categoría

Antes de completar una creación administrativa de categoría:

```http
POST /api/v1/seo/categorias/slug/resolver
```

recibe el nombre y devuelve la propuesta normalizada final, incluyendo sufijo incremental cuando existe una colisión en ese momento.

Después, el gestor confirma visualmente la URL y la creación usa:

```text
slugConfirmado
```

en `POST /api/v1/categorias`.

La resolución previa **no reserva** el slug. Por ello la creación revalida unicidad. Si otro proceso ocupa el slug entre ambos pasos:

```text
409 SLUG_DUPLICADO
```

y el cliente debe volver a resolver. El servidor no sustituye silenciosamente el slug ya confirmado por otro valor.

---

# 23. Manejo de errores

Fuente canónica:

```text
contratos/http/catalogo-errores.md
```

Todos los errores HTTP del módulo utilizan:

```http
Content-Type: application/problem+json
```

con semántica RFC 7807.

Schema conceptual:

```json
{
  "type": "/errores/stock-insuficiente",
  "title": "Stock insuficiente",
  "status": 409,
  "detail": "No existe disponibilidad suficiente.",
  "instance": "/api/v1/inventario/reservas",
  "code": "STOCK_INSUFICIENTE",
  "correlationId": "uuid",
  "details": {}
}
```

En OpenAPI:

- `Problem.code` referencia `ErrorCode`;
- el enum global contiene los códigos publicados;
- cada operación restringe el subconjunto aplicable mediante `x-error-codes`;
- `SIN_AUTORIZACION` no forma parte de `ErrorCode`;
- `OPERACION_DUPLICADA` no forma parte de `ErrorCode`.

Reglas de seguridad:

```text
401 -> TOKEN_INVALIDO
403 -> SCOPE_INSUFICIENTE
```

Regla de idempotencia:

```text
misma identidad + distinta intención
-> IDEMPOTENCY_CONFLICT
```

Cierres HTTP relevantes de la línea base `0.4.0` / catálogo `0.4.0`:

```text
TIPO_PRODUCTO_NO_ENCONTRADO           -> 404
TIPO_PRODUCTO_INVALIDO                -> 422
PRODUCTO_NO_ADMITE_VARIANTES          -> 409
SLUG_DUPLICADO                        -> 409
OPERACION_MAESTRA_NO_ENCONTRADA       -> 404
AUDITORIA_PRECIO_NO_ENCONTRADA        -> 404
LIMITE_EXPORTACION_AUDITORIA_EXCEDIDO -> 422
```

Los consumidores ramifican por:

```text
code
```

No por:

```text
title
detail
```

Un resultado comercial negativo puede ser una respuesta normal y no un error de transporte. Ejemplo: `POST /cupones/validar` puede responder `200` con un `code` de no aplicabilidad definido por `CodigoRechazoCupon`.

# 24. Códigos HTTP

Convención general:

| Código | Uso |
|---|---|
| `200` | consulta correcta |
| `201` | creación síncrona finalizada |
| `202` | comando asíncrono aceptado |
| `400` | request inválido |
| `401` | autenticación ausente/inválida |
| `403` | autorización/scope insuficiente |
| `404` | recurso inexistente |
| `409` | conflicto de estado, versión o idempotencia |
| `422` | regla de negocio impide procesar la solicitud |
| `429` | límite de solicitudes cuando corresponda |
| `500` | error inesperado |
| `503` | servicio o dependencia temporalmente no disponible |

La definición exacta por operación está en OpenAPI.

---

# 25. Concurrencia

## Inventario

Mutaciones por:

```text
(sku, location_id)
```

deben impedir:

- stock negativo;
- doble consumo;
- sobre-reserva.

Los ajustes absolutos utilizan:

```text
stock_version
```

cuando corresponda.

---

## Pricing

Las escrituras concurrentes utilizan:

```text
price_version
```

---

## Catálogo / Bulk

Se utiliza:

```text
catalog_version
```

cuando una escritura dependa de una lectura previa.

---

# 26. Mensajería asíncrona relevante

Fuente canónica:

```text
contratos/eventos/asyncapi.yaml
```

Referencia humana:

```text
contratos/eventos/catalogo-eventos.md
```

La línea base histórica AsyncAPI `0.5.0` documentó **39 mensajes lógicos**. El contrato ejecutable candidato AsyncAPI `0.6.0-rc.4` contiene **40 canales y 40 mensajes**, incluido `inventory.reservation.rejected`, sin que esa cifra demuestre publicación real de eventos.

Entre los mensajes externos/integradores más relevantes están:

```text
taxonomy.category.updated
taxonomy.product-type-schema.changed
taxonomy.characteristic-value.updated

catalog.product.deactivated
catalog.sku.deactivated

pricing.price.changed

inventory.stock.changed
inventory.stock.adjusted

inventory.reservation.created
inventory.reservation.released
inventory.reservation.expired
inventory.reservation.consumed

inventory.consumption.completed
inventory.consumption.rejected

promotions.coupon.consumption.completed
promotions.coupon.consumption.rejected
```

También están formalizados los comandos/resultados internos de Bulk y la baja segura de entidades maestras. El flujo de baja segura cubre `CATEGORY`, `BRAND`, `CHARACTERISTIC_VALUE`, `PRODUCT_TYPE` y `PRODUCT_TYPE_CHARACTERISTIC`.

El envelope, payload, productor, consumidores, `schema_version`, `operation_id`, `correlation_id` y semántica `at-least-once` pertenecen al AsyncAPI.

P2 fija los nombres físicos de exchanges, queues, retry y DLQ en:

```text
contratos/eventos/rabbitmq-topologia.md
contratos/eventos/asyncapi.yaml
```

Los valores de entorno (host, credenciales, TLS y tamaño del cluster) siguen siendo configuración de infraestructura.
# 27. Resultados de Inventario

## Reserva/consumo/liberación

Se conserva el contrato asíncrono vigente:

```text
inventory.reservation.created
inventory.reservation.consumed
inventory.reservation.released
inventory.reservation.expired
inventory.consumption.completed
inventory.consumption.rejected
```

`202 Accepted` no equivale a finalización.

## Incidencias, reintegro y conciliación offline

Las cuatro capacidades añadidas en `0.4.0` devuelven un resultado HTTP autoritativo después de la transacción local:

```text
POST /inventario/incidencias                         -> 201
POST /inventario/incidencias/{id}/resolver           -> 200
POST /inventario/reintegros                          -> 200
POST /inventario/conciliaciones-offline              -> 200
```

No se crean nombres asíncronos nuevos solo para duplicar ese resultado.

Después del commit, Inventario puede publicar los hechos ya existentes:

```text
inventory.stock.changed
inventory.stock.adjusted
```

cuando corresponda.

Correlación/idempotencia externa:

```text
operation_id
Idempotency-Key
X-Correlation-Id
order_id cuando aplique
external_incident_id / offline_sale_id / source_ref cuando aplique
```

---

# 28. Devoluciones y reintegro físico

El ownership comercial de la devolución pertenece a Ventas/Postventa. Para F3, Postventa (M2) es el invocador directo del reintegro; la aprobación comercial permanece separada de la recepción física.

Estados comerciales como:

```text
SOLICITADA
EN_EVALUACION
APROBADA
```

no modifican por sí solos Inventario.

El reintegro F3 se habilita únicamente para las unidades físicamente recibidas y aptas que Postventa confirma, nunca por la aprobación comercial sola. M2 obtiene `items[].sku` de la línea original del pedido de Ventas y no lo infiere desde `productoId`. Cada operación usa el payload canónico `operation_id`, `order_id`, `source_ref`, `reason: DEVOLUCION_ACEPTADA` y `lines[]` (`sku`, `quantity`, `location_id`). `location_id` continúa pendiente: no se inventa UUID, código ni estrategia de resolución. Reintentos idénticos reutilizan `operation_id` y payload; cada recepción parcial nueva tiene otro `operation_id`, sin duplicar Kardex. La respuesta exitosa es `200` con `status: COMPLETED`.

Entonces M2 invoca:

```http
POST /api/v1/inventario/reintegros
scope: inventario:reintegrar
client_id: modulo-postventa
```

La autenticación usa `client_credentials`, audiencia `api-productos` y el scope correcto; los grants efectivos de G7 siguen pendientes. Para CAMBIO, M2 puede usar el GET detallado como lectura informativa, sin reserva ni garantía futura. Reservar, consumir y liberar reemplazos requieren acuerdo separado. G5 no comprometió una integración funcional o E2E para el 14/10/2026. Inventario registra Kardex e idempotencia.

Un producto devuelto que no sea vendible no se reintegra como `available`. Puede originar una incidencia física/cuarentena según el proceso operativo correspondiente.

---

# 29. Cancelaciones

La operación depende del estado real del Inventario.

## Antes del consumo

Si la reserva sigue `ACTIVA`:

```text
anulación / PAGO_NO_COMPLETADO
-> inventario:liberar
```

La liberación:

```text
reserved -= quantity
on_hand no cambia
blocked no cambia
```

## Después del consumo

Si la reserva ya está `CONSUMIDA`:

```text
NO liberar reserva
```

Una anulación comercial post-consumo puede provocar reembolso/extorno, pero **no incrementa stock automáticamente**.

Solo si las unidades retornan físicamente y Postventa (M2) confirma su recepción y aptitud; M1 conserva acceso al endpoint para los otros motivos contractuales:

```text
-> inventario:reintegrar
```

Productos y Ofertas no decide el reembolso ni el estado comercial final del pedido.

---

# 30. `customer_ref`

Seguridad y Usuarios es owner de la identidad del cliente.

Contrato definitivo P1:

```text
customer_ref = claim sub del token de acceso (tipo=acceso) emitido por Seguridad
formato = UUID
```

Reglas:

- el canal obtiene `customer_ref` del `sub` del cliente autenticado;
- Ventas/Postventa persiste exactamente ese mismo valor como referencia del cliente del pedido;
- en el contrato actual de Ventas, `contacto.clienteId` debe homologarse a este valor;
- al consumir/restituir cupón, Ventas reutiliza el valor persistido en el pedido, no el token que exista en ese momento;
- el `sub` de un token de servicio (`modulo-chatbot`, `modulo-ventas`, etc.) **nunca** es `customer_ref`;
- un cliente anónimo utiliza `customer_ref=null`;
- si el cupón posee `max_usos_por_cliente`, `customer_ref=null` produce `CUSTOMER_REF_REQUERIDO`;
- Productos conserva la referencia como identificador opaco; no consulta ni replica perfil, documento, dirección, correo o teléfono.

Ejemplo:

```text
Security access token:
sub = 11111111-1111-1111-1111-111111111111

Productos:
customer_ref = 11111111-1111-1111-1111-111111111111

Ventas:
contacto.clienteId = 11111111-1111-1111-1111-111111111111
```

---


# 31. Contratos P1 cerrados

## 31.1. Chatbot — A5

Chatbot debe consumir las rutas publicadas de Productos:

```text
GET  /api/v1/productos
GET  /api/v1/productos/{productoId}
GET  /api/v1/categorias
GET  /api/v1/marcas
GET  /api/v1/precios
GET  /api/v1/inventario/disponibilidad
GET  /api/v1/promociones
POST /api/v1/promociones/evaluar
POST /api/v1/cupones/validar
GET  /api/v1/recomendaciones
```

La ruta:

```text
/recomendaciones/candidatos
```

no es contrato. Se reemplaza por:

```text
GET /recomendaciones?productoId=...&canal=CHATBOT
```

Los cuerpos de Productos conservan nombres contractuales `snake_case`, por ejemplo:

```text
channel_id
coupon_code
customer_ref
lines[].quantity
```

El BFF del Chatbot puede exponer otro naming a su frontend, pero debe traducir en el adaptador de integración.

## 31.2. Chatbot — A6

Chatbot no consume `/productos/datos-fisicos/consulta`.

Flujo definitivo:

```text
Chatbot
  -> Despacho: POST /api/v1/cotizaciones
     destino + lineas[{sku,cantidad}]
        -> Despacho
           -> Productos: POST /api/v1/productos/datos-fisicos/consulta
```

Productos entrega kg/cm a Despacho. Despacho calcula peso/volumen/costo/plazo. Chatbot no mantiene `pesos_por_categoria.yaml` como fuente autoritativa.

## 31.3. Chatbot — A7

`GET /api/v1/productos` soporta:

```text
q=<texto libre>
```

A7 queda cerrado.

## 31.4. Consumo de cupón

La validación del canal sigue siendo:

```http
POST /api/v1/cupones/validar
```

y **no consume**.

Flujo definitivo:

```text
1. Ventas crea pedido CREADO.
2. Ventas espera reserva de stock confirmada.
3. Ventas fija el snapshot comercial final del cupón.
4. Antes de permitir el intento de pago, Ventas publica:
   promotions.coupon.consumption.requested
5. promotions-svc consume el uso de forma atómica e idempotente.
6. Solo con promotions.coupon.consumption.completed el checkout puede continuar al pago.
```

Idempotencia de negocio:

```text
(order_id, cupon_id) = un único consumo
```

La concurrencia sobre el último uso se serializa dentro de `promotions-svc`.

El comando lleva `effective_at`: instante contra el cual se congeló la elegibilidad comercial. Al consumir se revalidan identidad, capacidad global/cliente y coherencia; no se recalcula ni sustituye el snapshot monetario del pedido.

## 31.5. Restitución de cupón

Cuando un pedido que ya consumió cupón se cancela:

```text
modulo-ventas
  -> promotions.coupon.restoration.requested
```

`promotions-svc` consulta el consumo por `order_id`.

Resultados:

```text
RESTAURAR_EN_CANCELACION -> restored=true
NO_RESTAURAR             -> restored=false / POLICY_KEEPS_CONSUMPTION
sin consumo previo        -> restored=false / NO_CONSUMPTION
```

La restitución es idempotente y nunca incrementa el cupo por encima del consumo realmente registrado.

## 31.6. Catálogo → Pricing

La preparación inicial se realiza a nivel de **producto**, conforme a SPEC-013:

```text
catalog-svc
  -> pricing.product.initialization.requested
  -> pricing-svc
  -> pricing.product.initialization.completed | rejected
```

Payload funcional:

```text
product_id
sku_base
precio_regular
moneda
channel_id = null
motivo_cambio = ALTA_PRODUCTO
```

Pricing registra el primer precio como `CREACION`, publica posteriormente `pricing.price.changed` y devuelve la confirmación de preparación a Catálogo.

Las variantes **no reciben un precio inicial artificial**: sin override, heredan el precio del producto; el override SKU es una operación posterior de Pricing.

## 31.7. Catálogo → Inventario

Todo SKU vendible se inicializa mediante:

```text
catalog-svc
  -> inventory.sku.initialization.requested
  -> inventory-svc
  -> inventory.sku.initialization.completed | rejected
```

Aplica a:

```text
producto simple -> sku_base
producto con variantes -> cada SKU de variante
```

No aplica al padre con variantes como saldo físico vendible.

Si `default_location_id` existe, el saldo inicial es:

```text
on_hand = 0
reserved = 0
blocked = 0
available = 0
stock_version = 0
```

Si no existe ubicación predeterminada, Inventario registra la identidad del SKU y crea el saldo cuando ocurra el primer alta/ajuste en una ubicación.

Catálogo puede activar la unidad comercial solo cuando las dependencias requeridas hayan confirmado preparación.


# 32. Información que Productos no debe solicitar

## De Seguridad

No almacenar:

- contraseñas;
- hashes;
- secretos;
- sesiones internas.

## De Ventas

No asumir ownership de:

- pedido;
- pago;
- reembolso;
- comprobante;
- política comercial de devolución.

## De Despacho

No asumir ownership de:

- empaque;
- vehículo;
- repartidor;
- ruta;
- entrega;
- capacidad logística.

---

# 33. Contratos internos del módulo

Los bounded contexts de Productos y Ofertas utilizan mensajería interna.

Ejemplos:

```text
taxonomy.master.deactivation.check.requested
catalog.master.deactivation.checked
taxonomy.product-type-schema.changed
taxonomy.characteristic-value.updated

catalog.bulk.upsert.requested
catalog.bulk.upsert.completed
catalog.bulk.upsert.rejected

pricing.bulk.price.apply.requested
pricing.bulk.price.apply.completed
pricing.bulk.price.apply.rejected

inventory.bulk.stock.adjust.requested
inventory.bulk.stock.adjust.completed
inventory.bulk.stock.adjust.rejected
```

Estos contratos no deben exponerse automáticamente como API externa.

---

# 34. Bulk

`bulk-svc` coordina importaciones/exportaciones y no escribe directamente en schemas de Catálogo, Pricing o Inventario.

Principios:

- comandos idempotentes;
- `batch_id`;
- `row_id`;
- confirmación por dominio;
- reconciliación ante aplicación parcial;
- no rollback distribuido ficticio.

La cobertura HTTP administrativa de Bulk forma parte del contrato OpenAPI (`0.6.0-rc.3` candidato vigente, con línea base histórica `0.5.0`; no desplegado). La forma exacta de rutas, requests, estados y errores se toma del contrato ejecutable; este documento conserva únicamente las reglas de ownership y coordinación.

---

# 35. Auditoría de precios

Price Audit conserva el historial inmutable de cambios de precio.

No se expone como parte de los contratos de canales; su superficie es administrativa.

OpenAPI (`0.6.0-rc.3` candidato / baseline histórico `0.5.0`) publica:

```text
GET  /api/v1/auditoria-precios
GET  /api/v1/auditoria-precios/{auditId}
POST /api/v1/auditoria-precios/exportaciones
GET  /api/v1/auditoria-precios/exportaciones/{exportId}
GET  /api/v1/auditoria-precios/exportaciones/{exportId}/archivo
```

Reglas:

```text
CSV <= 100000 filas
PDF <= 500 filas
```

Si el resultado supera el límite del formato, la solicitud es semánticamente inválida para exportación:

```text
422 LIMITE_EXPORTACION_AUDITORIA_EXCEDIDO
```

y no se crea un trabajo de exportación.

Un registro de auditoría inexistente devuelve:

```text
404 AUDITORIA_PRECIO_NO_ENCONTRADA
```

Los trabajos/archivos de exportación mantienen sus identidades y estados definidos por OpenAPI. La bitácora continúa siendo append-only.

---

# 36. Versionado

## HTTP

Prefijo estable:

```text
/api/v1
```

Versiones de referencia (sin confundir contrato con ejecución):

```text
OpenAPI 3.1.0
info.version = 0.6.0-rc.3  # contrato HTTP candidato
baseline histórico = 0.5.0
AsyncAPI 3.0.0
info.version = 0.6.0-rc.4  # 40 canales / 40 mensajes
```

La candidata aún requiere implementación, transición compatible y pruebas E2E; no sustituye automáticamente un contrato consumido en producción.

Un cambio incompatible requiere nueva versión.

---

## Eventos

Todo mensaje debe incorporar:

```text
schema_version
```

Cambios rompientes requieren nueva versión del schema o del canal contractual.

---

## Cambios compatibles

- añadir campo opcional;
- añadir nuevo código de error documentado;
- ampliar una respuesta sin romper consumidores tolerantes.

## Cambios incompatibles

- eliminar o renombrar campos;
- convertir opcional en obligatorio;
- cambiar semántica;
- cambiar identidad;
- cambiar unidad;
- cambiar regla de idempotencia.

---

# 37. Trazabilidad principal

| Contrato | Fuente funcional |
|---|---|
| Catálogo | SPEC-003 / SPEC-004 |
| Categorías | SPEC-008 |
| Marcas | SPEC-011 |
| Pricing | SPEC-013 |
| Promociones | SPEC-006 |
| Cupones | SPEC-005 |
| Recomendaciones | SPEC-007 |
| Combos | SPEC-002 |
| Inventario | SPEC-015 |
| SEO | SPEC-012 |
| Bulk | SPEC-001 |
| Auditoría de precios | SPEC-014 |
| Dashboard inventario | SPEC-016 |

---

# 38. Estado de integración por contraparte

| Contraparte | Estado en `0.4.0` | Definición vigente |
|---|---|---|
| Seguridad y Usuarios | Matriz cerrada; registro externo pendiente | 16 scopes definidos bajo `api-productos`; no se afirma concesión hasta que G7 lo registre |
| Ventas/Postventa | P-01–P-09 homologados documentalmente el 13/10/2026; grants G7 e implementación pendientes | M1 orquesta reserva/consumo/liberación; M2 invoca reintegro F3; otros motivos de reintegro conservan M1 |
| Chatbot | Alineado | Lectura/evaluación; no muta inventario |
| Retail | Ownership corregido | Ventas orquesta la venta; Retail solo consulta y reporta/resuelve incidencias físicas |
| Marketplace | Alineado | Canal de lectura/evaluación; mutaciones mediante Ventas |
| Despacho | Ownership cerrado | `POST /productos/datos-fisicos/consulta`, kg/cm, `productos:fisicos:leer`; Despacho calcula logística |

---


# 39. Topología RabbitMQ P2

La topología base observada históricamente en Oracle el 2026-10-19 (RabbitMQ 4.2.9, vhost `g6-productos-ofertas`) se documenta en AsyncAPI candidata `0.6.0-rc.4`. Esta observación no acredita estado actual, homologación, adaptación de código ni conexión.

Exchanges observadas: `po.comandos.x` (topic), `po.eventos.x` (topic), `po.resultados.x` (topic), `po.sin-ruta.x` (fanout); todas durables. Colas observadas, todas quorum/durables: `po.catalogo.q`, `po.pasarela.q`, `po.promociones.q`, `po.combos.q`, `po.inventario.q`, `po.precios.q`, `po.auditoria-precios.q`, `po.ventas.q`, `po.taxonomia.q`, `po.masivos.q` y `po.sin-ruta.q`. Esta última es operativa, no comercial.

La auditoría informa 57 bindings; la correspondencia individual con el candidato permanece `PENDIENTE_VERIFICACION`. La [topología](../eventos/rabbitmq-topologia.md) y la [matriz de compatibilidad Oracle](../eventos/compatibilidad-rabbitmq-oracle.md) documentan recursos, operaciones y límites de evidencia.

`po.retry.x`, `po.dlx.x`, sus colas derivadas y claves técnicas permanecen diseño candidato **NO APROBADO, NO APROVISIONADO y BLOQUEADO**. Se conserva `RECUPERACION_DLQ_SATURADA_NO_VERIFICADA`. No se atribuyen permisos runtime ni éxito de pruebas de recuperación.

Publisher confirms, ACK manual, `mandatory`, `basic.return` y la ruta alternate conservan su semántica contractual. Publisher confirm no acredita recepción ni ACK del consumidor.

# 40. Pendientes de integración externa

Documentados en P2 (sin acreditar implementación):

- topología RabbitMQ base observada; correspondencia de bindings `PENDIENTE_VERIFICACION`, homologación/implementación pendientes;
- recepción total/parcial de traslado a almacén central;
- autorización local del Gestor Comercial con capacidad de recepción de inventario.

Pendientes externos/de implementación:

| ID | Punto | Estado |
|---|---|---|
| OPEN-01 | Registro efectivo de los 16 scopes/grants históricos de `api-productos` | Seguridad/G7; pendiente para acceso real |
| OPEN-02 | Registrar y conceder `inventario:operaciones:leer` a `modulo-ventas` (candidato `0.6.0-rc.3`) | Seguridad/G7; pendiente, no operativo por el mero OpenAPI |
| OPEN-08 | Contract tests Ventas ↔ Inventario contra `inventory-svc` real | Implementación |
| OPEN-09 | Consumer/provider tests Despacho ↔ Productos contra backends reales | Implementación |
| OPEN-14 | Sincronizar prototipos HTML con los WF definitivos | Después del freeze documental |

D-INV-01 se adoptó; su implementación no está acreditada. D-REC-01/02 y D-CAT-05/06 mantienen sus pendientes propios y no se cierran implícitamente con B1–B4. Las puertas de integración externas y runtime continúan vigentes.
# 41. Artefactos contractuales

Estructura recomendada:

```text
Productos-y-Ofertas-docs/
├── Contrato_Api.md
├── api/
│   ├── openapi.yaml
│   ├── catalogo-errores.md
│   ├── catalogo-eventos.md
│   └── kit-integracion.md
├── asyncapi/
│   └── asyncapi.yaml
├── specs/
├── hu/
├── flujos/
└── wireframes/
```

### Responsabilidades

`Contrato_Api.md`:

- explica la integración;
- ownership;
- decisiones;
- flujos;
- límites.

`contratos/http/openapi.yaml`:

- rutas;
- métodos;
- parámetros;
- DTOs;
- respuestas;
- seguridad HTTP.

`contratos/eventos/asyncapi.yaml`:

- eventos;
- comandos;
- resultados;
- canales lógicos;
- envelopes;
- schemas asíncronos;
- productores/consumidores;
- semántica de entrega.

`contratos/eventos/catalogo-eventos.md`:

- referencia humana de mensajería;
- correlación;
- idempotencia;
- retries/DLQ;
- flujos entre módulos.

`contratos/http/catalogo-errores.md`:

- códigos estables;
- aliases retirados;
- diferencias entre error HTTP y rechazo de negocio;
- gobierno de `Problem.code`.

---

# 42. Criterio de homologación

Un contrato con otro módulo se considera homologado cuando:

1. productor y consumidor están identificados;
2. ownership está claro;
3. ruta o nombre de evento está definido;
4. request/payload está versionado;
5. campos obligatorios están definidos;
6. errores/rechazos están definidos;
7. idempotencia está definida;
8. seguridad/scopes están definidos;
9. timeout/reintento está definido;
10. existen pruebas de contrato.

---

# 43. Conclusión contractual

Productos y Ofertas queda definido como owner de:

- catálogo;
- taxonomía;
- precios;
- promociones;
- cupones;
- recomendaciones;
- combos;
- inventario;
- datos físicos propios de SKU.

Los canales:

- consumen información comercial;
- consultan disponibilidad;
- no mutan directamente el inventario.

M1/Ventas:

- es owner del pedido y el pago;
- orquesta las reservas, el consumo y la liberación del pedido;
- reserva al entrar en `CREADO`;
- confirma consumo en `PAGADO`;
- libera ante pago no completado o anulación aplicable.

M2/Postventa es owner de las devoluciones y los cambios, e invoca el reintegro físico F3 cuando las unidades se recibieron y son aptas.

Despacho:

- consulta peso y dimensiones por SKU;
- define empaque y lógica logística;
- no consume ni reserva inventario.

Seguridad:

- autentica usuarios y servicios;
- publica JWKS/OpenID;
- publica los roles globales, incluido `GESTOR_COMERCIAL`;
- emite tokens de servicio con `aud` y `scope` para APIs propietarias;
- permite introspección para cambios de precio según el contrato vigente.

La línea base histórica consolidada es OpenAPI/AsyncAPI `0.5.0`; los archivos ejecutables contienen OpenAPI `0.6.0-rc.3` y AsyncAPI `0.6.0-rc.4` como candidatas. El catálogo humano de eventos corresponde a los 40 mensajes y su estado editorial no acredita despliegue.

A partir de esta versión, cualquier cambio de rutas HTTP debe realizarse primero en `contratos/http/openapi.yaml`; los cambios de mensajería deben realizarse primero en `contratos/eventos/asyncapi.yaml`; después se actualizan los documentos humanos derivados.

---

<!-- HOMOLOGACION-HTTP-0.5.0:START -->
## Homologación contractual HTTP 0.5.0

**Referencia histórica de esta homologación:** OpenAPI `0.5.0`. **Fuente HTTP ejecutable en la rama auditada:** `contratos/http/openapi.yaml` (`0.6.0-rc.3`, candidato). El contrato asíncrono candidato está en `contratos/eventos/asyncapi.yaml` (`0.6.0-rc.4`), sin afirmar despliegue.

### Catálogo comercial

```text
GET /api/v1/productos
GET /api/v1/productos/{productoId}
GET /api/v1/productos/por-slug/{slug}
```

Los consumidores de canal reciben una proyección comercial segura: no se exponen `catalog_version`, `pricing_preparado`, `inventario_inicializado`, `perfil_fisico` ni `physical_profile`.

La elegibilidad comercial requiere:

```text
ACTIVO + elegible_para_canal(producto, canal)
```

El orden publicado se limita a `NOMBRE_ASC` / `NOMBRE_DESC`.

### Retail — código de barras

```text
POST /api/v1/productos/codigos-barras/resolver
codigo_barras (string opaco) → sku
404 CODIGO_BARRAS_NO_ENCONTRADO
```

La cardinalidad inversa SKU→código(s) y la administración de la asociación continúan pendientes.

### Inventario

```text
GET /api/v1/inventario/disponibilidad
→ saldo detallado/autoritativo para Ventas/Postventa y usuarios autorizados

GET /api/v1/inventario/disponibilidad/comercial
→ Marketplace / Chatbot / Retail según su canal
→ consumidor funcional previsto: Promotions, con identidad compartida `modulo-productos`, solo `canal=MARKETPLACE` (aprobación interna 2026-11-03; grant G7 pendiente)
→ Inventory autoriza por GET + cliente + scope + canal; JWT no individualiza bounded context (red privada/configuración aíslan el origen)
→ sku + status
```

La proyección comercial no expone cantidades, ubicaciones internas ni versiones y permanece **provisional por implementación y validación pendientes**, **no** porque D-INV-01 siga abierta: la decisión fue **adoptada**. Cada contexto de cumplimiento debe mapearse internamente a una única ubicación elegible; se prohíbe sumar existencias independientes. Mapeo ausente, ambiguo o no ejecutable: `INDETERMINADO`, nunca afirmar `DISPONIBLE` o `AGOTADO` sin justificación. `POST /inventario/disponibilidad/comercial/verificar` recibe `channel_id`, `fulfillment` y `lines` y devuelve `SUFICIENTE` / `INSUFICIENTE` / `INDETERMINADO`, con `binding=false`, sin reserva ni garantía futura. Mapeo ausente es `200 INDETERMINADO`; contexto semánticamente inválido es `422 CONTEXTO_ABASTECIMIENTO_INVALIDO`.

### Recomendaciones

La allowlist de operación OpenAPI para `obtenerRecomendaciones` declara `x-allowed-client-ids` con Marketplace, Chatbot y Retail. El registro `x-security-contract.service_scopes_pending_registration.recomendaciones:leer.clients` enumera solo Chatbot, por lo que existe una discrepancia entre la allowlist de operación y el registro de scopes pendientes que requiere resolución. Ninguna allowlist prueba grant G7. La recomendación sigue a nivel `product_id`; `availability` reutiliza `EstadoStock`. El enriquecimiento `availability/current_price` permanece provisional mientras `D-REC-01/D-REC-02` sigan abiertas.

### Correlación y rate limiting

`X-Correlation-Id` continúa siendo canónico. El Gateway puede responder `429 RATE_LIMIT_EXCEDIDO` con `Retry-After`.

### Scopes

La línea base conserva 16 scopes; el candidato propone **uno adicional**, `inventario:operaciones:leer`, solo para `modulo-ventas` y pendiente de G7. El resolver de código de barras reutiliza `catalogo:leer` (sin scope propio). Una allowlist específica limita el acceso incluso si se posee un scope compartido.
<!-- HOMOLOGACION-HTTP-0.5.0:END -->

## Alineación administrativa de Promociones y Cupones

Los contratos administrativos internos de OpenAPI mantienen las rutas existentes. Al crear una promoción, `canalesHabilitados` es obligatorio, sin duplicados y con al menos un canal; omisión/vacío no significa «todos». En PATCH, omitir el campo conserva la selección y un array vacío es inválido.

`PromocionAdmin.puedeCambiarModalidad` es de solo lectura y lo calcula `promotions-svc` aplicando HU-006 CA-13. El servicio debe volver a validar inactividad, ausencia de activaciones previas, de cupones asociados y de usos históricos al aceptar el cambio. La interfaz no puede conceder ese permiso. Un consumidor anterior que no reciba el campo no presupone elegibilidad.

Los códigos de cupón se comparan después de eliminar espacios extremos y convertir letras ASCII a mayúsculas; la unicidad no depende de cómo el gestor haya escrito las mayúsculas. Los límites vacíos son `null` y los valores informados respetan las restricciones de los schemas.

Estos ajustes documentan reglas administrativas y no acreditan implementación o integración del servicio. Los enriquecimientos de recomendaciones por producto siguen sujetos a D-REC-01/02.

## Addendum contractual 0.6.0-rc.1 — Cuatro bloqueantes G6

**Decisión interna aprobada; objetivo 0.6.0-rc.1 (no desplegado).**

- `order_id` es la referencia textual opaca de Ventas; `operation_id` y `reservation_id` son UUID. No convertir `PED-*` a UUID.
- `POST /inventario/reservas`, `/confirmar` y `/liberar` responden `202` solamente cuando aceptan el comando. El éxito o rechazo se determina por resultado persistido y evento.
- Nuevos contratos provisionales: `GET /inventario/operaciones/{operationId}` (solo Ventas; scope `inventario:operaciones:leer`) y `POST /inventario/disponibilidad/comercial/verificar` (canales, consulta sin efectos).
- Nuevo evento `inventory.reservation.rejected`; resultados de reserva/consumo/liberación/expiración con datos tipados y correlación obligatoria. `order_id` conserva identidad opaca de Ventas; `operation_id` y `reservation_id` son UUID. Un `202` solo acepta una solicitud; éxito/rechazo se confirman mediante evento v2 o recuperación durable `GET /inventario/operaciones/{operationId}` sin reejecutar el comando.
- `D-INV-01`: no se suman saldos de ubicaciones independientes por defecto. Un canal obtiene `INDETERMINADO` cuando el punto único de cumplimiento no se puede resolver. `SUFICIENTE` exige una fuente de abastecimiento realizable para la cantidad completa; no supone reserva.
- Cupones: después de reserva confirmada, Ventas envía `reservation_id` y `commercial_snapshot_ref` al solicitar consumo. Los resultados de consumo se tipan y la restauración se vincula a la operación previamente consumida.
- Misma identidad/operación/payload semántico => mismo resultado y cero efectos nuevos; identidad reutilizada con payload distinto => `IDEMPOTENCY_CONFLICT`. Los eventos tienen `message_id` propio para deduplicación de transporte.
- Las transiciones pagar/expirar/liberar se serializan por reserva; se respeta `expires_at` emitido por Inventario.
- Estos contratos siguen **provisionales** hasta que la implementación, migraciones y pruebas integradas sean verificadas. No anunciar disponibilidad real antes del cierre.

## Elegibilidad comercial por canal

La política funcional comunicada aplica de igual forma a `MARKETPLACE`, `CHATBOT`, `RETAIL` y `VENTAS`: producto simple activo expone `sku_base`; producto con variantes requiere padre activo y al menos una variante activa, y solo son visibles variantes activas con padre activo. No existen asignaciones, defaults ni tablas independientes por canal. El parámetro `canal` conserva el contexto de la consulta y no otorga scopes. Elegibilidad se evalúa antes del total y la paginación; visibilidad no garantiza precio, stock ni promociones. D-CAT-05/06: `APPROVED_G6` por el acta; la conformidad de consumidores sigue pendiente cuando aplique. Para regla detallada consultar [SPEC-003 §7](../../requisitos/specs/SPEC-003-gestion-productos-crud.md).
# Nota H5 — propuesta HTTP externa

Este contrato narrativo conserva los flujos RabbitMQ/AsyncAPI H4 como histórico. La propuesta H5 de HTTP para sustituir los mensajes de G5 se mantiene separada y no altera OpenAPI `0.6.0-rc.4`: [operaciones candidatas de cupones y estado de reserva](./PROPUESTA-OPERACIONES-CUPONES-H5.md), [matriz de mensajes externos](../../integraciones/MATRIZ-EXTERNOS-ASYNCAPI-H5.md). Incluye la ruta propuesta `GET /api/v1/inventario/reservas/{reservaId}/estado`; los endpoints son candidatos, no implementados. Las operaciones HTTP de cupones encolarían internamente en `g6.promotions.commands`, sin dar credenciales de broker a G5. `202` significa admisión durable. Un `ACTIVA` con `expires_at` cumplido se informa con vigencia efectiva vencida y no habilita pago/consumo. G5 requiere confirmación final de la reserva antes del consumo de cupón. Homologación G5, scopes G7, implementación y E2E siguen pendientes.

## Adenda operativa H6 — Correcciones funcionales y carga administrada de imágenes

- **Catálogo (`POST /api/v1/productos/imagenes`):** Carga binaria `multipart/form-data` autenticada (`userBearer`, rol `GESTOR_COMERCIAL`) para PNG, JPEG y WebP de hasta 5 MiB. Devuelve `imageId`, `objectPath`, `url` HTTPS estable del bucket público `catalog-products`, `mimeType`, `sizeBytes`, `status: PENDIENTE` y `verified: true`. Las altas y nuevas URLs requieren `imageId` válido, propio, asociable y verificable (`ASOCIADA`); referencias históricas previas pueden conservarse al editar borradores sin reemplazarlas, pero la activación exige evidencia autoritativa (`images_metadata[].verified === true` / `image_verified === true`) y rechaza URLs no verificadas. Las lecturas para G1–G5 (`images: string[]`) conservan compatibilidad. Tanto la configuración y verificación remota del bucket `catalog-products` (`public: true`, límite 5 MiB) en Supabase como la aplicación de la migración SQL `0006` quedan pendientes de despliegue remoto autorizado (validadas localmente en PostgreSQL 17 descartable y storage aislado).
- **Combos (`G6-01` y `G6-02`):** `G6-01` corresponde a la consulta perceptible de situación de disponibilidad (`Ver situación de disponibilidad` -> vista dedicada sin rebote ni redirección, con retorno `Volver a definición` y estado explícito `Disponibilidad no verificable` ante falla/desconocimiento). `G6-02` corresponde a `POST /api/v1/combos/{comboId}/reactivar` (`INACTIVO -> ACTIVO`) con verificación de versión (`409 VERSION_CONFLICT`) y vigencia de SKUs componentes (`422`), sin exigir stock positivo.
- **Carga masiva (`GET /carga-masiva/productos/plantilla`, `POST /carga-masiva/productos/exportaciones`):** `plantilla` acepta `tipo=vacia|ejemplo` manteniendo las 16 columnas v2 (la fila de ejemplo advierte expresamente sustituir `categoria_id`, `marca_id` y `tipo_producto_id` por UUIDs activos de Taxonomía antes de importar). `exportaciones` acepta `alcance` (`RESULTADOS_FILTRADOS` | `CATALOGO_COMPLETO_AUTORIZADO`) y `filtros` (`q`, `estado`, `tieneVariantes`, `categoriaId`, `marcaId`, `tipoProductoIdsIncluidos`, `tipoProductoIdsExcluidos`) alineados a `listarProductosAdministracion`.
- **Taxonomía (`POST /api/v1/caracteristicas`):** Acepta opcionalmente `valores` para características de tipo `LISTA` y los persiste atómicamente junto a la característica en una sola transacción, manteniendo compatibilidad si el campo se omite.
- **Precios (`POST /api/v1/precios/importaciones/prevalidar`, `POST /api/v1/precios/importaciones`):** Flujo CSV UTF-8 (máx. 1 MiB, 8 columnas canónicas: `sku,channelId,priceVersion,precioRegular,accionPrecioOferta,precioOferta,moneda,motivoCambio`) habilitado en modo API con idempotencia `Idempotency-Key` y política opcional `allow_partial`.
