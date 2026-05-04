import Foundation

struct StartupItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    var isEnabled: Bool
    let type: ItemType
    
    enum ItemType: String {
        case loginItem = "Login Item"
        case launchAgent = "Launch Agent"
        case launchDaemon = "Launch Daemon"
    }
}
