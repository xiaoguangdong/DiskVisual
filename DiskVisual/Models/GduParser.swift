import Foundation

enum GduParseError: LocalizedError {
    case invalidFormat
    case missingRootTree
    case invalidDirectoryMeta

    var errorDescription: String? {
        switch self {
        case .invalidFormat: return "Invalid gdu JSON format"
        case .missingRootTree: return "Missing root directory tree"
        case .invalidDirectoryMeta: return "Invalid directory metadata"
        }
    }
}

struct GduParser {

    static func parse(data: Data) throws -> FileNode {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [Any],
              json.count >= 4,
              let rootArray = json[3] as? [Any] else {
            throw GduParseError.invalidFormat
        }
        return try parseDirectory(rootArray, parentPath: "", isRoot: true)
    }

    private static func parseDirectory(_ array: [Any], parentPath: String, isRoot: Bool) throws -> FileNode {
        guard let meta = array.first as? [String: Any],
              let name = meta["name"] as? String else {
            throw GduParseError.invalidDirectoryMeta
        }

        let fullPath = isRoot ? name : "\(parentPath)/\(name)"
        let mtime = dateFromTimestamp(meta["mtime"])

        let node = FileNode(
            name: isRoot ? name : name,
            fullPath: fullPath,
            isDirectory: true,
            mtime: mtime
        )

        for i in 1..<array.count {
            if let childArray = array[i] as? [Any] {
                let child = try parseDirectory(childArray, parentPath: fullPath, isRoot: false)
                child.parent = node
                node.children.append(child)
            } else if let childDict = array[i] as? [String: Any] {
                let child = parseFile(childDict, parentPath: fullPath)
                child.parent = node
                node.children.append(child)
            }
        }
        return node
    }

    private static func parseFile(_ dict: [String: Any], parentPath: String) -> FileNode {
        let name = dict["name"] as? String ?? "unknown"
        let asize = int64Value(dict["asize"])
        let dsize = int64Value(dict["dsize"])
        let notreg = dict["notreg"] as? Bool ?? false
        let mtime = dateFromTimestamp(dict["mtime"])

        return FileNode(
            name: name,
            fullPath: "\(parentPath)/\(name)",
            isDirectory: false,
            apparentSize: asize,
            diskSize: dsize,
            mtime: mtime,
            isSymlink: notreg
        )
    }

    private static func int64Value(_ value: Any?) -> Int64 {
        if let n = value as? Int64 { return n }
        if let n = value as? Int { return Int64(n) }
        if let n = value as? Double { return Int64(n) }
        return 0
    }

    private static func dateFromTimestamp(_ value: Any?) -> Date {
        let ts = int64Value(value)
        return ts > 0 ? Date(timeIntervalSince1970: TimeInterval(ts)) : Date()
    }
}
