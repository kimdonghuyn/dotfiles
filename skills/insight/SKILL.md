---
name: insight
description: 사용자가 인사이트를 줄 때 메모리 시스템에 저장하고 즉시 적용한다. 트리거 — "인사이트:"로 시작하는 메시지, "기억해/반영해/앞으로도 이렇게" 같은 명시적 지속 요청, 사용자의 역할·배경·선호 정보 제공 시. 단순 수정 피드백은 트리거가 아니다(세션 안에서만 반영).
---

사용자가 준 인사이트를 메모리 시스템에 저장하고 즉시 적용한다.

**메모리 경로**: `~/.claude/projects/-Users-kim/memory/`
**인덱스 파일**: `~/.claude/projects/-Users-kim/memory/MEMORY.md`

## 처리 순서

1. `$ARGUMENTS` 또는 직전 대화에서 인사이트 내용을 파악한다
2. `MEMORY.md`를 읽어 기존 메모리 목록을 확인한다
3. 동일 주제 메모리가 있으면 해당 파일을 업데이트, 없으면 새 파일 생성
4. `MEMORY.md` 인덱스에 포인터를 추가/갱신한다
5. 저장 완료를 1줄로 알린다

## 메모리 타입 판단 기준

- 응답 방식/스타일/행동 수정 → `feedback`
- 사용자 정보(역할·배경·선호·전문성) → `user`
- 프로젝트·업무 맥락·결정사항 → `project`
- 외부 리소스 위치(Linear·Grafana 등) → `reference`

## 파일 형식

```markdown
---
name: {{kebab-case-slug}}
description: {{한 줄 요약 — 미래 대화에서 관련성 판단용}}
metadata:
  type: {{feedback | user | project | reference}}
---

{{내용}}
{{feedback/project 타입은 반드시 **Why:** 와 **How to apply:** 줄 포함}}
```

## 원칙

- 짧고 재사용 가능한 규칙으로 저장 (에피소드 X, 원칙 O)
- 코드 패턴·아키텍처·파일 경로는 저장 금지 (코드에서 읽을 수 있음)
- 이미 CLAUDE.md에 있는 내용은 중복 저장 금지
- 저장 후 현재 대화에도 즉시 적용
- **세미나·강의·글 정리 같은 지식 노트는 메모리가 아니라 `~/workspace/docs/brain/00-inbox/`에 마크다운으로 저장한다.** 메모리에는 Claude의 행동에 영향을 주는 것만 둔다.

$ARGUMENTS
