import { writeFile } from 'node:fs/promises';
import { connect } from '../../tool/chrome_client.mjs';
import { actions } from './browser_actions.mjs';

const browser = await connect(Number(process.argv[2]));
const ui = actions(browser);
const title = `T7 English ${Date.now()}`;
const target = new Date(Date.now() + 30 * 86400000).toISOString().slice(0, 10);
try {
  await browser.call('Emulation.setDeviceMetricsOverride', {
    width: 1000, height: 1000, deviceScaleFactor: 1, mobile: false,
  });
  await register();
  await create();
  await completeAndReflect();
  await completeAndSkip();
  await home();
  console.log('PASS: real-backend completion, XP, ball drop, reflection Save/Skip, Home/Today refresh.');
} finally {
  browser.close();
}

async function register() {
  await browser.evaluate("location.hash = '/'");
  await browser.waitFor(`(document.querySelector('flt-semantics-placeholder')?.click(),
    document.body.innerText.includes('Welcome back') || document.body.innerText.includes('Log out'))`);
  if (await browser.evaluate("document.body.innerText.includes('Log out')")) await ui.click('Log out');
  await ui.waitText('Welcome back');
  await ui.click('New here? Create an account');
  await ui.fill('Name', 'T7 Smoke');
  await ui.fill('Email', `t7-${Date.now()}@example.com`);
  await ui.fill('Password', 't7-smoke-password');
  await ui.click('Create account');
  await ui.waitText('Your bottles');
}

async function create() {
  await ui.click('Create vision');
  await ui.fill('Title', title);
  await ui.fill('Target date (YYYY-MM-DD)', target);
  await ui.click('Make my plan');
  await ui.waitText('Plan review');
  await ui.click('View bottle');
  await ui.waitText('Vision detail');
  await ui.waitText('0 / 12 balls');
}

async function completeAndReflect() {
  await ui.click(`Complete Write one sentence about why this goal matters to you. Goal: ${title}`);
  await screenshot('t7-ball-drop.png');
  await reflection();
  await screenshot('t7-reflection.png');
  await ui.fill('Reflection (optional)', 'I showed up for one small step.');
  await ui.click('Save');
  await ui.waitText('New badges earned!');
  await ui.click('Keep going');
  await ui.waitText('1 / 12 balls');
}

async function completeAndSkip() {
  await ui.click('Complete Choose one small part of the goal to explore.');
  await reflection();
  await ui.click('Skip');
  await ui.waitText('2 / 12 balls');
  await screenshot('t7-settled-balls.png');
}

async function home() {
  await ui.click('Back');
  await ui.waitText('Your bottles');
  await ui.waitText('2 / 12 balls');
  await ui.waitText('2 of 2 steps completed');
  await screenshot('t7-home.png');
}

async function screenshot(name) {
  const result = await browser.call('Page.captureScreenshot');
  await writeFile(`build/${name}`, Buffer.from(result.data, 'base64'));
}

async function reflection() {
  await browser.waitFor('!!document.querySelector(\'[aria-label="Reflection (optional)"]\')');
}
