// Coinpath home-screen widgets (WidgetKit, iOS 15+).
//
// Same JSON contract and same look as the Android widgets:
//   Quick Add  (medium)                  Expense / Income / Transfer / first template
//   Overview   (small, medium, large)    balance, month income/spent, "+ Expense", net + bill (large)
//   Budgets    (medium, large)           worst budgets first, progress bars
//
// NOT compiled or run (no Xcode where this was written). See README.md for the Xcode steps.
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
    struct Template: Decodable { let id: String; let name: String }

    let v: Int
    let theme: String?         // "system" | "light" | "dark": the app's own Theme setting
    let privacy: Bool
    let balance: Balance
    let month: Month
    let nextBill: Bill?
    let budgets: [BudgetRow]
    let budgetCount: Int
    let template: Template?
}

extension Snap {
    /// Generic sample data for the widget gallery (never the user's real figures).
    static let sample: Snap = {
        let json = """
        {"v":1,"theme":"system","privacy":false,
         "balance":{"text":"RM4,820.50","negative":false},
         "month":{"key":"0000-00","label":"Nov","income":"RM5,200.00","expense":"RM1,379.50",
                  "net":"+RM3,820.50","netNegative":false},
         "nextBill":null,
         "budgets":[
           {"name":"Dining Out","pct":100,"state":"over","left":"RM18.00 over","endEpochDay":99999},
           {"name":"Groceries","pct":84,"state":"near","left":"RM64.00 left","endEpochDay":99999},
           {"name":"Transport","pct":46,"state":"ok","left":"RM216.00 left","endEpochDay":99999}],
         "budgetCount":3,
         "template":{"id":"sample","name":"Coffee"}}
        """
        return try! JSONDecoder().decode(Snap.self, from: Data(json.utf8))
    }()
}

struct Entry: TimelineEntry {
    let date: Date
    let snap: Snap?
    /// Gallery / placeholder: sample data, and the month and period checks are skipped.
    var isSample: Bool = false
}

private func loadSnap() -> Snap? {
    guard let raw = UserDefaults(suiteName: appGroupId)?.string(forKey: snapshotKey),
          let data = raw.data(using: .utf8),
          let snap = try? JSONDecoder().decode(Snap.self, from: data),
          snap.v == 1 else { return nil }
    return snap
}

/// Days since 1970-01-01 of the local calendar date (same rule as Dart and Kotlin).
private func epochDay(_ date: Date) -> Int {
    let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
    var utc = Calendar(identifier: .gregorian)
    utc.timeZone = TimeZone(identifier: "UTC")!
    let d = utc.date(from: c) ?? date
    return Int(d.timeIntervalSince1970 / 86_400)
}

