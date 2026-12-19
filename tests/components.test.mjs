import assert from 'node:assert/strict';
import test from 'node:test';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import * as c from '../out-page/calcit.core.mjs';
import * as rt from '../out-page/$runtime.mjs';
import { comp_command_button, comp_command_editor, comp_command_row } from '../out-page/app.comp.command.mjs';
import { comp_process, find_urls } from '../out-page/app.comp.process.mjs';
import { comp_process_detail, hide_thread_info } from '../out-page/app.comp.process-detail.mjs';
import { comp_profile } from '../out-page/app.comp.profile.mjs';
import { comp_login } from '../out-page/app.comp.login.mjs';
import { comp_home, lower_case } from '../out-page/app.comp.home.mjs';
import { comp_history, format_date_time } from '../out-page/app.comp.history.mjs';
import dayjs from 'dayjs';
import { comp_workflow_container, comp_workflow_editor } from '../out-page/app.comp.workflow.mjs';
import { comp_container, decode_view } from '../out-page/app.comp.container.mjs';
import { Op, data__GT_twig_val, decode_changes, op_to_wire, twig_val__GT_data } from '../out-page/app.schema.mjs';
import { TwigVal, parse_twig_val, patch_twig_val } from '../out-page/recollect.edn-diff.mjs';
import { websocket_url, clear_current_route_$x_ } from '../out-page/app.util.mjs';
import { event__GT_edn } from '../out-page/respo.util.format.mjs';

const tags = c.init_tags(['tree', 'children', 'node', 'key', 'name', 'attrs', 'event', 'input', 'click', 'value', 'inner-text', 'title', 'code', 'path', 'command', 'cwd', 'router', 'count', 'color']);
const read = (value, key) => c.option_$o_unwrap(c.get(value, tags[key]));
const part = (value, index) => c._$n_enum_$o_nth(value, index);
const parse = c.parse_cirru_edn;
const mapAssoc = (m, k, v) => rt.$mapAssoc(m, k, v);
const tagName = t => (typeof t === 'symbol' ? t.description.slice(1) : t?.value);

test('clear shortcut operations retain wire payloads and omit absent process IDs', () => {
  for (const [input, expected] of [
    [`{}
  :router $ {} (:name :home)
  :session $ {}`, [['process/clear', null]]],
    [`{}
  :router $ {} (:name :home)
  :session $ {} (:enlarge-view nil)`, [['process/clear', null]]],
    [`{}
  :router $ {} (:name :home)
  :session $ {} (:enlarge-view false)`, [['process/clear', null]]],
    [`{}
  :router $ {} (:name :home)
  :session $ {} (:enlarge-view 0)`, [['process/clear', null], ['process/shorten-content', 0]]],
    [`{}
  :router $ {} (:name :history)`, [['process/clear-history', null]]],
    [`{}
  :router $ {} (:name :process)
    :params $ {} (:id 0)`, [['process/shorten-content', 0]]],
    [`{}
  :router $ {} (:name :process)`, []],
  ]) {
    const calls = [];
    assert.equal(clear_current_route_$x_(parse(input), operation => { calls.push(operation); }), undefined);
    assert.equal(calls.length, expected.length);
    expected.forEach(([tag, payload], index) => {
      assert.equal(calls[index].__enum, 'app.schema/Op');
      const wire = c.listToArray(op_to_wire(calls[index]));
      assert.equal(tagName(wire[0]), tag);
      if (payload === null) {
        assert.equal(calls[index].fields.length, 0);
        assert.equal(c.option_$o_none_$q_(wire[1]), true);
      } else {
        assert.equal(wire[1], payload);
      }
    });
  }
});

test('connection address uses independent defaults for missing host and port without opening a socket', () => {
  for (const [query, expected] of [
    ['', 'ws://demo.invalid:6001'],
    ['?host=127.0.0.1', 'ws://127.0.0.1:6001'],
    ['?port=19112', 'ws://demo.invalid:19112'],
    ['?host=127.0.0.1&port=19112', 'ws://127.0.0.1:19112'],
    ['?host=&port=', 'ws://:'],
  ]) assert.equal(websocket_url(`http://demo.invalid/${query}`, 6001), expected);
});

