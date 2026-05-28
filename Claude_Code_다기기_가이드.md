# 다기기 Claude Code 동기화 가이드

작성일: 2026-05-28
사용 GitHub 계정: `brekarta-stack`
사용 이메일: `brekarta@gmail.com`

---

## 한눈에 보기

| 디바이스 | Claude Code CLI | 셋업 상태 |
|---|---|---|
| Windows 노트북 (현재) | ✅ | 완료 |
| Mac Mini M4 Pro | ✅ | 아래 절차대로 1회 셋업 필요 |
| Mac Studio Ultra M3 | ✅ | 아래 절차대로 1회 셋업 필요 |
| Samsung 안드로이드 폰 | ❌ (claude.ai 앱만 가능) | 앱 설치 후 같은 계정 로그인 |

GitHub에 올라간 프로젝트:
- `brekarta-stack/actioncraft-web` (공개)
- `brekarta-stack/hermes-bot` (프라이빗)

---

## Mac (Mac Mini / Mac Studio) 첫 셋업 — 한 번만

각 Mac에서 터미널 앱을 열고 아래 명령을 순서대로 붙여넣으세요.

### 1. 필수 도구 설치

```bash
# Homebrew (이미 있으면 스킵)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Git, GitHub CLI, Claude Code
brew install git gh
curl -fsSL https://claude.ai/install.sh | bash
```

### 2. Git 전역 설정

```bash
git config --global user.name "brekarta-stack"
git config --global user.email "brekarta@gmail.com"
git config --global init.defaultBranch main
```

### 3. GitHub 로그인 (한 번만)

```bash
gh auth login
```

질문에 답변:
- What account? → **GitHub.com**
- Preferred protocol? → **HTTPS**
- Authenticate Git with your GitHub credentials? → **Y**
- How would you like to authenticate? → **Login with a web browser**

화면에 뜨는 8자리 코드 복사 → Enter → 브라우저에서 로그인 후 코드 붙여넣기 → 권한 승인.

### 4. 프로젝트 받기

```bash
cd ~
gh repo clone brekarta-stack/actioncraft-web
gh repo clone brekarta-stack/hermes-bot
```

### 5. 자동 동기화 규칙(CLAUDE.md) 복사

이 파일이 모든 기기에서 동일하게 있어야 자동 pull/push가 동작합니다.
Windows 노트북의 `C:\Users\breka\.claude\CLAUDE.md` 내용을 Mac의
`~/.claude/CLAUDE.md`로 복사하세요.

가장 쉬운 방법: Mac에서 Claude Code를 처음 실행하고 다음과 같이 입력하세요.

> "Windows에서 작성한 사용자 레벨 CLAUDE.md를 GitHub gist에서 받아서
> 내 ~/.claude/CLAUDE.md로 넣어줘. gist URL은 내가 알려줄게."

또는 더 간단히, 이 파일(가이드)에 적힌 CLAUDE.md 내용을 손으로 복붙해도 됩니다.
(아래 부록에 전체 내용 첨부)

### 6. hermes-bot의 `.env` 따로 채우기

`.env` 파일은 비밀 정보라 GitHub에 안 올라갑니다. 각 Mac에서 직접 만들어야 합니다.

```bash
cd ~/hermes-bot
nano .env  # 또는 code .env
```

Windows의 `C:\Users\breka\hermes-bot\.env` 내용을 복사해서 붙여넣고 저장.

---

## 평소 사용법 (셋업이 끝난 뒤)

### 작업 시작

어느 기기든 동일:

```bash
cd ~/actioncraft-web   # 또는 ~/hermes-bot
claude
```

Claude Code가 켜지면서 **자동으로 `git pull`을 실행**해 다른 기기에서 올린
변경사항을 가져옵니다. (한 줄로 "↻ 최신화 완료" 같이 알려줍니다.)

### 작업 중

평소대로 Claude에게 시키면 됨. 코드 짜기, 디버깅, 배포 등.

### 작업 종료

