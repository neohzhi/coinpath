// Coinpath home-screen widgets (WidgetKit, iOS 15+).
//
// Same JSON contract and same look as the Android widgets:
//   Quick Add  (medium, large)           Expense / Income / Transfer / Templates (opens the picker), as a 2 x 2 grid
//                                        (iOS has no 4 x 1 size; its smallest is a 4 x 2, like Android's grid)
//   Overview   (small, medium, large)    balance, month income/spent, "+ Expense", net + bill (large)
//   Budgets    (small, medium, large)    worst budgets first; small = one budget as a card; medium and
//                                        large show as many rows as fit, progress bars
//
// Always follows the PHONE's light/dark setting (like the Android widgets), never the app's own theme.
//
// Compiled by .github/workflows/ios-build-check.yml. See README.md for signing and the on-device check.
import SwiftUI
import WidgetKit

// MARK: - Shared data (written by Dart through the home_widget plugin)

private let appGroupId = "group.com.coinpath.app"        // = PluginHomeWidgetGateway.appGroupId
private let snapshotKey = "coinpath_widget_snapshot_v1"  // = PluginHomeWidgetGateway.snapshotKey

struct Snap: Decodable {
    struct Balance: Decodable { let text: String; let negative: Bool }
    struct Month: Decodable {
        let key: String
        let label: String
        let income: String
        let expense: String
        let net: String?
        let netNegative: Bool?
    }
    struct Bill: Decodable { let name: String; let dueEpochDay: Int; let amount: String }
    struct BudgetRow: Decodable {
        let name: String
        let pct: Int
        let state: String      // "ok" | "near" | "over"
        let left: String
        let endEpochDay: Int
    }
    struct Labels: Decodable {
        let expense: String
        let income: String
        let transfer: String
        let templates: String
        let totalBalance: String
        let budgets: String
        let budgetNear: String
        let budgetOver: String
        let noBudgets: String
        let openToLoad: String
        let newMonth: String
        let newPeriod: String
        let incomeMonth: String
        let spentMonth: String
        let netMonth: String
        let budgetCount: String
        let moreBudgets: String
        let nextBillByDays: [String]?
    }

    let v: Int
    let locale: String?
    let theme: String?         // still written by the app; the widgets ignore it (they follow the phone)
    let privacy: Bool
    let balance: Balance
    let month: Month
    let nextBill: Bill?
    let budgets: [BudgetRow]
    let budgetCount: Int
    let labels: Labels?
}

extension Snap {
    /// Generic sample data for the widget gallery (never the user's real figures).
    static let sample: Snap = {
        let json = """
        {"v":1,"locale":"en","theme":"system","privacy":false,
         "balance":{"text":"RM4,820.50","negative":false},
         "month":{"key":"0000-00","label":"Nov","income":"RM5,200.00","expense":"RM1,379.50",
                  "net":"+RM3,820.50","netNegative":false},
         "nextBill":null,
         "budgets":[
           {"name":"Dining Out","pct":100,"state":"over","left":"RM18.00 over","endEpochDay":99999},
           {"name":"Groceries","pct":84,"state":"near","left":"RM64.00 left","endEpochDay":99999},
           {"name":"Transport","pct":46,"state":"ok","left":"RM216.00 left","endEpochDay":99999}],
         "budgetCount":3,
         "labels":{
           "expense":"Expense","income":"Income","transfer":"Transfer","templates":"Templates",
           "totalBalance":"Total balance","budgets":"Budgets","budgetNear":"Near limit","budgetOver":"Over",
           "noBudgets":"No budgets yet. Tap to create one.","openToLoad":"Open Coinpath to load your data",
           "newMonth":"New month · open Coinpath to refresh","newPeriod":"New period · tap to refresh",
           "incomeMonth":"Income · Nov","spentMonth":"Spent · Nov","netMonth":"Net · Nov",
           "budgetCount":"3 budgets","moreBudgets":"+2 more","nextBillByDays":null}}
        """
        return try! JSONDecoder().decode(Snap.self, from: Data(json.utf8))
    }()

