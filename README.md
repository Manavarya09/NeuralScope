# NeuralScope

*A local-first, AI-aware system diagnostics & intelligence console for iOS/macOS.*

## Overview

NeuralScope is a hybrid Objective-C + Swift application that provides deep system diagnostics with AI-aware insights. It monitors system events, performance metrics, and ML inference behavior to provide actionable intelligence about application and system health.

## Architecture

NeuralScope uses a hybrid architecture:

- **Objective-C Core Engine**: Handles low-level system monitoring, performance sampling, ML tracking, diagnostics, and persistence
- **Swift UI Layer**: Provides the modern SwiftUI interface for visualization and user interaction

## Key Features

- **System Event Monitoring**: Tracks app lifecycle, thermal state, memory warnings
- **Performance Sampling**: CPU, memory, thread, and GCD queue monitoring
- **ML Inference Tracking**: Monitors Core ML model loading, execution, and performance
- **Intelligent Diagnostics**: Heuristic-based analysis for bottleneck detection and insights
- **Local Persistence**: Encrypted, time-indexed storage using Core Data
- **Privacy-First**: Zero cloud dependency, all data stays local

## Project Structure

```
NeuralScope/
├── ObjCCore/                    # Objective-C core engine
│   ├── SystemEvents/           # System event monitoring
│   ├── Performance/            # Performance sampling
│   ├── MLTracking/             # ML inference tracking
│   ├── Diagnostics/            # Analysis and insights
│   ├── Persistence/            # Data storage
│   └── Models/                 # Data models
├── SwiftUI/                    # Swift UI layer
│   ├── Views/                  # SwiftUI views
│   ├── ViewModels/             # View models
│   └── UIModels/               # UI data models
├── App/                        # App lifecycle
│   ├── AppDelegate/            # App delegate
│   └── SceneDelegate/          # Scene delegate
├── Resources/                  # Assets and config
└── Tests/                      # Unit tests
```

## Setup Instructions

### Prerequisites

- Xcode 14.0+
- iOS 14.0+ or macOS 11.0+
- Swift 5.7+

### Building

1. Clone or download the project
2. Open `NeuralScope.xcodeproj` in Xcode
3. Create the Core Data model:
   - Add a new Core Data model file named `NeuralScope.xcdatamodeld`
   - Create the `TelemetryEvent` entity with attributes as described in `Resources/NeuralScope.xcdatamodeld_README.txt`
4. Build and run on device/simulator

### Configuration

The app is configured for both iOS and macOS targets. Key settings:

- **Bridging Header**: `NeuralScope-Bridging-Header.h`
- **Core Data**: Automatic migration enabled
- **Background Processing**: Configured for monitoring in background

## Usage

### Starting Monitoring

```swift
let engine = NeuralScopeEngine.shared
engine.startMonitoring()
```

### Manual Analysis

```swift
engine.analyzeNow()
```

### Accessing Insights

```swift
let insights = engine.getRecentInsights(limit: 10)
```

## Core Components

### NSNeuralScopeEngine

Central coordinator that manages all monitoring components.

### NSSystemEventMonitor

Monitors UIApplication notifications for lifecycle events.

### NSPerformanceSampler

Samples system performance metrics using mach APIs.

### NSMLInferenceTracker

Tracks ML model inference (requires manual instrumentation).

### NSDiagnosticsEngine

Analyzes telemetry data to generate insights using heuristics.

### NSTelemetryPersistence

Manages Core Data storage with background contexts.

## Testing

Run the test suite:

```bash
xcodebuild test -project NeuralScope.xcodeproj -scheme NeuralScope
```

Tests cover:
- Engine initialization
- Event creation
- Diagnostics analysis
- Persistence operations

## Performance Considerations

- **Sampling Frequency**: Configurable, default 1Hz
- **Memory Management**: Event buffering with auto-flush
- **Threading**: Proper GCD usage with QoS classes
- **Persistence**: Batched writes on background contexts

## Security & Privacy

- All data stored locally with Core Data encryption
- No network communication
- Sensitive data handled according to Apple guidelines
- Background processing respects system thermal state

## Future Enhancements

- **Plugin Architecture**: Extensible diagnostics modules
- **Advanced ML**: On-device insight generation
- **Cross-Platform**: Shared core between iOS/macOS
- **Timeline Visualization**: Advanced temporal analysis
- **Integration APIs**: Xcode/Instruments integration

## Contributing

This is a production-grade implementation following Apple engineering practices:

- Objective-C for performance-critical paths
- Swift for UI and modern APIs
- Comprehensive error handling
- Extensive testing
- Clear separation of concerns

## License

Internal Apple-style implementation for educational purposes.# NeuralScope
