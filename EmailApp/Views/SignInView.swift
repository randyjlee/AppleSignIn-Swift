import SwiftUI

struct SignInView: View {
    @EnvironmentObject var authService: AuthenticationService
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "envelope.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            Text("Email Client")
                .font(.system(size: 36, weight: .bold))
            
            Text("Sign in with your Google account to access Gmail")
                .font(.system(size: 16))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                authService.signIn()
            }) {
                HStack {
                    Image(systemName: "person.circle.fill")
                    Text("Sign in with Google")
                        .font(.system(size: 16, weight: .semibold))
                }
                .frame(width: 250, height: 50)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .buttonStyle(.plain)
            .padding(.top, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.windowBackgroundColor))
    }
}


