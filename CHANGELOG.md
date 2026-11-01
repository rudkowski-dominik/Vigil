# Changelog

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
