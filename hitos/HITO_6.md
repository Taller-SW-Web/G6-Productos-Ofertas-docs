# Hito 6 — Objetivo académico vigente

**Fecha prevista de presentación y entrega:** 12 de diciembre de 2026. **Estado global:** pendiente de evidencias; este expediente define alcance y aceptación, no certifica implementación ni pruebas.

## Objetivo

Presentar el resultado funcional y técnico final de Productos y Ofertas, su arquitectura desplegada, controles de seguridad, experiencia de usuario, integraciones, observabilidad y repositorios actualizados. Los ocho requisitos y pesos son los de la rúbrica académica; los criterios técnicos internos y la evidencia exigida se detallan en la [matriz de aceptación H6](h6/MATRIZ_ACEPTACION_H6.md).

## Requisitos oficiales

| ID | Requisito | Peso | Estado real inicial |
|---|---|---:|---|
| H6-01 | Resumen funcional final de todo el proyecto | 10% | Pendiente de preparar y verificar capacidades demostrables |
| H6-02 | Arquitectura final actualizada | 10% | Pendiente de verificar arquitectura desplegada y diagrama editable |
| H6-03 | Evidencias de pruebas de seguridad y desarrollo seguro OWASP, mínimo dos | 15% | Pendiente de ejecuciones reproducibles H6 |
| H6-04 | Demostración funcional final | 25% | Pendiente de recorrido y verificación final |
| H6-05 | Funcionalidades operativas e integradas con módulos de otros grupos | 15% | Pendiente de auditoría de nueve servicios e integraciones candidatas |
| H6-06 | Evidencia de interfaz de usuario y experiencia de usuario mejorada | 10% | Pendiente; alcance P0/P1/P2 documentado |
| H6-07 | Observabilidad y alertas | 10% | Pendiente; objetivo H6, no implementación declarada |
| H6-08 | Repositorios GitHub actualizados y participación de integrantes | 5% | Pendiente de cierre y trazabilidad |
| | **Total** | **100%** | |

## Alcance y reglas

- El resumen funcional cubre los ocho bounded contexts: Catalog, Taxonomy, Pricing, Price Audit, Promotions, Inventory, Combos y Bulk. API Gateway es el noveno componente desplegado, no un bounded context comercial.
- La arquitectura entregable principal es un diagrama de despliegue editable draw.io, con Mermaid como base preferida. No se cerrará el diagrama definitivo hasta verificar el despliegue real.
- La demostración es principalmente en vivo y usa usuarios/datos de prueba. Los mocks demuestran interfaz o consumidor aislado, nunca integración real.
- Seguridad OWASP requiere al menos dos escenarios distintos ejecutados; para pruebas activas usar entorno local y datos descartables.
- UI/UX comprende P0, P1 y P2 según la matriz. No se implementa como parte del expediente documental.
- Observabilidad Azure es objetivo H6 y debe permanecer marcada pendiente hasta contar con ejecución demostrable.
- Preferir entornos locales cuando simplifiquen el trabajo; utilizar Azure cuando replicar allí el servicio o integración sea más complejo. Esta regla documental no autoriza encender recursos.
- Gateway directo es el modo temporal conocido tras el retiro de APIM Chile el 29/11/2026. APIM se reinstaurará poco antes de la presentación, previa verificación. No declarar restaurado hasta evidencia runtime.
- Backend, Frontend y Docs mantienen expedientes coherentes; Docs es la fuente normativa y los otros repositorios enlazan aquí.

## Documentos del expediente

- [Índice, fuentes y reglas transversales](h6/README.md)
- [Matriz de aceptación](h6/MATRIZ_ACEPTACION_H6.md)
- [Reparto de trabajo H6](h6/REPARTO_TRABAJO_H6.md)
- [Plan de evidencias y demostraciones](h6/PLAN_EVIDENCIAS_Y_DEMOS_H6.md)
- Desarrollo técnico de H6-03: [plan de pruebas OWASP](h6/PLAN_PRUEBAS_OWASP_H6.md) — diseño pendiente de ejecución.
- Desarrollo técnico de H6-06: [plan y backlog UI/UX de 21 IDs](h6/PLAN_MEJORAS_UI_UX_H6.md) y [extensión interna UIUX-01…06](h6/EXTENSION_REQUISITOS_UI_UX_H6.md), con [matriz T-01…T-49](h6/MATRIZ_VERIFICACION_UI_UX_EXTENSION_H6.csv) — acordada, pendiente de implementación y verificación; peso académico H6-06 permanece en 10%.
- Desarrollo técnico de H6-07: [plan de observabilidad y alertas](h6/PLAN_OBSERVABILIDAD_ALERTAS_H6.md) — diseño pendiente de instrumentación y configuración operativa.
- [Hito 5 histórico](HITO_5.md) y [índice H5](h5/README.md)