    /// Gallery preview sample localized via Localizable.xcstrings (follows system/per-app language).
    static func localizedSample() -> Snap {
        let monthLabel = String(localized: "Nov")
        return Snap(
            v: 1,
            locale: nil,
            theme: "system",
            privacy: false,
            balance: Balance(text: "RM4,820.50", negative: false),
            month: Month(
                key: "0000-00",
                label: monthLabel,
                income: "RM5,200.00",
                expense: "RM1,379.50",
                net: "+RM3,820.50",
                netNegative: false
            ),
            nextBill: nil,
            budgets: [
                BudgetRow(name: String(localized: "Dining Out"), pct: 100, state: "over",
                          left: String(localized: "RM18.00 over"), endEpochDay: 99999),
                BudgetRow(name: String(localized: "Groceries"), pct: 84, state: "near",
                          left: String(localized: "RM64.00 left"), endEpochDay: 99999),
                BudgetRow(name: String(localized: "Transport"), pct: 46, state: "ok",
                          left: String(localized: "RM216.00 left"), endEpochDay: 99999),
            ],
            budgetCount: 3,
            labels: nil
        )
    }
}

/// Runtime copy resolved from Dart's pre-localized snapshot `labels` (ARB single source of truth),
/// falling back to Localizable.xcstrings before the first snapshot and in widget gallery previews.
private struct WidgetCopy {
    let labels: Snap.Labels?
    let monthLabel: String
    let budgetCount: Int

    init(snap: Snap?, isSample: Bool) {
        self.labels = isSample ? nil : snap?.labels
        self.monthLabel = snap?.month.label ?? String(localized: "Nov")
        self.budgetCount = snap?.budgetCount ?? 0
    }

    var expense: String { labels?.expense ?? String(localized: "Expense") }
    var income: String { labels?.income ?? String(localized: "Income") }
    var transfer: String { labels?.transfer ?? String(localized: "Transfer") }
    var templates: String { labels?.templates ?? String(localized: "Templates") }
    var totalBalance: String { labels?.totalBalance ?? String(localized: "Total balance") }
    var budgets: String { labels?.budgets ?? String(localized: "Budgets") }
    var budgetNear: String { labels?.budgetNear ?? String(localized: "Near limit") }
    var budgetOver: String { labels?.budgetOver ?? String(localized: "Over") }
    var noBudgets: String { labels?.noBudgets ?? String(localized: "No budgets yet. Tap to create one.") }
    var openToLoad: String { labels?.openToLoad ?? String(localized: "Open Coinpath to load your data") }
    var newMonth: String { labels?.newMonth ?? String(localized: "New month · open Coinpath to refresh") }
    var newPeriod: String { labels?.newPeriod ?? String(localized: "New period · tap to refresh") }
    var incomeMonth: String { labels?.incomeMonth ?? String(localized: "Income · \(monthLabel)") }
    var spentMonth: String { labels?.spentMonth ?? String(localized: "Spent · \(monthLabel)") }
    var netMonth: String { labels?.netMonth ?? String(localized: "Net · \(monthLabel)") }
    var budgetCountText: String {
        labels?.budgetCount ?? (budgetCount == 1 ? String(localized: "1 budget") : String(localized: "\(budgetCount) budgets"))
    }
    var moreBudgetsText: String {
        if let t = labels?.moreBudgets, !t.isEmpty { return t }
        return budgetCount > 1 ? String(localized: "+\(budgetCount - 1) more") : ""
    }

    func nextBillLine(bill: Snap.Bill, days: Int) -> String {
        if let byDays = labels?.nextBillByDays, days >= 0 && days < byDays.count {
            return byDays[days]
        }
        let when: String
        if days == 0 {
            when = String(localized: "today")
        } else if days == 1 {
            when = String(localized: "tomorrow")
        } else {
            when = String(localized: "in \(days) days")
        }
        return String(localized: "Next bill · \(bill.name) · \(when) · \(bill.amount)")
    }
}

struct Entry: TimelineEntry {
    let date: Date
    let snap: Snap?
    /// Gallery / placeholder: sample data, and the month and period checks are skipped.
    var isSample: Bool = false
}

private func localGregorianCalendar() -> Calendar {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = .current
    return cal
}

private func loadSchedule() -> (base: Snap, future: [Schedule.State])? {
    guard let raw = UserDefaults(suiteName: appGroupId)?.string(forKey: snapshotKey),
          let data = raw.data(using: .utf8),
          let snap = try? JSONDecoder().decode(Snap.self, from: data),
          snap.v == 1 else { return nil }
    // The latest precomputed state that has started; see `future` in the Dart builder.
    let schedule = try? JSONDecoder().decode(Schedule.self, from: data)
    return (snap, schedule?.future ?? [])
}

private func snapFor(day: Int, base: Snap, future: [Schedule.State]) -> Snap {
    future.last(where: { $0.from <= day })?.snapshot ?? base
}

