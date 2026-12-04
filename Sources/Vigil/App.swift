import AppKit
import Charts
import ServiceManagement
import SwiftUI
import UserNotifications

@main
struct VigilApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    @AppStorage(Background.key) private var background = false
    @AppStorage(MenuBar.key) private var menuBar = false
    @StateObject private var scan = Scan.shared

    init() {
        // `Vigil --report` prints the report to the terminal instead of opening a window.
        if CommandLine.arguments.contains("--report") {
            print(Report.markdown(Checks.all(), date: .now))
            exit(0)
        }
        // `Vigil --pdf FILE` saves the report as a PDF.
        if let index = CommandLine.arguments.firstIndex(of: "--pdf"), index + 1 < CommandLine.arguments.count {
            try? Report.pdf(Checks.all(), date: .now).write(to: URL(fileURLWithPath: CommandLine.arguments[index + 1]))
            exit(0)
        }
    }

    var body: some Scene {
        Window("Vigil", id: "main") {
            ContentView()
        }
        .defaultSize(width: 560, height: 760)
        .windowToolbarStyle(.unifiedCompact)

        Settings {
            SettingsView()
        }

        MenuBarExtra(isInserted: Binding(get: { background || menuBar }, set: { _ in })) {
            MenuContent()
        } label: {
            Image(nsImage: MenuBar.icon(warnings: scan.warnings, checked: !scan.groups.isEmpty))
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        Background.start()
        // Closing the window leaves Vigil in the menu bar when it checks in the background; the Dock icon goes with the window.
        NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: nil, queue: .main) { note in
            guard (note.object as? NSWindow)?.identifier?.rawValue.contains("main") == true, Background.enabled || MenuBar.enabled else { return }
            NSApp.setActivationPolicy(.accessory)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { !(Background.enabled || MenuBar.enabled) }
}

@MainActor
final class Scan: ObservableObject {
    static let shared = Scan()

    @Published var groups: [CheckGroup] = []
    @Published var running = false
    @Published var date: Date?
    @Published var marks = Intended.marks
    @Published var history = History.load()
    /// What changed since the check before, shown under the result.
    @Published var change: Change?

    var checks: [Check] { groups.flatMap(\.checks) }
    var warnings: Int { checks.filter(needsAttention).count }
    var intended: Int { checks.filter(isIntended).count }
    /// Checks with a clear right answer; informational ones are left out of the score.
    var scored: Int { checks.filter { $0.status != .info }.count }

    func isIntended(_ check: Check) -> Bool {
        check.status == .warn && marks[check.id] == Intended.fingerprint(check)
    }

    func needsAttention(_ check: Check) -> Bool {
        check.status == .warn && !isIntended(check)
    }

    func setIntended(_ check: Check, _ intended: Bool) {
        marks[check.id] = intended ? Intended.fingerprint(check) : nil
        Intended.marks = marks
        recordHistory()
    }

    func clearMarks() {
        marks = [:]
        Intended.marks = marks
        recordHistory()
    }

    func run() {
        guard !running else { return }
        running = true
        // Warnings before this check, with what each one found. The first check compares with the last saved result.
        let before: [String: String]? = date == nil
            ? history.last.map { Dictionary(uniqueKeysWithValues: $0.warnings.map { ($0, "") }) }
            : Dictionary(uniqueKeysWithValues: checks.filter(needsAttention).map { ($0.id, Intended.fingerprint($0)) })
        let firstCheck = date == nil
        Task {
            // Checking can finish in a blink; keep the spinner up long enough to show that it ran.
            async let minimum: Void = (try? await Task.sleep(for: .milliseconds(700))) ?? ()
            let result = await Task.detached { Checks.all() }.value
            await minimum
            groups = result
            date = .now
            running = false
            recordHistory()
            guard let before else { return }
            let now = checks.filter(needsAttention)
            // A warning that was there already but now finds something new, such as another background program, counts as new.
            var changed = Set<String>()
            if !firstCheck {
                for check in now where before[check.id].map({ $0 != Intended.fingerprint(check) }) ?? false { changed.insert(check.id) }
            }
            let difference = Change.between(Set(before.keys), Set(now.map(\.id)), changed: changed)
            if !difference.isEmpty { change = difference }
            if !firstCheck {
                Background.notify(about: now.filter { difference.new.contains($0.id) })
            }
        }
    }

    private func recordHistory() {
        guard let date else { return }
        history = History.record(HistoryEntry(date: date, warnings: checks.filter(needsAttention).map(\.id), scored: scored), to: history)
    }

    func title(ofCheck id: String) -> String {
        checks.first { $0.id == id }?.title ?? id
    }
}

/// Checking in the background: Vigil stays in the menu bar, checks every hour and tells you when something new needs attention.
@MainActor
enum Background {
    static let key = "background"
    static let interval: Duration = .seconds(60 * 60)
    private static var timer: Task<Void, Never>?

    static var enabled: Bool { UserDefaults.standard.bool(forKey: key) }

    static func start() {
        timer?.cancel()
        guard enabled else { return }
        timer = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: interval)
                Scan.shared.run()
            }
        }
    }

    /// Turns checking in the background on or off, including opening Vigil when you log in.
    static func set(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: key)
        if on {
            try? SMAppService.mainApp.register()
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        } else {
            try? SMAppService.mainApp.unregister()
            NSApp.setActivationPolicy(.regular)
        }
        start()
    }

    static func notify(about checks: [Check]) {
        guard enabled, !checks.isEmpty else { return }
        let content = UNMutableNotificationContent()
        content.title = checks.count == 1 ? L("%@ needs your attention", checks[0].title)
            : L(count: checks.count, "1 new thing needs your attention", "%d new things need your attention")
        content.body = checks.count == 1 ? checks[0].detail : checks.map(\.title).joined(separator: ", ")
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
    }

    static func showWindow(_ openWindow: OpenWindowAction) {
        NSApp.setActivationPolicy(.regular)
        openWindow(id: "main")
        NSApp.activate(ignoringOtherApps: true)
    }
}

