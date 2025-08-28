import { test, expect } from '@playwright/test';

test('debug: inspect page structure', async ({ page }) => {
  const BASE_URL = process.env.BASE_URL || 'https://qpc-habit-tracker-dev.web.app';
  
  console.log('🔍 Debug: Testing URL:', BASE_URL);
  
  await page.goto(BASE_URL, { waitUntil: 'load' });
  await page.waitForLoadState('domcontentloaded');
  await page.waitForLoadState('networkidle', { timeout: 15_000 }).catch(() => {});
  
  // Wait for Flutter to render
  await page.waitForTimeout(3000);
  
  console.log('🔍 Debug: Page title:', await page.title());
  console.log('🔍 Debug: Current URL:', page.url());
  
  // Take a screenshot
  await page.screenshot({ path: 'debug-homepage.png' });
  
  // Look for all buttons
  const buttons = page.locator('button');
  const buttonCount = await buttons.count();
  console.log(`🔍 Debug: Found ${buttonCount} buttons`);
  
  for (let i = 0; i < Math.min(buttonCount, 10); i++) {
    const button = buttons.nth(i);
    const text = await button.textContent() || 'no text';
    const role = await button.getAttribute('role') || 'no role';
    const ariaLabel = await button.getAttribute('aria-label') || 'no aria-label';
    console.log(`  Button ${i}: text="${text.trim()}", role="${role}", aria-label="${ariaLabel}"`);
  }
  
  // Look for all inputs
  const inputs = page.locator('input');
  const inputCount = await inputs.count();
  console.log(`🔍 Debug: Found ${inputCount} inputs`);
  
  for (let i = 0; i < Math.min(inputCount, 10); i++) {
    const input = inputs.nth(i);
    const type = await input.getAttribute('type') || 'no type';
    const placeholder = await input.getAttribute('placeholder') || 'no placeholder';
    const name = await input.getAttribute('name') || 'no name';
    const id = await input.getAttribute('id') || 'no id';
    console.log(`  Input ${i}: type="${type}", placeholder="${placeholder}", name="${name}", id="${id}"`);
  }
  
  // Look for all links
  const links = page.locator('a');
  const linkCount = await links.count();
  console.log(`🔍 Debug: Found ${linkCount} links`);
  
  for (let i = 0; i < Math.min(linkCount, 10); i++) {
    const link = links.nth(i);
    const text = await link.textContent() || 'no text';
    const href = await link.getAttribute('href') || 'no href';
    console.log(`  Link ${i}: text="${text.trim()}", href="${href}"`);
  }
  
  // Look for Flutter-specific elements
  const flutterElements = page.locator('flt-glass-pane, canvas, #flutter_view, flutter-view');
  const flutterCount = await flutterElements.count();
  console.log(`🔍 Debug: Found ${flutterCount} Flutter elements`);
  
  // Look for any text that might indicate login/sign-in
  const pageText = await page.textContent('body') || '';
  const loginKeywords = ['login', 'sign in', 'signin', 'get started', 'start'];
  for (const keyword of loginKeywords) {
    if (pageText.toLowerCase().includes(keyword.toLowerCase())) {
      console.log(`🔍 Debug: Found keyword "${keyword}" in page text`);
    }
  }
  
  console.log('🔍 Debug: Debug test completed. Check debug-homepage.png for visual reference.');
});
