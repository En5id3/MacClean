import Foundation
import SwiftUI

@MainActor
class StorageAnalyzerViewModel: ObservableObject {
    @Published var totalCapacity: Int64 = 0
    @Published var availableCapacity: Int64 = 0
    @Published var usedCapacity: Int64 = 0
    
    func analyze() {
        let fileURL = URL(fileURLWithPath: "/")
        do {
            let values = try fileURL.resourceValues(forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityKey])
            if let total = values.volumeTotalCapacity, let available = values.volumeAvailableCapacity {
                self.totalCapacity = Int64(total)
                self.availableCapacity = Int64(available)
                self.usedCapacity = Int64(total - available)
            }
        } catch {
            print("Error retrieving volume info: \(error)")
        }
    }
}
