import CoreWLAN
import Foundation
import Security
import SystemConfiguration

/// Things on this Mac that could let your data or traffic slip out. Like every other check, these only read.
/// Secrets are never shown: Vigil reports which file holds one and what kind it is, not its value.
enum Leaks {
    static func checks() -> [Check] {
        [sshKeys(), secrets(), envFiles(), trustedCertificates(), proxy(), dns(), wifi(), computerName(), backups()]
    }

    static let home = NSHomeDirectory()

    // MARK: SSH keys

    static func sshKeys() -> Check {
        let folder = home + "/.ssh"
        let files = (try? FileManager.default.contentsOfDirectory(atPath: folder)) ?? []
        var items: [Item] = []
        for file in files.sorted() {
            let path = "\(folder)/\(file)"
            // Private keys are small; skipping big files avoids reading anything else that ended up here.
            guard let size = (try? FileManager.default.attributesOfItem(atPath: path))?[.size] as? Int, size < 64_000,
                  let text = try? String(contentsOfFile: path, encoding: .utf8),
                  let protected = isPassphraseProtected(privateKey: text)
            else { continue }
            items.append(Item(name: file, detail: protected ? L("Protected with a passphrase") : L("No passphrase"),
                              path: path, status: protected ? .pass : .warn))
        }
        let open = items.filter { $0.status == .warn }
        return Check(
            id: "ssh-keys", title: L("SSH Keys"),
            detail: items.isEmpty ? L("No private SSH keys found.")
                : open.isEmpty ? L("Every private key is protected with a passphrase.")
                : L(count: open.count, "1 private key has no passphrase. Any app that reads the file can sign in to your servers as you.",
                    "%d private keys have no passphrase. Any app that reads the file can sign in to your servers as you."),
            status: open.isEmpty ? .pass : .warn, items: items
        )
    }

    /// Whether a private key file is encrypted, or nil if the text isn't a private key.
    static func isPassphraseProtected(privateKey text: String) -> Bool? {
        if text.contains("-----BEGIN ENCRYPTED PRIVATE KEY-----") { return true }
        if text.contains("-----BEGIN OPENSSH PRIVATE KEY-----") {
            // The OpenSSH format starts with "openssh-key-v1\0", then the length and name of the cipher ("none" if unencrypted).
            let body = text.split(separator: "\n").filter { !$0.hasPrefix("-----") }.joined()
            guard let data = Data(base64Encoded: body), data.count > 19 else { return nil }
            let length = data[15..<19].reduce(0) { $0 << 8 | Int($1) }
            guard data.count >= 19 + length else { return nil }
            return String(decoding: data[19..<(19 + length)], as: UTF8.self) != "none"
        }
        if text.firstMatch(of: #/-----BEGIN [A-Z ]*PRIVATE KEY-----/#) != nil {
            // Older PEM keys mark encryption with a header.
            return text.contains("ENCRYPTED")
        }
        return nil
    }

    // MARK: Tokens and passwords in plain text