struct ContentView: View {
    @ObservedObject private var scan = Scan.shared
    @AppStorage(Language.key) private var language = Language.current.rawValue
    @AppStorage(Holiday.key) private var holidayEnabled = false
    @State private var copied = false

    private var holiday: Bool { Holiday.active(holidayEnabled) }

    var body: some View {
        Form {
            Section { header }
            ForEach(scan.groups) { group in
                Section(group.title) {
                    ForEach(group.checks) { CheckRow(check: $0) }
                }
            }
            if scan.history.count > 1 {
                Section(L("History")) { HistoryView() }
            }
            if !scan.groups.isEmpty {
                Section {
                    VStack(spacing: 6) {
                        Text(L("Vigil only reads. It never changes a setting, sends data anywhere or runs anything as administrator."))
                        HStack(spacing: 4) {
                            Text("© 2026 Dominik Rudkowski ·")
                            Link(L("Source code"), destination: URL(string: "https://github.com/rudkowski-dominik/Vigil")!)
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                }
            }
        }
        .formStyle(.grouped)
        .tint(holiday ? Holiday.red : .accentColor)
        .frame(minWidth: 480, minHeight: 520)
        .toolbar {
            SettingsLink { Image(systemName: "gearshape") }
                .help(L("Settings"))
        }
        .onAppear { if scan.date == nil { scan.run() } }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            // Coming back from System Settings: show the effect of what the user just changed.
            if scan.date != nil { scan.run() }
        }
        // Check texts are made during a check, so a new language needs a new check.
        .onChange(of: language) { scan.run() }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 84, height: 84)
                .overlay(alignment: .top) {
                    if holiday {
                        SantaHat()
                            .rotationEffect(.degrees(-18))
                            .offset(x: -16, y: -30)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .overlay(alignment: .bottomTrailing) {
                    if let badge = headerBadge {
                        Image(systemName: badge)
                            .font(.system(size: 24))
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, headerColor)
                            .background(Circle().fill(.background).padding(2))
                            .offset(x: 2, y: 2)
                    }
                }
                .padding(.top, holiday ? 30 : 6)

            Text(headline)
                .font(.title2.weight(.semibold))

            Text(subtitle)
                .foregroundStyle(.secondary)

            if let change = scan.change {
                HStack(spacing: 6) {
                    Image(systemName: change.new.isEmpty ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                        .foregroundStyle(change.new.isEmpty ? .green : .orange)
                    Text(change.summary)
                }
                .font(.callout)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(.quaternary.opacity(0.6), in: Capsule())
                .help((change.new.map { "⚠️ " + scan.title(ofCheck: $0) } + change.fixed.map { "✅ " + scan.title(ofCheck: $0) }).joined(separator: "\n"))
            }

            if holiday {
                Text("🎄 " + L("Happy holidays and a safe New Year!"))
                    .font(.callout.weight(.medium))
                    .foregroundStyle(Holiday.red)
            }

            HStack(spacing: 10) {
                Button(action: scan.run) {
                    HStack(spacing: 6) {
                        if scan.running {
                            ProgressView().controlSize(.small)
                        }
                        Text(scan.running ? L("Checking…") : L("Check Again"))
                    }
                    .frame(minWidth: 110)
                }
                .buttonStyle(.borderedProminent)
                .disabled(scan.running)

                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(Report.markdown(scan.groups, date: scan.date ?? .now), forType: .string)
                    withAnimation { copied = true }
                    Task {
                        try? await Task.sleep(for: .seconds(2))
                        withAnimation { copied = false }
                    }
                } label: {
                    Label(copied ? L("Copied") : L("Copy Report"), systemImage: copied ? "checkmark" : "doc.on.doc")
                        .frame(minWidth: 110)
                }
                .disabled(scan.groups.isEmpty)

                Button {
                    Report.savePDF(scan.groups, date: scan.date ?? .now)
                } label: {
                    Label(L("Export PDF…"), systemImage: "doc.richtext")
                }
                .disabled(scan.groups.isEmpty)
            }
            .controlSize(.large)
            .padding(.vertical, 6)
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .background { if holiday { Snowfall() } }
        .animation(.default, value: holiday)
    }

    /// The app icon carries a badge with the result, like a notification badge on a Dock icon.
    private var headerBadge: String? {
        if scan.groups.isEmpty { return nil }
        return scan.warnings == 0 ? "checkmark.circle.fill" : "exclamationmark.circle.fill"
    }

    private var headerColor: Color {
        scan.warnings == 0 ? .green : .orange
    }

    private var headline: String {
        if scan.groups.isEmpty { return L("Checking your Mac…") }
        if scan.warnings == 0 { return L("Your Mac is well protected") }
        return L(count: scan.warnings, "1 thing needs your attention", "%d things need your attention")
    }

    private var subtitle: String {
        guard let date = scan.date else { return L("This takes a few seconds.") }
        let time = date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(Language.current.locale))
        var parts = [L("%d of %d checks passed", scan.scored - scan.warnings - scan.intended, scan.scored)]
        if scan.intended > 0 { parts.append(L("%d marked as intended", scan.intended)) }
        return (parts + [time]).joined(separator: " · ")
    }
}

