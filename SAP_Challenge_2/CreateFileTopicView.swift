import SwiftUI

struct CreateFileTopicView: View {

    private var steps: [ExplainerStep] {
        let baseBlocks = defaultBlocks(used: [0, 1])

        // step 1: nth exists yet
        let state1 = DiskState(
            blocks: baseBlocks,
            note: "Blocks 0 and 1 already belong to other files on this disk so creating notes.txt wont change them."
        )

        //step 2: a free inode is reserved
        let inodesStep2 = [InodeRow(id: 7, size: "0 bytes", modified: "—", blocks: [], style: .new)]
        let state2 = DiskState(
            inodes: inodesStep2,
            blocks: baseBlocks,
            note: "The OS scans its inode table for an unused slot and reserves inode #7 to describe this new file"
        )

        // step 3: a directory entry added
        let dirStep3 = [DirectoryRow(name: "notes.txt", inode: 7, style: .new)]
        var inodesStep3 = inodesStep2
        inodesStep3[0].style = .normal
        let state3 = DiskState(
            directory: dirStep3,
            inodes: inodesStep3,
            blocks: baseBlocks,
            note: "A files name isnt stored inside the file at all, its just an entry in its folder, pointing to an inode number."
        )

        // step 4: data blocks allocated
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
            note: "Blocks 4 and 5 are reserved to hold this files contents, even though nothing has been typed yet."
        )

        // step 5: done
        let state5 = DiskState(
            directory: dirStep4,
            inodes: inodesStep4,
            blocks: blocksStep4,
            note: "notes.txt now exists with a name, a metadata record (its inode), and reserved space on disk."
        )
        return [
            ExplainerStep(
                title: "Creating a new file",
                explanation: "When you create a new file, the operating system builds a record for it on the disk.",
                state: state1
            ),
            ExplainerStep(
                title: "The file gets an inode",
                explanation: "Every file needs an inode, which is a small record that stores its metadata (size, permissions, timestamps, and where its data lives)",
                state: state2
            ),
            ExplainerStep(
                title: "A directory entry is added",
                explanation: "A folder is really just a small table that maps names to inode numbers. The OS adds a row connecting the name \"notes.txt\" to inode #7.",
                state: state3
            ),
            ExplainerStep(
                title: "Data blocks are reserved",
                explanation: "Because the file will hold content, the OS reserves data blocks on the disk and records their location inside the inode.",
                state: state4
            ),
            ExplainerStep(
                title: "The file now exists",
                explanation: "Even though its empty, notes.txt is now a real file on your disk. It has a name, a metadata record, and its own reserved space",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Creating a new File", topicColor: .green, steps: steps)
    }
}
#Preview {
    CreateFileTopicView()
}
