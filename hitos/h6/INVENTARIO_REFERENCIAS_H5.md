# Auditoría textual de referencias H5 en Backend, Frontend y Docs

**Cobertura:** archivos de texto versionados en los tres repositorios (`git grep -I`), incluidos ocultos y carpetas `.github`, workflows, código, tests, fixtures, scripts, contratos y configuraciones. El patrón rastreó H5/Hito 5/HITO_5, objetivo/meta/vigencia, arquitectura/despliegue H5 y estados de APIM, Service Bus, Container Apps y Gateway. El CSV agrupa por repositorio, ruta y categoría e incluye cada número de línea coincidente.

| Repositorio | Líneas coincidentes | SHA base consultado |
|---|---:|---|
| Docs | 2144 | 03049b81c3ed206456be8de0a3fe3f662e53434e |
| Backend | 4300 | 3133748f9949792635f22dd3dccb2c39e906235a |
| Frontend | 793 | 81b8f1bcbec53394a0ad77d915c79e6586a53ddd |

Líneas coincidentes: **7237**; grupos de archivo/categoría: **1271**.

## Clasificación y decisión

- `Histórica válida`: expediente/evidencia H5 fechada o snapshot; conservar sin promover a estado actual.
- `Identificador técnico vigente`: workflow, variable, artifact, path, contrato, fixture, script o configuración; conservar por compatibilidad.
- `Referencia académica desactualizada`: texto operativo que establece H5 como objetivo académico; actualizar a H6.
- `Estado operativo desactualizado`: afirmación activa contradicha por la auditoría de cierre; corregir y preservar la evidencia original.
- `Pendiente de verificación`: la referencia no acredita ejecución, homologación, grant, despliegue o prueba por SHA.

El barrido se ejecutó sobre los tres HEAD base y los cambios documentales locales incluidos en esta actualización; el propio inventario generado no se contabiliza como entrada del barrido. Clasificación resultante: 4.367 históricas válidas, 2.656 identificadores técnicos vigentes, 207 pendientes de verificación, 4 referencias académicas desactualizadas y 3 estados operativos desactualizados; las ocho últimas se identifican por ruta/línea en el CSV con su decisión. El inventario es de coincidencias textuales, no un PASS de funcionalidad. Los blobs binarios se excluyen porque no admiten búsqueda textual. El README y la arquitectura enlazan la auditoría Chile del 29/11/2026: Service Bus Active con 19 colas, nueve ACA en scale-to-zero y APIM retirado; las pruebas runtime post-retiro siguen sin ejecutarse.
