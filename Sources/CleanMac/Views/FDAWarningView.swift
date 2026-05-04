import SwiftUI

struct FDAWarningView: View {
    @ObservedObject var fdaManager = FullDiskAccessManager.shared
    
    var body: some View {
        if !fdaManager.hasAccess {
            VStack(spacing: 12) {
                HStack(spacing: 15) {
                    Image(systemName: "exclamationmark.shield.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.yellow)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Full Disk Access Required")
                            .font(.headline)
                        Text("CleanMac needs Full Disk Access to clean all system areas thoroughly.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    
                    Button("Grant Access") {
                        fdaManager.openSystemSettings()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.yellow.opacity(0.5), lineWidth: 1)
                )
                
                Button("I've granted access") {
                    fdaManager.checkAccess()
                }
                .font(.caption)
                .foregroundColor(.blue)
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}