Claude Code 종료 전에 사용자 레벨 CLAUDE.md 규칙대로 **자동으로
`git add → commit → push`** 이 실행됩니다. 별도로 뭘 입력할 필요 없음.

만약 자동 push가 안 되거나 확실하게 동기화하고 싶으면:

> "지금까지 작업 git에 올려줘"

라고 한 줄 입력하면 Claude가 정리해서 push합니다.

---

## 안드로이드 폰 (Samsung)

Claude Code CLI는 안드로이드용 공식 앱이 없습니다. 차선책:

1. Play Store에서 **Claude (anthropic.claude)** 앱 설치
2. 같은 Anthropic 계정으로 로그인
3. 일반 대화 기록은 같은 계정의 모든 기기에서 동기화됨

코드 자체는 폰의 **GitHub 모바일 앱**에서 확인 가능:
- 어느 기기에서 어떤 커밋이 올라갔는지 한눈에 봄
- 간단한 텍스트 수정 정도는 GitHub 웹에서 직접 가능

---

## 자주 묻는 문제

### Q1. Mac에서 push할 때 GitHub 비밀번호를 물어본다

A. `gh auth login`을 다시 실행하면 됩니다. 또는 다음으로 키체인에 토큰 저장:
```bash
gh auth setup-git
```

### Q2. 두 기기에서 동시에 작업했더니 충돌이 났다

A. Claude Code가 자동으로 멈추고 어느 파일이 충돌인지 알려줍니다.
그때 Claude에게:
> "충돌 해결해줘"
라고 하면 정리해줍니다.

### Q3. "지금 어느 기기에서 마지막 작업했더라?" 가 궁금하다

A. 어느 기기에서든 다음 입력:
```bash
cd ~/프로젝트이름
git log --oneline -10
```
가장 최근 커밋의 날짜/시간/메시지가 보입니다. 또는 GitHub 웹에서 레포의
**Insights → Network**나 **Commits** 페이지.

### Q4. 새 프로젝트를 시작하면 어떻게 해?

A. 작업 폴더에서 Claude에게:
> "이 폴더를 GitHub 프라이빗 레포로 올려서 다른 기기에서도 쓸 수 있게 해줘"
하면 처리해줍니다.

---

## 부록: 사용자 레벨 CLAUDE.md 전체 내용

복사용 (Windows에서는 `C:\Users\breka\.claude\CLAUDE.md`,
Mac에서는 `~/.claude/CLAUDE.md`에 저장):

```markdown
# 사용자 전역 규칙 (모든 프로젝트, 모든 디바이스에 공통 적용)

## 다기기 작업 자동 동기화 (중요)

나는 같은 GitHub 계정(brekarta-stack)으로 Mac Mini M4 Pro, Mac Studio Ultra M3,
Windows 노트북에서 번갈아 작업한다. 따라서 "최근 작업"이 모든 기기에서
동일하게 이어지도록, Claude Code는 매 세션에서 다음을 자동으로 수행한다.

### 세션 시작 시 (현재 작업 폴더가 Git 저장소이고 원격(origin)이 설정되어 있을 때)
1. 묻지 말고 git fetch origin && git pull --rebase --autostash 실행
2. 충돌 발생 시에만 멈추고 사용자에게 알림
3. 결과는 한 줄로 짧게 알림

### 의미 있는 변경이 끝났을 때
1. 묻지 말고 git add -A && git commit && git push 실행
2. 커밋 메시지는 Conventional Commits 형식 (feat:, fix:, chore:, docs:, refactor:)
3. push 실패 시 자동으로 git pull --rebase 후 재시도

### 예외 (push 하지 말아야 할 경우)
- .env, .env.*, credentials*, secrets* 가 staged면 멈추고 알림
- main/master에 force-push 필요 시 멈추고 알림
- 원격(origin)이 없으면 push 생략 (commit만)
```

(전체 내용은 Windows의 `C:\Users\breka\.claude\CLAUDE.md` 파일 참조)
