# Email Client App - 최종 업데이트

## 새로 추가된 고급 기능들

### 1. Gmail Drafts API 통합
- **초안 저장**: Gmail API를 통한 초안 저장
- **초안 목록**: 저장된 초안 목록 보기
- **초안 삭제**: 초안 삭제 기능
- **초안 불러오기**: 초안 상세 보기 및 편집

### 2. 이메일 스레딩 (Threading)
- **스레드 목록**: 대화 스레드 목록 보기
- **스레드 상세**: 스레드 내 모든 메시지 보기
- **스레드 네비게이션**: 스레드 내 메시지 간 이동
- **스레드 상태**: 읽음/안 읽음 상태 표시

### 3. 라벨 관리 (Labels)
- **라벨 목록**: Gmail 라벨 가져오기
- **라벨 추가**: 이메일에 라벨 추가
- **라벨 제거**: 이메일에서 라벨 제거
- **사용자 라벨**: 사용자 정의 라벨 지원

### 4. 탭 네비게이션
- **Inbox 탭**: 받은편지함
- **Drafts 탭**: 초안 목록
- **Threads 탭**: 대화 스레드 목록
- **탭 전환**: 간편한 탭 전환

## 업데이트된 파일

### Models
- **Draft.swift** (신규)
  - `Draft` 구조체
  - `DraftListResponse` 구조체
  - `Label` 구조체
  - `Thread` 구조체

### Services
- **GmailService.swift**
  - `saveDraft()` - 초안 저장
  - `fetchDrafts()` - 초안 목록 가져오기
  - `fetchDraftDetail()` - 초안 상세 정보
  - `deleteDraft()` - 초안 삭제
  - `fetchThreads()` - 스레드 목록 가져오기
  - `fetchThreadDetail()` - 스레드 상세 정보
  - `fetchLabels()` - 라벨 목록 가져오기
  - `addLabelToEmail()` - 라벨 추가
  - `removeLabelFromEmail()` - 라벨 제거

### Views
- **DraftsListView.swift** (신규)
  - 초안 목록 화면
  - 초안 상세 보기
  - 초안 삭제 기능

- **ThreadsListView.swift** (신규)
  - 스레드 목록 화면
  - 스레드 상세 보기
  - 스레드 내 메시지 네비게이션

- **ContentView.swift**
  - 탭 네비게이션 추가
  - Inbox/Drafts/Threads 탭 전환

- **ComposeEmailView.swift**
  - 초안 저장 기능 통합

- **EmailListView.swift**
  - 라벨 가져오기 통합

## 사용 방법

### 초안 저장
1. 이메일 작성 화면에서 내용 입력
2. "Save Draft" 버튼 클릭
3. 초안이 Gmail에 저장됨
4. Drafts 탭에서 확인 가능

### 초안 불러오기
1. Drafts 탭으로 이동
2. 초안 선택하여 내용 확인
3. 필요시 편집 후 전송

### 스레드 보기
1. Threads 탭으로 이동
2. 스레드 선택
3. 스레드 내 모든 메시지 확인
4. 개별 메시지 선택하여 상세 보기

### 라벨 관리
1. 이메일 선택
2. 라벨 메뉴에서 라벨 선택
3. 라벨 추가/제거

## 기술 세부사항

### Drafts API
- Gmail API의 `/users/me/drafts` 엔드포인트 사용
- Base64 인코딩된 raw 메시지 저장
- Thread ID 지원 (답장 초안)

### Threads API
- Gmail API의 `/users/me/threads` 엔드포인트 사용
- 스레드 내 모든 메시지 포함
- History ID 추적

### Labels API
- Gmail API의 `/users/me/labels` 엔드포인트 사용
- 메시지 수정 API를 통한 라벨 추가/제거
- 시스템 라벨 및 사용자 라벨 지원

## 다음 단계 제안

- [ ] 첨부파일 다운로드
- [ ] 이메일 미리보기 개선
- [ ] 라벨 UI 통합 (이메일 상세 보기)
- [ ] 초안 자동 저장
- [ ] 스레드 필터링
- [ ] 라벨 색상 표시
- [ ] 라벨별 이메일 필터링

