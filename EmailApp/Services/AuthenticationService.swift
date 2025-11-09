import Foundation
import GoogleSignIn
import Combine
import AppKit

class AuthenticationService: ObservableObject {
    @Published var isSignedIn = false
    @Published var currentUser: GIDGoogleUser?
    @Published var accessToken: String?
    
    private let clientID: String
    
    init() {
        // You'll need to replace this with your actual Google Client ID
        // Get it from https://console.cloud.google.com/
        var foundClientID = "YOUR_GOOGLE_CLIENT_ID_HERE"
        
        // Configure Google Sign-In
        if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
           let plist = NSDictionary(contentsOfFile: path),
           let clientId = plist["CLIENT_ID"] as? String {
            foundClientID = clientId
        } else {
            print("Warning: GoogleService-Info.plist not found or CLIENT_ID missing")
            print("Please create GoogleService-Info.plist with your CLIENT_ID")
        }
        
        self.clientID = foundClientID
        
        // Configure Google Sign-In with Gmail scopes
        let config = GIDConfiguration(clientID: clientID)
        config.scopes = [
            "https://www.googleapis.com/auth/gmail.readonly",
            "https://www.googleapis.com/auth/gmail.send",
            "https://www.googleapis.com/auth/gmail.modify"
        ]
        GIDSignIn.sharedInstance.configuration = config
        
        // Check if user is already signed in
        GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
            DispatchQueue.main.async {
                if let user = user {
                    self?.handleSignIn(user: user)
                }
            }
        }
    }
    
    func signIn() {
        guard let window = NSApplication.shared.windows.first else {
            print("Error: No window available")
            return
        }
        
        GIDSignIn.sharedInstance.signIn(withPresenting: window) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Sign in error: \(error.localizedDescription)")
                    return
                }
                
                guard let user = result?.user else {
                    print("Error: No user returned")
                    return
                }
                
                self?.handleSignIn(user: user)
            }
        }
    }
    
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        DispatchQueue.main.async {
            self.isSignedIn = false
            self.currentUser = nil
            self.accessToken = nil
        }
    }
    
    private func handleSignIn(user: GIDGoogleUser) {
        currentUser = user
        accessToken = user.accessToken.tokenString
        isSignedIn = true
    }
    
    func getAccessToken() -> String? {
        // Refresh token if needed
        if let user = currentUser {
            user.refreshTokensIfNeeded { [weak self] user, error in
                if let user = user {
                    DispatchQueue.main.async {
                        self?.currentUser = user
                        self?.accessToken = user.accessToken.tokenString
                    }
                }
            }
        }
        return currentUser?.accessToken.tokenString
    }
    
    func refreshTokenIfNeeded(completion: @escaping (String?) -> Void) {
        guard let user = currentUser else {
            completion(nil)
            return
        }
        
        user.refreshTokensIfNeeded { [weak self] user, error in
            DispatchQueue.main.async {
                if let user = user {
                    self?.currentUser = user
                    self?.accessToken = user.accessToken.tokenString
                    completion(user.accessToken.tokenString)
                } else {
                    completion(nil)
                }
            }
        }
    }
}

