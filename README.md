# dotfiles

홈 디렉터리 설정 파일. 원본은 여기 있고 `~/`에는 심볼릭 링크만 둔다.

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

## 새 기계에서
```
# 맥
git clone https://github.com/kimdonghuyn/dotfiles.git ~/dotfiles && zsh ~/dotfiles/install.sh
# 윈도우 (개인 PC. 회사 PC는 ai-workstation 의 setup.ps1 이 대신 함)
git clone https://github.com/kimdonghuyn/dotfiles.git %USERPROFILE%\dotfiles
powershell -ExecutionPolicy Bypass -File %USERPROFILE%\dotfiles\install.ps1
```
