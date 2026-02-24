import Foundation

class FileNode: Identifiable {
    let id = UUID()
    let name: String
    let fullPath: String
    let isDirectory: Bool
    let apparentSize: Int64
    let diskSize: Int64
    let mtime: Date
    let isSymlink: Bool
    var children: [FileNode]
    weak var parent: FileNode?

    private var _totalDiskSize: Int64?

    init(name: String, fullPath: String, isDirectory: Bool,
         apparentSize: Int64 = 0, diskSize: Int64 = 0,
         mtime: Date = Date(), isSymlink: Bool = false,
         children: [FileNode] = []) {
        self.name = name
        self.fullPath = fullPath
        self.isDirectory = isDirectory
        self.apparentSize = apparentSize
        self.diskSize = diskSize
        self.mtime = mtime
        self.isSymlink = isSymlink
        self.children = children
    }

    var totalDiskSize: Int64 {
        if let cached = _totalDiskSize { return cached }
        let size: Int64
        if isDirectory {
            size = children.reduce(0) { $0 + $1.totalDiskSize }
        } else {
            size = diskSize
        }
        _totalDiskSize = size
        return size
    }

    func invalidateSize() {
        _totalDiskSize = nil
        parent?.invalidateSize()
    }

    var sortedChildren: [FileNode] {
        children.sorted { $0.totalDiskSize > $1.totalDiskSize }
    }

    var fileExtension: String {
        (name as NSString).pathExtension
    }

    func removeChild(_ child: FileNode) {
        children.removeAll { $0.id == child.id }
        invalidateSize()
    }
}

extension FileNode: Hashable {
    static func == (lhs: FileNode, rhs: FileNode) -> Bool {
        lhs.id == rhs.id
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
