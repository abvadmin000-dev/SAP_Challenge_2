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
            note: "Before deleting, notes.txt is just a reguar file"
        )

        // Step 2: directory entry removed
        let state2 = DiskState(
            directory: [],
            inodes: plainInode,
            blocks: blocks,
            note: "Delete removes the directory entry first. The name \"notes.txt\" disappears from the folder listing."
        )

        // Step 3: inode marked free
        let ghostInode = [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5], style: .ghost)]
        let state3 = DiskState(
            directory: [],
            inodes: ghostInode,
            blocks: blocks,
            note: "Inode #7 is marked as free and returned to the OSs pool, but its old data may remain before being reused."
        )

        // Step 4: blocks marked free, not erased
        var blocksFreeing = blocks
        blocksFreeing[4].state = .freeing
        blocksFreeing[5].state = .freeing
        let state4 = DiskState(
            directory: [],
            inodes: [],
            blocks: blocksFreeing,
            note: "Blocks 4 and 5 are marked \"available to reuse,\" but the actual bytes usually arent erased yet. This is why you can remove files from the trash with them still being intact"
        )

        // Step 5: eventually overwritten
        var blocksEmpty = blocks
        blocksEmpty[4].state = .empty
        blocksEmpty[5].state = .empty
        let state5 = DiskState(
            directory: [],
            inodes: [],
            blocks: blocksEmpty,
            note: "Later, when some other file needs space, the OS may hand out these blocks, overwriting the old data permanently."
        )

        return [
            ExplainerStep(
                title: "The file, before deleting",
                explanation: "Deleting looks instant on screen, but it actually happens in stages.",
                state: state1
            ),
            ExplainerStep(
                title: "The directory entry vanishes",
                explanation: "The file name is gone from the folder.",
                state: state2
            ),
            ExplainerStep(
                title: "The inode is marked free",
                explanation: "The metadata record isnt necessarily erased, its just flagged as reusable.",
                state: state3
            ),
            ExplainerStep(
                title: "The data blocks are marked free",
                explanation: "\"marked free\" is not the same as \"erased\", the actual data can still be sitting there.",
                state: state4
            ),
            ExplainerStep(
                title: "Eventually overwritten",
                explanation: "Only when a new file claims that same space or you permanently delete it, is the old data truly gone.",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Deleting a File", topicColor: .red, steps: steps)
    }
}
