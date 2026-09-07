import SwiftUI

struct MoveFileTopicView: View {

    private var steps: [ExplainerStep] {
        var blocks = defaultBlocks(used: [0, 1])
        blocks[4].state = .occupied
        blocks[5].state = .occupied

        let sourceInode = InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5])

        // Step 1: file in original folder
        let dir1 = [DirectoryRow(name: "Documents/notes.txt", inode: 7)]
        let state1 = DiskState(
            directory: dir1,
            inodes: [sourceInode],
            blocks: blocks,
            note: "notes.txt lives in the Documents folder. Its data sits in blocks 4 and 5, described by inode #7."
        )

        // Step 2: you drag it to another folder (same disk) — old entry becomes ghost
        let dir2 = [
            DirectoryRow(name: "Documents/notes.txt", inode: 7, style: .ghost),
            DirectoryRow(name: "Downloads/notes.txt", inode: 7, style: .moving),
        ]
        let state2 = DiskState(
            directory: dir2,
            inodes: [sourceInode],
            blocks: blocks,
            note: "You drag the file into Downloads. On the same disk, a move is basically just removing one directory entry and adding another."
        )

        // Step 3: settled in new location, same inode & blocks
        let dir3 = [DirectoryRow(name: "Downloads/notes.txt", inode: 7)]
        let state3 = DiskState(
            directory: dir3,
            inodes: [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5], style: .new)],
            blocks: blocks,
            note: "Same inode number (7), same data blocks (4 and 5), nothing was copied or rewritten. Only the folder listing changed."
        )

        // Step 4: why it's instant
        let dir4 = dir3
        let state4 = DiskState(
            directory: dir4,
            inodes: [sourceInode],
            blocks: blocks,
            note: "Because a same-disk move never changes the actual data, it takes the same amount of time whether the file is 1 KB or 100 GB."
        )

        // Step 5: cross-drive caveat
        let state5 = DiskState(
            directory: dir4,
            inodes: [sourceInode],
            blocks: blocks,
            note: "Moving to a different disk (e.g USB drive) cant reuse the same inode. The OS actually has to copy the data over, then delete the original, thats why it takes longer."
        )

        return [
            ExplainerStep(
                title: "The file, before moving",
                explanation: "Track exactly what changes and what doesnt when a file moves.",
                state: state1
            ),
            ExplainerStep(
                title: "Drag it to a new folder",
                explanation: "The old entry disappears while a new one appears, and both point at inode 7.",
                state: state2
            ),
            ExplainerStep(
                title: "Same inode, same blocks",
                explanation: "The files actual data never moved on the physical disk.",
                state: state3
            ),
            ExplainerStep(
                title: "Thats why its instant",
                explanation: "A move on the same disk is just an edit to a small directory table, not a data transfer.",
                state: state4
            ),
            ExplainerStep(
                title: "Across two different disks",
                explanation: "A \"move\" becomes a copy then a delete because inode numbers only make sense within one file system (like APFS).",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Moving a File", topicColor: .teal, steps: steps)
    }
}