function elements(component) {
  const found = [];
  function visit(node) {
    const value = part(node, 1);
    if (value.__struct === 'respo.schema/Component') {
      visit(c.option_$o_unwrap(read(value, 'tree')));
      return;
    }
    found.push(value);
    for (const child of c.listToArray(read(value, 'children'))) {
      const optional = read(child, 'node');
      if (c.option_$o_some_$q_(optional)) visit(c.option_$o_unwrap(optional));
    }
  }
  visit(c.option_$o_unwrap(read(component, 'tree')));
  return found;
}
const values = nodes => nodes.map(node => c.listToArray(read(node, 'attrs')).map(c.listToArray).find(([key]) => tagName(key) === 'value')[1]);
const attr = (node, name) => c.listToArray(read(node, 'attrs')).map(c.listToArray).find(([key]) => tagName(key) === name)?.[1];

test('login preserves defaults and existing input values', () => {
  for (const [source, expected] of [
    ['{} (:cursor ([]))', ['', '']],
    ['{} (:cursor ([])) (:data nil)', ['', '']],
    ['{} (:cursor ([])) (:data false)', ['', '']],
    ['{} (:cursor ([])) (:data ({} (:username |Ada) (:password |synthetic)))', ['Ada', 'synthetic']],
  ]) {
    const inputs = elements(comp_login(parse(source))).filter(node => ['Username', 'Password'].includes(attr(node, 'placeholder')));
    assert.deepEqual(inputs.map(node => attr(node, 'value')), expected);
  }
});

test('workflow button treats absent commands as empty and rejects invalid commands', () => {
  for (const [workflow, valid] of [
    [parse('{} (:name |Demo) (:base-dir |/synthetic)'), true],
    [parse('{} (:name |Demo) (:base-dir |/synthetic) (:commands nil)'), false],
  ]) {
    const button = elements(comp_command_button(workflow))[0];
    const calls = [];
    const click = () => read(read(button, 'event'), 'click')(parse('{}'), op => calls.push(op));
    if (valid) assert.doesNotThrow(click); else assert.throws(click);
    assert.equal(calls.length, 0);
  }
});

test('workflow button preserves command paths and dispatches one Enum without running commands', () => {
  const workflow = parse(`{}
  :name |合成工作流
  :base-dir |/synthetic
  :commands $ {}
    |c1 $ {} (:id |c1) (:code |never-run-one) (:path |./one) (:title |一)
    |c2 $ {} (:id |c2) (:code |never-run-two) (:path |./two) (:title |二)`);
  const button = elements(comp_command_button(workflow))[0];
  const calls = [];
  read(read(button, 'event'), 'click')(parse('{}'), (...args) => calls.push(args));
  assert.equal(calls.length, 2);
  assert.ok(calls.every(args => args.length === 1 && tagName(part(args[0], 0)) === 'effect/run'));
  assert.deepEqual(calls.map(([op]) => [read(part(op, 1), 'command'), read(part(op, 1), 'cwd')]).sort(), [
    ['never-run-one', '/synthetic/one'], ['never-run-two', '/synthetic/two'],
  ]);
});

