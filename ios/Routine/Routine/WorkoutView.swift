import SwiftUI
import UIKit

struct WorkoutView: View {
    @EnvironmentObject var store: Store
    @AppStorage("selectedDay") private var selected = 1
    @State private var showGuide = false
    @State private var confirmReset = false

    private var day: WorkoutDay {
        Routine.days.first { $0.n == selected } ?? Routine.days[0]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    dayPicker
                    header
                    ForEach(Array(day.sections.enumerated()), id: \.offset) { si, section in
                        SectionLabel(text: section.label)
                        ForEach(Array(section.blocks.enumerated()), id: \.offset) { bi, block in
                            LiftCard(day: day.n, section: si, index: bi, block: block)
                        }
                    }
                    Button(role: .destructive) {
                        confirmReset = true
                    } label: {
                        Text("Reset day \(day.n)")
                            .font(.subheadline)
                            .frame(maxWidth: .infinity, minHeight: 46)
                    }
                    .padding(.top, 8)
                }
                .padding(16)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Workout")
            .toolbar {
                Button {
                    showGuide = true
                } label: {
                    Image(systemName: "info.circle")
                }
                .accessibilityLabel("How to run this routine")
            }
            .sheet(isPresented: $showGuide) { GuideView() }
            .confirmationDialog("Clear every ticked set on day \(day.n)?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Clear day \(day.n)", role: .destructive) { store.resetDay(day.n) }
            }
            .safeAreaInset(edge: .bottom) {
                if let end = store.restEnd {
                    RestBar(end: end)
                }
            }
        }
    }

    private var dayPicker: some View {
        HStack(spacing: 8) {
            ForEach(Routine.days) { d in
                let p = store.progress(d)
                let on = selected == d.n
                Button {
                    selected = d.n
                } label: {
                    VStack(spacing: 2) {
                        Text("Day \(d.n)").font(.subheadline.weight(.bold))
                        Text("\(p.done)/\(p.total)").font(.caption2.monospacedDigit())
                    }
                    .foregroundStyle(on ? Color.white : Theme.muted)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(RoundedRectangle(cornerRadius: 12).fill(on ? Theme.accentFill : Theme.card))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(on ? Theme.accentFill : Theme.line))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var header: some View {
        let p = store.progress(day)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(day.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.head)
                Spacer()
                Text("\(p.done)/\(p.total)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(p.done == p.total ? Theme.ok : Theme.muted)
            }
            Text("\(day.time) · \(day.workingSets) working sets")
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
            ProgressView(value: Double(p.done), total: Double(max(p.total, 1)))
                .tint(Theme.accentFill)
        }
        .padding(.top, 6)
    }
}

// One exercise or superset, with a button per set or round.
struct LiftCard: View {
    @EnvironmentObject var store: Store
    let day: Int
    let section: Int
    let index: Int
    let block: Block

    private func key(_ i: Int) -> String {
        Store.setKey(day: day, section: section, block: index, set: i)
    }

    private var nextSet: Int? {
        (0..<block.setCount).first { !store.done.contains(key($0)) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            switch block.kind {
            case .straight(let name, let reps, let note, let extra):
                HStack(alignment: .firstTextBaseline) {
                    Text(name)
                        .strikethrough(nextSet == nil)
                        .font(.headline)
                        .foregroundStyle(nextSet == nil ? Theme.muted : Theme.head)
                    Spacer(minLength: 12)
                    Text(scheme(reps))
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(Theme.accent)
                }
                if let sub = subtitle(note) {
                    Text(sub).font(.footnote).foregroundStyle(Theme.muted)
                }
                setGrid(reps.indices.map { i in extra ? ("", "done") : ("set \(i + 1)", reps[i]) })
            case .superset(let letter, let a, let b):
                HStack {
                    Text("superset \(letter)")
                    Spacer()
                    Text("\(a.reps.count) rounds")
                }
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.accent)
                moveRow("\(letter)1", a)
                Rectangle().fill(Theme.ssLine).frame(height: 1)
                moveRow("\(letter)2", b)
                Text("No rest between the two · rest \(block.restLabel)")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                setGrid((0..<a.reps.count).map { ("round", "\($0 + 1)") })
            }
        }
        .padding(14)
        .background(cardBackground)
    }

    @ViewBuilder private var cardBackground: some View {
        let shape = RoundedRectangle(cornerRadius: 12)
        if block.isSuperset {
            shape.fill(Theme.ssBg).overlay(shape.strokeBorder(Theme.ssLine))
        } else if block.isExtra {
            shape.strokeBorder(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        } else {
            shape.fill(Theme.row).overlay(shape.strokeBorder(Theme.line))
        }
    }

    private func scheme(_ reps: [String]) -> String {
        if reps.count == 1 { return reps[0] }
        if Set(reps).count == 1 { return "\(reps.count) × \(reps[0])" }
        return "\(reps.count) sets"
    }

    private func subtitle(_ note: String?) -> String? {
        let parts = [note, block.restLabel.isEmpty ? nil : "rest \(block.restLabel)"].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private func moveRow(_ letter: String, _ move: Move) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(letter)
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.muted)
                .frame(width: 26, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(move.name)
                    .strikethrough(nextSet == nil)
                    .font(.headline)
                    .foregroundStyle(nextSet == nil ? Theme.muted : Theme.head)
                pyramid(move.reps).font(.subheadline.monospacedDigit())
            }
        }
    }

    // Rep targets set by set, with the next round's target highlighted.
    private func pyramid(_ reps: [String]) -> Text {
        if Set(reps).count == 1 {
            return Text("\(reps[0]) reps every round").foregroundColor(Theme.muted)
        }
        return reps.enumerated().reduce(Text("")) { acc, item in
            let sep = item.offset > 0 ? Text(" · ").foregroundColor(Theme.muted) : Text("")
            let isNow = item.offset == nextSet
            let value = Text(item.element)
                .foregroundColor(isNow ? Theme.accent : Theme.muted)
                .fontWeight(isNow ? .bold : .regular)
            return acc + sep + value
        }
    }

    private func setGrid(_ labels: [(String, String)]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 58), spacing: 6)], alignment: .leading, spacing: 6) {
            ForEach(labels.indices, id: \.self) { i in
                SetButton(top: labels[i].0, main: labels[i].1, isOn: store.done.contains(key(i)), isNext: i == nextSet) {
                    store.toggle(key(i), rest: block.rest)
                }
            }
        }
    }
}

