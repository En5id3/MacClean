import SwiftUI

struct LargeFilesView: View {
    @StateObject private var viewModel = LargeFilesViewModel()
    @State private var showingConfirmation = false
    
    var body: some View {
        VStack {
            FDAWarningView()
            
            if viewModel.isScanning {
                ProgressView("Scanning for large & old files...")
                    .padding()
            } else if viewModel.items.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    Text("No large/old files found.")
                        .font(.headline)
                    Text("Your Documents and Downloads folders are clean.")
                        .foregroundColor(.secondary)
                    Button("Scan Again") {
                        Task { await viewModel.scan() }
                    }
                }
                .padding()
            } else {
                List(selection: $viewModel.selectedItems) {
                    ForEach(viewModel.items) { item in
                        HStack {
                            Image(systemName: "doc.fill")
                                .foregroundColor(.blue)
                            VStack(alignment: .leading) {
                                Text(item.name)
                                    .font(.headline)
                                Text(item.path.path)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .truncationMode(.middle)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Text(item.sizeString)
                                .foregroundColor(.secondary)
                        }
                        .tag(item)
                    }
                }
                
                HStack {
                    Text("Selected: \(viewModel.totalSelectedSizeString)")
                        .fontWeight(.bold)
                    Spacer()
                    Button("Remove Selected") {
                        showingConfirmation = true
                    }
                    .disabled(viewModel.selectedItems.isEmpty)
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
        .onAppear {
            if viewModel.items.isEmpty && !viewModel.isScanning {
                Task { await viewModel.scan() }
            }
        }
        .confirmationDialog("Are you sure you want to move these files to the Trash?", isPresented: $showingConfirmation) {
            Button("Move to Trash", role: .destructive) {
                viewModel.removeSelected()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
