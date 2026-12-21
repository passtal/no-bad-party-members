# 세상에 나쁜 파티원은 없다 (No Bad Party Members)

자아가 있는 파티원들과 함께하는 2D 도트 턴제 던전 RPG입니다. 거점을 지키고, 던전을 침략하고, 그 사이에 자유롭게 탐사합니다.

## 프로젝트 구성

| 항목 | 내용 |
|---|---|
| 엔진 | Godot 4.7.2-stable 표준 빌드 |
| 언어 | GDScript |
| 목표 플랫폼 | Steam(PC) 먼저, 이후 Android·iOS |
| 화면 | 가로(16:9)로 시작, 모바일 세로 화면 대응 추가 예정 |
| 해상도 | 게임 화면(도트) 640×360 정수 배율 / UI 기준 1920×1080 |
| 포함 시스템 | 숙소와 원정 편성, 턴제 전투, 파티원 개입, 호감도·피로도 |
| 게임 모드 | 일반 모드, 하드코어 모드(철인) |
| 콘텐츠 | 거점 방어, 던전 침략, 자유 탐사 |
| 진행 상태 | 개발 초기 (M0 완료: 프로젝트 뼈대, 테스트 환경, 화면 검증, CI) |

## 폴더 구조

```
no-bad-party-members/
├── project.godot      Godot 프로젝트 설정
├── README.md          프로젝트 소개와 폴더 구조
├── .gitignore         저장소에서 제외할 파일 목록
├── .gitattributes     텍스트 파일 줄바꿈을 LF로 통일
├── .gutconfig.json    테스트 프레임워크(GUT) 설정
├── .github/
│   └── workflows/     CI: 푸시·PR마다 GUT 테스트 실행
├── addons/
│   └── gut/           테스트 프레임워크 GUT 9.7.1 (MIT, 원본 그대로)
├── assets/            외부 에셋
│   ├── CREDITS.md     에셋 출처와 라이선스
│   └── fonts/         UI 폰트(Pretendard)와 라이선스(OFL.txt)
├── data/              게임 데이터 정의
├── src/
│   ├── main.tscn      시작 씬 (도트 층 + UI 층)
│   ├── core/          규칙 로직 (화면 비의존)
│   ├── hub/           숙소, 원정 편성
│   ├── battle/        턴제 전투 씬과 UI
│   ├── party_ai/      파티원 자아: 규칙 실행, 커서 연출
│   ├── modes/         거점 방어, 던전 침략, 자유 탐사
│   └── ui/            공용 UI (도트 층 정수 배율 처리)
└── tests/
    ├── unit/          단위 테스트 (GUT)
    └── visual/        화면 검증용 씬 (창 크기별 캡처·검사)
```

빈 폴더에는 git이 폴더를 올릴 수 있도록 내용 없는 `.gitkeep` 파일을 둡니다.

폴더와 파일이 추가되면 이 구조를 함께 갱신합니다.

## 테스트

```bash
# 리소스 임포트 (처음 한 번, 그리고 에셋·씬·스크립트를 고친 뒤)
godot --headless --path . --import

# 단위 테스트 (GUT). 모두 통과하면 종료 코드 0, 하나라도 실패하면 1
godot --headless -d -s --path . addons/gut/gut_cmdln.gd
```

`godot`은 Godot 4.7.2 실행 파일입니다. main 푸시와 PR마다 GitHub Actions에서도 같은 테스트가 실행됩니다.
