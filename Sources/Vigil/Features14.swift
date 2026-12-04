import AppKit
import SwiftUI

// MARK: Holiday look

/// An optional holiday look: snow, a Santa hat on the icon and holiday colors.
/// The option is only offered from December 1 to January 10, and the look switches itself off after that, without an update.
enum Holiday {
    static let key = "holiday"
    static let red = Color(red: 0.80, green: 0.13, blue: 0.17)

    static func isSeason(_ date: Date = .now) -> Bool {
        let parts = Calendar(identifier: .gregorian).dateComponents([.month, .day], from: date)
        return parts.month == 12 || (parts.month == 1 && (parts.day ?? 99) <= 10)
    }

    static func active(_ enabled: Bool, on date: Date = .now) -> Bool { enabled && isSeason(date) }
}

/// Snow falling slowly behind the header.
struct Snowfall: View {
    private let flakes: [(x: Double, speed: Double, size: Double, phase: Double)] = (0..<46).map { i in
        let seed = Double(i)
        return (x: (seed * 0.6180339).truncatingRemainder(dividingBy: 1),
                speed: 14 + (seed * 7.3).truncatingRemainder(dividingBy: 18),
                size: 2 + (seed * 3.7).truncatingRemainder(dividingBy: 3.5),
                phase: (seed * 0.414).truncatingRemainder(dividingBy: 1))
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for flake in flakes {
                    let travel = size.height + 10
                    let y = (flake.phase * travel + t * flake.speed).truncatingRemainder(dividingBy: travel) - 5
                    let x = flake.x * size.width + sin(t * 0.6 + flake.phase * 6) * 8
                    let rect = CGRect(x: x, y: y, width: flake.size, height: flake.size)
                    context.fill(Circle().path(in: rect), with: .color(.secondary.opacity(0.35)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// A Santa hat that sits on the app icon.
struct SantaHat: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            HatShape()
                .fill(LinearGradient(colors: [Color(red: 0.92, green: 0.2, blue: 0.22), Holiday.red], startPoint: .top, endPoint: .bottom))
                .frame(width: 46, height: 38)
                .offset(y: -6)
            Circle().fill(.white).frame(width: 13, height: 13)
                .shadow(color: .black.opacity(0.15), radius: 1)
                .offset(x: 25, y: -32)
            Capsule().fill(.white).frame(width: 54, height: 13)
                .shadow(color: .black.opacity(0.15), radius: 1, y: 1)
        }
        .frame(width: 60, height: 50)
    }

    private struct HatShape: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX + 4, y: rect.minY + 6), control: CGPoint(x: rect.midX - 6, y: rect.minY - 6))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.maxX - 6, y: rect.midY))
            path.closeSubpath()
            return path
        }
    }
}

// MARK: Menu bar

/// The shield in the menu bar, shown on its own or while checking in the background.
enum MenuBar {
    static let key = "menuBar"

    static var enabled: Bool { UserDefaults.standard.bool(forKey: key) }

    /// A colored shield: green when all is well, orange when something needs attention, gray while checking.
    static func icon(warnings: Int, checked: Bool) -> NSImage {
        let name = !checked ? "shield" : warnings == 0 ? "checkmark.shield.fill" : "exclamationmark.shield.fill"
        let color: NSColor = !checked ? .secondaryLabelColor : warnings == 0 ? .systemGreen : .systemOrange
        let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
            .applying(.init(paletteColors: [.white, color]))
        let image = NSImage(systemSymbolName: name, accessibilityDescription: "Vigil")?.withSymbolConfiguration(config) ?? NSImage()
        image.isTemplate = false
        return image
    }
}

// MARK: Since the last check

/// What changed compared with the check before: warnings that are new and ones that went away.
struct Change: Equatable {
    var new: [String]
    var fixed: [String]

    var isEmpty: Bool { new.isEmpty && fixed.isEmpty }

    /// Compares warnings by check ID. A warning whose findings changed (`changed`) counts as new too.
    static func between(_ before: Set<String>, _ after: Set<String>, changed: Set<String> = []) -> Change {
        Change(new: after.filter { !before.contains($0) || changed.contains($0) }.sorted(),
               fixed: before.filter { !after.contains($0) }.sorted())
    }

    var summary: String {
        var parts: [String] = []
        if !new.isEmpty { parts.append(L(count: new.count, "1 new warning", "%d new warnings")) }
        if !fixed.isEmpty { parts.append(L(count: fixed.count, "1 fixed", "%d fixed")) }
        return L("Since the last check: %@", parts.joined(separator: ", "))
    }
}

// MARK: Permissions left by removed apps

extension Privacy {
    /// Apps that were removed but still hold a permission. If an app with the same identifier is installed later, it gets the permission without asking.
    static func leftoverPermissions(_ checks: [Check]) -> Check? {
        guard checks.count > 1 else { return nil }
        var services: [String: [String]] = [:]
        for check in checks {
            // Apple's own agents aren't apps you install, so they never show up as installed apps.
            for item in check.items where item.path == nil && !item.name.hasPrefix("com.apple.") {
                services[item.name, default: []].append(check.title)
            }
        }
        let items = services.keys.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
            .map { Item(name: $0, detail: services[$0]!.joined(separator: ", "), status: .warn) }
        return Check(
            id: "leftover-permissions", title: L("Permissions of Removed Apps"),
            detail: items.isEmpty ? L("No removed app still holds a permission.")
                : L(count: items.count, "1 removed app still holds permissions. Remove them, so a new app with the same name can't inherit them.",
                    "%d removed apps still hold permissions. Remove them, so a new app with the same name can't inherit them."),
            status: items.isEmpty ? .pass : .warn, pane: .privacy, items: items
        )
    }
}

