import assert from "node:assert/strict";
import test from "node:test";
import { spawn, spawnSync } from "node:child_process";
import { once } from "node:events";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import * as c from "../js-out/calcit.core.mjs";
import * as rt from "../js-out/$runtime.mjs";
import { database, decode_database, encode_database, normalize_data, parse_server_op } from "../js-out/app.schema.mjs";
import { updater } from "../js-out/app.updater.mjs";
import { report_version_$x_ } from "../js-out/app.runtime.mjs";

test("version reporting checks fulfilled text and preserves Promise rejection", async t => {
  const messages = [];
  t.mock.method(console, "log", (...args) => messages.push(args.map(String).join(" ")));
  assert.equal(report_version_$x_(Promise.resolve("0.1.22"), "0.1.22"), undefined);
  report_version_$x_(Promise.resolve(":next"), "0.1.22");
  await new Promise(resolve => setImmediate(resolve));
  assert.deepEqual(messages, [
    "Running-latest-version 0.1.22",
    String.raw`New-version-:next-available,-current-one-is-0.1.22.-Please-upgrade!\n\nyarn-global-add-termina\n`,
  ]);
  const runtimeUrl = new URL("../js-out/app.runtime.mjs", import.meta.url).href;
  for (const [promise, expected] of [
    ["Promise.resolve(42)", /expected.*string|string.*expected/i],
    ["Promise.reject(new Error('synthetic-version-rejection'))", /synthetic-version-rejection/],
  ]) {
    const child = spawnSync(process.execPath, ["--unhandled-rejections=strict", "--input-type=module", "-e",
      `import { report_version_$x_ } from ${JSON.stringify(runtimeUrl)}; report_version_$x_(${promise}, "0.1.22");`,
    ], { encoding: "utf8", timeout: 5000 });
    assert.equal(child.status, 1);
    assert.match(child.stderr, expected);
  }
});

test("SIGINT persists the database and exits cleanly", { timeout: 10000 }, async t => {
  const dir = mkdtempSync(join(tmpdir(), "termina-signal-"));
  const storage = join(dir, "database.cirru");
  const server = new URL("../js-out/app.server.mjs", import.meta.url).href;
  const entry = `import { main_$x_ } from ${JSON.stringify(server)}; main_$x_(); console.log("SIGNAL-READY");`;
  const child = spawn(process.execPath, ["--input-type=module", "-e", entry], {
    cwd: dir,
    env: { ...process.env, HOST: "127.0.0.1", port: "0", TERMINA_STORAGE_FILE: storage, NO_VERSION_CHECK: "1" },
    stdio: ["ignore", "pipe", "pipe"],
  });
  t.after(() => {
    if (child.exitCode === null && child.signalCode === null) child.kill("SIGKILL");
    rmSync(dir, { recursive: true, force: true });
  });
  let stderr = "";
  child.stderr.on("data", chunk => { stderr += chunk; });
  const exited = once(child, "exit");
  await new Promise((resolve, reject) => {
    let stdout = "";
    child.stdout.on("data", chunk => {
      stdout += chunk;
      if (stdout.includes("SIGNAL-READY")) resolve();
    });
    child.once("error", reject);
    child.once("exit", code => reject(new Error(`server exited before startup: ${code}: ${stderr}`)));
  });
  child.kill("SIGINT");
  const [code, signal] = await exited;
  assert.equal(code, 0, stderr);
  assert.equal(signal, null);
  const saved = c.parse_cirru_edn(readFileSync(storage, "utf8"));
  assert.equal(c.option_$o_some_$q_(c.get(saved, c.init_tags(["users"]).users)), true);
});

const tags = c.init_tags(["sessions", "users", "processes", "histories", "workflows", "user-id", "enlarge-view", "messages", "password", "commands", "code", "name", "content", "alive?", "command"]);
const read = (value, key) => c.option_$o_unwrap(c.get(value, tags[key] ?? key));
const wire = encode_database;
const mapCount = m => m.size;
const parseOp = text => {
  const parsed = rt.$ednParseValue(text);
  assert.equal(parsed.tag, "ok", text);
  const maybeOp = parse_server_op(parsed.fields[0]);
  assert.equal(c.option_$o_some_$q_(maybeOp), true, text);
  return c.option_$o_unwrap(maybeOp);
};
const apply = (state, operation, id = "event") => updater(state, parseOp(operation), "s1", id, 1000);

test("database roundtrip preserves legacy Maps, numeric PIDs and unknown root extensions", () => {
  const original = c.parse_cirru_edn(`{}
  :sessions $ {} (|s1 $ {} (:user-id nil))
  :users $ {} (|u1 $ {} (:name |Ada) (:avatar nil))
  :processes $ {} (42 $ {} (:pid 42) (:content $ []))
  :workflows $ {}
  :histories $ []
  :future-extension $ [] |保留 nil 7`);
  const restored = encode_database(decode_database(original));
  assert.ok(c._$n__$e_(normalize_data(original), restored));
  assert.ok(c._$n__$e_(restored, encode_database(decode_database(restored))));
  assert.equal(c.option_$o_some_$q_(c.get(read(restored, "processes"), 42)), true);
});

