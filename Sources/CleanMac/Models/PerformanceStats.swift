import Foundation

struct PerformanceStats {
    var cpuUsage: Double // 0.0 to 100.0+
    var memoryUsed: Double // in bytes
    var memoryTotal: Double // in bytes
    var diskReadBytesPerSec: Int64
    var diskWriteBytesPerSec: Int64
}
