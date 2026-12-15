# 기여 가이드

백색의 맹세 프로젝트에 참여해 주셔서 감사합니다.

## 시작하기

1. [Godot 4](https://godotengine.org/)와 [Git LFS](https://git-lfs.com/)를 설치합니다.
2. `git lfs install`을 실행합니다.
3. 저장소를 클론합니다.
4. 기획 문서([docs/PROJECT_MASTER_DOCUMENT.md](docs/PROJECT_MASTER_DOCUMENT.md))를 먼저 읽습니다.

## 작업 흐름

- `main`에 직접 푸시하지 않습니다. 브랜치를 만들어 작업합니다.
  - 브랜치 이름 예: `feature/player-dodge`, `fix/enemy-stuck`, `docs/story-update`
- 작업이 끝나면 Pull Request를 엽니다. PR 템플릿을 채워 주세요.
- 한 PR에는 한 가지 변경만 담습니다.

## 기획 규칙

- 기획 문서의 **CONFIRMED**(확정) 항목은 바꾸지 않습니다.
- **PROPOSED**(제안) 항목을 구현하기 전에는 이슈로 먼저 논의합니다.
- **UNDECIDED**(미정) 항목은 임의로 확정하지 않습니다.
- 스토리 사건, 인물, 세계관을 바꾸는 변경은 반드시 이슈로 먼저 합의합니다.

## 커밋 메시지

- 한 줄 요약을 먼저 씁니다(예: `Add dodge invincibility frames`).
- 이유가 필요하면 본문에 씁니다.

## 에셋

- 이미지, 음원, 폰트는 Git LFS로 추적됩니다(`.gitattributes` 참고).
- 원본 작업 파일(예: `.aseprite`)도 함께 올립니다.
