# dotfiles → 윈도우. 사용법: powershell -ExecutionPolicy Bypass -File <이 레포>\install.ps1 [-Company]
#  여러 번 돌려도 안전(있는 건 건드리지 않음). 셸 파일(.zshrc 등)은 맥 전용이라 건너뛴다.
#  1) 작업 폴더 ~\workspace 와 버킷별 규칙(CLAUDE.md)            ← -Company 면 건너뜀 (회사 PC 는 ai-workstation 이 폴더를 만든다)
#  2) AI 규칙·권한: Claude 전역 지침 import(공통 + 윈도우 경로), 권한 기본값 merge, Codex 지침 사본
#     -Company 면 윈도우 경로 import 는 넣지 않고(회사 경로는 ai/AGENTS.md), Codex 사본은 회사층 setup 이 다시 만든다
#  3) 스킬: skills\ → ~\.claude\skills, ~\.codex\skills 정션
#  4) Claude 플러그인 (claude\plugins.json)
#  5) 점검
param([switch]$Company)
$ErrorActionPreference = 'Continue'
$D      = $PSScriptRoot
$DSlash = $D -replace '\\', '/'
$HomeD  = $env:USERPROFILE
$Stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
$Utf8   = New-Object Text.UTF8Encoding $false

function Read-Text($path) { [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }
function Write-Text($path, $text) {
  $dir = Split-Path $path -Parent
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
  [IO.File]::WriteAllText($path, $text, $Utf8)
}
# 파일에 줄이 없으면 넣는다. anchor 줄이 있으면 그 바로 뒤에, 없으면 맨 위에.
function Ensure-Line($file, $line, $anchor) {
  $text = if (Test-Path $file) { Read-Text $file } else { '' }
  $lines = $text -split "`r?`n"
  if ($lines -contains $line) { Write-Host "  그대로: $file ($line)"; return }
  if ($anchor -and ($lines -contains $anchor)) { $text = $text.Replace($anchor, "$anchor`n$line") }
  else {
    $body = if ($text) { "`n" + $text } else { "`n## 이 PC 전용`n<!-- 이 PC 에만 해당하는 지침은 여기에 직접 쓴다 (저장소에 올라가지 않음) -->`n" }
    $text = $line + "`n" + $body
  }
  Write-Text $file $text
  Write-Host "  추가: $file ← $line"
}
# 폴더 정션 (관리자 권한 불필요). 이미 같은 정션이면 그대로, 다른 게 있으면 백업.
function Link-Dir($target, $link) {
  $parent = Split-Path $link -Parent
  if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force $parent | Out-Null }
  if (Test-Path $link) {
    $item = Get-Item $link -Force
    if ($item.LinkType -eq 'Junction' -and ($item.Target -contains $target)) { Write-Host "  그대로: $link"; return }
    Rename-Item $link "$(Split-Path $link -Leaf).bak-$Stamp"
    Write-Host "  기존 폴더 백업: $link.bak-$Stamp"
  }
  New-Item -ItemType Junction -Path $link -Target $target | Out-Null
  Write-Host "  연결: $link → $target"
}

Write-Host "=== dotfiles ($D)$(if ($Company) { ' — 회사 PC 모드' })" -ForegroundColor Cyan

# ---------------------------------------------------------------- 1. 작업 폴더
$Ws = "$HomeD\workspace"
if (-not $Company) {
  Write-Host "`n=== 1. 작업 폴더 ($Ws)" -ForegroundColor Cyan
  foreach ($b in 'work','personal','learn','career','archive') { New-Item -ItemType Directory -Force "$Ws\projects\$b" | Out-Null }
  New-Item -ItemType Directory -Force "$Ws\docs" | Out-Null
  foreach ($b in 'work','personal','learn') {
    $dst = "$Ws\projects\$b\CLAUDE.md"
    if (Test-Path $dst) { Write-Host "  그대로: projects\$b\CLAUDE.md" }
    else { Copy-Item "$D\workspace\projects\$b\CLAUDE.md" $dst; Write-Host "  생성: projects\$b\CLAUDE.md" }
  }
  if (-not (Test-Path "$Ws\docs\brain")) { Write-Host "  안내: 지식 노트 vault 없음 → git clone https://github.com/kimdonghuyn/brain.git $Ws\docs\brain" -ForegroundColor Yellow }
}