struct SetButton: View {
    let top: String
    let main: String
    let isOn: Bool
    let isNext: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                if !top.isEmpty {
                    Text(top)
                        .font(.caption2)
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.muted)
                }
                Text(main)
                    .font(.system(size: 16, weight: .bold).monospacedDigit())
                    .foregroundStyle(isOn ? Color.white : Theme.head)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(RoundedRectangle(cornerRadius: 10).fill(isOn ? Theme.accentFill : Color.clear))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isOn ? Theme.accentFill : (isNext ? Theme.accent : Theme.border), lineWidth: isNext && !isOn ? 1.5 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// Countdown above the tab bar after a set is ticked.
struct RestBar: View {
    @EnvironmentObject var store: Store
    let end: Date
    @State private var now = Date()
    @State private var fired = false
    private let tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    private var left: Int { max(0, Int(ceil(end.timeIntervalSince(now)))) }

    var body: some View {
        HStack(spacing: 10) {
            Text(left > 0 ? "rest" : "rest over")
                .font(.subheadline)
                .foregroundStyle(left > 0 ? Theme.muted : Theme.ok)
            Text(String(format: "%d:%02d", left / 60, left % 60))
                .font(.system(size: 30, weight: .bold).monospacedDigit())
                .foregroundStyle(left > 0 ? Theme.head : Theme.ok)
            Spacer()
            Button("+15 sec") { store.addRest(15) }
                .buttonStyle(BarButton())
            Button("Skip") { store.skipRest() }
                .buttonStyle(BarButton())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Theme.timerBg)
        .overlay(alignment: .top) { Rectangle().fill(Theme.ssLine).frame(height: 1) }
        .onReceive(tick) { t in
            now = t
            if end.timeIntervalSince(t) <= 0 && !fired {
                fired = true
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                let ended = end
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    if store.restEnd == ended { store.skipRest() }
                }
            }
        }
        .onChange(of: end) { _ in
            fired = false
            now = Date()
        }
    }
}

struct BarButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline)
            .foregroundStyle(Theme.text)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.line))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct GuideView: View {
    @Environment(\.dismiss) private var dismiss

    private struct Point: Identifiable {
        let title: String
        let text: String
        var id: String { title }
    }

    private let points: [Point] = [
        Point(title: "Supersets", text: "Do both exercises back to back with no rest, then rest 60 sec. Finish every round of one superset before starting the next, and rest 2 to 3 min between supersets."),
        Point(title: "Pyramids", text: "Add weight as the reps drop. The highlighted number is the target for the round you are on."),
        Point(title: "Tempo", text: "About 2 sec lowering and 1 to 2 sec lifting."),
        Point(title: "Effort", text: "Take the last sets of each exercise close to failure, and add weight as you get stronger."),
        Point(title: "Order", text: "Run day 1 to day 4, then start again at day 1. Take a rest day whenever you need one, and pick up at the next day in order."),
        Point(title: "Tracking", text: "Tap a set or round when it is done. The rest timer starts on its own and alerts you when rest is over, even with the phone locked."),
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(points) { point in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(point.title).font(.headline).foregroundStyle(Theme.head)
                        Text(point.text).font(.subheadline).foregroundStyle(Theme.text)
                    }
                    .padding(.vertical, 4)
                    .listRowBackground(Theme.card)
                }
                Text("36 to 44 working sets a day and 166 per 4-day cycle. The routine is reconstructed from Arnold Schwarzenegger's published training, so rest times and session lengths are estimates.")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                    .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("How to run it")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
