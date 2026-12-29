import Foundation

struct TestCaseReport: Identifiable {
    let id: Int
    let name: String
    let passed: Bool
    let details: String
}

struct DashboardSnapshot {
    let exampleWinners: String
    let fullFestivalWinners: String
    let bottleneckSummary: String
    let testReports: [TestCaseReport]
    let fullLeaderboard: [LeaderboardEntry]
}

enum FestivalDataConfig {
    // Editable 10-participant turn order for Full Festival (Part 3)
    static let fullFestivalTurnOrder: [String] = [
        "Aida",
        "Daniyar",
        "Mira",
        "Nurlan",
        "Sanzhar",
        "Madina",
        "Timur",
        "Aruzhan",
        "Bekzat",
        "Kamila"
    ]

    // Editable dictionary of request arrays for Full Festival (Part 3)
    static let fullFestivalRequests: [String: [String]] = [
        "Aida":    ["C3", "T1", "S1", "A3"],
        "Daniyar": ["C3", "T3", "W3", "S2"],
        "Mira":    ["T1", "C1", "S3", "A3"],
        "Nurlan":  ["C1", "T1", "W1", "A1", "S2"],
        "Sanzhar": ["C3", "C1", "W1", "T2", "S1"],
        "Madina":  ["A1", "S3", "W2", "T2", "A3"],
        "Timur":   ["T3", "A1", "C2", "X9", "S1"],
        "Aruzhan": ["W1", "W1", "T3", "A2", "S2"],
        "Bekzat":  ["S3", "W3", "C2", "A2", "T2"],
        "Kamila":  ["W2", "A3", "S1", "W3", "A2"]
    ]
}

enum CampusQuestRunner {
    private static var cachedSnapshot: DashboardSnapshot?

    @discardableResult
    static func runAllOnce() -> DashboardSnapshot {
        if let existing = cachedSnapshot {
            return existing
        }
        let snapshot = executeAllSections()
        cachedSnapshot = snapshot
        return snapshot
    }

