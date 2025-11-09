import SwiftUI
import Combine

class EmailSignatureManager: ObservableObject {
    @Published var signature: String = ""
    
    private let signatureKey = "emailSignature"
    
    init() {
        loadSignature()
    }
    
    func loadSignature() {
        signature = UserDefaults.standard.string(forKey: signatureKey) ?? ""
    }
    
    func saveSignature(_ newSignature: String) {
        signature = newSignature
        UserDefaults.standard.set(newSignature, forKey: signatureKey)
    }
}

struct SignatureSettingsView: View {
    @ObservedObject var signatureManager: EmailSignatureManager
    @Environment(\.dismiss) var dismiss
    
    @State private var signatureText: String = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Email Signature")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Button("Done") {
                    signatureManager.saveSignature(signatureText)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Signature editor
            VStack(alignment: .leading, spacing: 8) {
                Text("Your signature will be automatically added to all outgoing emails.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                    .padding(.top, 8)
                
                TextEditor(text: $signatureText)
                    .font(.system(size: 13))
                    .frame(minHeight: 200)
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .frame(width: 500, height: 400)
        .onAppear {
            signatureText = signatureManager.signature
        }
    }
}

