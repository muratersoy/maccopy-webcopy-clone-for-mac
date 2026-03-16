#!/bin/bash
set -e

echo "Building MacCopy..."
swift build -c release

echo "Packaging App Bundle..."
mkdir -p MacCopy.app/Contents/MacOS
mkdir -p MacCopy.app/Contents/Resources

cp .build/arm64-apple-macosx/release/MacCopy MacCopy.app/Contents/MacOS/
cp Info.plist MacCopy.app/Contents/
# cp AppIcon.icns MacCopy.app/Contents/Resources/

touch MacCopy.app
echo "MacCopy.app built successfully!"