    /// Patterns for secrets typed into a shell or saved in a file. Order matters: specific formats come first.
    /// Kinds are English; they are translated when shown.
    static let patterns: [(kind: String, regex: Regex<AnyRegexOutput>)] = [
        ("private key", try! Regex(#"-----BEGIN [A-Z ]*PRIVATE KEY-----"#)),
        ("GitHub token", try! Regex(#"\b(gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{22,})"#)),
        ("AWS key", try! Regex(#"\bAKIA[0-9A-Z]{16}\b"#)),
        ("Anthropic key", try! Regex(#"\bsk-ant-[A-Za-z0-9_-]{20,}"#)),
        ("OpenAI key", try! Regex(#"\bsk-(proj-)?[A-Za-z0-9_-]{32,}"#)),
        ("Stripe key", try! Regex(#"\b[sr]k_live_[0-9A-Za-z]{20,}"#)),
        ("Slack token", try! Regex(#"\bxox[abposr]-[A-Za-z0-9-]{10,}"#)),
        ("Google API key", try! Regex(#"\bAIza[0-9A-Za-z_-]{35}"#)),
        ("password in a URL", try! Regex(#"[a-z]+://[^/\s:@]+:[^/\s@$]{3,}@"#)),
        // Assignments such as `export API_TOKEN=abc123…`. A value starting with $ is a reference, not a secret.
        ("password or token", try! Regex(#"(?i)\b[a-z0-9_]*(token|secret|password|passwd|api_?key)[a-z0-9_]*\s*=\s*["']?[^\s"'$]{8,}"#)),
        ("password or token", try! Regex(#"(?i)--(password|token|api-key)[= ]["']?[^\s"'$-][^\s"']{5,}"#)),
    ]

    /// Configuration files that keep credentials in plain text, with the line that gives one away.
    static let credentialFiles: [(path: String, kind: String, regex: Regex<AnyRegexOutput>)] = [
        ("/.aws/credentials", "AWS secret key", try! Regex(#"aws_secret_access_key\s*="#)),
        ("/.netrc", "password", try! Regex(#"\bpassword\s+\S"#)),
        ("/.git-credentials", "Git password", try! Regex(#"://[^/\s:@]+:[^/\s@]+@"#)),
        ("/.npmrc", "npm token", try! Regex(#"_(authToken|auth|password)\s*="#)),
        ("/.yarnrc.yml", "npm token", try! Regex(#"npmAuthToken\s*:"#)),
        ("/.pypirc", "PyPI password", try! Regex(#"password\s*[=:]"#)),
        ("/.docker/config.json", "Docker password", try! Regex(#""auth"\s*:\s*"[^"]+""#)),
        ("/.config/gh/hosts.yml", "GitHub token", try! Regex(#"oauth_token\s*:"#)),
        ("/.kube/config", "Kubernetes token", try! Regex(#"\b(token|password)\s*:\s*\S"#)),
        ("/.pgpass", "PostgreSQL password", try! Regex(#"(?m)^[^#:\n]+:[^:\n]+:[^:\n]+:[^:\n]+:\S"#)),
        ("/.terraform.d/credentials.tfrc.json", "Terraform token", try! Regex(#""token"\s*:\s*"[^"]+""#)),
        ("/.config/gcloud/application_default_credentials.json", "Google Cloud key", try! Regex(#""(refresh_token|private_key)"\s*:"#)),
        ("/.cargo/credentials.toml", "Cargo token", try! Regex(#"\btoken\s*=\s*"[^"]+""#)),
        ("/.composer/auth.json", "Composer token", try! Regex(#""(password|github-oauth|bearer|gitlab-token)"\s*:"#)),
        ("/.m2/settings.xml", "Maven password", try! Regex(#"<password>[^<$]"#)),
        ("/.s3cfg", "AWS secret key", try! Regex(#"secret_key\s*=\s*\S"#)),
        ("/.config/rclone/rclone.conf", "rclone password", try! Regex(#"(?m)^\s*(pass|token|secret_access_key|client_secret)\s*=\s*\S"#)),
    ]

    /// Kinds of secret found in a text, translated, and how many lines hold one.
    static func scan(_ text: String) -> (kinds: [String], lines: Int) {
        var kinds: [String] = [], lines = 0
        for line in text.split(separator: "\n") {
            guard let kind = patterns.first(where: { line.firstMatch(of: $0.regex) != nil })?.kind else { continue }
            lines += 1
            if !kinds.contains(L(kind)) { kinds.append(L(kind)) }
        }
        return (kinds, lines)
    }

    static func secrets() -> Check {
        var items: [Item] = []

        var histories = [home + "/.zsh_history", home + "/.bash_history"]
        let sessions = home + "/.zsh_sessions"
        histories += ((try? FileManager.default.contentsOfDirectory(atPath: sessions)) ?? [])
            .filter { $0.hasSuffix(".history") }.map { "\(sessions)/\($0)" }
        for path in histories {
            guard let data = FileManager.default.contents(atPath: path) else { continue }
            let found = scan(String(decoding: data, as: UTF8.self))
            if found.lines > 0 {
                items.append(Item(name: (path as NSString).lastPathComponent,
                                  detail: L(count: found.lines, "1 command contains: %@", "%d commands contain: %@", found.kinds.joined(separator: ", ")),
                                  path: path, status: .warn))
            }
        }

        for file in credentialFiles {
            let path = home + file.path
            guard let text = try? String(contentsOfFile: path, encoding: .utf8), text.firstMatch(of: file.regex) != nil else { continue }
            items.append(Item(name: "~" + file.path, detail: L("Saved in plain text: %@", L(file.kind)), path: path, status: .warn))
        }

        return Check(
            id: "secrets", title: L("Passwords and Tokens in Plain Text"),
            detail: items.isEmpty ? L("No passwords or access tokens in your shell history or common config files.")
                : L(count: items.count, "1 file keeps passwords or tokens unencrypted. Any app you run can read it. Remove them and use the keychain instead.",
                    "%d files keep passwords or tokens unencrypted. Any app you run can read them. Remove them and use the keychain instead."),
            status: items.isEmpty ? .pass : .warn, items: items
        )
    }

    // MARK: .env files

    /// Folders in your home that macOS protects with a permission prompt, or that hold no projects.
    static let skippedHomeFolders: Set<String> = ["Library", "Desktop", "Documents", "Downloads", "Pictures", "Movies", "Music", "Public", "Applications"]
    /// Folders inside projects that hold dependencies or build output, never your own .env.
    static let skippedFolders: Set<String> = ["node_modules", ".git", "vendor", "Pods", "DerivedData", ".build", "build", "dist", ".venv", "venv", "__pycache__", ".next", "target"]

    /// `.env` files in project folders, which often hold API keys and end up in Git by accident.
    /// Desktop, Documents and Downloads are skipped, because reading them would make macOS ask you for permission.
    static func envFiles() -> Check {
        var items: [Item] = []
        let roots = ((try? FileManager.default.contentsOfDirectory(atPath: home)) ?? [])
            .filter { !$0.hasPrefix(".") && !skippedHomeFolders.contains($0) }
            .map { URL(fileURLWithPath: home).appendingPathComponent($0) }
        let deadline = Date.now.addingTimeInterval(4)
        for root in roots {
            guard let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey],
                                                              options: [.skipsPackageDescendants]) else { continue }
            for case let url as URL in walker {
                if Date.now > deadline { break }
                let name = url.lastPathComponent
                if walker.level > 6 || skippedFolders.contains(name) { walker.skipDescendants(); continue }
                guard name == ".env" || (name.hasPrefix(".env.") && !["example", "sample", "template", "dist", "defaults"].contains(url.pathExtension)),
                      let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size < 256_000,
                      let text = try? String(contentsOf: url, encoding: .utf8)
                else { continue }
                let found = scan(text)
                guard found.lines > 0 else { continue }
                let ignored = isIgnoredByGit(url)
                let path = url.path.replacingOccurrences(of: home, with: "~")
                items.append(Item(name: path,
                                  detail: (ignored == false ? L("Not ignored by Git, so it can end up online · ") : "")
                                      + L(count: found.lines, "1 secret", "%d secrets"),
                                  path: url.path, status: ignored == false ? .warn : .info))
            }
        }
        items.sort { $0.status > $1.status }
        let exposed = items.filter { $0.status == .warn }
        return Check(
            id: "env-files", title: L(".env Files"),
            detail: items.isEmpty ? L("No .env files with keys or passwords in your project folders.")
                : !exposed.isEmpty ? L(count: exposed.count, "1 .env file with secrets isn't ignored by Git. One commit and the keys are public.",
                                       "%d .env files with secrets aren't ignored by Git. One commit and the keys are public.")
                : L(count: items.count, "1 .env file holds keys or passwords. It's ignored by Git; keep it out of shared folders and backups too.",
                    "%d .env files hold keys or passwords. They're ignored by Git; keep them out of shared folders and backups too."),
            status: !exposed.isEmpty ? .warn : items.isEmpty ? .pass : .info, items: items
        )
    }

    /// Whether a file in a Git repository is listed in a .gitignore, or nil outside a repository.
    /// Reads .gitignore files directly, so it needs no Git installed. Simple name patterns like `.env*` are understood;
    /// patterns with folders are not.
    static func isIgnoredByGit(_ file: URL) -> Bool? {
        let name = file.lastPathComponent
        var folder = file.deletingLastPathComponent()
        while folder.path.hasPrefix(home) && folder.path != home {
            if let rules = try? String(contentsOf: folder.appendingPathComponent(".gitignore"), encoding: .utf8) {
                for line in rules.split(separator: "\n") {
                    var pattern = line.trimmingCharacters(in: .whitespaces)
                    if pattern.hasPrefix("**/") { pattern.removeFirst(3) }
                    if pattern.hasPrefix("/") { pattern.removeFirst() }
                    if !pattern.isEmpty, !pattern.hasPrefix("#"), !pattern.hasPrefix("!"), fnmatch(pattern, name, 0) == 0 { return true }
                }
            }
            if FileManager.default.fileExists(atPath: folder.appendingPathComponent(".git").path) { return false }
            folder = folder.deletingLastPathComponent()
        }
        return nil
    }

    // MARK: Trusted certificates

    /// Root certificates that you, an app or an administrator added. Apple's own roots aren't listed here.
    static func trustedCertificates() -> Check {
        var items: [Item] = []
        for (domain, whose) in [(SecTrustSettingsDomain.user, L("Added for you")), (.admin, L("Added for all users"))] {
            var certificates: CFArray?
            guard SecTrustSettingsCopyCertificates(domain, &certificates) == errSecSuccess,
                  let certificates = certificates as? [SecCertificate] else { continue }
            for certificate in certificates where isTrustedAsRoot(certificate, in: domain) {
                let name = SecCertificateCopySubjectSummary(certificate) as String? ?? L("Unnamed certificate")
                items.append(Item(name: name, detail: whose, status: .warn))
            }
        }
        return Check(
            id: "certificates", title: L("Trusted Certificates"),
            detail: items.isEmpty ? L("Only Apple's built-in certificates can vouch for websites.")
                : L(count: items.count, "1 added certificate can vouch for any website. Whoever holds its key can read your encrypted traffic. Remove it in Keychain Access unless you added it, for example for development.",
                    "%d added certificates can vouch for any website. Whoever holds their keys can read your encrypted traffic. Remove them in Keychain Access unless you added them, for example for development."),
            status: items.isEmpty ? .pass : .warn, items: items
        )
    }

    /// A certificate with no trust settings, or with "always trust", is trusted as a root. "Never trust" entries are harmless.
    static func isTrustedAsRoot(_ certificate: SecCertificate, in domain: SecTrustSettingsDomain) -> Bool {
        var settings: CFArray?
        guard SecTrustSettingsCopyTrustSettings(certificate, domain, &settings) == errSecSuccess,
              let settings = settings as? [[String: Any]] else { return false }
        if settings.isEmpty { return true }
        return settings.contains { setting in
            let result = (setting[kSecTrustSettingsResult as String] as? NSNumber).flatMap { SecTrustSettingsResult(rawValue: $0.uint32Value) } ?? .trustRoot
            return result == .trustRoot || result == .trustAsRoot
        }
    }

    // MARK: Network

    static func proxy() -> Check {
        let settings = SCDynamicStoreCopyProxies(nil) as? [String: Any] ?? [:]
        var items: [Item] = []
        for (kind, enable, host, port) in [(L("Web proxy"), "HTTPEnable", "HTTPProxy", "HTTPPort"),
                                            (L("Secure web proxy"), "HTTPSEnable", "HTTPSProxy", "HTTPSPort"),
                                            (L("SOCKS proxy"), "SOCKSEnable", "SOCKSProxy", "SOCKSPort")]
        where settings[enable] as? Int == 1 {
            let address = (settings[host] as? String ?? "?") + ((settings[port] as? Int).map { ":\($0)" } ?? "")
            items.append(Item(name: address, detail: kind, status: .warn))
        }
        if settings["ProxyAutoConfigEnable"] as? Int == 1 {
            items.append(Item(name: settings["ProxyAutoConfigURLString"] as? String ?? L("Automatic configuration"),
                              detail: L("Proxy configuration file"), status: .warn))
        }
        return Check(
            id: "proxy", title: L("Proxy"),
            detail: items.isEmpty ? L("Your traffic goes straight to the internet, not through a proxy.")
                : L("Your traffic goes through a proxy, which can see and change what isn't encrypted. Malware sets one up quietly. Make sure you or your organization did."),
            status: items.isEmpty ? .pass : .warn, pane: .network, items: items
        )
    }

    static let knownResolvers = [
        "1.1.1.1": "Cloudflare", "1.0.0.1": "Cloudflare", "8.8.8.8": "Google", "8.8.4.4": "Google",
        "9.9.9.9": "Quad9", "149.112.112.112": "Quad9", "208.67.222.222": "OpenDNS", "208.67.220.220": "OpenDNS",
    ]

    /// DNS servers typed in by hand rather than handed out by the network. A rogue DNS server can send you to fake websites.
    static func dns() -> Check {
        let store = SCDynamicStoreCreate(nil, "Vigil" as CFString, nil, nil)
        let primary = (SCDynamicStoreCopyValue(store, "State:/Network/Global/IPv4" as CFString) as? [String: Any])?["PrimaryService"] as? String
        let manual = primary.flatMap {
            (SCDynamicStoreCopyValue(store, "Setup:/Network/Service/\($0)/DNS" as CFString) as? [String: Any])?["ServerAddresses"] as? [String]
        } ?? []
        let items = manual.map { Item(name: $0, detail: knownResolvers[$0].map { L("%@ public DNS", $0) } ?? L("Set by hand")) }
        let unknown = manual.filter { knownResolvers[$0] == nil }
        return Check(
            id: "dns", title: L("DNS Servers"),
            detail: manual.isEmpty ? L("Uses the DNS servers your network provides.")
                : unknown.isEmpty ? L("Set by hand to a well-known public DNS service.")
                : L("Set by hand. Whoever runs a DNS server decides which website a name leads to. Make sure you recognize it."),
            status: manual.isEmpty || unknown.isEmpty ? .pass : .info, pane: .network, items: items
        )
    }

    /// Open and WEP networks let others on them read unencrypted traffic.
    /// macOS hides network names from apps without Location access, so Vigil counts them instead of naming them.
    static func wifi() -> Check {
        guard let interface = CWWiFiClient.shared().interface(), interface.powerOn() else {
            return Check(id: "wifi", title: "Wi-Fi", detail: L("Wi-Fi is off."), status: .pass, pane: .wifi)
        }
        let weak: Set<CWSecurity> = [.none, .WEP, .dynamicWEP]
        let current = interface.security()
        let connected = interface.interfaceMode() != .none && current != .unknown
        let saved = (interface.configuration()?.networkProfiles.array as? [CWNetworkProfile]) ?? []
        let open = saved.filter { weak.contains($0.security) }.count
        let detail = if connected && weak.contains(current) {
            L("The network you're on has no password or uses outdated WEP. Others on it can see what isn't encrypted.")
        } else if open > 0 {
            L(count: open, "1 saved network has no password or uses outdated WEP. Your Mac can join it again on its own; anyone can create one with the same name.",
              "%d saved networks have no password or use outdated WEP. Your Mac can join them again on its own; anyone can create one with the same name.")
        } else {
            L("Your saved networks use a password and modern encryption.")
        }
        return Check(
            id: "wifi", title: "Wi-Fi", detail: detail,
            status: connected && weak.contains(current) ? .warn : open > 0 ? .info : .pass, pane: .wifi
        )
    }

    // MARK: SSH access

    /// Keys in ~/.ssh/authorized_keys can sign in to this Mac without a password whenever Remote Login is on.
    static func authorizedKeys() -> Check {
        let path = home + "/.ssh/authorized_keys"
        let text = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
        let items = parseAuthorizedKeys(text).map { Item(name: $0.comment, detail: $0.type, path: nil) }
        let remoteLogin = System.isServiceLoaded("com.openssh.sshd")
        return Check(
            id: "authorized-keys", title: L("SSH Keys That Can Sign In"),
            detail: items.isEmpty ? L("No keys can sign in to this Mac over SSH.")
                : remoteLogin ? L(count: items.count, "1 key can sign in to this Mac over SSH without a password. Make sure you know whose it is.",
                                  "%d keys can sign in to this Mac over SSH without a password. Make sure you know whose they are.")
                : L(count: items.count, "1 key could sign in over SSH. Remote Login is off, so it can't right now.",
                    "%d keys could sign in over SSH. Remote Login is off, so they can't right now."),
            status: items.isEmpty ? .pass : remoteLogin ? .warn : .info, pane: .sharing, items: items
        )
    }

    /// Key type and comment of each line, such as "ssh-ed25519" and "anna@laptop". Options before the type are skipped.
    static func parseAuthorizedKeys(_ text: String) -> [(type: String, comment: String)] {
        text.split(separator: "\n").compactMap { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { return nil }
            let fields = trimmed.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
            guard let index = fields.firstIndex(where: { $0.hasPrefix("ssh-") || $0.hasPrefix("ecdsa-") || $0.hasPrefix("sk-") }),
                  fields.count > index + 1 else { return nil }
            let comment = fields.dropFirst(index + 2).joined(separator: " ")
            return (fields[index], comment.isEmpty ? L("Key without a name") : comment)
        }
    }

    // MARK: Identity

    /// Other devices on the same network, such as a café's Wi-Fi, see the computer name.
    static func computerName() -> Check {
        let names = [SCDynamicStoreCopyComputerName(nil, nil) as String?, SCDynamicStoreCopyLocalHostName(nil) as String?].compactMap { $0 }
        let words = Set((NSFullUserName().split(separator: " ").map(String.init) + [NSUserName()])
            .filter { $0.count >= 3 })
        let fold: (String) -> String = { $0.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil) }
        let revealed = words.contains { word in names.contains { fold($0).contains(fold(word)) } }
        let name = names.first ?? "Mac"
        return Check(
            id: "computer-name", title: L("Computer Name"),
            detail: revealed ? L("“%@” includes your name. Everyone on the same Wi-Fi network can see it.", name)
                             : L("“%@” doesn't include your name.", name),
            status: revealed ? .warn : .pass, pane: .about
        )
    }

    // MARK: Backups

    static func backups() -> Check {
        let destinations = System.preferences("/Library/Preferences/com.apple.TimeMachine.plist")["Destinations"] as? [[String: Any]] ?? []
        guard !destinations.isEmpty else {
            return Check(id: "backups", title: L("Time Machine Backups"), detail: L("Time Machine isn't set up."), status: .info, pane: .timeMachine)
        }
        let states = destinations.map { $0["LastKnownEncryptionState"] as? String }
        let unencrypted = states.filter { $0 == "NotEncrypted" }.count
        let unknown = states.filter { $0 != "Encrypted" && $0 != "NotEncrypted" }.count
        return Check(
            id: "backups", title: L("Time Machine Backups"),
            detail: unencrypted > 0 ? L(count: unencrypted, "1 backup disk isn't encrypted. Anyone holding it can read a copy of all your files.",
                                        "%d backup disks aren't encrypted. Anyone holding them can read a copy of all your files.")
                : unknown > 0 ? L("Couldn't tell whether every backup is encrypted.")
                : L("Your backups are encrypted."),
            status: unencrypted > 0 ? .warn : unknown > 0 ? .info : .pass, pane: .timeMachine
        )
    }

    // MARK: Browser extensions

    /// Chromium-based browsers and where they keep profiles, relative to ~/Library/Application Support.
    static let chromiumBrowsers = [
        ("Chrome", "Google/Chrome"), ("Brave", "BraveSoftware/Brave-Browser"), ("Edge", "Microsoft Edge"),
        ("Arc", "Arc/User Data"), ("Vivaldi", "Vivaldi"), ("Opera", "com.operasoftware.Opera"), ("Chromium", "Chromium"),
    ]

    static let allSites: Set<String> = ["<all_urls>", "*://*/*", "http://*/*", "https://*/*"]

    /// Extensions that can read and change every website you visit, including your bank and your email.
    /// Safari extensions are apps and are covered by Safari's own settings.
    static func browserExtensions() -> Check {
        var items: [Item] = []
        let support = home + "/Library/Application Support"
        for (browser, folder) in chromiumBrowsers {
            let root = "\(support)/\(folder)"
            let profiles = ((try? FileManager.default.contentsOfDirectory(atPath: root)) ?? []).map { "\(root)/\($0)" } + [root]
            for profile in profiles {
                let extensions = profile + "/Extensions"
                for id in (try? FileManager.default.contentsOfDirectory(atPath: extensions)) ?? [] {
                    let versions = ((try? FileManager.default.contentsOfDirectory(atPath: "\(extensions)/\(id)")) ?? []).sorted()
                    guard let version = versions.last else { continue }
                    let dir = "\(extensions)/\(id)/\(version)"
                    guard let data = FileManager.default.contents(atPath: dir + "/manifest.json"),
                          let manifest = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                          readsAllSites(manifest) else { continue }
                    items.append(Item(name: extensionName(manifest, in: dir) ?? id, detail: browser, path: nil))
                }
            }
        }
        let firefox = support + "/Firefox/Profiles"
        for profile in (try? FileManager.default.contentsOfDirectory(atPath: firefox)) ?? [] {
            guard let data = FileManager.default.contents(atPath: "\(firefox)/\(profile)/extensions.json"),
                  let addons = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["addons"] as? [[String: Any]] else { continue }
            for addon in addons where addon["type"] as? String == "extension" && addon["location"] as? String == "app-profile" && addon["active"] as? Bool == true {
                let origins = (addon["userPermissions"] as? [String: Any])?["origins"] as? [String] ?? []
                guard origins.contains(where: allSites.contains) else { continue }
                let name = (addon["defaultLocale"] as? [String: Any])?["name"] as? String ?? addon["id"] as? String ?? "?"
                items.append(Item(name: name, detail: "Firefox"))
            }
        }
        items += safariExtensions(System.run("/usr/bin/pluginkit", ["-mAvvv", "-p", "com.apple.Safari.web-extension"]).output)
        // The same extension in several profiles is shown once per browser.
        var seen = Set<String>()
        items = items.filter { seen.insert($0.name + $0.detail).inserted }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        return Check(
            id: "browser-extensions", title: L("Browser Extensions"),
            detail: items.isEmpty ? L("No extension can read every website you visit.")
                : L(count: items.count, "1 extension can read and change every website you visit, including your bank and email. Remove it if you don't use it.",
                    "%d extensions can read and change every website you visit, including your bank and email. Remove the ones you don't use."),
            status: items.isEmpty ? .pass : .info, items: items
        )
    }

    /// Safari web extensions live inside apps. pluginkit lists them; each one's manifest.json says which sites it can read.
    /// Only extensions you turned on in Safari count (pluginkit marks them with +).
    static func safariExtensions(_ pluginkit: String) -> [Item] {
        var items: [Item] = []
        var enabled = false, path: String?, name: String?
        func finish() {
            defer { enabled = false; path = nil; name = nil }
            guard enabled, let path,
                  let data = FileManager.default.contents(atPath: path + "/Contents/Resources/manifest.json"),
                  let manifest = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  readsAllSites(manifest) else { return }
            let resources = path + "/Contents/Resources"
            items.append(Item(name: extensionName(manifest, in: resources) ?? name ?? (path as NSString).lastPathComponent, detail: "Safari"))
        }
        for line in pluginkit.split(separator: "\n") {
            let text = line.trimmingCharacters(in: .whitespaces)
            // A header line names the extension and starts with its state: + on, - off, or blank. Detail lines are "Key = value".
            if !text.isEmpty && !text.contains(" = ") {
                finish()
                enabled = line.hasPrefix("+")
            } else if text.hasPrefix("Path = ") {
                path = String(text.dropFirst(7))
            } else if text.hasPrefix("Display Name = ") {
                name = String(text.dropFirst(15))
            }
        }
        finish()
        return items
    }

    static func readsAllSites(_ manifest: [String: Any]) -> Bool {
        let permissions = (manifest["permissions"] as? [Any] ?? []) + (manifest["host_permissions"] as? [Any] ?? [])
        let scripts = (manifest["content_scripts"] as? [[String: Any]] ?? []).flatMap { $0["matches"] as? [String] ?? [] }
        return (permissions.compactMap { $0 as? String } + scripts).contains(where: allSites.contains)
    }

    /// The extension's name, looked up in its own translations when the manifest only has a placeholder like `__MSG_appName__`.
    static func extensionName(_ manifest: [String: Any], in dir: String) -> String? {
        guard let name = manifest["name"] as? String else { return nil }
        guard name.hasPrefix("__MSG_"), name.hasSuffix("__") else { return name }
        let key = name.dropFirst(6).dropLast(2).lowercased()
        let locale = manifest["default_locale"] as? String ?? "en"
        guard let data = FileManager.default.contents(atPath: "\(dir)/_locales/\(locale)/messages.json"),
              let messages = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Any]] else { return nil }
        return messages.first { $0.key.lowercased() == key }?.value["message"] as? String
    }
}
