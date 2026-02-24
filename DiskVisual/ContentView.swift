import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: DiskViewModel

    var body: some View {
        HSplitView {
            // Left: Sunburst chart
            VStack {
                switch viewModel.state {
                case .idle:
                    welcomeView
                case .scanning:
                    ScanProgressView()
                case .ready:
                    SunburstView(viewModel: viewModel)
                case .error(let msg):
                    errorView(msg)
                }
            }
            .frame(minWidth: 420, idealWidth: 500)

            // Right: File list + Trash
            VStack(spacing: 0) {
                FileListView(viewModel: viewModel)

                Divider()

                TrashDropZone(viewModel: viewModel)
            }
            .frame(minWidth: 350, idealWidth: 450)
        }
        .toolbar {
            ToolbarItemGroup {
                Button(action: selectFolder) {
                    Label("Open", systemImage: "folder")
                }

                Button(action: { viewModel.navigateUp() }) {
                    Label("Up", systemImage: "arrow.up")
                }
                .disabled(viewModel.currentNode?.parent == nil)
                .keyboardShortcut("[", modifiers: .command)

                if case .ready = viewModel.state {
                    Button(action: rescan) {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                    .keyboardShortcut("r", modifiers: .command)
                }

                if !viewModel.selectedIds.isEmpty {
                    Button(action: { viewModel.addSelectedToTrash() }) {
                        Label("Move to Trash", systemImage: "trash")
                    }
                    .keyboardShortcut(.delete, modifiers: .command)
                }
            }
        }
        .frame(minWidth: 900, minHeight: 600)
    }

    // MARK: - Subviews

    private var welcomeView: some View {
        VStack(spacing: 20) {
            Image(systemName: "internaldrive")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text("DiskVisual")
                .font(.largeTitle)
                .fontWeight(.light)
            Text("Select a folder to analyze disk usage")
                .foregroundColor(.secondary)
            Button("Choose Folder...") {
                selectFolder()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            Text("Scan Failed")
                .font(.headline)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Try Again") {
                selectFolder()
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Actions

    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = "Select a folder to analyze"
        if panel.runModal() == .OK, let url = panel.url {
            viewModel.scan(path: url.path)
        }
    }

    private func rescan() {
        if let path = viewModel.rootNode?.fullPath {
            viewModel.scan(path: path)
        }
    }
}
