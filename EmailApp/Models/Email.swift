import Foundation

struct Email: Identifiable, Codable {
    let id: String
    let threadId: String
    let snippet: String
    let subject: String
    let from: String
    let to: [String]
    let date: Date
    let body: String
    let isRead: Bool
    let attachments: [EmailAttachment]
    
    struct EmailAttachment: Identifiable, Codable {
        let id: String
        let filename: String
        let mimeType: String
        let size: Int
    }
    
    init(id: String, threadId: String, snippet: String, subject: String, from: String, to: [String], date: Date, body: String, isRead: Bool = false, attachments: [EmailAttachment] = []) {
        self.id = id
        self.threadId = threadId
        self.snippet = snippet
        self.subject = subject
        self.from = from
        self.to = to
        self.date = date
        self.body = body
        self.isRead = isRead
        self.attachments = attachments
    }
}

struct EmailListResponse: Codable {
    let messages: [EmailMessage]?
    let nextPageToken: String?
}

struct EmailMessage: Codable {
    let id: String
    let threadId: String
}

struct EmailDetailResponse: Codable {
    let id: String
    let threadId: String
    let snippet: String
    let payload: EmailPayload
    let internalDate: String
    let labelIds: [String]?
    
    var subject: String {
        payload.headers.first(where: { $0.name.lowercased() == "subject" })?.value ?? "(No Subject)"
    }
    
    var from: String {
        payload.headers.first(where: { $0.name.lowercased() == "from" })?.value ?? "Unknown"
    }
    
    var isRead: Bool {
        guard let labelIds = labelIds else { return true }
        return !labelIds.contains("UNREAD")
    }
    
    var date: Date {
        if let dateString = payload.headers.first(where: { $0.name.lowercased() == "date" })?.value {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "EEE, d MMM yyyy HH:mm:ss Z"
            if let parsedDate = formatter.date(from: dateString) {
                return parsedDate
            }
        }
        // Fallback to internalDate (milliseconds since epoch)
        if let timestamp = Double(internalDate) {
            return Date(timeIntervalSince1970: timestamp / 1000.0)
        }
        return Date()
    }
    
    var body: String {
        // Helper function to extract body from parts recursively
        func extractBody(from parts: [EmailPart]?) -> String? {
            guard let parts = parts else { return nil }
            
            // Look for HTML first
            for part in parts {
                if part.mimeType == "text/html", let data = part.body.data {
                    if let decodedData = Data(base64Encoded: data, options: .ignoreUnknownCharacters),
                       let htmlString = String(data: decodedData, encoding: .utf8) {
                        return htmlString
                    }
                }
                // Check nested parts
                if let nestedBody = extractBody(from: part.parts) {
                    return nestedBody
                }
            }
            
            // Then look for plain text
            for part in parts {
                if part.mimeType == "text/plain", let data = part.body.data {
                    if let decodedData = Data(base64Encoded: data, options: .ignoreUnknownCharacters),
                       let textString = String(data: decodedData, encoding: .utf8) {
                        return textString
                    }
                }
                // Check nested parts
                if let nestedBody = extractBody(from: part.parts) {
                    return nestedBody
                }
            }
            
            return nil
        }
        
        // Try to extract from parts first
        if let extractedBody = extractBody(from: payload.parts) {
            return extractedBody
        }
        
        // Fallback to direct body data
        if let bodyData = payload.body.data,
           let decodedData = Data(base64Encoded: bodyData, options: .ignoreUnknownCharacters),
           let textString = String(data: decodedData, encoding: .utf8) {
            return textString
        }
        
        // Final fallback to snippet
        return snippet
    }
}

struct EmailPayload: Codable {
    let headers: [EmailHeader]
    let body: EmailBody
    let parts: [EmailPart]?
}

struct EmailHeader: Codable {
    let name: String
    let value: String
}

struct EmailPart: Codable {
    let mimeType: String
    let body: EmailBody
    let parts: [EmailPart]?
    let filename: String?
    let headers: [EmailHeader]?
    
    var attachmentId: String? {
        return body.attachmentId
    }
}

struct EmailBody: Codable {
    let data: String?
    let size: Int
    let attachmentId: String?
    
    enum CodingKeys: String, CodingKey {
        case data
        case size
        case attachmentId
    }
}

