# Extensión de requisitos UI/UX — H6-06

**Fecha del acuerdo interno:** 10/12/2026
**Ámbito:** frontend funcional de Productos y Ofertas G6, H6-06.
**Estado de esta extensión:** **ACORDADO / PENDIENTE DE IMPLEMENTACIÓN Y VERIFICACIÓN**.
**Entrega técnica prevista:** los seis requisitos se implementarán en un único PR de Frontend, separado de este PR documental.
**Naturaleza:** decisión técnica interna complementaria; no modifica la rúbrica académica ni sustituye el backlog existente.

> Este documento es la fuente canónica de la extensión. Sus criterios, matriz y evidencias describen alcance futuro: no acreditan implementación, pruebas, despliegue, certificación ni aceptación académica.

## 1. Alcance, exclusiones y relación con H6

La extensión aplica transversalmente a todas las rutas y componentes reales pertinentes del frontend en el SHA que se implemente; no basta con Dashboard ni con una selección de pantallas. Se conservan las funcionalidades, validaciones, roles y contratos actuales. El trabajo se limita al frontend: no cambia API, Gateway, APIM, microservicios, PostgreSQL, Supabase ni infraestructura, ni introduce nuevas pantallas comerciales o reglas de negocio.

El alcance añade seis requisitos internos a H6-06, cuyo peso académico permanece **10 %**. No constituye una exigencia adicional atribuida a la rúbrica. La implementación posterior será un único PR de Frontend. Este PR contiene únicamente documentación.

### Fuera de alcance

- Cambios en backend, contratos HTTP/AsyncAPI, permisos, reglas comerciales, base de datos, Gateway/APIM, Azure, infraestructura o despliegue.
- Un tercer tema «Sistema», rediseño total de identidad, animaciones 3D/parallax/rebotes, bibliotecas pesadas sin justificación o nuevas operaciones/rutas/roles.
- Declarar certificación integral WCAG 2.2 AA o inventar una paleta/tokens oscuros antes de definirlos y validarlos en implementación.
- Exigir 49 pruebas automatizadas independientes o 49 videos/capturas. Se exige cobertura suficiente de los escenarios mediante pruebas focalizadas y evidencia reutilizable.

### Relación con el backlog y el Design System

Se conservan sin renumerar ni reemplazar los 21 identificadores UX-P0/P1/P2 del [plan base](PLAN_MEJORAS_UI_UX_H6.md). La correspondencia es de trazabilidad, no de equivalencia ni de finalización:

| Requisito nuevo | Backlog relacionado | Relación |
|---|---|---|
| UIUX-01 | UX-P1-01 | Continuidad visual y movimiento reducido |
| UIUX-02 | UX-P1-01, UX-P1-06 | Estados interactivos, foco y uso sin ratón |
| UIUX-03 | UX-P1-03, UX-P1-07, UX-P2-05 | Jerarquía/navegación, responsive y preferencia local |
| UIUX-04 | UX-P2-05 | Preferencias locales permitidas y tokens semánticos |
| UIUX-05 | UX-P1-06, UX-P0-04, UX-P0-05 | Teclado, errores de formulario y protección de cambios sin guardar |
| UIUX-06 | — | Favicon institucional de identidad; requisito visual nuevo sin equivalencia con backlog previo |

El [Design System de mockups](../../ux/mockups/DESIGN.md) describe mockups históricos MK-001…MK-016 para escritorio de 1440 px y tema claro; no incluye variantes móvil/tablet ni tema oscuro. La presente extensión amplía el frontend funcional H6 y no modifica retroactivamente aquellos mockups ni sus aprobaciones. Las [UX Guidelines](../../ux/mockups/ux/ux-guidelines.md) y [UX Decisions](../../ux/mockups/ux/ux-decisions.md) siguen siendo referentes previos; cuando se requieran tokens para tema oscuro, se definirán y validarán durante la implementación, sin presumir que ya están adoptados.

## 2. Inventario exigido antes de implementar

El PR de Frontend deberá completar un inventario basado en las rutas y componentes reales del SHA objetivo, antes de cerrar su verificación. No se fija aquí un catálogo de rutas no inspeccionado. El inventario relacionará cada ruta/patrón con requisitos, pruebas, evidencia y vacíos, e incluirá al menos:

