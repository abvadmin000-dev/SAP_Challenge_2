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
            note: "You drag the file into Downloads. On the SAME disk, a move is really just: remove one directory entry, add another — pointing at the exact same inode."
        )

        // Step 3: settled in new location, same inode & blocks
        let dir3 = [DirectoryRow(name: "Downloads/notes.txt", inode: 7)]
        let state3 = DiskState(
            directory: dir3,
            inodes: [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5], style: .new)],
            blocks: blocks,
            note: "Same inode number (7), same data blocks (4 and 5) — nothing was copied or rewritten, only the folder listing changed."
        )

        // Step 4: why it's instant
        let dir4 = dir3
        let state4 = DiskState(
            directory: dir4,
            inodes: [sourceInode],
            blocks: blocks,
            note: "Because a same-disk move never touches the actual data, it takes the same tiny amount of time whether the file is 1 KB or 100 GB."
        )

        // Step 5: cross-drive caveat
        let state5 = DiskState(
            directory: dir4,
            inodes: [sourceInode],
            blocks: blocks,
            note: "Moving to a DIFFERENT disk (like an external drive) can't reuse the same inode — the OS actually has to Copy the data over, then Delete the original. That's why those moves take longer and show a progress bar."
        )

        return [
            ExplainerStep(
                title: "The file, before moving",
                explanation: "Let's track exactly what changes — and what doesn't — when a file moves.",
                state: state1
            ),
            ExplainerStep(
                title: "You drag it to a new folder",
                explanation: "Watch the directory panel: the old entry disappears while a new one appears, both pointing at inode 7.",
                state: state2
            ),
            ExplainerStep(
                title: "Same inode, same blocks",
                explanation: "The file's actual data never moved an inch on the physical disk.",
                state: state3
            ),
            ExplainerStep(
                title: "That's why it's instant",
                explanation: "A move on the same disk is just an edit to a tiny directory table, not a data transfer.",
                state: state4
            ),
            ExplainerStep(
                title: "But across two different disks...",
                explanation: "There, a “move” secretly becomes a Copy followed by a Delete — because inode numbers only make sense within one file system.",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Moving a File", topicColor: .teal, steps: steps)
    }
}
