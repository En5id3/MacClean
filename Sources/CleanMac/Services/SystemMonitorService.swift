import Foundation

class SystemMonitorService {
    static let shared = SystemMonitorService()
    
    private var previousHostCpuInfo: host_cpu_load_info?
    
    func getPerformanceStats() -> PerformanceStats {
        let cpuUsage = getCPUUsage()
        let (memUsed, memTotal) = getMemoryUsage()
        
        return PerformanceStats(cpuUsage: cpuUsage, memoryUsed: memUsed, memoryTotal: memTotal, diskReadBytesPerSec: 0, diskWriteBytesPerSec: 0)
    }
    
    private func getCPUUsage() -> Double {
        var size = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info_data_t>.size / MemoryLayout<integer_t>.size)
        var cpuInfo = host_cpu_load_info()
        
        let result = withUnsafeMutablePointer(to: &cpuInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &size)
            }
        }
        
        if result == KERN_SUCCESS, let prev = previousHostCpuInfo {
            let userDiff = Double(cpuInfo.cpu_ticks.0 - prev.cpu_ticks.0)
            let sysDiff  = Double(cpuInfo.cpu_ticks.1 - prev.cpu_ticks.1)
            let idleDiff = Double(cpuInfo.cpu_ticks.2 - prev.cpu_ticks.2)
            let niceDiff = Double(cpuInfo.cpu_ticks.3 - prev.cpu_ticks.3)
            
            let totalTicks = userDiff + sysDiff + idleDiff + niceDiff
            let usage = (userDiff + sysDiff + niceDiff) / totalTicks
            previousHostCpuInfo = cpuInfo
            return usage * 100.0
        }
        
        previousHostCpuInfo = cpuInfo
        return 0.0
    }
    
    private func getMemoryUsage() -> (Double, Double) {
        var stats = vm_statistics64()
        var size = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        
        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &size)
            }
        }
        
        let physicalMemory = ProcessInfo.processInfo.physicalMemory
        
        if result == KERN_SUCCESS {
            let pageSize = Double(vm_kernel_page_size)
            let active = Double(stats.active_count) * pageSize
            let wire = Double(stats.wire_count) * pageSize
            let compressed = Double(stats.compressor_page_count) * pageSize
            let used = active + wire + compressed
            return (used, Double(physicalMemory))
        }
        
        return (0, Double(physicalMemory))
    }
}
