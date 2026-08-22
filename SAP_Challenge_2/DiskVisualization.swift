import SwiftUI

// MARK: RAM/memory buffer box

struct RAMView: View {
    let label: String
    let content: String?
    var dirty: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Label(label, systemImage: "memorychip")
                if dirty {
                    Circle().fill(Color.orange).frame(width: 8, height: 8)
                    Text("unsaved").foregroundStyle(.orange)
                }
            }
            .font(.caption.bold())
            .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 8)
                .fill(Color.yellow.opacity(0.15))
                .frame(minHeight: 50)
                .overlay(
                    Text(content ?? "empty")
                        .font(.system(.footnote, design: .monospaced))
                        .foregroundStyle(content == nil ? .secondary : .primary)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(dirty ? Color.orange : Color.yellow.opacity(0.5), lineWidth: dirty ? 2 : 1)
                )
        }
    }
}

// MARK: Directory table

struct DirectoryTableView: View {
    let rows: [DirectoryRow]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Directory (folder listing)")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            if rows.isEmpty {
                emptyRow
            }

            VStack(spacing: 4) {
                HStack {
                    Text("Name").font(.caption2.bold())
                    Spacer()
                    Text("Inode #").font(.caption2.bold())
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)

                ForEach(rows) { row in
                    HStack {
                        Text(row.name)
                            .font(.system(.footnote, design: .monospaced))
                        Spacer()
                        Text(row.inode.map(String.init) ?? "—")
                            .font(.system(.footnote, design: .monospaced))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(row.style.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .opacity(row.style == .ghost ? 0.5 : 1)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .scale(scale: 0.85).combined(with: .opacity)
                        )
                    )
                }
            }
        }
    }

    private var emptyRow: some View {
        Text("(nothing here yet)")
            .font(.caption)
            .foregroundStyle(.tertiary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
    }
}

// MARK: Inode table

struct InodeTableView: View {
    let rows: [InodeRow]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Inode Table (file metadata)")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            if rows.isEmpty {
                Text("(no inode allocated yet)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }

            VStack(spacing: 6) {
                ForEach(rows) { row in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text("inode #\(row.id)")
                                .font(.system(.footnote, design: .monospaced).bold())
                            Spacer()
                            Text(row.size)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(row.modified)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        if !row.blocks.isEmpty {
                            HStack(spacing: 4) {
                                Text("points to blocks:")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                ForEach(row.blocks, id: \.self) { b in
                                    Text("\(b)")
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.15))
                                        .clipShape(RoundedRectangle(cornerRadius: 4))
                                }
                            }
                        }
                    }
                    .padding(9)
                    .background(row.style.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .opacity(row.style == .ghost ? 0.5 : 1)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .opacity
                        )
                    )
                }
            }
        }
    }
}

// MARK: diskk block grid

struct BlockGridView: View {
    let blocks: [BlockVisual]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 8)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Disk Blocks (raw storage)")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(blocks) { block in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(block.state.color)
                        .frame(height: 22)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.black.opacity(0.08), lineWidth: 1)
                        )
                        .overlay(
                            Text("\(block.id)")
                                .font(.system(size: 8, weight: .medium, design: .monospaced))
                                .foregroundStyle(.black.opacity(0.35))
                        )
                }
            }
        }
    }
}

// MARK: Legend

struct LegendView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Block colors")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            // Wraps onto two lines on narrow screens.
            FlowLayoutHStack {
                legendItem(color: Color(.systemGray5), label: "Free")
                legendItem(color: .blue, label: "In use")
                legendItem(color: .orange, label: "Active/being read")
                legendItem(color: .green, label: "Being written")
                legendItem(color: .red.opacity(0.45), label: "Just freed")
            }
        }
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 12, height: 12)
            Text(label)
        }
        .font(.caption2)
        .padding(.trailing, 8)
    }
}

struct FlowLayoutHStack<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) { content }
        }
    }
}

// MARK: Full diagram (composes everything ^^)

struct DiskVisualizationView: View {
    let state: DiskState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let ram = state.ramContent {
                RAMView(label: state.ramLabel, content: ram, dirty: state.ramDirty)
            }

            DirectoryTableView(rows: state.directory)
            InodeTableView(rows: state.inodes)
            BlockGridView(blocks: state.blocks)

            if let note = state.note {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}
