import SwiftUI

struct EmailListView: View {
    @EnvironmentObject var authService: AuthenticationService
    @EnvironmentObject var signatureManager: EmailSignatureManager
    @ObservedObject var gmailService: GmailService
    @State private var selectedEmail: Email?
    @State private var searchText = ""
    @State private var sortOption: SortOption = .dateDescending
    @State private var showCompose = false
    @State private var showSignatureSettings = false
    
    enum SortOption: String, CaseIterable {
        case dateDescending = "Newest First"
        case dateAscending = "Oldest First"
        case subjectAscending = "Subject A-Z"
        case subjectDescending = "Subject Z-A"
    }
    
    var filteredAndSortedEmails: [Email] {
        var emails = gmailService.emails
        
        // Filter by search text
        if !searchText.isEmpty {
            emails = emails.filter { email in
                email.subject.localizedCaseInsensitiveContains(searchText) ||
                email.from.localizedCaseInsensitiveContains(searchText) ||
                email.snippet.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Sort emails
        switch sortOption {
        case .dateDescending:
            emails.sort { $0.date > $1.date }
        case .dateAscending:
            emails.sort { $0.date < $1.date }
        case .subjectAscending:
            emails.sort { $0.subject.localizedCaseInsensitiveCompare($1.subject) == .orderedAscending }
        case .subjectDescending:
            emails.sort { $0.subject.localizedCaseInsensitiveCompare($1.subject) == .orderedDescending }
        }
        
        return emails
    }
    
    var body: some View {
        HSplitView {
            // Email List
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 0) {
                    HStack {
                        Text("Inbox")
                            .font(.system(size: 20, weight: .bold))
                        if !gmailService.emails.isEmpty {
                            Text("(\(gmailService.emails.count))")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        
                        Button(action: {
                            showCompose = true
                        }) {
                            Label("Compose", systemImage: "square.and.pencil")
                        }
                        .buttonStyle(.borderedProminent)
                        
                        Menu {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Button(action: {
                                    sortOption = option
                                }) {
                                    HStack {
                                        Text(option.rawValue)
                                        if sortOption == option {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                        }
                        .buttonStyle(.plain)
                        
                        Button(action: {
                            Task {
                                await gmailService.fetchEmails()
                            }
                        }) {
                            Image(systemName: "arrow.clockwise")
                        }
                        .buttonStyle(.plain)
                        .disabled(gmailService.isLoading)
                        .help("Refresh")
                        
                        Menu {
                            Button(action: {
                                showSignatureSettings = true
                            }) {
                                Label("Email Signature", systemImage: "signature")
                            }
                            
                            Divider()
                            
                            Button(action: {
                                authService.signOut()
                            }) {
                                Label("Sign Out", systemImage: "person.circle.fill")
                            }
                        } label: {
                            Image(systemName: "person.circle.fill")
                        }
                        .buttonStyle(.plain)
                        .help("Settings")
                    }
                    .padding()
                    
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search emails...", text: $searchText)
                            .textFieldStyle(.plain)
                        if !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
                .background(Color(NSColor.controlBackgroundColor))
                
                Divider()
                
                // Email List
                if gmailService.isLoading && gmailService.emails.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if filteredAndSortedEmails.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: searchText.isEmpty ? "envelope.open" : "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text(searchText.isEmpty ? "No emails" : "No emails found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        if !searchText.isEmpty {
                            Text("Try a different search term")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(filteredAndSortedEmails, selection: $selectedEmail) { email in
                        EmailRowView(email: email)
                            .tag(email)
                    }
                    .listStyle(.sidebar)
                    .overlay {
                        if gmailService.isLoading {
                            VStack {
                                Spacer()
                                ProgressView()
                                    .padding()
                            }
                        }
                    }
                }
            }
            .frame(minWidth: 300, idealWidth: 400)
            
            // Email Detail
            if let email = selectedEmail {
                EmailDetailView(email: email, gmailService: gmailService)
            } else {
                VStack {
                    Image(systemName: "envelope")
                        .font(.system(size: 50))
                        .foregroundColor(.secondary)
                    Text("Select an email to view")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .sheet(isPresented: $showCompose) {
            ComposeEmailView(gmailService: gmailService)
        }
        .sheet(isPresented: $showSignatureSettings) {
            SignatureSettingsView(signatureManager: signatureManager)
        }
        .onAppear {
            if let token = authService.getAccessToken() {
                gmailService.setAccessToken(token)
                Task {
                    await gmailService.fetchEmails()
                    await gmailService.fetchLabels()
                }
            }
        }
        .onChange(of: authService.isSignedIn) { isSignedIn in
            if isSignedIn, let token = authService.getAccessToken() {
                gmailService.setAccessToken(token)
                Task {
                    await gmailService.fetchEmails()
                }
            }
        }
        .errorAlert(errorMessage: $gmailService.errorMessage)
    }
}

struct EmailRowView: View {
    let email: Email
    
    private var formattedDate: String {
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDateInToday(email.date) {
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            return formatter.string(from: email.date)
        } else if calendar.isDateInYesterday(email.date) {
            return "Yesterday"
        } else if calendar.dateInterval(of: .weekOfYear, for: now)?.contains(email.date) == true {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE"
            return formatter.string(from: email.date)
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            return formatter.string(from: email.date)
        }
    }
    
    private var senderName: String {
        if let nameRange = email.from.range(of: "<") {
            return String(email.from[..<nameRange.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return email.from
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(senderName.isEmpty ? email.from : senderName)
                        .font(.system(size: 14, weight: email.isRead ? .regular : .semibold))
                        .lineLimit(1)
                        .foregroundColor(email.isRead ? .secondary : .primary)
                    
                    Text(email.subject.isEmpty ? "(No Subject)" : email.subject)
                        .font(.system(size: 13, weight: email.isRead ? .regular : .medium))
                        .lineLimit(1)
                        .foregroundColor(email.isRead ? .secondary : .primary)
                    
                    if !email.snippet.isEmpty {
                        Text(email.snippet)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(formattedDate)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    
                    if !email.isRead {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 8, height: 8)
                    }
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
    }
}


