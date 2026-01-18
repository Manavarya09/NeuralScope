import SwiftUI

struct NeuralScopeConsoleView: View {
    @StateObject private var viewModel = NeuralScopeEngine.shared
    @State private var selectedTimeRange = TimeRange.hour
    @State private var selectedTab = 0
    
    enum TimeRange: String, CaseIterable {
        case hour = "1H"
        case day = "1D"
        case week = "1W"
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("NeuralScope")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(action: {
                        if viewModel.isMonitoring {
                            viewModel.stopMonitoring()
                        } else {
                            viewModel.startMonitoring()
                        }
                    }) {
                        Text(viewModel.isMonitoring ? "Stop" : "Start")
                            .foregroundColor(viewModel.isMonitoring ? .red : .green)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(viewModel.isMonitoring ? Color.red : Color.green, lineWidth: 1)
                            )
                    }
                }
                .padding()
                
                // Time range picker
                Picker("Time Range", selection: $selectedTimeRange) {
                    ForEach(TimeRange.allCases, id: \.self) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                
                // Tab view
                TabView(selection: $selectedTab) {
                    DashboardView(viewModel: viewModel, timeRange: selectedTimeRange)
                        .tabItem {
                            Label("Dashboard", systemImage: "gauge")
                        }
                        .tag(0)
                    
                    InsightsView(viewModel: viewModel)
                        .tabItem {
                            Label("Insights", systemImage: "lightbulb")
                        }
                        .tag(1)
                    
                    TimelineView(viewModel: viewModel, timeRange: selectedTimeRange)
                        .tabItem {
                            Label("Timeline", systemImage: "timeline.selection")
                        }
                        .tag(2)
                    
                    MLExampleView()
                        .tabItem {
                            Label("ML Demo", systemImage: "brain")
                        }
                        .tag(3)
                    
                    SettingsView(viewModel: viewModel)
                        .tabItem {
                            Label("Settings", systemImage: "gear")
                        }
                        .tag(4)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct DashboardView: View {
    @ObservedObject var viewModel: NeuralScopeEngine
    let timeRange: NeuralScopeConsoleView.TimeRange
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Status card
                StatusCardView(isMonitoring: viewModel.isMonitoring)
                
                // Performance metrics
                PerformanceMetricsView()
                
                // ML Inference metrics
                MLInferenceMetricsView()
                
                // System health
                SystemHealthView()
                
                // Recent insights preview
                RecentInsightsPreviewView(insights: viewModel.recentInsights.prefix(3))
            }
            .padding()
        }
    }
}

struct InsightsView: View {
    @ObservedObject var viewModel: NeuralScopeEngine
    
    var body: some View {
        List(viewModel.recentInsights) { insight in
            InsightCardView(insight: insight)
        }
        .navigationTitle("Insights")
        .refreshable {
            viewModel.analyzeNow()
        }
    }
}

struct TimelineView: View {
    @ObservedObject var viewModel: NeuralScopeEngine
    let timeRange: NeuralScopeConsoleView.TimeRange
    
    var body: some View {
        VStack {
            Text("Timeline View - Coming Soon")
                .font(.title)
                .foregroundColor(.secondary)
        }
    }
}

struct SettingsView: View {
    @ObservedObject var viewModel: NeuralScopeEngine
    
    var body: some View {
        Form {
            Section(header: Text("Monitoring")) {
                Toggle("Auto-start monitoring", isOn: .constant(true))
                Toggle("Background monitoring", isOn: .constant(false))
            }
            
            Section(header: Text("Data Management")) {
                Button("Clear old data") {
                    // Implementation would go here
                }
                .foregroundColor(.red)
            }
            
            Section(header: Text("About")) {
                Text("NeuralScope v1.0")
                Text("AI-aware system diagnostics")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Settings")
    }
}

// MARK: - Supporting Views

struct StatusCardView: View {
    let isMonitoring: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(isMonitoring ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                
                Text("Status")
                    .font(.headline)
                
                Spacer()
                
                Text(isMonitoring ? "Active" : "Inactive")
                    .foregroundColor(isMonitoring ? .green : .red)
            }
            
            Text(isMonitoring ? "NeuralScope is actively monitoring your system" : "Tap Start to begin monitoring")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct PerformanceMetricsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Performance Metrics")
                .font(.headline)
            
            HStack(spacing: 20) {
                MetricView(title: "CPU", value: "45%", color: .blue)
                MetricView(title: "Memory", value: "320MB", color: .green)
                MetricView(title: "Threads", value: "12", color: .orange)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct MLInferenceMetricsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ML Inference")
                .font(.headline)
            
            HStack(spacing: 20) {
                MetricView(title: "Active Models", value: "2", color: .purple)
                MetricView(title: "Avg Latency", value: "45ms", color: .pink)
                MetricView(title: "Total Inferences", value: "1.2K", color: .indigo)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct SystemHealthView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("System Health")
                .font(.headline)
            
            HStack(spacing: 20) {
                MetricView(title: "Thermal", value: "Normal", color: .green)
                MetricView(title: "Memory Pressure", value: "Low", color: .green)
                MetricView(title: "Battery", value: "85%", color: .blue)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct MetricView: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
}

struct RecentInsightsPreviewView: View {
    let insights: ArraySlice<DiagnosticInsight>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Insights")
                .font(.headline)
            
            if insights.isEmpty {
                Text("No insights yet")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                ForEach(insights) { insight in
                    InsightRowView(insight: insight)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct InsightCardView: View {
    let insight: DiagnosticInsight
    
    var severityColor: Color {
        switch insight.severity {
        case .info: return .blue
        case .warning: return .orange
        case .critical: return .red
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(insight.title)
                    .font(.headline)
                
                Spacer()
                
                Text(String(format: "%.0f%%", insight.confidence * 100))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(insight.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if !insight.recommendations.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recommendations:")
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    ForEach(insight.recommendations, id: \.self) { recommendation in
                        Text("• \(recommendation)")
                            .font(.caption)
                    }
                }
            }
            
            HStack {
                Circle()
                    .fill(severityColor)
                    .frame(width: 8, height: 8)
                
                Text(insight.severityString)
                    .font(.caption)
                    .foregroundColor(severityColor)
                
                Spacer()
                
                Text(insight.timestamp, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

struct InsightRowView: View {
    let insight: DiagnosticInsight
    
    var severityColor: Color {
        switch insight.severity {
        case .info: return .blue
        case .warning: return .orange
        case .critical: return .red
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(severityColor)
                .frame(width: 8, height: 8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(insight.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(insight.timestamp, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(String(format: "%.0f%%", insight.confidence * 100))
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

extension DiagnosticInsight {
    var severityString: String {
        switch severity {
        case .info: return "Info"
        case .warning: return "Warning"
        case .critical: return "Critical"
        }
    }
}

struct NeuralScopeConsoleView_Previews: PreviewProvider {
    static var previews: some View {
        NeuralScopeConsoleView()
    }
}