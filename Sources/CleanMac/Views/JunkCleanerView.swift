import SwiftUI

struct JunkCleanerView: View {
    @StateObject private var viewModel = JunkCleanerViewModel()
    
    var body: some View {
        VStack {
            if viewModel.isScanning {
                ProgressView("Scanning system for junk...")
                    .padding()
            } else if viewModel.items.isEmpty {
                VStack {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    Text("Your system is clean!")
                        .font(.title)
                        .padding()
                    Button("Scan Again") {
                        Task { await viewModel.scan() }
                    }
                }
            } else {
                List(selection: $viewModel.selectedItems) {
                    ForEach(JunkItem.Category.allCases, id: \.self) { category in
                        let categoryItems = viewModel.items.filter { $0.category == category }
                        if !categoryItems.isEmpty {
                            Section(header: Text(category.rawValue)) {
                                ForEach(categoryItems) { item in
                                    HStack {
                                        Text(item.name)
                                        Spacer()
                                        Text(formatBytes(item.size))
                                            .foregroundColor(.secondary)
                                    }
                                    .tag(item)
                                }
                            }
                        }
                    }
                }
                
                HStack {
                    Text("\(viewModel.selectedItems.count) items selected (\(formatBytes(viewModel.selectedSize)))")
                    Spacer()
                    Button(role: .destructive, action: {
                        viewModel.cleanSelected()
                    }) {
                        Text("Clean Selected")
                    }
                    .disabled(viewModel.selectedItems.isEmpty)
                }
                .padding()
            }
        }
        .navigationTitle("System Junk")
        .task {
            if viewModel.items.isEmpty {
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
