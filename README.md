# dotfiles

어느 컴퓨터에서든 **같은 AI 규칙·권한·스킬**로 일하게 하는 설정입니다. Claude Code와 Codex가 규칙 파일 하나를 같이 읽고, 맥과 윈도우 어디서든 설치 스크립트 한 번이면 같은 모양이 됩니다. 홈 디렉터리 설정 파일(셸, git)도 함께 있습니다. 원본은 여기, `~/`에는 링크만.

새 기계에서:
```
# 맥
git clone https://github.com/kimdonghuyn/dotfiles.git ~/dotfiles && zsh ~/dotfiles/install.sh
# 윈도우
git clone https://github.com/kimdonghuyn/dotfiles.git %USERPROFILE%\dotfiles
powershell -ExecutionPolicy Bypass -File %USERPROFILE%\dotfiles\install.ps1
```
설치한 뒤 매일 어떻게 쓰는지는 [USAGE.md](USAGE.md).

## 이 저장소가 지키는 것

**1. 규칙은 층으로 나누고, 층마다 원본은 한 곳.**
`AGENTS.md`는 어느 PC에서든 같은 공통 규칙이라 경로가 한 줄도 없습니다. 기기별 폴더 구조는 `AGENTS.mac.md`, `AGENTS.win.md`. 회사 PC에서만 지킬 규칙은 별도 저장소(ai-workstation)가 그 위에 한 층 더 얹습니다. Claude Code는 `~/.claude/CLAUDE.md`에서 이 파일들을 import하고, import가 없는 Codex는 링크(맥)나 이어 붙인 사본(윈도우)으로 같은 내용을 읽습니다. 같은 규칙이 두 군데 적혀 있는 일이 없게.

**2. 지침은 "왜"를 적고, 막는 건 설정이 한다.**
"강제 push 하지 마라"는 지침에도 적혀 있지만, 실제로 막는 건 `claude/settings.defaults.json`의 deny 목록입니다. 비밀 파일(`.env`, ssh 키, 인증 토큰) 읽기 금지, 강제 push 금지, push는 매번 확인. 지침은 지켜지지 않을 수 있고 설정은 지켜지기 때문입니다. install은 이 기본값을 내 `settings.json`에 **빠진 것만** 덧붙입니다.

**3. 지적은 기록하고, 두 번이면 규칙으로, 그래도 안 지켜지면 훅으로.**
AI에게 같은 지적을 반복하는 대신, 지적받은 것을 날짜와 한 줄로 기록해 두고 같은 지적이 두 번 나오면 `AGENTS.md`에 한 줄 올립니다. 규칙으로도 안 지켜지는 건(예: 테스트를 안 돌리고 "완료") 훅으로 막습니다. `templates/team-project/`의 Stop 훅이 그 예입니다. 검수 통과 기록이 없으면 세션이 끝나지 않습니다.

**4. 규칙은 쓰다 보면 다시 자란다. 모델이 바뀌면 걷어내 본다.**
규칙·스킬·플러그인은 늘기만 하고 줄지 않습니다. 모델이 바뀔 때마다 하나를 빼고 돌려 보고, 결과가 같으면 뺍니다. 두 달 넘은 규칙은 아직 맞는지 봅니다.

**5. 스킬에는 판단 기준을 적고, 절차는 도구로 뺀다.**
"이 형식으로, 이건 빼고" 같은 취향·판단 기준은 `skills/`의 SKILL.md에. "어디를 눌러서 무엇을 받아라" 같은 절차는 CLI 도구로 만들어 모델이 루프 안에서 쓰게 둡니다. 사이트가 바뀌면 절차를 적은 스킬부터 깨지기 때문입니다. 스킬 원본은 한 폴더이고 Claude·Codex 스킬 폴더에 링크로 연결됩니다.

**6. 사람이 쥘 지점은 두 곳.**
`templates/team-project/`(기획·구현·검수 에이전트 파이프라인)에서 사람 승인은 되돌리기 비싼 것(기술 선택, 범위, 디자인 방향, 머지)에만 둡니다. 나머지는 검수 통과면 다음으로. 검수 보고에는 "테스트 통과"와 별개로 "실제로 띄워 봤다" 칸이 있습니다.

