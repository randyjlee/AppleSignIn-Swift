import SwiftUI
import UniformTypeIdentifiers

struct ComposeEmailView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var gmailService: GmailService
    @EnvironmentObject var signatureManager: EmailSignatureManager
    
    @State private var to: String = ""
    @State private var cc: String = ""
    @State private var bcc: String = ""
    @State private var subject: String = ""
    @State private var body: String = ""
    @State private var isHTML: Bool = false
    @State private var isSending: Bool = false
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    @State private var showCC: Bool = false
    @State private var showBCC: Bool = false
    @State private var attachments: [EmailAttachment] = []
    @State private var showFilePicker: Bool = false
    
    var replyToEmail: Email?
    var forwardEmail: Email?
    
    struct EmailAttachment: Identifiable {
        let id = UUID()
        let name: String
        let data: Data
        let mimeType: String
    }
    
    init(gmailService: GmailService, replyToEmail: Email? = nil, forwardEmail: Email? = nil) {
        self.gmailService = gmailService
        self.replyToEmail = replyToEmail
        self.forwardEmail = forwardEmail
        
        if let reply = replyToEmail {
            let replyTo: String
            if let emailRange = reply.from.range(of: "<") {
                let startIndex = reply.from.index(after: emailRange.lowerBound)
                let endIndex = reply.from.index(before: reply.from.endIndex)
                replyTo = String(reply.from[startIndex..<endIndex])
            } else {
                replyTo = reply.from
            }
            _to = State(initialValue: replyTo)
            _subject = State(initialValue: reply.subject.hasPrefix("Re:") ? reply.subject : "Re: \(reply.subject)")
        } else if let forward = forwardEmail {
            _subject = State(initialValue: forward.subject.hasPrefix("Fwd:") ? forward.subject : "Fwd: \(forward.subject)")
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(replyToEmail != nil ? "Reply" : forwardEmail != nil ? "Forward" : "Compose")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                
                Button("Save Draft") {
                    saveDraft()
                }
                .buttonStyle(.plain)
                .disabled(isSending)
                
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.plain)
                
                Button(action: sendEmail) {
                    if isSending {
                        ProgressView()
                            .scaleEffect(0.7)
                    } else {
                        Text("Send")
                            .fontWeight(.semibold)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isSending || to.isEmpty || subject.isEmpty)
                .padding(.leading, 8)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Form
            ScrollView {
                VStack(spacing: 0) {
                    // To field
                    HStack {
                        Text("To:")
                            .frame(width: 60, alignment: .leading)
                        TextField("Recipient email", text: $to)
                            .textFieldStyle(.plain)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    
                    Divider()
                    
                    // CC field
                    if showCC {
                        HStack {
                            Text("CC:")
                                .frame(width: 60, alignment: .leading)
                            TextField("CC recipients", text: $cc)
                                .textFieldStyle(.plain)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        
                        Divider()
                    }
                    
                    // BCC field
                    if showBCC {
                        HStack {
                            Text("BCC:")
                                .frame(width: 60, alignment: .leading)
                            TextField("BCC recipients", text: $bcc)
                                .textFieldStyle(.plain)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        
                        Divider()
                    }
                    
                    // CC/BCC toggle buttons
                    HStack {
                        Button(action: { showCC.toggle() }) {
                            Text("CC")
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(showCC ? .blue : .secondary)
                        
                        Button(action: { showBCC.toggle() }) {
                            Text("BCC")
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(showBCC ? .blue : .secondary)
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 4)
                    
                    Divider()
                    
                    // Subject field
                    HStack {
                        Text("Subject:")
                            .frame(width: 60, alignment: .leading)
                        TextField("Subject", text: $subject)
                            .textFieldStyle(.plain)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    
                    Divider()
                    
                    // Attachments
                    if !attachments.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(attachments) { attachment in
                                HStack {
                                    Image(systemName: "paperclip")
                                        .foregroundColor(.secondary)
                                    Text(attachment.name)
                                        .font(.system(size: 12))
                                    Spacer()
                                    Button(action: {
                                        attachments.removeAll { $0.id == attachment.id }
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.secondary)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 4)
                            }
                        }
                        .padding(.vertical, 4)
                        
                        Divider()
                    }
                    
                    // Attachment button
                    HStack {
                        Button(action: {
                            showFilePicker = true
                        }) {
                            Label("Attach", systemImage: "paperclip")
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 4)
                    
                    Divider()
                    
                    // Body field
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Body:")
                                .frame(width: 60, alignment: .leading)
                            Spacer()
                            Toggle("HTML", isOn: $isHTML)
                                .toggleStyle(.switch)
                                .controlSize(.small)
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        TextEditor(text: $body)
                            .font(.system(size: 13))
                            .frame(minHeight: 300)
                    }
                    .padding(.bottom)
                }
            }
        }
        .frame(width: 700, height: 600)
        .onAppear {
            // Add signature if composing new email
            if replyToEmail == nil && forwardEmail == nil && !signatureManager.signature.isEmpty {
                if body.isEmpty {
                    body = signatureManager.signature
                } else if !body.contains(signatureManager.signature) {
                    body += "\n\n\(signatureManager.signature)"
                }
            }
        }
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.item],
            allowsMultipleSelection: true
        ) { result in
            handleFileSelection(result: result)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") {
                showError = false
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func handleFileSelection(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            for url in urls {
                if url.startAccessingSecurityScopedResource() {
                    defer { url.stopAccessingSecurityScopedResource() }
                    
                    if let data = try? Data(contentsOf: url),
                       let mimeType = getMimeType(for: url) {
                        let fileName = url.lastPathComponent
                        attachments.append(EmailAttachment(name: fileName, data: data, mimeType: mimeType))
                    }
                }
            }
        case .failure(let error):
            errorMessage = "Failed to load file: \(error.localizedDescription)"
            showError = true
        }
    }
    
    private func getMimeType(for url: URL) -> String? {
        if let uti = UTType(filenameExtension: url.pathExtension) {
            return uti.preferredMIMEType
        }
        return "application/octet-stream"
    }
    
    private func saveDraft() {
        guard !to.isEmpty || !subject.isEmpty || !body.isEmpty else { return }
        
        Task {
            let draftId = await gmailService.saveDraft(
                to: to,
                cc: cc,
                bcc: bcc,
                subject: subject,
                body: body,
                attachments: attachments,
                isHTML: isHTML,
                threadId: replyToEmail?.threadId
            )
            
            await MainActor.run {
                if draftId != nil {
                    // Show success feedback
                    print("Draft saved successfully")
                } else {
                    errorMessage = gmailService.errorMessage ?? "Failed to save draft"
                    showError = true
                }
            }
        }
    }
    
    private func sendEmail() {
        guard !to.isEmpty, !subject.isEmpty else { return }
        
        isSending = true
        
        Task {
            let success: Bool
            
            if let reply = replyToEmail {
                success = await gmailService.replyToEmail(
                    email: reply,
                    to: to,
                    cc: cc,
                    bcc: bcc,
                    body: body,
                    attachments: attachments,
                    isHTML: isHTML
                )
            } else if let forward = forwardEmail {
                success = await gmailService.forwardEmail(
                    email: forward,
                    to: to,
                    cc: cc,
                    bcc: bcc,
                    body: body,
                    attachments: attachments,
                    isHTML: isHTML
                )
            } else {
                success = await gmailService.sendEmail(
                    to: to,
                    cc: cc,
                    bcc: bcc,
                    subject: subject,
                    body: body,
                    attachments: attachments,
                    isHTML: isHTML
                )
            }
            
            await MainActor.run {
                isSending = false
                if success {
                    dismiss()
                } else {
                    errorMessage = gmailService.errorMessage ?? "Failed to send email"
                    showError = true
                }
            }
        }
    }
}

