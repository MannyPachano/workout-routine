import SwiftUI
import UIKit
import UserNotifications

enum GoalLevel: String, Codable {
    case full
    case min
}

// Everything the app saves, kept on the phone in UserDefaults.
final class Store: ObservableObject {
    @Published var done: Set<String> {
        didSet { save(done, key: Self.workoutKey) }
    }
    @Published var goalLog: [String: [String: GoalLevel]] {
        didSet { save(goalLog, key: Self.goalsKey) }
    }
    @Published var restEnd: Date? = nil

    private static let workoutKey = "workout-progress-v1"
    private static let goalsKey = "goals-v1"

    init() {
        done = Self.load(Set<String>.self, key: Self.workoutKey) ?? []
        goalLog = Self.load([String: [String: GoalLevel]].self, key: Self.goalsKey) ?? [:]
    }

    // MARK: Workout

    static func setKey(day: Int, section: Int, block: Int, set: Int) -> String {
        "d\(day)-\(section)-\(block)-\(set)"
    }

    func toggle(_ key: String, rest: Int) {
        if done.contains(key) {
            done.remove(key)
        } else {
            done.insert(key)
            if rest > 0 { startRest(rest) }
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func progress(_ day: WorkoutDay) -> (done: Int, total: Int) {
        var d = 0
        var t = 0
        for (si, section) in day.sections.enumerated() {
            for (bi, block) in section.blocks.enumerated() where block.weightPerSet > 0 {
                for i in 0..<block.setCount {
                    t += block.weightPerSet
                    if done.contains(Self.setKey(day: day.n, section: si, block: bi, set: i)) {
                        d += block.weightPerSet
                    }
                }
            }
        }
        return (d, t)
    }

    func resetDay(_ n: Int) {
        done = done.filter { !$0.hasPrefix("d\(n)-") }
    }

    // MARK: Rest timer

    func startRest(_ seconds: Int) {
        restEnd = Date().addingTimeInterval(TimeInterval(seconds))
        scheduleRestAlert()
    }

    func addRest(_ seconds: Int) {
        let base = max(restEnd ?? Date(), Date())
        restEnd = base.addingTimeInterval(TimeInterval(seconds))
        scheduleRestAlert()
    }

    func skipRest() {
        restEnd = nil
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["rest"])
    }

    func requestNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    // Alerts you when rest is over, even with the phone locked.
    private func scheduleRestAlert() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["rest"])
        guard let end = restEnd else { return }
        let interval = end.timeIntervalSinceNow
        guard interval > 1 else { return }
        let content = UNMutableNotificationContent()
        content.title = "Rest is over"
        content.body = "Time for your next set."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        center.add(UNNotificationRequest(identifier: "rest", content: content, trigger: trigger))
    }

    // MARK: Goals

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func dayKey(_ date: Date) -> String { dayFormatter.string(from: date) }

    func level(_ goal: String, on date: Date) -> GoalLevel? {
        goalLog[Self.dayKey(date)]?[goal]
    }

    func setLevel(_ goal: String, _ level: GoalLevel, on date: Date) {
        let key = Self.dayKey(date)
        var day = goalLog[key] ?? [:]
        day[goal] = day[goal] == level ? nil : level
        goalLog[key] = day.isEmpty ? nil : day
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    // Days in a row with the goal done (full or minimum), counting today only once it's done.
    func streak(_ goal: String, now: Date) -> Int {
        let cal = Calendar.current
        var date = now
        if level(goal, on: date) == nil {
            date = cal.date(byAdding: .day, value: -1, to: date) ?? date
        }
        var n = 0
        while level(goal, on: date) != nil {
            n += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: date) else { break }
            date = prev
        }
        return n
    }

    // MARK: Saving

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
