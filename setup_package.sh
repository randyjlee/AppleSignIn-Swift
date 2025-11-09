#!/bin/bash

# Xcode 프로젝트에 패키지 추가를 위한 스크립트
# 이 스크립트는 프로젝트 파일을 직접 수정합니다

PROJECT_FILE="email_app/email_app.xcodeproj/project.pbxproj"

echo "프로젝트 파일 확인 중..."
if [ -f "$PROJECT_FILE" ]; then
    echo "✓ 프로젝트 파일 발견"
else
    echo "✗ 프로젝트 파일을 찾을 수 없습니다"
    exit 1
fi

echo ""
echo "다음 단계를 Xcode에서 수행하세요:"
echo ""
echo "1. Xcode에서 email_app.xcodeproj 열기"
echo "2. 프로젝트 네비게이터에서 프로젝트 이름 클릭"
echo "3. 'Package Dependencies' 탭 클릭"
echo "4. '+' 버튼 클릭"
echo "5. URL 입력: https://github.com/google/GoogleSignIn-Swift"
echo "6. 'Add Package' 클릭"
echo "7. GoogleSignIn 제품 선택 후 'Add Package' 클릭"
echo ""
echo "또는 Xcode에서 File > Add Package Dependencies... 메뉴 사용"
echo ""

