#!/bin/zsh
# Builds and runs Vigil's tests: everything except the app's window code, plus Tests/main.swift.
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p build
swiftc -O -o build/VigilTests \
  $(ls Sources/Vigil/*.swift | grep -v '/App.swift$') Tests/main.swift -lsqlite3

KEYS=$(mktemp -d)
trap 'rm -rf "$KEYS"' EXIT
ssh-keygen -q -t ed25519 -N "" -f "$KEYS/open_ed25519"
ssh-keygen -q -t ed25519 -N "a passphrase" -f "$KEYS/locked_ed25519"
ssh-keygen -q -t rsa -b 2048 -m PEM -N "" -f "$KEYS/open_pem"
ssh-keygen -q -t rsa -b 2048 -m PEM -N "a passphrase" -f "$KEYS/locked_pem"

build/VigilTests "$KEYS" "$PWD/Sources/Vigil"
