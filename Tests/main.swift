import Foundation

// A small test runner, so the tests build with swiftc alone like the app. Run with ./test.sh.

var failures = 0
var count = 0

func expect(_ condition: Bool, _ message: @autoclosure () -> String, line: Int = #line) {
    count += 1
    if !condition {
        failures += 1
        print("FAIL line \(line): \(message())")
    }
}

let keys = CommandLine.arguments[1]
let sources = CommandLine.arguments[2]
let fm = FileManager.default

// MARK: SSH keys

for (file, protected) in [("open_ed25519", false), ("locked_ed25519", true), ("open_pem", false), ("locked_pem", true)] {
    let text = try! String(contentsOfFile: "\(keys)/\(file)", encoding: .utf8)
    expect(Leaks.isPassphraseProtected(privateKey: text) == protected, "\(file) should be protected: \(protected)")
}
let publicKey = try! String(contentsOfFile: "\(keys)/open_ed25519.pub", encoding: .utf8)
expect(Leaks.isPassphraseProtected(privateKey: publicKey) == nil, "a public key isn't a private key")

// MARK: Secrets in text

func kinds(_ line: String) -> [String] {
    Leaks.patterns.filter { line.firstMatch(of: $0.regex) != nil }.map(\.kind)
}
// Fake tokens are put together here, so no real-looking secret sits in the source.
let github = "ghp_" + String(repeating: "a1B2", count: 9)
expect(kinds("export GITHUB_TOKEN=\(github)").contains("GitHub token"), "GitHub token")
expect(kinds("aws configure set aws_access_key_id AKIA" + String(repeating: "Q", count: 16)).contains("AWS key"), "AWS key")
expect(kinds("export OPENAI_API_KEY=sk-proj-" + String(repeating: "x", count: 40)).contains("OpenAI key"), "OpenAI key")
expect(kinds("curl https://admin:hunter22@example.com/x").contains("password in a URL"), "password in a URL")
expect(kinds("mysql --password=Sup3rS3cret db").contains("password or token"), "--password flag")
for harmless in ["export API_KEY=$(cat file)", "export ANTHROPIC_API_KEY=\"$KEY\"", "git clone git@github.com:me/repo.git",
                 "ls -la", "echo password_reset_link", "TOKEN_COUNT=5"] {
    expect(kinds(harmless).isEmpty, "no secret in: \(harmless)")
}
let scanned = Leaks.scan("ls\nexport GITHUB_TOKEN=\(github)\ncd ~\ncurl https://a:secret1@x.io\n")
expect(scanned.lines == 2, "two lines with secrets, got \(scanned.lines)")

// MARK: authorized_keys

let authorized = Leaks.parseAuthorizedKeys("""
    # a comment
    ssh-ed25519 AAAAC3Nza anna@laptop
    command="echo hi",no-pty ssh-rsa AAAAB3Nza build server

    ecdsa-sha2-nistp256 AAAAE2VjZ
    """)
expect(authorized.count == 3, "three keys, got \(authorized.count)")
expect(authorized.first?.comment == "anna@laptop", "comment of the first key")
expect(authorized.dropFirst().first?.type == "ssh-rsa" && authorized.dropFirst().first?.comment == "build server", "options are skipped")
expect(authorized.last?.comment == L("Key without a name"), "a key without a comment gets a placeholder")

// MARK: Browser extensions

expect(Leaks.readsAllSites(["host_permissions": ["<all_urls>"]]), "<all_urls>")
expect(Leaks.readsAllSites(["content_scripts": [["matches": ["https://*/*"]]]]), "content script on every site")
expect(!Leaks.readsAllSites(["permissions": ["storage", "https://example.com/*"]]), "one site only")

let work = fm.temporaryDirectory.appendingPathComponent("vigil-tests-\(UUID().uuidString)")
defer { try? fm.removeItem(at: work) }
let appex = work.appendingPathComponent("Blocker.appex")
let resources = appex.appendingPathComponent("Contents/Resources")
try! fm.createDirectory(at: resources.appendingPathComponent("_locales/en"), withIntermediateDirectories: true)
try! #"{"name":"__MSG_appName__","default_locale":"en","host_permissions":["<all_urls>"]}"#
    .write(to: resources.appendingPathComponent("manifest.json"), atomically: true, encoding: .utf8)
