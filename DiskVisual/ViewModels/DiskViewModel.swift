import SwiftUI

enum AppState {
    case idle
    case scanning
    case ready
    case error(String)
}

@MainActor
class DiskViewModel: ObservableObject {
    @Published var state: AppState = .idle
    @Published var rootNode: FileNode?
    @Published var currentNode: FileNode?
    @Published var hoveredNode: FileNode?
    @Published var trashItems: [FileNode] = []
    @Published var selectedIds: Set<UUID> = []

    private let scanService = ScanService()

    var currentChildren: [FileNode] {
        currentNode?.sortedChildren ?? []
    }

    var trashTotalSize: Int64 {
        trashItems.reduce(0) { $0 + $1.totalDiskSize }
    }

    var breadcrumbs: [FileNode] {
        var path: [FileNode] = []
        var node = currentNode
        while let n = node {
            path.insert(n, at: 0)
            node = n.parent
        }
        return path
    }

    func scan(path: String) {
        state = .scanning
        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            do {
                let root = try await self.scanService.scan(path: path)
                await MainActor.run {
                    self.rootNode = root
                    self.currentNode = root
                    self.state = .ready
                }
            } catch {
                await MainActor.run {
                    self.state = .error(error.localizedDescription)
                }
            }
        }
    }

    func drillDown(to node: FileNode) {
        guard node.isDirectory else { return }
        currentNode = node
    }

    func navigateUp() {
        if let parent = currentNode?.parent {
            currentNode = parent
        }
    }

    func navigateTo(_ node: FileNode) {
        currentNode = node
    }

    func addToTrash(_ nodes: [FileNode]) {
        let existing = Set(trashItems.map(\.id))
        let newItems = nodes.filter { !existing.contains($0.id) }
        trashItems.append(contentsOf: newItems)
    }

    func addSelectedToTrash() {
        let nodes = currentChildren.filter { selectedIds.contains($0.id) }
        addToTrash(nodes)
        selectedIds.removeAll()
    }

    func removeFromTrash(_ node: FileNode) {
        trashItems.removeAll { $0.id == node.id }
    }

    func emptyTrash() {
        let paths = trashItems.map(\.fullPath)
        let results = TrashService.moveToTrash(paths: paths)

        for (i, result) in results.enumerated() where result.success {
            let node = trashItems[i]
            node.parent?.removeChild(node)
        }

        trashItems.removeAll()
        objectWillChange.send()
    }

    func revealInFinder(_ node: FileNode) {
        TrashService.revealInFinder(path: node.fullPath)
    }
}
