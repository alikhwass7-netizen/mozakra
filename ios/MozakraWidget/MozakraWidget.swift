import WidgetKit
import SwiftUI

struct MozakraWidgetEntry: TimelineEntry {
    let date: Date
    let dueCount: Int
    let cardFront: String
    let cardDeck: String
    let examTitle: String
    let examDaysLeft: Int
    let focusMinutesToday: Int
}

struct MozakraProvider: TimelineProvider {
    private let suiteName = "group.com.mozakraone"

    func placeholder(in context: Context) -> MozakraWidgetEntry {
        MozakraWidgetEntry(
            date: Date(),
            dueCount: 8,
            cardFront: "ما هي وحدة قياس الشغل الفيزيائي؟",
            cardDeck: "أساسيات الفيزياء",
            examTitle: "اختبار الفيزياء",
            examDaysLeft: 5,
            focusMinutesToday: 50
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MozakraWidgetEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MozakraWidgetEntry>) -> Void) {
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func loadEntry() -> MozakraWidgetEntry {
        let defaults = UserDefaults(suiteName: suiteName) ?? UserDefaults.standard
        let due = defaults.integer(forKey: "mozakra_due_count")
        let front = defaults.string(forKey: "mozakra_card_front") ?? ""
        let deck = defaults.string(forKey: "mozakra_card_deck") ?? ""
        let examTitle = defaults.string(forKey: "mozakra_exam_title") ?? ""
        let examDays = defaults.object(forKey: "mozakra_exam_days_left") as? Int ?? -1
        let focus = defaults.integer(forKey: "mozakra_focus_minutes_today")

        return MozakraWidgetEntry(
            date: Date(),
            dueCount: due,
            cardFront: front.isEmpty ? "افتح مذاكرة لبدء جلسة المراجعة" : front,
            cardDeck: deck.isEmpty ? "مذاكرة" : deck,
            examTitle: examTitle,
            examDaysLeft: examDays,
            focusMinutesToday: focus
        )
    }
}

struct MozakraWidgetView: View {
    @Environment(\.widgetFamily) var family
    @Environment(\.colorScheme) var colorScheme
    var entry: MozakraProvider.Entry

    private var bg: Color {
        colorScheme == .dark
            ? Color(red: 22/255, green: 21/255, blue: 19/255)
            : Color(red: 247/255, green: 244/255, blue: 238/255)
    }

    private var cardBg: Color {
        colorScheme == .dark
            ? Color(red: 28/255, green: 26/255, blue: 24/255)
            : Color(red: 253/255, green: 251/255, blue: 247/255)
    }

    private var inkPrimary: Color {
        colorScheme == .dark
            ? Color(red: 239/255, green: 233/255, blue: 222/255)
            : Color(red: 31/255, green: 27/255, blue: 22/255)
    }

    private var inkMuted: Color {
        colorScheme == .dark
            ? Color(red: 138/255, green: 132/255, blue: 122/255)
            : Color(red: 123/255, green: 114/255, blue: 102/255)
    }

    private var amberAccent: Color {
        colorScheme == .dark
            ? Color(red: 224/255, green: 146/255, blue: 62/255)
            : Color(red: 158/255, green: 79/255, blue: 14/255)
    }

    var body: some View {
        Group {
            if family == .systemSmall {
                smallLayout
            } else {
                mediumLayout
            }
        }
        .modifier(WidgetSurfaceModifier(backgroundColor: bg))
    }

    private var smallLayout: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("مذاكرة")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(amberAccent)
                Spacer()
                Text("\(entry.dueCount)")
                    .font(.caption.monospacedDigit().weight(.medium))
                    .foregroundColor(inkPrimary)
            }

            Spacer(minLength: 2)

            Text(entry.cardFront)
                .font(.footnote.weight(.medium))
                .foregroundColor(inkPrimary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 2)

            if !entry.examTitle.isEmpty && entry.examDaysLeft >= 0 {
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                        .foregroundColor(inkMuted)
                    Text("\(entry.examTitle) · \(entry.examDaysLeft)d")
                        .font(.caption2.monospacedDigit())
                        .foregroundColor(inkMuted)
                        .lineLimit(1)
                }
            } else {
                Text("\(entry.focusMinutesToday) min today")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(inkMuted)
            }
        }
        .padding(14)
    }

    private var mediumLayout: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.cardDeck)
                    .font(.caption2.weight(.medium))
                    .foregroundColor(amberAccent)
                    .lineLimit(1)

                Text(entry.cardFront)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(inkPrimary)
                    .lineLimit(3)

                Spacer()

                Text("\(entry.dueCount) due · \(entry.focusMinutesToday)m focus")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(inkMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if !entry.examTitle.isEmpty && entry.examDaysLeft >= 0 {
                VStack(alignment: .trailing, spacing: 4) {
                    Text("الامتحان القادم")
                        .font(.caption2)
                        .foregroundColor(inkMuted)
                    Spacer()
                    Text("\(entry.examDaysLeft)")
                        .font(.title.monospacedDigit().weight(.medium))
                        .foregroundColor(amberAccent)
                    Text("أيام متبقية")
                        .font(.caption2)
                        .foregroundColor(inkMuted)
                    Text(entry.examTitle)
                        .font(.caption.weight(.medium))
                        .foregroundColor(inkPrimary)
                        .lineLimit(1)
                }
                .padding(10)
                .frame(width: 118, alignment: .trailing)
                .background(cardBg)
                .cornerRadius(10)
            }
        }
        .padding(14)
    }
}

@main
struct MozakraWidget: Widget {
    let kind: String = "MozakraWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MozakraProvider()) { entry in
            MozakraWidgetView(entry: entry)
        }
        .configurationDisplayName("مذاكرة · البطاقة والامتحان")
        .description("يعرض عدد البطاقات المستحقة والبطاقة اليومية أو أقرب امتحان.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct WidgetSurfaceModifier: ViewModifier {
    let backgroundColor: Color

    func body(content: Content) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            content.containerBackground(for: .widget) {
                backgroundColor
            }
        } else {
            ZStack {
                backgroundColor.ignoresSafeArea()
                content
            }
        }
    }
}
