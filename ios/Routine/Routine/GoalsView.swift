import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var store: Store
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date()
    private let minuteTick = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var doneCount: Int {
        Routine.goals.filter { store.level($0.id, on: now) != nil }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                    summary
                    ForEach(Routine.goals) { goal in
                        GoalCard(goal: goal, now: now)
                    }
                }
                .padding(16)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Daily goals")
        }
        // A new day starts on its own after midnight.
        .onChange(of: scenePhase) { phase in
            if phase == .active { now = Date() }
        }
        .onReceive(minuteTick) { t in
            if !Calendar.current.isDate(t, inSameDayAs: now) { now = t }
        }
    }

    private var summary: some View {
        HStack(spacing: 14) {
            Text(doneCount == Routine.goals.count ? "All done today" : "\(doneCount) of \(Routine.goals.count) done")
                .font(.headline.monospacedDigit())
                .foregroundStyle(doneCount == Routine.goals.count ? Theme.ok : Theme.head)
            HStack(spacing: 5) {
                ForEach(Routine.goals) { goal in
                    let level = store.level(goal.id, on: now)
                    Capsule()
                        .fill(level == .full ? Theme.accentFill : (level == .min ? Theme.accentSoft : Theme.line))
                        .overlay(Capsule().strokeBorder(level == .min ? Theme.accentFill : Color.clear, lineWidth: 1.5))
                        .frame(height: 8)
                }
            }
        }
        .padding(.bottom, 4)
    }
}

struct GoalCard: View {
    @EnvironmentObject var store: Store
    let goal: Goal
    let now: Date

    private var level: GoalLevel? { store.level(goal.id, on: now) }

    private var phaseText: String? {
        guard !goal.phases.isEmpty else { return nil }
        let cal = Calendar.current
        let year = cal.component(.year, from: now)
        let month = cal.component(.month, from: now)
        // Before 2027 starts, show the first quarter's focus.
        if year < 2027 { return goal.phases.first?.text }
        return goal.phases.first { month >= $0.from && month <= $0.to }?.text
    }

    var body: some View {
        let streak = store.streak(goal.id, now: now)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(goal.name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.head)
                Spacer()
                if streak > 0 {
                    Text("\(streak)-day streak")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            if let when = goal.when {
                Text(when).font(.subheadline).foregroundStyle(Theme.muted)
            }
            if !goal.steps.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(goal.steps, id: \.self) { step in
                        HStack(spacing: 8) {
                            Circle().fill(Theme.accent).frame(width: 5, height: 5)
                            Text(step).font(.subheadline).foregroundStyle(Theme.text)
                        }
                    }
                }
            }
            if let phase = phaseText {
                VStack(alignment: .leading, spacing: 2) {
                    Text("FOCUS THIS QUARTER")
                        .font(.caption.weight(.bold))
                        .tracking(0.6)
                        .foregroundStyle(Theme.muted)
                    Text(phase).font(.subheadline).foregroundStyle(Theme.text)
                }
            }
            if let note = goal.note {
                Text(note).font(.subheadline).foregroundStyle(Theme.muted)
            }
            HStack(spacing: 8) {
                levelButton(.full, "Done", goal.target)
                levelButton(.min, "Minimum", goal.minimum)
            }
            .padding(.top, 2)
            week
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(level == .full ? Theme.ssBg : Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(level == .full ? Theme.ssLine : Theme.line)
        )
    }

    private func levelButton(_ value: GoalLevel, _ label: String, _ amount: String) -> some View {
        let on = level == value
        return Button {
            store.setLevel(goal.id, value, on: now)
        } label: {
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(on ? Theme.onAccent : Theme.muted)
                Text(amount)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(on ? Color.white : Theme.head)
            }
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(on ? (value == .full ? Theme.accentFill : Theme.accentSoft) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(on ? (value == .full ? Theme.accentFill : Theme.accent) : Theme.border)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // The last 7 days: full dot for done, half dot for minimum.
    private var week: some View {
        HStack(spacing: 0) {
            ForEach(Array((0..<7).reversed()), id: \.self) { back in
                let date = Calendar.current.date(byAdding: .day, value: -back, to: now) ?? now
                VStack(spacing: 4) {
                    dot(store.level(goal.id, on: date))
                    Text(date.formatted(.dateTime.weekday(.narrow)))
                        .font(.caption2.weight(back == 0 ? .bold : .regular))
                        .foregroundStyle(back == 0 ? Theme.head : Theme.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 4)
    }

    @ViewBuilder private func dot(_ value: GoalLevel?) -> some View {
        switch value {
        case .some(.full):
            Circle().fill(Theme.accentFill).frame(width: 14, height: 14)
        case .some(.min):
            Circle()
                .strokeBorder(Theme.accentFill, lineWidth: 1.5)
                .background(
                    Circle().fill(Theme.accentFill).mask(
                        VStack(spacing: 0) {
                            Color.clear
                            Color.black
                        }
                    )
                )
                .frame(width: 14, height: 14)
        case .none:
            Circle().strokeBorder(Theme.border, lineWidth: 1.5).frame(width: 14, height: 14)
        }
    }
}
