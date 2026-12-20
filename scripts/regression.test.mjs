import assert from 'node:assert/strict';
import test from 'node:test';
import * as clt from '../js-out/calcit.core.mjs';
import * as browser from '../js-out/js-ffi.browser.mjs';
import { render_expr, effect_highlight, handle_active_event_$x_ } from '../js-out/calcit-theme.comp.expr.mjs';
import { effect_args, effect_method } from '../js-out/respo.util.detect.mjs';
import { comp_container } from '../js-out/calcit-theme.comp.container.mjs';
import { new_reel } from '../js-out/reel.typed.mjs';
import { store, Op } from '../js-out/calcit-theme.schema.mjs';
import { updater } from '../js-out/calcit-theme.updater.mjs';
import { restore_store } from '../js-out/calcit-theme.types.mjs';
import { make_string } from '../js-out/respo.render.html.mjs';
import { EffectParams, RespoEvent } from '../js-out/respo.schema.mjs';

const t = clt.init_tags(['states', 'viewer', 'data', 'content', 'some', 'none', 'store', 'mount', 'event', 'set-viewer-content']);
const map = clt._$n__$M_;
const list = clt._$L_;
const field = (v, k) => clt.option_$o_unwrap(clt.get(v, k));
const effectParams = target => clt._$n__PCT__$M_(EffectParams,
  clt.newTag('action'), t.mount, clt.newTag('target'), target, clt.newTag('at-place?'), true);
const respoEvent = event => clt._$n__PCT__$M_(RespoEvent,
  ...RespoEvent.fields.flatMap(tag => {
    const name = typeof tag === 'string' ? tag : tag.value;
    return [clt.newTag(name),
      name === 'type' ? clt.newTag('mousedown')
        : name === 'event' || name === 'original-event' ? event : null];
  }));

test('public renderer handles nested expressions and empty expressions', () => {
  const html = make_string(render_expr(list('defn', 'main!', list(), list('println', '|hello'))));
  assert.match(html, /defn/);
  assert.match(html, /main!/);
  assert.match(html, /hello/);
  assert.equal(typeof make_string(render_expr(list())), 'string');
  let hover;
  const root = { tagName: 'DIV', classList: { add() {}, remove() {} }, addEventListener(name, callback) { assert.equal(name, 'mouseover'); hover = callback; } };
  const effect = effect_highlight(true);
  effect_method(effect)(effect_args(effect), effectParams(root));
  const nestedEffect = effect_highlight(false);
  effect_method(nestedEffect)(effect_args(nestedEffect), effectParams({ addEventListener() { assert.fail('nested effect must not register a listener'); } }));
  const element = tagName => {
    const classes = new Set();
    return { tagName, classes, addEventListener() {}, classList: { add: name => { classes.add(name); }, remove: name => { classes.delete(name); } } };
  };
  const first = element('DIV'), second = element('DIV');
  hover({ target: first });
  assert.equal(first.classes.has('on-hover'), true);
  hover({ target: second });
  assert.equal(first.classes.has('on-hover'), false);
  assert.equal(second.classes.has('on-hover'), true);
  hover({ target: element('SPAN') });
  assert.equal(second.classes.has('on-hover'), true);
  const nativeEvent = { target: first, currentTarget: first };
  handle_active_event_$x_(respoEvent(nativeEvent), true);
  assert.equal(first.classes.has('on-active'), true);
  handle_active_event_$x_(respoEvent(nativeEvent), false);
  assert.equal(first.classes.has('on-active'), false);
  handle_active_event_$x_(respoEvent({ target: first, currentTarget: second }), true);
  assert.equal(first.classes.has('on-active'), false);
  assert.throws(() => effect_method(effect)(effect_args(effect), effectParams({ tagName: 'DIV', classList: {} })), /js-cast .*addEventListener/);
});

test('typed state and content operations preserve one state tree', () => {
  const next = updater(store, clt._PCT__$o__$o_(Op, t['set-viewer-content'], list(t.viewer), 'state'), 'state', 1);
  assert.equal(field(field(field(field(next, t.states), t.viewer), t.data), t.content), 'state');
  assert.equal(clt.option_$o_some_$q_(clt.get(field(next, t.states), t.states)), false);
  const content = updater(next, clt._PCT__$o__$o_(Op, t.content, 'source'), 'content', 2);
  assert.equal(field(content, t.content), 'source');
  assert.equal(clt._$e_(field(content, t.states), field(next, t.states)), true);
  assert.equal(clt._$e_(restore_store(clt.parse_cirru_edn(clt.format_cirru_edn(content))), content), true);
  assert.equal(restore_store(content), content);
  assert.throws(() => restore_store(map(t.states, map(), t.content, 42)));
  assert.equal(typeof make_string(comp_container(new_reel(content), () => {})), 'string');
});

test('the five Theme browser APIs remain available in the aligned FFI release', () => {
  const saved = new Map();
  const mount = {};
  let registered;
  let scheduled;
  const descriptors = new Map(['localStorage', 'document', 'window', 'setTimeout'].map(k => [k, Object.getOwnPropertyDescriptor(globalThis, k)]));
  try {
    globalThis.localStorage = {
      get length() { return saved.size; },
      getItem: key => saved.get(key) ?? null,
      key: index => [...saved.keys()][index] ?? null,
      setItem: (key, value) => { saved.set(key, value); },
      removeItem: key => { saved.delete(key); },
      clear: () => { saved.clear(); },
    };
    globalThis.document = { querySelector: selector => selector === '.app' ? mount : null };
    globalThis.window = {
      innerWidth: 1024,
      innerHeight: 768,
      devicePixelRatio: 1,
      document: globalThis.document,
      localStorage: globalThis.localStorage,
      onbeforeunload: () => undefined,
      matchMedia: () => ({ matches: false, addEventListener: () => undefined, removeEventListener: () => undefined }),
      addEventListener: (name, callback) => { registered = { name, callback }; },
      removeEventListener: () => undefined,
      postMessage: () => undefined,
      open: () => null,
    };
    globalThis.setTimeout = (callback, delay) => { scheduled = { callback, delay }; return 1; };
    browser.storage_set_$x_('theme', 'source');
    assert.equal(clt.option_$o_unwrap(browser.storage_get('theme')), 'source');
    assert.equal(clt._$n_enum_$o_nth(browser.storage_get('missing'), 0), t.none);
    assert.equal(clt.option_$o_unwrap(browser.query_selector('.app')), mount);
    assert.equal(clt._$n_enum_$o_nth(browser.query_selector('.missing'), 0), t.none);
    const callback = () => {};
    browser.add_event_listener_$x_('beforeunload', callback);
    assert.deepEqual(registered, { name: 'beforeunload', callback });
    browser.set_timeout_$x_(callback, 60000);
    assert.deepEqual(scheduled, { callback, delay: 60000 });
  } finally {
    for (const [key, descriptor] of descriptors) {
      if (descriptor) Object.defineProperty(globalThis, key, descriptor);
      else delete globalThis[key];
    }
  }
});
