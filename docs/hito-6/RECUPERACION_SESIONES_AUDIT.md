# P1-02 — Recuperación asistida de sesiones de Auditoría

No hay botón de desbloqueo ni borrado automático de marcas antiguas. Cerrar un aviso solo oculta el detalle. Una marca `g6:audit-export:uncertain:…` con valor `1` no contiene fecha ni correlationId; no prueba que la solicitud fuera rechazada.

## Datos para la intervención

El tester conserva la pestaña y comunica por el canal autorizado: usuario G7 (sin JWT), hora aproximada, CSV/PDF, filtros aplicados, URL y respuesta si está disponible (sanitizada). Soporte identifica la única clave de sessionStorage que corresponde a ese usuario/formato/JSON de filtros. No copiar toda la sesión, tokens, cookies ni otras marcas.

## Decisión de soporte (solo lectura)

1. Consultar la revisión de Price Audit y Gateway que atendieron la solicitud, la correlación HTTP y el registro de admisión. El Gateway anterior podía transformar un rechazo tipado en 500; un 500 observado por el navegador no demuestra que se haya creado un trabajo.
2. Consultar `price_audit.export_jobs` con el propietario G7 y formato, y comparar `filters` normalizado con el POST real: omitir filtros vacíos/nulos, mantener instantes con zona horaria y mismos SKU/canal/lote. No limitar la consulta exclusivamente a una hora aproximada porque la marca no guarda fecha.

```sql
-- Parámetros enlazados por el operador; nunca interpolar token o texto libre.
SELECT id, status, formato, filters, created_at, completed_at
FROM price_audit.export_jobs
WHERE usuario_id = $1 AND formato = $2 AND filters = $3::jsonb
ORDER BY created_at;
```

3. Si existe un trabajo, recuperar su `id` mediante la misma cuenta G7 y abrir `/precios/auditoria/exportar/pdf?exportId=<id>` (o `/csv`). Esta ruta consulta y descarga; no reenvía el POST. Si el estado no es terminal o hay varios candidatos, conservar la marca y escalar la investigación.
4. Si no hay trabajo, la ausencia aislada de filas **no basta**: corroborar retención/archivo, ausencia de solicitudes aún en vuelo y evidencia de rechazo antes del INSERT en la revisión original. Para el caso del 09/12, contrastar configuración sin Storage/fuente y ejecución de `supports()` antes de `createExport()`. Si no se puede demostrar el runtime original, conservar la protección.
5. Solo con ausencia de trabajo acreditada, el operador registra un recibo de recuperación: clave seleccionada o su hash, actor, formato, filtros normalizados o hash, hora UTC, revisión, evidencia SQL/HTTP y motivo `NO_ADMITIDA_CONFIRMADA`. Guardar el recibo en el expediente autorizado sin datos sensibles. Acompañar al tester para retirar **esa única clave exacta** de sessionStorage y recargar la página. No cambiar valores de otras claves ni usar `sessionStorage.clear()`; no ejecutar UPDATE/DELETE SQL.
6. Un nuevo intento es manual, después de comprobar disponibilidad de la revisión corregida. Si vuelve a perderse la respuesta, la nueva incertidumbre vuelve a bloquear el envío y se investiga antes de repetir.

## Evidencia y límite actual

La regresión de laboratorio reconstruye la marca antigua `1`, demuestra que recarga/cerrar no reenvían, recupera una referencia conocida por GET y conserva marcas de otros filtros/formatos. Esto prueba la mecánica de recuperación, no la sesión real del tester.

La comprobación acompañada del caso original requiere esa sesión/identidad y evidencia de la revisión original. Actualmente no hay acceso Azure autorizado disponible; el usuario lo confirmó en la continuación de auditoría. El caso original sigue **PENDIENTE DE VERIFICACIÓN**, sin desbloqueo efectuado ni exportación certificada por simulación.
