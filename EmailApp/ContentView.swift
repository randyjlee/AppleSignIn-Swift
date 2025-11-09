import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authService: AuthenticationService
    @StateObject private var gmailService = GmailService()
    @State private var selectedTab: Tab = .inbox
    
    enum Tab {
        case inbox
        case drafts
        case threads
    }
    
    var body: some View {
        Group {
            if authService.isSignedIn {
                VStack(spacing: 0) {
                    // Tab Bar
                    HStack(spacing: 0) {
                        TabButton(title: "Inbox", icon: "tray.fill", isSelected: selectedTab == .inbox) {
                            selectedTab = .inbox
                        }
                        TabButton(title: "Drafts", icon: "doc.text.fill", isSelected: selectedTab == .drafts) {
                            selectedTab = .drafts
                        }
                        TabButton(title: "Threads", icon: "bubble.left.and.bubble.right.fill", isSelected: selectedTab == .threads) {
                            selectedTab = .threads
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    .background(Color(NSColor.controlBackgroundColor))
                    
                    Divider()
                    
                    // Content
                    Group {
                        switch selectedTab {
                        case .inbox:
                            EmailListView()
                                .environmentObject(gmailService)
                        case .drafts:
                            DraftsListView(gmailService: gmailService)
                        case .threads:
                            ThreadsListView(gmailService: gmailService)
                        }
                    }
                }
            } else {
                SignInView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct TabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
            .foregroundColor(isSelected ? .accentColor : .primary)
        }
        .buttonStyle(.plain)
    }
}


