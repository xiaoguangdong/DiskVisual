import SwiftUI

@main
struct DiskVisualApp: App {
    @StateObject private var viewModel = DiskViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
        .defaultSize(width: 1100, height: 700)
        .commands {
            // Replace default "File" menu items
            CommandGroup(replacing: .newItem) {
                Button("Open Folder...") {
                    selectFolder()
                }
                .keyboardShortcut("o", modifiers: .command)
            }

            // Add Quit to app menu
            CommandGroup(replacing: .appTermination) {
                Button("Quit DiskVisual") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q", modifiers: .command)
            }

            // View menu
            CommandMenu("Navigate") {
                Button("Go Up") {
                    viewModel.navigateUp()
                }
                .keyboardShortcut("[", modifiers: .command)
                .disabled(viewModel.currentNode?.parent == nil)

                Button("Go to Root") {
                    if let root = viewModel.rootNode {
                        viewModel.navigateTo(root)
                    }
                }
                .keyboardShortcut("]", modifiers: .command)
                .disabled(viewModel.rootNode == nil)

                Divider()

                Button("Refresh") {
                    if let path = viewModel.rootNode?.fullPath {
                        viewModel.scan(path: path)
                    }
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(viewModel.rootNode == nil)
            }

            // Actions menu
            CommandMenu("Actions") {
                Button("Move Selected to Trash") {
                    viewModel.addSelectedToTrash()
                }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(viewModel.selectedIds.isEmpty)

                Button("Empty Trash") {
                    viewModel.emptyTrash()
                }
                .disabled(viewModel.trashItems.isEmpty)

                Divider()

                Button("Reveal in Finder") {
                    if let node = viewModel.currentNode {
                        viewModel.revealInFinder(node)
                    }
                }
                .disabled(viewModel.currentNode == nil)
            }
        }
    }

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
}
