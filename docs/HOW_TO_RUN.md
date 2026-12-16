# 실행 방법

## 준비

1. Godot 4.7.2를 설치합니다. (두 사람 모두 같은 버전)
2. `git lfs install`을 한 번 실행한 뒤 저장소를 받습니다. 이미지와 Pixelorama 원본(`.pxo`)은 LFS로 관리됩니다.
3. Godot에서 `project.godot`를 열고 F5(실행)를 누릅니다. 실행하면 테스트 맵이 열립니다.

개별 개발 씬: `scenes/dev/player_test.tscn`(플레이어와 벽), `scenes/dev/combat_test.tscn`(허수아비와 적), `scenes/dev/test_map.tscn`(테스트 맵 전체). 씬을 열고 F6으로 실행합니다.

## 조작

| 키 | 동작 |
|---|---|
| WASD 또는 방향키 | 이동 |
| J | 약공격 |
| K | 강공격 |
| Space | 회피(구르기, 무적 구간 있음) |
| Q | 패리 (공격이 닿는 순간에 맞추면 성공, 스태미나 소모) |
| E | 체크포인트에서 쉬기 (체력·스태미나 회복, 적 부활, 부활 위치 저장) |

## 테스트 맵에 있는 것

- 플레이어(방 가운데), 화면 왼쪽 위에 체력(붉은색)과 스태미나(베이지색) 바.
- 체크포인트(주황 표시, 왼쪽), 일반 적 1(오른쪽), 보스 1(오른쪽 위).
- 보스는 가까이 가면 싸움이 시작되고 화면 아래에 체력·자세 바가 나타납니다.

## 자동 테스트

```
godot --headless --fixed-fps 60 --path <프로젝트 폴더> -s res://tests/<이름>.gd
```

`tests/` 폴더의 각 파일이 하나의 테스트이고, 마지막 줄 `RESULT: PASS`를 확인합니다.

전부 한 번에 돌리려면 (Git Bash):

```
GODOT=<godot 실행 파일 경로> bash tests/run_all.sh
```

PR을 올리거나 `main`에 병합하면 GitHub Actions(`.github/workflows/tests.yml`)가 같은 스크립트로 모든 테스트를 자동으로 돌립니다. 결과는 PR 화면의 체크 표시로 보입니다.

## 값 조정 위치 (전부 제안값)

- 패리 히트스톱: `scripts/player/player.gd`의 `PARRY_HITSTOP_SECONDS`, `PARRY_HITSTOP_SCALE`
- 일반 적: `scripts/enemy/enemy.gd` 위쪽 상수
- 보스 패턴: `scripts/enemy/boss.gd`의 `PATTERNS`
- 맵 모양: `scripts/world/test_map.gd`의 `LAYOUT`