**7. 이 PC에만 있는 것은 저장소 밖에.**
회사 폴더에서만 다른 git 계정을 쓰는 설정, 원격 로그인, 비밀값은 `~/.gitconfig.local`, `~/.secrets/env`, `~/.claude/CLAUDE.md`의 "이 PC 전용" 칸에 둡니다. 저장소는 어느 PC에서든 같은 것만 담습니다.

**8. install은 여러 번 돌려도 안전하다.**
있는 건 건드리지 않고, 다른 게 있으면 백업한 뒤 바꾸고, 마지막에 점검해서 실패 0건이어야 끝납니다.

이 중 3·4·6은 2026년 12월 [DevFest Seoul](https://kimdonghuyn.github.io/category/seminar/)에서 들은 것을 적용한 것입니다. 전부 제 취향이라 그대로 쓰기보다 `AGENTS.md`와 `claude/settings.defaults.json`부터 보고 골라 쓰는 게 맞습니다.

## 파일

| 파일 | 내용 |
|---|---|
| `.zshrc`, `.zprofile` | 셸 (oh-my-zsh, jenv, PATH) |
| `.gitconfig` | git 전역. 이 PC 전용 설정(회사 폴더에서만 다른 계정 쓰기, 원격 로그인)은 `~/.gitconfig.local`에 두고 include 한다. 그 파일은 저장소에 없다 |
| `.gitignore_global` | 전역 무시 목록 |
| `AGENTS.md` | **AI 공통 규칙 원본.** 어느 PC든 같음, 경로 없음. `~/.claude/CLAUDE.md`가 import, `~/.codex/AGENTS.md`는 심볼릭 링크 |
| `AGENTS.mac.md` / `AGENTS.win.md` | 기기별 폴더 구조(`~/workspace/…`). 그 PC의 `~/.claude/CLAUDE.md`만 import |
| `workspace/projects/{work,personal,learn}/CLAUDE.md` | 버킷별 규칙. install이 `~/workspace/projects/<버킷>/`에 없을 때만 복사 |
| `claude/settings.defaults.json` | Claude Code 권한 기본값(비밀 파일 읽기 금지, 강제 push 금지, push 확인). install이 `~/.claude/settings.json`에 빠진 규칙만 덧붙임 |
| `claude/plugins.json` | 쓰는 Claude 플러그인·마켓 목록. install이 없는 것만 설치 |
| `skills/` | 도구 무관 스킬 원본(taste-skill, youtube, instagram, ai-digest, insight). install이 `~/.claude/skills`, `~/.codex/skills`에 링크 |
| `templates/` | 새 프로젝트용 `AGENTS.md`·`CLAUDE.md`, 에이전트 팀 파이프라인(`team-project/`) |
| `install.sh` / `install.ps1` | 맥 / 윈도우 설치: 폴더 → 규칙·권한 → 스킬 → 플러그인 → 점검. 회사 PC는 `install.ps1 -Company`(폴더·윈도우 경로 생략) |

## 두 층
- **개인(이 레포)**: 어느 PC에서든 같은 AI 규칙·권한. 기기별 경로는 `AGENTS.<os>.md`로 분리.
- **회사(`ai-workstation`)**: 회사 윈도우 PC에서 이 레포 위에 얹는 층. 그쪽 `setup.ps1`이 이 레포를 `C:\dev\tools\dotfiles`에 받아 `install.ps1`을 먼저 돌리고, 회사 규칙을 그 뒤에 import한다.

나머지(모델, 훅, 맥 전용 스킬 resume-*·job-*·mavis 등)는 별도 로컬 레포 `~/.claude`. 지식 노트 vault `brain`은 별도 레포라 install이 안내만 한다.

## 레포 지침 규칙
- 원본은 `AGENTS.md` (Codex·Cursor·Claude 공통)
- `CLAUDE.md`는 `@AGENTS.md` 한 줄만 (Claude가 AGENTS.md를 끼워 읽음)
- 도구 전용 내용은 `## Claude Code 전용` 같은 섹션으로 분리

