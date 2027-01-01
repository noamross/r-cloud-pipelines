// Run benchmark scripts of bench/ in webR on Node, one Node process for each: WebAssembly memory never
// shrinks, and a crash ends only one script. The scripts are copied to a scratch folder that webR mounts, so their
// results are on the disk as soon as they are written.
// Usage: node run.mjs [folder/script.R ...]     without arguments all of scripts.csv; needs `npm ci` in check/wasm
//        node run.mjs --packages folder/script.R     the packages that a script names (needs no webR)
// Writes ../results/speed/<folder>/results/*.csv (same columns as on other platforms), skipped.csv (what did not
// run), runs.csv (one row per script) and packages.csv (versions in webR and on CRAN).
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { spawn } from "node:child_process";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const bench = path.resolve(here, "../..");
const out = path.join(here, "../results/speed");
const webrDir = path.resolve(bench, "../check/wasm");
const LIMIT_S = +(process.env.WEBR_SCRIPT_LIMIT_S || 300);
const TOTAL_S = +(process.env.WEBR_TOTAL_LIMIT_S || 2700);
const PARALLEL = 2;
const MEM_MB = 2048; // webR's heap ends at 2 GiB (getHeapMax() in webr/dist/R.js)
const BASE = ["base", "stats", "utils", "methods", "parallel", "graphics", "grDevices", "tools", "grid"];

