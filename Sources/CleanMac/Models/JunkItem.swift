import Foundation

struct JunkItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let path: URL
    let size: Int64
    let category: Category
    
    enum Category: String, CaseIterable, Hashable {
        case userCaches = "User Caches"
        case systemCaches = "System Caches"
        case userLogs = "User Logs"
        case trash = "Trash"
    }
}
