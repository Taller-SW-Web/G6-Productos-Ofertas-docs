# Identidades de homologación de APIM G6

Gabriel Poma coordina las referencias de homologación de G7 para la revisión protegida. La matriz proviene de las operaciones del Gateway activo y el OpenAPI conciliado. Las allowlists y scopes indican lo que valida el Gateway. El registro efectivo de cada grant y el resultado en Azure se acreditan al ejecutar el caso.

- APIM publicado en <code>https://apim-g6-productos-chile.azure-api.net/api/v1</code>, revisión <code>2</code>, release <code>h6-a44cf3f23c86469bb4e7502c2d0562a2</code> ([expediente sanitizado](evidencia-h6-publicacion-apim.sanitizada.json)).
- Gateway <code>api-gateway--0000010</code>, commit <code>12d206c432995bbb09f96802847136c5ecfa5bc2</code>, digest <code>sha256:382b4261106c798e17af114039a8e7a549b8b7cbdff76bd6f5f601d9ab762280</code>.
- El conjunto contempla las 154 operaciones publicadas y excluye las cinco rutas internas. Hay **41 operaciones** con pruebas autenticadas M2M en estado <code>PENDIENTE_PRUEBAS_AUTENTICADAS</code>; cada caso requiere la identidad permitida y un token firmado para la audiencia y scope aplicables.
- Registrar por identidad una referencia a la credencial de homologación en el almacén aprobado y la confirmación de los grants. Mantener JWT, secretos OAuth y claves de suscripción fuera del PR.

