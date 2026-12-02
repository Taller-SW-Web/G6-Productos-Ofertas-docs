# Reparto de trabajo H6

## Responsabilidades temporales aprobadas

| Integrante | Responsabilidad principal H6 | Responsabilidad adicional |
|---|---|---|
| Marco Castilla | Auditoría de código y revisión de correcciones | Observabilidad y alertas Azure |
| Gabriel Poma | Responsable principal de las correcciones funcionales en cualquiera de los nueve componentes | Integraciones con otros grupos |
| Leonardo Vera | Responsable principal de las correcciones funcionales en cualquiera de los nueve componentes | Arquitectura de despliegue |
| Axel Cueva | Responsable principal de las correcciones funcionales en cualquiera de los nueve componentes | Puede ejecutar despliegues autorizados |
| Miguel Taco | Auditoría funcional mediante pruebas locales y en despliegues; desarrollador de respaldo si ninguno de los responsables principales puede asumir el defecto | Implementación UI/UX P0, P1 y P2 |
| Leonardo López | Auditoría funcional mediante pruebas locales y en despliegues; desarrollador de respaldo si ninguno de los responsables principales puede asumir el defecto | Seguridad OWASP |

Poma, Vera y Axel conservan la responsabilidad principal, con igual capacidad para corregir cualquiera de los nueve componentes (API Gateway y los ocho microservicios). No hay propiedad exclusiva H6 por componente. López y Taco pueden corregir código como respaldo únicamente cuando ninguno de Poma, Vera o Axel pueda asumir el defecto. La persona que solicite esa intervención debe justificar en el Issue correspondiente por qué los tres responsables principales no pueden encargarse; registrar allí el alcance del respaldo y su revisión. Si no existe Issue, crear primero el Issue de trabajo con esa justificación, sin duplicar otro existente. La excepción no desplaza la responsabilidad de Taco sobre la implementación UI/UX P0, P1 y P2. Marco mantiene la auditoría de código y la revisión de las correcciones, incluidas las de respaldo. Axel puede ejecutar despliegues autorizados.

La demo, el resumen funcional y la recopilación de evidencias no se asignan como trabajos de desarrollo independientes.

## Ownership funcional histórico

Se conserva para trazabilidad y conocimiento: `castilla`—Bulk/Combos; `poma`—Catalog; `cueva`—Promotions; `lopez`—Taxonomy; `vera`—Pricing/Price Audit; `taco`—Inventory. API Gateway es transversal. Este ownership histórico no limita la colaboración H6 ni reemplaza las responsabilidades temporales anteriores.
