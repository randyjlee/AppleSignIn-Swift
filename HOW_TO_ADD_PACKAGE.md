# Xcode에서 패키지 추가하는 방법

## 방법 1: 메뉴 사용 (가장 쉬움)

1. Xcode를 엽니다
2. 상단 메뉴에서 **File** 클릭
3. **Add Package Dependencies...** 선택
4. URL 입력: `https://github.com/google/GoogleSignIn-Swift`
5. **Add Package** 클릭
6. 버전 선택 (7.0.0 이상)
7. **GoogleSignIn** 체크하고 **Add Package** 클릭

## 방법 2: 프로젝트 설정에서

1. 왼쪽 네비게이터에서 **프로젝트 이름** (가장 위 파란 아이콘) 클릭
2. 중앙 패널에서 **타겟** (`email_app`) 선택
3. 상단 탭에서 **"General"** 클릭
4. **"Frameworks, Libraries, and Embedded Content"** 섹션 찾기
5. **"+"** 버튼 클릭
6. **"Add Other..."** 선택
7. **"Add Package Dependency..."** 선택
8. URL 입력: `https://github.com/google/GoogleSignIn-Swift`

## 방법 3: 프로젝트 파일 직접 수정

프로젝트 파일을 직접 수정하는 스크립트를 실행할 수 있습니다.

