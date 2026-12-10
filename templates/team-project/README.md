# team-project 템플릿

PM → builder → QA 3역할이 **파일로 인계**하는 작은 파이프라인. 새 프로젝트에 통째로 복사해서 시작한다.

```
cp -R ~/dotfiles/templates/team-project/. <새 프로젝트>/
```

| 파일 | 역할 |
|---|---|
| `AGENTS.md` | 팀 규칙(모든 AI 공통). `CLAUDE.md`는 `@AGENTS.md` 한 줄 |
| `.claude/agents/pm.md` `builder.md` `qa.md` | 역할별 서브에이전트. 입력·출력·금지가 다름 |
| `.claude/commands/pm.md` `build.md` `qa.md` | `/pm 아이디어` `/build T1` `/qa T1` — 한 단계씩 수동 실행 |
| `docs/00-status.md` | 태스크별 상태·담당. 로컬과 Projects 스레드가 같은 태스크를 집지 않게 함 |
| `scripts/claude-stop-check.mjs` + `.claude/settings.json` | Stop 훅: 코드가 바뀐 턴을 끝낼 때 `npm test` 강제, 상태판의 "완료"가 QA PASS(또는 ★승인) 없이 있으면 턴을 막음 |

근거: brain `insight_harness_engineering_practice.md` — 역할 3개 상한, 인계 3회 이하, 평가는 결정적 검사가 1차.

## 첫 파일럿(pilot-timer, 2026-10-25)에서 배운 것
- **세션은 프로젝트 폴더에서 연다.** 그래야 `.claude/agents/`·`commands/`가 로드된다. `~`에서 열면 범용 에이전트에 agents/*.md를 읽혀 흉내 내야 한다.
- **툴체인은 조율자가 먼저 준비한다.** builder는 `package.json`·`tsconfig.json`을 못 건드리므로 테스트 환경(예: `happy-dom`), `skipLibCheck` 같은 것은 /build 전에 넣어 둔다. builder가 "판단 필요"로 올리면 그때 조율자가 고친다.
- 파일이 겹치지 않는 태스크(T0·T1·T2)는 worktree 없이 같은 폴더에서 동시에 돌려도 문제없었다.
- QA의 "의심" 항목은 다음 태스크 builder의 입력에 넣으면 값어치가 있다(T1·T2 의심 → T3 반영).

## DevFest Seoul 2026(2026-12-06)에서 보탠 것
근거: brain `20-learn/devfest-seoul-2026.md` (허예찬 AI 루프, 이재상 하네스, 신수형 백오피스).
- **★승인은 되돌리기 비싼 것에만.** 코드·테스트는 QA PASS면 바로 다음으로. 이재상은 승인 세 곳을 머지 하나로 줄이고 "코드는 싸니 잘못되면 close"로 갔다.
- **회고 → 제안 → 사람이 고름 → 규칙.** QA 보고에 "하네스 개선 제안" 칸. 채택된 것만 AGENTS.md·역할 파일에 적는다(이재상: 제안 748개 중 501개).
- **테스트가 다 통과해도 실패한다.** QA에 "실제 실행" 칸. 단위 14건·회귀 603건을 통과한 변경이 첫 호출에서 422였다(1,000자 제한이 바이트 기준).
- **글로 쓴 규칙은 안 지켜진다.** "QA PASS 없이 완료 금지"는 Stop 훅이 상태판과 QA 보고를 대조해 막는다(★승인 태스크는 예외). 이재상: 회고 30건 중 검증 기록 11건 → 훅.
- **지표 둘만 센다.** 태스크당 내가 끼어든 횟수, 세션 시작 토큰(`/context`). 모델이 바뀌면 역할·규칙 하나 빼고 돌려 본다.
