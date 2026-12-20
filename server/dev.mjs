import { spawn } from 'node:child_process';

const isWin = process.platform === 'win32';
const npmCmd = isWin ? 'npm.cmd' : 'npm';

const api = spawn(process.execPath, ['server/index.mjs'], {
  stdio: 'inherit',
  shell: false,
});

const vite = spawn(npmCmd, ['run', 'dev'], {
  stdio: 'inherit',
  shell: isWin,
});

function shutdown() {
  try { api.kill(); } catch {}
  try { vite.kill(); } catch {}
  process.exit(0);
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

api.on('exit', (code) => {
  if (code !== null && code !== 0) {
    console.error(`API server exited with code ${code}`);
    shutdown();
  }
});

vite.on('exit', (code) => {
  if (code !== null && code !== 0) {
    console.error(`Vite server exited with code ${code}`);
    shutdown();
  }
});