test('command editor preserves legacy draft values, edits each field and submits two arguments', () => {
  const cursor = parse('[] :editor |command 7');
  const state = parse('{} (:title |合成🐈) (:code |never-run) (:path |./sandbox)');
  const states = c.parse_cirru_edn('{} (:cursor $ [] :editor |command 7) (:data $ {} (:title |合成🐈) (:code |never-run) (:path |./sandbox))');
  assert.throws(
    () => comp_command_editor(parse('{} (:cursor $ [] true)'), c.nil__GT_option(null), () => {}),
    /decode-map-as/,
  );
  const calls = [], submissions = [];
  const dispatch = (...args) => calls.push(args);
  const nodes = elements(comp_command_editor(states, c.nil__GT_option(null), (...args) => submissions.push(args)));
  const inputs = nodes.filter(node => tagName(read(node, 'name')) === 'input');
  assert.deepEqual(values(inputs), ['合成🐈', 'never-run', './sandbox']);
  for (const [index, field] of ['title', 'code', 'path'].entries()) {
    const event = index === 0
      ? event__GT_edn({ type: 'input', target: { value: '更新🌱', checked: false } })
      : parse('{} (:value |更新🌱)');
    read(read(inputs[index], 'event'), 'input')(event, dispatch);
    const args = calls.at(-1);
    assert.equal(args.length, 1);
    assert.equal(tagName(part(args[0], 0)), 'states');
    assert.ok(c._$n__$e_(part(args[0], 1), cursor));
    assert.equal(read(part(args[0], 2), field), '更新🌱');
  }
  const submit = nodes.find(node => tagName(read(node, 'name')) === 'button');
  read(read(submit, 'event'), 'click')(parse('{}'), dispatch);
  assert.equal(submissions.length, 1);
  assert.equal(submissions[0].length, 2);
  assert.ok(c._$n__$e_(submissions[0][0], state));
  assert.equal(submissions[0][1], dispatch);
  assert.equal(c.option_$o_none_$q_(part(calls.at(-1)[0], 2)), true);
});

test('editing a workflow command dispatches the original payload and closes the modal with dispatch', () => {
  const states = parse('{} (:cursor $ [] :commands |c1) (:data $ {} (:pop? true))');
  const command = parse('{} (:id |c1) (:title |合成) (:code |never-run) (:path |./sandbox)');
  const nodes = elements(comp_command_row(states, command, 'w1'));
  const submit = nodes.find(node => tagName(read(node, 'name')) === 'button');
  assert.ok(submit);
  const calls = [];
  read(read(submit, 'event'), 'click')(parse('{}'), (...args) => calls.push(args));
  assert.equal(calls.length, 3);
  assert.ok(calls.every(args => args.length === 1));
  assert.equal(tagName(part(calls[0][0], 0)), 'workflow/edit-command');
  const [workflowId, commandId, draft] = c.listToArray(part(calls[0][0], 1));
  assert.equal(workflowId, 'w1');
  assert.equal(commandId, 'c1');
  assert.equal(read(draft, 'code'), 'never-run');
  assert.ok(c._$n__$e_(part(calls[1][0], 2), parse('{} (:pop? false)')));
  assert.equal(c.option_$o_none_$q_(part(calls[2][0], 2)), true);
});

const processFixture = () => parse(`{}
  :pid 42
  :title nil
  :command |never-run
  :cwd |/synthetic
  :alive? false
  :started-at 1000
  :content $ []
    {} (:type :stdout) (:data |重复日志)
    {} (:type :stderr) (:data |重复日志)
    {} (:type :stdout) (:data |other)`);

test('process summary keeps legacy title fallback and numeric PID in single-Enum events', () => {
  const nodes = elements(comp_process(processFixture()));
  assert.ok(nodes.some(node => attr(node, 'inner-text') === 'Task'));
  const enlarge = nodes.find(node => attr(node, 'inner-text') === 'Enlarge');
  const calls = [];
  read(read(enlarge, 'event'), 'click')(parse('{}'), (...args) => calls.push(args));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].length, 1);
  assert.equal(tagName(part(calls[0][0], 0)), 'session/enlarge');
  assert.equal(part(calls[0][0], 1), 42);
});

test('log HTTP links are matched and rendered without fetching them', () => {
  const text = '查看 https://example.com/test?x=1&y=2 和 http://example.org/log';
  const expected = ['https://example.com/test?x=1&y=2', 'http://example.org/log'];
  assert.deepEqual(c.listToArray(find_urls(text)), expected);
  assert.deepEqual(c.listToArray(find_urls('普通日志🐈')), []);
  const content = parse(`[] $ {} (:type :stdout) (:data "|${text}")`);
  const process = mapAssoc(processFixture(), c.init_tags(['content']).content, content);
  const links = elements(comp_process(process)).map(node => attr(node, 'href')).filter(value => value !== undefined);
  assert.deepEqual(links, expected);
});

