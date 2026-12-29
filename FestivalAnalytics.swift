import Foundation

struct RecommendedActivity: Equatable {
    let id: String
    let name: String
    let type: ActivityType
    let totalPoints: Int
    let energyCost: Int
    let placesLeft: Int
}

struct LeaderboardEntry: Equatable {
    let rank: Int
    let name: String
    let points: Int
    let energyLeft: Int
    let completedIDs: [String]
}

struct BottleneckSuggestion: Equatable {
    let activityID: String
    let activityName: String
    let currentCapacity: Int
    let turnedAwayCount: Int
    let suggestedPlacesToAdd: Int

    var recommendedCapacity: Int {
        return currentCapacity + suggestedPlacesToAdd
    }
}

enum FestivalAnalytics {
    static func recommendActivities(
        for participant: ParticipantSummary,
        from activities: [Activity],
        limit: Int = 3
    ) -> [RecommendedActivity] {
        let eligible = activities.filter { activity in
            !participant.completedSet.contains(activity.id)
                && !activity.isFull
                && activity.energyCost <= participant.energyLeft
        }

        let ordered = eligible.sorted { first, second in
            let firstScore = first.calculatePoints()
            let secondScore = second.calculatePoints()
            if firstScore != secondScore {
                return firstScore > secondScore
            }
            return first.id < second.id
        }

        return Array(ordered.prefix(limit)).map { activity in
            RecommendedActivity(
                id: activity.id,
                name: activity.name,
                type: activity.type,
                totalPoints: activity.calculatePoints(),
                energyCost: activity.energyCost,
                placesLeft: activity.placesLeft
            )
        }
    }

    static func explainEmptyRecommendations(
        for participant: ParticipantSummary,
        from activities: [Activity]
    ) -> String {
        let uncompleted = activities.filter { !participant.completedSet.contains($0.id) }
        if uncompleted.isEmpty {
            return "Empty list: \(participant.name) already completed every activity in the festival."
        }

        let openActivities = uncompleted.filter { !$0.isFull }
        if openActivities.isEmpty {
            return "Empty list: all remaining uncompleted activities are full (0 places left)."
        }

        let minEnergyRequired = openActivities.map { $0.energyCost }.min() ?? 0
        return "Empty list: \(participant.name) has \(participant.energyLeft) energy left, below the minimum \(minEnergyRequired) energy needed for any open uncompleted activity."
    }

    static func buildLeaderboard(from result: SimulationResult) -> [LeaderboardEntry] {
        let summaries = Array(result.participantsByName.values)

        let sortedSummaries = summaries.sorted { lhs, rhs in
            if lhs.points != rhs.points {
                return lhs.points > rhs.points
            }
            if lhs.energyLeft != rhs.energyLeft {
                return lhs.energyLeft > rhs.energyLeft
            }
            return lhs.name < rhs.name
        }

        var leaderboard: [LeaderboardEntry] = []
        for (index, summary) in sortedSummaries.enumerated() {
            let assignedRank: Int
            if index > 0 {
                let previous = sortedSummaries[index - 1]
                if summary.points == previous.points && summary.energyLeft == previous.energyLeft {
                    assignedRank = leaderboard[index - 1].rank
                } else {
                    assignedRank = index + 1
                }
            } else {
                assignedRank = 1
            }

            leaderboard.append(
                LeaderboardEntry(
                    rank: assignedRank,
                    name: summary.name,
                    points: summary.points,
                    energyLeft: summary.energyLeft,
                    completedIDs: summary.completedInOrder
                )
            )
        }

        return leaderboard
    }

    static func winners(from leaderboard: [LeaderboardEntry]) -> [LeaderboardEntry] {
        return leaderboard.filter { $0.rank == 1 }
    }

    static func compareRuns(
        firstRun: SimulationResult,
        secondRun: SimulationResult,
        changeFormatter: (ParticipantSummary, ParticipantSummary) -> String
    ) {
        let board1 = buildLeaderboard(from: firstRun)
        let board2 = buildLeaderboard(from: secondRun)

        let winners1 = winners(from: board1).map { "\($0.name) (\($0.points) pts, \($0.energyLeft) energy)" }.joined(separator: ", ")
        let winners2 = winners(from: board2).map { "\($0.name) (\($0.points) pts, \($0.energyLeft) energy)" }.joined(separator: ", ")

        print("\n================ ORDER COMPARISON ================")
        print("Run 1 (\(firstRun.title)) Winner(s): \(winners1)")
        print("Run 2 (\(secondRun.title)) Winner(s): \(winners2)")
        print("--------------------------------------------------")
        print("Participant score & energy changes (Run 1 -> Run 2):")

        let allNames = Set(firstRun.turnOrder).union(secondRun.turnOrder).sorted()
        for name in allNames {
            if let summary1 = firstRun.participantsByName[name],
               let summary2 = secondRun.participantsByName[name] {
                print("  " + changeFormatter(summary1, summary2))
            }
        }
        print("==================================================")
    }

