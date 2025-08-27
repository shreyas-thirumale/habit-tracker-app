import { test, expect } from '@playwright/test';

test.describe('Habit Tracking Flow', () => {
  test('@critical should allow a user to track a habit', async ({ page }) => {
    await page.goto('/dashboard'); // Assuming user is logged in and on dashboard
    // TODO: Replace with actual habit item selector
    await page.click('.habit-list-item:has-text("Drink Water") .track-button');
    // TODO: Replace with a selector that confirms the habit is marked as tracked
    await expect(page.locator('.habit-list-item:has-text("Drink Water") .tracked-status')).toHaveText('Completed');
  });
});