test('log detail preserves duplicate lines with distinct keys and restores typed filter state', () => {
  const process = processFixture();
  const states = parse('{} (:cursor $ [] :detail 42) (:data nil)');
  const nodes = elements(comp_process_detail(states, process));
  const repeated = nodes.filter(node => attr(node, 'inner-text') === '重复日志');
  assert.equal(repeated.length, 2);
  const repeatedKeys = nodes.flatMap(node => c.listToArray(read(node, 'children'))).filter(child => {
    const optional = read(child, 'node');
    if (!c.option_$o_some_$q_(optional)) return false;
    const value = part(c.option_$o_unwrap(optional), 1);
    return value.__struct === 'respo.schema/Element' && attr(value, 'inner-text') === '重复日志';
  }).map(child => read(child, 'key'));
  assert.deepEqual(repeatedKeys, [0, 1]);
  const filter = nodes.find(node => tagName(read(node, 'name')) === 'input' && attr(node, 'value') === '');
  const calls = [];
  read(read(filter, 'event'), 'input')(parse('{} (:value |重复)'), (...args) => calls.push(args));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].length, 1);
  const operation = calls[0][0];
  assert.equal(tagName(part(operation, 0)), 'states');
  assert.ok(c._$n__$e_(part(operation, 1), parse('[] :detail 42')));
  const updated = mapAssoc(states, c.init_tags(['data']).data, part(operation, 2));
  const filtered = elements(comp_process_detail(updated, process));
  assert.equal(filtered.filter(node => attr(node, 'inner-text') === '重复日志').length, 2);
  assert.equal(filtered.filter(node => attr(node, 'inner-text') === 'other').length, 0);
});

test('profile renders typed member names and encodes payload-free logout for the existing server', () => {
  const nodes = elements(comp_profile(parse('{} (:name |合成🐈)'), parse('{} (|s1 |甲) (|s2 |乙)')));
  const texts = nodes.map(node => attr(node, 'inner-text'));
  assert.ok(texts.includes('Hello! 合成🐈'));
  assert.ok(texts.includes('甲'));
  assert.ok(texts.includes('乙'));
  const logout = nodes.find(node => tagName(read(node, 'name')) === 'button' &&
    c.listToArray(read(node, 'children')).some(child => {
      const text = read(child, 'node');
      return c.option_$o_some_$q_(text) && attr(part(c.option_$o_unwrap(text), 1), 'inner-text') === 'Log out';
    }));
  assert.ok(logout);
  const calls = [];
  read(read(logout, 'event'), 'click')(parse('{}'), operation => calls.push(operation));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].__enum, 'app.schema/Op');
  assert.equal(calls[0].fields.length, 0);
  const wire = c.listToArray(op_to_wire(calls[0]));
  assert.equal(tagName(wire[0]), 'user/log-out');
  assert.equal(c.option_$o_none_$q_(wire[1]), true);
});

test('String FFI boundaries retain colon-prefixed text, Unicode and the original local date format', () => {
  for (const text of ['ABC', ':READY', '中文🌱', 'İ']) {
    assert.equal(lower_case(text), text.toLowerCase());
  }
  assert.equal(hide_thread_info('2026-10-21 10:00:00 [INFO 42] 消息🌱'), '消息🌱');
  assert.equal(hide_thread_info(':READY'), ':READY');
  for (const timestamp of [0, Date.UTC(2026, 9, 21, 12, 34, 56)]) {
    assert.equal(format_date_time(timestamp), dayjs(timestamp).format('MM-DD HH:mm:ss'));
  }
});

function historyFixture() {
  return parse('[] $ {} (:id |h1) (:title nil) (:started-at 0) (:command |never-run) (:cwd |/synthetic)');
}

test('nonempty history renders its actual fields and clear retains the existing wire operation', () => {
  const nodes = elements(comp_history(historyFixture()));
  const texts = nodes.map(node => attr(node, 'inner-text'));
  assert.ok(texts.includes(dayjs(0).format('MM-DD HH:mm:ss')));
  assert.ok(texts.includes('Task'));
  assert.ok(texts.includes('never-run'));
  assert.ok(texts.includes('/synthetic'));
  const clear = nodes.find(node => attr(node, 'inner-text') === 'Clear');
  const calls = [];
  read(read(clear, 'event'), 'click')(parse('{}'), (...args) => calls.push(args));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].length, 1);
  assert.ok(c._$n__$e_(calls[0][0], parse(':: :process/clear-history')));
  const wire = c.listToArray(op_to_wire(calls[0][0]));
  assert.equal(tagName(wire[0]), 'process/clear-history');
  assert.equal(c.option_$o_none_$q_(wire[1]), true);
});

