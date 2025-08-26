import { test, expect } from '@playwright/test';

test.describe('Habit Creation Flow', () => {
  test('@critical should allow a user to create a new habit', async ({ page }) => {
    await page.goto('/dashboard'); // Assuming user is logged in and on dashboard
    // TODO: Replace with actual add habit button selector
    await page.click('.add-habit-button');
    // TODO: Replace with actual habit name input selector
    await page.fill('input[name="habitName"]', 'Drink Water');
    // TODO: Replace with actual save habit button selector
    await page.click('.save-habit-button');
    // TODO: Replace with a selector that confirms the habit is visible in the list
    await expect(page.locator('.habit-list-item:has-text("Drink Water")')).toBeVisible();
  });
});
