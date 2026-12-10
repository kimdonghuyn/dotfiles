---
description: 태스크 하나를 QA에게. 사용: /qa T1
---
1. `docs/00-status.md`에서 $ARGUMENTS 의 태스크가 "QA 대기"인지 확인한다. 아니면 멈춘다.
2. qa 서브에이전트(`.claude/agents/qa.md`)를 Agent 도구로 실행한다. builder의 보고 내용은 넘기지 않는다(독립 검사).
3. PASS면 상태 "완료". FAIL이면 상태 "QA FAIL (라운드 k)". 라운드가 2를 넘으면 사용자에게 넘기고 멈춘다.
4. `codex` 스킬이 있으면 `codex review --uncommitted`를 2차 의견으로 돌리고 결과를 요약에 덧붙인다(없으면 생략).