struct CheckRow: View {
    let check: Check
    @ObservedObject private var scan = Scan.shared
    @State private var expanded = false
    @State private var showingFix = false

    var body: some View {
        Group {
            if check.items.isEmpty {
                summary
            } else {
                DisclosureGroup(isExpanded: $expanded) {
                    ForEach(check.items) { ItemRow(item: $0) }
                } label: {
                    // The whole row opens the list, not only the small arrow.
                    summary
                        .contentShape(Rectangle())
                        .onTapGesture { withAnimation { expanded.toggle() } }
                }
            }
        }
        .contextMenu {
            if check.status == .warn {
                IntendedButton(check: check)
            }
        }
    }

    private var intended: Bool { scan.isIntended(check) }

    private var summary: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            StatusButton(check: check)
            VStack(alignment: .leading, spacing: 2) {
                Text(check.title)
                Text(check.detail)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if intended {
                    Label(L("Marked as intended"), systemImage: "hand.thumbsup")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if let steps = Fixes.steps(for: check) {
                    Button {
                        withAnimation { showingFix.toggle() }
                    } label: {
                        Label(L("How to fix"), systemImage: showingFix ? "chevron.down" : "chevron.right")
                            .font(.caption)
                    }
                    .buttonStyle(.link)
                    .padding(.top, 2)
                    if showingFix {
                        Text(steps)
                            .font(.callout)
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 6))
                    }
                }
            }
            Spacer(minLength: 8)
            if check.status != .pass, !intended, let pane = check.pane {
                Button(pane == .fullDiskAccess ? L("Allow…") : L("Open Settings")) { pane.open() }
                    .controlSize(.small)
            }
        }
        .padding(.vertical, 2)
    }
}

