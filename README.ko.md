# Houra (macOS)

macOS 메뉴바 중심의 집중 시작 앱입니다.

영문 기본 문서는 [README.md](README.md)에서 확인할 수 있습니다.

## 핵심 기능

- 메뉴바 앱 (`MenuBarExtra`)
- 세션 상태 머신 (`idle`, `ready`, `running`, `paused`, `finished`)
- 타이머 + 스톱워치
- 항상 위 미니 패널 (`NSPanel`)
- 미니 패널 형태:
  - `Square`
  - `Wide` (`Number` 표시 모드에서만 가능)
- 타이머 표시 모드:
  - `Number`
  - `Pomodoro` (채워진 원형 진행 표시)
  - `Both` (숫자 + 원형)
- 미니 패널 반투명 조절:
  - on/off
  - 투명도 슬라이더 (배경 + 요소)
- 목표 한 줄 입력
- Duration 프리셋 편집 (기본값 25/45/60/90)
- 설정 저장 (`UserDefaults`)
- `.lottie` 완료 애니메이션

## 빌드

```bash
xcodebuild -project houra.xcodeproj -scheme houra -destination 'platform=macOS' build
```

## 테스트

```bash
xcodebuild -project houra.xcodeproj -scheme houra -destination 'platform=macOS' test -only-testing:houraTests
```

## DMG 배포

### 1) 로컬 DMG 생성

```bash
./scripts/release_dmg.sh
```

### 2) 공개 배포용 서명 + 노터라이즈

노터라이즈 프로필 1회 등록:

```bash
./scripts/setup_notary_profile.sh \
  --profile "houra-notary" \
  --apple-id "you@example.com" \
  --team-id "ABCDE12345" \
  --password "app-specific-password"
```

서명/노터라이즈/스테이플:

```bash
./scripts/release_dmg.sh \
  --sign-identity "Developer ID Application: Your Name (ABCDE12345)" \
  --notarize \
  --notary-profile "houra-notary"
```

## 라이선스

Apache-2.0. [LICENSE](LICENSE) 참조.
