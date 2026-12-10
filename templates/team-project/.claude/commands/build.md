---
description: 태스크 하나를 builder에게. 사용: /build T1 [추가 지시]
---
1. `docs/00-status.md`에서 $ARGUMENTS 의 태스크가 "대기" 또는 "QA FAIL"인지 확인한다. 아니면 멈추고 이유를 말한다. 선행 태스크가 "완료"가 아니면 멈춘다.
2. 상태를 "진행(local)"으로 바꾼다.
3. builder 서브에이전트(`.claude/agents/builder.md`)를 Agent 도구로 실행한다. 프롬프트에 태스크 번호, QA FAIL이면 `docs/04-qa-report.md`의 해당 절을 포함한다.
4. 보고를 받으면 상태를 "QA 대기"로 바꾸고 보고를 그대로 사용자에게 전달한다. T0이면 스크린샷을 보여 주고 ★승인을 묻는다.