try! #"{"appName":{"message":"Super Blocker"}}"#
    .write(to: resources.appendingPathComponent("_locales/en/messages.json"), atomically: true, encoding: .utf8)
expect(Leaks.extensionName(["name": "__MSG_appName__", "default_locale": "en"], in: resources.path) == "Super Blocker", "name from _locales")

let pluginkit = """
    +    com.example.blocker(1.0)
    \t            Path = \(appex.path)
    \t    Display Name = Blocker Extension
    -    com.example.off(1.0)
    \t            Path = \(appex.path)
    """
let safari = Leaks.safariExtensions(pluginkit)
expect(safari.count == 1, "only the enabled Safari extension, got \(safari.count)")
expect(safari.first?.name == "Super Blocker" && safari.first?.detail == "Safari", "Safari extension name")

// MARK: .gitignore

// isIgnoredByGit only looks inside the home folder, so this test does too.
let repo = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".vigil-tests-\(UUID().uuidString)")
defer { try? fm.removeItem(at: repo) }
for project in ["ignored", "exposed"] {
    try! fm.createDirectory(at: repo.appendingPathComponent("\(project)/.git"), withIntermediateDirectories: true)
}
try! fm.createDirectory(at: repo.appendingPathComponent("loose"), withIntermediateDirectories: true)
try! "node_modules\n.env*\n".write(to: repo.appendingPathComponent("ignored/.gitignore"), atomically: true, encoding: .utf8)
expect(Leaks.isIgnoredByGit(repo.appendingPathComponent("ignored/.env")) == true, ".env* ignores .env")
expect(Leaks.isIgnoredByGit(repo.appendingPathComponent("exposed/.env")) == false, "no .gitignore rule")
expect(Leaks.isIgnoredByGit(repo.appendingPathComponent("loose/.env")) == nil, "outside a repository")

// MARK: Plurals

for (n, pl, ru) in [(1, 0, 0), (2, 1, 1), (5, 2, 2), (12, 2, 2), (21, 2, 0), (22, 1, 1), (25, 2, 2), (111, 2, 2)] {
    expect(Language.pl.pluralForm(n) == pl, "Polish form for \(n)")
    expect(Language.ru.pluralForm(n) == ru, "Russian form for \(n)")
}

// MARK: Marks

let check = Check(id: "launch-items", title: "", detail: "", status: .warn, items: [Item(name: "a", detail: "", path: "/a")])
var changed = check
changed.items.append(Item(name: "b", detail: "", path: "/b"))
expect(Intended.fingerprint(check) != Intended.fingerprint(changed), "a new item brings a marked warning back")

// MARK: Translations

let code = try! fm.contentsOfDirectory(atPath: sources).filter { $0.hasSuffix(".swift") && !$0.hasPrefix("Translations") }
    .map { try! String(contentsOfFile: "\(sources)/\($0)", encoding: .utf8) }.joined(separator: "\n")
