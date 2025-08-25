import { test, expect } from '@playwright/test';

const HAS_CREDS = !!process.env.TEST_EMAIL && !!process.env.TEST_PASSWORD;
test.skip(!HAS_CREDS, 'Requires TEST_EMAIL and TEST_PASSWORD');

test('happy-path: login and key action', async ({ page }) => {
  const email = process.env.TEST_EMAIL!;
  const password = process.env.TEST_PASSWORD!;

  await page.goto('/');
  await page.waitForLoadState('domcontentloaded');
  await page.waitForLoadState('networkidle', { timeout: 15_000 }).catch(() => {});

  // Navigate to login
  const loginBtn = page.getByRole('button', { name: /sign in|log in|continue/i }).first();
  if (await loginBtn.count()) await loginBtn.click({ force: true }).catch(() => {});

  // Fill credentials (label OR placeholder fallback)
  const emailInput = page.getByLabel(/email/i).or(page.getByPlaceholder(/email/i)).first();
  const passInput  = page.getByLabel(/password/i).or(page.getByPlaceholder(/password/i)).first();
  await emailInput.fill(email, { timeout: 10_000 });
  await passInput.fill(password);

  const submit = page.getByRole('button', { name: /sign in|log in|continue/i }).first();
  await submit.click({ force: true });

  // Key action / landing assertion (tweak to a stable post-login signal)
  await expect(
    page.getByText(/welcome|dashboard|today'?s habits/i).first()
  ).toBeVisible({ timeout: 15_000 });
});