- Rutas, grupos de rutas, encabezados, navegación, shell, tabs y componentes compartidos.
- Formularios y validación; tablas, filtros, paginación y acciones; gráficos/leyendas/ejes/tooltips.
- Loading/skeleton, empty, error, notificaciones y resultados parciales.
- Diálogos, modales, popovers, menús, paneles, sidebar y controles personalizados (dropdown, date picker, combobox y listas interactivas que existan).
- Controles de tema, preferencias persistidas y estados responsive.

El mismo componente compartido puede usar pruebas/evidencia reutilizables, pero se revisarán todas las rutas consumidoras. Los componentes personalizados deben seguir su patrón semántico de teclado, no usar `tabIndex` indiscriminado.

## 3. Requisitos aprobados y criterios de aceptación

### UIUX-01 — Transiciones de navegación

**Decisión:** fade de opacidad de 0 a 1 durante **180 ms**, únicamente al cambiar de página/ruta o panel de pestaña interna. Sin traslación, zoom, rebote ni decoración. No animar shell, sidebar o encabezados que permanezcan montados. No animar refrescos, filtros ni respuestas de consulta.

**Aceptación:** el cambio de vista mantiene continuidad sin flash, pantalla blanca, retraso artificial, bloqueo de clics o animaciones acumuladas en navegación rápida; no reinicia formularios, filtros o edición ni evita confirmaciones de cambios no guardados. La navegación actual permanece visible/activa. Con `prefers-reduced-motion: reduce` se elimina la animación no esencial.

### UIUX-02 — Hover y estados interactivos

**Decisión:** transición visual de **150 ms** en opciones de navegación, tabs, botones, acciones de tablas/tarjetas, iconos de acción, enlaces, filtros, paginación, selectores y menús. Los estados son default, hover, pressed/active, current/selected, focus-visible y disabled. Hover solo donde el dispositivo lo admite; retroalimentación táctil cuando corresponda.

**Aceptación:** selección persiste sin cursor; foco visible, claro y compatible con error; disabled es realmente inerte y no sugiere acción; información nunca depende solo de hover o color; icon-only tiene nombre accesible; no hay controles ficticios ni cambios de layout. Los estados funcionan en ambos temas y no agregan hover a elementos decorativos.

### UIUX-03 — Sidebar, tooltips, submenús y panel móvil

**Escritorio (≥1024 px):** inicial expandido con iconos/textos, objetivo **256 px**; contraído a **solo iconos**, objetivo **72 px**. Se permiten pequeños ajustes técnicos que preserven el comportamiento y accesibilidad. Botón siempre visible con etiqueta dinámica «Expandir menú»/«Contraer menú», operable por Enter y Espacio. Ancho transiciona **220 ms**; sin overflow horizontal ni cubrir contenido. La preferencia desktop se guarda de forma segura y versionada en `localStorage`, sin tokens, PII ni datos comerciales.

**Contraído:** cada icono muestra tooltip con el nombre completo idéntico al expandido, tanto con hover como con foco de Tab. El trigger tiene nombre accesible independiente. Tooltip con posición preferente a la derecha del icono, reposicionado cuando el viewport lo requiera; legible en ambos temas, no recortado ni bloqueante; Escape lo cierra sin perder foco; debe poder alcanzarse con el puntero sin desaparecer intempestivamente. Retraso permitido de mouse 150–300 ms; foco por teclado sin demora perceptible. Usar semántica ARIA adecuada, sin duplicación innecesaria. El tooltip no tiene controles interactivos y no reemplaza submenús.

Si una opción agrupa destinos, esos hijos siguen accesibles cuando el sidebar está contraído: activar por el control apropiado abre menú/popover con las subopciones existentes; Escape cierra y devuelve foco al activador; estado expandido se expone semánticamente (`aria-expanded` cuando aplique). No se inventan rutas ni roles.

**Tablet/móvil (<1024 px):** panel superpuesto, inicialmente cerrado y abierto desde control visible; no depende ni sobrescribe la preferencia desktop. Cierra por botón, Escape, clic exterior y selección de destino cuando proceda. Gestiona foco/retorno, evita interacción accidental con fondo mientras sea modal, permite scroll interno y no genera scroll horizontal de página. El estado móvil no se persiste; al volver a escritorio se conserva la preferencia desktop.

