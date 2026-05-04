import Foundation
import SwiftUI

@MainActor
class AppUninstallerViewModel: ObservableObject {
    @Published var apps: [AppItem] = []
    @Published var isScanning = false
    @Published var selectedApps = Set<AppItem>()
    
    var totalSelectedSize: Int64 {
        selectedApps.reduce(0) { $0 + $1.size }
    }
    
    func scan() async {
        isScanning = true
        apps = await AppRemovalService.shared.getInstalledApps()
        isScanning = false
    }
    
    func uninstallSelected() {
        for app in selectedApps {
            AppRemovalService.shared.uninstallApp(app)
            apps.removeAll { $0.id == app.id }
        }
        selectedApps.removeAll()
    }
}
