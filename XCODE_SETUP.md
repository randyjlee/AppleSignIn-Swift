# Xcode Project Setup Guide

## Creating the Xcode Project

Since this is a macOS app, you'll need to create an Xcode project. Here's how:

### Option 1: Create New Xcode Project (Recommended)

1. Open Xcode
2. Select "Create a new Xcode project"
3. Choose "macOS" > "App"
4. Click "Next"
5. Fill in:
   - Product Name: `EmailApp`
   - Team: Your development team
   - Organization Identifier: `com.yourcompany`
   - Interface: SwiftUI
   - Language: Swift
   - Storage: None (or User Defaults if you prefer)
6. Click "Next" and choose a location
7. Click "Create"

### Option 2: Use Swift Package Manager

1. Open Terminal
2. Navigate to the project directory
3. Run: `swift package generate-xcodeproj` (if available) or create manually

### Adding Files to Xcode

1. In Xcode, right-click on the project navigator
2. Select "Add Files to EmailApp..."
3. Add all the Swift files from the `EmailApp` directory:
   - `EmailAppApp.swift`
   - `ContentView.swift`
   - All files in `Models/`, `Services/`, and `Views/` directories

### Adding Dependencies

1. In Xcode, select your project in the navigator
2. Select your target
3. Go to "Package Dependencies" tab
4. Click the "+" button
5. Add: `https://github.com/google/GoogleSignIn-Swift` (version 7.0.0 or later)

### Configuring Info.plist

1. Copy the `GoogleService-Info.plist.template` file
2. Rename it to `GoogleService-Info.plist`
3. Replace `YOUR_GOOGLE_CLIENT_ID_HERE` with your actual Client ID
4. Replace `YOUR_CLIENT_ID` in `REVERSED_CLIENT_ID` with your Client ID (reversed format)
5. Add `GoogleService-Info.plist` to your Xcode project
6. Update the `Info.plist` URL scheme as described in the main README

### Build Settings

1. Ensure deployment target is macOS 13.0 or later
2. Make sure "Embedded Content Contains Swift Code" is enabled

### Running the App

1. Press ⌘R or click the Run button
2. The app should launch and show the sign-in screen


