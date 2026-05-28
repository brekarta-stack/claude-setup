#!/usr/bin/env bash
# ==============================================================================
# Claude Code 다기기 동기화 - Mac 셋업 스크립트
# ==============================================================================
# 작성: 2026-05-28, brekarta-stack
# 사용법:
#   1) 이 파일을 Mac에 옮긴다 (AirDrop, iCloud, USB, 메일 첨부 등)
#   2) 터미널 열고:   bash ~/Desktop/mac_setup.sh
#
# 안전장치:
#   - 재실행해도 망가지지 않음 (이미 있는 것은 스킵)
#   - 기존 ~/.claude/CLAUDE.md, settings.local.json, ~/.gitconfig 는 자동 백업
#   - ~/.zshrc, ~/.bashrc 같은 셸 설정 파일은 절대 건드리지 않음
# ==============================================================================

set -e   # 에러 발생 시 즉시 중단
set -u   # 정의되지 않은 변수 사용 시 중단

# --- 색깔 출력 헬퍼 -----------------------------------------------------------
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; BLUE='\033[0;34m'; NC='\033[0m'
log()  { echo -e "${BLUE}▶${NC} $1"; }
ok()   { echo -e "${GREEN}✓${NC} $1"; }
warn() { echo -e "${YELLOW}⚠${NC} $1"; }
err()  { echo -e "${RED}✗${NC} $1"; }

# --- 배너 ---------------------------------------------------------------------
echo ""
echo "================================================================"
echo "  Claude Code 다기기 동기화 - Mac 셋업 스크립트"
echo "================================================================"
echo ""

# --- 0. macOS 인지 확인 -------------------------------------------------------
if [[ "$(uname)" != "Darwin" ]]; then
  err "이 스크립트는 macOS 전용입니다. (현재: $(uname))"
  exit 1
fi
ok "macOS 감지됨"

# --- 1. Homebrew ---------------------------------------------------------------
log "[1/7] Homebrew 확인 중..."
if command -v brew >/dev/null 2>&1; then
  ok "Homebrew 이미 설치됨 ($(brew --version | head -1))"