private func loadSnap() -> Snap? {
    guard let s = loadSchedule() else { return nil }
    return snapFor(day: epochDay(Date()), base: s.base, future: s.future)
}

private struct Schedule: Decodable {
    struct State: Decodable { let from: Int; let snapshot: Snap }
    let future: [State]?
}

/// Days since 1970-01-01 of the local Gregorian calendar date (same rule as Dart and Kotlin).
private func epochDay(_ date: Date) -> Int {
    let c = localGregorianCalendar().dateComponents([.year, .month, .day], from: date)
    var utc = Calendar(identifier: .gregorian)
    utc.timeZone = TimeZone(identifier: "UTC")!
    let d = utc.date(from: c) ?? date
    return Int(d.timeIntervalSince1970 / 86_400)
}

private func monthKey(_ date: Date) -> String {
    let c = localGregorianCalendar().dateComponents([.year, .month], from: date)
    return String(format: "%04d-%02d", c.year ?? 0, c.month ?? 0)
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), snap: Snap.localizedSample(), isSample: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        // The widget gallery asks for a preview: show sample data, never real figures.
        if context.isPreview {
            completion(Entry(date: Date(), snap: Snap.localizedSample(), isSample: true))
        } else {
            completion(Entry(date: Date(), snap: loadSnap()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date()
        let cal = localGregorianCalendar()
        let startOfToday = cal.startOfDay(for: now)
        let nextMidnight = cal.date(byAdding: .day, value: 1, to: startOfToday)?.addingTimeInterval(60)
            ?? startOfToday.addingTimeInterval(86_400 + 60)

        guard let schedule = loadSchedule() else {
            completion(Timeline(entries: [Entry(date: now, snap: nil)], policy: .after(nextMidnight)))
            return
        }

        let todayDay = epochDay(now)
        var entries: [Entry] = [Entry(date: now, snap: snapFor(day: todayDay, base: schedule.base, future: schedule.future))]

        // Precompute future midnight entries from `future` rollovers plus the next 7 days
        // so bill countdowns and month/period transitions render on time without waking us.
        var offsets = Set(1...7)
        for state in schedule.future {
            let delta = state.from - todayDay
            if delta > 0 && delta <= 40 {
                offsets.insert(delta)
            }
        }
        for offset in offsets.sorted() {
            if let date = cal.date(byAdding: .day, value: offset, to: startOfToday) {
                let d = epochDay(date)
                entries.append(Entry(date: date, snap: snapFor(day: d, base: schedule.base, future: schedule.future)))
            }
        }

        completion(Timeline(entries: entries, policy: .after(nextMidnight)))
    }
}

/// Static timeline provider for Quick Add: never wakes at midnight, while still reading
/// the latest snapshot labels whenever the app reloads the widget (e.g. on language change).
struct QuickAddProvider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), snap: nil, isSample: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(Entry(date: Date(), snap: context.isPreview ? nil : loadSnap(), isSample: context.isPreview))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [Entry(date: Date(), snap: loadSnap())], policy: .never))
    }
}

// MARK: - Look (same palette as the Android widgets)

private func hex(_ v: UInt32) -> Color {
    Color(red: Double((v >> 16) & 0xFF) / 255,
          green: Double((v >> 8) & 0xFF) / 255,
          blue: Double(v & 0xFF) / 255)
}

struct Palette {
    let bg: Color
    let text: Color
    let secondary: Color
    let primary: Color
    let onPrimary: Color
    let track: Color
    let income: Color
    let expense: Color
    let transfer: Color
    let warning: Color

    static let light = Palette(
        bg: hex(0xFFFFFF), text: hex(0x1A202C), secondary: hex(0x556274),
        primary: hex(0x00796B), onPrimary: hex(0xFFFFFF), track: hex(0xE3E8EE),
        income: hex(0x2E7D32), expense: hex(0xC62828), transfer: hex(0x1565C0), warning: hex(0x9A5B00))
    static let dark = Palette(
        bg: hex(0x1E222B), text: hex(0xECEFF1), secondary: hex(0x90A4AE),
        primary: hex(0x26A69A), onPrimary: hex(0x00201C), track: hex(0x2E3440),
        income: hex(0x81C784), expense: hex(0xEF9A9A), transfer: hex(0x90CAF9), warning: hex(0xFFB74D))
}

/// Follows the phone's light/dark setting, exactly like the Android widgets
/// (res/values and res/values-night). The app's own Theme setting is not used.
private func palette(_ snap: Snap?, _ scheme: ColorScheme) -> Palette {
    scheme == .dark ? Palette.dark : Palette.light
}

