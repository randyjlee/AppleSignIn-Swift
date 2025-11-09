import SwiftUI

@main
struct EmailAppApp: App {
    @StateObject private var authService = AuthenticationService()
    @StateObject private var signatureManager = EmailSignatureManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(signatureManager)
                .frame(minWidth: 800, minHeight: 600)
        }
        .windowStyle(.automatic)
        .commands {
            CommandGroup(replacing: .newItem) {}
            
            CommandMenu("Email") {
                Button("New Message") {
                    // Will be handled by EmailListView
                }
                .keyboardShortcut("n", modifiers: .command)
                
                Button("Reply") {
                    // Will be handled by EmailDetailView
                }
                .keyboardShortcut("r", modifiers: .command)
                
                Button("Forward") {
                    // Will be handled by EmailDetailView
                }
                .keyboardShortcut("f", modifiers: .command)
                
                Divider()
                
                Button("Delete") {
                    // Will be handled by EmailDetailView
                }
                .keyboardShortcut(.delete, modifiers: .command)
            }
        }
    }
}


