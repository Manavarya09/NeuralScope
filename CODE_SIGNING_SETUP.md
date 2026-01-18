# NeuralScope Code Signing Setup

## Prerequisites

1. **Apple Developer Account**: You need an active Apple Developer Program membership
2. **Xcode**: Version 14.0 or later
3. **Device**: iOS device for testing (simulator works for development)

## Step-by-Step Code Signing Setup

### 1. Create App ID

1. Go to [Apple Developer Portal](https://developer.apple.com/account)
2. Navigate to "Certificates, Identifiers & Profiles"
3. Click "Identifiers" → "+" → "App IDs"
4. Choose "App" type
5. Enter description: "NeuralScope Diagnostics Console"
6. Bundle ID: `com.neuralscope.app`
7. Enable required capabilities (if any)

### 2. Create Development Certificate

1. In Certificates section, click "+" → "iOS Development"
2. Follow instructions to create and download certificate
3. Double-click downloaded `.cer` file to install in Keychain

### 3. Create Provisioning Profile

1. In Profiles section, click "+" → "iOS App Development"
2. Select your App ID (`com.neuralscope.app`)
3. Select your development certificate
4. Select devices for testing
5. Download and double-click `.mobileprovision` file

### 4. Xcode Configuration

1. Open `NeuralScope.xcodeproj` in Xcode
2. Select the "NeuralScope" target
3. Go to "Signing & Capabilities" tab
4. Check "Automatically manage signing"
5. Select your development team
6. Verify bundle identifier: `com.neuralscope.app`

### 5. Build Settings

Ensure these build settings are correct:

```xml
CODE_SIGN_STYLE = Automatic
DEVELOPMENT_TEAM = YOUR_TEAM_ID
PROVISIONING_PROFILE_SPECIFIER = Automatic
```

### 6. Test Build

1. Select your device/simulator
2. Product → Build (⌘B)
3. Product → Run (⌘R)

## Troubleshooting

### Common Issues

**"No signing certificate found"**
- Ensure your development certificate is installed in Keychain Access
- Check that private key is available (expand certificate in Keychain)

**"Provisioning profile doesn't match bundle ID"**
- Verify bundle ID in Xcode matches App ID in developer portal
- Regenerate provisioning profile if needed

**"Device not registered"**
- Add your device UDID in developer portal
- Regenerate provisioning profile with new device

### Manual Code Signing (if automatic fails)

1. Uncheck "Automatically manage signing"
2. Select your provisioning profile manually
3. Choose your development certificate

## Distribution Setup (for App Store/TestFlight)

### 1. Create Distribution Certificate

1. In Certificates section → "+" → "iOS Distribution"
2. Follow creation process

### 2. Create Distribution Provisioning Profile

1. Profiles → "+" → "App Store" or "Ad Hoc"
2. Select App ID and distribution certificate

### 3. Archive Build

1. Product → Archive
2. Select archive → Distribute App
3. Choose distribution method

## Environment Variables

For CI/CD pipelines, set these environment variables:

```bash
DEVELOPMENT_TEAM=YOUR_TEAM_ID
CODE_SIGN_IDENTITY=iPhone Developer: Your Name (TEAM_ID)
PROVISIONING_PROFILE_SPECIFIER=NeuralScope Development
```

## Security Notes

- Never commit provisioning profiles or certificates to version control
- Use different bundle IDs for development/staging/production
- Regularly rotate certificates and profiles
- Store sensitive credentials securely

## Verification

After setup, verify:

1. ✅ App builds successfully
2. ✅ App installs on device
3. ✅ No code signing warnings in Xcode
4. ✅ Entitlements are correct (if using any)

## Next Steps

Once code signing is working:

1. Add app icons to `Assets.xcassets/AppIcon.appiconset/`
2. Add launch screen icon
3. Test Core Data persistence
4. Implement ML model integration
5. Add additional capabilities as needed