import Foundation

// MARK: - Workout

struct Move: Hashable {
    let name: String
    let reps: [String]
}

enum BlockKind: Hashable {
    case straight(name: String, reps: [String], note: String?, extra: Bool)
    case superset(letter: String, a: Move, b: Move)
}

struct Block: Hashable {
    let kind: BlockKind
    let rest: Int
    let restLabel: String

    var setCount: Int {
        switch kind {
        case .straight(_, let reps, _, _): return reps.count
        case .superset(_, let a, _): return a.reps.count
        }
    }

    var isSuperset: Bool {
        if case .superset = kind { return true }
        return false
    }

    var isExtra: Bool {
        if case .straight(_, _, _, let extra) = kind { return extra }
        return false
    }

    // How many working sets one button counts for. A superset round is two sets; warm-ups count for none.
    var weightPerSet: Int {
        if isSuperset { return 2 }
        return isExtra ? 0 : 1
    }

    var workingSets: Int { setCount * weightPerSet }
}

struct WorkoutSection: Hashable {
    let label: String
    let blocks: [Block]
}

struct WorkoutDay: Identifiable, Hashable {
    let n: Int
    let title: String
    let time: String
    let sections: [WorkoutSection]

    var id: Int { n }
    var workingSets: Int { sections.flatMap { $0.blocks }.reduce(0) { $0 + $1.workingSets } }
}

private func times(_ n: Int, _ r: String) -> [String] { Array(repeating: r, count: n) }
private func list(_ s: String) -> [String] { s.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }

private func st(_ name: String, _ reps: [String], _ rest: Int, _ label: String) -> Block {
    Block(kind: .straight(name: name, reps: reps, note: nil, extra: false), rest: rest, restLabel: label)
}

private func warmup(_ name: String, _ reps: String, _ note: String) -> Block {
    Block(kind: .straight(name: name, reps: [reps], note: note, extra: true), rest: 0, restLabel: "")
}

private func ss(_ letter: String, _ a: Move, _ b: Move) -> Block {
    Block(kind: .superset(letter: letter, a: a, b: b), rest: 60, restLabel: "60 sec after each round")
}

// Seated calves and 3 abs, done after shoulders (day 1) and after chest and back (day 3).
private let calvesAndAbs: [WorkoutSection] = [
    WorkoutSection(label: "calves", blocks: [st("Seated Calf Raises", times(4, "10"), 60, "60 sec")]),
    WorkoutSection(label: "abs", blocks: [
        st("Reverse Crunches", times(4, "25"), 30, "30 sec"),
        st("Seated Torso Twists", ["100/side"], 30, "30 sec"),
        st("Vertical Bench Crunches", times(4, "25"), 30, "30 sec"),
    ]),
]

// MARK: - Goals

struct GoalPhase {
    let from: Int
    let to: Int
    let text: String
}

struct Goal: Identifiable {
    let id: String
    let name: String
    let target: String
    let minimum: String
    var when: String? = nil
    var steps: [String] = []
    var note: String? = nil
    var phases: [GoalPhase] = []
}

// MARK: - Data