let string = #""((?:[^"\\]|\\.)*)""#
var keysInCode = Set<String>(), pluralKeys = Set<String>()
for match in code.matches(of: try! Regex(#"(?:^|[^A-Za-z])L\("# + string)) {
    keysInCode.insert(String(match.output[1].substring!))
}
for match in code.matches(of: try! Regex(#"L\(count:[^,]+,\s*"# + string + #",\s*"# + string)) {
    pluralKeys.insert(String(match.output[2].substring!))
}
keysInCode.formUnion(Fixes.steps.values)
keysInCode.formUnion(Leaks.patterns.map(\.kind) + Leaks.credentialFiles.map(\.kind))
for service in Privacy.services {
    keysInCode.formUnion([service.title, service.none])
    pluralKeys.insert(service.many)
}
let placeholders = try! Regex(#"%[@d]"#)
func placeholderCount(_ text: String) -> Int { text.matches(of: placeholders).count }

for key in keysInCode.sorted() {
    let entry = Translations.text[key] ?? Translations.text13[key] ?? Translations.text14[key]
    for language in Language.allCases where language != .en {
        guard let text = entry?[language] else {
            expect(false, "\(language.rawValue) translation missing: \(key)")
            continue
        }
        expect(placeholderCount(text) == placeholderCount(key), "\(language.rawValue) placeholders differ: \(key)")
    }
}
for key in pluralKeys.sorted() {
    let entry = Translations.plurals[key] ?? Translations.plurals13[key] ?? Translations.plurals14[key]
    for language in Language.allCases where language != .en {
        let forms = entry?[language] ?? []
        let expected = language == .pl || language == .ru ? 3 : 2
        expect(forms.count == expected, "\(language.rawValue) needs \(expected) plural forms: \(key)")
        for form in forms { expect(placeholderCount(form) == placeholderCount(key), "\(language.rawValue) plural placeholders differ: \(key)") }
    }
}

// Every How to fix entry belongs to a check that exists.
let ids = Set(code.matches(of: try! Regex(#"id: "([a-z-]+)""#)).map { String($0.output[1].substring!) })
    .union(Privacy.services.map(\.id))
    .union(["ssh", "screen-sharing", "file-sharing", "remote-apple-events"])
for id in Fixes.steps.keys.sorted() { expect(ids.contains(id), "How to fix for an unknown check: \(id)") }


// MARK: 1.4

let dates = DateFormatter(); dates.dateFormat = "yyyy-MM-dd"
for (day, season) in [("2026-11-30", false), ("2026-12-01", true), ("2026-12-24", true), ("2027-01-10", true), ("2027-01-11", false), ("2027-07-01", false)] {
    expect(Holiday.isSeason(dates.date(from: day)!) == season, "holiday season on \(day)")
}
expect(!Holiday.active(false, on: dates.date(from: "2026-12-24")!), "the holiday look is off unless chosen")
expect(!Holiday.active(true, on: dates.date(from: "2027-01-12")!), "the holiday look ends by itself")

let difference = Change.between(["firewall", "ssh"], ["ssh", "launch-items", "wifi"], changed: ["ssh"])
expect(difference.new == ["launch-items", "ssh", "wifi"] && difference.fixed == ["firewall"], "what changed since the last check")
expect(Change.between(["a"], ["a"]).isEmpty, "nothing changed")

let camera = Check(id: "camera", title: "Camera", detail: "", status: .info,
                   items: [Item(name: "Zoom", detail: "", path: "/Applications/zoom.us.app"), Item(name: "com.old.app", detail: "")])
let microphone = Check(id: "microphone", title: "Microphone", detail: "", status: .info, items: [Item(name: "com.old.app", detail: "")])
let leftover = Privacy.leftoverPermissions([camera, microphone])
expect(leftover?.status == .warn && leftover?.items.count == 1 && leftover?.items.first?.detail == "Camera, Microphone", "permissions of removed apps")
expect(Privacy.leftoverPermissions([Check(id: "app-permissions", title: "", detail: "", status: .info)]) == nil, "no leftovers without Full Disk Access")

func credentialKind(_ file: String, _ text: String) -> Bool {
    Leaks.credentialFiles.first { $0.path == file }.map { text.firstMatch(of: $0.regex) != nil } ?? false
}
expect(credentialKind("/.kube/config", "users:\n- name: me\n  user:\n    token: abc123"), "kube token")
expect(!credentialKind("/.kube/config", "users:\n- name: me\n  user:\n    exec:\n      command: aws"), "kube with exec plugin")
expect(credentialKind("/.pgpass", "localhost:5432:db:me:secret"), "pgpass")
expect(!credentialKind("/.pgpass", "# host:port:db:user:password"), "pgpass comment")
expect(credentialKind("/.m2/settings.xml", "<password>hunter2</password>"), "maven")
expect(!credentialKind("/.m2/settings.xml", "<password>${env.PASS}</password>"), "maven variable")
expect(credentialKind("/.config/rclone/rclone.conf", "[drive]\ntoken = {\"access_token\":\"x\"}"), "rclone")

print(failures == 0 ? "All \(count) tests passed." : "\(failures) of \(count) tests failed.")
exit(failures == 0 ? 0 : 1)
