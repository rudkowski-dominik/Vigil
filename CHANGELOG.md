# Changelog

## 1.4

- **Since the last check**: under the result, how many warnings are new and how many you fixed.
- **Export PDF**: the report as an A4 PDF, ready to send. Also `Vigil --pdf FILE` from Terminal.
- **Menu bar shield**: an optional shield in the menu bar, green when all is well and orange when something needs attention. It works without checking in the background too.
- **Smarter notifications**: a warning you already had brings a notification again when it finds something new, such as another background program or extension.
- **Permissions of Removed Apps**: a new check for apps you deleted that still hold camera, microphone, screen or other permissions.
- **More config files**: Passwords and Tokens in Plain Text now also reads Kubernetes, PostgreSQL, Terraform, Google Cloud, Cargo, Composer, Maven, s3cmd and rclone config.
- **Holiday look** 🎄: snow, a Santa hat and holiday colors, to turn on in Settings. Offered from December 1 to January 10 and gone by itself after that.

## 1.3

- **How to fix**: every warning has step-by-step help, in all five languages.
- **SSH Keys That Can Sign In**: keys in `~/.ssh/authorized_keys`, a warning when Remote Login is on.
- **Safari extensions**: Browser Extensions now covers Safari too.
- **Tests and CI**: `./test.sh` checks the detection logic and the translations; GitHub Actions runs it and the build on every push.

## 1.2

- **New checks**
  - Browser Extensions: extensions in Chrome, Brave, Edge, Arc, Vivaldi, Opera and Firefox that can read and change every website.
  - .env Files: `.env` files with keys or passwords in your project folders, and whether Git ignores them.
  - Wi-Fi: open or WEP networks, the one you're on and the ones your Mac remembers.
  - Waiting Updates: macOS updates that Software Update found but that aren't installed yet.
  - Find My Mac.
- **Mark as Intended**: a warning you chose on purpose stops counting, and comes back if what Vigil finds changes.
- **History**: a chart of warnings over time, with what was fixed and what's new.
- **Check in the background**: Vigil can stay in the menu bar, check every hour and notify you about new warnings.
- **Languages**: Polish, German, Russian and Spanish, besides English.

## 1.1

- **What Could Leak**: a new group of checks for data and traffic that could slip out of your Mac.
  - SSH keys without a passphrase.
  - Passwords and access tokens in shell history and config files. Vigil shows the file and the kind of secret, never the secret itself.
  - Root certificates added besides Apple's, which can be used to read encrypted traffic.
  - A proxy that all traffic goes through, and DNS servers set by hand.
  - A computer name that includes your name, which everyone on the same Wi-Fi sees.
  - Time Machine backups that aren't encrypted.
- App icon, also shown at the top of the window with a badge for the result.
- Check Again shows a spinner while checking, and Copy Report confirms with "Copied".
- Status icons explain what they mean when clicked, and clicking a row opens its list.

## 1.0

- First release: Protection, Sign-In, Sharing, Who Has Access and Runs Automatically checks.