private func monthKey(_ date: Date) -> String {
    let c = Calendar.current.dateComponents([.year, .month], from: date)
    return String(format: "%04d-%02d", c.year ?? 0, c.month ?? 0)
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), snap: Snap.sample, isSample: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        // The widget gallery asks for a preview: show sample data, never real figures.
        if context.isPreview {
            completion(Entry(date: Date(), snap: Snap.sample, isSample: true))
        } else {
            completion(Entry(date: Date(), snap: loadSnap()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let now = Date()
        // Re-render shortly after midnight so month, "in 2 days" and budget-period
        // staleness are recomputed even if the app is not opened.
        let next = Calendar.current.startOfDay(for: now).addingTimeInterval(86_400 + 60)
        completion(Timeline(entries: [Entry(date: now, snap: loadSnap())], policy: .after(next)))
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

/// The app's own Theme setting wins; "system" follows the phone.
private func palette(_ snap: Snap?, _ scheme: ColorScheme) -> Palette {
    switch snap?.theme {
    case "light": return Palette.light
    case "dark": return Palette.dark
    default: return scheme == .dark ? Palette.dark : Palette.light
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
}

private func link(_ s: String) -> URL { URL(string: s)! }

// MARK: - Quick Add

struct QuickAddView: View {
    @Environment(\.colorScheme) private var scheme
    let entry: Entry

    var body: some View {
        let p = palette(entry.snap, scheme)
        HStack(spacing: 0) {
            tile(p, "Expense", "minus", p.expense, "coinpath://widget/add?type=expense")
            tile(p, "Income", "plus", p.income, "coinpath://widget/add?type=income")
            tile(p, "Transfer", "arrow.left.arrow.right", p.transfer, "coinpath://widget/add?type=transfer")
            templateTile(p)
        }
        .widgetPadding()
        .cpBackground(p)
    }

    @ViewBuilder private func templateTile(_ p: Palette) -> some View {
        if let t = entry.snap?.template,
           let id = t.id.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            tile(p, t.name, "bolt.fill", p.warning, "coinpath://widget/template?id=\(id)")
        } else {
            tile(p, "Templates", "bolt.fill", p.warning, "coinpath://widget/templates")
        }
    }

    private func tile(_ p: Palette, _ title: String, _ icon: String, _ color: Color, _ url: String) -> some View {
        Link(destination: link(url)) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(color)
                    .frame(width: 52, height: 52)
                    .background(color.opacity(0.14))
                    .clipShape(Circle())
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(p.text)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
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
        Group {
            if let s = entry.snap {
                if family == .systemSmall {
                    small(s, p)
                } else {
                    full(s, p)
                }
            } else {
                empty(p)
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
        VStack(alignment: .leading, spacing: 4) {
            Text("Total balance").font(.system(size: 12)).foregroundColor(p.secondary)
            Text("—").font(.system(size: 30, weight: .bold)).foregroundColor(p.text)
            Text("Open Coinpath to load your data").font(.system(size: 11)).foregroundColor(p.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // 2x2: balance and the two month figures; small widgets have a single tap target.
    private func small(_ s: Snap, _ p: Palette) -> some View {
        let current = monthIsCurrent(s)
        return VStack(alignment: .leading, spacing: 0) {
            Text("Total balance").font(.system(size: 12)).foregroundColor(p.secondary)
            Text(s.balance.text)
                .font(.system(size: 28, weight: .bold)).monospacedDigit()
                .minimumScaleFactor(0.5).lineLimit(1)
                .foregroundColor(s.balance.negative ? p.expense : p.text)
                .padding(.top, 2)
            Spacer(minLength: 4)
            line(p.income, "arrow.down", current ? s.month.income : "—")
            line(p.expense, "arrow.up", current ? s.month.expense : "—")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func line(_ color: Color, _ icon: String, _ value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10, weight: .bold))
            Text(value).font(.system(size: 14, weight: .bold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .foregroundColor(color)
        .padding(.top, 2)
    }

    // 4x2 and 4x4
    private func full(_ s: Snap, _ p: Palette) -> some View {
        let current = monthIsCurrent(s)
        let large = family == .systemLarge
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Total balance").font(.system(size: 12)).foregroundColor(p.secondary)
                Spacer()
                Link(destination: link("coinpath://widget/add?type=expense")) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 12, weight: .bold))
                        Text("Expense").font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(p.onPrimary)
                    .padding(.horizontal, 11)
                    .frame(height: 30)
                    .background(p.primary)
                    .clipShape(Capsule())
                }
            }
            Text(s.balance.text)
                .font(.system(size: 34, weight: .bold)).monospacedDigit()
                .minimumScaleFactor(0.5).lineLimit(1)
                .foregroundColor(s.balance.negative ? p.expense : p.text)
                .padding(.top, 2)
            Spacer(minLength: 6)
            if large && current, let net = s.month.net {
                HStack(spacing: 8) {
                    Text("Net · \(s.month.label)").font(.system(size: 12)).foregroundColor(p.secondary)
                    Text(net).font(.system(size: 15, weight: .bold)).monospacedDigit()
                        .foregroundColor((s.month.netNegative ?? false) ? p.expense : p.income)
                }
                Spacer(minLength: 6)
            }
            HStack(spacing: 8) {
                pill(p, p.income, "arrow.down", "Income · \(s.month.label)", current ? s.month.income : "—")
                pill(p, p.expense, "arrow.up", "Spent · \(s.month.label)", current ? s.month.expense : "—")
            }
            if let text = note(s, current), large || !current {
                Text(text).font(.system(size: 11)).foregroundColor(p.secondary)
                    .lineLimit(1).padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pill(_ p: Palette, _ color: Color, _ icon: String, _ caption: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 10, weight: .bold)).foregroundColor(color)
                Text(caption).font(.system(size: 11)).foregroundColor(p.secondary).lineLimit(1)
            }
            Text(value).font(.system(size: 17, weight: .bold)).monospacedDigit()
                .foregroundColor(color).lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(color.opacity(0.14)))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.2), lineWidth: 1))
    }

    private func note(_ s: Snap, _ current: Bool) -> String? {
        if !current { return "New month · open Coinpath to refresh" }
        guard let b = s.nextBill else { return nil }
        let days = b.dueEpochDay - epochDay(entry.date)
        guard days >= 0 && days <= 7 else { return nil }
        let when = days == 0 ? "today" : (days == 1 ? "tomorrow" : "in \(days) days")
        return "Next bill · \(b.name) · \(when) · \(b.amount)"
    }
}

// MARK: - Budgets

struct BudgetsView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    let entry: Entry

    var body: some View {
        let p = palette(entry.snap, scheme)
        Group {
            if let s = entry.snap, s.budgetCount > 0, !s.budgets.isEmpty {
                content(s, p)
            } else {
                Text(entry.snap == nil ? "Open Coinpath to load your data" : "No budgets yet. Tap to create one.")
                    .font(.system(size: 13)).foregroundColor(p.text)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .widgetURL(link("coinpath://widget/tab?i=2"))
        .widgetPadding()
        .cpBackground(p)
    }

    private func content(_ s: Snap, _ p: Palette) -> some View {
        let rows = Array(s.budgets.prefix(family == .systemLarge ? 3 : 2))
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Budgets").font(.system(size: 12, weight: .medium)).foregroundColor(p.secondary)
                Spacer()
                Text(s.budgetCount == 1 ? "1 budget" : "\(s.budgetCount) budgets")
                    .font(.system(size: 12)).foregroundColor(p.secondary)
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { _, b in
                Spacer(minLength: 8)
                row(b, p)
            }
            Spacer(minLength: 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ b: Snap.BudgetRow, _ p: Palette) -> some View {
        let stale = !entry.isSample && b.endEpochDay <= epochDay(entry.date)
        let state = stale ? "ok" : b.state
        let color: Color = state == "over" ? p.expense : (state == "near" ? p.warning : p.primary)
        let pct = stale ? 0 : min(max(b.pct, 0), 100)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(b.name).font(.system(size: 15, weight: .bold)).foregroundColor(p.text).lineLimit(1)
                if state != "ok" {
                    Text(state == "over" ? "Over" : "Near limit")
                        .font(.system(size: 11, weight: .bold)).foregroundColor(color)
                        .padding(.horizontal, 6).padding(.vertical, 1)
                        .background(RoundedRectangle(cornerRadius: 6).fill(color.opacity(0.14)))
                }
                Spacer()
                Text(stale ? "New period · tap to refresh" : b.left)
                    .font(.system(size: 12)).foregroundColor(p.secondary)
                    .monospacedDigit().lineLimit(1)
            }
            HStack(spacing: 8) {
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(p.track)
                        if pct > 0 {
                            Capsule().fill(color)
                                .frame(width: max(g.size.height, g.size.width * CGFloat(pct) / 100))
                        }
                    }
                }
                .frame(height: 10)
                Text(stale ? "" : "\(pct)%")
                    .font(.system(size: 13, weight: .bold)).monospacedDigit()
                    .foregroundColor(p.text)
                    .frame(width: 44, alignment: .trailing)
            }
        }
    }
}

// MARK: - Widgets (kind strings must equal CoinpathWidget.iosKind in Dart)

struct CoinpathQuickAdd: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CoinpathQuickAdd", provider: Provider()) { entry in
            QuickAddView(entry: entry)
        }
        .configurationDisplayName("Quick Add")
        .description("Add an expense, income or transfer in one tap")
        .supportedFamilies([.systemMedium])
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
        .supportedFamilies([.systemMedium, .systemLarge])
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
