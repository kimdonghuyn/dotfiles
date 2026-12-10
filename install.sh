#!/bin/zsh
# dotfiles → 맥. 새 기계에서 `zsh ~/dotfiles/install.sh` 한 번. 여러 번 돌려도 안전(있는 건 건드리지 않음).
#  1) 셸·git 설정을 홈에 링크
#  2) 작업 폴더 ~/workspace 와 버킷별 규칙(CLAUDE.md)
#  3) AI 규칙·권한: Claude 전역 지침 import(공통 + 맥), 권한 기본값 merge, Codex 지침 링크
#  4) 스킬: dotfiles/skills → ~/.claude/skills, ~/.codex/skills 링크
#  5) Claude 플러그인 (claude/plugins.json)
#  6) 점검
set -u
D=$HOME/dotfiles
STAMP=$(date +%Y%m%d%H%M%S)

# 심볼릭 링크. 이미 같은 링크면 그대로, 다른 게 있으면 백업 후 링크.
link() {
  local src=$1 dst=$2 label=$3
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then echo "OK  $label (이미 링크)"; return; fi
  [ -e "$dst" ] || [ -L "$dst" ] && mv "$dst" "$dst.bak.$STAMP" && echo "백업 $dst"
  ln -s "$src" "$dst" && echo "링크 $label"
}
# 파일에 줄이 없으면 넣는다. anchor 줄이 있으면 그 바로 뒤에, 없으면 맨 위에.
ensure_line() {
  local file=$1 line=$2 anchor=$3
  [ -f "$file" ] || : > "$file"
  if grep -qxF -- "$line" "$file"; then echo "OK  $file ($line)"; return; fi
  if [ -n "$anchor" ] && grep -qxF -- "$anchor" "$file"; then
    awk -v a="$anchor" -v l="$line" '{print} $0==a{print l}' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
  else
    { printf '%s\n' "$line"; cat "$file"; } > "$file.tmp" && mv "$file.tmp" "$file"
  fi
  echo "추가 $file ← $line"
}

echo "=== 1. 홈 설정 파일 링크"
for f in .zshrc .zprofile .gitconfig .gitignore_global; do
  [ -e "$D/$f" ] || { echo "없음: $D/$f"; continue; }
  link "$D/$f" "$HOME/$f" "$f"
done
[ -f "$HOME/.gitconfig.local" ] || echo "안내: 이 PC 전용 git 설정(~/.gitconfig.local)이 없음. 회사 계정 전환(includeIf)·원격 로그인은 그 파일에 적는다 (저장소에 올라가지 않음)"

echo "=== 2. 작업 폴더 (~/workspace)"
for b in work personal learn career archive; do mkdir -p "$HOME/workspace/projects/$b"; done
mkdir -p "$HOME/workspace/docs"
for b in work personal learn; do
  dst=$HOME/workspace/projects/$b/CLAUDE.md
  if [ -e "$dst" ]; then echo "OK  projects/$b/CLAUDE.md (있음, 안 건드림)"
  else cp "$D/workspace/projects/$b/CLAUDE.md" "$dst" && echo "생성 projects/$b/CLAUDE.md"; fi
done
[ -d "$HOME/workspace/docs/brain" ] || echo "안내: 지식 노트 vault 없음 → git clone https://github.com/kimdonghuyn/brain.git ~/workspace/docs/brain"

echo "=== 3. AI 규칙·권한 (Claude Code · Codex)"
mkdir -p "$HOME/.claude" "$HOME/.codex"
BASE="@$D/AGENTS.md"; MAC="@$D/AGENTS.mac.md"
for f in "$HOME/.claude/CLAUDE.md" "$HOME/AGENTS.md"; do
  ensure_line "$f" "$BASE" ""
  ensure_line "$f" "$MAC" "$BASE"
done
# 권한 기본값(비밀 파일 읽기 금지, 강제 push 금지, push 확인). 내가 정한 값은 안 덮고 빠진 규칙만 덧붙인다.
if command -v node >/dev/null; then
  node "$D/scripts/merge-json.js" "$D/claude/settings.defaults.json" "$HOME/.claude/settings.json"
else echo "주의: node 가 없어 settings.json 을 건너뜀"; fi
# Codex 는 import 가 없어 공통 지침을 링크로 읽는다 (맥 전용 줄은 못 본다. 경로는 ~/.codex/config.toml 에 있음)
link "$D/AGENTS.md" "$HOME/.codex/AGENTS.md" ".codex/AGENTS.md"

echo "=== 4. 스킬 (dotfiles/skills → Claude, Codex)"
mkdir -p "$HOME/.claude/skills" "$HOME/.codex/skills"
for s in "$D"/skills/*(N/); do
  name=${s:t}
  link "$s" "$HOME/.claude/skills/$name" "skills/$name (Claude)"
  link "$s" "$HOME/.codex/skills/$name"  "skills/$name (Codex)"
done

echo "=== 5. Claude 플러그인 (claude/plugins.json)"
if command -v claude >/dev/null && command -v node >/dev/null; then
  installed=$(claude plugin list 2>/dev/null)
  for m in $(node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8")).marketplaces.forEach(x=>console.log(x))' "$D/claude/plugins.json"); do
    claude plugin marketplace add "$m" >/dev/null 2>&1 && echo "OK  마켓 $m (등록·갱신)" || echo "주의: 마켓 $m 등록 실패"
  done
  for p in $(node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8")).plugins.forEach(x=>console.log(x))' "$D/claude/plugins.json"); do
    if echo "$installed" | grep -qF -- "$p"; then echo "OK  플러그인 $p"; else claude plugin install "$p" && echo "설치 플러그인 $p"; fi
  done
else echo "주의: claude 또는 node 가 없어 플러그인을 건너뜀"; fi

echo "=== 6. 점검"
FAIL=0
ok()  { echo "  OK   $1"; }
bad() { echo "  실패 $1"; FAIL=$((FAIL+1)); }
for c in git node claude codex; do command -v $c >/dev/null && ok "$c" || bad "$c 없음"; done
grep -qxF -- "$BASE" "$HOME/.claude/CLAUDE.md" && ok "Claude 전역 지침이 공통 규칙 import" || bad "공통 규칙 import 없음"
grep -qxF -- "$MAC"  "$HOME/.claude/CLAUDE.md" && ok "Claude 전역 지침이 맥 경로 import"  || bad "맥 경로 import 없음"
node -e 'const s=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));process.exit((s.permissions?.deny||[]).includes("Read(//**/.env)")?0:1)' "$HOME/.claude/settings.json" 2>/dev/null \
  && ok "권한 기본값(.env 읽기 금지) 들어감" || bad "권한 기본값 없음"
[ "$(readlink "$HOME/.codex/AGENTS.md")" = "$D/AGENTS.md" ] && ok "Codex 지침 = 공통 규칙" || bad "Codex 지침 링크 아님"
[ -d "$HOME/workspace/projects/work" ] && ok "~/workspace 폴더" || bad "~/workspace 폴더 없음"
for s in "$D"/skills/*(N/); do
  name=${s:t}
  [ -L "$HOME/.claude/skills/$name" ] && [ -L "$HOME/.codex/skills/$name" ] && ok "스킬 $name (Claude·Codex)" || bad "스킬 $name 링크 없음"
done
echo "실패 ${FAIL}건"
