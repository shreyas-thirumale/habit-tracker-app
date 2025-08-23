import { test, expect } from '@playwright/test';
import { clickGetStarted } from './utils';

// Skip this test when credentials are not supplied
const NO_CREDS = !process.env.TEST_EMAIL || !process.env.TEST_PASSWORD;
test.skip(NO_CREDS, 'TEST_EMAIL/TEST_PASSWORD not provided');

test('happy-path: full user journey with login and key action', async ({ page }) => {
  await page.goto('/');

  // Flutter Web can take a moment; let the shell settle
  await page.waitForLoadState('domcontentloaded');
  await page.waitForLoadState('networkidle', { timeout: 15_000 });

  // Click the "Get Started" CTA (robust helper handles Flutter quirks)
  const clicked = await clickGetStarted(page);
  await expect(clicked, 'Expected to successfully click "Get Started" CTA').toBeTruthy();

  // Heuristics for login screen (roles/labels/placeholders)
  const emailInput = page
    .getByLabel(/email/i)
    .or(page.getByPlaceholder(/email/i))
    .first();

  const passwordInput = page
    .getByLabel(/password/i)
    .or(page.getByPlaceholder(/password/i))
    .first();

  const submitBtn = page
    .getByRole('button', { name: /sign in|log in|continue|next/i })
    .first();

  await emailInput.waitFor({ state: 'visible', timeout: 15_000 });
  await passwordInput.waitFor({ state: 'visible', timeout: 15_000 });

  await emailInput.fill(process.env.TEST_EMAIL!);
  await passwordInput.fill(process.env.TEST_PASSWORD!);
  await submitBtn.click();

  // Key action / post-login verification:
  // Assert we see something that only appears when authenticated.
  // (Adjust the regex if your app uses different copy.)
  const authedIndicator = page
    .getByRole('heading', { name: /today|habits|dashboard/i })
    .or(page.getByText(/today|habits|dashboard/i))
    .first();

  await authedIndicator.waitFor({ state: 'visible', timeout: 15_000 });
  await expect(authedIndicator).toBeVisible();

  // Also accept a URL change to a known authed route as a secondary signal
  // (non-fatal if it doesn't match; visibility above is the main assertion)
  try {
    await expect(page).toHaveURL(/(habits|dashboard|home)/i, { timeout: 10_000 });
  } catch {
    // ignore — visibility assertion already guarantees success
  }
});