test("session and account transitions keep message and login behavior", () => {
  let state = apply(database, "[] :session/connect", "connect");
  state = apply(state, "[] :session/enlarge 42");
  assert.equal(read(read(read(wire(state), "sessions"), "s1"), "enlarge-view"), 42);
  state = apply(state, "[] :session/enlarge nil");
  // Clearing the enlarged view now removes the field instead of storing nil.
  assert.equal(c.option_$o_some_$q_(c.get(read(read(wire(state), "sessions"), "s1"), "enlarge-view")), false);
  state = apply(state, "[] :user/sign-up $ [] |Ada |synthetic-password", "user1");
  assert.equal(read(read(read(wire(state), "sessions"), "s1"), "user-id"), "user1");
  const stored = read(read(wire(state), "users"), "user1");
  assert.notEqual(read(stored, "password"), "synthetic-password");
  state = apply(state, "[] :user/log-out nil");
  assert.equal(c.option_$o_none_$q_(read(read(read(wire(state), "sessions"), "s1"), "user-id")), true);
  state = apply(state, "[] :user/log-in $ [] |Ada |wrong-password", "bad-login");
  let session = read(read(wire(state), "sessions"), "s1");
  assert.equal(c.option_$o_none_$q_(read(session, "user-id")), true);
  assert.equal(c.option_$o_some_$q_(c.get(read(session, "messages"), "bad-login")), true);
  state = apply(state, "[] :session/remove-message $ {} (:id |bad-login)");
  session = read(read(wire(state), "sessions"), "s1");
  assert.equal(mapCount(read(session, "messages")), 0);
  state = apply(state, "[] :user/log-in $ [] |Ada |synthetic-password");
  assert.equal(read(read(read(wire(state), "sessions"), "s1"), "user-id"), "user1");
  state = apply(state, "[] :user/sign-up $ [] |Ada |another-password", "duplicate");
  assert.equal(mapCount(read(wire(state), "users")), 1);
  state = apply(state, "[] :session/disconnect");
  assert.equal(mapCount(read(wire(state), "sessions")), 0);
});

test("workflow and process transitions retain collection shapes and log data", () => {
  let state = apply(database, "[] :workflow/create $ {} (:name |Demo) (:base-dir |/synthetic)", "w1");
  state = apply(state, "[] :workflow/add-command $ {} (:workflow-id |w1) (:draft $ {} (:title |Check) (:path |.) (:code |echo-ok))", "cmd2");
  state = apply(state, "[] :workflow/edit-command $ [] |w1 |cmd2 $ {} (:code |echo-edited)");
  let workflow = read(read(wire(state), "workflows"), "w1");
  assert.equal(read(read(read(workflow, "commands"), "cmd2"), "code"), "echo-edited");
  state = apply(state, "[] :workflow/remove-command $ [] |w1 |cmd2");
  workflow = read(read(wire(state), "workflows"), "w1");
  assert.equal(mapCount(read(workflow, "commands")), 1);
  state = apply(state, "[] :workflow/edit $ {} (:id |w1) (:name |Renamed)");
  assert.equal(read(read(read(wire(state), "workflows"), "w1"), "name"), "Renamed");
  state = apply(state, "[] :workflow/remove |w1");
  assert.equal(mapCount(read(wire(state), "workflows")), 0);
  state = apply(state, "[] :process/create $ {} (:pid 42) (:command |echo-synthetic) (:cwd |/synthetic) (:title |Task)", "p1");
  for (const kind of ["stdout", "stderr", "error"]) {
    state = apply(state, `[] :process/${kind} $ [] 42 |合成🌱`);
  }
  let process = read(read(wire(state), "processes"), 42);
  assert.equal(c.listToArray(read(process, "content")).length, 3);
  assert.equal(c.listToArray(read(wire(state), "histories")).length, 1);
  state = apply(state, "[] :process/shorten-content 42");
  process = read(read(wire(state), "processes"), 42);
  assert.equal(c.listToArray(read(process, "content")).length, 0);
  state = apply(state, "[] :process/change-command 42 |updated-command");
  assert.equal(read(read(read(wire(state), "processes"), 42), "command"), "updated-command");
  state = apply(state, "[] :process/finish 42");
  state = apply(state, "[] :process/clear nil");
  assert.equal(mapCount(read(wire(state), "processes")), 0);
  const cleared = state;
  state = apply(state, "[] :process/shorten-content 42");
  assert.equal(state, cleared, "shortening a cleared process must not create an empty process");
  state = apply(state, "[] :process/clear-history nil");
  assert.equal(c.listToArray(read(wire(state), "histories")).length, 0);
});
