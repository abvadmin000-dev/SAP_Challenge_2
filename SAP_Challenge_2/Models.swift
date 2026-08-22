import SwiftUI

// MARK: Blk state

enum BlockState {
    case empty     // free/unused space
    case occupied  // holds data belonging to some file
    case highlighted // currently highlighed
    case writing   // currently being written
    case freeing   // freeeeee

    var color: Color {
        switch self {
        case .empty:       return Color(.systemGray5)
        case .occupied:    return .blue
        case .highlighted: return .orange
        case .writing:     return .green
        case .freeing:     return .red.opacity(0.45)
        }
    }
}

struct BlockVisual: Identifiable {
    let id: Int
    var state: BlockState = .empty
}

//builds a row of disk blks
//occupied by 'otherfiles' so the disk dsnt look empty from the start by laufey :O
func defaultBlocks(count: Int = 24, used: [Int] = []) -> [BlockVisual] {
    var blocks = (0..<count).map { BlockVisual(id: $0) }
    for i in used where i < blocks.count {
        blocks[i].state = .occupied
    }
    return blocks
}

// MARK: row styling (shared by directory+inode rows)

enum RowStyle {
    case normal
    case new
    case ghost
    case moving

    var background: Color {
        switch self {
        case .normal: return Color(.systemGray6)
        case .new:    return Color.green.opacity(0.22)
        case .ghost:  return Color.red.opacity(0.15)
        case .moving: return Color.orange.opacity(0.22)
        }
    }
}

// MARK: directory entry

struct DirectoryRow: Identifiable {
    var name: String
    var inode: Int?
    var style: RowStyle = .normal
    var id: String { name }
}

// MARK: Inode entry

struct InodeRow: Identifiable {
    let id: Int
    var size: String
    var modified: String
    var blocks: [Int] = []
    var style: RowStyle = .normal
}

// MARK: A full snapshot of the simplified file system

struct DiskState {
  //whats curenly sittting in ram
    var ramContent: String? = nil
    var ramLabel: String = "Memory (RAM)"
    var ramDirty: Bool = false // whetherram content differes from whats save on disk
    var directory: [DirectoryRow] = []
    var inodes: [InodeRow] = []
    var blocks: [BlockVisual] = defaultBlocks()
    var note: String? = nil
}

// MARK: single step in explainer seq

struct ExplainerStep: Identifiable {
    let id = UUID()
    var title: String
    var explanation: String
    var state: DiskState
}

// MARK: home scrn topic

struct Topic: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
}
