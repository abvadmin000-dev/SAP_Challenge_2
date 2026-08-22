import SwiftUI

struct StepFlowView: View {
    let topicTitle: String
    let topicColor: Color
    let steps: [ExplainerStep]

    @State private var index = 0

    var body: some View {
        VStack(spacing: 0) {
            ProgressView(value: Double(index + 1), total: Double(steps.count))
                .tint(topicColor)
                .padding(.horizontal)
                .padding(.top, 10)

            ScrollView { //scrl view
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("STEP \(index + 1) OF \(steps.count)")
                            .font(.caption.bold())
                            .foregroundStyle(topicColor)

                        Text(steps[index].title)
                            .font(.title2.bold())
                            .fixedSize(horizontal: false, vertical: true)

                        Text(steps[index].explanation)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    DiskVisualizationView(state: steps[index].state)
                        .padding(14)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                    LegendView()
                        .padding(.bottom, 8)
                }
                .padding()
                .animation(.spring(response: 0.5, dampingFraction: 0.85), value: index)
            }

            Divider()
//Hstack
            HStack {
                Button {
                    goBack()
                } label: {
                    Label("Back", systemImage: "chevron.left") //left arrow thingy
                        .frame(maxWidth: .infinity)
                }
                .disabled(index == 0)

                Button {
                    goNext()
                } label: { //arrow.counterclockwise is the one that looks kinda like the uno thingy
                    Label(index == steps.count - 1 ? "Restart" : "Next", systemImage: index == steps.count - 1 ? "arrow.counterclockwise" : "chevron.right")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(topicColor)
            }
            .labelStyle(.titleAndIcon)
            .padding()
        }
        .navigationTitle(topicTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
//moreanimations
    private func goBack() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            index = max(0, index - 1)
        }
    }

    private func goNext() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
            //damingFraction controlls oscillation (03 waves physics? i think) of animation
            if index == steps.count - 1 {
                index = 0
            } else {
                index += 1
            }
        }
    }
}
