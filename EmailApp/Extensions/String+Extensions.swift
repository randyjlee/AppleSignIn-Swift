import Foundation

extension String {
    func extractFilename() -> String? {
        // Extract filename from Content-Disposition header
        // Format: attachment; filename="example.pdf"
        if let filenameRange = self.range(of: "filename=") {
            let startIndex = self.index(after: filenameRange.upperBound)
            let remaining = String(self[startIndex...])
            
            if remaining.hasPrefix("\"") {
                // Quoted filename
                let quotedStart = remaining.index(after: remaining.startIndex)
                if let quotedEnd = remaining[quotedStart...].firstIndex(of: "\"") {
                    return String(remaining[quotedStart..<quotedEnd])
                }
            } else {
                // Unquoted filename
                if let spaceIndex = remaining.firstIndex(of: " ") {
                    return String(remaining[..<spaceIndex])
                }
                return remaining.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        return nil
    }
}

