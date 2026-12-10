---
name: instagram
description: Instagram 게시물·릴스 URL을 주면 instaloader(로컬 CLI)로 캡션·작성자·날짜·좋아요·댓글을 가져온다. 영상·이미지는 받지 않는다. 트리거 — instagram.com 링크, "인스타 글 읽어줘", "릴스 내용", "이 게시물 뭐라고 써 있어".
---

`instaloader`(brew 설치, 로컬 실행)로 공개 게시물의 **텍스트 메타데이터만** 가져온다. 미디어 파일은 받지 않는다.

## 전제: 로그인 세션
Instagram은 비로그인 접근을 대부분 막는다. 사용자가 **터미널에서 직접** 한 번 로그인해 세션을 저장해야 한다:
```
instaloader --login <인스타 아이디>
```
비밀번호는 그 프롬프트에 직접 입력한다. 세션은 `~/.config/instaloader/`에 저장되어 이후엔 묻지 않는다. **Claude는 비밀번호를 받거나 입력하지 않는다.** 세션이 없으면 사용자에게 위 명령을 안내하고 멈춘다.

## 절차
1. URL에서 shortcode 추출: `instagram.com/p/<code>/`, `/reel/<code>/`, `/tv/<code>/` → `<code>`
2. 작업 폴더는 scratchpad. 실행:
   ```
   cd <scratchpad>/ig && instaloader --login <아이디> --no-pictures --no-videos --no-video-thumbnails --no-profile-pic --no-compress-json --comments -- -<code>
   ```
   (`--login`은 저장된 세션을 쓰는 데 필요. 세션이 있으면 비밀번호를 묻지 않는다.)
3. 생성된 `*.json`에서 읽는다: `node.edge_media_to_caption.edges[0].node.text`(캡션), `node.owner.username`, `node.taken_at_timestamp`, `node.edge_media_preview_like.count`, 댓글은 `*_comments.json`
4. 결과를 아래 형식으로 보고. 원문 캡션은 그대로, 요약은 따로.
5. scratchpad 파일은 보고 후 지운다. brain에 저장은 사용자가 요청할 때만.

## 보고 형식
```
작성자 @username · YYYY-MM-DD · 좋아요 N · 댓글 N
[캡션 원문]
---
요약: (2~3줄)
```

## 영상 내용이 필요할 때 (로그인 없이)
공개 릴스는 `uvx yt-dlp`로 받아진다 (brew yt-dlp는 expat 오류). 캡션이 전부인 경우가 많으니 먼저 캡션을 보고, 영상이 필요하면:
1. 오디오: `uvx yt-dlp -f bestaudio` → Whisper small. 단, 릴스 대부분은 배경음악뿐
2. 화면 글자(목록형 릴스): 장면 전환 프레임 `select='gt(scene,0.25)'` → 콘택트 시트 1장으로 읽기
3. **디자인 레퍼런스 영상**: 장면 전환이 아니라 **연속 프레임(1.5fps)** 으로 뽑아야 스크롤·모션이 보인다. 시트가 길면 상·하 분할
연령 제한 콘텐츠는 로그인 세션 없이는 불가.

## 하지 않는 것
- 비공개 계정·스토리·DM 접근 시도.
- 미디어 다운로드(`--no-videos` 등 플래그 유지).
- 계정 생성, 비밀번호 입력, 2단계 인증 코드 입력.
- 한 번에 여러 게시물 대량 수집(계정 제한 위험). 한 번에 최대 3개.
