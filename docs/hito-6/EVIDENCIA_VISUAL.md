# Evidencia visual local H6

Capturas Playwright de código en `correcciones-posteriores`, modo mock explícito, tema claro. Revisadas a 390 y 1440px; 360/768 también verifican ausencia de overflow y posición responsive. No acreditan producción ni modo oscuro (el producto fuerza tema claro).

![Característica 390px](evidencias/caracteristicas-390.png)

![Característica 1440px](evidencias/caracteristicas-1440.png)

Fuente: `tests/h6-correcciones.spec.ts` de Frontend. En escritorio campo y botón se alinean; en móvil el botón se apila; valores usan texto oscuro sobre superficie neutral. La regresión comprueba que el error no desplaza la alineación. Capturas actualizadas después del ajuste de wrap para valores largos; CI genera evidencia nueva por HEAD.
