import Foundation

/// Every check Vigil runs. Each one only reads; none needs an administrator password.
enum Checks {
    static func all() -> [CheckGroup] {
        [
            CheckGroup(title: L("Protection"), checks: [fileVault(), firewall(), systemIntegrity(), gatekeeper(), updates(), pendingUpdates(), xProtect(), findMy()]),
            CheckGroup(title: L("Sign-In"), checks: [screenLock(), automaticLogin(), guestAccount()]),
            CheckGroup(title: L("Sharing"), checks: sharingServices() + [Leaks.authorizedKeys(), airDrop(), networkListeners()]),
            CheckGroup(title: L("Who Has Access"), checks: Privacy.checks() + [Leaks.browserExtensions()]),
            CheckGroup(title: L("What Could Leak"), checks: Leaks.checks()),
            CheckGroup(title: L("Runs Automatically"), checks: [launchItems(), systemExtensions(), management()]),
        ]
    }

    // MARK: Protection

    static func fileVault() -> Check {
        let on = System.run("/usr/bin/fdesetup", ["status"]).output.contains("FileVault is On")
        return Check(
            id: "filevault", title: "FileVault",
            detail: on ? L("Your disk is encrypted. Nobody can read it without your password.")
                       : L("Your disk isn't encrypted. Anyone holding your Mac can read your files."),
            status: on ? .pass : .warn, pane: .privacy
        )
    }

