#!/bin/zsh
set -e
cd "${0:A:h}"
app="Operation Midnatt.app/Contents"
mkdir -p .build "$app/MacOS" "$app/Resources"
swiftc -module-cache-path "$PWD/.build/cache" Sources/*.swift -o "$app/MacOS/Midnatt"
cp Info.plist "$app/"
cp mobile.html "$app/Resources/"
