/// Step-by-step help for a check that needs attention. Vigil only explains; you make the change yourself.
enum Fixes {
    /// English texts by check ID; they are translated when shown.
    static let steps: [String: String] = [
        "filevault": "Open Privacy & Security, scroll to FileVault and click Turn On. Save the recovery key somewhere safe, not on this Mac.",
        "firewall": "Open Network › Firewall and turn it on. In Options you can also turn on stealth mode.",
        "sip": "Start up in Recovery (hold the power button on Apple silicon), open Terminal from the Utilities menu, run csrutil enable and restart.",
        "gatekeeper": "Open Terminal and run sudo spctl --global-enable. Then, in Privacy & Security, allow apps from the App Store and identified developers.",
        "security-updates": "Open General › Software Update, click the ⓘ next to Automatic Updates and turn on Install Security Responses and system files.",
        "pending-updates": "Open General › Software Update and click Update Now. Save your work first: the Mac may restart.",
        "xprotect": "Install waiting updates in General › Software Update. XProtect updates itself with them.",
        "find-my": "Open your Apple Account › iCloud, click See All next to Saved to iCloud and turn on Find My Mac.",
        "screen-lock": "Open Lock Screen and set Require password after screen saver begins or display is turned off to Immediately or 5 minutes at most.",
        "automatic-login": "Open Users & Groups and set Automatically log in as to Off.",
        "guest": "Open Users & Groups, click the ⓘ next to Guest User and turn off Allow guests to log in.",
        "ssh": "Open General › Sharing and turn off Remote Login, unless you connect to this Mac over SSH.",
        "screen-sharing": "Open General › Sharing and turn off Screen Sharing, unless you use it. If you do, mark it as intended.",
        "file-sharing": "Open General › Sharing and turn off File Sharing, unless other devices need your shared folders.",
        "remote-apple-events": "Open General › Sharing and turn off Remote Apple Events.",
        "authorized-keys": "Open ~/.ssh/authorized_keys in a text editor and delete the lines of keys you don't recognize. Each line is one key; its name is at the end.",
        "airdrop": "Open General › AirDrop & Handoff and set AirDrop to Contacts Only. Turn on Everyone for 10 Minutes only when you need it.",
        "listeners": "If you don't use an app on the list, quit or remove it. To block it, turn on the firewall and choose Block incoming connections for it in Options.",
        "browser-extensions": "In the browser, open the extensions page (chrome://extensions in Chrome, Settings › Extensions in Safari) and remove the ones you don't use. For those you keep, limit site access to On click where possible.",
        "ssh-keys": "In Terminal, run ssh-keygen -p -f ~/.ssh/KEYNAME for each key and set a passphrase. Add it to the keychain with ssh-add --apple-use-keychain so you don't have to type it.",
        "secrets": "Revoke or rotate every token that was saved, then remove it: for shell history, edit the file or run history -c and open a new window. Keep tokens in the keychain or a password manager instead.",
        "env-files": "Add .env to the project's .gitignore. If the file was already committed, rotate the keys in it, because they stay in the Git history.",
        "certificates": "Open Keychain Access, find the certificate under System or login › Certificates and delete it, unless you added it yourself for development.",
        "proxy": "Open Network, choose your connection, click Details › Proxies and turn off proxies you didn't set up. Then check Login Items for apps you don't recognize.",
        "dns": "Open Network, choose your connection, click Details › DNS and remove servers you don't recognize. Your network then provides DNS again.",
        "wifi": "Disconnect from the open network, or use a VPN on it. In Wi-Fi settings, forget open networks you don't need so your Mac doesn't join them on its own.",
        "computer-name": "Open General › About and change the name to something without your name, for example Mac mini. Then also change Local hostname in General › Sharing.",
        "backups": "Open General › Time Machine, remove the backup disk, add it again and select Encrypt Backup. The disk is encrypted once the next backup finishes.",
        "leftover-permissions": "Open Privacy & Security, open each section named on the list, select the app and click –. If the app isn't listed there, run tccutil reset All followed by its identifier in Terminal.",
        "launch-items": "Right-click a program you don't recognize, choose Show in Finder and look it up before deleting anything. To stop one, turn it off in General › Login Items & Extensions.",
    ]

    static func steps(for check: Check) -> String? {
        guard check.status != .pass, let text = steps[check.id] else { return nil }
        return L(text)
    }
}
