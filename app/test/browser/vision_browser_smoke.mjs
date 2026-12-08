import assert from 'node:assert/strict';
import { writeFile } from 'node:fs/promises';
import { connect } from '../../tool/chrome_client.mjs';
import { actions } from './browser_actions.mjs';

const browser = await connect(Number(process.argv[2]));
const ui = actions(browser);
const title = `T6 English ${Date.now()}`;
const target = new Date(Date.now() + 30 * 86400000).toISOString().slice(0, 10);
try {
  await browser.call('Emulation.setDeviceMetricsOverride', {
    width: 1200, height: 1000, deviceScaleFactor: 1, mobile: false,
  });
  await browser.evaluate("location.hash = '/login'");
  await register();
  await create();
  await review();
  await ui.click('Looks good');
  await ui.waitText('Your bottles');
  await ui.waitText('0 / 11 balls');
  await ui.waitText('1 steps completed');
  await reload();
  console.log('PASS: real-backend register, home, create, review, edit, delete, counts and reload persistence.');
} finally {
  const screenshot = await browser.call('Page.captureScreenshot');
  await writeFile('build/t6-home.png', Buffer.from(screenshot.data, 'base64'));
  browser.close();
}

async function register() {
  await browser.waitFor(`(document.querySelector('flt-semantics-placeholder')?.click(),
    document.body.innerText.includes('Welcome back') || document.body.innerText.includes('Log out'))`);
  if (await browser.evaluate("document.body.innerText.includes('Log out')")) await ui.click('Log out');
  await ui.waitText('Welcome back');
  await ui.click('NEW HERE? CREATE AN ACCOUNT');
  await ui.fill('Name', 'T6 Smoke');
  await ui.fill('Email', `t6-${Date.now()}@example.com`);
  await ui.fill('Password', 't6-smoke-password');
  await ui.click('Create account');
  await ui.waitText('Your bottles');
  await ui.waitText('Your first bottle starts with a wish.');
}

async function create() {
  await ui.click('Create vision');
  await ui.fill('Title', title);
  await ui.fill('Description', 'Small steps for a calm beginning.');
  await ui.fill('Target date (YYYY-MM-DD)', target);
  await ui.click('Make my plan');
  await ui.waitText('Plan review');
  await ui.waitText('Feasibility: 85/100');
}

async function review() {
  await ui.click(`Find your starting point: ${title}`);
  await ui.click('Choose a small starting point');
  await ui.click('Edit Write one sentence about why this goal matters to you. Goal: ' + title);
  await ui.fill('Title', 'Practice one kind step');
  await ui.fill('Estimated minutes', '15');
  await ui.click('Save');
  await ui.waitText('Practice one kind step');
  await ui.click('Delete Practice one kind step');
  await ui.click('Delete');
  await ui.waitText('0 / 11 balls');
}

async function reload() {
  await browser.call('Page.reload');
  await ui.waitText('Your bottles');
  await ui.waitText('0 / 11 balls');
  assert.equal(await browser.evaluate('Object.values(localStorage).every(value => !value.includes("eyJ"))'), true);
}