**Aceptación:** alternancia estable, destinos y submenús alcanzables; persistencia solo desktop; layouts sin overflow; interacción móvil con teclado/touch; control siempre recuperable; resize estable; sección activa identificable; reduced-motion desactiva la animación de ancho.

### UIUX-04 — Tema claro y oscuro

**Decisión:** primera visita siempre **clara**, sin leer preferencia del sistema operativo. Selector ubicado de forma visible y accesible en el encabezado principal, con solo dos opciones: Claro y Oscuro. Oscuro es manual. Tema elegido se guarda localmente; valor ausente/inválido vuelve a claro. El cambio es sin recarga, con transición de colores, fondos y bordes de **180 ms**, sin animar posición/tamaño ni bloquear eventos. Evitar flash de tema incorrecto; reduced-motion elimina la transición.

**Aceptación:** cobertura coherente de navegación, encabezados, controles, tablas, tarjetas, gráficos, diálogos, menús/tooltips, skeleton/loading, empty/error, validación, notificaciones e importaciones/exportaciones; ningún componente queda ilegible o mezclado. Centralizar tokens semánticos y definir paleta/token faltante en implementación/validación. Objetivos de contraste aplicable WCAG 2.2 AA: texto normal 4.5:1, texto grande 3:1 y componentes/indicadores no textuales relevantes 3:1. No usar color como único portador de información.

### UIUX-05 — Navegación integral con teclado y accesibilidad

**Objetivo:** completar los flujos reales pertinentes sin mouse, con HTML nativo y patrón WAI-ARIA correspondiente. No se añade `tabIndex` positivo ni handlers globales que interfieran con navegador, texto o controles.

| Tecla | Comportamiento esperado |
|---|---|
| Tab / Shift+Tab | Avance/retroceso por controles interactivos en orden lógico |
| Enter | Activar enlace/botón o enviar formulario solo cuando sea semánticamente contextual; nunca guardado global accidental |
| Espacio | Activación nativa de botón, checkbox y controles según patrón |
| Escape | Cerrar tooltip, popup, menú, diálogo descartable y panel móvil según contexto; preservar confirmaciones no guardadas |
| ←/→ | Recorrer tabs horizontales con patrón tablist; no todos los enlaces del sidebar |
| ↑/↓ | Recorrer menús/listas/controles que usen ese patrón |
| Home/End | Ir a extremos cuando el patrón del componente lo soporte |

**Aceptación:** formularios asocian labels, ordenan Tab, vinculan errores (`aria-describedby`/`aria-invalid`) y resumen/foco al error según patrón existente; valores válidos se conservan. Enter envía solo si corresponde; `textarea` conserva salto de línea; se evita doble submit y se mantienen confirmaciones destructivas. Un skip link «Saltar al contenido principal» aparece al enfocarse y evita tabular todo el menú.

Tras un cambio SPA de ruta, foco va al encabezado principal o inicio del contenido mediante foco programático controlado, sin stop permanente adicional en Tab y sin secuestrarlo en filtros/refrescos menores. Tabs ARIA usan flechas/Home/End pertinentes, activación automática solo cuando sea instantánea o manual con Enter/Espacio; Tab entra/sale según patrón. No imponer flechas a links normales.

Modales contienen Tab/Shift+Tab y restauran foco al activador cuando existe. En modal con cambios no guardados, Escape o cerrar pasa por confirmación existente; nunca descarta silenciosamente. Un diálogo no descartable puede bloquear Escape explicándolo apropiadamente. Dropdown/date picker/combobox/menús/tablas interactivos siguen patrón de teclado/semántica y no atrapan foco. Acciones de tabla que se revelan con hover también aparecen con foco/teclado. Notificaciones descartables tienen botón «Cerrar» accesible por Enter/Espacio; anuncios no roban foco sin motivo.

Foco visible y contraste funcionan en ambos temas; no lo oculta contenido sticky; targets son suficientes. Priorizar HTML nativo y librerías accesibles presentes. No usar atajos globales no acordados como Ctrl+S. WCAG 2.2 AA es objetivo verificable para controles y criterios aplicables; no se alegará certificación global ni cobertura exhaustiva sin auditoría integral.

