import SwiftUI

struct DraftsListView: View {
    @ObservedObject var gmailService: GmailService
    @State private var selectedDraft: Draft?
    @State private var showCompose = false
    
    var body: some View {
        HSplitView {
            // Drafts List
            VStack(spacing: 0) {
                HStack {
                    Text("Drafts")
                        .font(.system(size: 20, weight: .bold))
                    Spacer()
                    Button(action: {
                        Task {
                            await gmailService.fetchDrafts()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                
                Divider()
                
                if gmailService.drafts.isEmpty {
                    VStack {
                        Image(systemName: "doc.text")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No drafts")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(gmailService.drafts, selection: $selectedDraft) { draft in
                        DraftRowView(draft: draft)
                            .tag(draft)
                    }
                    .listStyle(.sidebar)
                }
            }
            .frame(minWidth: 300, idealWidth: 400)
            
            // Draft Detail
            if let draft = selectedDraft {
                DraftDetailView(draft: draft, gmailService: gmailService)
            } else {
                VStack {
                    Image(systemName: "doc.text")
                        .font(.system(size: 50))
                        .foregroundColor(.secondary)
                    Text("Select a draft to view")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear {
            Task {
                await gmailService.fetchDrafts()
            }
        }
    }
}

struct DraftRowView: View {
    let draft: Draft
    
    private var subject: String {
        // Parse from raw message
        if let raw = draft.message.raw,
           let data = Data(base64Encoded: raw, options: .ignoreUnknownCharacters),
           let content = String(data: data, encoding: .utf8) {
            if let subjectRange = content.range(of: "Subject: ") {
                let startIndex = content.index(after: subjectRange.upperBound)
                if let endIndex = content[startIndex...].firstIndex(of: "\n") {
                    return String(content[startIndex..<endIndex]).trimmingCharacters(in: .whitespaces)
                }
            }
        }
        return "(No Subject)"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(subject)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(1)
        }
        .padding(.vertical, 8)
    }
}

struct DraftDetailView: View {
    let draft: Draft
    @ObservedObject var gmailService: GmailService
    @State private var showDeleteAlert = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Toolbar
            HStack {
                Button("Delete") {
                    showDeleteAlert = true
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
                
                Spacer()
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Draft Content
            ScrollView {
                if let raw = draft.message.raw,
                   let data = Data(base64Encoded: raw, options: .ignoreUnknownCharacters),
                   let content = String(data: data, encoding: .utf8) {
                    Text(content)
                        .font(.system(size: 13))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                } else {
                    Text("Unable to decode draft content")
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
        }
        .alert("Delete Draft", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                Task {
                    await gmailService.deleteDraft(draftId: draft.id)
                }
            }
        } message: {
            Text("Are you sure you want to delete this draft?")
        }
    }
}

