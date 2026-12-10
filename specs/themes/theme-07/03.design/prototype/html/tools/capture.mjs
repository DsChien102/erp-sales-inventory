// Chụp mọi ca → tools/proto-final/{iphone,web}/<screen>__<state>.png
// Dùng: node tools/capture.mjs [tiền-tố-tên-ca]   (PROTO_URL đổi server, mặc định http://127.0.0.1:8777 — python3 tools/serve.py)
// Khác bản Theme 5: không dùng --virtual-time-budget (Chrome treo khi trang có kết nối mở, vd. script Impeccable Live);
// mở Chrome, chờ tới khi có ảnh (tối đa 20 giây) rồi tắt.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { CASES, iphoneOnly, webOnly } from '../app/cases.js';

const SIZE = { iphone: '390,844', web: '1280,800' };
const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const BASE = process.env.PROTO_URL || 'http://127.0.0.1:8777';
const root = path.join(path.dirname(fileURLToPath(import.meta.url)), 'proto-final');
const filter = process.argv[2] || '';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function shot(url, size, file) {
  const profile = fs.mkdtempSync(path.join(os.tmpdir(), 't7cap-'));
  const p = spawn(CHROME, ['--headless=new', '--hide-scrollbars', '--force-device-scale-factor=1', `--user-data-dir=${profile}`, `--window-size=${size}`, `--screenshot=${file}`, url], { stdio: 'ignore' });
  for (let i = 0; i < 80 && !(fs.existsSync(file) && fs.statSync(file).size > 2048); i++) await sleep(250);
  await sleep(150);
  p.kill();
  fs.rmSync(profile, { recursive: true, force: true });
  return fs.existsSync(file) && fs.statSync(file).size >= 2048;
}

let n = 0; let bad = 0;
for (const device of Object.keys(SIZE)) {
  fs.mkdirSync(path.join(root, device), { recursive: true });
  for (const [screen, states] of Object.entries(CASES)) for (const state of states) {
    const name = `${screen}__${state}`;
    if (!name.startsWith(filter)) continue;
    if (device === 'web' && iphoneOnly(screen, state)) continue; // web đã gộp vào tab Kho
    if (device === 'iphone' && webOnly(screen, state)) continue; // rà luồng 2026-12-06: ca chỉ-web không chụp khổ iPhone
    n++;
    const file = path.join(root, device, `${name}.png`);
    fs.rmSync(file, { force: true });
    const ok = await shot(`${BASE}/index.html?screen=${screen}&state=${state}&device=${device}`, SIZE[device], file);
    if (!ok) bad++;
    console.log(`${ok ? 'ok ' : 'lỗi'} ${device}/${name}`);
  }
}
console.log(`${n} ca, ${bad} lỗi`);
process.exit(bad ? 1 : 0);
