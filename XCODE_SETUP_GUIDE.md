# Xcode 프로젝트 설정 가이드

## 현재 상황
파일들은 모두 복사되었지만, Google Sign-In 패키지 의존성을 추가해야 합니다.

## Xcode에서 패키지 추가하기

### 1. Xcode에서 프로젝트 열기
- `email_app/email_app.xcodeproj` 파일을 더블클릭하여 Xcode에서 엽니다

### 2. Google Sign-In 패키지 추가
1. Xcode 왼쪽 네비게이터에서 프로젝트 이름(`email_app`)을 클릭합니다
2. 상단의 "Package Dependencies" 탭을 클릭합니다
3. "+" 버튼을 클릭합니다
4. 다음 URL을 입력합니다:
   ```
   https://github.com/google/GoogleSignIn-Swift
   ```
5. "Add Package"를 클릭합니다
6. 버전을 선택합니다 (7.0.0 이상 권장)
7. "GoogleSignIn" 제품을 선택하고 "Add Package"를 클릭합니다

### 3. 타겟에 패키지 연결
1. 프로젝트 네비게이터에서 타겟(`email_app`)을 선택합니다
2. "General" 탭으로 이동합니다
3. "Frameworks, Libraries, and Embedded Content" 섹션에서
4. "+" 버튼을 클릭하고 "GoogleSignIn"을 추가합니다

### 4. Info.plist 설정
1. 프로젝트 네비게이터에서 타겟을 선택합니다
2. "Info" 탭으로 이동합니다
3. "URL Types"를 추가합니다:
   - URL Schemes에 `com.googleusercontent.apps.YOUR_CLIENT_ID` 추가
   - YOUR_CLIENT_ID는 Google Cloud Console에서 받은 Client ID의 역순

### 5. GoogleService-Info.plist 추가
1. `EmailApp/GoogleService-Info.plist.template` 파일을 복사합니다
2. `email_app/email_app/` 폴더에 `GoogleService-Info.plist`로 붙여넣습니다
3. 파일 내용을 수정하여 실제 Client ID를 입력합니다
4. Xcode에서 이 파일을 프로젝트에 추가합니다 (드래그 앤 드롭)

### 6. 빌드 및 실행
1. ⌘B로 빌드합니다
2. 에러가 있으면 확인하고 수정합니다
3. ⌘R로 실행합니다

## 빠른 체크리스트
- [ ] Google Sign-In 패키지 추가됨
- [ ] GoogleService-Info.plist 파일 추가됨
- [ ] Info.plist에 URL Scheme 설정됨
- [ ] 모든 Swift 파일이 프로젝트에 포함됨
- [ ] 빌드 성공
- [ ] 앱 실행 성공

## 문제 해결

### 컴파일 에러가 발생하는 경우
1. Xcode를 완전히 종료하고 다시 열어보세요
2. Product > Clean Build Folder (⇧⌘K)
3. 다시 빌드해보세요

### 파일이 보이지 않는 경우
1. Xcode에서 프로젝트 네비게이터를 확인하세요
2. 파일이 회색으로 보이면 "Add Files to email_app..."로 추가하세요

### 패키지를 찾을 수 없는 경우
- 인터넷 연결을 확인하세요
- 패키지 URL이 정확한지 확인하세요

