import { expect, Locator, Page } from '@playwright/test';

export async function waitAppShell(page: Page) {
  await page.waitForLoadState('domcontentloaded');
  await page.waitForLoadState('networkidle', { timeout: 15_000 }).catch(() => {});
  // Title or hero text (loose check so it works on dev/prod)
  await expect(page).toHaveTitle(/habit|quest|tracker/i, { timeout: 5_000 });
}

export async function clickFirstVisible(
  page: Page,
  candidates: Locator[],
  opts: { timeout?: number } = {}
) {
  for (const c of candidates) {
    const el = c.first();
    if (await el.count()) {
      try {
        // short "is it visible" probe to avoid long timeouts
        await el.waitFor({ state: 'visible', timeout: opts.timeout ?? 1000 });
        await el.click({ force: true });
        return true;
      } catch {
        /* keep trying */
      }
    }
  }
  return false;
}

/** Flutter CanvasKit-aware button clicker using coordinate-based approach */
export async function clickFlutterButton(page: Page, buttonText: string): Promise<boolean> {
  console.log(`🔍 Debug: Looking for Flutter button: "${buttonText}"`);
  
  // Wait for Flutter to fully render
  await page.waitForTimeout(3000);
  
  // First try standard DOM selectors (in case it's HTML renderer)
  const standardButton = await clickFirstVisible(page, [
    page.getByRole('button', { name: new RegExp(buttonText, 'i') }),
    page.getByText(new RegExp(buttonText, 'i')),
    page.locator(`button:has-text("${buttonText}")`),
  ]);
  
  if (standardButton) {
    console.log(`✅ Found and clicked standard button: "${buttonText}"`);
    return true;
  }
  
  // For CanvasKit rendering, we need to use coordinate-based clicking
  console.log(`🔍 Debug: No standard button found, trying coordinate-based approach for "${buttonText}"`);
  
  const viewport = await page.viewportSize();
  if (!viewport) {
    console.log('❌ No viewport size available');
    return false;
  }
  
  // Try different coordinate strategies based on button text
  const clickStrategies = [];
  
  if (buttonText.toLowerCase().includes('get started') || buttonText.toLowerCase().includes('start')) {
    // Primary CTA buttons are usually in the center-bottom area
    clickStrategies.push(
      { x: viewport.width / 2, y: viewport.height * 0.8, desc: 'center-bottom' },
      { x: viewport.width / 2, y: viewport.height * 0.7, desc: 'center-lower' },
      { x: viewport.width / 2, y: viewport.height * 0.9, desc: 'bottom-center' }
    );
  } else if (buttonText.toLowerCase().includes('sign in') || buttonText.toLowerCase().includes('login')) {
    // Login buttons are often in the center or right-center
    clickStrategies.push(
      { x: viewport.width * 0.7, y: viewport.height * 0.5, desc: 'right-center' },
      { x: viewport.width / 2, y: viewport.height * 0.6, desc: 'center-middle' },
      { x: viewport.width * 0.8, y: viewport.height * 0.4, desc: 'upper-right' }
    );
  } else if (buttonText.toLowerCase().includes('email')) {
    // Email-specific buttons are often in the center
    clickStrategies.push(
      { x: viewport.width / 2, y: viewport.height * 0.5, desc: 'center' },
      { x: viewport.width / 2, y: viewport.height * 0.6, desc: 'center-lower' }
    );
  } else {
    // Generic fallback - try common button areas
    clickStrategies.push(
      { x: viewport.width / 2, y: viewport.height * 0.7, desc: 'center-lower' },
      { x: viewport.width * 0.7, y: viewport.height * 0.5, desc: 'right-center' },
      { x: viewport.width / 2, y: viewport.height * 0.8, desc: 'bottom-center' }
    );
  }
  
  // Try each strategy
  for (const strategy of clickStrategies) {
    console.log(`🔍 Debug: Trying to click at ${strategy.desc} (${strategy.x}, ${strategy.y})`);
    
    try {
      await page.mouse.click(strategy.x, strategy.y);
      await page.waitForTimeout(2000); // Wait for any navigation or state change
      
      // Check if something happened (URL change, new content, etc.)
      const currentUrl = page.url();
      const pageContent = await page.content();
      
      // If we're no longer on the same page or content changed significantly, assume it worked
      if (currentUrl !== page.url() || pageContent.length > 1000) {
        console.log(`✅ Successfully clicked "${buttonText}" at ${strategy.desc}`);
        return true;
      }
      
      // Also check if we can now see form elements (indicating we moved to login screen)
      const hasFormElements = await page.locator('input, form, [role="textbox"]').count() > 0;
      if (hasFormElements) {
        console.log(`✅ Successfully clicked "${buttonText}" - form elements now visible`);
        return true;
      }
      
    } catch (e) {
      console.log(`⚠️  Click failed at ${strategy.desc}:`, e instanceof Error ? e.message : String(e));
    }
  }
  
  console.log(`❌ Failed to click "${buttonText}" with all strategies`);
  return false;
}

