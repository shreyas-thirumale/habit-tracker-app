import { Page } from '@playwright/test';

/**
 * Robust helper to click the "Get Started" CTA on Flutter Web
 * Tries multiple locator strategies and falls back to coordinate clicking
 */
export async function clickGetStarted(page: Page): Promise<boolean> {
  // Try multiple robust locators for the purple "Get Started" bar
  const candidates = [
    page.getByRole('button', { name: /get\s*started/i }).first(),
    page.locator('[aria-label*="get started" i]').first(),
    page.locator('button:has-text(/get\\s*started/i)').first(),
    page.locator('div:has-text(/get\\s*started/i)').last(),
    page.locator('text=/Get\\s*Started/i').last(),
  ];

  let cta = null as null | ReturnType<typeof page.locator>;
  for (const cand of candidates) {
    const visible = await cand.isVisible().catch(() => false);
    if (visible) { 
      cta = cand; 
      break; 
    }
  }

  if (cta) {
    // Found a visible CTA, click it
    await cta.scrollIntoViewIfNeeded().catch(() => {});
    await cta.click({ force: true });
    return true;
  }

  // Fallback: click the purple bar by coordinates near the bottom-center
  // Try a few y-offsets to find the clickable area
  const vp = page.viewportSize()!;
  const x = vp.width / 2;
  const yOffsets = [40, 60, 80, 100]; // Try different distances from bottom
  
  for (const yOffset of yOffsets) {
    try {
      await page.mouse.click(x, vp.height - yOffset);
      // Wait a bit to see if anything happened
      await page.waitForTimeout(500);
      
      // Check if we're still on the same page (URL changed or CTA vanished)
      const currentUrl = page.url();
      if (currentUrl !== '/') {
        return true; // Success - we navigated away
      }
      
      // Check if CTA is now hidden
      const ctaStillVisible = await candidates.some(async (cand) => 
        await cand.isVisible().catch(() => false)
      );
      if (!ctaStillVisible) {
        return true; // Success - CTA vanished
      }
    } catch (e) {
      // Continue to next offset if this one fails
      continue;
    }
  }

  return false; // No successful click
}
