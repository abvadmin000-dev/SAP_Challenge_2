import SwiftUI

struct SaveFileTopicView: View {

    private var steps: [ExplainerStep] {
        let directory = [DirectoryRow(name: "notes.txt", inode: 5)]

        // Step 1: typing, unsaved
        var blocks1 = defaultBlocks(used: [0, 1, 2, 3])
        let inodes1 = [InodeRow(id: 5, size: "12 bytes", modified: "10:41 AM", blocks: [2, 3])]
        let state1 = DiskState(
            ramContent: "Hello, this is my re",
            ramDirty: true,
            directory: directory,
            inodes: inodes1,
            blocks: blocks1,
            note: "While you type, your changes live only in RAM with fast and temporary memory. if the app crashed now this text would be lost."
        )

        // Step2: press save
        let state2 = DiskState(
            ramContent: "Hello, this is my report.",
            ramDirty: true,
            directory: directory,
            inodes: inodes1,
            blocks: blocks1,
            note: "Pressing save tells the OS to take whats in memory and make it permanent"
        )

        // Step 3: writing to blocks
        blocks1[2].state = .writing
        blocks1[3].state = .writing
        let state3 = DiskState(
            ramContent: "Hello, this is my report.",
            ramDirty: true,
            directory: directory,
            inodes: inodes1,
            blocks: blocks1,
            note: "The OS copies the bytes from your RAM buffer into the files existing data blocks on disk n overwrites the old contents."
        )

        // Step 4: metadata updated
        var blocks4 = blocks1
        blocks4[2].state = .occupied
        blocks4[3].state = .occupied
        let inodes4 = [InodeRow(id: 5, size: "26 bytes", modified: "10:42 AM", blocks: [2, 3], style: .new)]
        let state4 = DiskState(
            ramContent: "Hello, this is my report.",
            ramDirty: true,
            directory: directory,
            inodes: inodes4,
            blocks: blocks4,
            note: "The inodes size and “last modified” timestamp are refreshed to describe the new contents."
        )

        // Step 5: saved, in sync
        let inodes5 = inodes4.map { row -> InodeRow in var r = row; r.style = .normal; return r }
        let state5 = DiskState(
            ramContent: "Hello, this is my report.",
            ramDirty: false,
            directory: directory,
            inodes: inodes5,
            blocks: blocks4,
            note: "RAM and disk now match. Theyll stay in sync until you type the next character then RAM quietly drifts ahead again."
        )

        return [
            ExplainerStep(
                title: "uve been typing",
                explanation: "Your keystrokes are landing in a memory buffer, not on the disk. This is why unsaved work can vanish in a crash.",
                state: state1
            ),
            ExplainerStep(
                title: "You press Save",
                explanation: "Save is a request and it tells the operating system exactly what to write and where.",
                state: state2
            ),
            ExplainerStep(
                title: "The OS writes to disk",
                explanation: "the bytes sitting in RAM are copied into the files actual data blocks replacing what was there bfr.",
                state: state3
            ),
            ExplainerStep(
                title: "Metadata gets updated",
                explanation: "soze and modification time are part of the file's identity and they change with every save.",
                state: state4
            ),
            ExplainerStep(
                title: "Saved!",
                explanation: "Until you edit again, the copy in memory and the copy on disk are identical.",
                state: state5
            ),
        ]
    }

    var body: some View {
        StepFlowView(topicTitle: "Saving a file", topicColor: .blue, steps: steps)
    }
}
#Preview {
    SaveFileTopicView()
}
