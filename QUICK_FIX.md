# 빠른 시작 가이드

## 현재 상태
✅ 모든 Swift 파일이 프로젝트에 복사되었습니다
⚠️ Google Sign-In 패키지를 Xcode에서 추가해야 합니다

## Xcode에서 해야 할 일 (3단계)

### 1단계: 패키지 추가
1. Xcode에서 `email_app.xcodeproj` 열기
2. 프로젝트 네비게이터에서 **프로젝트 이름** 클릭 (가장 위에 있는 파란 아이콘)
3. 상단 탭에서 **"Package Dependencies"** 클릭
4. **"+"** 버튼 클릭
5. URL 입력: `https://github.com/google/GoogleSignIn-Swift`
6. **"Add Package"** 클릭
7. 버전 선택 (7.0.0 이상)
8. **"GoogleSignIn"** 체크하고 **"Add Package"** 클릭

### 2단계: GoogleService-Info.plist 추가
1. `EmailApp/GoogleService-Info.plist.template` 파일을 복사
2. `email_app/email_app/` 폴더에 `GoogleService-Info.plist`로 붙여넣기
3. 파일 내용에서 `YOUR_GOOGLE_CLIENT_ID_HERE`를 실제 Client ID로 변경
4. Xcode에서 이 파일을 프로젝트에 드래그 앤 드롭으로 추가

### 3단계: 빌드 및 실행
1. ⌘B (Command + B)로 빌드
2. 에러가 있으면 확인
3. ⌘R (Command + R)로 실행

## 문제 해결

### "No such module 'GoogleSignIn'" 에러
→ 패키지가 추가되지 않았습니다. 1단계를 다시 확인하세요.

### "GoogleService-Info.plist not found" 경고
→ 2단계를 확인하세요. 파일이 프로젝트에 포함되어야 합니다.

### 파일이 회색으로 보임
→ Xcode에서 파일을 우클릭하고 "Add Files to email_app..." 선택

## 참고
- 자세한 설정은 `XCODE_SETUP_GUIDE.md` 참고
- Google Client ID는 Google Cloud Console에서 발급받으세요

