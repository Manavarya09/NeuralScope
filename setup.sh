#!/bin/bash

# NeuralScope Setup Script
# This script helps set up the NeuralScope project after cloning

set -e

echo "🧠 Setting up NeuralScope..."

# Check if we're in the right directory
if [ ! -f "NeuralScope.xcodeproj/project.pbxproj" ]; then
    echo "❌ Error: Please run this script from the NeuralScope project root directory"
    exit 1
fi

# Check for Xcode
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Error: Xcode is not installed or not in PATH"
    exit 1
fi

echo "✅ Xcode found"

# Check Xcode version
XCODE_VERSION=$(xcodebuild -version | head -n1 | cut -d' ' -f2)
echo "📱 Xcode version: $XCODE_VERSION"

# Create necessary directories if they don't exist
echo "📁 Creating directories..."
mkdir -p Resources/Assets.xcassets/AppIcon.appiconset
mkdir -p Resources/Assets.xcassets/AccentColor.colorset

# Initialize git if not already done
if [ ! -d ".git" ]; then
    echo "🔧 Initializing git repository..."
    git init
    git add .
    git commit -m "Initial NeuralScope project setup"
fi

# Install CocoaPods if Podfile exists (future use)
if [ -f "Podfile" ]; then
    echo "📦 Installing CocoaPods dependencies..."
    if command -v pod &> /dev/null; then
        pod install
    else
        echo "⚠️  CocoaPods not found. Install with: sudo gem install cocoapods"
    fi
fi

# Clean and build
echo "🔨 Building project..."
xcodebuild clean -project NeuralScope.xcodeproj -scheme NeuralScope

# Try to build for iOS Simulator
echo "🏗️  Building for iOS Simulator..."
if xcodebuild build -project NeuralScope.xcodeproj -scheme NeuralScope -sdk iphonesimulator -configuration Debug; then
    echo "✅ Build successful!"
else
    echo "❌ Build failed. Check the errors above."
    echo "💡 Common issues:"
    echo "   - Missing app icons (add to Assets.xcassets/AppIcon.appiconset/)"
    echo "   - Code signing issues (see CODE_SIGNING_SETUP.md)"
    echo "   - Missing Swift/Objective-C bridging header"
fi

echo ""
echo "🎯 Next steps:"
echo "1. Open NeuralScope.xcodeproj in Xcode"
echo "2. Add app icons (see Resources/Assets.xcassets/AppIcon.appiconset/README.md)"
echo "3. Set up code signing (see CODE_SIGNING_SETUP.md)"
echo "4. Run tests: Product → Test (⌘U)"
echo "5. Build and run on device: Product → Run (⌘R)"
echo ""
echo "📚 Documentation:"
echo "   - README.md: Project overview and architecture"
echo "   - CODE_SIGNING_SETUP.md: Code signing instructions"
echo "   - ObjCCore/MLTracking/NSMLIntegrationExample.h: ML integration guide"
echo ""
echo "🧠 NeuralScope setup complete!"