import Foundation

struct Draft: Identifiable, Codable {
    let id: String
    let message: DraftMessage
    let threadId: String?
    
    struct DraftMessage: Codable {
        let id: String?
        let threadId: String?
        let raw: String?
        let payload: EmailPayload?
    }
}

struct DraftListResponse: Codable {
    let drafts: [DraftItem]?
    let nextPageToken: String?
    
    struct DraftItem: Codable {
        let id: String
        let message: DraftMessage
        
        struct DraftMessage: Codable {
            let id: String
            let threadId: String?
        }
    }
}

struct Label: Identifiable, Codable {
    let id: String
    let name: String
    let type: String
    let messageListVisibility: String?
    let labelListVisibility: String?
    let color: LabelColor?
    
    struct LabelColor: Codable {
        let textColor: String?
        let backgroundColor: String?
    }
}

struct LabelListResponse: Codable {
    let labels: [Label]?
}

struct Thread: Identifiable {
    let id: String
    let emails: [Email]
    let snippet: String
    let historyId: String?
    
    var subject: String {
        emails.first?.subject ?? ""
    }
    
    var date: Date {
        emails.max(by: { $0.date < $1.date })?.date ?? Date()
    }
    
    var isRead: Bool {
        emails.allSatisfy { $0.isRead }
    }
}

