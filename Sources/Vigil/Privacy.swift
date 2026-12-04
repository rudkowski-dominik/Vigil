import AppKit
import SQLite3

/// Reads which apps you allowed to use the camera, microphone, screen and other protected resources.
/// macOS keeps these decisions in two TCC databases that only apps with Full Disk Access can read.
enum Privacy {
    /// Each service with its texts: none allowed, one app, several apps. Texts are English and translated when shown.
    static let services: [(key: String, id: String, title: String, none: String, one: String, many: String)] = [
        ("kTCCServiceSystemPolicyAllFiles", "full-disk-access", "Full Disk Access", "No apps can read all your files.",
         "1 app can read all your files. Remove any you don't use.", "%d apps can read all your files. Remove any you don't use."),
        ("kTCCServiceScreenCapture", "screen-recording", "Screen Recording", "No apps can record your screen.",
         "1 app can record your screen. Remove any you don't use.", "%d apps can record your screen. Remove any you don't use."),
        ("kTCCServiceAccessibility", "accessibility", "Accessibility", "No apps can control your Mac.",
         "1 app can control your Mac. Remove any you don't use.", "%d apps can control your Mac. Remove any you don't use."),
        ("kTCCServiceListenEvent", "input-monitoring", "Input Monitoring", "No apps can see what you type.",
         "1 app can see what you type. Remove any you don't use.", "%d apps can see what you type. Remove any you don't use."),
        ("kTCCServiceCamera", "camera", "Camera", "No apps can use your camera.",
         "1 app can use your camera. Remove any you don't use.", "%d apps can use your camera. Remove any you don't use."),
        ("kTCCServiceMicrophone", "microphone", "Microphone", "No apps can use your microphone.",
         "1 app can use your microphone. Remove any you don't use.", "%d apps can use your microphone. Remove any you don't use."),
    ]

    static let databases = [
        "/Library/Application Support/com.apple.TCC/TCC.db",
        NSHomeDirectory() + "/Library/Application Support/com.apple.TCC/TCC.db",
    ]

    static func checks() -> [Check] {
        guard let grants = readGrants() else {
            return [Check(
                id: "app-permissions", title: L("App Permissions"),
                detail: L("To see which apps can use your camera, microphone and screen, give Vigil Full Disk Access. It only reads."),
                status: .info, pane: .fullDiskAccess
            )]
        }
        let checks = services.map { service in
            let items = (grants[service.key] ?? [])
                .map(item(for:))
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            return Check(
                id: service.id, title: L(service.title),
                detail: items.isEmpty ? L(service.none) : L(count: items.count, service.one, service.many),
                status: items.isEmpty ? .pass : .info, pane: .privacy, items: items
            )
        }
        return checks + [leftoverPermissions(checks)].compactMap { $0 }
    }

    /// Allowed clients per service, or nil when the databases can't be read (no Full Disk Access).
    static func readGrants() -> [String: Set<String>]? {
        var grants: [String: Set<String>] = [:]
        var readAny = false
        for path in databases {
            var db: OpaquePointer?
            defer { sqlite3_close(db) }
            // The paths contain spaces, which a SQLite URI needs percent-encoded.
            guard let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
                  sqlite3_open_v2("file:\(encoded)?mode=ro", &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_URI, nil) == SQLITE_OK
            else { continue }
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }
            // auth_value 2 is "allowed", 3 is "limited" (for example a single window).
            let sql = "SELECT service, client FROM access WHERE auth_value >= 2"
            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { continue }
            readAny = true
            while sqlite3_step(statement) == SQLITE_ROW {
                guard let service = sqlite3_column_text(statement, 0), let client = sqlite3_column_text(statement, 1) else { continue }
                grants[String(cString: service), default: []].insert(String(cString: client))
            }
        }
        return readAny ? grants : nil
    }

    /// A client is a bundle identifier, or a path for command-line tools.
    private static func item(for client: String) -> Item {
        if client.hasPrefix("/") {
            let exists = FileManager.default.fileExists(atPath: client)
            return Item(name: (client as NSString).lastPathComponent,
                        detail: exists ? client : L("%@ · no longer installed", client), path: exists ? client : nil)
        }
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: client) {
            return Item(name: FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: ""),
                        detail: client, path: url.path)
        }
        return Item(name: client, detail: L("App no longer installed"))
    }
}
