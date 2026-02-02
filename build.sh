#!/bin/bash
# Build script for PxNotes

set -e

echo "🏗️  Building PxNotes..."
echo ""

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Error: Xcode is not installed or xcodebuild is not in PATH"
    exit 1
fi

# Navigate to project directory
cd "$(dirname "$0")"

# Clean build folder
echo "🧹 Cleaning build folder..."
xcodebuild clean -project PxNotes.xcodeproj -scheme PxNotes -configuration Debug > /dev/null 2>&1

# Build the app
echo "🔨 Building application..."
xcodebuild -project PxNotes.xcodeproj -scheme PxNotes -configuration Debug

# Check if build was successful
if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Build successful!"
    echo ""
    echo "To run the app:"
    echo "  1. Open PxNotes.xcodeproj in Xcode"
    echo "  2. Press ⌘+R to run"
    echo ""
    echo "Or use: open -a Xcode PxNotes.xcodeproj"
else
    echo ""
    echo "❌ Build failed. Please check the errors above."
    exit 1
fi