    static func firewall() -> Check {
        let tool = "/usr/libexec/ApplicationFirewall/socketfilterfw"
        // State 1 is on, 2 blocks all incoming connections. If the state can't be read, don't report a pass.
        let state = System.run(tool, ["--getglobalstate"]).output.firstMatch(of: #/State = (\d)/#).flatMap { Int($0.1) }
        let on = (state ?? 0) > 0
        let stealth = System.run(tool, ["--getstealthmode"]).output.contains(" on")
        return Check(
            id: "firewall", title: L("Firewall"),
            detail: !on ? L("Off. Apps can accept connections from any device on your network.")
                : stealth ? L("Blocks unwanted incoming connections, and your Mac doesn't answer probes.")
                : L("Blocks unwanted incoming connections."),
            status: on ? .pass : .warn, pane: .firewall
        )
    }

    static func systemIntegrity() -> Check {
        let on = System.run("/usr/bin/csrutil", ["status"]).output.contains("status: enabled")
        return Check(
            id: "sip", title: L("System Integrity Protection"),
            detail: on ? L("macOS system files can't be modified, even by an administrator.")
                       : L("Off. Malware with your password could change macOS itself. Turn it on from Recovery."),
            status: on ? .pass : .warn
        )
    }

    static func gatekeeper() -> Check {
        let on = System.run("/usr/sbin/spctl", ["--status"]).output.contains("assessments enabled")
        return Check(
            id: "gatekeeper", title: "Gatekeeper",
            detail: on ? L("Apps are checked for known malware and a valid signature before they open.")
                       : L("Off. Any app opens without being checked."),
            status: on ? .pass : .warn, pane: .privacy
        )
    }

    static let softwareUpdatePreferences = "/Library/Preferences/com.apple.SoftwareUpdate.plist"

    static func updates() -> Check {
        let prefs = System.preferences(softwareUpdatePreferences)
        // A missing key means the macOS default, which is on.
        let off = ["AutomaticCheckEnabled", "CriticalUpdateInstall", "ConfigDataInstall"]
            .filter { (prefs[$0] as? Bool) == false }
        return Check(
            id: "security-updates", title: L("Security Updates"),
            detail: off.isEmpty ? L("Security responses and system data files install automatically.")
                                : L("Automatic security updates are off. Fixes for attacks arrive late or not at all."),
            status: off.isEmpty ? .pass : .warn, pane: .softwareUpdate
        )
    }

    /// Updates that Software Update already found and that wait to be installed.
    /// Read from its last check, so Vigil itself doesn't go online.
    static func pendingUpdates() -> Check {
        let prefs = System.preferences(softwareUpdatePreferences)
        let updates = prefs["RecommendedUpdates"] as? [[String: Any]] ?? []
        let items = updates.map { update in
            Item(name: update["Display Name"] as? String ?? L("Update"), detail: update["Display Version"] as? String ?? "")
        }
        let checked = (prefs["LastSuccessfulDate"] as? Date).map {
            L("Last checked %@.", $0.formatted(.relative(presentation: .named).locale(Language.current.locale)))
        }
        return Check(
            id: "pending-updates", title: L("Waiting Updates"),
            detail: items.isEmpty ? ([L("macOS is up to date.")] + [checked].compactMap { $0 }).joined(separator: " ")
                : L(count: items.count, "1 update is waiting to be installed. Updates fix security holes that attackers know about.",
                    "%d updates are waiting to be installed. Updates fix security holes that attackers know about."),
            status: items.isEmpty ? .pass : .warn, pane: .softwareUpdate, items: items
        )
    }

    static func xProtect() -> Check {
        let path = "/Library/Apple/System/Library/CoreServices/XProtect.bundle/Contents/Info.plist"
        let version = System.preferences(path)["CFBundleShortVersionString"] as? String
        let modified = (try? FileManager.default.attributesOfItem(atPath: path))?[.modificationDate] as? Date
        guard let version, let modified else {
            return Check(id: "xprotect", title: "XProtect", detail: L("Couldn't find Apple's built-in malware definitions."), status: .warn, pane: .softwareUpdate)
        }
        let days = Calendar.current.dateComponents([.day], from: modified, to: .now).day ?? 0
        let when = modified.formatted(.relative(presentation: .named).locale(Language.current.locale))
        return Check(
            id: "xprotect", title: "XProtect",
            detail: days > 60 ? L("Malware definitions are out of date (version %@, updated %@).", version, when)
                              : L("Malware definitions are current (version %@, updated %@).", version, when),
            status: days > 60 ? .warn : .pass, pane: .softwareUpdate
        )
    }

    /// Find My Mac also turns on Activation Lock, so a stolen Mac can't be erased and reused.
    static func findMy() -> Check {
        let enabled = System.preferences("/Library/Preferences/com.apple.FindMyMac.plist")["FMMEnabled"] as? Bool
        return Check(
            id: "find-my", title: L("Find My Mac"),
            detail: enabled == true ? L("On. You can locate, lock or erase your Mac if it's lost, and a thief can't reuse it.")
                : enabled == false ? L("Off. If your Mac is lost or stolen, you can't locate, lock or erase it.")
                : L("Couldn't tell whether Find My Mac is on."),
            status: enabled == true ? .pass : enabled == false ? .warn : .info, pane: .appleAccount
        )
    }

    // MARK: Sign-In

    static func screenLock() -> Check {
        let output = System.run("/usr/sbin/sysadminctl", ["-screenLock", "status"]).output
        let seconds: Int? = if output.contains("immediate") { 0 }
            else if let match = output.firstMatch(of: #/delay is (\d+) seconds/#) { Int(match.1) }
            else { nil }
        guard let seconds else {
            return Check(id: "screen-lock", title: L("Screen Lock"), detail: L("Your Mac doesn't ask for a password after sleep or the screen saver."), status: .warn, pane: .lockScreen)
        }
        // Abbreviated units ("1 godz.") read correctly in sentences of languages with grammatical cases, where "1 godzina" wouldn't.
        let width: Duration.UnitsFormatStyle.UnitWidth = Language.current == .en ? .wide : .abbreviated
        let delay = Duration.seconds(seconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: width).locale(Language.current.locale))
        return Check(
            id: "screen-lock", title: L("Screen Lock"),
            detail: seconds == 0 ? L("Asks for your password immediately after sleep or the screen saver.")
                : seconds <= 300 ? L("Asks for your password %@ after sleep or the screen saver.", delay)
                : L("Asks for your password only %@ after sleep. Anyone nearby can use your Mac until then.", delay),
            status: seconds <= 300 ? .pass : .warn, pane: .lockScreen
        )
    }

    static func automaticLogin() -> Check {
        let user = System.preferences("/Library/Preferences/com.apple.loginwindow.plist")["autoLoginUser"] as? String
        return Check(
            id: "automatic-login", title: L("Automatic Login"),
            detail: user.map { L("On for %@. Anyone who restarts your Mac gets into your account.", $0) }
                ?? L("Off. Your Mac asks for a password when it starts."),
            status: user == nil ? .pass : .warn, pane: .users
        )
    }

    static func guestAccount() -> Check {
        let on = System.preferences("/Library/Preferences/com.apple.loginwindow.plist")["GuestEnabled"] as? Bool ?? false
        return Check(
            id: "guest", title: L("Guest User"),
            detail: on ? L("On. Anyone can log in without a password.") : L("Off."),
            status: on ? .warn : .pass, pane: .users
        )
    }

    // MARK: Sharing

    static func sharingServices() -> [Check] {
        let services = [
            ("ssh", L("Remote Login (SSH)"), "com.openssh.sshd", L("Anyone on your network who knows a user's password can run commands.")),
            ("screen-sharing", L("Screen Sharing"), "com.apple.screensharing", L("Anyone on your network who knows a user's password can see and control this Mac.")),
            ("file-sharing", L("File Sharing"), "com.apple.smbd", L("Shared folders can be opened from other devices on your network.")),
            ("remote-apple-events", L("Remote Apple Events"), "com.apple.AEServer", L("Apps on other Macs can send commands to apps on this one.")),
        ]
        return services.map { id, title, label, risk in
            let on = System.isServiceLoaded(label)
            return Check(id: id, title: title, detail: on ? L("On.") + " " + risk : L("Off."), status: on ? .warn : .pass, pane: .sharing)
        }
    }

    static func airDrop() -> Check {
        let mode = CFPreferencesCopyAppValue("DiscoverableMode" as CFString, "com.apple.sharingd" as CFString) as? String
        let everyone = mode == "Everyone"
        return Check(
            id: "airdrop", title: "AirDrop",
            detail: everyone ? L("Visible to everyone nearby. Strangers can send you files.")
                             : mode == "Off" ? L("Off.") : L("Visible to your contacts only."),
            status: everyone ? .warn : .pass, pane: .airDrop
        )
    }

    /// Apps listening for connections on a network address, not just on this Mac (127.0.0.1).
    /// lsof only sees processes that run as you, so system services are covered by the sharing checks above.
    static func networkListeners() -> Check {
        let output = System.run("/usr/sbin/lsof", ["-nP", "-iTCP", "-sTCP:LISTEN", "-FpcnT"]).output
        var ports: [Int32: (command: String, ports: Set<String>)] = [:]
        var pid: Int32 = 0, command = ""
        for line in output.split(separator: "\n") {
            let value = String(line.dropFirst())
            switch line.first {
            case "p": pid = Int32(value) ?? 0
            case "c": command = value
            case "n":
                guard !value.hasPrefix("127.") && !value.hasPrefix("[::1]") && !value.hasPrefix("localhost") else { continue }
                let port = String(value.split(separator: ":").last ?? "")
                ports[pid, default: (command, [])].ports.insert(port)
            default: break
            }
        }

        var byPath: [String: (name: String, ports: Set<String>)] = [:]
        for (pid, entry) in ports {
            // lsof cuts command names to 9 characters, so prefer the app or file name from the full path.
            let path = System.path(ofProcess: pid) ?? entry.command
            let name = appName(forExecutable: path) ?? (path.hasPrefix("/") ? (path as NSString).lastPathComponent : entry.command)
            byPath[path, default: (name, [])].ports.formUnion(entry.ports)
        }
        var items: [Item] = []
        for (path, entry) in byPath {
            let signer = CodeSignature.signer(of: path)
            let sortedPorts: [String] = entry.ports.sorted { (a: String, b: String) -> Bool in (Int(a) ?? 0) < (Int(b) ?? 0) }
            let portList: String = sortedPorts.joined(separator: ", ")
            let status: Status = signer == .apple ? .pass : .info
            let detail: String = L("%@ · port %@", signer.description, portList)
            items.append(Item(name: entry.name, detail: detail, path: bundlePath(forExecutable: path) ?? path, status: status))
        }
        items.sort { $0.name.localizedStandardCompare($1.name) == .orderedAscending }

        let others = items.filter { $0.status != .pass }
        return Check(
            id: "listeners", title: L("Apps Accepting Connections"),
            detail: others.isEmpty ? L("Only macOS accepts connections from other devices.")
                : L(count: others.count, "1 app accepts connections from other devices on your network. Make sure you expect this.",
                    "%d apps accept connections from other devices on your network. Make sure you expect this."),
            status: others.isEmpty ? .pass : .info, pane: .firewall, items: items
        )
    }

    // MARK: Runs Automatically

    static func launchItems() -> Check {
        let folders = [
            NSHomeDirectory() + "/Library/LaunchAgents",
            "/Library/LaunchAgents",
            "/Library/LaunchDaemons",
        ]
        var items: [Item] = []
        for folder in folders {
            let files = (try? FileManager.default.contentsOfDirectory(atPath: folder)) ?? []
            for file in files where file.hasSuffix(".plist") {
                let plist = System.preferences("\(folder)/\(file)")
                if plist["Disabled"] as? Bool == true { continue }
                let label = plist["Label"] as? String ?? String(file.dropLast(6))
                let program = plist["Program"] as? String ?? (plist["ProgramArguments"] as? [String])?.first
                guard let program else {
                    // BundleProgram items live inside an app and are listed under Login Items in System Settings.
                    items.append(Item(name: label, detail: L("Runs a program inside an app"), path: nil, status: .info))
                    continue
                }
                let signer = CodeSignature.signer(of: program)
                let kind = folder.hasSuffix("Daemons") ? L("Runs as root") : L("Runs when you log in")
                items.append(Item(name: label, detail: "\(signer.description) · \(kind)",
                                  path: bundlePath(forExecutable: program) ?? program, status: signer.status == .pass ? .info : signer.status))
            }
        }
        items.sort { ($0.status, $1.name) > ($1.status, $0.name) }
        let flagged = items.filter { $0.status == .warn }
        return Check(
            id: "launch-items", title: L("Launch Agents and Daemons"),
            detail: items.isEmpty ? L("No third-party programs start automatically.")
                : flagged.isEmpty ? L(count: items.count, "1 background program starts automatically. It's signed by a known developer.",
                                      "%d background programs start automatically. All are signed by a known developer.")
                : L(count: flagged.count, "1 background program isn't signed by a known developer. Check that you recognize it.",
                    "%d background programs aren't signed by a known developer. Check that you recognize them."),
            status: items.isEmpty ? .pass : flagged.isEmpty ? .info : .warn, pane: .loginItems, items: items
        )
    }

    static func systemExtensions() -> Check {
        let output = System.run("/usr/bin/systemextensionsctl", ["list"]).output
        let items = output.split(separator: "\n").compactMap { line -> Item? in
            // Empty columns matter: an extension that isn't enabled has a blank first column.
            let columns = line.split(separator: "\t", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
            guard columns.count >= 6, columns[5].contains("enabled") else { return nil }
            return Item(name: columns[4], detail: L("%@ · team %@", columns[3], columns[2]))
        }
        return Check(
            id: "system-extensions", title: L("System Extensions"),
            detail: items.isEmpty ? L("None installed.")
                : L(count: items.count, "1 extension runs with deep access to the system, for example a network filter or driver.",
                    "%d extensions run with deep access to the system, for example network filters or drivers."),
            status: items.isEmpty ? .pass : .info, pane: .loginItems, items: items
        )
    }

    static func management() -> Check {
        let managed = System.run("/usr/bin/profiles", ["status", "-type", "enrollment"]).output.contains("MDM enrollment: Yes")
        return Check(
            id: "management", title: L("Device Management"),
            detail: managed ? L("This Mac is managed by an organization, which can install apps and change settings.")
                            : L("This Mac isn't managed by an organization."),
            status: managed ? .info : .pass
        )
    }

    // MARK: Helpers

    /// The .app that contains an executable, if any.
    static func bundlePath(forExecutable path: String) -> String? {
        guard let range = path.range(of: ".app/", options: .backwards) else { return nil }
        return String(path[..<range.lowerBound]) + ".app"
    }

    static func appName(forExecutable path: String) -> String? {
        guard let bundle = bundlePath(forExecutable: path) else { return nil }
        return FileManager.default.displayName(atPath: bundle).replacingOccurrences(of: ".app", with: "")
    }
}
