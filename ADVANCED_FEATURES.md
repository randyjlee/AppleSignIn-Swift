# Email Client App - 최신 기능 업데이트

## 새로 추가된 고급 기능들

### 1. CC/BCC 필드 지원
- **CC (Carbon Copy)**: 참조 수신자 추가
- **BCC (Blind Carbon Copy)**: 숨은 참조 수신자 추가
- CC/BCC 버튼으로 필드 표시/숨김 토글
- 이메일 작성, 답장, 전달 시 모두 사용 가능

### 2. 첨부파일 지원
- **파일 첨부 기능**: 여러 파일 동시 첨부 가능
- **파일 선택기**: macOS 네이티브 파일 선택기 사용
- **MIME 타입 자동 감지**: 파일 확장자 기반 MIME 타입 자동 설정
- **첨부파일 목록 표시**: 첨부된 파일 목록 및 삭제 기능
- **multipart/mixed 형식**: RFC 2822 표준에 따른 이메일 생성
- **Base64 인코딩**: 첨부파일 Base64 인코딩 처리

### 3. 이메일 서명 기능
- **서명 설정**: 사용자 정의 이메일 서명 설정
- **자동 추가**: 새 이메일 작성 시 서명 자동 추가
- **서명 관리**: UserDefaults를 통한 서명 저장 및 불러오기
- **서명 설정 화면**: 전용 서명 편집 화면 제공

### 4. 키보드 단축키
- **⌘N**: 새 이메일 작성
- **⌘R**: 답장
- **⌘F**: 전달
- **⌘⌫**: 삭제
- 메뉴바에서 단축키 확인 가능

### 5. 초안 저장 기능 (기본 구조)
- 초안 저장 버튼 추가
- 향후 Gmail API의 Drafts 기능과 통합 예정

## 업데이트된 파일

### Services
- **GmailService.swift**
  - `sendEmail()` - CC/BCC 및 첨부파일 지원 추가
  - `sendSimpleEmail()` - 첨부파일 없는 간단한 이메일 전송
  - `sendEmailWithAttachments()` - 첨부파일 포함 이메일 전송 (multipart/mixed)
  - `sendRawEmail()` - 공통 이메일 전송 로직
  - `replyToEmail()` - CC/BCC 및 첨부파일 지원
  - `forwardEmail()` - CC/BCC 및 첨부파일 지원

### Views
- **ComposeEmailView.swift**
  - CC/BCC 필드 추가
  - 첨부파일 선택 및 관리 기능
  - 서명 자동 추가 기능
  - 파일 선택기 통합
  - 초안 저장 버튼 추가

- **SignatureSettingsView.swift** (신규)
  - 이메일 서명 편집 화면
  - UserDefaults를 통한 서명 저장

- **EmailListView.swift**
  - 서명 설정 메뉴 추가
  - 설정 메뉴 통합

- **EmailAppApp.swift**
  - EmailSignatureManager 환경 객체 추가
  - 키보드 단축키 메뉴 추가

### Models
- **EmailSignatureManager.swift** (신규)
  - 서명 관리 클래스
  - UserDefaults 기반 저장/불러오기

## 기술 세부사항

### 첨부파일 처리
```swift
// multipart/mixed 형식 사용
Content-Type: multipart/mixed; boundary="----=_Part_..."
```

### MIME 타입 감지
- UniformTypeIdentifiers 프레임워크 사용
- 파일 확장자 기반 MIME 타입 자동 감지
- 기본값: `application/octet-stream`

### 서명 자동 추가
- 새 이메일 작성 시에만 자동 추가
- 답장/전달 시에는 추가하지 않음
- 이미 서명이 포함된 경우 중복 추가 방지

### 파일 접근 권한
- macOS Sandbox 호환
- `startAccessingSecurityScopedResource()` 사용
- 파일 접근 후 자동 해제

## 사용 방법

### CC/BCC 사용
1. 이메일 작성 화면에서 "CC" 또는 "BCC" 버튼 클릭
2. 해당 필드에 이메일 주소 입력 (쉼표로 구분)
3. 여러 주소 입력 가능

### 첨부파일 추가
1. 이메일 작성 화면에서 "Attach" 버튼 클릭
2. 파일 선택기에서 파일 선택 (여러 개 선택 가능)
3. 첨부된 파일은 목록에 표시됨
4. X 버튼으로 개별 삭제 가능

### 서명 설정
1. 이메일 목록 상단의 프로필 아이콘 클릭
2. "Email Signature" 선택
3. 서명 내용 입력
4. "Done" 버튼으로 저장

### 키보드 단축키 사용
- 메뉴바의 "Email" 메뉴에서 단축키 확인
- 또는 직접 키보드 단축키 사용

## 다음 단계 제안

- [ ] Gmail Drafts API 통합 (초안 저장)
- [ ] 첨부파일 미리보기
- [ ] 첨부파일 크기 제한 및 검증
- [ ] 서명 템플릿 (여러 개)
- [ ] 서명 HTML 지원
- [ ] 이메일 템플릿 기능
- [ ] 자동 저장 (드래프트)
- [ ] 이메일 스레딩 표시
- [ ] 라벨/폴더 관리

## 주의사항

1. **첨부파일 크기**: Gmail API는 25MB 제한이 있습니다
2. **서명**: 현재는 텍스트만 지원하며, 향후 HTML 지원 예정
3. **초안 저장**: 현재는 로컬 저장만 가능하며, Gmail Drafts API 통합 예정

