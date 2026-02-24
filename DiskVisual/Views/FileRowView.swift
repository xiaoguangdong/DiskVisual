import SwiftUI

struct FileRowView: View {
    let node: FileNode

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: node.isDirectory ? "folder.fill" : iconName)
                .foregroundColor(node.isDirectory ? .blue : .secondary)
                .frame(width: 18)
            Text(node.name)
                .lineLimit(1)
                .truncationMode(.middle)
        }
    }

    private var iconName: String {
        let ext = node.fileExtension.lowercased()
        switch ext {
        case "swift", "py", "js", "ts", "go", "rs", "c", "cpp", "h", "java":
            return "doc.text.fill"
        case "png", "jpg", "jpeg", "gif", "svg", "webp", "heic":
            return "photo.fill"
        case "mp4", "mov", "avi", "mkv":
            return "film.fill"
        case "mp3", "wav", "aac", "flac":
            return "music.note"
        case "zip", "tar", "gz", "rar", "7z":
            return "doc.zipper"
        case "pdf":
            return "doc.richtext.fill"
        case "app":
            return "app.fill"
        case "dmg":
            return "externaldrive.fill"
        default:
            return "doc.fill"
        }
    }
}