enum Routine {
    static let days: [WorkoutDay] = [
        WorkoutDay(n: 1, title: "Shoulders, calves & abs", time: "70 to 100 min", sections: [
            WorkoutSection(label: "shoulders", blocks: [
                warmup("Clean and Press", "20–30", "warm-up, not counted · rest 90 sec"),
                st("Arnold Press", times(5, "6"), 120, "2 min"),
                st("Bent-Over Lateral Raises", times(5, "8–10"), 60, "60 sec"),
                st("Side-Lying Lateral Raises", times(5, "12"), 60, "60 sec"),
                st("Cable Lateral Raises", times(5, "12"), 60, "60 sec"),
                st("Dumbbell Front Raises", times(3, "12"), 60, "60 sec"),
            ]),
        ] + calvesAndAbs),
        WorkoutDay(n: 2, title: "Arms & forearms", time: "60 to 90 min", sections: [
            WorkoutSection(label: "biceps & triceps supersets", blocks: [
                ss("A", Move(name: "Incline Dumbbell Curls", reps: list("12, 10, 8, 6, 5")), Move(name: "Cable Triceps Pushdowns", reps: times(5, "10"))),
                ss("B", Move(name: "Alternating Dumbbell Curls", reps: list("12, 10, 8, 8, 8")), Move(name: "Overhead Dumbbell Extensions", reps: times(5, "10"))),
                ss("C", Move(name: "EZ-Bar Preacher Curls", reps: times(5, "10")), Move(name: "Lying Dumbbell Extensions", reps: times(5, "10"))),
            ]),
            WorkoutSection(label: "forearms", blocks: [
                st("Reverse-Grip Preacher Curls", times(5, "10"), 60, "60 sec"),
                st("Barbell Wrist Curls", times(5, "10"), 45, "45 sec"),
                st("Reverse Wrist Curls", times(3, "10"), 45, "45 sec"),
            ]),
        ]),
        WorkoutDay(n: 3, title: "Chest & back, calves & abs", time: "90 to 120 min", sections: [
            WorkoutSection(label: "warm-up", blocks: [
                warmup("Light Barbell Bench Press", "30–45", "warm-up, not counted"),
                warmup("Chin-Ups", "15", "warm-up, not counted"),
            ]),
            WorkoutSection(label: "chest & back supersets", blocks: [
                ss("A", Move(name: "Barbell Bench Press", reps: list("15, 15, 12, 8, 6")), Move(name: "Wide-Grip Chin-Ups", reps: list("15, 15, 12, 8, 6"))),
                ss("B", Move(name: "Incline Barbell Press", reps: list("15, 12, 12, 10, 10")), Move(name: "T-Bar Rows", reps: list("15, 12, 12, 10, 10"))),
                ss("C", Move(name: "Chest Dips", reps: times(5, "15")), Move(name: "Close-Grip Chin-Ups", reps: times(5, "12"))),
            ]),
        ] + calvesAndAbs),
        WorkoutDay(n: 4, title: "Legs, calves & abs", time: "90 to 120 min", sections: [
            WorkoutSection(label: "legs", blocks: [
                st("Heel-Elevated Goblet Squats", times(5, "8"), 150, "2 to 3 min"),
                st("Pistol Squats", times(5, "8–10"), 150, "2 to 3 min"),
                st("Leg Press", times(5, "10"), 120, "2 min"),
                st("Leg Extensions", times(5, "10"), 60, "60 sec"),
                st("Lying Leg Curls", times(8, "10"), 60, "60 sec"),
            ]),
            WorkoutSection(label: "calves", blocks: [
                st("Donkey Calf Raises", times(4, "10"), 60, "60 sec"),
                st("Standing Calf Raises", list("15, 10, 8, 8"), 60, "60 sec"),
            ]),
            WorkoutSection(label: "abs", blocks: [
                st("Crunches", times(3, "25"), 30, "30 sec"),
                st("Bent-Over Torso Twists", ["100/side"], 30, "30 sec"),
                st("Machine Crunches", times(3, "25"), 30, "30 sec"),
                st("Crunches", ["50"], 0, ""),
            ]),
        ]),
    ]

    static let goals: [Goal] = [
        Goal(id: "meditation", name: "Meditation", target: "25 min", minimum: "5 min",
             when: "Right after you wake up"),
        Goal(id: "guitar", name: "Guitar", target: "20 min", minimum: "5 min",
             steps: ["5 min technique", "10 min new material", "5 min songs you know"],
             note: "Record yourself playing once a month."),
        Goal(id: "hermetics", name: "Hermetics", target: "20 min", minimum: "5 min",
             when: "Study or practical exercises",
             note: "Write the exercises, experiences and progress in your journal. Move on only when you meet the exercise's mastery criteria.",
             phases: [
                GoalPhase(from: 1, to: 3, text: "Thought observation and self-analysis"),
                GoalPhase(from: 4, to: 6, text: "Concentration and character development"),
                GoalPhase(from: 7, to: 9, text: "Sensory visualization exercises"),
                GoalPhase(from: 10, to: 12, text: "Consolidation and further progression"),
             ]),
        Goal(id: "thai", name: "Thai", target: "1 podcast", minimum: "5 min",
             when: "Listen to a Thai podcast. On a hard day, 5 min of any Thai audio."),
    ]
}
