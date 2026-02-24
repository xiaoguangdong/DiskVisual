import SwiftUI

struct TrashDropZone: View {
    @ObservedObject var viewModel: DiskViewModel

    var body: some View {
        VStack(spacing: 6) {
            if viewModel.trashItems.isEmpty {
                HStack {
                    Image(systemName: "trash")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Text("Select items and click \"Move to Trash\" to mark for deletion")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                HStack {
                    Image(systemName: "trash.fill")
                        .font(.title3)
                        .foregroundColor(.red)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(viewModel.trashItems.count) items marked")
                            .font(.caption)
                        Text(ByteFormatter.format(viewModel.trashTotalSize))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // List of trash items (scrollable)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(viewModel.trashItems, id: \.id) { item in
                                HStack(spacing: 3) {
                                    Text(item.name)
                                        .font(.caption2)
                                        .lineLimit(1)
                                    Button {
                                        viewModel.removeFromTrash(item)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption2)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(.quaternary, in: Capsule())
                            }
                        }
                    }

                    Button("Empty Trash") {
                        viewModel.emptyTrash()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.small)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }
}
