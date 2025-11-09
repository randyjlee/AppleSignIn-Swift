# Email Client for macOS

A native macOS email client application with Google Sign-In and Gmail integration.

## Features

- 🔐 Google Sign-In authentication
- 📧 Gmail integration
- 📱 Native macOS interface built with SwiftUI
- 📬 Email list and detail views
- 🔄 Refresh functionality
- ✉️ Compose new emails
- ↩️ Reply to emails
- ➡️ Forward emails
- 🗑️ Delete emails
- ✅ Mark as read/unread
- 🔍 Search emails
- 📊 Sort emails (by date, subject)
- 🎨 Modern UI with improved styling
- 📎 Attach files (multiple files support)
- 👥 CC/BCC support
- ✍️ Email signature
- ⌨️ Keyboard shortcuts
- 💾 Drafts support (Gmail API)
- 🧵 Email threading
- 🏷️ Label management
- 📑 Tab navigation (Inbox/Drafts/Threads)

## Requirements

- macOS 13.0 or later
- Xcode 14.0 or later
- Swift 5.9 or later
- Google Cloud Project with Gmail API enabled

## Setup Instructions

### 1. Create a Google Cloud Project

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the **Gmail API**:
   - Navigate to "APIs & Services" > "Library"
   - Search for "Gmail API"
   - Click "Enable"

### 2. Configure OAuth 2.0

1. Go to "APIs & Services" > "Credentials"
2. Click "Create Credentials" > "OAuth client ID"
3. Choose "macOS" as the application type
4. Enter a name for your OAuth client
5. Note down the **Client ID** and **Client Secret**

### 3. Configure URL Scheme

1. Update `Info.plist`:
   - Replace `YOUR_CLIENT_ID` in the `CFBundleURLSchemes` array with your actual Client ID (reversed)
   - Example: If your Client ID is `123456789-abc.apps.googleusercontent.com`, use `com.googleusercontent.apps.123456789-abc`

### 4. Create GoogleService-Info.plist

Create a file named `GoogleService-Info.plist` in the `EmailApp` directory with the following structure:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CLIENT_ID</key>
    <string>YOUR_CLIENT_ID_HERE</string>
    <key>REVERSED_CLIENT_ID</key>
    <string>com.googleusercontent.apps.YOUR_CLIENT_ID</string>
</dict>
</plist>
```

Replace `YOUR_CLIENT_ID_HERE` with your actual Client ID from Google Cloud Console.

### 5. Build and Run

1. Open the project in Xcode
2. Update the `AuthenticationService.swift` file if needed (it will try to read from `GoogleService-Info.plist`)
3. Build and run the project (⌘R)

## Project Structure

```
EmailApp/
├── EmailAppApp.swift          # App entry point
├── ContentView.swift          # Main content view
├── Models/
│   └── Email.swift            # Email data models
├── Services/
│   ├── AuthenticationService.swift  # Google Sign-In service
│   └── GmailService.swift           # Gmail API service
└── Views/
    ├── SignInView.swift       # Sign-in screen
    ├── EmailListView.swift    # Email list screen
    └── EmailDetailView.swift  # Email detail screen
```

## Usage

1. Launch the app
2. Click "Sign in with Google"
3. Complete the Google authentication flow
4. Your Gmail inbox will load automatically
5. Click on any email to view its details

## Permissions

The app requires the following Gmail API scopes:
- `https://www.googleapis.com/auth/gmail.readonly` - Read emails

These scopes are automatically requested during the Google Sign-In process.

## Troubleshooting

### Sign-in not working
- Verify your `GoogleService-Info.plist` file exists and contains the correct Client ID
- Check that the URL scheme in `Info.plist` matches your reversed Client ID
- Ensure Gmail API is enabled in Google Cloud Console

### Emails not loading
- Verify you're signed in successfully
- Check that Gmail API is enabled in your Google Cloud project
- Ensure the app has the necessary permissions

## License

This project is provided as-is for educational purposes.


