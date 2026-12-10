// 사용법: node merge-json.js <기본값.json> <대상.json>
// 대상 JSON 에 "없는" 최상위 키만 기본값으로 채운다 (빈 문자열·빈 배열·null 도 없는 것으로 본다).
// 사용자가 이미 정한 값(모델, 테마, Orca 훅 등)은 절대 덮어쓰지 않는다.
// 예외: permissions.deny / permissions.ask 는 기본값에 있는 규칙 중 빠진 것을 덧붙인다 (지우지는 않는다).
// {{HOME}} 은 슬래시 경로의 사용자 홈으로 바뀐다. 대상이 바뀌면 .bak 백업을 남긴다.
const fs = require('fs');
const os = require('os');
const path = require('path');

const [basePath, targetPath] = process.argv.slice(2);
if (!basePath || !targetPath) {
  console.error('usage: node merge-json.js <base.json> <target.json>');
  process.exit(1);
}

const home = os.homedir().replace(/\\/g, '/');
const base = JSON.parse(fs.readFileSync(basePath, 'utf8').replace(/^﻿/, '').split('{{HOME}}').join(home));

let target = {};
let original = null;
if (fs.existsSync(targetPath)) {
  original = fs.readFileSync(targetPath, 'utf8');
  target = JSON.parse(original.replace(/^﻿/, ''));
}

const isEmpty = (v) => v === undefined || v === null || v === '' || (Array.isArray(v) && v.length === 0);
const filled = [];
const isObject = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);
for (const [k, v] of Object.entries(base)) {
  if (isEmpty(target[k])) { target[k] = v; filled.push(k); continue; }
  // permissions 만 예외: 금지(deny)·확인(ask) 규칙은 안전장치라 대상에 이미 있어도 빠진 규칙을 덧붙인다.
  // 나머지 하위 키(defaultMode, allow 등)는 다른 키처럼 비어 있을 때만 채운다.
  if (k === 'permissions' && isObject(v) && isObject(target[k])) {
    for (const [sub, sv] of Object.entries(v)) {
      if ((sub === 'deny' || sub === 'ask') && Array.isArray(sv) && Array.isArray(target[k][sub])) {
        const missing = sv.filter((rule) => !target[k][sub].includes(rule));
        if (missing.length) { target[k][sub].push(...missing); filled.push(`permissions.${sub} +${missing.length}`); }
      } else if (isEmpty(target[k][sub])) { target[k][sub] = sv; filled.push(`permissions.${sub}`); }
    }
  }
}

const out = JSON.stringify(target, null, 2) + '\n';
if (original === out || filled.length === 0) {
  console.log('  그대로: ' + targetPath);
} else {
  fs.mkdirSync(path.dirname(targetPath), { recursive: true });
  if (original !== null) fs.writeFileSync(targetPath + '.bak', original);
  fs.writeFileSync(targetPath, out);
  console.log('  채움: ' + targetPath + ' (' + filled.join(', ') + ')');
}
