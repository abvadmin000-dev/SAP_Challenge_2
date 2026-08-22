import SwiftUI

struct ContentView: View {
// title+desc+icon+iconcolour
    private let topics: [Topic] = [
        Topic(title: "Create", subtitle: "How a new file is created on disk", icon: "doc.badge.plus", color: .green),
        Topic(title: "Save", subtitle: "How its saved permanently", icon: "tray.and.arrow.down.fill", color: .blue),
        Topic(title: "Open", subtitle: "Opening a file..?", icon: "tray.and.arrow.up.fill", color: .indigo),
        Topic(title: "Edit", subtitle: "Why unsaved changes can vanish", icon: "pencil", color: .orange),
        Topic(title: "Copy", subtitle: "Duplicating data", icon: "doc.on.doc.fill", color: .purple),
        Topic(title: "Move", subtitle: "Why moving is usually instant", icon: "arrow.right.doc.on.clipboard", color: .teal),
        Topic(title: "Delete", subtitle: "Where deleted files go ", icon: "trash.fill", color: .red),
    ]

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(topics) { topic in
                            NavigationLink {
                                destination(for: topic.title)
                            } label: {
                                TopicCard(topic: topic)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Storage & persistance") //our pillar
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("What really happens to your files?") 
                .font(.title3.bold())
            Text("Tap a topic to see what your OS does behind the scenes.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func destination(for title: String) -> some View {
        switch title { //the topics+nav
        case "Create": CreateFileTopicView()
        case "Save":   SaveFileTopicView()
        case "Open":   OpenFileTopicView()
        case "Edit":   EditFileTopicView()
        case "Copy":   CopyFileTopicView()
        case "Move":   MoveFileTopicView()
        case "Delete": DeleteFileTopicView()
        default:       EmptyView()
        }
    }
}

struct TopicCard: View {
    let topic: Topic

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(topic.color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: topic.icon)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(topic.color)
            }

            Text(topic.title)
                .font(.headline)
                .foregroundStyle(.primary)

            Text(topic.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    ContentView()
}

// the other topics are basically the same thing, explaining e.g. saving, deleting, copying, etc
