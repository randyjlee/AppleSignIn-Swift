# Quick Start Guide

## Prerequisites

1. **macOS 13.0+** installed
2. **Xcode 14.0+** installed
3. **Google Cloud Account** (free tier is fine)

## Step-by-Step Setup

### 1. Create Google Cloud Project & OAuth Credentials

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project (or select existing)
3. Enable **Gmail API**:
   - Navigate to "APIs & Services" > "Library"
   - Search "Gmail API" and click "Enable"
4. Create OAuth 2.0 Credentials:
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "OAuth client ID"
   - Application type: **macOS**
   - Name it (e.g., "Email App macOS")
   - Copy the **Client ID** (looks like: `123456789-abc.apps.googleusercontent.com`)

### 2. Create Xcode Project

1. Open Xcode
2. File > New > Project
3. Choose "macOS" > "App"
4. Product Name: `EmailApp`
5. Interface: **SwiftUI**
6. Language: **Swift**
7. Save the project

### 3. Add Source Files

1. In Xcode, right-click your project folder
2. Select "Add Files to EmailApp..."
3. Navigate to the `EmailApp` folder in this directory
4. Add all Swift files:
   - `EmailAppApp.swift`
   - `ContentView.swift`
   - `Models/Email.swift`
   - `Services/AuthenticationService.swift`
   - `Services/GmailService.swift`
   - `Views/SignInView.swift`
   - `Views/EmailListView.swift`
   - `Views/EmailDetailView.swift`

### 4. Add Google Sign-In Dependency

1. In Xcode, select your project in the navigator
2. Select your target "EmailApp"
3. Go to "Package Dependencies" tab
4. Click the "+" button
5. Enter: `https://github.com/google/GoogleSignIn-Swift`
6. Choose version: **7.0.0** or later
7. Click "Add Package"

### 5. Configure GoogleService-Info.plist

1. Copy `EmailApp/GoogleService-Info.plist.template`
2. Rename to `GoogleService-Info.plist`
3. Replace `YOUR_GOOGLE_CLIENT_ID_HERE` with your actual Client ID
4. For `REVERSED_CLIENT_ID`, reverse your Client ID:
   - If Client ID is: `123456789-abc.apps.googleusercontent.com`
   - Reversed is: `com.googleusercontent.apps.123456789-abc`
5. Add `GoogleService-Info.plist` to your Xcode project (make sure it's added to the target)

### 6. Configure Info.plist URL Scheme

1. In Xcode, open `Info.plist` (or the Info tab in target settings)
2. Add URL Types:
   - Key: `CFBundleURLTypes` (Array)
   - Item 0:
     - `CFBundleURLSchemes` (Array)
     - Item 0: Your reversed Client ID (e.g., `com.googleusercontent.apps.123456789-abc`)

### 7. Build & Run

1. Press ⌘R or click Run
2. The app should launch
3. Click "Sign in with Google"
4. Complete authentication
5. Your emails should load!

## Troubleshooting

### "GoogleService-Info.plist not found"
- Make sure the file is added to your Xcode project
- Check that it's included in the app target (Target Membership)

### Sign-in doesn't work
- Verify your Client ID is correct
- Check URL scheme matches your reversed Client ID
- Ensure Gmail API is enabled in Google Cloud Console

### Emails don't load
- Check you're signed in successfully
- Verify Gmail API is enabled
- Check console for error messages

## Project Structure

```
EmailApp/
├── EmailAppApp.swift          # App entry point
├── ContentView.swift          # Main content switcher
├── Models/
│   └── Email.swift            # Email data models
├── Services/
│   ├── AuthenticationService.swift  # Google Sign-In
│   └── GmailService.swift           # Gmail API
└── Views/
    ├── SignInView.swift       # Sign-in screen
    ├── EmailListView.swift    # Email list
    └── EmailDetailView.swift  # Email detail
```

## Next Steps

- Add email search functionality
- Implement email composition
- Add email folders/labels support
- Add email attachments support
- Implement email threading


