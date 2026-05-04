import Foundation
import SwiftUI

@MainActor
class LargeFilesViewModel: ObservableObject {
    @Published var items: [LargeFileItem] = []
    @Published var isScanning = false
    @Published var selectedItems = Set<LargeFileItem>()
    
    var totalSelectedSize: Int64 {
        selectedItems.reduce(0) { $0 + $1.size }
    }
    
    var totalSelectedSizeString: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: totalSelectedSize)
    }
    
    func scan() async {
        isScanning = true
        selectedItems.removeAll()
        items = await LargeFileScannerService.shared.scanLargeFiles()
        isScanning = false
    }
    
    func removeSelected() {
        LargeFileScannerService.shared.removeItems(selectedItems)
        items.removeAll { selectedItems.contains($0) }
        selectedItems.removeAll()
    }
}
