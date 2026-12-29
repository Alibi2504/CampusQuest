import Foundation

enum RequestError: Error, Equatable {
    case unknownID(String)
    case duplicateCompletion(String)
    case activityFull(String)
    case insufficientEnergy(required: Int, available: Int)

    var descriptionText: String {
        switch self {
        case .unknownID(let id):
            return "Unknown activity ID '\(id)'"
        case .duplicateCompletion(let id):
            return "Duplicate completion of '\(id)'"
        case .activityFull(let id):
            return "Activity '\(id)' is full"
        case .insufficientEnergy(let required, let available):
            return "Insufficient energy (needs \(required), has \(available))"
        }
    }
}

class Participant {
    static let startingEnergy = 100

    let name: String
    private(set) var energy: Int
    private(set) var points: Int
    private(set) var completedIDs: Set<String>
    private(set) var completedInOrder: [String]
    private(set) var countByType: [ActivityType: Int]
    private(set) var pointsByType: [ActivityType: Int]

    init(name: String, initialEnergy: Int = Participant.startingEnergy) {
        self.name = name
        self.energy = initialEnergy
        self.points = 0
        self.completedIDs = []
        self.completedInOrder = []
        self.countByType = [:]
        self.pointsByType = [:]
    }

    @discardableResult
    func complete(_ activity: Activity) -> Int {
        let earnedPoints = activity.calculatePoints()
        energy -= activity.energyCost
        points += earnedPoints
        completedIDs.insert(activity.id)
        completedInOrder.append(activity.id)
        countByType[activity.type, default: 0] += 1
        pointsByType[activity.type, default: 0] += earnedPoints
        activity.takePlace()
        return earnedPoints
    }

    func reset() {
        energy = Participant.startingEnergy
        points = 0
        completedIDs.removeAll()
        completedInOrder.removeAll()
        countByType.removeAll()
        pointsByType.removeAll()
    }

    func makeSummary() -> ParticipantSummary {
        return ParticipantSummary(
            name: name,
            completedInOrder: completedInOrder,
            completedSet: completedIDs,
            countByType: countByType,
            pointsByType: pointsByType,
            points: points,
            energyLeft: energy
        )
    }
}

struct RequestLogEntry {
    let round: Int
    let participantName: String
    let activityID: String
    let accepted: Bool
    let rejectionError: RequestError?
    let pointsEarned: Int
    let energyLeft: Int
    let availablePlaces: Int?

    func formattedLine() -> String {
        let status = accepted ? "ACCEPTED" : "REJECTED"
        let placesText: String
        if let places = availablePlaces {
            placesText = "\(places)"
        } else {
            placesText = "N/A (ID not found)"
        }

        if accepted {
            return String(
                format: "Round %d | %-9s | ID: %-3s | %-8s | +%d pts | Energy left: %3d | Places left: %@",
                round,
                (participantName as NSString).utf8String ?? participantName,
                (activityID as NSString).utf8String ?? activityID,
                (status as NSString).utf8String ?? status,
                pointsEarned,
                energyLeft,
                placesText
            )
        } else {
            let reason = rejectionError?.descriptionText ?? "Rejected"
            return String(
                format: "Round %d | %-9s | ID: %-3s | %-8s | Reason: %-43s | +0 pts | Energy left: %3d | Places left: %@",
                round,
                (participantName as NSString).utf8String ?? participantName,
                (activityID as NSString).utf8String ?? activityID,
                (status as NSString).utf8String ?? status,
                (reason as NSString).utf8String ?? reason,
                energyLeft,
                placesText
            )
        }
    }
}

struct ParticipantSummary {
    let name: String
    let completedInOrder: [String]
    let completedSet: Set<String>
    let countByType: [ActivityType: Int]
    let pointsByType: [ActivityType: Int]
    let points: Int
    let energyLeft: Int
}

struct ActivityCapacitySummary {
    let id: String
    let name: String
    let type: ActivityType
    let capacity: Int
    let placesTaken: Int
    let placesLeft: Int
}

struct SimulationResult {
    let title: String
    let turnOrder: [String]
    let logs: [RequestLogEntry]
    let participantsByName: [String: ParticipantSummary]
    let capacitySummaries: [ActivityCapacitySummary]
}