private struct RenderingModeReader<Content: View>: View {
    let content: (Bool) -> Content

    var body: some View {
        if #available(iOS 16.0, *) {
            ModernRenderingModeReader(content: content)
        } else {
            content(false)
        }
    }
}

@available(iOS 16.0, *)
private struct ModernRenderingModeReader<Content: View>: View {
    @Environment(\.widgetRenderingMode) private var mode
    let content: (Bool) -> Content

    var body: some View {
        content(mode == .accented)
    }
}

private extension View {
    /// iOS 17 adds its own content margin; earlier versions need our padding.
    @ViewBuilder func widgetPadding() -> some View {
        if #available(iOS 17.0, *) {
            self
        } else {
            self.padding(14)
        }
    }

    @ViewBuilder func cpBackground(_ p: Palette) -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(for: .widget) { p.bg }
        } else {
            self.background(p.bg)
        }
    }

    @ViewBuilder func cpAccentable(_ active: Bool = true) -> some View {
        if #available(iOS 16.0, *) {
            self.widgetAccentable(active)
        } else {
            self
        }
    }
}

private func link(_ s: String) -> URL {
    guard var components = URLComponents(string: s) else { return URL(string: s)! }
    var items = components.queryItems ?? []
    if !items.contains(where: { $0.name == "homeWidget" }) {
        items.append(URLQueryItem(name: "homeWidget", value: nil))
        components.queryItems = items
    }
    return components.url ?? URL(string: s)!
}

// MARK: - Quick Add

/// Same rule as Android (WidgetSizing.quickAdd): the circle is as large as its cell and the space
/// left under the label allow, between 28 and 88, and the label grows with it (11...16).
/// [width] and [height] are the widget's content area; iOS already adds its own margins.
private func quickAddMetrics(width: CGFloat, height: CGFloat, grid: Bool) -> (circle: CGFloat, label: CGFloat) {
    let cellW = width / (grid ? 2 : 4)
    let cellH = height / (grid ? 2 : 1)
    var sp: CGFloat = 13
    var d: CGFloat = 28
    for _ in 0..<2 {
        let labelBlock = (sp * 1.17).rounded(.up) + 6
        d = min(max(min(cellW - 4, cellH - labelBlock), 28), 88)
        sp = min(max(d * 0.23, 11), 16)
    }
    return (d, sp)
}

struct QuickAddView: View {
    @Environment(\.colorScheme) private var scheme
    let entry: Entry

    var body: some View {
        let p = palette(entry.snap, scheme)
        RenderingModeReader { accented in
            GeometryReader { g in
                content(p, g.size, accented)
                    .frame(width: g.size.width, height: g.size.height)
            }
        }
        .widgetPadding()
        .cpBackground(p)
    }

