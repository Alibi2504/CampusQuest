# Campus Quest — Campus Festival Simulator

**Course:** iOS Development (Midterm Project)  
**Team:** Namys (`SE-2504`, 2-member team covering all four parts)  
**Members:**
- **Shyngyskhan Zharylgassyn** (`@Chinazeshh`) — `Models/ActivityModels.swift`, `Tests/CampusQuestRunner.swift`, `App/CampusQuestApp.swift`, `App/ContentView.swift`
- **Alibi Ramazan** (`@Alibi2504`) — `Engine/FestivalSimulator.swift`, `Analytics/FestivalAnalytics.swift`

## Project Structure

- `CampusQuest.xcodeproj` — Xcode iOS App project (iOS 17.0+, Swift 5/6).
- `CampusQuest/Models/ActivityModels.swift` — `ActivityType`, `Scorable` protocol, `Activity` base class with `private(set)` capacity tracking, 5 subclasses (`WorkshopActivity`, `ChallengeActivity`, `SeminarActivity`, `TournamentActivity`, `CreativeActivity`), and 15-activity catalogue (`X9` reserved).
- `CampusQuest/Engine/FestivalSimulator.swift` — `RequestError` enum (`Error`), `Participant` class with `private(set)` energy/points and `Set<String>` completed IDs, result structs, `throws`/`do-catch` validation in required 4-step order, and round-by-round simulator.
- `CampusQuest/Analytics/FestivalAnalytics.swift` — Functional recommendations (`filter`, `sorted`, `map`), empty-list explanations, leaderboard with energy & alphabetical tie-breakers, closure-based run comparison, and Capacity Bottleneck Planner (extra feature).
- `CampusQuest/Tests/CampusQuestRunner.swift` — Runs Part 4 Output Example, Part 5 Order Comparison, Full 10-Participant Festival, and Part 6 Tests 1–7 on app launch.

## How to Run

1. Open `CampusQuest.xcodeproj` in **Xcode 16+**.
2. Select any **iPhone Simulator** target (e.g., iPhone 16) and press **Cmd + R**.
3. Open the **Xcode Debug Console** (`Cmd + Shift + Y`) to inspect all simulation logs, leaderboards, recommendations, capacity checks, and automated test results (`7 / 7 TESTS PASSED`).
4. To test custom participant lists or capacities, edit `FestivalDataConfig` in `CampusQuestRunner.swift` or `ActivityCatalogue.makeActivities` in `ActivityModels.swift`.
