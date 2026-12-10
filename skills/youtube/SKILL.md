---
name: youtube
description: YouTube 영상 URL을 주면 자막(yt-dlp) 또는 자막이 막혔을 때 오디오+로컬 Whisper로 전문을 뽑아 요약·정리한다. 가입·API 키 없음, 전부 로컬. 트리거 — youtube.com / youtu.be 링크, "이 영상 봐줘", "영상 요약", "강연 정리", "자막 뽑아줘".
---

YouTube 영상의 전문을 **로컬에서** 확보한다. 외부 서비스·API 키를 쓰지 않는다. 도구: `yt-dlp`, `ffmpeg`, `whisper-cli`(brew), 모델은 `~/.cache/whisper/`.

작업 폴더: scratchpad 아래 `yt/<videoId>/`. 끝나면 오디오(m4a·wav)는 지운다. 자막·전사 텍스트는 보고 후 사용자가 저장을 원하면 brain으로.

## 절차

### 0. 메타데이터 (항상)
```
yt-dlp --dump-json --skip-download "<URL>"
```
제목·채널·업로드일·길이·챕터·설명·자막 언어 목록을 읽는다. 챕터가 있으면 요약의 뼈대로 쓴다.

### 1. 자막 (1차)
```
yt-dlp --write-sub --write-auto-sub --sub-lang "ko,en" --skip-download -o "%(id)s" "<URL>"
```
- 수동 자막 > 자동 자막, 한국어 > 영어 순으로 택한다.
- `.vtt`에서 타임스탬프·태그·중복 줄을 제거해 텍스트로 만든다.
- **HTTP 429**(자막 서버 차단)나 자막 트랙이 없으면 → 2차로 간다. 같은 명령을 반복하지 않는다 (차단이 길어진다).

### 2. 오디오 + Whisper (2차)
```
yt-dlp -f "bestaudio[ext=m4a]/bestaudio" -o "audio.%(ext)s" "<URL>"
ffmpeg -y -loglevel error -i audio.m4a -ar 16000 -ac 1 -c:a pcm_s16le audio.wav
whisper-cli -m <모델> -f audio.wav -l <lang> -t 8 -otxt -osrt -of transcript -np
```
- 모델 선택: 영어 영상 → `~/.cache/whisper/ggml-base.en.bin` (빠름). 한국어·기타 → `~/.cache/whisper/ggml-small.bin` (다국어). 언어를 모르면 메타데이터의 자막 언어나 제목으로 판단, 불명확하면 `small` + `-l auto`.
- 속도 기준(M시리즈): base.en 52분 영상 ≈ 1분, small ≈ 2~3분. 2시간 넘는 영상은 사용자에게 먼저 알린다.
- 모델 파일이 없으면 사용자에게 알리고 다운로드 허락을 받는다 (base.en 148MB, small 466MB, 출처 huggingface.co/ggerganov/whisper.cpp).
- 자동 전사는 고유명사 오타가 있다. 보고에 그 사실을 한 줄 적는다.

### 2.5 화면 내용이 필요할 때
말보다 화면이 핵심인 영상(UI 데모, 디자인 레퍼런스, 슬라이드 강의)은 전사만으로 부족하다.
- 목록·슬라이드: 장면 전환 프레임(`select='gt(scene,0.25)'`)을 콘택트 시트로
- **디자인·모션 레퍼런스: 연속 프레임(1.5fps)** — 장면 전환만 보면 스크롤 애니메이션을 놓친다
- `ffmpeg -framerate 1 -i f%02d.jpg -vf "tile=5xN"`로 한 장에 모아 읽는다. 세로로 길면 둘로 자른다

### 3. 보고
- 결론 한 줄 → 챕터(또는 주제) 순 핵심 논점 → 우리 환경·관심사와 연결되는 점 (있을 때만)
- 전문은 채팅에 그대로 붙이지 않는다. 길이와 저장 위치만.
- "brain에 저장해"면: `brain/20-learn/<slug>.md`(정리, frontmatter에 `source`·`status`·`reviewed`) + 필요 시 `<slug>-transcript.md`(원문). `[[링크]]`로 서로 잇는다.

## 하지 않는 것
- 영상·오디오 파일을 brain이나 프로젝트에 남기지 않는다.
- 비공개·유료·로그인 필요 영상은 시도하지 않는다.
- 429가 나면 같은 요청을 재시도하지 않는다. 2차로 가거나 시간을 두고 다시.
- `insane-search`(플러그인)는 수정하지 않는다. YouTube는 이 스킬이 담당.