    // A 2 x 2 grid in both sizes: iOS's medium widget is a 4 x 2, which is where Android's
    // Quick Add becomes a grid too (a single row, Android's 4 x 1, does not exist on iOS).
    @ViewBuilder private func content(_ p: Palette, _ size: CGSize, _ accented: Bool) -> some View {
        let m = quickAddMetrics(width: size.width, height: size.height, grid: true)
        let copy = WidgetCopy(snap: entry.snap, isSample: entry.isSample)
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                tile(p, m, copy.expense, "minus", p.expense, "coinpath://widget/add?type=expense", accented)
                tile(p, m, copy.income, "plus", p.income, "coinpath://widget/add?type=income", accented)
            }
            HStack(spacing: 0) {
                tile(p, m, copy.transfer, "arrow.left.arrow.right", p.transfer, "coinpath://widget/add?type=transfer", accented)
                templateTile(p, m, copy.templates, accented)
            }
        }
    }

    // Always opens the template picker in the app (the user chooses which template to add) and keeps
    // a fixed "Templates" label, same as the Android widget.
    @ViewBuilder private func templateTile(_ p: Palette, _ m: (circle: CGFloat, label: CGFloat), _ title: String, _ accented: Bool) -> some View {
        tile(p, m, title, "bolt.fill", p.warning, "coinpath://widget/templates", accented)
    }

    private func tile(_ p: Palette, _ m: (circle: CGFloat, label: CGFloat), _ title: String, _ icon: String,
                      _ color: Color, _ url: String, _ accented: Bool) -> some View {
        Link(destination: link(url)) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: m.circle * 0.42, weight: .bold))
                    .foregroundColor(accented ? .primary : color)
                    .cpAccentable(accented)
                    .frame(width: m.circle, height: m.circle)
                    .background(accented ? Color.primary.opacity(0.12) : color.opacity(0.14))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(accented ? Color.primary.opacity(0.28) : Color.clear, lineWidth: 1))
                Text(title)
                    .font(.system(size: m.label, weight: .bold))
                    .foregroundColor(p.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Overview

struct OverviewView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    let entry: Entry

    var body: some View {
        let p = palette(entry.snap, scheme)
        RenderingModeReader { accented in
            Group {
                if let s = entry.snap {
                    if family == .systemSmall {
                        small(s, p, accented)
                    } else if family == .systemMedium {
                        medium(s, p, accented)
                    } else {
                        full(s, p, accented)
                    }
                } else {
                    empty(p)
                }
            }
        }
        .widgetURL(link("coinpath://widget/tab?i=0"))
        .widgetPadding()
        .cpBackground(p)
    }

    private func monthIsCurrent(_ s: Snap) -> Bool {
        entry.isSample || s.month.key == monthKey(entry.date)
    }

    private func empty(_ p: Palette) -> some View {
        let copy = WidgetCopy(snap: nil, isSample: entry.isSample)
        return VStack(alignment: .leading, spacing: 4) {
            Text(copy.totalBalance).font(.system(size: 12)).foregroundColor(p.secondary)
            Text("—").font(.system(size: 30, weight: .bold)).foregroundColor(p.text)
            Text(copy.openToLoad).font(.system(size: 11)).foregroundColor(p.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // 2x2: balance and the two month figures; small widgets have a single tap target.
    private func small(_ s: Snap, _ p: Palette, _ accented: Bool) -> some View {
        let current = monthIsCurrent(s)
        let copy = WidgetCopy(snap: s, isSample: entry.isSample)
        return VStack(alignment: .leading, spacing: 0) {
            Text(copy.totalBalance).font(.system(size: 12)).foregroundColor(p.secondary)
            Text(s.balance.text)
                .font(.system(size: 28, weight: .bold)).monospacedDigit()
                .minimumScaleFactor(0.5).lineLimit(1)
                .foregroundColor(s.balance.negative ? (accented ? .primary : p.expense) : p.text)
                .cpAccentable(accented && s.balance.negative)
                .privacySensitive()
                .padding(.top, 2)
            Spacer(minLength: 4)
            line(p.income, "arrow.down", current ? s.month.income : "—", accented)
            line(p.expense, "arrow.up", current ? s.month.expense : "—", accented)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func line(_ color: Color, _ icon: String, _ value: String, _ accented: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(accented ? .primary : color)
                .cpAccentable(accented)
            Text(value).font(.system(size: 14, weight: .bold)).monospacedDigit()
                .foregroundColor(accented ? .primary : color)
                .cpAccentable(accented)
                .lineLimit(1).minimumScaleFactor(0.7)
                .privacySensitive()
        }
        .padding(.top, 2)
    }

    // 4x2: compact layout matching Android's cp_widget_overview_mini.xml so nothing clips on SE/mini.
    private func medium(_ s: Snap, _ p: Palette, _ accented: Bool) -> some View {
        let current = monthIsCurrent(s)
        let copy = WidgetCopy(snap: s, isSample: entry.isSample)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(copy.totalBalance).font(.system(size: 11)).foregroundColor(p.secondary)
                    Text(s.balance.text)
                        .font(.system(size: 26, weight: .bold)).monospacedDigit()
                        .minimumScaleFactor(0.55).lineLimit(1)
                        .foregroundColor(s.balance.negative ? (accented ? .primary : p.expense) : p.text)
                        .cpAccentable(accented && s.balance.negative)
                        .privacySensitive()
                }
                Spacer(minLength: 4)
                Link(destination: link("coinpath://widget/add?type=expense")) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 12, weight: .bold))
                        Text(copy.expense).font(.system(size: 12, weight: .bold))
                            .lineLimit(1).minimumScaleFactor(0.75)
                    }
                    .foregroundColor(accented ? .primary : p.onPrimary)
                    .cpAccentable(accented)
                    .padding(.horizontal, 11)
                    .frame(height: 30)
                    .background(accented ? Color.primary.opacity(0.16) : p.primary)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(accented ? Color.primary.opacity(0.45) : Color.clear, lineWidth: 1))
                }
            }
            Spacer(minLength: 4)
            if current {
                HStack(spacing: 8) {
                    compactPill(p, p.expense, "arrow.up", s.month.expense, accented)
                    compactPill(p, p.income, "arrow.down", s.month.income, accented)
                }
            } else {
                Text(copy.newMonth)
                    .font(.system(size: 11)).foregroundColor(p.secondary)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func compactPill(_ p: Palette, _ color: Color, _ icon: String,
                             _ value: String, _ accented: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(accented ? .primary : color)
                .cpAccentable(accented)
            Text(value).font(.system(size: 14, weight: .bold)).monospacedDigit()
                .foregroundColor(accented ? .primary : color)
                .cpAccentable(accented)
                .lineLimit(1).minimumScaleFactor(0.65)
                .privacySensitive()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(accented ? Color.primary.opacity(0.10) : color.opacity(0.14)))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(accented ? Color.primary.opacity(0.28) : color.opacity(0.2), lineWidth: 1))
    }

    // 4x4
    private func full(_ s: Snap, _ p: Palette, _ accented: Bool) -> some View {
        let current = monthIsCurrent(s)
        let copy = WidgetCopy(snap: s, isSample: entry.isSample)
        let large = family == .systemLarge
        // The large widget has the room Android's 4 x 4 has, so its content grows the same way.
        let k: CGFloat = large ? 1.25 : 1
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(copy.totalBalance).font(.system(size: 12 * k)).foregroundColor(p.secondary)
                Spacer()
                Link(destination: link("coinpath://widget/add?type=expense")) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 12 * k, weight: .bold))
                        Text(copy.expense).font(.system(size: 12 * k, weight: .bold))
                            .lineLimit(1).minimumScaleFactor(0.75)
                    }
                    .foregroundColor(accented ? .primary : p.onPrimary)
                    .cpAccentable(accented)
                    .padding(.horizontal, 11)
                    .frame(height: 30 * k)
                    .background(accented ? Color.primary.opacity(0.16) : p.primary)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(accented ? Color.primary.opacity(0.45) : Color.clear, lineWidth: 1))
                }
            }
            Text(s.balance.text)
                .font(.system(size: 34 * k, weight: .bold)).monospacedDigit()
                .minimumScaleFactor(0.5).lineLimit(1)
                .foregroundColor(s.balance.negative ? (accented ? .primary : p.expense) : p.text)
                .cpAccentable(accented && s.balance.negative)
                .privacySensitive()
                .padding(.top, 2)
            Spacer(minLength: 6)
            if large && current, let net = s.month.net {
                HStack(spacing: 8) {
                    Text(copy.netMonth)
                        .font(.system(size: 12 * k)).foregroundColor(p.secondary)
                        .lineLimit(1)
                    Text(net).font(.system(size: 15 * k, weight: .bold)).monospacedDigit()
                        .foregroundColor(accented ? .primary : ((s.month.netNegative ?? false) ? p.expense : p.income))
                        .cpAccentable(accented)
                        .lineLimit(1).minimumScaleFactor(0.65)
                        .privacySensitive()
                }
                Spacer(minLength: 6)
            }
            HStack(spacing: 8) {
                pill(p, k, p.expense, "arrow.up", copy.spentMonth, current ? s.month.expense : "—", accented)
                pill(p, k, p.income, "arrow.down", copy.incomeMonth, current ? s.month.income : "—", accented)
            }
            if let text = note(s, copy, current), large || !current {
                Text(text).font(.system(size: 11 * k)).foregroundColor(p.secondary)
                    .lineLimit(1)
                    .privacySensitive(current)
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pill(_ p: Palette, _ k: CGFloat, _ color: Color, _ icon: String, _ caption: String,
                      _ value: String, _ accented: Bool) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10 * k, weight: .bold))
                    .foregroundColor(accented ? .primary : color)
                    .cpAccentable(accented)
                Text(caption).font(.system(size: 11 * k)).foregroundColor(p.secondary)
                    .lineLimit(1).minimumScaleFactor(0.75)
            }
            // Amounts shrink to fit (never cut short), down to 11pt: the same floor as Android.
            Text(value).font(.system(size: 17 * k, weight: .bold)).monospacedDigit()
                .foregroundColor(accented ? .primary : color)
                .cpAccentable(accented)
                .lineLimit(1).minimumScaleFactor(11 / (17 * k))
                .privacySensitive()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9 * k)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(accented ? Color.primary.opacity(0.10) : color.opacity(0.14)))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(accented ? Color.primary.opacity(0.28) : color.opacity(0.2), lineWidth: 1))
    }

    private func note(_ s: Snap, _ copy: WidgetCopy, _ current: Bool) -> String? {
        if !current { return copy.newMonth }
        guard let b = s.nextBill else { return nil }
        let days = b.dueEpochDay - epochDay(entry.date)
        guard days >= 0 && days <= 7 else { return nil }
        return copy.nextBillLine(bill: b, days: days)
    }
}

