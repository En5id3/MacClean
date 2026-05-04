import Foundation
import AppKit

class FullDiskAccessManager: ObservableObject {
    static let shared = FullDiskAccessManager()
    
    @Published var hasAccess: Bool = false
    
    init() {
        checkAccess()
    }
    
    func checkAccess() {
        // A common way to check for FDA is to try to read a protected directory.
        // ~/Library/Safari or ~/Library/Messages are good candidates.
        let path = NSHomeDirectory() + "/Library/Messages"
        let fileManager = FileManager.default
        
        // If we can read the contents or properties of the directory, we likely have FDA.
        // It returns false if we don't have permission.
        self.hasAccess = fileManager.isReadableFile(atPath: path)
    }
    
    func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles") {
            NSWorkspace.shared.open(url)
        }
    }
}
