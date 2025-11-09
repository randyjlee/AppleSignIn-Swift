import SwiftUI
import WebKit
import UniformTypeIdentifiers

struct EmailDetailView: View {
    let email: Email
    @ObservedObject var gmailService: GmailService
    @State private var showCompose = false
    @State private var composeMode: ComposeMode = .reply
    @State private var showDeleteAlert = false
    @State private var downloadingAttachments: Set<String> = []
    @State private var showDownloadError = false
    @State private var downloadErrorMessage = ""
    
    enum ComposeMode {
        case reply
        case forward
        case new
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: email.date)
    }
    
    private var senderName: String {
        if let nameRange = email.from.range(of: "<") {
            return String(email.from[..<nameRange.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return email.from
    }
    
    private var senderEmail: String {
        if let emailRange = email.from.range(of: "<") {
            let startIndex = email.from.index(after: emailRange.lowerBound)
            let endIndex = email.from.index(before: email.from.endIndex)
            return String(email.from[startIndex..<endIndex])
        }
        return email.from
    }
    
    private func formatFileSize(_ bytes: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Button(action: {
                    composeMode = .reply
                    showCompose = true
                }) {
                    Label("Reply", systemImage: "arrowshape.turn.up.left")
                }
                .buttonStyle(.bordered)
                
                Button(action: {
                    composeMode = .forward
                    showCompose = true
                }) {
                    Label("Forward", systemImage: "arrowshape.turn.up.right")
                }
                .buttonStyle(.bordered)
                
                Button(action: {
                    showDeleteAlert = true
                }) {
                    Label("Delete", systemImage: "trash")
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await gmailService.markAsRead(messageId: email.id, read: !email.isRead)
                    }
                }) {
                    Label(email.isRead ? "Mark Unread" : "Mark Read", systemImage: email.isRead ? "envelope.badge" : "envelope.open")
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Header
            VStack(alignment: .leading, spacing: 12) {
                Text(email.subject.isEmpty ? "(No Subject)" : email.subject)
                    .font(.system(size: 22, weight: .bold))
                    .textSelection(.enabled)
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top) {
                        Text("From:")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary)
                            .frame(width: 50, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            if !senderName.isEmpty && senderName != senderEmail {
                                Text(senderName)
                                    .font(.system(size: 14))
                                    .textSelection(.enabled)
                            }
                            Text(senderEmail)
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                                .textSelection(.enabled)
                        }
                        Spacer()
                        Text(formattedDate)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    
                    if !email.to.isEmpty {
                        HStack(alignment: .top) {
                            Text("To:")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.secondary)
                                .frame(width: 50, alignment: .leading)
                            Text(email.to.joined(separator: ", "))
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                                .textSelection(.enabled)
                        }
                    }
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Attachments
            if !email.attachments.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Attachments")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    ForEach(email.attachments) { attachment in
                        HStack {
                            Image(systemName: getAttachmentIcon(for: attachment.mimeType))
                                .foregroundColor(.blue)
                                .frame(width: 20)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(attachment.filename)
                                    .font(.system(size: 13))
                                    .lineLimit(1)
                                Text(formatFileSize(attachment.size))
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if downloadingAttachments.contains(attachment.id) {
                                ProgressView()
                                    .scaleEffect(0.7)
                            } else {
                                Button(action: {
                                    downloadAttachment(attachment)
                                }) {
                                    Image(systemName: "arrow.down.circle")
                                        .foregroundColor(.blue)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 6)
                        .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
                        .cornerRadius(6)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 8)
                
                Divider()
            }
            
            // Email Body
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if email.body.contains("<html") || email.body.contains("<HTML") || email.body.contains("<!DOCTYPE") {
                        ImprovedWebView(htmlContent: email.body)
                            .frame(minHeight: 400)
                    } else {
                        // Improved text rendering
                        Text(email.body)
                            .font(.system(size: 14, design: .default))
                            .lineSpacing(4)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                }
            }
        }
        .sheet(isPresented: $showCompose) {
            switch composeMode {
            case .reply:
                ComposeEmailView(gmailService: gmailService, replyToEmail: email)
            case .forward:
                ComposeEmailView(gmailService: gmailService, forwardEmail: email)
            case .new:
                ComposeEmailView(gmailService: gmailService)
            }
        }
        .alert("Delete Email", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                Task {
                    await gmailService.deleteEmail(messageId: email.id)
                }
            }
        } message: {
            Text("Are you sure you want to delete this email?")
        }
        .alert("Download Error", isPresented: $showDownloadError) {
            Button("OK") {
                showDownloadError = false
            }
        } message: {
            Text(downloadErrorMessage)
        }
    }
    
    private func getAttachmentIcon(for mimeType: String) -> String {
        if mimeType.hasPrefix("image/") {
            return "photo"
        } else if mimeType.hasPrefix("video/") {
            return "video"
        } else if mimeType.hasPrefix("audio/") {
            return "music.note"
        } else if mimeType.contains("pdf") {
            return "doc.fill"
        } else if mimeType.contains("word") || mimeType.contains("document") {
            return "doc.text.fill"
        } else if mimeType.contains("spreadsheet") || mimeType.contains("excel") {
            return "tablecells.fill"
        } else if mimeType.contains("presentation") || mimeType.contains("powerpoint") {
            return "doc.on.doc.fill"
        } else if mimeType.contains("zip") || mimeType.contains("archive") {
            return "archivebox.fill"
        } else {
            return "doc"
        }
    }
    
    private func downloadAttachment(_ attachment: Email.EmailAttachment) {
        downloadingAttachments.insert(attachment.id)
        
        Task {
            guard let data = await gmailService.downloadAttachment(messageId: email.id, attachmentId: attachment.id) else {
                await MainActor.run {
                    downloadingAttachments.remove(attachment.id)
                    downloadErrorMessage = gmailService.errorMessage ?? "Failed to download attachment"
                    showDownloadError = true
                }
                return
            }
            
            // Save file
            let savePanel = NSSavePanel()
            savePanel.allowedContentTypes = [UTType(filenameExtension: (attachment.filename as NSString).pathExtension) ?? .data]
            savePanel.nameFieldStringValue = attachment.filename
            
            if savePanel.runModal() == .OK, let url = savePanel.url {
                do {
                    try data.write(to: url)
                    await MainActor.run {
                        downloadingAttachments.remove(attachment.id)
                    }
                } catch {
                    await MainActor.run {
                        downloadingAttachments.remove(attachment.id)
                        downloadErrorMessage = "Failed to save file: \(error.localizedDescription)"
                        showDownloadError = true
                    }
                }
            } else {
                await MainActor.run {
                    downloadingAttachments.remove(attachment.id)
                }
            }
        }
    }
}

