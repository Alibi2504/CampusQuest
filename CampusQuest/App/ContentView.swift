import SwiftUI

struct ContentView: View {
    let snapshot: DashboardSnapshot

    var body: some View {
        NavigationStack {
            List {
                Section("Simulator Status") {
                    Label("Printed full output to Xcode Console on launch", systemImage: "terminal.fill")
                        .foregroundStyle(.green)
                    LabeledContent("Example Winners", value: snapshot.exampleWinners)
                    LabeledContent("Festival Winner", value: snapshot.fullFestivalWinners)
                    LabeledContent("Top Bottleneck", value: snapshot.bottleneckSummary)
                }

                Section("Part 6 Automated Tests") {
                    ForEach(snapshot.testReports) { report in
                        HStack {
                            Image(systemName: report.passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundStyle(report.passed ? .green : .red)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(report.name)
                                    .font(.subheadline.weight(.semibold))
                                Text(report.details)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section("Full Festival Leaderboard (10 Participants)") {
                    ForEach(snapshot.fullLeaderboard, id: \.name) { entry in
                        HStack {
                            Text("#\(entry.rank)")
                                .font(.headline)
                                .frame(width: 34, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.name)
                                    .font(.body.weight(.medium))
                                Text("Completed: \(entry.completedIDs.joined(separator: ", "))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(entry.points) pts")
                                    .font(.subheadline.weight(.bold))
                                Text("\(entry.energyLeft) energy")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Campus Quest")
        }
    }
}
