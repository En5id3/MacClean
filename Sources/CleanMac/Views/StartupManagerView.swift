import SwiftUI

struct StartupManagerView: View {
    @StateObject private var viewModel = StartupManagerViewModel()
    
    var body: some View {
        VStack {
            if viewModel.isScanning {
                ProgressView("Finding startup items...")
                    .padding()
            } else if viewModel.items.isEmpty {
                Text("No startup items found.")
                    .font(.title)
                    .foregroundColor(.secondary)
            } else {
                List(viewModel.items) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.name)
                                .font(.headline)
                            Text(item.type.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { item.isEnabled },
                            set: { _ in viewModel.toggleItem(item) }
                        ))
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("Startup Programs")
        .task {
            if viewModel.items.isEmpty {
                await viewModel.scan()
            }
        }
    }
}
