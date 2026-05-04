import Foundation
import SwiftUI

@MainActor
class StartupManagerViewModel: ObservableObject {
    @Published var items: [StartupItem] = []
    @Published var isScanning = false
    
    func scan() async {
        isScanning = true
        items = await StartupManagerService.shared.getStartupItems()
        isScanning = false
    }
    
    func toggleItem(_ item: StartupItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isEnabled.toggle()
        }
    }
}
