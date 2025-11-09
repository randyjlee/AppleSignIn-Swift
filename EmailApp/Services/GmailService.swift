import Foundation
import Combine

class GmailService: ObservableObject {
    @Published var emails: [Email] = []
    @Published var drafts: [Draft] = []
    @Published var threads: [Thread] = []
    @Published var labels: [Label] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let baseURL = "https://gmail.googleapis.com/gmail/v1"
    private var accessToken: String?
    
    func setAccessToken(_ token: String) {
        self.accessToken = token
    }
    
    func fetchEmails(maxResults: Int = 50) async {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        // First, get the list of message IDs
        guard let listURL = URL(string: "\(baseURL)/users/me/messages?maxResults=\(maxResults)") else {
            await MainActor.run {
                isLoading = false
                errorMessage = "Invalid URL"
            }
            return
        }
        
        var request = URLRequest(url: listURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NSError(domain: "GmailService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
            }
            
            guard httpResponse.statusCode == 200 else {
                // Handle 401 Unauthorized - token might be expired
                if httpResponse.statusCode == 401 {
                    throw NSError(domain: "GmailService", code: 401, userInfo: [NSLocalizedDescriptionKey: "Authentication expired. Please sign in again."])
                }
                let errorData = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw NSError(domain: "GmailService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorData])
            }
            
            let listResponse = try JSONDecoder().decode(EmailListResponse.self, from: data)
            
            guard let messages = listResponse.messages else {
                await MainActor.run {
                    emails = []
                    isLoading = false
                }
                return
            }
            
            // Fetch details for each email
            var fetchedEmails: [Email] = []
            for message in messages {
                if let email = await fetchEmailDetail(messageId: message.id) {
                    fetchedEmails.append(email)
                }
            }
            
            await MainActor.run {
                emails = fetchedEmails
                isLoading = false
            }
            
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = error.localizedDescription
            }
        }
    }
    