| Cliente | Audiencia | Scope | Operaciones que requieren prueba |
| --- | --- | --- | --- |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>catalogo:leer</code> | <code>listarCategorias</code>, <code>listarMarcas</code>, <code>listarProductos</code>, <code>listarVariantesProducto</code>, <code>obtenerProducto</code>, <code>obtenerProductoPorSlug</code>, <code>obtenerSeoPorSlug</code>, <code>resolverSlugAnterior</code> |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>combos:leer</code> | <code>consultarDisponibilidadCombo</code>, <code>obtenerCombo</code> |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>cupones:validar</code> | <code>validarCupon</code> |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>inventario:disponibilidad:leer</code> | <code>consultarDisponibilidadComercial</code>, <code>verificarCantidadComercial</code> |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>precios:leer</code> | <code>consultarPrecios</code>, <code>obtenerPrecioSku</code> |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>promociones:evaluar</code> | <code>evaluarPromociones</code> |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>promociones:leer</code> | <code>listarPromociones</code> |
| <code>modulo-chatbot</code> | <code>api-productos</code> | <code>recomendaciones:leer</code> | <code>obtenerRecomendaciones</code> |
| <code>modulo-despacho</code> | <code>api-productos</code> | <code>productos:fisicos:leer</code> | <code>consultarDatosFisicos</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>catalogo:leer</code> | <code>listarCategorias</code>, <code>listarMarcas</code>, <code>listarProductos</code>, <code>listarVariantesProducto</code>, <code>obtenerProducto</code>, <code>obtenerProductoPorSlug</code>, <code>obtenerSeoPorSlug</code>, <code>resolverSlugAnterior</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>combos:leer</code> | <code>consultarDisponibilidadCombo</code>, <code>obtenerCombo</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>cupones:validar</code> | <code>validarCupon</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>inventario:disponibilidad:leer</code> | <code>consultarDisponibilidadComercial</code>, <code>verificarCantidadComercial</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>precios:leer</code> | <code>consultarPrecios</code>, <code>obtenerPrecioSku</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>promociones:evaluar</code> | <code>evaluarPromociones</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>promociones:leer</code> | <code>listarPromociones</code> |
| <code>modulo-marketplace</code> | <code>api-productos</code> | <code>recomendaciones:leer</code> | <code>obtenerRecomendaciones</code> |
| <code>modulo-postventa</code> | <code>api-productos</code> | <code>inventario:disponibilidad:leer</code> | <code>consultarDisponibilidad</code> |
| <code>modulo-postventa</code> | <code>api-productos</code> | <code>inventario:reintegrar</code> | <code>reintegrarInventario</code> |
| <code>modulo-productos</code> | <code>api-productos</code> | <code>catalogo:leer</code> | <code>listarCategoriasAdmin</code>, <code>listarMarcasAdmin</code>, <code>listarTiposProducto</code>, <code>obtenerArbolCategoriasAdmin</code>, <code>obtenerCategoriaAdmin</code>, <code>obtenerEsquemaTipoProducto</code>, <code>obtenerMarcaAdmin</code>, <code>obtenerProducto</code>, <code>obtenerTipoProducto</code> |
| <code>modulo-productos</code> | <code>api-productos</code> | <code>inventario:disponibilidad:leer</code> | <code>consultarDisponibilidadComercial</code> |
| <code>modulo-productos</code> | <code>api-productos</code> | <code>precios:leer</code> | <code>consultarPrecios</code>, <code>obtenerPrecioSku</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>catalogo:leer</code> | <code>listarCategorias</code>, <code>listarMarcas</code>, <code>listarProductos</code>, <code>listarVariantesProducto</code>, <code>obtenerProducto</code>, <code>obtenerProductoPorSlug</code>, <code>obtenerSeoPorSlug</code>, <code>resolverCodigoBarras</code>, <code>resolverSlugAnterior</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>combos:leer</code> | <code>consultarDisponibilidadCombo</code>, <code>obtenerCombo</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>cupones:validar</code> | <code>validarCupon</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>inventario:disponibilidad:leer</code> | <code>consultarDisponibilidadComercial</code>, <code>verificarCantidadComercial</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>inventario:incidencias:reportar</code> | <code>reportarIncidenciaInventario</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>inventario:incidencias:resolver</code> | <code>resolverIncidenciaInventario</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>precios:leer</code> | <code>consultarPrecios</code>, <code>obtenerPrecioSku</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>promociones:evaluar</code> | <code>evaluarPromociones</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>promociones:leer</code> | <code>listarPromociones</code> |
| <code>modulo-retail</code> | <code>api-productos</code> | <code>recomendaciones:leer</code> | <code>obtenerRecomendaciones</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>catalogo:leer</code> | <code>listarProductos</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>cupones:consumir</code> | <code>admitirConsumoCuponH5</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>cupones:operaciones:leer</code> | <code>obtenerOperacionCuponH5</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>cupones:restaurar</code> | <code>admitirRestauracionCuponH5</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:conciliar-offline</code> | <code>conciliarVentaOffline</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:consumir</code> | <code>confirmarReserva</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:disponibilidad:leer</code> | <code>consultarDisponibilidad</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:liberar</code> | <code>liberarReserva</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:operaciones:leer</code> | <code>consultarOperacionInventario</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:reintegrar</code> | <code>reintegrarInventario</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:reservar</code> | <code>solicitarReserva</code> |
| <code>modulo-ventas</code> | <code>api-productos</code> | <code>inventario:reservas:estado:leer</code> | <code>obtenerEstadoReservaH5</code> |

## Sesiones y casos negativos

- Marco decidió omitir las sesiones humanas de homologación. El resultado de sus pruebas positivas se registra como <code>NO_EJECUTADO_POR_DECISION_DEL_RESPONSABLE</code>.
- Referencias a tokens auténticos con scope, audiencia o cliente no admitidos en casos controlados, para aislar cada causa de rechazo. Para G5, confirmar los grants de <code>modulo-ventas</code> de las cuatro operaciones identificadas en la tabla.
- Asociar las pruebas de escritura con datos de homologación aislados. El resultado positivo incluye correlación y evidencia de APIM y Gateway. La coordinación con G7 corresponde a Poma.
