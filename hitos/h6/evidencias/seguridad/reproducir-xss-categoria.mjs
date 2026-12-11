/**
 * Reproducción mínima OWASP-H6-XSS-04 (Taxonomy, mock).
 * Requiere frontend corriendo en http://127.0.0.1:5173 con VITE_DATA_MODE=mock.
 *
 * Ejecutar (desde raíz del repo Frontend, con deps instaladas):
 *   node ../G6-Productos-Ofertas-docs/hitos/h6/evidencias/seguridad/reproducir-xss-categoria.mjs
 * Opcional: FRONTEND_ROOT=/ruta/al/frontend  o  --frontend-root=/ruta/al/frontend
 */
import { createRequire } from 'node:module';
import { existsSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const argRoot = process.argv.find((a) => a.startsWith('--frontend-root='))?.split('=')[1];
const candidates = [
  process.env.FRONTEND_ROOT,
  argRoot,
  path.resolve(__dirname, '../../../../../G6-Productos-Ofertas-frontend'), // Docs/hitos/h6/evidencias/seguridad -> Taller
  path.resolve(process.cwd(), '../G6-Productos-Ofertas-frontend'),
  path.resolve(process.cwd()),
].filter(Boolean);

const FRONTEND_ROOT = candidates.map((p) => path.resolve(p)).find((p) => existsSync(path.join(p, 'package.json')));
if (!FRONTEND_ROOT) {
  console.error('No se encontró repo Frontend. Define FRONTEND_ROOT o --frontend-root.');
  process.exit(1);
}
const frontendRequire = createRequire(path.join(FRONTEND_ROOT, 'package.json'));
let chromium;
try {
  ({ chromium } = frontendRequire('@playwright/test'));
} catch (error) {
  console.error(`No se pudo resolver @playwright/test desde ${FRONTEND_ROOT}.`);
  console.error('Instala dependencias en el repo Frontend o define FRONTEND_ROOT/--frontend-root.');
  console.error(String(error?.message ?? error));
  process.exit(1);
}

const BASE_URL = process.env.BASE_URL ?? 'http://127.0.0.1:5173';
const PAYLOAD = '<img src=x onerror=window.__h6xss=1><svg data-h6xss="RUN_ID">';

const browser = await chromium.launch({ headless: true });
const context = await browser.newContext({ viewport: { width: 1440, height: 900 } });
const page = await context.newPage();
let dialogSeen = false;
page.on('dialog', async (d) => { dialogSeen = true; await d.dismiss(); });

try {
  await page.goto(`${BASE_URL}/categorias/nueva`, { waitUntil: 'networkidle' });
  await page.getByLabel('Nombre', { exact: false }).fill(PAYLOAD);
  await page.getByLabel('Descripción (opcional)', { exact: false }).fill('desc benign');
  await page.getByRole('button', { name: 'Crear categoría' }).click();
  await page.getByRole('dialog', { name: 'Confirmar slug SEO' }).waitFor({ state: 'visible', timeout: 10000 });
  await page.getByRole('dialog', { name: 'Confirmar slug SEO' }).getByRole('button', { name: 'Crear categoría' }).click();
  await page.getByText('Categoría creada').waitFor({ state: 'visible', timeout: 10000 });

  await page.getByRole('button', { name: 'Volver al árbol de categorías' }).click();
  await page.waitForURL(/\/categorias$/, { timeout: 10000 });
  await page.waitForLoadState('networkidle').catch(() => {});
  await page.waitForFunction(() => document.querySelectorAll('.mantine-Skeleton-root').length === 0, { timeout: 15000 }).catch(() => {});
  await page.getByText('Calzado', { exact: false }).first().waitFor({ state: 'visible', timeout: 15000 });
  const payloadLocator = page.getByText(PAYLOAD, { exact: false }).first();
  await payloadLocator.waitFor({ state: 'visible', timeout: 15000 });
  await page.waitForTimeout(500);

  const result = {
    dialogSeen,
    skeletonCount: await page.locator('.mantine-Skeleton-root').count(),
    payloadVisibleAsText: await payloadLocator.isVisible(),
    payloadTextInDom: await page.evaluate((p) => document.body.innerText.includes(p), PAYLOAD),
    injectedImgCount: await page.locator('img[src="x"]').count(),
    injectedSvgCount: await page.locator('svg[data-h6xss="RUN_ID"]').count(),
    xssFlag: await page.evaluate(() => window.__h6xss === 1),
    tableRows: await page.locator('table tbody tr').count(),
    url: page.url(),
  };
  console.log(JSON.stringify(result, null, 2));

  const ok = !result.dialogSeen && result.skeletonCount === 0 && result.payloadVisibleAsText && result.payloadTextInDom
    && result.injectedImgCount === 0 && result.injectedSvgCount === 0 && result.xssFlag === false && result.tableRows > 0;
  if (!ok) { console.error('FAIL: assertion(s) did not hold'); process.exit(2); }
  console.log('PASS: XSS payload rendered as literal text, no injected nodes, no JS execution.');
} finally {
  await context.close();
  await browser.close();
}
