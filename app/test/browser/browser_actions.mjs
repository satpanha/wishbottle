import { setTimeout as delay } from 'node:timers/promises';

export function actions(browser) {
  return {
    click: (label) => click(browser, label),
    fill: (label, value) => fill(browser, label, value),
    waitText: (value) => browser.waitFor(`(document.querySelector('flt-semantics-placeholder')?.click(),
      document.body.innerText.includes(${JSON.stringify(value)}) ||
      [...document.querySelectorAll('[aria-label]')].some(element =>
        element.getAttribute('aria-label').includes(${JSON.stringify(value)})))`),
  };
}

async function click(browser, label) {
  const match = `[...document.querySelectorAll('[role="button"],[role="checkbox"]')].find(element =>
    element.textContent.trim() === ${JSON.stringify(label)} ||
    element.getAttribute('aria-label') === ${JSON.stringify(label)} ||
    element.getAttribute('aria-label')?.startsWith(${JSON.stringify(label + '\n')}) ||
    element.textContent.includes(${JSON.stringify('\n' + label + '\n')}) ||
    element.textContent.trim().startsWith(${JSON.stringify(label + '\n')}))`;
  await reveal(browser, match);
  await tapElement(browser, match);
  await delay(400);
}

async function reveal(browser, match) {
  const size = await browser.evaluate('({width: innerWidth, height: innerHeight})');
  for (let attempt = 0; attempt < 15; attempt++) {
    if (await browser.evaluate(`!!(${match})`)) return;
    await browser.call('Input.dispatchMouseEvent', {
      type: 'mouseWheel', x: size.width / 2, y: size.height * .75, deltaX: 0, deltaY: 350,
    });
    await delay(150);
  }
  throw new Error(`Button not found: ${match}`);
}

async function fill(browser, label, text) {
  const selector = JSON.stringify(`[aria-label="${label}"]:is(input,textarea)`);
  await browser.waitFor(`!!document.querySelector(${selector})`);
  await focusField(browser, selector);
  await browser.call('Input.dispatchKeyEvent', {
    type: 'keyDown', key: 'a', code: 'KeyA', modifiers: 2, windowsVirtualKeyCode: 65,
  });
  await browser.call('Input.dispatchKeyEvent', {
    type: 'keyUp', key: 'a', code: 'KeyA', modifiers: 2, windowsVirtualKeyCode: 65,
  });
  await browser.call('Input.insertText', { text });
  await delay(150);
  await browser.waitFor(`document.querySelector(${selector})?.value === ${JSON.stringify(text)}`);
}

async function focusField(browser, selector) {
  await tapElement(browser, `document.querySelector(${selector})`);
  await delay(250);
  await browser.waitFor(`document.activeElement === document.querySelector(${selector})`);
}

async function tapElement(browser, expression) {
  const point = await browser.evaluate(`(() => {
    const element = ${expression};
    element.scrollIntoView({block: 'center'});
    const rect = element.getBoundingClientRect();
    return {x: rect.x + rect.width / 2, y: rect.y + rect.height / 2};
  })()`);
  await browser.call('Input.dispatchMouseEvent', {
    type: 'mousePressed', ...point, button: 'left', clickCount: 1,
  });
  await browser.call('Input.dispatchMouseEvent', {
    type: 'mouseReleased', ...point, button: 'left', clickCount: 1,
  });
}