function workflowsFixture() {
  return parse(`{}
  |w2 $ {} (:id |w2) (:name |Beta) (:base-dir |/synthetic/beta) (:commands $ {})
  |w1 $ {} (:id |w1) (:name |Alpha) (:base-dir |/synthetic/alpha) (:commands $ {})`);
}

test('home handles legacy absent enlargement, preserves process ordering and filters workflow names', () => {
  const extraTags = c.init_tags(['processes', 'workflows', 'enlarge-view', 'data']);
  let processes = parse('{}');
  for (const [pid, alive, time] of [[1, true, 100], [2, true, 200], [3, false, 300], [4, false, 50]]) {
    processes = mapAssoc(processes, pid, parse(`{} (:pid ${pid}) (:title |P${pid}) (:command |never-run) (:cwd |/synthetic) (:alive? ${alive}) (:started-at ${time}) (:content $ [])`));
  }
  let router = mapAssoc(parse('{} (:enlarge-view nil)'), extraTags.processes, processes);
  router = mapAssoc(router, extraTags.workflows, workflowsFixture());
  const states = parse('{} (:cursor $ [] :home) (:data nil)');
  const enlargePids = nodes => nodes.filter(node => attr(node, 'inner-text') === 'Enlarge').map(node => {
    const calls = [];
    read(read(node, 'event'), 'click')(parse('{}'), (...args) => calls.push(args));
    assert.equal(calls.length, 1);
    assert.equal(calls[0].length, 1);
    return part(calls[0][0], 1);
  });
  const initial = elements(comp_home(states, router));
  assert.deepEqual(enlargePids(initial), [1, 2, 3, 4]);
  assert.deepEqual(enlargePids(elements(comp_home(states, mapAssoc(router, extraTags['enlarge-view'], false)))), [1, 2, 3, 4]);
  assert.deepEqual(enlargePids(elements(comp_home(states, mapAssoc(router, extraTags['enlarge-view'], 2)))), [1, 3, 4]);
  assert.deepEqual(initial.map(node => attr(node, 'inner-text')).filter(text => text === 'Alpha' || text === 'Beta'), ['Alpha', 'Beta']);
  const query = initial.find(node => tagName(read(node, 'name')) === 'input' && attr(node, 'placeholder') === 'filter...');
  const calls = [];
  read(read(query, 'event'), 'input')(parse('{} (:value |alp)'), (...args) => calls.push(args));
  assert.equal(calls[0].length, 1);
  const updated = mapAssoc(states, extraTags.data, part(calls[0][0], 2));
  const filtered = elements(comp_home(updated, router)).map(node => attr(node, 'inner-text'));
  assert.ok(filtered.includes('Alpha'));
  assert.ok(!filtered.includes('Beta'));
});

test('workflow list restores a nil focus, then preserves typed selection across rerender', () => {
  const states = parse('{} (:cursor $ [] :workflows) (:data $ {} (:focused-id nil) (:base-workflow nil) (:pop? false))');
  const workflows = workflowsFixture();
  const initial = elements(comp_workflow_container(states, workflows));
  assert.ok(initial.some(node => attr(node, 'inner-text') === 'Nothing'));
  const entry = initial.find(node => c.listToArray(read(node, 'children')).some(child => {
    const optional = read(child, 'node');
    if (!c.option_$o_some_$q_(optional)) return false;
    const value = part(c.option_$o_unwrap(optional), 1);
    return value.__struct === 'respo.schema/Element' && attr(value, 'inner-text') === 'Alpha';
  }));
  assert.ok(entry);
  const calls = [];
  read(read(entry, 'event'), 'click')(parse('{}'), (...args) => calls.push(args));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].length, 1);
  const updated = mapAssoc(states, c.init_tags(['data']).data, part(calls[0][0], 2));
  assert.ok(elements(comp_workflow_container(updated, workflows)).some(node => attr(node, 'inner-text') === 'Commands'));
});

