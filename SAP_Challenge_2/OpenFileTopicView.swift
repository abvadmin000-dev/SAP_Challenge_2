import SwiftUI

struct OpenFileTopicView: View {

    private var steps: [ExplainerStep] {
        var blocks = defaultBlocks(used: [0, 1])
        blocks[4].state = .occupied
        blocks[5].state = .occupied

        let directoryPlain = [DirectoryRow(name: "notes.txt", inode: 7)]
        let inodePlain = [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5])]

        // Step 1: double-click
        let state1 = DiskState(
            directory: directoryPlain,
            inodes: inodePlain,
            blocks: blocks,
            note: "Opening starts with just a name. The OS has to translate “notes.txt” into where its bytes actually live."
        )

        // Step 2: directory lookup
        let directoryHighlighted = [DirectoryRow(name: "notes.txt", inode: 7, style: .new)]
        let state2 = DiskState(
            directory: directoryHighlighted,
            inodes: inodePlain,
            blocks: blocks,
            note: "The OS looks up “notes.txt” in the directory and discovers it maps to inode #7."
        )

        // Step 3: inode lookup
        let inodeHighlighted = [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5], style: .new)]
        let state3 = DiskState(
            directory: directoryPlain,
            inodes: inodeHighlighted,
            blocks: blocks,
            note: "It then reads inode #7's metadata — permissions, size, and, crucially, which blocks hold the data: 4 and 5."
        )

        // Step 4: blocks read into RAM
        var blocksHighlighted = blocks
        blocksHighlighted[4].state = .highlighted
        blocksHighlighted[5].state = .highlighted
        let state4 = DiskState(
            ramContent: "Hello, this is my report.",
            directory: directoryPlain,
            inodes: inodePlain,
            blocks: blocksHighlighted,
            note: "The OS reads blocks 4 and 5 from disk and loads their bytes into a memory buffer your app can actually work with."
        )

        // Step 5: open
        let state5 = DiskState(
            ramContent: "Hello, this is my report.",
            directory: directoryPlain,
            inodes: inodePlain,
            blocks: blocks,
            note: "Your app now holds a “file handle” — a live connection to notes.txt — plus a working copy of its data in RAM, ready to display."
        )

        return [
            ExplainerStep(
                title: "You doubletap notes.txt",
                explanation: "A files name is the starting clue — everything else has to be looked up from there.",
                state: state1
            ),
            ExplainerStep(
                title: "Directory lookup",
                explanation: "The OS finds which inode the name points to.",
                state: state2
            ),
            ExplainerStep(
                title: "Inode lookup",
                explanation: "The OS reads the file's metadata and finds out exactly which disk blocks to fetch.",
                state: state3
            ),
            ExplainerStep(
                title: "Blocks are read into RAM",
                explanation: "The raw bytes travel from slow permanent disk into fast temporary memory.",
                state: state4
            ),
            ExplainerStep(
                title: "The file is open",
                explanation: "What you see on screen is a memory copy the disk version sits untouched until you save again.",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Opening a File", topicColor: .indigo, steps: steps)
    }
}
