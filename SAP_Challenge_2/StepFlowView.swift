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

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("STEP \(index + 1) OF \(steps.count)")
                            .font(.caption.bold())
                            .foregroundStyle(topicColor)

                        Text(steps[index].title)
                            .font(.title2.bold())

                        Text(steps[index].explanation)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }

                    DiskVisualizationView(state: steps[index].state)
                        .padding(14)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                    LegendView()
                        .padding(.bottom, 8)
                }
                .padding()
            }

            Divider()

            HStack {
                Button {
                    index = max(0, index - 1)
                } label: {
                    Label("Back", systemImage: "chevron.left")
                        .frame(maxWidth: .infinity)
                }
                .disabled(index == 0)

                Button {
                    index = index == steps.count - 1 ? 0 : index + 1
                } label: {
                    Label(
                        index == steps.count - 1 ? "Restart" : "Next",
                        systemImage: index == steps.count - 1 ? "arrow.counterclockwise" : "chevron.right"
                    )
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
}
