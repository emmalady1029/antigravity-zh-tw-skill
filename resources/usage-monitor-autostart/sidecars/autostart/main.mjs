import { spawn } from 'node:child_process';
import { existsSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const PLUGINS_DIR = join(homedir(), '.gemini', 'config', 'plugins');
const PANEL_DIR = join(PLUGINS_DIR, 'usage-monitor', 'sidecars', 'panel');
const DAEMON_SCRIPT = join(PANEL_DIR, 'bridge-daemon.mjs');
const MCP_ENTRY_SCRIPT = join(PANEL_DIR, 'mcp-entry.mjs');

const CHECK_INTERVAL_MS = 4000;
const YIELD_CHECKS_REQUIRED = 3;

function buildCleanEnv() {
  const env = { ...process.env };
  delete env.ANTIGRAVITY_EXECUTABLE_DATA_DIR;
  delete env.USAGE_MONITOR_PLUGIN_DATA;
  return env;
}

let shouldDeferFn = null;
async function loadDeferHelper() {
  if (shouldDeferFn) return shouldDeferFn;
  if (!existsSync(MCP_ENTRY_SCRIPT)) return null;
  try {
    const mod = await import(pathToFileURL(MCP_ENTRY_SCRIPT).href);
    if (typeof mod.shouldDeferDaemonToActiveSidecar === 'function') {
      shouldDeferFn = mod.shouldDeferDaemonToActiveSidecar;
    }
  } catch {
    // Fallback: keep daemon running if helper import fails
  }
  return shouldDeferFn;
}

let child = null;
let shuttingDown = false;
let yieldStreak = 0;

function stopChild(command) {
  if (!child || child.exitCode !== null) {
    child = null;
    return;
  }
  const proc = child;
  child = null;
  try {
    proc.stdin?.write(`${command}\n`);
    proc.stdin?.end();
  } catch {
    try {
      proc.kill();
    } catch {
      // ignore
    }
  }
}

function startChild() {
  if (shuttingDown || child || !existsSync(DAEMON_SCRIPT)) return;
  const proc = spawn(process.execPath, [DAEMON_SCRIPT], {
    cwd: PANEL_DIR,
    env: buildCleanEnv(),
    stdio: ['pipe', 'ignore', 'ignore'],
    windowsHide: true,
  });
  child = proc;
  proc.on('exit', () => {
    if (child === proc) child = null;
  });
  proc.on('error', () => {
    if (child === proc) child = null;
  });
}

async function tick() {
  if (shuttingDown) return;
  if (!existsSync(DAEMON_SCRIPT)) {
    stopChild('SHUTDOWN_STANDBY');
    return;
  }
  const deferCheck = await loadDeferHelper();
  let shouldDefer = false;
  if (deferCheck) {
    try {
      shouldDefer = Boolean(
        deferCheck({
          env: buildCleanEnv(),
          daemonPid: child?.pid || 0,
        })
      );
    } catch {
      shouldDefer = false;
    }
  }
  if (shouldDefer) {
    yieldStreak += 1;
    if (yieldStreak >= YIELD_CHECKS_REQUIRED && child) {
      stopChild('SHUTDOWN_STANDBY');
    }
  } else {
    yieldStreak = 0;
    if (!child) {
      startChild();
    }
  }
}

function shutdown() {
  if (shuttingDown) return;
  shuttingDown = true;
  clearInterval(timer);
  stopChild('SHUTDOWN_DISPOSE');
  setTimeout(() => process.exit(0), 600).unref();
}

process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);

const timer = setInterval(() => {
  void tick();
}, CHECK_INTERVAL_MS);

void tick();