struct ImprovedWebView: NSViewRepresentable {
    let htmlContent: String
    
    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.configuration.preferences.setValue(true, forKey: "developerExtrasEnabled")
        
        // Improve HTML rendering
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body {
                    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
                    font-size: 14px;
                    line-height: 1.6;
                    color: #333;
                    padding: 20px;
                    max-width: 800px;
                    margin: 0 auto;
                }
                img {
                    max-width: 100%;
                    height: auto;
                }
                pre {
                    background-color: #f5f5f5;
                    padding: 10px;
                    border-radius: 4px;
                    overflow-x: auto;
                }
                blockquote {
                    border-left: 4px solid #ddd;
                    padding-left: 16px;
                    margin-left: 0;
                    color: #666;
                }
            </style>
        </head>
        <body>
        \(htmlContent)
        </body>
        </html>
        """
        
        webView.loadHTMLString(html, baseURL: nil)
        return webView
    }
    
    func updateNSView(_ nsView: WKWebView, context: Context) {
        // No update needed
    }
}

struct WebView: NSViewRepresentable {
    let htmlContent: String
    
    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.loadHTMLString(htmlContent, baseURL: nil)
        return webView
    }
    
    func updateNSView(_ nsView: WKWebView, context: Context) {
        // No update needed
    }
}


