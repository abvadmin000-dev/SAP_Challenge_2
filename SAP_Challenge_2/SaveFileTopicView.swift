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
            note: "While you type, your changes live only in RAM, a fast and temporary memory. If you closed the file or turned off your computer the text would be lost."
        )

        // Step2: press save
        let state2 = DiskState(
            ramContent: "Hello, this is my report.",
            ramDirty: true,
            directory: directory,
            inodes: inodes1,
            blocks: blocks1,
            note: "Pressing Save tells the OS to take what's in memory and make it permanent."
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
            note: "The OS copies the bytes from your RAM buffer into the file's existing data blocks on disk, overwriting the old contents."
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
            note: "The inode's size and \"last modified\" timestamp are refreshed to describe the new contents."
        )

        // Step 5: saved, in sync
        let inodes5 = inodes4.map { row -> InodeRow in var r = row; r.style = .normal; return r }
        let state5 = DiskState(
            ramContent: "Hello, this is my report.",
            ramDirty: false,
            directory: directory,
            inodes: inodes5,
            blocks: blocks4,
            note: "RAM and disk now match. Theyll stay in sync until you edit the file"
        )

        return [
            ExplainerStep(
                title: "Typing in the file",
                explanation: "Your keystrokes are landing in a memory buffer and not on the disk yet. Thats why unsaved work can be lost",
                state: state1
            ),
            ExplainerStep(
                title: "Pressing 'save'",
                explanation: "Save is a request which tells the OS exactly what to write and where to write it.",
                state: state2
            ),
            ExplainerStep(
                title: "The OS writes to disk",
                explanation: "The bytes sitting in RAM are copied into the files actual data blocks, replacing what was there before.",
                state: state3
            ),
            ExplainerStep(
                title: "Metadata gets updated",
                explanation: "Size and \"last modified\" time are part of a files identity, and they change with every save.",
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
        StepFlowView(topicTitle: "Saving a File", topicColor: .blue, steps: steps)
    }
}
#Preview {
    SaveFileTopicView()
}
