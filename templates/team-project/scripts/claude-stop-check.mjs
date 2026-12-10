// Claude Code Stop 훅: 코드가 바뀐 채로 턴을 끝내려 하면 `npm test`를 돌리고, 실패하면 종료를 막는다.
// 또 docs/00-status.md 에서 "완료"인 태스크는 docs/04-qa-report.md 에 PASS 기록이 있거나 메모에 ★(사람 승인)이 있어야 한다. 없으면 막는다.
// (DevFest 2026 이재상: 문서로만 둔 "검증 없이 닫지 않기"는 30건 중 11건만 지켜졌다 → 훅으로)
// - 변경 없음 / 마지막 통과 이후 변경 없음 → 즉시 통과
// - stop_hook_active(이 훅 때문에 다시 돌고 있는 턴) → 통과 (무한 루프 방지)
// - 실패 → stderr에 요약을 쓰고 exit 2 (Claude에게 전달되고 턴 종료가 막힌다)
import { spawnSync, execSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { existsSync, readFileSync, statSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const root = process.env.CLAUDE_PROJECT_DIR || process.cwd()
process.chdir(root)

let input = {}
try { input = JSON.parse(readFileSync(0, 'utf8') || '{}') } catch {}
if (input.stop_hook_active) process.exit(0)
if (!existsSync('package.json')) process.exit(0)

// --- 1. 상태판 ↔ QA 보고 대조 (코드 변경과 무관하게 항상)
if (existsSync('docs/00-status.md')) {
  const status = readFileSync('docs/00-status.md', 'utf8')
  const qa = existsSync('docs/04-qa-report.md') ? readFileSync('docs/04-qa-report.md', 'utf8') : ''
  const bad = []
  for (const line of status.split('\n')) {
    const m = /^\|\s*(T\d+)\b([^|]*)\|([^|]*)\|(.*)$/.exec(line)
    if (!m) continue
    const [, id, , state, rest] = m
    if (!/완료/.test(state)) continue
    const memo = rest.split('|').map((c) => c.trim()).filter(Boolean).pop() || ''
    if (/★/.test(memo)) continue
    if (!new RegExp('^## ' + id + '\\b[^\\n]*PASS', 'm').test(qa)) bad.push(id)
  }
  if (bad.length && !process.env.STOP_CHECK_SKIP_STATUS) {
    process.stderr.write(
      `상태판에서 "완료"로 적힌 ${bad.join(', ')} 에 QA PASS 기록(docs/04-qa-report.md)이 없습니다. ` +
      '/qa 를 돌려 PASS 를 받거나, 사람이 승인한 것이면 메모에 ★를 적으세요 (Stop 훅).\n',
    )
    process.exit(2)
  }
}

// --- 2. 코드 변경 시 npm test
const sh = (cmd) => execSync(cmd, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] })
const codeFile = /\.(ts|tsx|js|mjs|cjs|json|css|html)$/
// 첫 커밋 전(HEAD 없음)에는 추적·미추적 파일 전부를 "변경"으로 본다.
const hasHead = spawnSync('git', ['rev-parse', '--verify', 'HEAD'], { stdio: 'ignore' }).status === 0
const tracked = hasHead ? sh('git diff HEAD --name-only').split('\n').filter((f) => codeFile.test(f)) : []
const untracked = sh(hasHead ? 'git ls-files --others --exclude-standard' : 'git ls-files --cached --others --exclude-standard')
  .split('\n').filter((f) => codeFile.test(f))
if (tracked.length + untracked.length === 0) process.exit(0)

const h = createHash('sha1')
if (tracked.length) h.update(sh('git diff HEAD -- ' + tracked.map((f) => `'${f}'`).join(' ')))
for (const f of untracked) { try { h.update(f + statSync(f).mtimeMs) } catch {} }
const digest = h.digest('hex')
const cache = join(tmpdir(), 'claude-stop-check-' + createHash('sha1').update(root).digest('hex').slice(0, 12))
if (existsSync(cache) && readFileSync(cache, 'utf8') === digest) process.exit(0)

const r = spawnSync('npm', ['test', '--silent'], { encoding: 'utf8', env: { ...process.env, CI: '1' } })
if (r.status === 0) { writeFileSync(cache, digest); process.exit(0) }

const out = (r.stdout || '') + (r.stderr || '')
const lines = out.split('\n').filter((l) => /FAIL|✗|×|AssertionError|Error:|expected|Tests\s+\d+/.test(l)).slice(0, 40)
process.stderr.write(
  '테스트가 실패했습니다. 끝내기 전에 고치세요 (Stop 훅: scripts/claude-stop-check.mjs).\n' +
  (lines.length ? lines.join('\n') : out.slice(-3000)) + '\n',
)
process.exit(2)
