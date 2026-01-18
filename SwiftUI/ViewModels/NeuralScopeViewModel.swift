import Foundation
import Combine

/// Swift interface to NeuralScope engine
@objc public class NeuralScopeEngine: NSObject, ObservableObject {
    @objc public static let shared = NeuralScopeEngine()
    
    private let engine = NSNeuralScopeEngine.shared()
    private var cancellables = Set<AnyCancellable>()
    
    @Published public var isMonitoring = false
    @Published public var recentInsights: [DiagnosticInsight] = []
    @Published public var latestEvent: TelemetryEvent?
    
    private override init() {
        super.init()
        setupEngineDelegate()
    }
    
    private func setupEngineDelegate() {
        // Note: In a real implementation, we'd need to bridge the delegate properly
        // For now, we'll use polling or direct calls
    }
    
    @objc public func startMonitoring() {
        engine.startMonitoring()
        isMonitoring = true
    }
    
    @objc public func stopMonitoring() {
        engine.stopMonitoring()
        isMonitoring = false
    }
    
    @objc public func analyzeNow() {
        engine.analyzeNow()
        updateInsights()
    }
    
    private func updateInsights() {
        let insights = engine.recentInsights(withLimit: 20)
        recentInsights = insights.map { DiagnosticInsight(from: $0) }
    }
    
    @objc public func getRecentInsights(limit: Int) -> [DiagnosticInsight] {
        let insights = engine.recentInsights(withLimit: UInt(limit))
        return insights.map { DiagnosticInsight(from: $0) }
    }
}

// MARK: - Swift Models

public struct TelemetryEvent: Identifiable {
    public let id: UUID
    public let timestamp: Date
    public let eventType: String
    public let metadata: [String: Any]
    
    init(from event: NSTelemetryEvent) {
        self.id = event.eventID as UUID
        self.timestamp = event.timestamp
        self.eventType = event.eventType
        self.metadata = event.metadata
    }
}

public struct DiagnosticInsight: Identifiable {
    public let id: UUID
    public let timestamp: Date
    public let severity: InsightSeverity
    public let title: String
    public let description: String
    public let recommendations: [String]
    public let confidence: Double
    
    public enum InsightSeverity {
        case info, warning, critical
    }
    
    init(from insight: NSDiagnosticInsight) {
        self.id = insight.insightID as UUID
        self.timestamp = insight.timestamp
        self.severity = InsightSeverity(from: insight.severity)
        self.title = insight.title
        self.description = insight.description
        self.recommendations = insight.recommendations as? [String] ?? []
        self.confidence = insight.confidence
    }
}

extension DiagnosticInsight.InsightSeverity {
    init(from severity: NSDiagnosticSeverity) {
        switch severity {
        case .info:
            self = .info
        case .warning:
            self = .warning
        case .critical:
            self = .critical
        @unknown default:
            self = .info
        }
    }
}