else
  log "Homebrew 설치 중 (몇 분 걸립니다)..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Apple Silicon Mac은 /opt/homebrew, Intel Mac은 /usr/local
  if [[ -d /opt/homebrew/bin ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -d /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  ok "Homebrew 설치 완료"
fi

# --- 2. git, gh ----------------------------------------------------------------
log "[2/7] git, GitHub CLI 확인 중..."
brew list git >/dev/null 2>&1 || brew install git
brew list gh  >/dev/null 2>&1 || brew install gh
ok "git $(git --version | awk '{print $3}'), gh $(gh --version | head -1 | awk '{print $3}') 사용 가능"

# --- 3. Claude Code ------------------------------------------------------------
log "[3/7] Claude Code 확인 중..."
if command -v claude >/dev/null 2>&1; then
  ok "Claude Code 이미 설치됨"
else
  log "Claude Code 설치 중..."
  curl -fsSL https://claude.ai/install.sh | bash
  ok "Claude Code 설치 완료"
fi

# --- 4. Git 전역 설정 ----------------------------------------------------------
log "[4/7] Git 전역 설정 확인 중..."
CURRENT_NAME="$(git config --global user.name  2>/dev/null || true)"
CURRENT_EMAIL="$(git config --global user.email 2>/dev/null || true)"

if [[ "$CURRENT_NAME" == "brekarta-stack" && "$CURRENT_EMAIL" == "brekarta@gmail.com" ]]; then
  ok "Git 전역 설정이 이미 원하는 값으로 되어있음"
else
  if [[ -n "$CURRENT_NAME" || -n "$CURRENT_EMAIL" ]]; then
    warn "기존 Git 전역 설정 발견:"
    warn "  user.name  = ${CURRENT_NAME:-<없음>}"
    warn "  user.email = ${CURRENT_EMAIL:-<없음>}"
    if [[ -f "$HOME/.gitconfig" ]]; then
      cp "$HOME/.gitconfig" "$HOME/.gitconfig.bak.$(date +%s)"
      warn "기존 ~/.gitconfig 를 ~/.gitconfig.bak.<타임스탬프> 로 백업했습니다."
    fi
  fi
  git config --global user.name  "brekarta-stack"
  git config --global user.email "brekarta@gmail.com"
  git config --global init.defaultBranch main
  git config --global pull.rebase false
  ok "Git 전역 설정 완료 (user.name=brekarta-stack, user.email=brekarta@gmail.com)"
fi

# --- 5. ~/.claude/CLAUDE.md ---------------------------------------------------
log "[5/7] 사용자 레벨 CLAUDE.md 작성 중..."
mkdir -p "$HOME/.claude"
if [[ -f "$HOME/.claude/CLAUDE.md" ]]; then
  cp "$HOME/.claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md.bak.$(date +%s)"
  warn "기존 CLAUDE.md 를 백업했습니다."
fi
cat > "$HOME/.claude/CLAUDE.md" <<'CLAUDE_MD_EOF'
# 사용자 전역 규칙 (모든 프로젝트, 모든 디바이스에 공통 적용)

## 다기기 작업 자동 동기화 (중요)

나는 같은 GitHub 계정(`brekarta-stack`)으로 Mac Mini M4 Pro, Mac Studio Ultra M3,
Windows 노트북에서 번갈아 작업한다. 따라서 "최근 작업"이 모든 기기에서
동일하게 이어지도록, Claude Code는 매 세션에서 다음을 자동으로 수행한다.

### 세션 시작 시 (현재 작업 폴더가 Git 저장소이고 원격(origin)이 설정되어 있을 때)

1. 묻지 말고 다음을 실행한다:
   ```
   git fetch origin
   git pull --rebase --autostash
   ```
2. 충돌이 발생하면 그때만 멈추고 사용자에게 알린다.
   충돌이 없으면 그대로 작업을 시작한다.
3. 결과는 한 줄로 짧게 알린다. 예: `↻ origin/main 기준으로 최신화 (3개 커밋 가져옴)` 또는
   `↻ 이미 최신` — 길게 설명하지 않는다.

### 의미 있는 변경이 끝났을 때 (파일 수정/생성 후 사용자 요청이 완결되는 시점)

1. 묻지 말고 다음을 실행한다:
   ```
   git add -A
   git commit -m "<Conventional Commits 형식의 한국어 메시지>"
   git push
   ```
2. 커밋 메시지는 Conventional Commits 형식을 따른다.
   - `feat: 기능 설명`
   - `fix: 버그 수정 설명`
   - `chore: 잡일 설명`
   - `docs: 문서 변경 설명`
   - `refactor: 리팩토링 설명`
3. push가 실패하면 (예: 원격이 앞서 있음) 자동으로 한 번 `git pull --rebase`
   후 다시 push를 시도한다. 또 실패하면 그때만 사용자에게 알린다.

### 예외 (push 하지 말아야 할 경우)

- `.env`, `.env.*`, `credentials*`, `secrets*` 같은 비밀 파일이 staged에
  포함되어 있으면 즉시 멈추고 알린다. (`.gitignore`에 누락되어 있을 수 있음)
- 브랜치가 `main`/`master`인데 force-push가 필요한 상황이라면 멈추고 알린다.
- 원격(origin)이 없는 로컬 전용 저장소면 push는 생략한다 (commit만 한다).

## 작업 진행 방식 (general)

- 사용자가 명시적으로 "단계별로 확인"을 요청하지 않으면, 계획된 작업을
  끝까지 한 번에 진행한다.
- 중간에 "계속할까요?", "다음 단계로 갈까요?", "진행해도 될까요?" 같은
  확인 질문을 하지 않는다.
- 정말 모호하거나 되돌리기 어려운 결정(파일 영구 삭제, 외부 발송, 큰 구조
  변경)일 때만 멈춰서 묻는다.
- 작업이 끝나면 한 단락으로 무엇을 했는지 요약하고 끝낸다.
- 에러가 나면 멈추지 말고 가능한 범위에서 자동 복구를 시도한 뒤 결과를
  알린다.

## GUI 작업

- Vercel, GitHub, 기타 웹 대시보드 설정처럼 화면 클릭이 필요한 작업도,
  사용자가 명시적으로 거부하지 않는 한 `Claude in Chrome` 도구로 직접
  수행한다. 매번 "할까요?" 물어보지 않는다.
- 결제, 영구 삭제, 권한 부여, 외부 발송처럼 되돌릴 수 없거나 비용/보안
  영향이 있는 클릭은 누르기 직전에 한 번만 확인한다.
CLAUDE_MD_EOF
ok "~/.claude/CLAUDE.md 작성 완료"

# --- 6. ~/.claude/settings.local.json (자주 쓰는 명령 미리 허용) -------------
log "[6/7] Claude Code 자주 쓰는 명령 미리 허용..."
if [[ -f "$HOME/.claude/settings.local.json" ]]; then
  cp "$HOME/.claude/settings.local.json" "$HOME/.claude/settings.local.json.bak.$(date +%s)"
  warn "기존 settings.local.json 을 백업했습니다."
fi
cat > "$HOME/.claude/settings.local.json" <<'SETTINGS_EOF'
{
  "permissions": {
    "allow": [
      "Bash(brew *)",
      "Bash(npm *)",
      "Bash(npx *)",
      "Bash(gh *)",
      "Bash(git *)",
      "Bash(python3 *)",
      "Bash(pip *)",
      "Bash(pip3 *)",
      "Bash(curl *)",
      "Bash(ls *)",
      "Bash(mkdir *)",
      "Bash(cat *)",
      "Bash(echo *)",
      "Bash(which *)",
      "Bash(open *)",
      "Bash(osascript *)",
      "WebSearch",
      "WebFetch"
    ]
  }
}
SETTINGS_EOF
ok "~/.claude/settings.local.json 작성 완료"

# --- 7. 레포 clone (gh 인증 후에만 가능) ---------------------------------------
log "[7/7] 프로젝트 레포 클론 시도..."
cd "$HOME"

if gh auth status >/dev/null 2>&1; then
  ok "gh 인증되어 있음, 레포 클론 진행"

  if [[ ! -d "$HOME/actioncraft-web" ]]; then
    gh repo clone brekarta-stack/actioncraft-web && ok "actioncraft-web 클론 완료"
  else
    ok "~/actioncraft-web 이미 존재 (스킵)"
  fi

  if [[ ! -d "$HOME/hermes-bot" ]]; then
    gh repo clone brekarta-stack/hermes-bot && ok "hermes-bot 클론 완료"
  else
    ok "~/hermes-bot 이미 존재 (스킵)"
  fi
else
  warn "GitHub 인증이 아직 안 되어있어요. 아래 [다음 단계]를 따라 진행하세요."
fi

# --- 마무리 -------------------------------------------------------------------
echo ""
echo "================================================================"
ok "기본 셋업 완료!"
echo "================================================================"
echo ""
echo "다음 단계 (수동으로 한 번만):"
echo ""
echo -e "  ${BLUE}1)${NC} GitHub 로그인 (아직 안 했으면):"
echo "       gh auth login"
echo "       → GitHub.com / HTTPS / Yes / Login with web browser"
echo "       → 8자리 코드 복사, 브라우저에서 입력, 권한 승인"
echo ""
echo -e "  ${BLUE}2)${NC} 위 1번이 끝나면 다시 이 스크립트 실행해서 레포 받기:"
echo "       bash <(curl -fsSL https://raw.githubusercontent.com/brekarta-stack/claude-setup/main/mac_setup.sh)"
echo ""
echo -e "  ${BLUE}3)${NC} Claude in Chrome 확장 설치 (브라우저 자동화용):"
echo "       Chrome 열고 → https://claude.ai/chrome 안내 따라 확장 추가"
echo "       → 같은 Anthropic 계정으로 로그인"
echo ""
echo -e "  ${BLUE}4)${NC} hermes-bot 의 .env 파일 직접 채우기 (GitHub에 안 올라감):"
echo "       nano ~/hermes-bot/.env"
echo "       (Windows의 C:\\Users\\breka\\hermes-bot\\.env 내용 복붙)"
echo ""
echo -e "  ${BLUE}5)${NC} 일상 사용:"
echo "       cd ~/actioncraft-web && claude"
echo "       → Claude Code가 자동으로 git pull, 작업 후 자동 push"
echo ""
echo "백업된 기존 파일이 있다면 ~/.claude/*.bak.* 또는 ~/.gitconfig.bak.* 에 있어요."
echo ""
