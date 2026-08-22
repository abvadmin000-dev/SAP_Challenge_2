import SwiftUI

struct EditFileTopicView: View {

    private var steps: [ExplainerStep] {
        var blocks = defaultBlocks(used: [0, 1])
        blocks[4].state = .occupied
        blocks[5].state = .occupied

        let directory = [DirectoryRow(name: "notes.txt", inode: 7)]
        let inodes = [InodeRow(id: 7, size: "26 bytes", modified: "10:42 AM", blocks: [4, 5])]

        // Step 1: in sync
        let state1 = DiskState(
            ramContent: "Hello, this is my report.",
            ramDirty: false,
            directory: directory,
            inodes: inodes,
            blocks: blocks,
            note: "Right now the copy in memory exactly matches what's saved on disk in blocks 4 and 5."
        )

        // Step 2: you type more
        let state2 = DiskState(
            ramContent: "Hello, this is my report. It's due Friday!",
            ramDirty: true,
            directory: directory,
            inodes: inodes,
            blocks: blocks,
            note: "You keep typing. Every keystroke only changes the RAM buffer the app usually shows a small “unsaved changes” dot."
        )

        // Step 3: divergence
        let state3 = DiskState(
            ramContent: "Hello, this is my report. It's due Friday!",
            ramDirty: true,
            directory: directory,
            inodes: inodes,
            blocks: blocks,
            note: "Notice: blocks 4 and 5 on disk still hold the OLD, shorter sentence. RAM and disk have now silently diverged."
        )

        // Step 4: the risk
        let state4 = DiskState(
            ramContent: "Hello, this is my report. It's due Friday!",
            ramDirty: true,
            directory: directory,
            inodes: inodes,
            blocks: blocks,
            note: "If the app crashes, the power goes out, or you force-quit right now, everything past the last Save is gone for good."
        )

        // Step 5: bridge to save
        let state5 = DiskState(
            ramContent: "Hello, this is my report. It's due Friday!",
            ramDirty: true,
            directory: directory,
            inodes: inodes,
            blocks: blocks,
            note: "To make these edits permanent, you need to save then check the “Saving a File” topic to see exactly what that does."
        )

        return [
            ExplainerStep(
                title: "You open the file",
                explanation: "Editing always starts from a synced state: RAM and disk agree.",
                state: state1
            ),
            ExplainerStep(
                title: "You start typing",
                explanation: "Every character you add updates the inmemory buffer immediately thats why typing feels instant.",
                state: state2
            ),
            ExplainerStep(
                title: "RAM and disk diverge",
                explanation: "The version on screen is now ahead of the version physically stored on disk.",
                state: state3
            ),
            ExplainerStep(
                title: "This is risky!",
                explanation: "Unsaved changes only exist in volatile memory, which is wiped by a crash or power loss.",
                state: state4
            ),
            ExplainerStep(
                title: "Time to Save",
                explanation: "Saving is what turns \"in-memory edits\" into \"permanent facts on disk.\"",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Editing a File", topicColor: .orange, steps: steps)
    }
}
