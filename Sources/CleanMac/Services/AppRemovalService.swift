import Foundation
import AppKit

class AppRemovalService {
    static let shared = AppRemovalService()
    private let fileManager = FileManager.default
    private let workspace = NSWorkspace.shared
    
    func getInstalledApps() async -> [AppItem] {
        let appDirs = [
            URL(fileURLWithPath: "/Applications"),
            fileManager.urls(for: .applicationDirectory, in: .userDomainMask).first
        ].compactMap { $0 }
        
        var apps: [AppItem] = []
        
        for dir in appDirs {
            guard let enumerator = fileManager.enumerator(at: dir, includingPropertiesForKeys: nil, options: [.skipsSubdirectoryDescendants]) else { continue }
            
            for case let fileURL as URL in enumerator {
                if fileURL.pathExtension == "app" {
                    let bundle = Bundle(url: fileURL)
                    let name = bundle?.infoDictionary?["CFBundleName"] as? String ?? fileURL.deletingPathExtension().lastPathComponent
                    let bundleID = bundle?.bundleIdentifier
                    let icon = workspace.icon(forFile: fileURL.path)
                    
                    // App bundle size
                    let size = calculateDirectorySize(url: fileURL)
                    
                    // Find related files (basic approach for MVP)
                    let relatedPaths = findRelatedPaths(forBundleID: bundleID, appName: name)
                    
                    let totalSize = size + relatedPaths.reduce(0) { $0 + calculateDirectorySize(url: $1) }
                    
                    let item = AppItem(name: name, bundleIdentifier: bundleID, path: fileURL, size: totalSize, icon: icon, relatedPaths: relatedPaths)
                    apps.append(item)
                }
            }
        }
        return apps.sorted { $0.name < $1.name }
    }
    
    private func findRelatedPaths(forBundleID bundleID: String?, appName: String) -> [URL] {
        var paths: [URL] = []
        guard let bundleID = bundleID else { return paths }
        
        guard let libraryURL = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first else { return paths }
        let appSupportURL = libraryURL.appendingPathComponent("Application Support").appendingPathComponent(appName)
        let appSupportBundleIDURL = libraryURL.appendingPathComponent("Application Support").appendingPathComponent(bundleID)
        let preferencesURL = libraryURL.appendingPathComponent("Preferences").appendingPathComponent("\(bundleID).plist")
        
        let cachesURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent(bundleID)
        
        var targets = [appSupportURL, appSupportBundleIDURL, preferencesURL]
        if let cachesURL = cachesURL { targets.append(cachesURL) }
        
        for url in targets {
            if fileManager.fileExists(atPath: url.path) {
                paths.append(url)
            }
        }
        return paths
    }
    
    private func calculateDirectorySize(url: URL) -> Int64 {
        var size: Int64 = 0
        var isDir: ObjCBool = false
        if fileManager.fileExists(atPath: url.path, isDirectory: &isDir) {
            if isDir.boolValue {
                guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.totalFileAllocatedSizeKey], options: []) else { return 0 }
                for case let fileURL as URL in enumerator {
                    let resourceValues = try? fileURL.resourceValues(forKeys: [.totalFileAllocatedSizeKey])
                    size += Int64(resourceValues?.totalFileAllocatedSize ?? 0)
                }
            } else {
                let attr = try? fileManager.attributesOfItem(atPath: url.path)
                size = attr?[.size] as? Int64 ?? 0
            }
        }
        return size
    }
    
    func uninstallApp(_ app: AppItem) {
        do {
            try fileManager.trashItem(at: app.path, resultingItemURL: nil)
            for path in app.relatedPaths {
                try fileManager.trashItem(at: path, resultingItemURL: nil)
            }
        } catch {
            print("Failed to trash app \(app.name): \(error)")
        }
    }
}
