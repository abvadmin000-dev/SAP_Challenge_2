import SwiftUI

struct CreateFileTopicView: View {

    private var steps: [ExplainerStep] {
        let baseBlocks = defaultBlocks(used: [0, 1])

        // Step 1: nothing exists yet
        let state1 = DiskState(
            blocks: baseBlocks,
            note: "Blocks 0 and 1 already belong to other files on this disk. Creating notes.txt shouldn't disturb them."
        )

        // Step 2: a free inode is reserved
        let inodesStep2 = [InodeRow(id: 7, size: "0 bytes", modified: "—", blocks: [], style: .new)]
        let state2 = DiskState(
            inodes: inodesStep2,
            blocks: baseBlocks,
            note: "The OS scans its inode table for an unused slot and reserves inode #7 to describe this new file."
        )

        // Step 3: a directory entry is added
        let dirStep3 = [DirectoryRow(name: "notes.txt", inode: 7, style: .new)]
        var inodesStep3 = inodesStep2
        inodesStep3[0].style = .normal
        let state3 = DiskState(
            directory: dirStep3,
            inodes: inodesStep3,
            blocks: baseBlocks,
            note: "A files name isnt stored inside the file at all, its just an entry in its folders directory, pointing at an inode number."
        )

        // Step 4: data blocks allocated
        var blocksStep4 = baseBlocks
        blocksStep4[4].state = .occupied
        blocksStep4[5].state = .occupied
        var inodesStep4 = inodesStep3
        inodesStep4[0].blocks = [4, 5]
        let dirStep4 = dirStep3.map { row -> DirectoryRow in var r = row; r.style = .normal; return r }
        let state4 = DiskState(
            directory: dirStep4,
            inodes: inodesStep4,
            blocks: blocksStep4,
            note: "Blocks 4 and 5 are reserved to hold this file's contents even though nothing has been typed yet."
        )

        // step 5: done
        let state5 = DiskState(
            directory: dirStep4,
            inodes: inodesStep4,
            blocks: blocksStep4,
            note: "notes.txt now exists w a name, metadata record (aka inode), and reserved space on disk"
        )
        return [
            ExplainerStep(
                title: "Creating a new file",
                explanation: "When creating a new file, the OS builds a record for it on disk.",
                state: state1
            ),
            ExplainerStep(
                title: "Inodes",
                explanation: "Every file needs an inode, which is a small record storing its metadata (size, permissions, timestamps, and where its data lives).",
                state: state2
            ),
            ExplainerStep(
                title: "Directory entry",
                explanation: "The folder itself is a tiny table mapping names to inode numbers. The OS adds a row: “notes.txt” to inode #7.",
                state: state3
            ),
            ExplainerStep(
                title: "Data blocks allocation",
                explanation: "Because the file can hold content, the OS reserves data blocks on disk and records their addresses inside the inode.",
                state: state4
            ),
            ExplainerStep(
                title: "Yay, the file exists",
                explanation: "Even tho its empty, notes.txt is now a real and on ur disk with a name, metadata, and space of its own.",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Creating a File", topicColor: .green, steps: steps)
    }
}
#Preview {
    CreateFileTopicView()
}
