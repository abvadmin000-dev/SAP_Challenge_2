import SwiftUI

struct ContentView: View {
    // title + subtitle + icon + icon color for each topic card
    private let topics: [Topic] = [
        Topic(title: "Create", subtitle: "What happens when a new file is made", icon: "doc.badge.plus", color: .green),
        Topic(title: "Save", subtitle: "How your changes become permanent", icon: "tray.and.arrow.down.fill", color: .blue),
        Topic(title: "Open", subtitle: "What happens when you open a file", icon: "tray.and.arrow.up.fill", color: .indigo),
        Topic(title: "Edit", subtitle: "Why unsaved changes can vanish", icon: "pencil", color: .orange),
        Topic(title: "Copy", subtitle: "Why copying duplicates your data", icon: "doc.on.doc.fill", color: .purple),
        Topic(title: "Move", subtitle: "Why moving a file is usually instant", icon: "arrow.right.doc.on.clipboard", color: .teal),
        Topic(title: "Delete", subtitle: "Where deleted files actually go", icon: "trash.fill", color: .red),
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
            .navigationTitle("Storage & Persistence")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("What really happens to your files?")
                .font(.title3.bold())
            Text("Tap a topic to see what your OS does behind the scenes")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func destination(for title: String) -> some View {
        switch title {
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
//cmd+option+return to get the preview back incase it crashes
