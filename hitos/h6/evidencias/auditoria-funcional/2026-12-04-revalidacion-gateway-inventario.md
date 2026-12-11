# Revalidación de Gateway e Inventario — Hito 6

**Responsable:** Miguel Taco · **Sesión:** 4 de diciembre de 2026 · **Issue:** [Backend #335](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/issues/335)

- Backend `taco` local: `a2183e7116b942a22a40ddcb1ab079f6c5820c1e`. Es el commit de merge del checkout probado, confirmado mediante el objeto y el reflog locales. GitHub devuelve HTTP 422 al consultar ese SHA. Su [segundo padre, procedente de `origin/master`](https://github.com/Taller-SW-Web/G6-Productos-Ofertas-backend/commit/1e7448ad319571ccbc167643cfcd7d8f7f6f0207), está disponible como referencia parcial del checkout.
- Frontend `taco`: `e388972ebb318f0071fa145c28305a5a8b6b07f3`.

Esta sesión repite el hallazgo de Gateway y amplía las pruebas de Inventario. Para el estado de los otros siete componentes, consultar la [auditoría de los nueve componentes del 2 de diciembre](2026-12-02-evaluacion-local-nueve-componentes.md).

| Función | Resultado | Evidencia |
| --- | --- | --- |
| Gateway · generación de ruta contractual de conciliación Bulk | FALLA con Node 22.16.0; FUNCIONA con Node 22.22.3 | Mismo checkout y suite. Con Node 22.16.0 pasan 6 de 7 pruebas; `adds only the approved Bulk correlation route from OpenAPI rc.3` obtiene código de salida 1, esperado 0. Con Node 22.22.3 pasan las 7. |
| Inventario · contrato HTTP y flujos del proveedor para Ventas y Postventa | FUNCIONA con fixtures | 50/50 en `inventory-http-contract.e2e-spec.ts` e `inventory-g5-provider.e2e-spec.ts`. Aplicación HTTP local de Nest, persistencia en memoria y tokens de prueba. |
| Inventario · dashboard, saldos, umbrales, traslados, alertas y navegación | FUNCIONA en modo mock | 34/34 en Chromium local a 1440 × 900, mediante `tests/inventory.spec.ts` y `tests/inventory-dashboard.spec.ts`. |
| Gateway → Inventario → PostgreSQL 17 y flujos con Service Bus | NO PROBADO en esta sesión | El motor Linux de Docker Desktop no estaba disponible. Windows reportó deshabilitada la virtualización de firmware y PowerShell 7 no estaba instalado. |
| Vercel → Gateway → Inventario con G7 | NO PROBADO en esta sesión | La ejecución se limitó al entorno local y a fixtures. |

## Reproducción del hallazgo de Gateway

Desde la raíz de Backend, con dependencias instaladas:

```powershell
node --version
node node_modules/vitest/vitest.mjs run apps/api-gateway/test/generate-routes.spec.ts --reporter=dot
npx.cmd --yes --package=node@22.22.3 -c 'node --version && node node_modules/vitest/vitest.mjs run apps/api-gateway/test/generate-routes.spec.ts --reporter=dot'
```

Node 22.22.3 se ejecutó desde el paquete temporal de npm. No se cambió la versión global de Node.