// MARK: - Budgets

/// Same rules as Android (WidgetSizing.budgetsPlan): as many rows as the height holds, never more
/// than exist; text and bar grow (up to 1.4x) when there is room; spare height becomes padding
/// around each row with the group centred, so a single budget is one larger, centred row.
/// [width] and [height] are the widget's content area; iOS already adds its own margins.
private struct BudgetsPlan {
    let rows: Int
    let scale: CGFloat
    let rowPad: CGFloat

    static let chrome: CGFloat = 26      // "Budgets" header line + gap
    static let rowHeight: CGFloat = 46   // one row at scale 1, with a little air
    static let textHeight: CGFloat = 33  // name line + percentage line at scale 1 (scale with text)
    static let fixedHeight: CGFloat = 6  // the gap between them (does not scale)

    init(width: CGFloat, height: CGFloat, available: Int) {
        let avail = max(Self.rowHeight, height - Self.chrome - 4)
        let fit = max(1, Int(avail / Self.rowHeight))
        let n = max(0, min(available, fit))
        rows = n
        let designH = Self.chrome + 4 + CGFloat(max(n, 1)) * Self.rowHeight
        let raw = min(width / 250, height / designH)
        let s = (min(max(raw, 0.9), 1.4) * 20).rounded() / 20
        scale = s
        let rowH = min(avail / CGFloat(max(n, 1)), Self.rowHeight * s * 1.25)
        rowPad = min(max((rowH - (Self.textHeight * s + Self.fixedHeight)) / 2 * 0.85, 0), 40)
    }
}

