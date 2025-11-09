# Email Client App - 최신 업데이트

## 새로 추가된 주요 기능

### 1. 이메일 작성 (Compose)
- 새 이메일 작성 기능
- HTML/일반 텍스트 모드 지원
- 이메일 목록 상단에 "Compose" 버튼 추가

### 2. 이메일 답장 (Reply)
- 선택한 이메일에 답장 기능
- 자동으로 발신자 주소 및 제목 설정 ("Re:" 접두사)
- 이메일 상세 보기에서 "Reply" 버튼으로 접근

### 3. 이메일 전달 (Forward)
- 이메일 전달 기능
- 원본 이메일 내용 자동 포함
- 제목에 "Fwd:" 접두사 자동 추가
- 이메일 상세 보기에서 "Forward" 버튼으로 접근

### 4. 이메일 삭제 (Delete)
- 이메일 삭제 기능
- 삭제 확인 다이얼로그 제공
- 삭제 후 목록에서 자동 제거
- 이메일 상세 보기에서 "Delete" 버튼으로 접근

### 5. 읽음/안 읽음 표시 (Mark as Read/Unread)
- 이메일 읽음 상태 토글
- Gmail API의 UNREAD 라벨 사용
- 읽음 상태 변경 시 UI 즉시 업데이트
- 이메일 상세 보기에서 "Mark Read/Unread" 버튼으로 접근

## 업데이트된 파일

### Services
- **AuthenticationService.swift**
  - Gmail 쓰기 및 수정 권한 추가 (`gmail.send`, `gmail.modify`)

- **GmailService.swift**
  - `sendEmail()` - 새 이메일 전송
  - `replyToEmail()` - 이메일 답장
  - `forwardEmail()` - 이메일 전달
  - `deleteEmail()` - 이메일 삭제
  - `markAsRead()` - 읽음 상태 변경

### Views
- **ComposeEmailView.swift** (신규)
  - 이메일 작성 화면
  - 답장/전달 모드 지원
  - HTML/텍스트 모드 전환

- **EmailDetailView.swift**
  - 답장/전달/삭제/읽음 표시 버튼 추가
  - 툴바 추가

- **EmailListView.swift**
  - Compose 버튼 추가
  - ComposeEmailView와 연결

### Models
- **Email.swift**
  - `EmailDetailResponse`에 `labelIds` 필드 추가
  - `isRead` 계산 속성 추가 (UNREAD 라벨 확인)

## 사용 방법

### 이메일 작성
1. 이메일 목록 상단의 "Compose" 버튼 클릭
2. 수신자, 제목, 내용 입력
3. HTML 모드 필요 시 토글 활성화
4. "Send" 버튼 클릭

### 이메일 답장
1. 답장할 이메일 선택
2. 상세 보기에서 "Reply" 버튼 클릭
3. 내용 작성 후 "Send" 버튼 클릭

### 이메일 전달
1. 전달할 이메일 선택
2. 상세 보기에서 "Forward" 버튼 클릭
3. 수신자 입력 및 내용 추가 (선택)
4. "Send" 버튼 클릭

### 이메일 삭제
1. 삭제할 이메일 선택
2. 상세 보기에서 "Delete" 버튼 클릭
3. 확인 다이얼로그에서 "Delete" 확인

### 읽음 상태 변경
1. 상태를 변경할 이메일 선택
2. 상세 보기에서 "Mark Read" 또는 "Mark Unread" 버튼 클릭

## Gmail API 권한

앱이 다음 Gmail API 권한을 요청합니다:
- `gmail.readonly` - 이메일 읽기
- `gmail.send` - 이메일 전송
- `gmail.modify` - 이메일 수정 (읽음 상태, 삭제)

## 기술 세부사항

### 이메일 전송
- RFC 2822 형식으로 이메일 생성
- Base64 URL-safe 인코딩 사용
- Gmail API의 `/users/me/messages/send` 엔드포인트 사용

### 이메일 삭제
- Gmail API의 `/users/me/messages/{id}` DELETE 엔드포인트 사용
- 삭제 후 로컬 목록에서 즉시 제거

### 읽음 상태
- Gmail API의 `/users/me/messages/{id}/modify` 엔드포인트 사용
- UNREAD 라벨 추가/제거로 상태 변경
- 변경 후 로컬 이메일 객체 즉시 업데이트

## 다음 단계 제안

- [ ] 첨부파일 지원
- [ ] CC/BCC 필드 추가
- [ ] 이메일 초안 저장
- [ ] 이메일 템플릿
- [ ] 서명 추가
- [ ] 이메일 스레딩 표시
- [ ] 라벨/폴더 관리
- [ ] 키보드 단축키 지원