    static func executeAllSections() -> DashboardSnapshot {
        print("**********************************************************************")
        print("                 MIDTERM PROJECT: CAMPUS QUEST                        ")
        print("                  Team Namys | Group SE-2504                          ")
        print("**********************************************************************")

        let simulator = FestivalSimulator()

        // ------------------------------------------------------------------
        // PART 1 & PART 2: Catalogue & Polymorphic Scoring Check
        // ------------------------------------------------------------------
        let catalogue: [Activity] = ActivityCatalogue.makeActivities()
        print("\n>>> PART 1 & PART 2: CATALOGUE (\(catalogue.count) ACTIVITIES ACROSS 5 TYPES)")
        for activity in catalogue {
            print(
                String(
                    format: "  %-3s | %-18s | %-10s | Cost: %2d | Base: %2d | Total: %2d | Capacity: %d",
                    (activity.id as NSString).utf8String ?? activity.id,
                    (activity.name as NSString).utf8String ?? activity.name,
                    (activity.type.rawValue as NSString).utf8String ?? activity.type.rawValue,
                    activity.energyCost,
                    activity.basePoints,
                    activity.calculatePoints(),
                    activity.capacity
                )
            )
        }

        // ------------------------------------------------------------------
        // PART 4: Output Example (3 participants, original capacities)
        // ------------------------------------------------------------------
        let exampleOrder = ["Aida", "Daniyar", "Mira"]
        let exampleRequests: [String: [String]] = [
            "Aida":    ["W1", "W1", "X9", "C1", "C2", "W2"],
            "Daniyar": ["C1", "W2", "W1"],
            "Mira":    ["C2", "W1"]
        ]

        let exampleActivities = ActivityCatalogue.makeActivities(c1Capacity: 2)
        let exampleResult = simulator.run(
            title: "Part 4 — Output Example (Original Capacities)",
            activities: exampleActivities,
            turnOrder: exampleOrder,
            requestsByParticipant: exampleRequests,
            verbose: true
        )

        // ------------------------------------------------------------------
        // PART 5: What Happens If You Change the Order?
        // ------------------------------------------------------------------
        let part5Step1Activities = ActivityCatalogue.makeActivities(c1Capacity: 1)
        _ = simulator.run(
            title: "Part 5 (Step 1) — C1 Capacity = 1, Original Request Lists",
            activities: part5Step1Activities,
            turnOrder: exampleOrder,
            requestsByParticipant: exampleRequests,
            verbose: true
        )

        let updatedPart5Requests: [String: [String]] = [
            "Aida":    ["C1", "W1", "W2"],
            "Daniyar": ["C1", "W2", "W1"],
            "Mira":    ["C2", "W1"]
        ]

        let runAActivities = ActivityCatalogue.makeActivities(c1Capacity: 1)
        let runAResult = simulator.run(
            title: "Part 5 (Run 1: Aida before Daniyar, C1 Capacity = 1)",
            activities: runAActivities,
            turnOrder: ["Aida", "Daniyar", "Mira"],
            requestsByParticipant: updatedPart5Requests,
            verbose: true
        )

        let runBActivities = ActivityCatalogue.makeActivities(c1Capacity: 1)
        let runBResult = simulator.run(
            title: "Part 5 (Run 2: Daniyar before Aida, C1 Capacity = 1)",
            activities: runBActivities,
            turnOrder: ["Daniyar", "Aida", "Mira"],
            requestsByParticipant: updatedPart5Requests,
            verbose: true
        )

        // Pass a closure to the function comparing both runs (Assignment 4 requirement)
        let diffClosure: (ParticipantSummary, ParticipantSummary) -> String = { first, second in
            let pointDelta = second.points - first.points
            let energyDelta = second.energyLeft - first.energyLeft
            let pointSign = pointDelta >= 0 ? "+\(pointDelta)" : "\(pointDelta)"
            let energySign = energyDelta >= 0 ? "+\(energyDelta)" : "\(energyDelta)"
            return "\(first.name): Points \(first.points) -> \(second.points) (\(pointSign)), Energy \(first.energyLeft) -> \(second.energyLeft) (\(energySign))"
        }

        FestivalAnalytics.compareRuns(
            firstRun: runAResult,
            secondRun: runBResult,
            changeFormatter: diffClosure
        )

        // ------------------------------------------------------------------
        // FULL FESTIVAL: 10 Participants across 15 Activities + Extra Feature
        // ------------------------------------------------------------------
        let fullFestivalActivities = ActivityCatalogue.makeActivities(c1Capacity: 2)
        let fullResult = simulator.run(
            title: "Full Campus Festival (10 Participants, 15 Activities)",
            activities: fullFestivalActivities,
            turnOrder: FestivalDataConfig.fullFestivalTurnOrder,
            requestsByParticipant: FestivalDataConfig.fullFestivalRequests,
            verbose: true
        )

        FestivalAnalytics.printBottleneckReport(for: fullResult)

        // ------------------------------------------------------------------
        // PART 6: Automated Tests (6 Required Tests + 1 Extra Feature Test)
        // ------------------------------------------------------------------
        let testReports = runPart6Tests(simulator: simulator)

        let exampleBoard = FestivalAnalytics.buildLeaderboard(from: exampleResult)
        let exampleWinnersText = FestivalAnalytics.winners(from: exampleBoard)
            .map { "\($0.name) (\($0.points) pts)" }
            .joined(separator: ", ")

        let fullBoard = FestivalAnalytics.buildLeaderboard(from: fullResult)
        let fullWinnersText = FestivalAnalytics.winners(from: fullBoard)
            .map { "\($0.name) (\($0.points) pts)" }
            .joined(separator: ", ")

        let bottleneck = FestivalAnalytics.analyzeCapacityBottlenecks(in: fullResult).mostTurnedAway
        let bottleneckText: String
        if let top = bottleneck {
            bottleneckText = "\(top.activityID) (\(top.activityName)): +\(top.suggestedPlacesToAdd) place(s)"
        } else {
            bottleneckText = "No capacity bottlenecks"
        }

        return DashboardSnapshot(
            exampleWinners: exampleWinnersText,
            fullFestivalWinners: fullWinnersText,
            bottleneckSummary: bottleneckText,
            testReports: testReports,
            fullLeaderboard: fullBoard
        )
    }

