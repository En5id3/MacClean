import Foundation

class LargeFileScannerService {
    static let shared = LargeFileScannerService()
    private let fileManager = FileManager.default
    
    // Thresholds: 50MB and 30 days
    private let sizeThreshold: Int64 = 50 * 1024 * 1024
    private let ageThreshold: TimeInterval = 30 * 24 * 60 * 60
    
    func scanLargeFiles() async -> [LargeFileItem] {
        var items: [LargeFileItem] = []
        
        let targetDirs = [
            fileManager.urls(for: .downloadsDirectory, in: .userDomainMask).first,
            fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
        ].compactMap { $0 }
        
        for dir in targetDirs {
            items.append(contentsOf: await scanDirectory(url: dir))
        }
        
        // Sort by size descending
        return items.sorted(by: { $0.size > $1.size })
    }
    
    private func scanDirectory(url: URL) async -> [LargeFileItem] {
        var foundItems: [LargeFileItem] = []
        let resourceKeys: [URLResourceKey] = [.fileSizeKey, .contentAccessDateKey, .contentModificationDateKey, .isDirectoryKey, .isPackageKey]
        
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: resourceKeys, options: [.skipsHiddenFiles]) else {
            return foundItems
        }
        
        let now = Date()
        
        for case let fileURL as URL in enumerator {
            // Yield to avoid blocking
            await Task.yield()
            
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: Set(resourceKeys))
                let isDirectory = resourceValues.isDirectory ?? false
                let isPackage = resourceValues.isPackage ?? false
                
                if isDirectory && !isPackage {
                    continue
                }
                
                let size = Int64(resourceValues.fileSize ?? 0)
                let accessedDate = resourceValues.contentAccessDate
                let modifiedDate = resourceValues.contentModificationDate
                
                // Check if file is large enough
                if size >= sizeThreshold {
                    // Check if file is old enough (not accessed in 30 days, or if accessed is nil, use modified)
                    let dateToCheck = accessedDate ?? modifiedDate ?? now
                    let age = now.timeIntervalSince(dateToCheck)
                    
                    if age >= ageThreshold {
                        foundItems.append(LargeFileItem(
                            name: fileURL.lastPathComponent,
                            path: fileURL,
                            size: size,
                            lastAccessed: accessedDate,
                            lastModified: modifiedDate
                        ))
                    }
                }
            } catch {
                print("Failed to read resources for \(fileURL): \(error)")
            }
        }
        
        return foundItems
    }
    
    func removeItems(_ items: Set<LargeFileItem>) {
        for item in items {
            do {
                var trashURL: NSURL?
                try fileManager.trashItem(at: item.path, resultingItemURL: &trashURL)
                print("Trashed \(item.name)")
            } catch {
                print("Failed to trash \(item.name): \(error)")
            }
        }
    }
}