// The packages that a script and the files it sources name
function packages(script, seen = new Set()) {
  const text = fs.readFileSync(path.join(bench, script), "utf8").replace(/^\s*#.*$/gm, "");
  const found = new Set();
  for (const m of text.matchAll(/(?:library|requireNamespace)\(\s*["']?([A-Za-z][\w.]*)/g)) found.add(m[1]);
  for (const m of text.matchAll(/([A-Za-z][\w.]*):::?[\w.]/g)) found.add(m[1]);
  for (const m of text.matchAll(/(?:PKGS|STORAGE_PKGS|PK|pk)\s*<-\s*c\(([^)]*)\)/g)) {
    for (const q of m[1].matchAll(/["']([A-Za-z][\w.]*)["']/g)) found.add(q[1]);
  }
  for (const m of text.matchAll(/source\(\s*["']([^"']+\.R)["']/g)) {
    if (!seen.has(m[1])) for (const p of packages(m[1], seen.add(m[1]))) found.add(p);
  }
  return [...found].filter((p) => !BASE.includes(p)).sort();
}

const csvField = (v) => (/[",\n]/.test(String(v)) ? `"${String(v).replace(/"/g, '""')}"` : String(v));
const writeCsv = (file, header, rows) => {
  fs.writeFileSync(file, [header, ...rows].map((r) => r.map(csvField).join(",")).join("\n") + "\n");
};
const readCsv = (file) => {
  if (!fs.existsSync(file)) return [];
  return fs.readFileSync(file, "utf8").trim().split("\n").slice(1).map((line) =>
    [...line.matchAll(/("(?:[^"]|"")*"|[^,]*)(,|$)/g)].slice(0, -1)
      .map((m) => (m[1].startsWith('"') ? m[1].slice(1, -1).replace(/""/g, '"') : m[1])));
};

// --- inside the child process -----------------------------------------------------------------------------------
async function child(work, script, args) {
  const { WebR } = createRequire(path.join(webrDir, "package.json"))("webr");
  process.chdir(fs.mkdtempSync(path.join(os.tmpdir(), "webr-dl-"))); // package downloads write here
  const webR = new WebR({ interactive: false });
  await webR.init();
  const wanted = [...new Set([...packages(script), "bench"])];
  await webR.installPackages(wanted, { quiet: true });
  await webR.FS.mkdir("/work");
  await webR.FS.mount("NODEFS", { root: work }, "/work");
  (async () => {
    for (;;) {
      const m = await webR.read();
      if (m.type === "closed") break;
      if (m.type === "stdout" || m.type === "stderr") process.stdout.write(`${m.data}\n`);
    }
  })();
  const q = JSON.stringify;
  await webR.evalRVoid(
    `local({
      for (p in c(${wanted.map(q).join(",")})) {
        if (!requireNamespace(p, quietly = TRUE)) message("MISSING|", p)
        else message("VERSION|", p, "|", utils::packageVersion(p))
      }
    })
    message("R|", paste(R.version$major, R.version$minor, sep = "."))
    Sys.setenv(BENCH_MEM_CAP_MB = "${MEM_MB}", BENCH_ENV_LABEL = "webr-node", OMP_NUM_THREADS = "1", BENCH_ONE_THREAD = "1")
    setwd("/work")
    source("timing.R")
    commandArgs <- function(trailingOnly = FALSE) { a <- c(${args.map(q).join(",")}); if (trailingOnly) as.character(a) else c("R", paste0("--file=", ${q(script)}), "--args", a) }
    quit <- q <- function(...) stop("the script called quit()")
    tryCatch(source(${q(script)}), error = function(e) message("SCRIPT ERROR|", gsub("[[:space:]]+", " ", conditionMessage(e))))
    message("DONE|")`,
    { captureStreams: false, captureConditions: false },
  );
  await new Promise((done) => setTimeout(done, 500)); // the last lines of output
  process.exit(0);
}

// --- the parent -------------------------------------------------------------------------------------------------
// Lines of the output that say that something did not run: [what, reason]
function notRun(log) {
  const rows = [];
  for (const line of log.split("\n")) {
    let m;
    if ((m = line.match(/^MISSING\|(\S+)/))) rows.push([m[1], "package is not in webR's repository"]);
    else if ((m = line.match(/^skipping (.+?): (.*)/))) rows.push([m[1], m[2]]);
    else if ((m = line.match(/^ {2}(.+? \/ .+?) failed: (.*)/))) rows.push([m[1], m[2]]);
    else if ((m = line.match(/^WRITE FAIL (\S+ \S+): (.*)/))) rows.push([m[1], m[2]]);
    else if ((m = line.match(/^FAILED: (.*)/))) rows.push(["methods of one task", m[1]]);
    else if ((m = line.match(/^SCRIPT ERROR\|(.*)/))) rows.push(["rest of the script", m[1]]);
    else if ((m = line.match(/^no compiler: (.*)/))) rows.push(["compiled C++ methods", "no compiler in webR"]);
  }
  return [...new Map(rows.map((r) => [r.join("\t"), r])).values()].map(([w, r]) => [w, r.slice(0, 200)]);
}

// The text of all results files, to see whether a script added or changed a row
const rowsIn = (dir) => fs.readdirSync(dir).filter((f) => f.endsWith(".csv")).sort().map((f) => f + fs.readFileSync(path.join(dir, f))).join("");

function runOne(work, script, args, limit) {
  return new Promise((done) => {
    const started = Date.now();
    const p = spawn(process.execPath, [fileURLToPath(import.meta.url), "--child", work, script, ...args]);
    let log = "", late = false;
    p.stdout.on("data", (d) => { log += d; });
    p.stderr.on("data", (d) => { log += d; });
    const timer = setTimeout(() => { late = true; p.kill("SIGKILL"); }, limit * 1000);
    p.on("close", (code, signal) => {
      clearTimeout(timer);
      const status = late ? "time limit" : /^DONE\|/m.test(log) ? (/^SCRIPT ERROR\|/m.test(log) ? "R error" : "ok") : "crashed";
      done({ status, log, seconds: Math.round((Date.now() - started) / 1000), why: signal || `exit ${code}` });
    });
  });
}

async function cranVersions() {
  const url = "https://cran.r-project.org/src/contrib/PACKAGES";
  const text = await (await fetch(url)).text();
  return { url, versions: new Map([...text.matchAll(/^Package: (\S+)\nVersion: (\S+)/gm)].map((m) => [m[1], m[2]])) };
}

async function main(asked) {
  const all = readCsv(path.join(here, "scripts.csv")).map(([script, args, not_run]) => ({ script, args: args ? args.split(" ") : [], not_run }));
  const id = (s) => [s.script, ...s.args].join(" ");
  const todo = all.filter((s) => !s.not_run && (!asked.length || asked.includes(s.script)));
  for (const a of asked) if (!todo.some((s) => s.script === a)) todo.push({ script: a, args: [] });
  const scratch = fs.mkdtempSync(path.join(process.env.BENCH_SCRATCH || os.tmpdir(), "webr-speed-"));
  console.log(`scratch and logs: ${scratch}`);
  const folders = new Map(); // folder -> its scripts
  for (const s of todo) { const f = s.script.split("/")[0]; folders.set(f, [...(folders.get(f) || []), s]); }
  const deadline = Date.now() + TOTAL_S * 1000;
  const host = process.env.GITHUB_ACTIONS
    ? `GitHub ${process.env.ImageOS || process.env.RUNNER_OS} ${process.arch}`
    : `local ${os.platform()} ${process.arch}`;
  const webr = JSON.parse(fs.readFileSync(path.join(webrDir, "node_modules/webr/package.json"))).version;
  const today = new Date().toISOString().slice(0, 10);
  const runs = [], skipped = [], versions = new Map();

  const queue = [...folders];
  await Promise.all(Array.from({ length: PARALLEL }, async () => {
    for (let next; (next = queue.shift());) {
      const [folder, scripts] = next;
      // One copy per folder: the scripts of a folder run one after another and add to the same results files.
      const work = path.join(scratch, folder);
      fs.mkdirSync(work, { recursive: true });
      fs.copyFileSync(path.join(bench, "_common.R"), path.join(work, "_common.R"));
      fs.copyFileSync(path.join(here, "timing.R"), path.join(work, "timing.R"));
      fs.cpSync(path.join(bench, folder), path.join(work, folder), { recursive: true, filter: (f) => path.basename(f) !== "results" });
      const kept = path.join(out, folder, "results");
      fs.mkdirSync(path.join(work, folder, "results"), { recursive: true });
      if (fs.existsSync(kept)) fs.cpSync(kept, path.join(work, folder, "results"), { recursive: true });
      for (const s of scripts) {
        const left = (deadline - Date.now()) / 1000;
        if (left < 1) { skipped.push([id(s), "whole script", "time limit for all scripts"]); continue; }
        const results = path.join(work, folder, "results");
        const before = rowsIn(results);
        const r = await runOne(work, s.script, s.args, Math.min(LIMIT_S, left));
        if (r.status === "ok" && rowsIn(results) === before) r.status = "no rows";
        fs.writeFileSync(path.join(scratch, `${id(s).replace(/[/ ]/g, "_")}.log`), r.log);
        console.log(`${id(s)}: ${r.status} after ${r.seconds} s`);
        const rv = r.log.match(/^R\|(\S+)/m)?.[1] ?? "";
        runs.push([id(s), r.status, r.seconds, host, process.version, webr, rv, today]);
        for (const m of r.log.matchAll(/^VERSION\|(\S+)\|(\S+)/gm)) versions.set(m[1], m[2]);
        for (const m of r.log.matchAll(/^MISSING\|(\S+)/gm)) versions.set(m[1], "");
        skipped.push(...notRun(r.log).map((row) => [id(s), ...row]));
        if (r.status === "no rows") skipped.push([id(s), "whole script", "ended without writing a row"]);
        if (r.status === "time limit") skipped.push([id(s), "rest of the script", `time limit of ${Math.round(Math.min(LIMIT_S, left))} s`]);
        if (r.status === "crashed") {
          const last = r.log.split("\n").findLast((l) => /^( {2}\S.* (s {2}same|failed:)|skipping |c list|lasso )/.test(l)) ?? "";
          skipped.push([id(s), "rest of the script", `webR stopped (${r.why}) after: ${last.trim().replace(/\s+/g, " ").slice(0, 120)}`]);
        }
        const csv = fs.readdirSync(results).filter((f) => f.endsWith(".csv"));
        if (csv.length) fs.mkdirSync(kept, { recursive: true });
        for (const f of csv) fs.copyFileSync(path.join(results, f), path.join(kept, f));
      }
    }
  }));

  // A run of some scripts keeps the rows of the others
  fs.mkdirSync(out, { recursive: true });
  const done = new Set([...runs.map((r) => r[0]), ...skipped.map((r) => r[0])]);
  const notTried = all.filter((s) => s.not_run).map((s) => [id(s), "whole script", s.not_run]);
  const merge = (name, header, rows, order) => {
    const old = readCsv(path.join(out, name)).filter((r) => !order.has(r[0]));
    writeCsv(path.join(out, name), header, [...old, ...rows].sort((a, b) => a[0].localeCompare(b[0]) || String(a[1]).localeCompare(String(b[1]))));
  };
  merge("runs.csv", ["script", "status", "seconds", "host", "node", "webr", "r_version", "run_date"], runs, done);
  const cran = await cranVersions();
  // The search for package names also finds words like "std::max"; what CRAN does not have is no package.
  const known = (p) => cran.versions.has(p) || versions.get(p);
  const noise = (r) => r[2] === "package is not in webR's repository" && !known(r[1]);
  merge("skipped.csv", ["script", "what", "reason"], [...notTried, ...skipped.filter((r) => !noise(r))], new Set([...done, ...notTried.map((r) => r[0])]));
  merge("packages.csv", ["package", "webr_version", "cran_version", "cran_url", "retrieved"],
    [...versions].filter(([p]) => known(p)).map(([p, v]) => [p, v, cran.versions.get(p) ?? "", cran.url, today]), versions);
}

const [first, ...rest] = process.argv.slice(2);
if (first === "--child") await child(rest[0], rest[1], rest.slice(2));
else if (first === "--packages") console.log(packages(rest[0]).join("\n"));
else if (first === "--not-run") console.log(notRun(fs.readFileSync(rest[0], "utf8")).map((r) => r.join("\t")).join("\n"));
else await main(process.argv.slice(2));
