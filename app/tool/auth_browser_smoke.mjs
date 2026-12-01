import assert from 'node:assert/strict';
import { setTimeout as delay } from 'node:timers/promises';
import { writeFile } from 'node:fs/promises';
import { connect } from './chrome_client.mjs';

const browser = await connect(Number(process.argv[2]));
const email = `t5-smoke-${Date.now()}@example.com`;
const password = 't5-smoke-password';
try {
  await browser.evaluate("location.hash = '/login'");
  await enableSemantics();
  await browser.waitFor(`(document.querySelector('flt-semantics-placeholder')?.click(),
    document.body.innerText.includes('Welcome back') || document.body.innerText.includes('Log out'))`);
  if (await browser.evaluate("document.body.innerText.includes('Log out')")) await logout();
  await register();
  await restore();
  await logout();
  await login();
  await logout();
  console.log('PASS: Chrome register, encrypted token persistence, reload, logout, login and API errors.');
} finally {
  const screenshot = await browser.call('Page.captureScreenshot');
  await writeFile('build/t5-auth.png', Buffer.from(screenshot.data, 'base64'));
  browser.close();
}

async function enableSemantics() {
  await browser.waitFor("document.querySelector('flutter-view') !== null");
  await browser.evaluate("document.querySelector('flt-semantics-placeholder')?.click()");
}

async function click(text) {
  const expression = `[...document.querySelectorAll('[role="button"]')]
    .find(element => element.textContent === ${JSON.stringify(text)})`;
  await browser.waitFor(`!!(${expression})`);
  await browser.evaluate(`(${expression}).click()`);
  await delay(400);
}

async function fill(label, text) {
  const selector = JSON.stringify(`input[aria-label="${label}"]`);
  await browser.waitFor(`!!document.querySelector(${selector})`);
  await browser.evaluate(`document.querySelector(${selector}).click()`);
  await browser.waitFor(`document.activeElement === document.querySelector(${selector})`);
  await delay(100);
  await browser.call('Input.dispatchKeyEvent', {type:'keyDown', key:'a', code:'KeyA', modifiers:2, windowsVirtualKeyCode:65});
  await browser.call('Input.dispatchKeyEvent', {type:'keyUp', key:'a', code:'KeyA', modifiers:2, windowsVirtualKeyCode:65});
  await browser.call('Input.insertText', { text });
}

async function waitText(text) {
  await browser.waitFor(`(document.querySelector('flt-semantics-placeholder')?.click(),
    document.body.innerText.includes(${JSON.stringify(text)}))`);
}

async function register() {
  await click('New here? Create an account');
  await fill('Name', 'T5 Smoke');
  await fill('Email', email);
  await fill('Password', password);
  await click('Create account');
  await waitText('You’re signed in. One small step at a time.');
  const encrypted = await browser.evaluate(`Object.values(localStorage)
    .every(value => !value.includes('eyJ'))`);
  assert.equal(encrypted, true, 'JWT must not be stored as plaintext');
}

async function restore() {
  await browser.call('Page.reload');
  await enableSemantics();
  await waitText('You’re signed in. One small step at a time.');
}

async function logout() {
  await click('Log out');
  await waitText('Welcome back');
}

async function login() {
  await fill('Email', email);
  await fill('Password', 'incorrect-password');
  await click('Log in');
  await waitText('Email or password is incorrect.');
  await fill('Password', password);
  await click('Log in');
  await waitText('You’re signed in. One small step at a time.');
}
