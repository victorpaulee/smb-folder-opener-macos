#!/bin/bash
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app="$work/disk/SMB Folder Opener.app"
mkdir -p "$app/Contents/MacOS"
for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos12.0" -file-prefix-map "$PWD"=. main.swift -o "$work/$arch"
done
bin="$app/Contents/MacOS/SMBFolderOpener"
lipo -create "$work/arm64" "$work/x86_64" -output "$bin"
cp Info.plist "$app/Contents/"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
"$bin" --test
ln -s /Applications "$work/disk/Applications"
hdiutil create -ov -format UDZO -volname 'SMB Folder Opener' -srcfolder "$work/disk" SMB-Folder-Opener.dmg
shasum -a 256 SMB-Folder-Opener.dmg > SHA256.txt
