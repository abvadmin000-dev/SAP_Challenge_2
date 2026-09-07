import SwiftUI

struct CopyFileTopicView: View {

    private var steps: [ExplainerStep] {
        var blocks = defaultBlocks(used: [0, 1])
        blocks[4].state = .occupied
        blocks[5].state = .occupied

        let sourceDir = DirectoryRow(name: "notes.txt", inode: 7)
        let sourceInode = InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5])

        // Step 1: source file exists
        let state1 = DiskState(
            directory: [sourceDir],
            inodes: [sourceInode],
            blocks: blocks,
            note: "This is the file we're about to copy. Copying will need to duplicate more than just its name."
        )

        // Step 2: read source into RAM
        var blocksReading = blocks
        blocksReading[4].state = .highlighted
        blocksReading[5].state = .highlighted
        let state2 = DiskState(
            ramContent: "Hello, this is my report.",
            directory: [sourceDir],
            inodes: [sourceInode],
            blocks: blocksReading,
            note: "The OS reads the original file's data (blocks 4 and 5) into memory, so it can be written out somewhere new."
        )

        // Step 3: new inode allocated
        let newInode = InodeRow(id: 9, size: "0 bytes", modified: "—", blocks: [], style: .new)
        let state3 = DiskState(
            ramContent: "Hello, this is my report.",
            directory: [sourceDir],
            inodes: [sourceInode, newInode],
            blocks: blocks,
            note: "A brand new inode (#9) is reserved for the copy and is completely separate from the originals inode #7."
        )

        // step 4: new blocks allocated and data duplicated
        var blocksAfterCopy = blocks
        blocksAfterCopy[10].state = .writing
        blocksAfterCopy[11].state = .writing
        let newInodeFilled = InodeRow(id: 9, size: "26 bytes", modified: "10:50 AM", blocks: [10, 11], style: .new)
        let state4 = DiskState(
            ramContent: "Hello, this is my report.",
            directory: [sourceDir],
            inodes: [sourceInode, newInodeFilled],
            blocks: blocksAfterCopy,
            note: "New data blocks (10 and 11) are allocated, and the bytes are duplicated into them. There are now 2 physical copies of this content on disk."
        )

        // Step 5: new directory entry
        var blocksFinal = blocks
        blocksFinal[10].state = .occupied
        blocksFinal[11].state = .occupied
        let copyDir = DirectoryRow(name: "notes copy.txt", inode: 9, style: .new)
        let newInodeNormal = InodeRow(id: 9, size: "26 bytes", modified: "10:50 AM", blocks: [10, 11])
        let state5 = DiskState(
            directory: [sourceDir, copyDir],
            inodes: [sourceInode, newInodeNormal],
            blocks: blocksFinal,
            note: "A new directory entry, \"notes copy.txt\" pointing at inode 9 appears. Copying doubles the disk space used, because it duplicates the data, not just the name."
        )

        return [
            ExplainerStep(
                title: "Heres our file",
                explanation: "notes.txt has its own inode and its own data blocks.",
                state: state1
            ),
            ExplainerStep(
                title: "The original file is read",
                explanation: "To copy something, the OS first has to read every byte of it.",
                state: state2
            ),
            ExplainerStep(
                title: "A new inode is allocated",
                explanation: "The copy needs its own independent metadata record, it will never share an inode with the original.",
                state: state3
            ),
            ExplainerStep(
                title: "New blocks store the duplicate",
                explanation: "This is the expensive part of copying since the data itself gets written a second time.",
                state: state4
            ),
            ExplainerStep(
                title: "A new name appears",
                explanation: "Now 2 independent files exist. Editing one will never affect the other.",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Copying a File", topicColor: .purple, steps: steps)
    }
}