    private func fetchEmailDetail(messageId: String) async -> Email? {
        guard let accessToken = accessToken else { return nil }
        
        guard let detailURL = URL(string: "\(baseURL)/users/me/messages/\(messageId)") else {
            return nil
        }
        
        var request = URLRequest(url: detailURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return nil
            }
            
            let detailResponse = try JSONDecoder().decode(EmailDetailResponse.self, from: data)
            
            // Extract "To" addresses
            let toHeader = detailResponse.payload.headers.first(where: { $0.name.lowercased() == "to" })?.value ?? ""
            let toAddresses = toHeader.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            
            // Extract attachments
            var attachments: [Email.EmailAttachment] = []
            func extractAttachments(from parts: [EmailPart]?) {
                guard let parts = parts else { return }
                for part in parts {
                    if let attachmentId = part.attachmentId,
                       let filename = part.filename ?? part.headers?.first(where: { $0.name.lowercased() == "content-disposition" })?.value.extractFilename() {
                        attachments.append(Email.EmailAttachment(
                            id: attachmentId,
                            filename: filename,
                            mimeType: part.mimeType,
                            size: part.body.size
                        ))
                    }
                    // Check nested parts
                    extractAttachments(from: part.parts)
                }
            }
            extractAttachments(from: detailResponse.payload.parts)
            
            return Email(
                id: detailResponse.id,
                threadId: detailResponse.threadId,
                snippet: detailResponse.snippet,
                subject: detailResponse.subject,
                from: detailResponse.from,
                to: toAddresses,
                date: detailResponse.date,
                body: detailResponse.body,
                isRead: detailResponse.isRead,
                attachments: attachments
            )
            
        } catch {
            print("Error fetching email detail: \(error)")
            return nil
        }
    }
    
    func sendEmail(
        to: String,
        cc: String = "",
        bcc: String = "",
        subject: String,
        body: String,
        attachments: [ComposeEmailView.EmailAttachment] = [],
        isHTML: Bool = false
    ) async -> Bool {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return false
        }
        
        // Build email message
        if attachments.isEmpty {
            return await sendSimpleEmail(
                to: to,
                cc: cc,
                bcc: bcc,
                subject: subject,
                body: body,
                isHTML: isHTML,
                accessToken: accessToken
            )
        } else {
            return await sendEmailWithAttachments(
                to: to,
                cc: cc,
                bcc: bcc,
                subject: subject,
                body: body,
                attachments: attachments,
                isHTML: isHTML,
                accessToken: accessToken
            )
        }
    }
    
    private func sendSimpleEmail(
        to: String,
        cc: String,
        bcc: String,
        subject: String,
        body: String,
        isHTML: Bool,
        accessToken: String
    ) async -> Bool {
        // Create email message in RFC 2822 format
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        let dateString = dateFormatter.string(from: Date())
        
        var headers = ["To: \(to)"]
        if !cc.isEmpty {
            headers.append("Cc: \(cc)")
        }
        if !bcc.isEmpty {
            headers.append("Bcc: \(bcc)")
        }
        headers.append("Subject: \(subject)")
        headers.append("Date: \(dateString)")
        
        let mimeType = isHTML ? "text/html" : "text/plain"
        let emailContent = """
        \(headers.joined(separator: "\n"))
        Content-Type: \(mimeType); charset=UTF-8
        
        \(body)
        """
        
        // Base64 encode the email
        guard let emailData = emailContent.data(using: .utf8) else {
            await MainActor.run {
                errorMessage = "Failed to encode email"
            }
            return false
        }
        
        let base64Email = emailData.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        
        return await sendRawEmail(base64Email: base64Email, accessToken: accessToken)
    }
    
    private func sendEmailWithAttachments(
        to: String,
        cc: String,
        bcc: String,
        subject: String,
        body: String,
        attachments: [ComposeEmailView.EmailAttachment],
        isHTML: Bool,
        accessToken: String
    ) async -> Bool {
        // For emails with attachments, we need to use multipart/mixed format
        let boundary = "----=_Part_\(UUID().uuidString.replacingOccurrences(of: "-", with: ""))"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        let dateString = dateFormatter.string(from: Date())
        
        var headers = ["To: \(to)"]
        if !cc.isEmpty {
            headers.append("Cc: \(cc)")
        }
        if !bcc.isEmpty {
            headers.append("Bcc: \(bcc)")
        }
        headers.append("Subject: \(subject)")
        headers.append("Date: \(dateString)")
        headers.append("MIME-Version: 1.0")
        headers.append("Content-Type: multipart/mixed; boundary=\"\(boundary)\"")
        
        var emailParts: [String] = []
        
        // Body part
        let bodyMimeType = isHTML ? "text/html" : "text/plain"
        emailParts.append("--\(boundary)")
        emailParts.append("Content-Type: \(bodyMimeType); charset=UTF-8")
        emailParts.append("Content-Transfer-Encoding: 7bit")
        emailParts.append("")
        emailParts.append(body)
        
        // Attachment parts
        for attachment in attachments {
            emailParts.append("--\(boundary)")
            emailParts.append("Content-Type: \(attachment.mimeType); name=\"\(attachment.name)\"")
            emailParts.append("Content-Disposition: attachment; filename=\"\(attachment.name)\"")
            emailParts.append("Content-Transfer-Encoding: base64")
            emailParts.append("")
            emailParts.append(attachment.data.base64EncodedString())
        }
        
        emailParts.append("--\(boundary)--")
        
        let emailContent = """
        \(headers.joined(separator: "\n"))
        
        \(emailParts.joined(separator: "\n"))
        """
        
        guard let emailData = emailContent.data(using: .utf8) else {
            await MainActor.run {
                errorMessage = "Failed to encode email"
            }
            return false
        }
        
        let base64Email = emailData.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        
        return await sendRawEmail(base64Email: base64Email, accessToken: accessToken)
    }
    
    private func sendRawEmail(base64Email: String, accessToken: String) async -> Bool {
        guard let sendURL = URL(string: "\(baseURL)/users/me/messages/send") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return false
        }
        
        var request = URLRequest(url: sendURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
        let requestBody: [String: Any] = [
            "raw": base64Email
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return false
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to send email (Status: \(httpResponse.statusCode))"
                    }
                }
                return false
            }
            
            return true
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    func replyToEmail(
        email: Email,
        to: String = "",
        cc: String = "",
        bcc: String = "",
        body: String,
        attachments: [ComposeEmailView.EmailAttachment] = [],
        isHTML: Bool = false
    ) async -> Bool {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return false
        }
        
        // Extract original sender email
        let replyTo: String
        if to.isEmpty {
            if let emailRange = email.from.range(of: "<") {
                let startIndex = email.from.index(after: emailRange.lowerBound)
                let endIndex = email.from.index(before: email.from.endIndex)
                replyTo = String(email.from[startIndex..<endIndex])
            } else {
                replyTo = email.from
            }
        } else {
            replyTo = to
        }
        
        // Create reply subject
        let replySubject = email.subject.hasPrefix("Re:") ? email.subject : "Re: \(email.subject)"
        
        return await sendEmail(
            to: replyTo,
            cc: cc,
            bcc: bcc,
            subject: replySubject,
            body: body,
            attachments: attachments,
            isHTML: isHTML
        )
    }
    
    func forwardEmail(
        email: Email,
        to: String,
        cc: String = "",
        bcc: String = "",
        body: String,
        attachments: [ComposeEmailView.EmailAttachment] = [],
        isHTML: Bool = false
    ) async -> Bool {
        let forwardSubject = email.subject.hasPrefix("Fwd:") ? email.subject : "Fwd: \(email.subject)"
        
        // Include original email in body
        let forwardedBody = """
        \(body)
        
        ---------- Forwarded message ----------
        From: \(email.from)
        Date: \(email.date)
        Subject: \(email.subject)
        To: \(email.to.joined(separator: ", "))
        
        \(email.body)
        """
        
        return await sendEmail(
            to: to,
            cc: cc,
            bcc: bcc,
            subject: forwardSubject,
            body: forwardedBody,
            attachments: attachments,
            isHTML: isHTML
        )
    }
    
    func deleteEmail(messageId: String) async -> Bool {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return false
        }
        
        guard let deleteURL = URL(string: "\(baseURL)/users/me/messages/\(messageId)") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return false
        }
        
        var request = URLRequest(url: deleteURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "DELETE"
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return false
            }
            
            guard httpResponse.statusCode == 204 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to delete email (Status: \(httpResponse.statusCode))"
                    }
                }
                return false
            }
            
            // Remove from local list
            await MainActor.run {
                emails.removeAll { $0.id == messageId }
            }
            
            return true
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    func markAsRead(messageId: String, read: Bool) async -> Bool {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return false
        }
        
        guard let modifyURL = URL(string: "\(baseURL)/users/me/messages/\(messageId)/modify") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return false
        }
        
        var request = URLRequest(url: modifyURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
        let requestBody: [String: Any] = [
            "removeLabelIds": read ? ["UNREAD"] : [],
            "addLabelIds": read ? [] : ["UNREAD"]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return false
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to update email (Status: \(httpResponse.statusCode))"
                    }
                }
                return false
            }
            
            // Update local email
            await MainActor.run {
                if let index = emails.firstIndex(where: { $0.id == messageId }) {
                    var updatedEmail = emails[index]
                    emails[index] = Email(
                        id: updatedEmail.id,
                        threadId: updatedEmail.threadId,
                        snippet: updatedEmail.snippet,
                        subject: updatedEmail.subject,
                        from: updatedEmail.from,
                        to: updatedEmail.to,
                        date: updatedEmail.date,
                        body: updatedEmail.body,
                        isRead: read
                    )
                }
            }
            
            return true
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    // MARK: - Drafts
    
    func saveDraft(
        to: String,
        cc: String = "",
        bcc: String = "",
        subject: String,
        body: String,
        attachments: [ComposeEmailView.EmailAttachment] = [],
        isHTML: Bool = false,
        threadId: String? = nil
    ) async -> String? {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return nil
        }
        
        // Build email message (same as sendEmail)
        let base64Email: String
        if attachments.isEmpty {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
            let dateString = dateFormatter.string(from: Date())
            
            var headers = ["To: \(to)"]
            if !cc.isEmpty {
                headers.append("Cc: \(cc)")
            }
            if !bcc.isEmpty {
                headers.append("Bcc: \(bcc)")
            }
            headers.append("Subject: \(subject)")
            headers.append("Date: \(dateString)")
            
            let mimeType = isHTML ? "text/html" : "text/plain"
            let emailContent = """
            \(headers.joined(separator: "\n"))
            Content-Type: \(mimeType); charset=UTF-8
            
            \(body)
            """
            
            guard let emailData = emailContent.data(using: .utf8) else {
                await MainActor.run {
                    errorMessage = "Failed to encode email"
                }
                return nil
            }
            
            base64Email = emailData.base64EncodedString()
                .replacingOccurrences(of: "+", with: "-")
                .replacingOccurrences(of: "/", with: "_")
                .replacingOccurrences(of: "=", with: "")
        } else {
            // Handle attachments (simplified for drafts)
            await MainActor.run {
                errorMessage = "Drafts with attachments not yet fully supported"
            }
            return nil
        }
        
        guard let draftURL = URL(string: "\(baseURL)/users/me/drafts") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return nil
        }
        
        var requestBody: [String: Any] = [
            "message": [
                "raw": base64Email
            ]
        ]
        
        if let threadId = threadId {
            requestBody["message"] = [
                "raw": base64Email,
                "threadId": threadId
            ]
        }
        
        var request = URLRequest(url: draftURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return nil
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to save draft (Status: \(httpResponse.statusCode))"
                    }
                }
                return nil
            }
            
            let draft = try JSONDecoder().decode(Draft.self, from: data)
            await MainActor.run {
                drafts.append(draft)
            }
            
            return draft.id
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return nil
        }
    }
    
    func fetchDrafts() async {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return
        }
        
        guard let draftsURL = URL(string: "\(baseURL)/users/me/drafts") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return
        }
        
        var request = URLRequest(url: draftsURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return
            }
            
            let listResponse = try JSONDecoder().decode(DraftListResponse.self, from: data)
            
            // Fetch full draft details
            var fetchedDrafts: [Draft] = []
            if let draftItems = listResponse.drafts {
                for item in draftItems {
                    if let draft = await fetchDraftDetail(draftId: item.id) {
                        fetchedDrafts.append(draft)
                    }
                }
            }
            
            await MainActor.run {
                drafts = fetchedDrafts
            }
        } catch {
            print("Error fetching drafts: \(error)")
        }
    }
    
    private func fetchDraftDetail(draftId: String) async -> Draft? {
        guard let accessToken = accessToken else { return nil }
        
        guard let draftURL = URL(string: "\(baseURL)/users/me/drafts/\(draftId)") else {
            return nil
        }
        
        var request = URLRequest(url: draftURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return nil
            }
            
            return try JSONDecoder().decode(Draft.self, from: data)
        } catch {
            print("Error fetching draft detail: \(error)")
            return nil
        }
    }
    
    func deleteDraft(draftId: String) async -> Bool {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return false
        }
        
        guard let deleteURL = URL(string: "\(baseURL)/users/me/drafts/\(draftId)") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return false
        }
        
        var request = URLRequest(url: deleteURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "DELETE"
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return false
            }
            
            guard httpResponse.statusCode == 204 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to delete draft (Status: \(httpResponse.statusCode))"
                    }
                }
                return false
            }
            
            await MainActor.run {
                drafts.removeAll { $0.id == draftId }
            }
            
            return true
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    // MARK: - Threads
    
    func fetchThreads(maxResults: Int = 50) async {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return
        }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        guard let threadsURL = URL(string: "\(baseURL)/users/me/threads?maxResults=\(maxResults)") else {
            await MainActor.run {
                isLoading = false
                errorMessage = "Invalid URL"
            }
            return
        }
        
        var request = URLRequest(url: threadsURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NSError(domain: "GmailService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
            }
            
            guard httpResponse.statusCode == 200 else {
                let errorData = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw NSError(domain: "GmailService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorData])
            }
            
            struct ThreadListResponse: Codable {
                let threads: [ThreadItem]?
                
                struct ThreadItem: Codable {
                    let id: String
                    let snippet: String?
                    let historyId: String?
                }
            }
            
            let listResponse = try JSONDecoder().decode(ThreadListResponse.self, from: data)
            
            guard let threadItems = listResponse.threads else {
                await MainActor.run {
                    threads = []
                    isLoading = false
                }
                return
            }
            
            var fetchedThreads: [Thread] = []
            for threadItem in threadItems {
                if let thread = await fetchThreadDetail(threadId: threadItem.id) {
                    fetchedThreads.append(thread)
                }
            }
            
            await MainActor.run {
                threads = fetchedThreads
                isLoading = false
            }
            
        } catch {
            await MainActor.run {
                isLoading = false
                errorMessage = error.localizedDescription
            }
        }
    }
    
    private func fetchThreadDetail(threadId: String) async -> Thread? {
        guard let accessToken = accessToken else { return nil }
        
        guard let threadURL = URL(string: "\(baseURL)/users/me/threads/\(threadId)") else {
            return nil
        }
        
        var request = URLRequest(url: threadURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return nil
            }
            
            struct ThreadDetailResponse: Codable {
                let id: String
                let messages: [EmailDetailResponse]
                let historyId: String?
            }
            
            let detailResponse = try JSONDecoder().decode(ThreadDetailResponse.self, from: data)
            
            var threadEmails: [Email] = []
            for message in detailResponse.messages {
                let toHeader = message.payload.headers.first(where: { $0.name.lowercased() == "to" })?.value ?? ""
                let toAddresses = toHeader.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                
                let email = Email(
                    id: message.id,
                    threadId: message.threadId,
                    snippet: message.snippet,
                    subject: message.subject,
                    from: message.from,
                    to: toAddresses,
                    date: message.date,
                    body: message.body,
                    isRead: message.isRead,
                    attachments: []
                )
                threadEmails.append(email)
            }
            
            return Thread(
                id: detailResponse.id,
                emails: threadEmails,
                snippet: detailResponse.messages.first?.snippet ?? "",
                historyId: detailResponse.historyId
            )
        } catch {
            print("Error fetching thread detail: \(error)")
            return nil
        }
    }
    
    // MARK: - Labels
    
    func fetchLabels() async {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return
        }
        
        guard let labelsURL = URL(string: "\(baseURL)/users/me/labels") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return
        }
        
        var request = URLRequest(url: labelsURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return
            }
            
            let listResponse = try JSONDecoder().decode(LabelListResponse.self, from: data)
            
            await MainActor.run {
                labels = listResponse.labels ?? []
            }
        } catch {
            print("Error fetching labels: \(error)")
        }
    }
    
    func addLabelToEmail(messageId: String, labelId: String) async -> Bool {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return false
        }
        
        guard let modifyURL = URL(string: "\(baseURL)/users/me/messages/\(messageId)/modify") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return false
        }
        
        var request = URLRequest(url: modifyURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
        let requestBody: [String: Any] = [
            "addLabelIds": [labelId]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return false
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to add label (Status: \(httpResponse.statusCode))"
                    }
                }
                return false
            }
            
            return true
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    func removeLabelFromEmail(messageId: String, labelId: String) async -> Bool {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return false
        }
        
        guard let modifyURL = URL(string: "\(baseURL)/users/me/messages/\(messageId)/modify") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return false
        }
        
        var request = URLRequest(url: modifyURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        
        let requestBody: [String: Any] = [
            "removeLabelIds": [labelId]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return false
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to remove label (Status: \(httpResponse.statusCode))"
                    }
                }
                return false
            }
            
            return true
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    // MARK: - Attachments
    
    func downloadAttachment(messageId: String, attachmentId: String) async -> Data? {
        guard let accessToken = accessToken else {
            await MainActor.run {
                errorMessage = "Not authenticated"
            }
            return nil
        }
        
        guard let attachmentURL = URL(string: "\(baseURL)/users/me/messages/\(messageId)/attachments/\(attachmentId)") else {
            await MainActor.run {
                errorMessage = "Invalid URL"
            }
            return nil
        }
        
        var request = URLRequest(url: attachmentURL)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run {
                    errorMessage = "Invalid response"
                }
                return nil
            }
            
            guard httpResponse.statusCode == 200 else {
                await MainActor.run {
                    if httpResponse.statusCode == 401 {
                        errorMessage = "Authentication expired. Please sign in again."
                    } else {
                        errorMessage = "Failed to download attachment (Status: \(httpResponse.statusCode))"
                    }
                }
                return nil
            }
            
            struct AttachmentResponse: Codable {
                let size: Int
                let data: String
            }
            
            let attachmentResponse = try JSONDecoder().decode(AttachmentResponse.self, from: data)
            
            // Decode base64 data
            guard let attachmentData = Data(base64Encoded: attachmentResponse.data, options: .ignoreUnknownCharacters) else {
                await MainActor.run {
                    errorMessage = "Failed to decode attachment data"
                }
                return nil
            }
            
            return attachmentData
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
            return nil
        }
    }
}


