import Foundation
import SwiftUI

struct StorageCategory: Identifiable {
    let id = UUID()
    let name: String
    let size: Int64
    let color: Color
}
