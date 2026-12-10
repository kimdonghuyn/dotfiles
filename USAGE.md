# 사용법

설치는 [README](README.md). 여기는 설치한 뒤 **매일 어떻게 쓰는지**. 회사 PC 전용 사용법은 `ai-workstation/USAGE.md`.

## 한눈에

```
 [코드]  ~/workspace/projects/work        회사 일 (맥에서 가끔)       ← work/CLAUDE.md 안전 규칙
         ~/workspace/projects/personal    개인 프로젝트·내 도구
         ~/workspace/projects/learn       학습·강의
         ~/workspace/projects/career      이력서·포트폴리오 완성본
         ~/workspace/projects/archive     끝난 것
 [노트]  ~/workspace/docs/brain           지식 노트 Obsidian vault (별도 레포 brain)
 [AI]    ~/dotfiles/AGENTS.md             공통 규칙 (어느 PC든 같음)
         ~/dotfiles/AGENTS.mac.md         이 PC 경로
         ~/.claude/CLAUDE.md              위 둘을 import. "이 PC 전용" 메모도 여기
```

## 무엇을 어디에

| 이런 게 생기면 | 여기에 |
|---|---|
| 회사 저장소 | `projects/work/` — `.env`·고객 데이터·내부 URL은 밖으로 안 나감 (`work/CLAUDE.md`) |
| 개인 프로젝트, 내가 쓰려고 만드는 도구 | `projects/personal/` — 새 레포는 `templates/AGENTS.md` 복사해서 시작 |
| 강의·책·문제 풀이 | `projects/learn/` — 답보다 이해가 먼저 (`learn/CLAUDE.md`) |
| 세미나·글 정리, 인사이트 | `docs/brain/00-inbox/` → 정리되면 `10-notes/`, 학습은 `20-learn/` |
| 이력서 원본(경력·프로젝트·면접) | `docs/brain/30-resume/` — `/resume-add`, `/resume-tailor` |
| 끝난 프로젝트 | `projects/archive/` 로 이동. 삭제 안 함 |

## AI 를 내게 맞추기

| 이런 일이 생기면 | 이렇게 |
|---|---|
| 같은 실수가 **두 번** | `~/dotfiles/AGENTS.md`에 한 줄 (모든 PC 공통). 맥 경로 얘기면 `AGENTS.mac.md`. 회사 일이면 `ai-workstation/ai/AGENTS.md` |
| 한 번 지적한 것 | 그 세션에서 고치고 메모리 `feedback_log.md`에 날짜·한 줄만 남는다(규칙 아님). 두 번째면 Claude가 규칙으로 올릴지 묻는다. 바로 남기고 싶으면 "기억해" |
| 특정 버킷에서만 지킬 규칙 | `~/workspace/projects/<버킷>/CLAUDE.md` (원본은 `dotfiles/workspace/…`에도 같이 고친다) |
| 특정 프로젝트에서만 | 그 레포의 `AGENTS.md` (`CLAUDE.md`는 `@AGENTS.md` 한 줄) |
| 이 PC에만 | `~/.claude/CLAUDE.md`의 import 줄 아래에 직접. 레포에 안 올라감 |
| 같은 요청을 자주 | 스킬로. 어느 PC든 쓸 거면 `dotfiles/skills/<이름>/SKILL.md`, 맥 전용이면 `~/.claude/skills/`. 스킬엔 **판단 기준·내 취향**(이 형식으로, 이건 빼고)을 적고, "어디 눌러서 뭘 해라"식 절차는 CLI 도구로 빼서 모델이 루프로 쓰게 둔다(사이트가 바뀌면 절차 스킬부터 깨진다) |
| 플러그인을 새로 쓰기 시작 | `dotfiles/claude/plugins.json`에 추가. 다른 PC에서 install 재실행 |
| 위험한 명령을 막고 싶다 | `dotfiles/claude/settings.defaults.json`의 `deny`/`ask`. install이 빠진 규칙만 덧붙인다 |

규칙·스킬·플러그인을 바꿨으면 → 커밋·push → 다른 PC에서 `git pull` 후 `zsh ~/dotfiles/install.sh` (윈도우는 `install.ps1`). Claude는 import라 바로 읽고, Codex는 맥에선 링크라 바로, 윈도우에선 install 재실행 뒤.

## 메모리 (Claude 자동 기억)

- 위치 `~/.claude/projects/-Users-kim/memory/`. PC마다 따로 쌓이고 레포에 안 올라간다.
- 들어가는 것: 내 프로필, 폴더 구조 같은 **사실**과, "기억해"라고 말한 **행동 규칙**만. 지식 노트는 brain으로.
- 가끔 `MEMORY.md`를 열어 "행동 규칙" 묶음의 날짜를 본다. 두 달 지난 규칙은 아직 맞는지 확인하고, 아니면 지운다. 안전장치 성격(삭제·push 확인)은 지우지 않는다. **모델이 바뀌면** 그때도 한 번: 규칙·스킬 하나를 빼고 돌려 보고 결과가 같으면 뺀다(하네스는 쓰다 보면 다시 자란다, DevFest 2026 이재상·신수형).

## 지킬 것

- 회사 코드·비밀값·고객 데이터는 `personal/`·`learn/`·brain·dotfiles에 넣지 않는다 (개인 GitHub로 올라간다).
- `~/.claude` 레포(모델·훅·맥 전용 스킬)는 GitHub에 없다. 다른 PC에서도 쓸 스킬은 dotfiles로 옮긴다.
- 두 PC에서 같은 파일을 동시에 고치면 충돌이 난다 → "dotfiles 충돌 정리해줘".

## 자주 쓰는 말

| 하고 싶은 것 | 말하기 |
|---|---|
| 규칙으로 남기기 | "기억해: …" / "앞으로도 이렇게 해" |
| 지식 노트 저장 | "brain에 정리해 둬" |
| 이력서 | `/resume-add <경험>`, `/resume-tailor <공고>` |
| Codex 교차 리뷰 | "Codex한테 리뷰 시켜" |
| 유튜브·인스타 내용 | 링크 붙이고 "정리해줘" |
| 디자인 작업 | 페이지·화면 요청에 `taste-skill`이 붙는다 |
| 새 프로젝트를 팀 파이프라인으로 | `templates/team-project/` 복사 → 프로젝트 폴더에서 세션 열고 `/pm 아이디어` |
