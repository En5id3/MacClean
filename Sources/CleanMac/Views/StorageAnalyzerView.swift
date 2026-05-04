import SwiftUI

struct StorageAnalyzerView: View {
    @StateObject private var viewModel = StorageAnalyzerViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Storage Analyzer")
                .font(.largeTitle)
                .padding(.top)
            
            if viewModel.totalCapacity > 0 {
                ZStack {
                    Circle()
                        .stroke(lineWidth: 30)
                        .opacity(0.3)
                        .foregroundColor(.blue)
                    
                    let usedRatio = Double(viewModel.usedCapacity) / Double(viewModel.totalCapacity)
                    
                    Circle()
                        .trim(from: 0.0, to: CGFloat(min(usedRatio, 1.0)))
                        .stroke(style: StrokeStyle(lineWidth: 30, lineCap: .round, lineJoin: .round))
                        .foregroundColor(.blue)
                        .rotationEffect(Angle(degrees: 270.0))
                    
                    VStack {
                        Text("\(formatBytes(viewModel.usedCapacity))")
                            .font(.title)
                            .bold()
                        Text("Used of \(formatBytes(viewModel.totalCapacity))")
                            .foregroundColor(.secondary)
                    }
                }
                .frame(width: 250, height: 250)
                .padding()
                
                HStack(spacing: 40) {
                    VStack {
                        Text("Available")
                            .foregroundColor(.secondary)
                        Text(formatBytes(viewModel.availableCapacity))
                            .font(.headline)
                    }
                    VStack {
                        Text("Used")
                            .foregroundColor(.secondary)
                        Text(formatBytes(viewModel.usedCapacity))
                            .font(.headline)
                    }
                }
            } else {
                ProgressView("Analyzing Storage...")
            }
            Spacer()
        }
        .task {
            viewModel.analyze()
        }
    }
    
    func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useGB, .useTB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
