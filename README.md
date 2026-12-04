# Vigil

[![CI](https://github.com/rudkowski-dominik/Vigil/actions/workflows/ci.yml/badge.svg)](https://github.com/rudkowski-dominik/Vigil/actions/workflows/ci.yml)

**A security checkup for your Mac. One window, about two seconds, and it never changes anything.**

Vigil checks the settings that matter most for keeping a Mac safe. It also shows which apps can use your camera, microphone and screen, and which programs start on their own. For anything that needs attention, a button opens the right place in System Settings.

It is open source so you can see exactly what it reads. It never writes, never asks for an administrator password and never sends data anywhere.

## What it checks

| Group | Check | Passes when |
|---|---|---|
| Protection | FileVault | The startup disk is encrypted |
| | Firewall | The application firewall is on |
| | System Integrity Protection | SIP is enabled |
| | Gatekeeper | App assessments are enabled |
| | Security Updates | Automatic checks, security responses and system data files are not turned off |
| | Waiting Updates | No macOS update found by Software Update waits to be installed |
| | XProtect | Apple's malware definitions were updated in the last 60 days |
| | Find My Mac | On, so a lost Mac can be located and locked |
| Sign-In | Screen Lock | A password is required within 5 minutes of sleep or the screen saver |
| | Automatic Login | Off |
| | Guest User | Off |
| Sharing | Remote Login, Screen Sharing, File Sharing, Remote Apple Events | Off |
| | SSH Keys That Can Sign In | No keys in `~/.ssh/authorized_keys` while Remote Login is on |
| | AirDrop | Not visible to everyone |
| | Apps Accepting Connections | Lists apps that listen on a network address, with who signed them |
| Who Has Access | Full Disk Access, Screen Recording, Accessibility, Input Monitoring, Camera, Microphone | Lists the apps you allowed |
| | Permissions of Removed Apps | No app you removed still holds a permission |
| | Browser Extensions | Lists extensions in Safari, Chrome, Brave, Edge, Arc, Vivaldi, Opera and Firefox that can read every website |
| What Could Leak | SSH Keys | Every private key in `~/.ssh` has a passphrase |
| | Passwords and Tokens in Plain Text | No tokens, API keys or passwords in your shell history or common config files |
| | .env Files | `.env` files with keys in your project folders are ignored by Git |
| | Trusted Certificates | No root certificates were added besides Apple's |
| | Proxy | No web or SOCKS proxy is set |
| | DNS Servers | DNS comes from the network or a well-known public service |
| | Wi-Fi | You're not on an open or WEP network; lists how many saved networks are |
| | Computer Name | The name other devices see doesn't include yours |
| | Time Machine Backups | Every backup disk is encrypted |
| Runs Automatically | Launch Agents and Daemons | Every background program is signed by an identified developer |
| | System Extensions | Lists installed extensions |
| | Device Management | Shows whether an organization manages the Mac |

Items marked with ⓘ have no single right answer. Vigil shows them so you can decide, and they don't count toward the score.

## More

- **How to fix.** Every warning has step-by-step help: where to click in System Settings, or the Terminal command for things like an SSH key without a passphrase. Vigil explains; you make the change.

- **Mark as Intended.** Click a warning's icon, or right-click the row, if you set it up on purpose, for example Screen Sharing you use.
  It stops counting as a warning. If what Vigil finds there changes, such as a new background program, the warning comes back.
- **History.** Each result is saved in `~/Library/Application Support/Vigil/history.json`, and the window shows a chart of warnings over time and what was fixed or appeared.
- **Check in the background.** In Settings (⌘,), Vigil can stay in the menu bar, open when you log in, check every hour and send a notification when something new needs attention.
  Turning it on adds Vigil to your login items; turning it off removes it. That's the only setting Vigil ever changes, and only for itself.
- **Since the last check.** Under the result, Vigil shows how many warnings are new and how many you fixed since the check before.
- **Export PDF.** Save the report as a PDF to send to your IT team or a client. `Vigil --pdf FILE` does the same from Terminal.
- **Menu bar shield.** In Settings, Vigil can show a shield in the menu bar: green when all is well, orange when something needs attention.
- **Smarter notifications.** When checking in the background, Vigil also tells you when a warning you already had finds something new, such as another background program.
- **Holiday look.** From December 1 to January 10, Settings offers snow, a Santa hat and holiday colors. The option goes away by itself after January 10.

- **Languages.** English, Polish, German, Russian and Spanish. Vigil follows your system language, or pick one in Settings.

## Requirements

- macOS 14 Sonoma or later
- Apple Silicon or Intel

## Install

1. Download `Vigil.zip` from [Releases](../../releases) and move `Vigil.app` to Applications.
2. The app isn't notarized yet, so the first time **right-click it → Open → Open**.
3. Optional: to see which apps have access to your camera, microphone and screen, add Vigil under
   **System Settings → Privacy & Security → Full Disk Access**. macOS keeps those permissions in a database
   that only apps with Full Disk Access can read. Vigil opens it read-only.

Vigil checks again each time you come back to it, so after you change something in System Settings you see the result right away.

## How it works

Every check uses a public macOS command or reads a file. Nothing runs as root. You can run each one yourself:

| Check | Source |
|---|---|
| FileVault | `fdesetup status` |
| Firewall | `/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate` and `--getstealthmode` |
| System Integrity Protection | `csrutil status` |
| Gatekeeper | `spctl --status` |
| Security Updates | `/Library/Preferences/com.apple.SoftwareUpdate.plist` |
| Waiting Updates | `RecommendedUpdates` in `/Library/Preferences/com.apple.SoftwareUpdate.plist`, from Software Update's last check. Vigil doesn't go online |
| Find My Mac | `FMMEnabled` in `/Library/Preferences/com.apple.FindMyMac.plist` |
| XProtect | Version and date of `/Library/Apple/System/Library/CoreServices/XProtect.bundle` |
| Screen Lock | `sysadminctl -screenLock status` |
| Automatic Login, Guest User | `/Library/Preferences/com.apple.loginwindow.plist` |
| Sharing services | `launchctl print system/<service>` for `com.openssh.sshd`, `com.apple.screensharing`, `com.apple.smbd`, `com.apple.AEServer` |
| AirDrop | `DiscoverableMode` in `com.apple.sharingd` preferences |
| Apps Accepting Connections | `lsof -iTCP -sTCP:LISTEN`, without loopback addresses |
| Who Has Access | The TCC databases in `/Library/Application Support/com.apple.TCC/` and `~/Library/Application Support/com.apple.TCC/`, opened read-only |
| SSH Keys | Private key headers in `~/.ssh`; for OpenSSH keys, the cipher name inside the key |
| Passwords and Tokens in Plain Text | `~/.zsh_history`, `~/.bash_history`, `~/.zsh_sessions`, and credential lines in `~/.aws/credentials`, `~/.netrc`, `~/.git-credentials`, `~/.npmrc`, `~/.yarnrc.yml`, `~/.pypirc`, `~/.docker/config.json`, `~/.config/gh/hosts.yml`, `~/.kube/config`, `~/.pgpass`, `~/.terraform.d/credentials.tfrc.json`, gcloud application default credentials, `~/.cargo/credentials.toml`, `~/.composer/auth.json`, `~/.m2/settings.xml`, `~/.s3cfg`, `~/.config/rclone/rclone.conf` |
| Trusted Certificates | `SecTrustSettingsCopyCertificates` for the user and admin domains (`security dump-trust-settings`) |
| Proxy | `SCDynamicStoreCopyProxies` (`scutil --proxy`) |
| DNS Servers | DNS servers set by hand on the primary network service (`scutil --dns`) |
| Computer Name | Computer name and local host name compared with your account name (`scutil --get ComputerName`) |
| Time Machine Backups | `LastKnownEncryptionState` in `/Library/Preferences/com.apple.TimeMachine.plist` |
| Browser Extensions | `manifest.json` of each extension in the browser profiles in `~/Library/Application Support`; Firefox's `extensions.json`; for Safari, `pluginkit -mAvvv -p com.apple.Safari.web-extension` and each enabled extension's manifest |
| SSH Keys That Can Sign In | `~/.ssh/authorized_keys` |
| .env Files | `.env` files up to 6 folders deep in your home, except Desktop, Documents, Downloads and media folders, which macOS protects with a permission prompt; `.gitignore` files next to and above them |
| Wi-Fi | CoreWLAN: security of the current network and of saved networks. Names stay hidden, because macOS shows them only to apps with Location access |
| Launch Agents and Daemons | Property lists in `~/Library/LaunchAgents`, `/Library/LaunchAgents` and `/Library/LaunchDaemons` |
| System Extensions | `systemextensionsctl list` |
| Device Management | `profiles status -type enrollment` |

Vigil never shows a secret it finds. It reports which file holds one and what kind it is, such as "a GitHub token", so you know where to look.

Code signatures are verified with the Security framework (`SecStaticCodeCheckValidity`), the same API Gatekeeper uses. A program counts as signed when it carries a valid Apple or Developer ID signature. Ad-hoc signatures and broken signatures are flagged, because nobody vouches for that code.

To print the report in Terminal instead of opening the window:

```sh
/Applications/Vigil.app/Contents/MacOS/Vigil --report
```

### Limits

- **Apps Accepting Connections** sees only processes that run as you. System services are covered by the Sharing checks.
- **Login items** that apps register through `SMAppService` are stored in a database that only root can read.
  Vigil lists the launch agents and daemons it can read; System Settings → General → Login Items shows the rest.
- **Passwords and Tokens** looks at shell history and well-known config files, not at every file on your Mac.
  It recognizes common token formats and assignments such as `API_KEY=…`, so it can miss secrets in other forms.
- Vigil reports settings. It isn't an antivirus and doesn't scan files for malware. XProtect, built into macOS, does that.

## Build

```sh
./build.sh
```

Produces a universal (Apple Silicon and Intel) `build/Vigil.app` and `build/Vigil.zip`.
Needs Xcode command line tools. No dependencies.

```sh
./test.sh
```

Runs the tests: secret patterns, SSH key and `authorized_keys` parsing, extension manifests, `.gitignore` rules,
plural forms, and that every text has a translation in each language with the same placeholders.
GitHub Actions runs them and the build on every push.

## License

MIT
