import Foundation
import SwiftUI
import Combine

@MainActor
class PerformanceMonitorViewModel: ObservableObject {
    @Published var stats = PerformanceStats(cpuUsage: 0, memoryUsed: 0, memoryTotal: 1, diskReadBytesPerSec: 0, diskWriteBytesPerSec: 0)
    
    private var timer: Timer?
    
    func startMonitoring() {
        // Initial fetch
        stats = SystemMonitorService.shared.getPerformanceStats()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            let newStats = SystemMonitorService.shared.getPerformanceStats()
            Task { @MainActor in
                self?.stats = newStats
            }
        }
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
}
