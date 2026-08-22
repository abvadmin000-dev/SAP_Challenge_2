import SwiftUI

struct DeleteFileTopicView: View {

    private var steps: [ExplainerStep] {
        var blocks = defaultBlocks(used: [0, 1])
        blocks[4].state = .occupied
        blocks[5].state = .occupied

        let plainDir = [DirectoryRow(name: "notes.txt", inode: 7)]
        let plainInode = [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5])]

        // Step 1: file exists normally
        let state1 = DiskState(
            directory: plainDir,
            inodes: plainInode,
            blocks: blocks,
            note: "Before deleting, notes.txt is a fully normal file: named, described, and stored."
        )

        // Step 2: directory entry removed
        let state2 = DiskState(
            directory: [],
            inodes: plainInode,
            blocks: blocks,
            note: "Delete removes the directory entry first. The name “notes.txt” instantly disappears from the folder listing."
        )

        // Step 3: inode marked free
        let ghostInode = [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5], style: .ghost)]
        let state3 = DiskState(
            directory: [],
            inodes: ghostInode,
            blocks: blocks,
            note: "Inode #7 is marked as free and returned to the OS's pool but its old bytes may briefly linger before being reused."
        )

        // Step 4: blocks marked free, not erased
        var blocksFreeing = blocks
        blocksFreeing[4].state = .freeing
        blocksFreeing[5].state = .freeing
        let state4 = DiskState(
            directory: [],
            inodes: [],
            blocks: blocksFreeing,
            note: "Blocks 4 and 5 are marked “available to reuse” but the actual bytes usually aren't wiped yet. This is exactly why filerecovery tools can sometimes undelete files"
        )

        // Step 5: eventually overwritten
        var blocksEmpty = blocks
        blocksEmpty[4].state = .empty
        blocksEmpty[5].state = .empty
        let state5 = DiskState(
            directory: [],
            inodes: [],
            blocks: blocksEmpty,
            note: "Later when some other file needs space, the OS may hand out these blocks overwriting the old data for good. Until then, “deleted” *pretend theres the =/ symbol here* “destroyed.”"
        )

        return [
            ExplainerStep(
                title: "The file, before deleting",
                explanation: "Deleting looks instant on screen, but it actually unfolds in stages.",
                state: state1
            ),
            ExplainerStep(
                title: "The directory entry vanishes",
                explanation: "This is the part users notice: the name is simply gone from the folder.",
                state: state2
            ),
            ExplainerStep(
                title: "The inode is marked free",
                explanation: "The metadata record isn't necessarily erased, just flagged as reusable.",
                state: state3
            ),
            ExplainerStep(
                title: "The data blocks are marked free",
                explanation: "Crucially: “marked free” is not the same as “erased.” The actual 1s and 0s can still be sitting right there.",
                state: state4
            ),
            ExplainerStep(
                title: "Eventually, overwritten",
                explanation: "Only when a new file claims that same space is the old data truly gone.",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Deleting a File", topicColor: .red, steps: steps)
    }
}
