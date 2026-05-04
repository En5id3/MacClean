import Foundation

class StartupManagerService {
    static let shared = StartupManagerService()
    private let fileManager = FileManager.default
    
    func getStartupItems() async -> [StartupItem] {
        var items: [StartupItem] = []
        
        if let libraryURL = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first {
            let launchAgentsURL = libraryURL.appendingPathComponent("LaunchAgents")
            
            if let enumerator = fileManager.enumerator(at: launchAgentsURL, includingPropertiesForKeys: nil, options: [.skipsSubdirectoryDescendants]) {
                for case let fileURL as URL in enumerator {
                    if fileURL.pathExtension == "plist" {
                        let name = fileURL.deletingPathExtension().lastPathComponent
                        items.append(StartupItem(name: name, isEnabled: true, type: .launchAgent))
                    }
                }
            }
        }
        
        // System Launch Agents
        let systemLaunchAgentsURL = URL(fileURLWithPath: "/Library/LaunchAgents")
        if let sysEnumerator = fileManager.enumerator(at: systemLaunchAgentsURL, includingPropertiesForKeys: nil, options: [.skipsSubdirectoryDescendants]) {
            for case let fileURL as URL in sysEnumerator {
                if fileURL.pathExtension == "plist" {
                    let name = fileURL.deletingPathExtension().lastPathComponent
                    items.append(StartupItem(name: name, isEnabled: true, type: .launchAgent))
                }
            }
        }
        
        return items.sorted { $0.name < $1.name }
    }
}
