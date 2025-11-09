import SwiftUI

struct ThreadsListView: View {
    @ObservedObject var gmailService: GmailService
    @State private var selectedThread: Thread?
    
    var body: some View {
        HSplitView {
            // Threads List
            VStack(spacing: 0) {
                HStack {
                    Text("Threads")
                        .font(.system(size: 20, weight: .bold))
                    Spacer()
                    Button(action: {
                        Task {
                            await gmailService.fetchThreads()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.plain)
                    .disabled(gmailService.isLoading)
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                
                Divider()
                
                if gmailService.isLoading && gmailService.threads.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if gmailService.threads.isEmpty {
                    VStack {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No threads")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(gmailService.threads, selection: $selectedThread) { thread in
                        ThreadRowView(thread: thread)
                            .tag(thread)
                    }
                    .listStyle(.sidebar)
                }
            }
            .frame(minWidth: 300, idealWidth: 400)
            
            // Thread Detail
            if let thread = selectedThread {
                ThreadDetailView(thread: thread, gmailService: gmailService)
            } else {
                VStack {
                    Image(systemName: "bubble.left.and.bubble.right")
                        .font(.system(size: 50))
                        .foregroundColor(.secondary)
                    Text("Select a thread to view")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear {
            Task {
                await gmailService.fetchThreads()
            }
        }
    }
}

struct ThreadRowView: View {
    let thread: Thread
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(thread.subject)
                    .font(.system(size: 14, weight: thread.isRead ? .regular : .semibold))
                    .lineLimit(1)
                    .foregroundColor(thread.isRead ? .secondary : .primary)
                Spacer()
                if !thread.isRead {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 8, height: 8)
                }
            }
            
            Text("\(thread.emails.count) message\(thread.emails.count == 1 ? "" : "s")")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            
            Text(thread.snippet)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
    }
}

struct ThreadDetailView: View {
    let thread: Thread
    @ObservedObject var gmailService: GmailService
    @State private var selectedEmail: Email?
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text(thread.subject)
                    .font(.system(size: 20, weight: .bold))
                Text("\(thread.emails.count) message\(thread.emails.count == 1 ? "" : "s") in this thread")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Thread Messages
            HSplitView {
                // Email List in Thread
                List(thread.emails.sorted(by: { $0.date < $1.date }), selection: $selectedEmail) { email in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(email.from)
                                .font(.system(size: 13, weight: .medium))
                            Spacer()
                            Text(email.date, style: .relative)
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                        Text(email.snippet)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    .padding(.vertical, 4)
                    .tag(email)
                }
                .listStyle(.sidebar)
                .frame(minWidth: 200)
                
                // Email Detail
                if let email = selectedEmail {
                    EmailDetailView(email: email, gmailService: gmailService)
                } else {
                    VStack {
                        Image(systemName: "envelope")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("Select a message")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }
}

