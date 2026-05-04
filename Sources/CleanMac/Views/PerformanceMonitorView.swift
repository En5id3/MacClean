import SwiftUI

struct PerformanceMonitorView: View {
    @StateObject private var viewModel = PerformanceMonitorViewModel()
    
    var body: some View {
        VStack(spacing: 30) {
            Text("System Performance")
                .font(.largeTitle)
            
            HStack(spacing: 40) {
                // CPU Gauge
                VStack {
                    ZStack {
                        Circle()
                            .stroke(lineWidth: 20)
                            .opacity(0.3)
                            .foregroundColor(.green)
                        
                        Circle()
                            .trim(from: 0.0, to: CGFloat(min(viewModel.stats.cpuUsage / 100.0, 1.0)))
                            .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round, lineJoin: .round))
                            .foregroundColor(.green)
                            .rotationEffect(Angle(degrees: 270.0))
                        
                        Text(String(format: "%.1f%%", viewModel.stats.cpuUsage))
                            .font(.title2)
                            .bold()
                    }
                    .frame(width: 150, height: 150)
                    
                    Text("CPU Usage")
                        .font(.headline)
                        .padding(.top)
                }
                
                // Memory Gauge
                VStack {
                    ZStack {
                        Circle()
                            .stroke(lineWidth: 20)
                            .opacity(0.3)
                            .foregroundColor(.orange)
                        
                        let memRatio = viewModel.stats.memoryUsed / viewModel.stats.memoryTotal
                        Circle()
                            .trim(from: 0.0, to: CGFloat(min(memRatio, 1.0)))
                            .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round, lineJoin: .round))
                            .foregroundColor(.orange)
                            .rotationEffect(Angle(degrees: 270.0))
                        
                        VStack {
                            Text(formatBytes(Int64(viewModel.stats.memoryUsed)))
                                .font(.title3)
                                .bold()
                            Text("/ \(formatBytes(Int64(viewModel.stats.memoryTotal)))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(width: 150, height: 150)
                    
                    Text("Memory Usage")
                        .font(.headline)
                        .padding(.top)
                }
            }
            Spacer()
        }
        .padding()
        .onAppear {
            viewModel.startMonitoring()
        }
        .onDisappear {
            viewModel.stopMonitoring()
        }
    }
    
    func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useGB]
        formatter.countStyle = .memory
        return formatter.string(fromByteCount: bytes)
    }
}
