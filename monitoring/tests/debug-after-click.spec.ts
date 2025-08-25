import { test, expect } from '@playwright/test';
import { clickFlutterButton } from './utils';

test('debug: what happens after clicking Get Started', async ({ page }) => {
  const BASE_URL = process.env.BASE_URL || 'https://qpc-habit-tracker-dev.web.app';
  
  console.log('🔍 Debug: Testing URL:', BASE_URL);
  
  await page.goto(BASE_URL, { waitUntil: 'load' });
  await page.waitForLoadState('domcontentloaded');
  await page.waitForLoadState('networkidle', { timeout: 15_000 }).catch(() => {});
  
  // Wait for Flutter to render
  await page.waitForTimeout(3000);
  
  console.log('🔍 Debug: Page title:', await page.title());
  console.log('🔍 Debug: Current URL:', page.url());
  
  // Take a screenshot before clicking
  await page.screenshot({ path: 'debug-before-click.png' });
  
  // Click Get Started
  console.log('🔍 Debug: Clicking Get Started button...');
  const clicked = await clickFlutterButton(page, 'Get Started');
  
  if (clicked) {
    console.log('✅ Get Started button was clicked successfully');
    
    // Wait for any navigation or state change
    await page.waitForTimeout(5000);
    
    // Take a screenshot after clicking
    await page.screenshot({ path: 'debug-after-click.png' });
    
    console.log('🔍 Debug: URL after click:', page.url());
    console.log('🔍 Debug: Page title after click:', await page.title());
    
    // Check if we navigated to a different page
    if (page.url() !== BASE_URL) {
      console.log('✅ Navigation detected - moved to different page');
    } else {
      console.log('⚠️  No navigation detected - still on same page');
    }
    
    // Look for any new elements that might have appeared
    const allInputs = page.locator('input');
    const inputCount = await allInputs.count();
    console.log(`🔍 Debug: Found ${inputCount} inputs after click`);
    
    for (let i = 0; i < Math.min(inputCount, 10); i++) {
      const input = allInputs.nth(i);
      const type = await input.getAttribute('type') || 'no type';
      const placeholder = await input.getAttribute('placeholder') || 'no placeholder';
      const name = await input.getAttribute('name') || 'no name';
      const id = await input.getAttribute('id') || 'no id';
      console.log(`  Input ${i}: type="${type}", placeholder="${placeholder}", name="${name}", id="${id}"`);
    }
    
    // Look for any forms
    const forms = page.locator('form');
    const formCount = await forms.count();
    console.log(`🔍 Debug: Found ${formCount} forms after click`);
    
    // Look for any text that might indicate we're on a login page
    const pageText = await page.textContent('body') || '';
    const loginKeywords = ['email', 'password', 'sign in', 'login', 'continue'];
    for (const keyword of loginKeywords) {
      if (pageText.toLowerCase().includes(keyword.toLowerCase())) {
        console.log(`🔍 Debug: Found keyword "${keyword}" in page text after click`);
      }
    }
    
    // Check if we can see any clickable elements
    const buttons = page.locator('button');
    const buttonCount = await buttons.count();
    console.log(`🔍 Debug: Found ${buttonCount} buttons after click`);
    
    for (let i = 0; i < Math.min(buttonCount, 10); i++) {
      const button = buttons.nth(i);
      const text = await button.textContent() || 'no text';
      console.log(`  Button ${i}: text="${text.trim()}"`);
    }
    
  } else {
    console.log('❌ Failed to click Get Started button');
  }
  
  console.log('🔍 Debug: Debug test completed. Check debug-before-click.png and debug-after-click.png for visual reference.');
});