test('workflow editor preserves create/edit payloads and calls close with dispatch', () => {
  const states = parse('{} (:cursor $ [] :editor) (:data nil)');
  for (const [base, expectedTag] of [[c.nil__GT_option(null), 'workflow/create'], [c.nil__GT_option(parse('{} (:id |w1) (:name |Alpha) (:base-dir |/synthetic/alpha)')), 'workflow/edit']]) {
    const calls = [], closes = [];
    const dispatch = (...args) => calls.push(args);
    const nodes = elements(comp_workflow_editor(states, base, (...args) => closes.push(args)));
    const submit = nodes.find(node => tagName(read(node, 'name')) === 'button');
    read(read(submit, 'event'), 'click')(parse('{}'), dispatch);
    assert.equal(tagName(part(calls[0][0], 0)), expectedTag);
    assert.ok(calls.every(args => args.length === 1));
    const payload = part(calls[0][0], 1);
    const fieldTags = c.init_tags(['name', 'base-dir', 'id']);
    assert.equal(c.option_$o_unwrap(c.get(payload, fieldTags.name)), expectedTag === 'workflow/create' ? '' : 'Alpha');
    assert.equal(c.option_$o_unwrap(c.get(payload, fieldTags['base-dir'])), expectedTag === 'workflow/create' ? './' : '/synthetic/alpha');
    if (expectedTag === 'workflow/edit') assert.equal(c.option_$o_unwrap(c.get(payload, fieldTags.id)), 'w1');
    assert.deepEqual(closes, [[dispatch]]);
  }
});

function storeFixture(route, loggedIn = true) {
  let raw = parse(`{}
  :users $ {} $ |u1 $ {} (:name |Ada) (:password |synthetic)
  :sessions $ {}
    |s1 $ {} (:user-id |u1)
    |s2 $ {} (:user-id nil)
  :processes $ {}
  :histories $ []`);
  raw = mapAssoc(raw, c.init_tags(['workflows']).workflows, workflowsFixture());
  if (route === 'history') raw = mapAssoc(raw, c.init_tags(['histories']).histories, historyFixture());
  if (route === 'process') raw = mapAssoc(raw, c.init_tags(['processes']).processes,
    parse('{} $ 7 $ {} (:pid 7) (:title |合成进程) (:content $ [] |仅服务端日志)'));
  const session = parse(`{} (:user-id ${loggedIn ? '|u1' : 'nil'}) (:messages $ {}) (:enlarge-view nil)
  :router $ {} (:name :${route}) (:params $ {} (:id 42))`);
  const fieldTags = c.init_tags(['db', 'session']);
  const input = mapAssoc(mapAssoc(parse('{}'), fieldTags.db, raw), fieldTags.session, session);
  const script = `
    import * as c from './js-out/calcit.core.mjs';
    import * as rt from './js-out/$runtime.mjs';
    import { decode_database, data__GT_twig_val, normalize_data } from './js-out/app.schema.mjs';
    import { twig_container } from './js-out/app.twig.container.mjs';
    import { diff_twig_val, format_patch_frame, format_twig_val } from './js-out/recollect.edn-diff.mjs';
    const tags = c.init_tags(['db', 'session', 'histories']);
    const fixture = c.parse_cirru_edn(process.argv[1]);
    const db = decode_database(c.option_$o_unwrap(c.get(fixture, tags.db)));
    const session = normalize_data(c.option_$o_unwrap(c.get(fixture, tags.session)));
    const store = twig_container(db, session, 0);
    const storeTwig = data__GT_twig_val(store);
    const old = rt.$mapAssoc(store, tags.histories, c.parse_cirru_edn('[] |old'));
    const oldTwig = data__GT_twig_val(old);
    const initialFrame = format_patch_frame([{ __enum: 'recollect.edn-diff/TwigChange', tag: 'replace', fields: [storeTwig] }]);
    const incrementalFrame = format_patch_frame(diff_twig_val(oldTwig, storeTwig));
    console.log(JSON.stringify([format_twig_val(storeTwig), initialFrame, format_twig_val(oldTwig), incrementalFrame]));
  `;
  // Use the real wire format between independently generated runtime graphs.
  const output = execFileSync(process.execPath, ['--input-type=module', '-e', script, c.format_cirru_edn(input)], {
    cwd: fileURLToPath(new URL('../', import.meta.url)),
    env: { PATH: process.env.PATH ?? '' },
    encoding: 'utf8',
    timeout: 10000,
  });
  const [storeText, initial, oldText, incremental] = JSON.parse(output);
  const storeTwigParsed = parse_twig_val(storeText);
  assert.equal(storeTwigParsed.tag, 'ok');
  const store = twig_val__GT_data(storeTwigParsed.fields[0]);
  const oldTwigParsed = parse_twig_val(oldText);
  assert.equal(oldTwigParsed.tag, 'ok');
  const nilTwig = { __enum: 'recollect.edn-diff/TwigVal', tag: 'nil', fields: [] };
  const patchedInitial = twig_val__GT_data(patch_twig_val(nilTwig, decode_changes(initial)));
  assert.ok(c._$n__$e_(patchedInitial, store), 'initial wire patch');
  const patchedIncremental = twig_val__GT_data(patch_twig_val(oldTwigParsed.fields[0], decode_changes(incremental)));
  assert.ok(c._$n__$e_(patchedIncremental, store), 'incremental wire patch');
  return store;
}

