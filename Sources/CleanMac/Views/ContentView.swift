import SwiftUI

enum SidebarItem: Hashable {
    case junkCleaner
    case largeFiles
    case malwareScanner
    case appUninstaller
    case storageAnalyzer
    case performanceMonitor
    case startupManager
}

struct ContentView: View {
    @State private var selectedItem: SidebarItem? = .junkCleaner
    
    var body: some View {
        NavigationSplitView {
            List(selection: $selectedItem) {
                Section("Cleaning") {
                    Label("System Junk", systemImage: "trash")
                        .tag(SidebarItem.junkCleaner)
                    Label("Large & Old Files", systemImage: "doc.text.magnifyingglass")
                        .tag(SidebarItem.largeFiles)
                    Label("App Uninstaller", systemImage: "app.badge.minus")
                        .tag(SidebarItem.appUninstaller)
                }
                
                Section("Security") {
                    Label("Malware Removal", systemImage: "shield.lefthalf.filled")
                        .tag(SidebarItem.malwareScanner)
                }
                
                Section("Performance") {
                    Label("Performance", systemImage: "speedometer")
                        .tag(SidebarItem.performanceMonitor)
                    Label("Startup Apps", systemImage: "switch.2")
                        .tag(SidebarItem.startupManager)
                }
                
                Section("Space") {
                    Label("Storage", systemImage: "internaldrive")
                        .tag(SidebarItem.storageAnalyzer)
                }
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 250)
        } detail: {
            switch selectedItem {
            case .junkCleaner:
                JunkCleanerView()
            case .largeFiles:
                LargeFilesView()
            case .malwareScanner:
                MalwareScannerView()
            case .appUninstaller:
                AppUninstallerView()
            case .storageAnalyzer:
                StorageAnalyzerView()
            case .performanceMonitor:
                PerformanceMonitorView()
            case .startupManager:
                StartupManagerView()
            case .none:
                Text("Select an item from the sidebar")
                    .foregroundColor(.secondary)
            }
        }
    }
}
