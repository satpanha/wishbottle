import assert from 'node:assert/strict';
import { writeFile } from 'node:fs/promises';
import { setTimeout as delay } from 'node:timers/promises';
import { connect } from '../../tool/chrome_client.mjs';
import { actions } from './browser_actions.mjs';

const browser = await connect(Number(process.argv[2]));
const ui = actions(browser);
const title = 'Learn basic English in 30 days';
const email = `t10-${Date.now()}@example.com`;
const password = 't10-browser-demo-password';
let completionResult;
try {
  await browser.call('Network.enable');
  observeCompletions();
  await browser.call('Page.bringToFront');
  await browser.call('Emulation.setDeviceMetricsOverride', {
    width: 1200, height: 1000, deviceScaleFactor: 1, mobile: false,
  });
  await session();
  console.log('Verified register, login error/success and encrypted session reload.');
  await createAndEdit();
  await complete('Practice one English sentence', 1, true);
  await complete('Choose one small part of the goal to explore.', 2);
  await complete(`List the materials or information for your first step. Goal: ${title}`, 3);
  await profile(50, 1);
  console.log('Verified edited plan, three balls, 50 XP, task bonus, reflections and Profile.');
  await replan();
  console.log('Verified overdue replan preserves three completed activities.');
  await fillBottle();
  await share();
  await deleteVision();
  console.log('PASS: T10 register/login/reload, create/edit, 3 completions (50 XP), task bonus,');
  console.log('reflection Save/Skip, profile, overdue replan, full bottle, sharing and deletion.');
} finally {
  const screenshot = await browser.call('Page.captureScreenshot');
  await writeFile('build/t10-final.png', Buffer.from(screenshot.data, 'base64'));
  browser.close();
}

async function session() {
  await browser.evaluate("location.hash = '/login'");
  await browser.call('Page.reload');
  await browser.waitFor(`(document.querySelector('flt-semantics-placeholder')?.click(),
    document.body.innerText.includes('Welcome back') || document.body.innerText.includes('Log out'))`);
  if (await browser.evaluate("document.body.innerText.includes('Log out')")) await ui.click('Log out');
  await ui.waitText('Welcome back');
  await ui.click('New here? Create an account');
  await ui.fill('Name', 'T10 QA');
  await ui.fill('Email', email);
  await ui.fill('Password', password);
  await ui.click('Create account');
  await ui.waitText('Your bottles');
  await ui.click('Log out');
  await ui.fill('Email', email);
  await ui.fill('Password', 'incorrect-password');
  await ui.click('Log in');
  await ui.waitText('Email or password is incorrect.');
  await ui.fill('Password', password);
  await ui.click('Log in');
  await ui.waitText('Your bottles');
  await browser.call('Page.reload');
  await ui.waitText('Your bottles');
  assert(await browser.evaluate('Object.values(localStorage).every(v => !v.includes("eyJ"))'));
}

async function createAndEdit() {
  await ui.click('Create vision');
  await ui.fill('Title', title);
  await ui.fill('Target date (YYYY-MM-DD)', date(30));
  await ui.click('Make my plan');
  await ui.waitText('Feasibility: 85/100');
  await ui.click(`Find your starting point: ${title}`);
  await ui.click('Choose a small starting point');
  await ui.click(`Edit Write one sentence about why this goal matters to you. Goal: ${title}`);
  await ui.fill('Title', 'Practice one English sentence');
  await ui.fill('Estimated minutes', '15');
  await ui.click('Save');
  await ui.waitText('Practice one English sentence');
  await ui.click('Looks good');
  await ui.waitText('0 / 12 balls');
  await ui.click(title);
  await ui.waitText('Vision detail');
}

async function complete(label, balls, save = false) {
  completionResult = null;
  await ui.click(`Complete ${label}`);
  await browser.waitFor('!!document.querySelector(\'[aria-label="Reflection (optional)"]\')');
  for (let attempt = 0; !completionResult && attempt < 100; attempt++) await delay(100);
  assert.equal(completionResult.bottle.balls, balls);
  if (save) {
    await ui.fill('Reflection (optional)', 'I practiced a small step and showed up.');
    await ui.click('Save');
  } else {
    await ui.click('Skip');
  }
  if (completionResult.user.leveledUp || completionResult.bottle.isFull || completionResult.newBadges.length) {
    await ui.waitText('Keep going');
    await ui.click('Keep going');
  }
  await ui.waitText(`${balls} / `);
  await delay(1800);
}

function observeCompletions() {
  const requests = new Set();
  browser.socket.addEventListener('message', async ({data}) => {
    const message = JSON.parse(data);
    if (message.method === 'Network.responseReceived' &&
        message.params.response.status === 200 && message.params.response.url.endsWith('/complete')) {
      requests.add(message.params.requestId);
    }
    if (message.method === 'Network.loadingFinished' && requests.delete(message.params.requestId)) {
      const result = await browser.call('Network.getResponseBody', {requestId: message.params.requestId});
      completionResult = JSON.parse(result.body);
    }
  });
}

async function profile(xp, level) {
  await ui.click('Back');
  await ui.waitText('Your bottles');
  await ui.waitText('1-day streak');
  await ui.click('Profile');
  await ui.waitText(`Level ${level}`);
  await ui.waitText(`${xp % 100} / 100 XP`);
  await ui.waitText('Current streak: 1 days');
  await ui.waitText('First Ball');
  await ui.waitText('Reminders are available on Android and iOS.');
  await ui.click('Back');
  await ui.click(title);
}

async function replan() {
  await ui.click('Edit plan');
  await ui.click(`Find your starting point: ${title}`);
  await ui.click('Gather what you need');
  await ui.click('Edit Gather what you need');
  await ui.fill('Due date (YYYY-MM-DD)', date(-1));
  await ui.click('Save');
  await ui.click('Looks good');
  await ui.waitText('Your bottles');
  await ui.click(title);
  await ui.waitText('Re-plan with AI');
  await ui.click('Re-plan with AI');
  await ui.waitText('3 / 15 balls');
  await ui.waitText('Completed Practice one English sentence');
}

async function fillBottle() {
  for (let balls = 4; balls <= 15; balls++) {
    const label = await nextActivity();
    await complete(label.slice('Complete '.length), balls, balls <= 7);
  }
  await ui.waitText('15 / 15 balls');
}

async function nextActivity() {
  for (let attempt = 0; attempt < 30; attempt++) {
    const label = await browser.evaluate(`[...document.querySelectorAll('[role="button"]')]
      .map(e => e.getAttribute('aria-label') || e.textContent.trim())
      .find(label => label.startsWith('Complete '))`);
    if (label) return label;
    await browser.call('Input.dispatchMouseEvent', {
      type: 'mouseWheel', x: 500, y: 300, deltaX: 0, deltaY: 300,
    });
    await delay(100);
  }
  throw new Error('An incomplete activity must be reachable');
}

async function share() {
  await ui.click('Share achievement');
  await ui.waitText('Text copied to your clipboard.');
  await profile(390, 4);
  await ui.waitText('Share achievement');
}

async function deleteVision() {
  await ui.click('Edit plan');
  await ui.click(`Delete ${title}`);
  await ui.click('Delete');
  await ui.waitText('Your first bottle starts with a wish.');
  await browser.call('Page.reload');
  await ui.waitText('Your first bottle starts with a wish.');
}

function date(offset) {
  const today = new Date();
  today.setDate(today.getDate() + offset);
  return `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, '0')}-${String(today.getDate()).padStart(2, '0')}`;
}
