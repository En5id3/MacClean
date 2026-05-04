import SwiftUI

struct AppUninstallerView: View {
    @StateObject private var viewModel = AppUninstallerViewModel()
    
    var body: some View {
        VStack {
            if viewModel.isScanning {
                ProgressView("Finding installed applications...")
                    .padding()
            } else {
                List(selection: $viewModel.selectedApps) {
                    ForEach(viewModel.apps) { app in
                        HStack {
                            Image(nsImage: app.icon)
                                .resizable()
                                .frame(width: 32, height: 32)
                            VStack(alignment: .leading) {
                                Text(app.name).font(.headline)
                                Text(app.path.path).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Text(formatBytes(app.size))
                                .foregroundColor(.secondary)
                        }
                        .tag(app)
                    }
                }
                
                HStack {
                    Text("\(viewModel.selectedApps.count) apps selected (\(formatBytes(viewModel.totalSelectedSize)))")
                    Spacer()
                    Button(role: .destructive, action: {
                        viewModel.uninstallSelected()
                    }) {
                        Text("Uninstall Selected")
                    }
                    .disabled(viewModel.selectedApps.isEmpty)
                }
                .padding()
            }
        }
        .navigationTitle("App Uninstaller")
        .task {
            if viewModel.apps.isEmpty {
                await viewModel.scan()
            }
        }
    }
    
    func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}