### UIUX-06 — Favicon institucional de Inka Athletics
El frontend mostrará el icono oficial de Inka Athletics en la pestaña del navegador junto al título existente **Productos y Ofertas | Inka Athletics**. Reutilizar la identidad gráfica institucional disponible en Frontend en `src/assets/brand/INKA_ATHLETICS.svg`, que actualmente mide 59 × 44 y contiene una imagen rasterizada incrustada. Durante la implementación se evaluará el uso directo o la generación de una versión optimizada para favicon.

El frontend mostrará el icono oficial de Inka Athletics en la pestaña del navegador junto al título existente **Productos y Ofertas | Inka Athletics**. Reutilizar la identidad gráfica institucional disponible en Frontend en `src/assets/brand/INKA_ATHLETICS.svg`, que actualmente mide 59 × 44 y contiene una imagen rasterizada incrustada. Durante la implementación se evaluará el uso directo o la generación de una versión optimizada para favicon.

**Decisiones obligatorias:**

- Usar la identidad gráfica existente. No sustituirla por emojis, el icono de Vite, iconografía genérica ni diseños inventados.
- Se permite una adaptación cuadrada optimizada que conserve fielmente la identidad; asegurar legibilidad en 16 × 16 y 32 × 32 px, sin distorsión, recorte indebido ni fondo que oculte el símbolo.
- Declarar recursos compatibles con navegadores modernos y usar fallback PNG cuando sea necesario; declararlos en el documento HTML de entrada.
- Asegurar disponibilidad local en todas las rutas, incluida autenticación, sin API, servicio externo ni backend.
- Verificar que los recursos se sirvan después de compilar y que no haya errores 404. Mantener el título actual del navegador.
- No exigir cambio dinámico del favicon al alternar tema salvo que sea necesario para legibilidad.

**Criterios de aceptación:**

| Criterio | Verificación futura |
|---|---|
| CA-06.1 — Identidad institucional | El favicon usa fielmente el recurso oficial existente; no aparece iconografía sustituta. |
| CA-06.2 — Legibilidad | Se distingue en 16 × 16 y 32 × 32 px, en contextos claros y oscuros, sin distorsión ni recorte indebido. |
| CA-06.3 — Rutas | Está disponible en login/autenticación, navegación interna y apertura directa de rutas. |
| CA-06.4 — Recarga y caché | Se mantiene correcto tras carga inicial, recarga y actualización de caché cuando corresponda; el título actual no cambia. |
| CA-06.5 — Compatibilidad visual | Se declara un formato compatible con navegadores modernos y fallback PNG cuando se requiera; el fondo preserva visibilidad del símbolo. |
| CA-06.6 — Disponibilidad local | Los recursos son propios/locales, se declaran desde el HTML de entrada y funcionan sin API, servicio externo o backend. |
| CA-06.7 — Compilación sin errores | Tras compilar, los recursos se resuelven correctamente y no producen errores 404. |

La implementación y estas verificaciones pertenecen al único PR futuro de Frontend; este PR documental no modifica código ni acredita ejecución.





## 4. Restricciones de implementación y verificación

- Breakpoints de revisión: **375, 768, 1024 y 1440 px**; ambos temas y reduced-motion.
- Persistencia local solo mediante allowlist/versionado de preferencias seguras; no almacenar tokens/JWT, PII ni datos comerciales; respetar política de logout/perfil compartido.
- Reutilizar componentes, tokens y tooling existentes; centralizar cambios cuando sea posible. Registrar y escalar dependencias reales sin declarar resuelto lo pendiente.
- Los requisitos acordados no equivalen a implementación, prueba, despliegue ni certificación. Registrar separadamente cada estado con SHA, entorno, alcance y resultado cuando exista evidencia.

## 5. Matriz de verificación futura

La [matriz completa T-01–T-49](MATRIZ_VERIFICACION_UI_UX_EXTENSION_H6.csv) es parte del acuerdo. Cada fila contiene escenario y resultado esperado, **no un resultado de ejecución**. Se requiere automatización focalizada donde aporte valor y verificación manual de rutas/patrones pertinentes. No se requieren 49 pruebas Playwright separadas ni 49 videos. Combinar pruebas representativas de componentes compartidos con inspección de todas sus rutas consumidoras. Los estados de la matriz solo se actualizarán tras ejecución reproducible sobre el HEAD final.

