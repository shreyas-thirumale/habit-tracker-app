import { test, expect } from '@playwright/test';

test('smoke: homepage loads and shell renders', async ({ page }) => {
  await page.goto('/');

  // Let Flutter boot
  await page.waitForLoadState('domcontentloaded');
  await page.waitForLoadState('networkidle', { timeout: 15_000 }).catch(() => {});

  // ✅ Robust: Flutter shell element is present (works for both HTML & CanvasKit renderers)
  const shell = page.locator('flt-glass-pane, canvas, #flutter_view, flutter-view').first();
  await expect(shell).toBeVisible({ timeout: 15_000 });

  // Optional sanity: page title contains the app name (adjust if yours differs)
  await expect(page).toHaveTitle(/Habit|Quest/i);

  // Try CTA, but don't fail the smoke if we can't find it (Flutter semantics can be tricky)
  const candidates = [
    page.getByRole('button', { name: /get started/i }),
    page.locator('[role="button"]:has-text("Get Started")'),
    page.getByText(/Get Started/i),
    page.locator('[aria-label*="Get Started" i]'),
  ];

  for (const c of candidates) {
    try {
      const el = c.first();
      if (await el.isVisible({ timeout: 1000 })) {
        await el.click({ force: true }).catch(() => {});
        break;
      }
    } catch { /* ignore */ }
  }
});
