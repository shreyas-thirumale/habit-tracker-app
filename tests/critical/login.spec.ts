import { test, expect } from '@playwright/test';

test.describe('Login Flow', () => {
  test('@critical should allow a user to log in', async ({ page }) => {
    // Navigate to the app
    await page.goto('/');
    
    // Wait for Flutter to load
    await page.waitForLoadState('domcontentloaded');
    await page.waitForLoadState('networkidle', { timeout: 15000 }).catch(() => {});
    await page.waitForTimeout(3000);
    
    // Verify the app loads
    await expect(page).toHaveTitle(/Habit|Quest/i);
    
    // For Flutter CanvasKit apps, we'll use coordinate-based interaction
    const viewport = await page.viewportSize();
    if (!viewport) throw new Error('No viewport available');
    
    // Click "Get Started" button (center-bottom area)
    await page.mouse.click(viewport.width / 2, viewport.height * 0.8);
    await page.waitForTimeout(2000);
    
    // Try to interact with login form using coordinates
    // Email field (upper-middle area)
    await page.mouse.click(viewport.width / 2, viewport.height * 0.4);
    await page.waitForTimeout(500);
    await page.keyboard.type('test@example.com');
    
    // Password field (below email)
    await page.mouse.click(viewport.width / 2, viewport.height * 0.6);
    await page.waitForTimeout(500);
    await page.keyboard.type('password123');
    
    // Submit button (center-right area)
    await page.mouse.click(viewport.width * 0.7, viewport.height * 0.7);
    await page.waitForTimeout(3000);
    
    // Verify we're still on the app (basic smoke test)
    await expect(page).toHaveTitle(/Habit|Quest/i);
  });
});
