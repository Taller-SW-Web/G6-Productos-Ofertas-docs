# Reporte de Incidencias – QA Versión Desplegada (09/12/26)

**Para:** Marco
**Entorno:** Versión desplegada
**Estado:** Pendiente de corrección

---

## 1. Módulo: Catálogo

### Gestión de productos
* **Bloqueo de foco en validaciones de inputs:** Al ingresar un valor erróneo o negativo en un campo y presionar `Enter`, el formulario obliga al usuario a corregir ese campo antes de permitirle continuar llenando los demás inputs. Se debe permitir seguir completando el resto del formulario con normalidad para que el usuario corrija los errores en el momento que lo desee antes de enviar.
* **Modal de reactivación de variantes (idioma y claridad de mensajes):**
  * **Inconsistencia de idioma:** En los requisitos cumplidos, algunos estados aparecen en español (`Completo`) y otros en inglés (`COMPLETED`). Uniformizar todos a español (`Completo`).
  * **Mensajes de error técnicos:** Los requisitos incumplidos (marcados en rojo) muestran descripciones demasiado técnicas. Redactar mensajes claros y comprensibles para el usuario final.

### Descargas y exportación
* **Falla al solicitar exportación:** Al hacer clic en **"Solicitar exportación"**, el sistema muestra el error:
  > *"No se completó la descarga o consulta. La exportación no fue admitida. Puedes volver a solicitarla cuando el servicio esté disponible."*
* **Etiqueta innecesaria en título (UI/UX):** La sección **"Plantillas de importación (v2)"** debe llamarse únicamente **"Plantillas de importación"**, eliminando la referencia `(v2)`.

---

## 2. Módulo: Pricing

### Historial de precios
* **Error al exportar PDF:** Al presionar **"Exportar PDF"**, se bloquea la descarga mostrando el siguiente mensaje:
  > *"Solicitud pendiente de reconciliación. Ya se envió una solicitud con estos filtros y no se confirmó su resultado. No vuelvas a enviarla. Revisa el historial de exportaciones con la hora aproximada; el contrato no ofrece búsqueda por correlación para recuperar automáticamente la referencia."*

---

## 3. Módulo: Inventario

### Dashboard
* **Sección redundante:** Eliminar el apartado **"Inventario analítico por SKU"**, ya que duplica exactamente la misma tabla que ya se muestra en **"Control de Stock"**.

---

## 4. Módulo: Taxonomía

### Características
* **Desalineación de botón (UI/UX):** En el formulario de creación de características, el botón **"Agregar valor"** no está alineado horizontalmente con su campo de texto (`input`).
* **Contraste ilegible en etiquetas de valores (UI/UX):** Al agregar valores a la lista, los badges/recuadros que muestran cada valor tienen el texto naranja sobre un fondo del mismo tono naranja, impidiendo leer el contenido. Corregir el contraste entre fondo y texto.

### Tipo de producto
* **Falla al desactivar registros:** La acción de desactivar un tipo de producto no funciona; corregir para permitir la desactivación correctamente.
* **Visualización directa de características asociadas:** Eliminar el botón **"Consultar cantidad"** y mostrar directamente el conteo de características vinculadas en cada fila (ejemplo: `2 asociadas`).

---

## 5. General (Transversal)

* **Tamaño excesivo en paginación de tablas (UI/UX):** En varias tablas del sistema (como *Control de Stock*, entre otras), los botones numéricos de paginación tienen un tamaño desproporcionado. Reducir sus dimensiones para mantener una escala visual adecuada.
