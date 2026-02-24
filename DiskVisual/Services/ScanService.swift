import Foundation

enum ScanError: LocalizedError {
    case gduNotFound
    case gduFailed(String)
    case noData

    var errorDescription: String? {
        switch self {
        case .gduNotFound: return "gdu-go not found at /opt/homebrew/bin/gdu-go"
        case .gduFailed(let msg): return "gdu-go failed: \(msg)"
        case .noData: return "No data returned from gdu-go"
        }
    }
}

struct ScanService {
    private let gduPath = "/opt/homebrew/bin/gdu-go"

    func scan(path: String) async throws -> FileNode {
        guard FileManager.default.fileExists(atPath: gduPath) else {
            throw ScanError.gduNotFound
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: gduPath)
        process.arguments = ["-n", "-p", "-o", "-", path]

        let stdout = Pipe()
        let stderr = Pipe()
        process.standardOutput = stdout
        process.standardError = stderr

        try process.run()

        let data = stdout.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        guard process.terminationStatus == 0 else {
            let errMsg = String(data: stderr.fileHandleForReading.readDataToEndOfFile(),
                               encoding: .utf8) ?? "Unknown error"
            throw ScanError.gduFailed(errMsg)
        }

        guard !data.isEmpty else {
            throw ScanError.noData
        }

        return try GduParser.parse(data: data)
    }
}
