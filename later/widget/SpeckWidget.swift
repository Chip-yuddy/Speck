//  SpeckWidget.swift  –  for a later version, not built yet.
//  Home-screen widget: shows the pet, its day, and how hungry it is right now.
//  Needs a Widget Extension target called SpeckWidget, with the same App Group as the app
//  (group.com.niteshiftstudio.speck). See README.md in this folder.

import WidgetKit
import SwiftUI

private let speckGroup = "group.com.niteshiftstudio.speck"

struct SpeckEntry: TimelineEntry {
    let date: Date
    let name: String
    let day: Int
    let lifeDays: Int
    let belly: Double        // 0...100, estimated for this moment
    let done: Bool
    let sprite: UIImage?
    let hasPet: Bool
}

struct SpeckProvider: TimelineProvider {
    func entry(at date: Date) -> SpeckEntry {
        guard let d = UserDefaults(suiteName: speckGroup), d.double(forKey: "born") > 0 else {
            return SpeckEntry(date: date, name: "Speck", day: 1, lifeDays: 28, belly: 80, done: false, sprite: nil, hasPet: false)
        }
        let born = d.double(forKey: "born") / 1000, last = d.double(forKey: "last") / 1000
        let lifeDays = max(1, d.integer(forKey: "lifeDays"))
        let rate = d.double(forKey: "fullPerHour")
        let hoursAway = max(0, date.timeIntervalSince1970 - last) / 3600
        let belly = min(100, max(0, d.double(forKey: "full") - rate * hoursAway))
        let day = min(lifeDays, max(1, Int((date.timeIntervalSince1970 - born) / 86400) + 1))
        let done = d.bool(forKey: "done") || date.timeIntervalSince1970 - born >= Double(lifeDays) * 86400
        let sprite = d.data(forKey: "sprite").flatMap { UIImage(data: $0) }
        return SpeckEntry(date: date, name: d.string(forKey: "name") ?? "Speck", day: day, lifeDays: lifeDays,
                          belly: belly, done: done, sprite: sprite, hasPet: true)
    }

    func placeholder(in context: Context) -> SpeckEntry { entry(at: Date()) }

    func getSnapshot(in context: Context, completion: @escaping (SpeckEntry) -> Void) {
        completion(entry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SpeckEntry>) -> Void) {
        let now = Date()
        let entries = (0..<24).map { entry(at: now.addingTimeInterval(Double($0) * 3600)) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct SpeckWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: SpeckEntry
    let ink = Color(red: 0.17, green: 0.14, blue: 0.31)

    var mood: String {
        if !entry.hasPet { return "Open Speck to begin" }
        if entry.done { return "Fully grown" }
        if entry.belly <= 10 { return "Starving!" }
        if entry.belly < 35 { return "Hungry" }
        return "Happy"
    }
    var barColour: Color {
        entry.belly <= 10 ? Color(red: 0.94, green: 0.33, blue: 0.31)
            : entry.belly < 35 ? Color(red: 0.91, green: 0.35, blue: 0.05)
            : Color(red: 0.12, green: 0.62, blue: 0.39)
    }
    var pet: some View {
        Group {
            if let img = entry.sprite {
                Image(uiImage: img).interpolation(.none).resizable().scaledToFit()
            } else {
                RoundedRectangle(cornerRadius: 3).fill(Color.white).frame(width: 14, height: 14)
            }
        }
    }
    var details: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.name).font(.system(size: 17, weight: .heavy, design: .rounded)).foregroundColor(ink).lineLimit(1)
            if entry.hasPet {
                Text("Day \(entry.day) of \(entry.lifeDays)").font(.system(size: 12, weight: .semibold, design: .rounded)).foregroundColor(ink.opacity(0.75))
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white)
                        Capsule().fill(barColour).frame(width: max(6, g.size.width * entry.belly / 100))
                    }
                    .overlay(Capsule().stroke(ink, lineWidth: 2))
                }
                .frame(height: 10)
                .accessibilityLabel("Belly \(Int(entry.belly)) percent")
            }
            Text(mood).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundColor(ink)
        }
    }
    var body: some View {
        Group {
            if family == .systemMedium {
                HStack(spacing: 14) { pet.frame(maxWidth: 110); details }
            } else {
                VStack(spacing: 6) { pet.frame(maxHeight: 62); details }
            }
        }
        .containerBackground(Color(red: 1.0, green: 0.82, blue: 0.25), for: .widget)
    }
}

@main
struct SpeckWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SpeckWidget", provider: SpeckProvider()) { entry in
            SpeckWidgetView(entry: entry)
        }
        .configurationDisplayName("Speck")
        .description("See how your pet is doing.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