# ---------------------------------------------------------------- 2. AI 규칙·권한
Write-Host "`n=== 2. AI 규칙·권한 (Claude Code · Codex)" -ForegroundColor Cyan
$claudeMd = "$HomeD\.claude\CLAUDE.md"
$baseLine = "@$DSlash/AGENTS.md"
$winLine  = "@$DSlash/AGENTS.win.md"
Ensure-Line $claudeMd $baseLine ''
if (-not $Company) { Ensure-Line $claudeMd $winLine $baseLine }

if (Get-Command node -ErrorAction SilentlyContinue) {
  node "$D\scripts\merge-json.js" "$D\claude\settings.defaults.json" "$HomeD\.claude\settings.json"
} else { Write-Host '  주의: node 가 없어 settings.json 을 건너뜀' -ForegroundColor Yellow }

# Codex 는 import 가 없어 사본을 둔다. 공통 규칙이 이미 들어 있으면(회사층이 이어 붙인 것 포함) 그대로.
$codex = "$HomeD\.codex\AGENTS.md"
$base  = Read-Text "$D\AGENTS.md"
if ((Test-Path $codex) -and (Read-Text $codex).Contains($base)) { Write-Host "  그대로: $codex (공통 규칙 포함)" }
else {
  if (Test-Path $codex) { Copy-Item $codex "$codex.bak-$Stamp" }
  Write-Text $codex $base
  Write-Host "  갱신: $codex ← dotfiles/AGENTS.md"
}

# ---------------------------------------------------------------- 3. 스킬
Write-Host "`n=== 3. 스킬 (skills\ → Claude, Codex)" -ForegroundColor Cyan
Get-ChildItem "$D\skills" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
  Link-Dir $_.FullName "$HomeD\.claude\skills\$($_.Name)"
  Link-Dir $_.FullName "$HomeD\.codex\skills\$($_.Name)"
}

# ---------------------------------------------------------------- 4. 플러그인
Write-Host "`n=== 4. Claude 플러그인 (claude\plugins.json)" -ForegroundColor Cyan
if ((Get-Command claude -ErrorAction SilentlyContinue) -and (Get-Command node -ErrorAction SilentlyContinue)) {
  $pj = Get-Content "$D\claude\plugins.json" -Raw -Encoding UTF8 | ConvertFrom-Json
  $installed = (claude plugin list 2>$null) -join "`n"
  foreach ($m in @($pj.marketplaces)) { if ($m) { claude plugin marketplace add $m 2>$null | Out-Null; Write-Host "  마켓: $m" } }
  foreach ($p in @($pj.plugins)) {
    if ($installed -match [regex]::Escape($p)) { Write-Host "  그대로: 플러그인 $p" }
    else { claude plugin install $p; Write-Host "  설치: 플러그인 $p" }
  }
} else { Write-Host '  주의: claude 또는 node 가 없어 플러그인을 건너뜀' -ForegroundColor Yellow }

# ---------------------------------------------------------------- 5. 점검
Write-Host "`n=== 5. 점검" -ForegroundColor Cyan
$script:fail = 0
function Check($ok, $msg) { if ($ok) { Write-Host "  OK   $msg" } else { Write-Host "  실패 $msg" -ForegroundColor Red; $script:fail++ } }
foreach ($c in 'git','node','claude','codex') { Check (Get-Command $c -ErrorAction SilentlyContinue) $c }
$cl = if (Test-Path $claudeMd) { Read-Text $claudeMd } else { '' }
Check ($cl -match [regex]::Escape($baseLine)) 'Claude 전역 지침이 공통 규칙 import'
if (-not $Company) {
  Check ($cl -match [regex]::Escape($winLine)) 'Claude 전역 지침이 윈도우 경로 import'
  Check (Test-Path "$Ws\projects\work") '~\workspace 폴더'
}
$sj = "$HomeD\.claude\settings.json"
$denyOk = $false
try { $cfg = Get-Content $sj -Raw -Encoding UTF8 | ConvertFrom-Json; $denyOk = @($cfg.permissions.deny) -contains 'Read(//**/.env)' } catch { $denyOk = $false }
Check $denyOk '권한 기본값(.env 읽기 금지) 들어감 (settings.json 이 올바른 JSON)'
Check ((Test-Path $codex) -and (Read-Text $codex).Contains($base)) 'Codex 지침에 공통 규칙 포함'
Get-ChildItem "$D\skills" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
  Check ((Test-Path "$HomeD\.claude\skills\$($_.Name)\SKILL.md") -and (Test-Path "$HomeD\.codex\skills\$($_.Name)\SKILL.md")) "스킬 $($_.Name) (Claude·Codex)"
}
Write-Host "실패 $($script:fail)건"
