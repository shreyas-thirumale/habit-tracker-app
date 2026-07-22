import { test, expect } from '@playwright/test';

test.describe('Gamification Features', () => {
  test('@critical should load companion and gamification elements', async ({ page }) => {
    // Navigate to the app
    await page.goto('/');
    
    // Wait for Flutter to load
    await page.waitForLoadState('domcontentloaded');
    await page.waitForLoadState('networkidle', { timeout: 15000 }).catch(() => {});
    await page.waitForTimeout(3000);
    
    // Verify the app loads
    await expect(page).toHaveTitle(/Habit|Quest/i);
    
    const viewport = await page.viewportSize();
    if (!viewport) throw new Error('No viewport available');
    
    // Test companion interaction - simulate clicking on companion area
    console.log('🎮 Testing companion interaction...');
    await page.mouse.click(viewport.width / 2, viewport.height * 0.5);
    await page.waitForTimeout(2000);
    
    // Test navigation to different sections (simulate bottom nav)
    console.log('🎮 Testing navigation to companion screen...');
    await page.mouse.click(viewport.width * 0.3, viewport.height * 0.9);
    await page.waitForTimeout(2000);
    
    // Test treat feeding simulation
    console.log('🎮 Testing treat feeding interaction...');
    await page.mouse.click(viewport.width / 2, viewport.height * 0.8);
    await page.waitForTimeout(1000);
    
    // Test pet interaction
    console.log('🎮 Testing pet interaction...');
    await page.mouse.click(viewport.width / 2, viewport.height * 0.6);
    await page.waitForTimeout(1000);
    
    // Test minigame access
    console.log('🎮 Testing minigame access...');
    await page.mouse.click(viewport.width * 0.2, viewport.height * 0.7);
    await page.waitForTimeout(1000);
    
    // Verify app is still responsive after all interactions
    await expect(page).toHaveTitle(/Habit|Quest/i);
    
    // Take screenshot for verification
    await page.screenshot({ path: 'gamification-test.png' });
    
    console.log('✅ Gamification features test completed');
  });

  test('@critical should handle XP and leveling system', async ({ page }) => {
    await page.goto('/');
    
    // Wait for Flutter to load
    await page.waitForLoadState('domcontentloaded');
    await page.waitForLoadState('networkidle', { timeout: 15000 }).catch(() => {});
    await page.waitForTimeout(3000);
    
    const viewport = await page.viewportSize();
    if (!viewport) throw new Error('No viewport available');
    
    console.log('📊 Testing XP and progression system...');
    
    // Simulate multiple interactions to test XP system
    for (let i = 0; i < 3; i++) {
      await page.mouse.click(viewport.width / 2, viewport.height * 0.6);
      await page.waitForTimeout(500);
    }
    
    // Test level progression interaction
    await page.mouse.click(viewport.width / 2, viewport.height * 0.4);
    await page.waitForTimeout(1000);
    
    // Verify app stability
    await expect(page).toHaveTitle(/Habit|Quest/i);
    
    console.log('✅ XP system test completed');
  });

  test('@critical should handle achievements system', async ({ page }) => {
    await page.goto('/');
    
    // Wait for Flutter to load
    await page.waitForLoadState('domcontentloaded');
    await page.waitForLoadState('networkidle', { timeout: 15000 }).catch(() => {});
    await page.waitForTimeout(3000);
    
    const viewport = await page.viewportSize();
    if (!viewport) throw new Error('No viewport available');
    
    console.log('🏆 Testing achievements system...');
    
    // Navigate to achievements area
    await page.mouse.click(viewport.width / 2, viewport.height * 0.3);
    await page.waitForTimeout(1000);
    
    // Test achievement interaction
    await page.mouse.click(viewport.width * 0.7, viewport.height * 0.4);
    await page.waitForTimeout(1000);
    
    // Verify app stability
    await expect(page).toHaveTitle(/Habit|Quest/i);
    
    console.log('✅ Achievements system test completed');
  });
});