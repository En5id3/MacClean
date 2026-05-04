import Foundation

class ScannerService {
    static let shared = ScannerService()
    
    private let fileManager = FileManager.default
    
    func scanJunk() async -> [JunkItem] {
        var items: [JunkItem] = []
        
        // Scan User Caches
        if let userCacheURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first {
            let userCaches = await scanDirectory(url: userCacheURL, category: .userCaches)
            items.append(contentsOf: userCaches)
        }
        
        // Scan User Logs
        if let userLibraryURL = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first {
            let userLogsURL = userLibraryURL.appendingPathComponent("Logs")
            let userLogs = await scanDirectory(url: userLogsURL, category: .userLogs)
            items.append(contentsOf: userLogs)
        }
        
        return items
    }
    
    private func scanDirectory(url: URL, category: JunkItem.Category) async -> [JunkItem] {
        var items: [JunkItem] = []
        
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.totalFileAllocatedSizeKey, .isDirectoryKey], options: [.skipsSubdirectoryDescendants, .skipsHiddenFiles]) else {
            return []
        }
        
        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.totalFileAllocatedSizeKey, .isDirectoryKey])
                let isDirectory = resourceValues.isDirectory ?? false
                
                var size: Int64 = 0
                if isDirectory {
                    size = calculateDirectorySize(url: fileURL)
                } else {
                    size = Int64(resourceValues.totalFileAllocatedSize ?? 0)
                }
                
                if size > 0 {
                    let item = JunkItem(name: fileURL.lastPathComponent, path: fileURL, size: size, category: category)
                    items.append(item)
                }
            } catch {
                print("Error reading \(fileURL): \(error)")
            }
        }
        
        return items
    }
    
    private func calculateDirectorySize(url: URL) -> Int64 {
        var size: Int64 = 0
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.totalFileAllocatedSizeKey], options: []) else {
            return 0
        }
        for case let fileURL as URL in enumerator {
            let resourceValues = try? fileURL.resourceValues(forKeys: [.totalFileAllocatedSizeKey])
            size += Int64(resourceValues?.totalFileAllocatedSize ?? 0)
        }
        return size
    }
    
    func deleteItem(_ item: JunkItem) {
        do {
            try fileManager.trashItem(at: item.path, resultingItemURL: nil)
        } catch {
            print("Failed to move to trash \(item.path): \(error)")
        }
    }
}
