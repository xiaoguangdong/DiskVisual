import AppKit

struct TrashResult {
    let path: String
    let success: Bool
    let error: Error?
}

struct TrashService {
    static func moveToTrash(paths: [String]) -> [TrashResult] {
        var results: [TrashResult] = []
        for path in paths {
            let url = URL(fileURLWithPath: path)
            do {
                try FileManager.default.trashItem(at: url, resultingItemURL: nil)
                results.append(TrashResult(path: path, success: true, error: nil))
            } catch {
                results.append(TrashResult(path: path, success: false, error: error))
            }
        }
        return results
    }

    static func revealInFinder(path: String) {
        NSWorkspace.shared.selectFile(path, inFileViewerRootedAtPath: "")
    }
}
