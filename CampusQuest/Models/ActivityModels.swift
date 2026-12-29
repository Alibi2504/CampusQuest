import Foundation

enum ActivityType: String, CaseIterable {
    case workshop = "Workshop"
    case challenge = "Challenge"
    case seminar = "Seminar"
    case tournament = "Tournament"
    case creative = "Creative"
}

protocol Scorable {
    var basePoints: Int { get }
    func calculatePoints() -> Int
}

class Activity: Scorable {
    let id: String
    let name: String
    let type: ActivityType
    let energyCost: Int
    let basePoints: Int
    let capacity: Int
    private(set) var placesLeft: Int

    var placesTaken: Int {
        return capacity - placesLeft
    }

    var isFull: Bool {
        return placesLeft <= 0
    }

    init(
        id: String,
        name: String,
        type: ActivityType,
        energyCost: Int,
        basePoints: Int,
        capacity: Int
    ) {
        precondition(!id.isEmpty && id != "X9", "Activity ID must be non-empty and X9 is reserved.")
        precondition(energyCost > 0, "Energy cost must be a positive integer.")
        precondition(basePoints >= 0, "Base points cannot be negative.")
        precondition(capacity > 0, "Capacity must be a positive integer.")

        self.id = id
        self.name = name
        self.type = type
        self.energyCost = energyCost
        self.basePoints = basePoints
        self.capacity = capacity
        self.placesLeft = capacity
    }

    func calculatePoints() -> Int {
        return basePoints
    }

    func takePlace() {
        guard placesLeft > 0 else { return }
        placesLeft -= 1
    }

    func resetCapacity() {
        placesLeft = capacity
    }

    func scoringBreakdown() -> String {
        let total = calculatePoints()
        let bonus = total - basePoints
        return "\(id) (\(name), \(type.rawValue)): base \(basePoints) + bonus \(bonus) = \(total) pts"
    }
}

class WorkshopActivity: Activity {
    init(id: String, name: String, energyCost: Int, basePoints: Int, capacity: Int) {
        super.init(
            id: id,
            name: name,
            type: .workshop,
            energyCost: energyCost,
            basePoints: basePoints,
            capacity: capacity
        )
    }

    override func calculatePoints() -> Int {
        return basePoints + 5
    }
}

class ChallengeActivity: Activity {
    init(id: String, name: String, energyCost: Int, basePoints: Int, capacity: Int) {
        super.init(
            id: id,
            name: name,
            type: .challenge,
            energyCost: energyCost,
            basePoints: basePoints,
            capacity: capacity
        )
    }

    override func calculatePoints() -> Int {
        if energyCost >= 40 {
            return basePoints + 10
        } else {
            return basePoints
        }
    }
}

class SeminarActivity: Activity {
    let hasGuestSpeaker: Bool

    init(
        id: String,
        name: String,
        energyCost: Int,
        basePoints: Int,
        capacity: Int,
        hasGuestSpeaker: Bool
    ) {
        self.hasGuestSpeaker = hasGuestSpeaker
        super.init(
            id: id,
            name: name,
            type: .seminar,
            energyCost: energyCost,
            basePoints: basePoints,
            capacity: capacity
        )
    }

    override func calculatePoints() -> Int {
        return hasGuestSpeaker ? (basePoints + 8) : basePoints
    }
}

class TournamentActivity: Activity {
    let matchRounds: Int

    init(
        id: String,
        name: String,
        energyCost: Int,
        basePoints: Int,
        capacity: Int,
        matchRounds: Int
    ) {
        self.matchRounds = matchRounds
        super.init(
            id: id,
            name: name,
            type: .tournament,
            energyCost: energyCost,
            basePoints: basePoints,
            capacity: capacity
        )
    }

    override func calculatePoints() -> Int {
        return matchRounds >= 3 ? (basePoints + 12) : basePoints
    }
}

class CreativeActivity: Activity {
    let studioZone: String

    init(
        id: String,
        name: String,
        energyCost: Int,
        basePoints: Int,
        capacity: Int,
        studioZone: String
    ) {
        self.studioZone = studioZone
        super.init(
            id: id,
            name: name,
            type: .creative,
            energyCost: energyCost,
            basePoints: basePoints,
            capacity: capacity
        )
    }

    override func calculatePoints() -> Int {
        return capacity <= 2 ? (basePoints + 6) : basePoints
    }
}

enum ActivityCatalogue {
    static func makeActivities(c1Capacity: Int = 2) -> [Activity] {
        return [
            // Required 4 activities from Part 1
            WorkshopActivity(id: "W1", name: "Swift Sprint", energyCost: 30, basePoints: 20, capacity: 3),
            ChallengeActivity(id: "C1", name: "Robot Race", energyCost: 45, basePoints: 30, capacity: c1Capacity),
            WorkshopActivity(id: "W2", name: "Photo Lab", energyCost: 25, basePoints: 10, capacity: 2),
            ChallengeActivity(id: "C2", name: "Campus Quiz", energyCost: 30, basePoints: 15, capacity: 2),

            // Additional Workshop & Challenge
            WorkshopActivity(id: "W3", name: "UI Design Jam", energyCost: 20, basePoints: 15, capacity: 3),
            ChallengeActivity(id: "C3", name: "Hackathon Blitz", energyCost: 50, basePoints: 35, capacity: 2),

            // New Type 1: Seminar (bonus +8 when hasGuestSpeaker == true)
            SeminarActivity(id: "S1", name: "AI Keynote", energyCost: 20, basePoints: 15, capacity: 4, hasGuestSpeaker: true),
            SeminarActivity(id: "S2", name: "Study Skills Talk", energyCost: 15, basePoints: 12, capacity: 4, hasGuestSpeaker: false),
            SeminarActivity(id: "S3", name: "Cloud Tech Talk", energyCost: 25, basePoints: 18, capacity: 3, hasGuestSpeaker: true),

            // New Type 2: Tournament (bonus +12 when matchRounds >= 3)
            TournamentActivity(id: "T1", name: "Esports Cup", energyCost: 35, basePoints: 25, capacity: 2, matchRounds: 3),
            TournamentActivity(id: "T2", name: "Chess Blitz", energyCost: 20, basePoints: 16, capacity: 3, matchRounds: 2),
            TournamentActivity(id: "T3", name: "Table Tennis Open", energyCost: 40, basePoints: 22, capacity: 2, matchRounds: 4),

            // New Type 3: Creative (bonus +6 when capacity <= 2)
            CreativeActivity(id: "A1", name: "Indie Music Booth", energyCost: 25, basePoints: 18, capacity: 2, studioZone: "Audio Room"),
            CreativeActivity(id: "A2", name: "Campus Mural Wall", energyCost: 30, basePoints: 16, capacity: 4, studioZone: "Main Courtyard"),
            CreativeActivity(id: "A3", name: "Podcast Studio", energyCost: 15, basePoints: 10, capacity: 2, studioZone: "Media Lab")
        ]
    }

    static func makeLookupDictionary(from activities: [Activity]) -> [String: Activity] {
        var lookup: [String: Activity] = [:]
        for activity in activities {
            lookup[activity.id] = activity
        }
        return lookup
    }
}