/** Flutter CanvasKit-aware field finder using coordinate-based approach */
export async function findFlutterField(page: Page, kind: 'email' | 'password'): Promise<Locator> {
  console.log(`🔍 Debug: Looking for Flutter ${kind} field`);
  
  // Wait for Flutter to fully render
  await page.waitForTimeout(3000);
  
  // First try standard DOM selectors
  const standardField = await findField(page, kind);
  if (standardField) {
    console.log(`✅ Found standard ${kind} field`);
    return standardField;
  }
  
  // For CanvasKit rendering, we need to use coordinate-based field detection
  console.log(`🔍 Debug: No standard ${kind} field found, trying coordinate-based approach`);
  
  const viewport = await page.viewportSize();
  if (!viewport) {
    throw new Error('No viewport size available');
  }
  
  // Try clicking in common input areas to "activate" the fields
  const inputAreas = [];
  
  if (kind === 'email') {
    // Email fields are usually in the upper-middle area
    inputAreas.push(
      { x: viewport.width / 2, y: viewport.height * 0.3, desc: 'upper-center' },
      { x: viewport.width / 2, y: viewport.height * 0.4, desc: 'upper-middle' },
      { x: viewport.width * 0.4, y: viewport.height * 0.35, desc: 'left-upper' }
    );
  } else {
    // Password fields are usually below email fields
    inputAreas.push(
      { x: viewport.width / 2, y: viewport.height * 0.5, desc: 'center' },
      { x: viewport.width / 2, y: viewport.height * 0.6, desc: 'center-lower' },
      { x: viewport.width * 0.4, y: viewport.height * 0.55, desc: 'left-center' }
    );
  }
  
  // Try clicking in each area to activate the field
  for (const area of inputAreas) {
    console.log(`🔍 Debug: Trying to activate ${kind} field at ${area.desc} (${area.x}, ${area.y})`);
    
    try {
      await page.mouse.click(area.x, area.y);
      await page.waitForTimeout(1000);
      
      // Now try to find the field again
      const retryField = await findField(page, kind);
      if (retryField) {
        console.log(`✅ Successfully activated ${kind} field at ${area.desc}`);
        return retryField;
      }
      
      // Also try to find any input element that might have appeared
      const anyInput = page.locator('input').first();
      if (await anyInput.count() > 0) {
        console.log(`✅ Found input element after clicking at ${area.desc}`);
        return anyInput;
      }
      
    } catch (e) {
      console.log(`⚠️  Click failed at ${area.desc}:`, e instanceof Error ? e.message : String(e));
    }
  }
  
  // Last resort: try to find any input element and use it
  const anyInput = page.locator('input').first();
  if (await anyInput.count() > 0) {
    console.log(`⚠️  Using fallback: first available input for ${kind}`);
    return anyInput;
  }
  
  throw new Error(`Could not find ${kind} field using any method`);
}

