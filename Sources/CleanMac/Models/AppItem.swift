import Foundation
import AppKit

struct AppItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let bundleIdentifier: String?
    let path: URL
    let size: Int64
    let icon: NSImage
    let relatedPaths: [URL]
    
    // Hashable conformance ignoring NSImage
    static func == (lhs: AppItem, rhs: AppItem) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
