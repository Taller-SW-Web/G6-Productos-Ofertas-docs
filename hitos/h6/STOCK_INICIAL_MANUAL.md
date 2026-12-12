# Registro manual de stock inicial

## Recorrido aprobado

1. Guarda un producto simple en Catálogo y espera a que la preparación de su SKU en Inventario indique **Listo**. El producto permanece en **Borrador**.
2. En **Inventario → Control de stock**, busca el SKU exacto sin filtrar por ubicación ni estado. Pulsa **Consultar SKU borrador en Catálogo**. Si la preparación está completa, indica la cantidad física recibida y una referencia de entrada. Confirma el registro en **ALM-LURIN**.
3. Revisa el saldo del SKU en Control de stock. Una primera entrada de diez unidades deja diez físicas y disponibles, cero reservadas y bloqueadas y versión de saldo 1.
4. Si corresponde, activa el producto desde Catálogo según sus requisitos comerciales vigentes. El registro de stock inicial es opcional y la importación Bulk conserva su flujo.

## Reglas de la operación

- `POST /api/v1/inventario/administracion/stock-inicial` requiere una sesión humana con rol `GESTOR_COMERCIAL` y la capacidad local `INVENTARIO_STOCK_INICIAL_REGISTRAR` asignada explícitamente al identificador de la cuenta.
- Inventario verifica la preparación y el estado en las lecturas administrativas de Catálogo. El SKU exacto debe ser el del producto simple y el producto debe estar en borrador al validar. Una activación posterior a esa validación permite terminar la entrada en curso.
- La operación se admite una sola vez por SKU y ubicación. Los saldos con movimientos previos se rechazan aunque hayan vuelto a cero. Las solicitudes simultáneas se serializan sobre ese saldo.
- La cantidad es un entero entre 1 y 2 147 483 647 y la referencia es obligatoria, hasta 200 caracteres. El UUID de la cabecera `Idempotency-Key` coincide con `operation_id`. El mismo actor puede recuperar con ambos el resultado de su intento original, con el mismo cuerpo. Cambiar los datos o el actor produce un conflicto.
- Saldo, Kardex, actor, referencia y Outbox se confirman en una sola transacción. Ante una respuesta incierta, el formulario permite repetir el mismo intento.

## Configuración para revisión

Inventario requiere `INVENTORY_CATALOG_ORIGIN` con el origen HTTP(S) interno de Catálogo y `INVENTORY_G7_STOCK_INITIAL_GRANTS` con un objeto JSON que asigna a cada UUID autorizado la lista de capacidades locales. El registro queda denegado si la cuenta carece de la asignación. Gateway y APIM generan la operación a partir del OpenAPI y del registro de rutas de Backend.

## Evidencia

- Backend verificó la operación con HTTP de Inventario, PostgreSQL 18 local descartable y respuestas controladas de Catálogo por HTTP. La prueba cubre permiso denegado, identidad idempotente inconsistente, cantidad inválida, preparación pendiente, producto activo, solicitudes concurrentes, reintento tras activación, conflicto al cambiar la referencia y rechazo por Kardex con saldo cero.
- La prueba del formulario usa Chromium y respuestas HTTP controladas para que la validación y el reintento sean reproducibles. La publicación y la prueba en nube se revisarán por separado.

[OpenAPI](../../contratos/http/openapi.yaml) · [SPEC-015](../../requisitos/specs/SPEC-015-control-stock-disponibilidad.md)