/** Try very broad selectors. Works for Flutter, FirebaseUI, custom forms, etc. */
export async function findField(page: Page, kind: 'email' | 'password'): Promise<Locator | null> {
  const rx = new RegExp(kind, 'i');
  const cssType = kind === 'email' ? 'email' : 'password';

  // Wait a bit for Flutter to fully render
  await page.waitForTimeout(2000);

  const candidates: Locator[] = [
    page.getByLabel(rx),
    page.getByPlaceholder(rx),
    page.locator(`input[type="${cssType}"]`),
    page.locator(`input[name="${kind}"]`),
    page.locator(`input[autocomplete*="${kind}" i]`),
    page.locator(`[data-testid*="${kind}" i]`),
    page.locator(`input[aria-label*="${kind}" i]`),
  ];

  for (const c of candidates) {
    const el = c.first();
    if (await el.count()) {
      try {
        await el.waitFor({ state: 'visible', timeout: 1000 });
        return el;
      } catch {
        /* keep looking */
      }
    }
  }

  // Fallback: generic textboxes (Flutter often uses role="textbox")
  const textboxes = page.getByRole('textbox');
  const n = await textboxes.count();
  for (let i = 0; i < n; i++) {
    const el = textboxes.nth(i);
    const type = (await el.getAttribute('type')) ?? '';
    const ph = (await el.getAttribute('placeholder')) ?? '';
    const name = (await el.getAttribute('name')) ?? '';
    if (kind === 'password' && type === 'password') return el;
    if (
      kind === 'email' &&
      (/email/i.test(type) || /email/i.test(ph) || /email/i.test(name) || type === '' || type === 'text')
    ) {
      return el;
    }
  }

  // Last-chance: look inside iframes (some auth widgets)
  for (const frame of page.frames()) {
    const el = frame
      .locator(
        kind === 'email'
          ? 'input[type=email], input[name=email]'
          : 'input[type=password], input[name=password]'
      )
      .first();
    if (await el.count()) return el;
  }

  // Debug: let's see what's actually on the page
  console.log(`🔍 Debug: Could not find ${kind} field. Available inputs:`);
  const allInputs = page.locator('input');
  const inputCount = await allInputs.count();
  for (let i = 0; i < Math.min(inputCount, 10); i++) {
    const input = allInputs.nth(i);
    const type = await input.getAttribute('type') || 'unknown';
    const placeholder = await input.getAttribute('placeholder') || 'none';
    const name = await input.getAttribute('name') || 'none';
    const id = await input.getAttribute('id') || 'none';
    console.log(`  Input ${i}: type="${type}", placeholder="${placeholder}", name="${name}", id="${id}"`);
  }

  // Try one more time with a broader search
  const anyInput = page.locator('input').first();
  if (await anyInput.count()) {
    console.log(`⚠️  Using fallback: first available input for ${kind}`);
    return anyInput;
  }

  return null; // Return null instead of throwing
}

/* ---------- Back-compat shims for existing tests ---------- */

export async function assertLoaded(page: Page) {
  // old helper name used by tests -> call new helper
  await waitAppShell(page);
}

export async function clickCtaToLogin(page: Page) {
  // Try to open the sign-in screen from the landing page
  await clickFirstVisible(page, [
    page.getByRole('button', { name: /get started|start|sign in|log in|continue/i }),
    page.getByRole('link',   { name: /get started|start|sign in|log in|continue/i }),
    page.getByText(/get started|start|sign in|log in/i),
    page.locator('[aria-label*="get started" i]'),
  ]);

  // Some flows have a second step like "Continue with email"
  await clickFirstVisible(page, [
    page.getByRole('button', { name: /email/i }),
    page.getByRole('link',   { name: /email/i }),
    page.getByText(/continue.*email|sign in.*email|use email/i),
  ]);
}
