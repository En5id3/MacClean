import Foundation
import SwiftUI

@MainActor
class JunkCleanerViewModel: ObservableObject {
    @Published var items: [JunkItem] = []
    @Published var isScanning = false
    @Published var selectedItems = Set<JunkItem>()
    
    var totalSize: Int64 {
        items.reduce(0) { $0 + $1.size }
    }
    
    var selectedSize: Int64 {
        selectedItems.reduce(0) { $0 + $1.size }
    }
    
    func scan() async {
        isScanning = true
        items = await ScannerService.shared.scanJunk()
        selectedItems = Set(items)
        isScanning = false
    }
    
    func cleanSelected() {
        for item in selectedItems {
            ScannerService.shared.deleteItem(item)
            items.removeAll { $0.id == item.id }
        }
        selectedItems.removeAll()
    }
}