/// Marks a warning as intended, or brings it back.
struct IntendedButton: View {
    let check: Check
    @ObservedObject private var scan = Scan.shared

    var body: some View {
        if scan.isIntended(check) {
            Button(L("Show as Warning Again")) { withAnimation { scan.setIntended(check, false) } }
        } else {
            Button(L("Mark as Intended")) { withAnimation { scan.setIntended(check, true) } }
        }
    }
}

struct ItemRow: View {
    let item: Item

    var body: some View {
        HStack(spacing: 10) {
            icon.frame(width: 22, height: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(item.name).lineLimit(1)
                Text(item.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer(minLength: 8)
            if item.status == .warn { StatusIcon(status: .warn) }
        }
        .help(item.path ?? item.detail)
        .contextMenu {
            if let path = item.path {
                Button(L("Show in Finder")) { NSWorkspace.shared.selectFile(path, inFileViewerRootedAtPath: "") }
            }
        }
    }

    @ViewBuilder private var icon: some View {
        if let path = item.path, FileManager.default.fileExists(atPath: path) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: path)).resizable()
        } else {
            Image(systemName: "questionmark.app.dashed").font(.title3).foregroundStyle(.tertiary)
        }
    }
}

/// The status icon of a check. Clicking it explains what the status means.
struct StatusButton: View {
    let check: Check
    @ObservedObject private var scan = Scan.shared
    @State private var showing = false

    private var intended: Bool { scan.isIntended(check) }

    var body: some View {
        Button { showing.toggle() } label: { StatusIcon(status: check.status, intended: intended) }
            .buttonStyle(.plain)
            .help(title)
            .popover(isPresented: $showing, arrowEdge: .bottom) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title).font(.headline)
                    Text(explanation).fixedSize(horizontal: false, vertical: true)
                    if check.status == .warn {
                        IntendedButton(check: check)
                            .padding(.top, 4)
                    }
                }
                .padding(14)
                .frame(width: 290, alignment: .leading)
            }
    }

    private var title: String {
        if intended { return L("Marked as intended") }
        return switch check.status {
        case .pass: L("Passed")
        case .warn: L("Needs your attention")
        case .info: L("For your information")
        }
    }

    private var explanation: String {
        if intended {
            return L("You said this is set up on purpose, so it doesn't count as a warning. If what Vigil finds here changes, it becomes a warning again.")
        }
        let list = check.items.isEmpty ? "" : " " + L("Click the row to see the list.")
        return switch check.status {
        case .pass: L("This setting protects your Mac.")
        case .warn: L("This could put your Mac or your data at risk. The description says why. Where there is an Open Settings button, it takes you to the place to change it. If you set it up on purpose, mark it as intended.")
        case .info: L("There's no single right answer here, so it doesn't count toward the score. Check that you recognize and expect what Vigil found.") + list
        }
    }
}

struct StatusIcon: View {
    let status: Status
    var intended = false

    var body: some View {
        if intended {
            Image(systemName: "checkmark.circle").foregroundStyle(.secondary)
        } else {
            switch status {
            case .pass: Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            case .warn: Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            case .info: Image(systemName: "info.circle.fill").foregroundStyle(.secondary)
            }
        }
    }
}

/// Warnings over time, and what changed between checks.
struct HistoryView: View {
    @ObservedObject private var scan = Scan.shared