// MARK: Report

enum Report {
    static func markdown(_ groups: [CheckGroup], date: Date) -> String {
        let when = date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).locale(Language.current.locale))
        var lines = ["# " + L("Vigil report"), "", "\(Host.current().localizedName ?? "Mac") · \(when)"]
        for group in groups {
            lines += ["", "## \(group.title)"]
            for check in group.checks {
                let mark = switch check.status { case .pass: "✅"; case .warn: "⚠️"; case .info: "ℹ️" }
                lines.append("- \(mark) **\(check.title)**: \(check.detail)")
                for item in check.items { lines.append("  - \(item.name) (\(item.detail))") }
            }
        }
        return lines.joined(separator: "\n")
    }
}

// MARK: PDF

extension Report {
    /// The report as a PDF, laid out on A4 pages.
    @MainActor
    static func pdf(_ groups: [CheckGroup], date: Date) -> Data {
        let text = NSMutableAttributedString()
        func add(_ string: String, _ font: NSFont, _ color: NSColor = .black, indent: CGFloat = 0, after: CGFloat = 4) {
            let style = NSMutableParagraphStyle()
            style.firstLineHeadIndent = indent
            style.headIndent = indent
            style.paragraphSpacing = after
            text.append(NSAttributedString(string: string + "\n", attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style]))
        }
        let checks = groups.flatMap(\.checks)
        let scored = checks.filter { $0.status != .info }
        let when = date.formatted(Date.FormatStyle(date: .long, time: .shortened).locale(Language.current.locale))

        add(L("Vigil report"), .systemFont(ofSize: 24, weight: .bold), after: 2)
        add("\(Host.current().localizedName ?? "Mac") · \(when)", .systemFont(ofSize: 11), .darkGray, after: 2)
        add(L("%d of %d checks passed", scored.filter { $0.status == .pass }.count, scored.count),
            .systemFont(ofSize: 11, weight: .medium), .darkGray, after: 14)

        for group in groups {
            add(group.title, .systemFont(ofSize: 15, weight: .semibold), after: 6)
            for check in group.checks {
                let (mark, color): (String, NSColor) = switch check.status {
                case .pass: ("✓", .systemGreen)
                case .warn: ("!", .systemOrange)
                case .info: ("i", .gray)
                }
                let tab = NSMutableParagraphStyle()
                tab.tabStops = [NSTextTab(textAlignment: .left, location: 16)]
                tab.defaultTabInterval = 16
                let line = NSMutableAttributedString(string: mark + "\t", attributes: [.font: NSFont.systemFont(ofSize: 11, weight: .bold), .foregroundColor: color, .paragraphStyle: tab])
                line.append(NSAttributedString(string: check.title + "\n", attributes: [.font: NSFont.systemFont(ofSize: 11, weight: .semibold), .foregroundColor: NSColor.black, .paragraphStyle: tab]))
                text.append(line)
                add(check.detail, .systemFont(ofSize: 10), .darkGray, indent: 16, after: check.items.isEmpty ? 7 : 2)
                for item in check.items {
                    add("• \(item.name) — \(item.detail)", .systemFont(ofSize: 9), .gray, indent: 24, after: 1)
                }
                if !check.items.isEmpty { add("", .systemFont(ofSize: 4)) }
            }
            add("", .systemFont(ofSize: 6))
        }
        add(L("Vigil only reads. It never changes a setting, sends data anywhere or runs anything as administrator."),
            .systemFont(ofSize: 9), .gray)

        let info = NSPrintInfo()
        info.paperSize = NSSize(width: 595, height: 842)
        info.topMargin = 48; info.bottomMargin = 48; info.leftMargin = 50; info.rightMargin = 50
        info.horizontalPagination = .fit
        info.verticalPagination = .automatic
        info.isVerticallyCentered = false

        let view = NSTextView(frame: NSRect(x: 0, y: 0, width: 495, height: 746))
        view.textStorage?.setAttributedString(text)
        view.isVerticallyResizable = true
        view.sizeToFit()

        // Printing to a file splits the text into pages; a PDF operation on the view would make one long page.
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("vigil-\(UUID().uuidString).pdf")
        defer { try? FileManager.default.removeItem(at: file) }
        info.jobDisposition = .save
        info.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = file
        let operation = NSPrintOperation(view: view, printInfo: info)
        operation.showsPrintPanel = false
        operation.showsProgressPanel = false
        operation.run()
        return (try? Data(contentsOf: file)) ?? Data()
    }

    /// Asks where to save the PDF and saves it.
    @MainActor
    static func savePDF(_ groups: [CheckGroup], date: Date) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.pdf]
        let day = date.formatted(.iso8601.year().month().day())
        panel.nameFieldStringValue = "Vigil \(day).pdf"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? pdf(groups, date: date).write(to: url)
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
}