## 6. Evidencias de la implementación posterior

| ID | Evidencia requerida | Cobertura referencial |
|---|---|---|
| E-01 | Inventario de rutas/componentes, estados, requisito, pruebas, evidencia y vacíos | Todas las rutas reales pertinentes |
| E-02 | Video/GIF real de rutas/pestañas y navegación rápida, contrastando reduced-motion | UIUX-01 |
| E-03 | Video/GIF real de hover, active, focus-visible y disabled en controles representativos, claro/oscuro | UIUX-02 |
| E-04 | Video/GIF de sidebar expandido/contraído, tooltips hover/focus, submenús, persistencia, móvil, Escape, Tab y resize | UIUX-03 |
| E-05 | Capturas comparativas claro/oscuro de todas las rutas inventariadas, además de estados especiales representativos: gráficos, formularios, notificaciones, modales, loading/empty/error; se permite reutilizar evidencia de componentes compartidos si todas las rutas consumidoras quedan verificadas | UIUX-04 |
| E-06 | Recorrido grabado sin mouse: Tab/Shift+Tab, sidebar contraído/tooltip, tabs, formulario/validación, modal/cierre seguro, acción de tabla, cerrar notificación, tema; incluye contraste, reduced-motion y patrones especiales | UIUX-05 y cruces pertinentes |
| E-07 | SHA/HEAD final y entorno, comandos realmente ejecutados, conteos PASS/FAIL/SKIP, build, lint/typecheck si existen, CI y defectos conocidos | Implementación y verificación técnica |
| E-08 | Capturas reales del favicon en la pestaña del navegador; comprobación del recurso cargado, referencia al archivo institucional original utilizado y evidencia de funcionamiento tras compilar | UIUX-06 en login y rutas pertinentes; implementación del Frontend |

Las evidencias futuras deben proceder del frontend real en el HEAD de implementación; mockups o simulaciones no prueban funcionalidad. Se conserva el GIF obligatorio del skeleton completo y el uso de GIF para interacciones dinámicas y PNG para resultados estáticos definido en el [plan base](PLAN_MEJORAS_UI_UX_H6.md) y el [plan H6 de evidencias](PLAN_EVIDENCIAS_Y_DEMOS_H6.md). Artefactos reutilizables son válidos si se especifica qué criterio prueban. Este PR documental no genera E-02…E-08.

## 7. Definición de terminado y auditoría

La extensión podrá marcarse implementada/verificada solo cuando un único PR de Frontend cubra integralmente UIUX-01…06, inventario real completo, componentes compartidos y todas sus rutas consumidoras; ambos temas y breakpoints, teclado sin mouse, submenús/tooltips hover y focus, y reduced-motion; sin regresiones ni pérdida de datos ni defectos mayores/bloqueantes abiertos. Pruebas/CI realmente ejecutadas y evidencias genuinas deberán vincularse al SHA final y entorno. Toda limitación deberá registrarse y revisarse.

El PR documental no habilita merge del PR de implementación ni acredita cumplimiento. No actualizar estado más allá de **ACORDADO / PENDIENTE DE IMPLEMENTACIÓN Y VERIFICACIÓN** sin auditoría y evidencia reproducible. Los artefactos, comandos, conteos, CI, despliegue y alcance observado se reportan por separado; no inferir un estado de otro.

## 8. Siete precisiones finales aprobadas

1. Submenús del sidebar contraído: accesibles mediante menú/popover, no solo tooltip.
2. Después de navegar ruta SPA: foco al heading/inicio del contenido, sin perderse ni saltar en cambios menores.
3. Enter de formulario: envío contextual nativo, sin guardados globales accidentales; textarea conserva nueva línea.
4. Cierre de modal con cambios sin guardar: Escape/cerrar respeta confirmación existente, sin descarte silencioso.
5. Acciones de tablas reveladas por hover: disponibles por foco/teclado.
6. Controles personalizados: patrón semántico propio correcto, no `tabIndex` indiscriminado ni trampas de foco.
7. WCAG 2.2 AA: verificar controles/criterios aplicables sin alegar certificación completa.