    static func runPart6Tests(simulator: FestivalSimulator) -> [TestCaseReport] {
        print("\n**********************************************************************")
        print("                     PART 6: AUTOMATED TEST SUITE                     ")
        print("**********************************************************************")

        var reports: [TestCaseReport] = []

        // ------------------------------------------------------------------
        // TEST 1: Example (3 rejections + joint winners)
        // ------------------------------------------------------------------
        let t1Activities = ActivityCatalogue.makeActivities(c1Capacity: 2)
        let t1Requests: [String: [String]] = [
            "Aida":    ["W1", "W1", "X9", "C1", "C2", "W2"],
            "Daniyar": ["C1", "W2", "W1"],
            "Mira":    ["C2", "W1"]
        ]
        let t1Result = simulator.run(
            title: "Test 1 — Example Verification",
            activities: t1Activities,
            turnOrder: ["Aida", "Daniyar", "Mira"],
            requestsByParticipant: t1Requests,
            verbose: false
        )
        let aidaRejections = t1Result.logs
            .filter { $0.participantName == "Aida" && !$0.accepted }
            .compactMap { $0.rejectionError }
        let expectedRejections: [RequestError] = [
            .duplicateCompletion("W1"),
            .unknownID("X9"),
            .insufficientEnergy(required: 30, available: 25)
        ]
        let t1Board = FestivalAnalytics.buildLeaderboard(from: t1Result)
        let t1Winners = FestivalAnalytics.winners(from: t1Board).map { $0.name }
        let aidaSummary = t1Result.participantsByName["Aida"]
        let daniyarSummary = t1Result.participantsByName["Daniyar"]
        let miraSummary = t1Result.participantsByName["Mira"]

        let t1Passed = (aidaRejections == expectedRejections)
            && (t1Winners == ["Aida", "Daniyar"])
            && (aidaSummary?.points == 80 && aidaSummary?.energyLeft == 0)
            && (daniyarSummary?.points == 80 && daniyarSummary?.energyLeft == 0)
            && (miraSummary?.points == 40 && miraSummary?.energyLeft == 40)

        print("\n[TEST 1] Example (Three rejections & joint winners)")
        print("  Input: Turn order [Aida, Daniyar, Mira]; Aida=[W1,W1,X9,C1,C2,W2], Daniyar=[C1,W2,W1], Mira=[C2,W1]")
        print("  Expected: Aida rejections = [duplicate W1, unknown X9, insufficient energy C2]; Joint winners = [Aida, Daniyar] at 80 pts / 0 energy; Mira = 40 pts / 40 energy")
        print("  Actual:   Aida rejections = \(aidaRejections.map { $0.descriptionText }); Winners = \(t1Winners) (Aida \(aidaSummary?.points ?? -1)/\(aidaSummary?.energyLeft ?? -1), Daniyar \(daniyarSummary?.points ?? -1)/\(daniyarSummary?.energyLeft ?? -1), Mira \(miraSummary?.points ?? -1)/\(miraSummary?.energyLeft ?? -1))")
        print("  Status:   \(t1Passed ? "PASS" : "FAIL")")
        reports.append(TestCaseReport(id: 1, name: "Test 1: Example & 3 Rejections", passed: t1Passed, details: "Joint winners Aida & Daniyar (80 pts), 3 rejections verified"))

        // ------------------------------------------------------------------
        // TEST 2: Last place (Who gets C1, who wins, and recommendations)
        // ------------------------------------------------------------------
        let t2Requests: [String: [String]] = [
            "Aida":    ["C1", "W1", "W2"],
            "Daniyar": ["C1", "W2", "W1"],
            "Mira":    ["C2", "W1"]
        ]
        let t2ActFirst = ActivityCatalogue.makeActivities(c1Capacity: 1)
        let t2RunFirst = simulator.run(
            title: "Test 2A — Aida First",
            activities: t2ActFirst,
            turnOrder: ["Aida", "Daniyar", "Mira"],
            requestsByParticipant: t2Requests,
            verbose: false
        )
        let t2ActSecond = ActivityCatalogue.makeActivities(c1Capacity: 1)
        let t2RunSecond = simulator.run(
            title: "Test 2B — Daniyar First",
            activities: t2ActSecond,
            turnOrder: ["Daniyar", "Aida", "Mira"],
            requestsByParticipant: t2Requests,
            verbose: false
        )

        let run1C1Holder = t2RunFirst.logs.first { $0.activityID == "C1" && $0.accepted }?.participantName ?? "None"
        let run2C1Holder = t2RunSecond.logs.first { $0.activityID == "C1" && $0.accepted }?.participantName ?? "None"
        let run1Winner = FestivalAnalytics.winners(from: FestivalAnalytics.buildLeaderboard(from: t2RunFirst)).map { $0.name }
        let run2Winner = FestivalAnalytics.winners(from: FestivalAnalytics.buildLeaderboard(from: t2RunSecond)).map { $0.name }

        let daniyarRecsRun1 = t2RunFirst.participantsByName["Daniyar"].map {
            FestivalAnalytics.recommendActivities(for: $0, from: t2ActFirst).map { $0.id }
        } ?? []
        let aidaRecsRun1 = t2RunFirst.participantsByName["Aida"].map {
            FestivalAnalytics.recommendActivities(for: $0, from: t2ActFirst).map { $0.id }
        } ?? []

        let t2Passed = (run1C1Holder == "Aida" && run1Winner == ["Aida"])
            && (run2C1Holder == "Daniyar" && run2Winner == ["Daniyar"])
            && aidaRecsRun1.isEmpty
            && (daniyarRecsRun1 == ["T1", "T3", "S3"])

        print("\n[TEST 2] Last place (C1 capacity = 1, order swap & recommendations)")
        print("  Input: C1 capacity = 1; Aida=[C1,W1,W2], Daniyar=[C1,W2,W1], Mira=[C2,W1] in both orders")
        print("  Expected: Run 1 -> Aida gets C1 & wins (80 pts), Aida recs=[], Daniyar recs=[T1, T3, S3]; Run 2 -> Daniyar gets C1 & wins (80 pts)")
        print("  Actual:   Run 1 -> C1 holder=\(run1C1Holder), winner=\(run1Winner), Aida recs=\(aidaRecsRun1), Daniyar recs=\(daniyarRecsRun1); Run 2 -> C1 holder=\(run2C1Holder), winner=\(run2Winner)")
        print("  Status:   \(t2Passed ? "PASS" : "FAIL")")
        reports.append(TestCaseReport(id: 2, name: "Test 2: Last Place & Order Swap", passed: t2Passed, details: "Run 1 winner Aida, Run 2 winner Daniyar, recs [T1, T3, S3]"))

        // ------------------------------------------------------------------
        // TEST 3: Empty list
        // ------------------------------------------------------------------
        let t3Activities = ActivityCatalogue.makeActivities()
        let t3Result = simulator.run(
            title: "Test 3 — Empty Request List",
            activities: t3Activities,
            turnOrder: ["Alikhan"],
            requestsByParticipant: ["Alikhan": []],
            verbose: false
        )
        let alikhan = t3Result.participantsByName["Alikhan"]
        let t3Passed = (alikhan?.energyLeft == 100)
            && (alikhan?.points == 0)
            && (alikhan?.completedInOrder.isEmpty == true)

        print("\n[TEST 3] Empty list")
        print("  Input: Turn order [Alikhan], requests = [\"Alikhan\": []]")
        print("  Expected: Energy = 100, Points = 0, Completed = []")
        print("  Actual:   Energy = \(alikhan?.energyLeft ?? -1), Points = \(alikhan?.points ?? -1), Completed = \(alikhan?.completedInOrder ?? [])")
        print("  Status:   \(t3Passed ? "PASS" : "FAIL")")
        reports.append(TestCaseReport(id: 3, name: "Test 3: Empty Request List", passed: t3Passed, details: "100 energy, 0 points, 0 completed activities"))

        // ------------------------------------------------------------------
        // TEST 4: Scoring rules (Both outcomes for each new type via [Activity])
        // ------------------------------------------------------------------
        let scoringSamples: [Activity] = [
            SeminarActivity(id: "S1", name: "AI Keynote", energyCost: 20, basePoints: 15, capacity: 4, hasGuestSpeaker: true),
            SeminarActivity(id: "S2", name: "Study Skills Talk", energyCost: 15, basePoints: 12, capacity: 4, hasGuestSpeaker: false),
            TournamentActivity(id: "T1", name: "Esports Cup", energyCost: 35, basePoints: 25, capacity: 2, matchRounds: 3),
            TournamentActivity(id: "T2", name: "Chess Blitz", energyCost: 20, basePoints: 16, capacity: 3, matchRounds: 2),
            CreativeActivity(id: "A1", name: "Indie Music Booth", energyCost: 25, basePoints: 18, capacity: 2, studioZone: "Audio Room"),
            CreativeActivity(id: "A2", name: "Campus Mural Wall", energyCost: 30, basePoints: 16, capacity: 4, studioZone: "Main Courtyard")
        ]
        let expectedScores: [String: Int] = [
            "S1": 23, // 15 + 8 (hasGuestSpeaker == true)
            "S2": 12, // 12 + 0 (hasGuestSpeaker == false)
            "T1": 37, // 25 + 12 (matchRounds 3 >= 3)
            "T2": 16, // 16 + 0 (matchRounds 2 < 3)
            "A1": 24, // 18 + 6 (capacity 2 <= 2)
            "A2": 16  // 16 + 0 (capacity 4 > 2)
        ]
        var actualScores: [String: Int] = [:]
        var t4Passed = true
        print("\n[TEST 4] Scoring rules (Polymorphic calls through [Activity])")
        print("  Input: 6 activities across Seminar, Tournament, and Creative (with & without bonus)")
        for item in scoringSamples {
            let computed = item.calculatePoints()
            actualScores[item.id] = computed
            let exp = expectedScores[item.id] ?? -1
            if computed != exp {
                t4Passed = false
            }
            print("    Calc: \(item.scoringBreakdown()) | Expected: \(exp)")
        }
        print("  Expected: \(expectedScores)")
        print("  Actual:   \(actualScores)")
        print("  Status:   \(t4Passed ? "PASS" : "FAIL")")
        reports.append(TestCaseReport(id: 4, name: "Test 4: New Scoring Rules (With & Without Bonus)", passed: t4Passed, details: "S1=23/S2=12, T1=37/T2=16, A1=24/A2=16"))

        // ------------------------------------------------------------------
        // TEST 5: Tie-break (Same points -> more energy ranks higher; exact tie -> same rank alphabetical)
        // ------------------------------------------------------------------
        // Energy & Points design:
        //   - Diana completes C1: 40 pts, cost 45 -> 55 energy left
        //   - Baurzhan completes W3 (20 pts, cost 20) + A1 (24 pts? No: W1=25 + W2=15 = 40 pts, cost 30+25=55 -> 45 energy left)
        //   - Eldar completes C2 (15 pts, cost 30) + W1 (25 pts, cost 30) = 40 pts, cost 60 -> 40 energy left
        //   - Zarina completes W1 (25 pts, cost 30) -> 25 pts, 70 energy left ( Wait: W1 capacity is 3, already used by Baurzhan & Eldar, so 1 left! Let's use S3=26 pts, cost 25 -> 75 energy for both Zarina and Arman!)
        let t5Activities = ActivityCatalogue.makeActivities()
        let t5TurnOrder = ["Eldar", "Baurzhan", "Diana", "Zarina", "Arman"]
        let t5Requests: [String: [String]] = [
            "Diana":    ["C1"],         // 40 pts, 55 energy left -> Rank #1
            "Baurzhan": ["W1", "W2"],   // 40 pts, 45 energy left -> Rank #2
            "Eldar":    ["C2", "W1"],   // 40 pts, 40 energy left -> Rank #3
            "Zarina":   ["S3"],         // 26 pts, 75 energy left -> Rank #4 (Arman before Zarina alphabetically)
            "Arman":    ["S3"]          // 26 pts, 75 energy left -> Rank #4
        ]
        let t5Result = simulator.run(
            title: "Test 5 — Leaderboard Tie-Break",
            activities: t5Activities,
            turnOrder: t5TurnOrder,
            requestsByParticipant: t5Requests,
            verbose: false
        )
        let t5Board = FestivalAnalytics.buildLeaderboard(from: t5Result)
        let actualOrder = t5Board.map { "#\($0.rank) \($0.name)(\($0.points)p,\($0.energyLeft)e)" }
        let expectedOrder = [
            "#1 Diana(40p,55e)",
            "#2 Baurzhan(40p,45e)",
            "#3 Eldar(40p,40e)",
            "#4 Arman(26p,75e)",
            "#4 Zarina(26p,75e)"
        ]
        let t5Passed = (actualOrder == expectedOrder)

        print("\n[TEST 5] Tie-break (Higher energy wins score tie; exact tie shares rank alphabetically)")
        print("  Input: Diana=[C1] (40p/55e), Baurzhan=[W1,W2] (40p/45e), Eldar=[C2,W1] (40p/40e), Zarina=[S3] (26p/75e), Arman=[S3] (26p/75e)")
        print("  Expected: \(expectedOrder.joined(separator: ", "))")
        print("  Actual:   \(actualOrder.joined(separator: ", "))")
        print("  Status:   \(t5Passed ? "PASS" : "FAIL")")
        reports.append(TestCaseReport(id: 5, name: "Test 5: Tie-Break by Energy & Alphabet", passed: t5Passed, details: "Diana(55e) > Baurzhan(45e) > Eldar(40e); Arman & Zarina share #4"))

        // ------------------------------------------------------------------
        // TEST 6: Full festival (placesTaken + placesLeft == capacity for every activity)
        // ------------------------------------------------------------------
        let t6Activities = ActivityCatalogue.makeActivities()
        let t6Result = simulator.run(
            title: "Test 6 — Full Festival Capacity Invariant",
            activities: t6Activities,
            turnOrder: FestivalDataConfig.fullFestivalTurnOrder,
            requestsByParticipant: FestivalDataConfig.fullFestivalRequests,
            verbose: false
        )
        var t6Passed = (t6Result.capacitySummaries.count == 15)
        var mismatchList: [String] = []
        for summary in t6Result.capacitySummaries {
            let sumMatches = (summary.placesTaken + summary.placesLeft == summary.capacity)
            let boundsValid = (summary.placesTaken >= 0 && summary.placesLeft >= 0)
            if !sumMatches || !boundsValid {
                t6Passed = false
                mismatchList.append("\(summary.id): \(summary.placesTaken)+\(summary.placesLeft)!=\(summary.capacity)")
            }
        }

        print("\n[TEST 6] Full festival (placesTaken + placesLeft == capacity across all 15 activities)")
        print("  Input: 10 participants, 15 activities across 5 types")
        print("  Expected: All 15 activities satisfy placesTaken + placesLeft == capacity (0 mismatches)")
        print("  Actual:   Checked \(t6Result.capacitySummaries.count) activities, mismatches = \(mismatchList.count)")
        print("  Status:   \(t6Passed ? "PASS" : "FAIL")")
        reports.append(TestCaseReport(id: 6, name: "Test 6: Full Festival Capacity Invariant", passed: t6Passed, details: "All 15 activities satisfy taken + left == capacity"))

        // ------------------------------------------------------------------
        // TEST 7: Extra Feature (Capacity Bottleneck Planner without altering example)
        // ------------------------------------------------------------------
        let t7Activities = ActivityCatalogue.makeActivities(c1Capacity: 1)
        let t7Order = ["P1", "P2", "P3", "P4"]
        let t7Requests: [String: [String]] = [
            "P1": ["C1", "W2"],
            "P2": ["C1", "W2"],
            "P3": ["C1", "W2"],
            "P4": ["C1"]
        ]
        // C1 has capacity 1 -> P1 gets C1; P2, P3, P4 get turned away (3 rejections)
        // W2 has capacity 2 -> P1, P2 get W2; P3 gets turned away (1 rejection)
        let t7Result = simulator.run(
            title: "Test 7 — Extra Feature Bottleneck Planner",
            activities: t7Activities,
            turnOrder: t7Order,
            requestsByParticipant: t7Requests,
            verbose: false
        )
        let bottleneckAnalysis = FestivalAnalytics.analyzeCapacityBottlenecks(in: t7Result)
        let topBottleneck = bottleneckAnalysis.mostTurnedAway
        let t7Passed = (topBottleneck?.activityID == "C1")
            && (topBottleneck?.turnedAwayCount == 3)
            && (topBottleneck?.suggestedPlacesToAdd == 3)
            && (topBottleneck?.recommendedCapacity == 4)

        print("\n[TEST 7] Extra Feature — Capacity Bottleneck Planner")
        print("  Input: C1 capacity = 1 (4 requests), W2 capacity = 2 (3 requests)")
        print("  Expected: Top bottleneck = C1 with 3 turned away -> suggest +3 places (new capacity 4)")
        if let top = topBottleneck {
            print("  Actual:   Top bottleneck = \(top.activityID) with \(top.turnedAwayCount) turned away -> suggest +\(top.suggestedPlacesToAdd) places (new capacity \(top.recommendedCapacity))")
        } else {
            print("  Actual:   None")
        }
        print("  Status:   \(t7Passed ? "PASS" : "FAIL")")
        reports.append(TestCaseReport(id: 7, name: "Test 7: Extra Feature (Bottleneck Planner)", passed: t7Passed, details: "Detected C1 (3 turn-aways -> suggest +3 places)"))

        let passedCount = reports.filter { $0.passed }.count
        print("\n======================================================================")
        print("TEST SUITE SUMMARY: \(passedCount) / \(reports.count) TESTS PASSED")
        print("======================================================================\n")

        return reports
    }
}