    // Additional Feature: Capacity Bottleneck & Waitlist Demand Analyzer
    static func analyzeCapacityBottlenecks(
        in result: SimulationResult
    ) -> (mostTurnedAway: BottleneckSuggestion?, allBottlenecks: [BottleneckSuggestion]) {
        var fullRejectionsByID: [String: Int] = [:]

        for log in result.logs {
            if case .activityFull(let id)? = log.rejectionError {
                fullRejectionsByID[id, default: 0] += 1
            }
        }

        var capacityByID: [String: ActivityCapacitySummary] = [:]
        for item in result.capacitySummaries {
            capacityByID[item.id] = item
        }

        let suggestions: [BottleneckSuggestion] = fullRejectionsByID.compactMap { id, count in
            guard let info = capacityByID[id], count > 0 else { return nil }
            return BottleneckSuggestion(
                activityID: id,
                activityName: info.name,
                currentCapacity: info.capacity,
                turnedAwayCount: count,
                suggestedPlacesToAdd: count
            )
        }.sorted { lhs, rhs in
            if lhs.turnedAwayCount != rhs.turnedAwayCount {
                return lhs.turnedAwayCount > rhs.turnedAwayCount
            }
            return lhs.activityID < rhs.activityID
        }

        return (suggestions.first, suggestions)
    }

    static func printBottleneckReport(for result: SimulationResult) {
        let analysis = analyzeCapacityBottlenecks(in: result)
        print("\n--- Extra Feature: Capacity Bottleneck Planner (\(result.title)) ---")
        guard let top = analysis.mostTurnedAway else {
            print("No participants were turned away due to full activities. Current capacities are sufficient.")
            return
        }

        print("Most congested activity: \(top.activityID) (\(top.activityName))")
        print("  Turned away: \(top.turnedAwayCount) request(s) | Current capacity: \(top.currentCapacity) -> Suggested new capacity: \(top.recommendedCapacity) (+\(top.suggestedPlacesToAdd) place(s))")

        if analysis.allBottlenecks.count > 1 {
            print("All activities with full-capacity rejections:")
            for item in analysis.allBottlenecks {
                print("  - \(item.activityID) (\(item.activityName)): turned away \(item.turnedAwayCount), add +\(item.suggestedPlacesToAdd) place(s) (\(item.currentCapacity) -> \(item.recommendedCapacity))")
            }
        }
    }

    static func printFullReport(for result: SimulationResult, activities: [Activity]) {
        print("\n======================================================================")
        print("SIMULATION: \(result.title)")
        print("Turn Order: \(result.turnOrder.joined(separator: " -> "))")
        print("======================================================================")

        // 1. Activity Log
        print("\n[1] ACTIVITY LOG")
        if result.logs.isEmpty {
            print("  (No requests submitted)")
        } else {
            for entry in result.logs {
                print("  " + entry.formattedLine())
            }
        }

        // 2. Participant Results & Activity Capacities
        print("\n[2] PARTICIPANT RESULTS")
        for name in result.turnOrder {
            guard let summary = result.participantsByName[name] else { continue }
            let completedText = summary.completedInOrder.isEmpty
                ? "None"
                : summary.completedInOrder.joined(separator: ", ")

            let typeBreakdown = ActivityType.allCases.map { type in
                let count = summary.countByType[type, default: 0]
                let pts = summary.pointsByType[type, default: 0]
                return "\(type.rawValue): \(count) (\(pts) pts)"
            }.joined(separator: " | ")

            print("  - \(summary.name): Points = \(summary.points) | Energy left = \(summary.energyLeft)")
            print("      Completed in order: [\(completedText)]")
            print("      Totals by type: \(typeBreakdown)")
        }

        print("\n[2b] ACTIVITY CAPACITY STATUS")
        for item in result.capacitySummaries {
            print(
                String(
                    format: "  - %-3s | %-18s | %-10s | Taken: %d / %d | Remaining: %d",
                    (item.id as NSString).utf8String ?? item.id,
                    (item.name as NSString).utf8String ?? item.name,
                    (item.type.rawValue as NSString).utf8String ?? item.type.rawValue,
                    item.placesTaken,
                    item.capacity,
                    item.placesLeft
                )
            )
        }

        // 3. Recommendations
        print("\n[3] RECOMMENDATIONS (Up to 3 per participant)")
        for name in result.turnOrder {
            guard let summary = result.participantsByName[name] else { continue }
            let recs = recommendActivities(for: summary, from: activities, limit: 3)
            if recs.isEmpty {
                let explanation = explainEmptyRecommendations(for: summary, from: activities)
                print("  - \(summary.name): \(explanation)")
            } else {
                let recText = recs.map { rec in
                    "\(rec.id) (\(rec.name): \(rec.totalPoints) pts, cost \(rec.energyCost), \(rec.placesLeft) left)"
                }.joined(separator: "; ")
                print("  - \(summary.name): \(recText)")
            }
        }

        // 4. Leaderboard
        let leaderboard = buildLeaderboard(from: result)
        print("\n[4] LEADERBOARD")
        for entry in leaderboard {
            print(
                String(
                    format: "  #%d | %-10s | Points: %3d | Energy left: %3d | Completed: [%@]",
                    entry.rank,
                    (entry.name as NSString).utf8String ?? entry.name,
                    entry.points,
                    entry.energyLeft,
                    entry.completedIDs.joined(separator: ", ")
                )
            )
        }

        let topWinners = winners(from: leaderboard)
        if topWinners.isEmpty {
            print("  Winners: None")
        } else if topWinners.count == 1, let sole = topWinners.first {
            print("  WINNER: \(sole.name) with \(sole.points) points and \(sole.energyLeft) energy left!")
        } else {
            let names = topWinners.map { $0.name }.joined(separator: ", ")
            let pts = topWinners.first?.points ?? 0
            let energy = topWinners.first?.energyLeft ?? 0
            print("  JOINT WINNERS (Rank #1): \(names) — tied with \(pts) points and \(energy) energy left!")
        }
    }
}
