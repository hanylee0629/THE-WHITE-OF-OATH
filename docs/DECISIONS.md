# 결정 기록

결정이 나올 때마다 위에 추가합니다. 상태는 CONFIRMED / PROPOSED / UNDECIDED로 구분합니다.

## CONFIRMED (확정)

| 항목 | 내용 |
|---|---|
| 장르 | 다크 정통 판타지 |
| 시점 | 3/4 탑다운 (정사각 타일, 등각 마름모 아님) |
| 아트 | 2D 픽셀아트 |
| 전투 | 실시간 액션, 소울라이크 |
| 엔진 | Godot 4.7.2 (stable) |
| 타일 크기 | 32px |
| 기본 해상도 | 640×360 (1080p는 3배, 4K는 6배 정수 배율, 한 화면 20×11 타일) |
| 개발 순서 | 게임을 먼저 만들고, 스토리는 나중에 정함 |
| 피격 구조 | Hitbox/Hurtbox(`Area2D`) 분리, 결과는 맞는 쪽이 판정, 한 공격은 대상당 1회. 상세는 [HIT_SPEC.md](HIT_SPEC.md) |
| 충돌 레이어 | 7개 (World, PlayerBody, EnemyBody, PlayerHurtbox, EnemyHurtbox, PlayerHitbox, EnemyHitbox) |
| 피격 정보 | `HitData`: damage, posture_damage, knockback, hitstun, can_parry, attacker |
| 시간 단위 | 프레임 (60fps 기준) |
| 색 팔레트 | 따뜻한 폐허(Warm Ruin) 14색. 상세는 [PALETTE.md](PALETTE.md), 파일은 `assets/palette/` |
| 협업 방식 | 직군(디자인/개발)이 아니라 기능 단위로 분담 |
| 저장소 | 공개, 라이선스는 All rights reserved |

## PROPOSED (제안, 미승인)

| 항목 | 내용 |
|---|---|
| 스프라이트 방향 | 4방향 + 좌우 반전으로 시작 |
| 캐릭터 크기 | 약 32×48 (보스는 그 이상) |
| 패리 판정 구간 | 약 8~12프레임 (테스트로 조정) |
| 피격 정지(hit-stop) | 2~4프레임 (테스트로 조정) |
| Godot 화면 설정 | 텍스처 필터 Nearest, 스트레치 모드 viewport + 정수 배율, 픽셀 스냅 (`project.godot`에 적용됨) |
| 렌더러 | GL Compatibility (2D 전용 게임, 호환성 우선) |
| 작업용 프로젝트 이름 | "Untitled Dark Fantasy" (제목 확정 전까지) |
| 첫 프로토타입 범위 | 플레이어 1, 일반 적 1, 공격, 회피, 패리, 스태미나 |
| 역할 분담 | 아래 `TASKS.md`의 A/B 구성 |

## UNDECIDED (미정)

- 게임 제목 (이전 제목은 바뀔 예정)
- 스토리, 인물, 세계관 전체
- 분위기 참고 이미지 (필요할 때)
- 무기 종류, 성장 시스템, 마법 시스템
- 월드 구조, 보스 구성
- 플랫폼