struct BudgetsView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    let entry: Entry

    var body: some View {
        let p = palette(entry.snap, scheme)
        RenderingModeReader { accented in
            GeometryReader { g in
                Group {
                    if let s = entry.snap, s.budgetCount > 0, !s.budgets.isEmpty {
                        // Small (2 x 2): one budget as a card, like Android's 2 x 2.
                        if family == .systemSmall { hero(s, p, g.size, accented) } else { content(s, p, g.size, accented) }
                    } else {
                        let copy = WidgetCopy(snap: entry.snap, isSample: entry.isSample)
                        Text(entry.snap == nil ? copy.openToLoad : copy.noBudgets)
                            .font(.system(size: 13)).foregroundColor(p.text)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(width: g.size.width, height: g.size.height)
            }
        }
        .widgetURL(link("coinpath://widget/tab?i=2"))
        .widgetPadding()
        .cpBackground(p)
    }

    private func content(_ s: Snap, _ p: Palette, _ size: CGSize, _ accented: Bool) -> some View {
        let plan = BudgetsPlan(width: size.width, height: size.height, available: s.budgets.count)
        let copy = WidgetCopy(snap: s, isSample: entry.isSample)
        let rows = Array(s.budgets.prefix(plan.rows))
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(copy.budgets).font(.system(size: 12 * plan.scale, weight: .medium)).foregroundColor(p.secondary)
                Spacer()
                Text(copy.budgetCountText)
                    .font(.system(size: 12 * plan.scale)).foregroundColor(p.secondary)
            }
            .padding(.bottom, 8)
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, b in
                    row(b, copy, p, plan.scale, accented)
                        .padding(.vertical, plan.rowPad)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func progressBar(_ p: Palette, _ color: Color, _ pct: Int, _ height: CGFloat, _ accented: Bool) -> some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(accented ? Color.primary.opacity(0.18) : p.track)
                if pct > 0 {
                    Capsule().fill(color)
                        .cpAccentable(accented)
                        .frame(width: max(g.size.height, g.size.width * CGFloat(pct) / 100))
                }
            }
        }
        .frame(height: height)
    }

    /// Small widget: the most-used budget as a card (name, big percentage, bar, amount left),
    /// with a hint when there are more. Same content and scale rule as Android's 2 x 2.
    private func hero(_ s: Snap, _ p: Palette, _ size: CGSize, _ accented: Bool) -> some View {
        let b = s.budgets[0]
        let copy = WidgetCopy(snap: s, isSample: entry.isSample)
        let raw = min(size.width / 140, size.height / 125)
        let k = (min(max(raw, 0.9), 1.3) * 20).rounded() / 20
        let stale = !entry.isSample && b.endEpochDay <= epochDay(entry.date)
        let state = stale ? "ok" : b.state
        let color: Color = state == "over" ? p.expense : (state == "near" ? p.warning : p.primary)
        let pct = stale ? 0 : min(max(b.pct, 0), 100)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Text(b.name).font(.system(size: 15 * k, weight: .bold)).foregroundColor(p.text).lineLimit(1)
                if state != "ok" {
                    Text(state == "over" ? copy.budgetOver : copy.budgetNear)
                        .font(.system(size: 11 * k, weight: .bold))
                        .foregroundColor(accented ? .primary : color)
                        .cpAccentable(accented)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 6).padding(.vertical, 1)
                        .background(RoundedRectangle(cornerRadius: 6).fill(accented ? Color.primary.opacity(0.14) : color.opacity(0.14)))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(accented ? Color.primary.opacity(0.35) : Color.clear, lineWidth: 1))
                }
                Spacer(minLength: 0)
            }
            Text(stale ? "—" : "\(pct)%")
                .font(.system(size: 34 * k, weight: .bold)).monospacedDigit()
                .foregroundColor(p.text).lineLimit(1)
                .privacySensitive()
            progressBar(p, color, pct, 10 * k, accented)
                .privacySensitive()
                .padding(.top, 4)
            HStack(spacing: 6) {
                Text(stale ? copy.newPeriod : b.left)
                    .font(.system(size: 12 * k)).foregroundColor(p.secondary)
                    .monospacedDigit().lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .layoutPriority(1)
                    .privacySensitive(!stale)
                Spacer(minLength: 0)
                if s.budgetCount > 1 {
                    Text(copy.moreBudgetsText)
                        .font(.system(size: 11 * k)).foregroundColor(p.secondary).lineLimit(1)
                }
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private func row(_ b: Snap.BudgetRow, _ copy: WidgetCopy, _ p: Palette, _ k: CGFloat, _ accented: Bool) -> some View {
        let stale = !entry.isSample && b.endEpochDay <= epochDay(entry.date)
        let state = stale ? "ok" : b.state
        let color: Color = state == "over" ? p.expense : (state == "near" ? p.warning : p.primary)
        let pct = stale ? 0 : min(max(b.pct, 0), 100)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(b.name).font(.system(size: 15 * k, weight: .bold)).foregroundColor(p.text).lineLimit(1)
                if state != "ok" {
                    Text(state == "over" ? copy.budgetOver : copy.budgetNear)
                        .font(.system(size: 11 * k, weight: .bold))
                        .foregroundColor(accented ? .primary : color)
                        .cpAccentable(accented)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 6).padding(.vertical, 1)
                        .background(RoundedRectangle(cornerRadius: 6).fill(accented ? Color.primary.opacity(0.14) : color.opacity(0.14)))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(accented ? Color.primary.opacity(0.35) : Color.clear, lineWidth: 1))
                }
                Spacer()
                Text(stale ? copy.newPeriod : b.left)
                    .font(.system(size: 12 * k)).foregroundColor(p.secondary)
                    .monospacedDigit().lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .layoutPriority(1)
                    .privacySensitive(!stale)
            }
            HStack(spacing: 8) {
                progressBar(p, color, pct, 10 * k, accented)
                    .privacySensitive()
                Text(stale ? "" : "\(pct)%")
                    .font(.system(size: 13 * k, weight: .bold)).monospacedDigit()
                    .foregroundColor(p.text)
                    .frame(width: 44 * k, alignment: .trailing)
                    .privacySensitive()
            }
        }
    }
}

// MARK: - Widgets (kind strings must equal CoinpathWidget.iosKind in Dart)

struct CoinpathQuickAdd: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CoinpathQuickAdd", provider: QuickAddProvider()) { entry in
            QuickAddView(entry: entry)
        }
        .configurationDisplayName("Quick Add")
        .description("Add an expense, income or transfer in one tap")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct CoinpathOverview: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CoinpathOverview", provider: Provider()) { entry in
            OverviewView(entry: entry)
        }
        .configurationDisplayName("Overview")
        .description("Balance, this month and your next bill")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct CoinpathBudgets: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CoinpathBudgets", provider: Provider()) { entry in
            BudgetsView(entry: entry)
        }
        .configurationDisplayName("Budgets")
        .description("See which budgets need attention")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct CoinpathWidgetBundle: WidgetBundle {
    var body: some Widget {
        CoinpathQuickAdd()
        CoinpathOverview()
        CoinpathBudgets()
    }
}