test('offline reconnect dispatches the zero-payload connection Enum', () => {
  const nodes = elements(comp_container(parse('{}'), null));
  const target = nodes.find(node => c.listToArray(read(node, 'children')).some(child => {
    const optional = read(child, 'node');
    if (!c.option_$o_some_$q_(optional)) return false;
    const value = part(c.option_$o_unwrap(optional), 1);
    return value.__struct === 'respo.schema/Element' && attr(value, 'inner-text') === 'No connection...';
  }));
  assert.ok(target);
  const calls = [];
  read(read(target, 'event'), 'click')(parse('{}'), (...args) => calls.push(args));
  assert.equal(calls.length, 1);
  assert.equal(calls[0].length, 1);
  assert.ok(c._$n__$e_(calls[0][0], parse(':: :effect/connect')));
});

test('actual guest server projection preserves absent fields rather than inventing navigation data', () => {
  const wire = storeFixture('home', false);
  const view = decode_view(wire);
  assert.equal(c.option_$o_none_$q_(read(view, 'router')), true);
  assert.equal(c.option_$o_none_$q_(read(view, 'count')), true);
  assert.equal(c.option_$o_none_$q_(read(view, 'color')), true);
  const texts = elements(comp_container(parse('{}'), wire)).map(node => attr(node, 'inner-text'));
  assert.ok(texts.includes('Guest'));
  assert.ok(texts.includes('Log in'));
  assert.ok(!texts.includes('nil'));
});

test('actual authenticated server projections render all routes and preserve unknown wire fields', () => {
  for (const route of ['home', 'workflows', 'history', 'profile', 'process', 'unknown']) {
    const futureTag = c.init_tags(['future']).future;
    const future = parse('[] |保留扩展 7');
    const wire = mapAssoc(storeFixture(route), futureTag, future);
    const nodes = elements(comp_container(parse('{}'), wire));
    const texts = nodes.map(node => attr(node, 'inner-text'));
    assert.ok(texts.includes('Me'), route);
    assert.ok(c._$n__$e_(c.option_$o_unwrap(c.get(wire, futureTag)), future));
    if (route === 'profile') assert.ok(texts.includes('Hello! Ada'));
    if (route === 'process') {
      assert.ok(texts.includes('Process unavailable'));
      const keys = c.init_tags(['router', 'data', 'dict', 'pid', 'content']);
      const field = (value, key) => c.option_$o_unwrap(c.get(value, keys[key]));
      const process = c.option_$o_unwrap(c.get(field(field(field(wire, 'router'), 'data'), 'dict'), 7));
      assert.equal(field(process, 'pid'), 7);
      assert.equal(c.option_$o_none_$q_(c.get(process, keys.content)), true);
    }
  }
});