    var body: some View {
        let entries = Array(scan.history.suffix(30))
        Chart(entries) { entry in
            LineMark(x: .value(L("Date"), entry.date), y: .value(L("Warnings"), entry.warnings.count))
                .interpolationMethod(.stepEnd)
            PointMark(x: .value(L("Date"), entry.date), y: .value(L("Warnings"), entry.warnings.count))
        }
        .foregroundStyle(.orange)
        .chartYScale(domain: 0...max(entries.map(\.warnings.count).max() ?? 0, 3))
        .chartYAxis { AxisMarks(values: .automatic(desiredCount: 3)) }
        .frame(height: 110)
        .padding(.vertical, 6)

        ForEach(changes.prefix(5), id: \.date) { change in
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(change.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).locale(Language.current.locale)))
                    Spacer()
                    Text(L(count: change.count, "1 warning", "%d warnings")).foregroundStyle(.secondary)
                }
                if !change.fixed.isEmpty {
                    Label(L("Fixed: %@", change.fixed.map(scan.title(ofCheck:)).joined(separator: ", ")), systemImage: "checkmark.circle")
                        .foregroundStyle(.green)
                }
                if !change.new.isEmpty {
                    Label(L("New: %@", change.new.map(scan.title(ofCheck:)).joined(separator: ", ")), systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                }
            }
            .font(.callout)
        }
    }

    /// Entries where the set of warnings changed, newest first.
    private var changes: [(date: Date, count: Int, fixed: [String], new: [String])] {
        zip(scan.history, scan.history.dropFirst()).compactMap { previous, entry in
            let fixed = previous.warnings.filter { !entry.warnings.contains($0) }
            let new = entry.warnings.filter { !previous.warnings.contains($0) }
            return fixed.isEmpty && new.isEmpty ? nil : (entry.date, entry.warnings.count, fixed, new)
        }.reversed()
    }
}

struct SettingsView: View {
    @AppStorage(Language.key) private var language = Language.current.rawValue
    @AppStorage(Background.key) private var background = false
    @AppStorage(MenuBar.key) private var menuBar = false
    @AppStorage(Holiday.key) private var holiday = false
    @ObservedObject private var scan = Scan.shared

    var body: some View {
        Form {
            Picker(L("Language"), selection: $language) {
                ForEach(Language.allCases) { Text($0.name).tag($0.rawValue) }
            }
            Section {
                Toggle(L("Check in the background"), isOn: Binding(get: { background }, set: { Background.set($0) }))
            } footer: {
                Text(L("Vigil stays in the menu bar, opens when you log in, checks every hour and tells you when something new needs attention."))
                    .foregroundStyle(.secondary)
            }
            Section {
                Toggle(L("Show in the menu bar"), isOn: $menuBar)
            } footer: {
                Text(L("A shield in the menu bar: green when all is well, orange when something needs your attention."))
                    .foregroundStyle(.secondary)
            }
            if Holiday.isSeason() {
                Section {
                    Toggle("🎄 " + L("Holiday look"), isOn: $holiday)
                } footer: {
                    Text(L("Snow, a Santa hat and holiday colors. Available until January 10."))
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                Button(L("Show All Marked Warnings Again")) { scan.clearMarks() }
                    .disabled(scan.marks.isEmpty)
                Button(L("Clear History")) {
                    History.clear()
                    scan.history = []
                }
                .disabled(scan.history.isEmpty)
            }
        }
        .formStyle(.grouped)
        .frame(width: 420)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// The menu shown from the shield in the menu bar when Vigil checks in the background.
struct MenuContent: View {
    @ObservedObject private var scan = Scan.shared
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Text(scan.groups.isEmpty ? L("Checking your Mac…")
             : scan.warnings == 0 ? L("Your Mac is well protected")
             : L(count: scan.warnings, "1 thing needs your attention", "%d things need your attention"))
        ForEach(scan.checks.filter(scan.needsAttention)) { check in
            Button("⚠️ " + check.title) { Background.showWindow(openWindow) }
        }
        Divider()
        Button(L("Open Vigil")) { Background.showWindow(openWindow) }
        Button(L("Check Now")) { scan.run() }
            .disabled(scan.running)
        Divider()
        Button(L("Quit Vigil")) { NSApp.terminate(nil) }
    }
}
