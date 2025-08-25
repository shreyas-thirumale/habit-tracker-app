import { Page, Locator } from '@playwright/test';

export async function clickGetStarted(page: Page): Promise<boolean> {
  const candidates: Locator[] = [
    page.getByRole('button', { name: /get started/i }),
    page.getByText(/get started/i),
    page.locator('text=/^Get\\s*Started$/i')
  ];
  for (const c of candidates) {
    if (await c.count()) {
      const btn = c.first();
      await btn.scrollIntoViewIfNeeded().catch(() => {});
      await btn.click({ force: true }).catch(() => {});
      return true;
    }
  }
  // last-resort tap near bottom center (Flutter non-semantic button)
  const box = await page.viewportSize();
  if (box) await page.mouse.click(box.width / 2, box.height - 60).catch(() => {});
  return false;
}
