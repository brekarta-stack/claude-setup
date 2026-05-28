# claude-setup

여러 디바이스(Mac Mini, Mac Studio, Windows)에서 Claude Code를 동일한
환경으로 빠르게 셋업하기 위한 스크립트 모음.

## Mac에서 한 줄로 셋업

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/brekarta-stack/claude-setup/main/mac_setup.sh)
```

이 명령 한 줄이 다음을 자동으로 처리합니다:

1. Homebrew 설치 (없으면)
2. `git`, `gh` (GitHub CLI), Claude Code 설치
3. Git 전역 설정 (기존 값은 자동 백업)
4. `~/.claude/CLAUDE.md` — 다기기 자동 동기화 규칙 작성
5. `~/.claude/settings.local.json` — 자주 쓰는 명령 미리 허용
6. 두 프로젝트 (`actioncraft-web`, `hermes-bot`) 클론 (gh 인증 후)

스크립트는 **재실행 안전(idempotent)** — 이미 있는 것은 건드리지 않습니다.

## 셋업 후 한 번만 해야 할 것

1. **GitHub 로그인**:
   ```bash
   gh auth login
   ```
2. **Claude in Chrome 확장 설치** (브라우저 자동화용)
3. **`.env` 파일들 직접 채우기** (GitHub에 안 올라가는 비밀 정보)

자세한 내용은 [`Claude_Code_다기기_가이드.md`](./Claude_Code_다기기_가이드.md) 참고.

## 파일

- `mac_setup.sh` — Mac 셋업 자동 스크립트
- `Claude_Code_다기기_가이드.md` — 전체 사용법, 평소 워크플로우, 자주 묻는 문제
