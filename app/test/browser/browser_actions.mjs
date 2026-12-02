import { setTimeout as delay } from 'node:timers/promises';

export function actions(browser) {
  return {
    click: (label) => click(browser, label),
    fill: (label, value) => fill(browser, label, value),
    waitText: (value) => browser.waitFor(`(document.querySelector('flt-semantics-placeholder')?.click(),
      document.body.innerText.includes(${JSON.stringify(value)}))`),
  };
}

async function click(browser, label) {
  const match = `[...document.querySelectorAll('[role="button"]')].find(element =>
    element.textContent.trim() === ${JSON.stringify(label)} ||
    element.getAttribute('aria-label') === ${JSON.stringify(label)} ||
    element.textContent.trim().startsWith(${JSON.stringify(label + '\n')}))`;
  await reveal(browser, match);
  await browser.evaluate(`(${match}).click()`);
  await delay(400);
}

async function reveal(browser, match) {
  for (let attempt = 0; attempt < 15; attempt++) {
    if (await browser.evaluate(`!!(${match})`)) return;
    await browser.call('Input.dispatchMouseEvent', {
      type: 'mouseWheel', x: 600, y: 700, deltaX: 0, deltaY: 350,
    });
    await delay(150);
  }
  throw new Error(`Button not found: ${match}`);
}

async function fill(browser, label, text) {
  const selector = JSON.stringify(`[aria-label="${label}"]:is(input,textarea)`);
  await browser.waitFor(`!!document.querySelector(${selector})`);
  await browser.evaluate(`document.querySelector(${selector}).click()`);
  await browser.waitFor(`document.activeElement === document.querySelector(${selector})`);
  await delay(100);
  await browser.call('Input.dispatchKeyEvent', {
    type: 'keyDown', key: 'a', code: 'KeyA', modifiers: 2, windowsVirtualKeyCode: 65,
  });
  await browser.call('Input.dispatchKeyEvent', {
    type: 'keyUp', key: 'a', code: 'KeyA', modifiers: 2, windowsVirtualKeyCode: 65,
  });
  await browser.call('Input.insertText', { text });
}