class FestivalSimulator {
    func validateRequest(
        activityID: String,
        for participant: Participant,
        in lookup: [String: Activity]
    ) throws -> Activity {
        // 1. Unknown ID
        guard let activity = lookup[activityID] else {
            throw RequestError.unknownID(activityID)
        }

        // 2. Duplicate completion by this participant
        guard !participant.completedIDs.contains(activityID) else {
            throw RequestError.duplicateCompletion(activityID)
        }

        // 3. Full activity
        guard !activity.isFull else {
            throw RequestError.activityFull(activityID)
        }

        // 4. Insufficient energy (exact balance is allowed)
        guard participant.energy >= activity.energyCost else {
            throw RequestError.insufficientEnergy(
                required: activity.energyCost,
                available: participant.energy
            )
        }

        return activity
    }

    func resetState(activities: [Activity], participants: [String: Participant]) {
        for activity in activities {
            activity.resetCapacity()
        }
        for participant in participants.values {
            participant.reset()
        }
    }

    func run(
        title: String,
        activities: [Activity],
        turnOrder: [String],
        requestsByParticipant: [String: [String]],
        verbose: Bool = true
    ) -> SimulationResult {
        let lookup = ActivityCatalogue.makeLookupDictionary(from: activities)

        var participants: [String: Participant] = [:]
        for name in turnOrder {
            participants[name] = Participant(name: name)
        }

        resetState(activities: activities, participants: participants)

        var maxRounds = 0
        for name in turnOrder {
            let count = requestsByParticipant[name]?.count ?? 0
            if count > maxRounds {
                maxRounds = count
            }
        }

        var logs: [RequestLogEntry] = []

        if maxRounds > 0 {
            for roundIndex in 0..<maxRounds {
                let roundNumber = roundIndex + 1

                for name in turnOrder {
                    guard let participant = participants[name],
                          let requestList = requestsByParticipant[name],
                          roundIndex < requestList.count else {
                        continue
                    }

                    let requestedID = requestList[roundIndex]

                    do {
                        let validActivity = try validateRequest(
                            activityID: requestedID,
                            for: participant,
                            in: lookup
                        )
                        let earned = participant.complete(validActivity)
                        let entry = RequestLogEntry(
                            round: roundNumber,
                            participantName: name,
                            activityID: requestedID,
                            accepted: true,
                            rejectionError: nil,
                            pointsEarned: earned,
                            energyLeft: participant.energy,
                            availablePlaces: validActivity.placesLeft
                        )
                        logs.append(entry)
                    } catch let requestError as RequestError {
                        let existingPlaces = lookup[requestedID]?.placesLeft
                        let entry = RequestLogEntry(
                            round: roundNumber,
                            participantName: name,
                            activityID: requestedID,
                            accepted: false,
                            rejectionError: requestError,
                            pointsEarned: 0,
                            energyLeft: participant.energy,
                            availablePlaces: existingPlaces
                        )
                        logs.append(entry)
                    } catch {
                        let existingPlaces = lookup[requestedID]?.placesLeft
                        let entry = RequestLogEntry(
                            round: roundNumber,
                            participantName: name,
                            activityID: requestedID,
                            accepted: false,
                            rejectionError: nil,
                            pointsEarned: 0,
                            energyLeft: participant.energy,
                            availablePlaces: existingPlaces
                        )
                        logs.append(entry)
                    }
                }
            }
        }

        var summariesByName: [String: ParticipantSummary] = [:]
        for name in turnOrder {
            if let participant = participants[name] {
                summariesByName[name] = participant.makeSummary()
            }
        }

        let capacitySummaries = activities.map { activity in
            ActivityCapacitySummary(
                id: activity.id,
                name: activity.name,
                type: activity.type,
                capacity: activity.capacity,
                placesTaken: activity.placesTaken,
                placesLeft: activity.placesLeft
            )
        }

        let result = SimulationResult(
            title: title,
            turnOrder: turnOrder,
            logs: logs,
            participantsByName: summariesByName,
            capacitySummaries: capacitySummaries
        )

        if verbose {
            FestivalAnalytics.printFullReport(for: result, activities: activities)
        }

        return result
    }
}
