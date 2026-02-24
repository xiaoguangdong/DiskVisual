import SwiftUI

struct FileListView: View {
    @ObservedObject var viewModel: DiskViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Breadcrumb navigation
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(Array(viewModel.breadcrumbs.enumerated()), id: \.element.id) { index, node in
                        if index > 0 {
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        Button {
                            viewModel.navigateTo(node)
                        } label: {
                            Text(node.name)
                                .font(.caption)
                                .lineLimit(1)
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(node.id == viewModel.currentNode?.id ? .primary : .blue)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .background(.bar)

            Divider()

            // File list with native NSTableView for proper click handling
            if viewModel.currentChildren.isEmpty {
                VStack {
                    Spacer()
                    Text("Empty folder")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                NativeFileList(
                    nodes: viewModel.currentChildren,
                    selectedIds: $viewModel.selectedIds,
                    onDoubleClick: { node in
                        if node.isDirectory {
                            viewModel.drillDown(to: node)
                        }
                    },
                    onTrash: { nodes in
                        viewModel.addToTrash(nodes)
                    },
                    onReveal: { node in
                        viewModel.revealInFinder(node)
                    },
                    onOpen: { node in
                        if node.isDirectory {
                            viewModel.drillDown(to: node)
                        }
                    }
                )
            }

            // Action bar for selected items
            if !viewModel.selectedIds.isEmpty {
                HStack(spacing: 12) {
                    Text("\(viewModel.selectedIds.count) selected")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()

                    if let single = singleSelectedNode, single.isDirectory {
                        Button("Open") {
                            viewModel.drillDown(to: single)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }

                    Button("Move to Trash") {
                        viewModel.addSelectedToTrash()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button("Reveal in Finder") {
                        if let node = singleSelectedNode {
                            viewModel.revealInFinder(node)
                        }
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(viewModel.selectedIds.count != 1)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.bar)
            }
        }
    }

    private var singleSelectedNode: FileNode? {
        guard viewModel.selectedIds.count == 1,
              let id = viewModel.selectedIds.first else { return nil }
        return viewModel.currentChildren.first { $0.id == id }
    }
}

// MARK: - Native NSTableView wrapper

struct NativeFileList: NSViewRepresentable {
    let nodes: [FileNode]
    @Binding var selectedIds: Set<UUID>
    let onDoubleClick: (FileNode) -> Void
    let onTrash: ([FileNode]) -> Void
    let onReveal: (FileNode) -> Void
    let onOpen: (FileNode) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true

        let tableView = NSTableView()
        tableView.style = .inset
        tableView.usesAlternatingRowBackgroundColors = true
        tableView.allowsMultipleSelection = true
        tableView.rowHeight = 28
        tableView.doubleAction = #selector(Coordinator.doubleClicked(_:))
        tableView.target = context.coordinator

        let colName = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("name"))
        colName.title = "Name"
        colName.width = 200
        colName.minWidth = 120
        colName.resizingMask = .userResizingMask
        tableView.addTableColumn(colName)

        let colSize = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("size"))
        colSize.title = "Size"
        colSize.width = 90
        colSize.minWidth = 60
        colSize.resizingMask = .userResizingMask
        tableView.addTableColumn(colSize)

        let colItems = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("items"))
        colItems.title = "Items"
        colItems.width = 60
        colItems.minWidth = 40
        colItems.resizingMask = .userResizingMask
        tableView.addTableColumn(colItems)

        let colBar = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("bar"))
        colBar.title = ""
        colBar.width = 80
        colBar.minWidth = 40
        colBar.resizingMask = .userResizingMask
        tableView.addTableColumn(colBar)

        tableView.delegate = context.coordinator
        tableView.dataSource = context.coordinator

        context.coordinator.tableView = tableView

        scrollView.documentView = tableView
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.nodes = nodes

        guard let tableView = context.coordinator.tableView else { return }
        tableView.reloadData()

        // Sync selection from SwiftUI -> NSTableView
        let indexSet = NSMutableIndexSet()
        for (i, node) in nodes.enumerated() {
            if selectedIds.contains(node.id) {
                indexSet.add(i)
            }
        }
        tableView.selectRowIndexes(indexSet as IndexSet, byExtendingSelection: false)
    }

    class Coordinator: NSObject, NSTableViewDelegate, NSTableViewDataSource {
        var parent: NativeFileList
        var nodes: [FileNode] = []
        weak var tableView: NSTableView?

        init(parent: NativeFileList) {
            self.parent = parent
            self.nodes = parent.nodes
        }

        func numberOfRows(in tableView: NSTableView) -> Int {
            nodes.count
        }

        func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
            guard row < nodes.count, let colId = tableColumn?.identifier.rawValue else { return nil }
            let node = nodes[row]

            let cell = NSTextField(labelWithString: "")
            cell.lineBreakMode = .byTruncatingMiddle

            switch colId {
            case "name":
                let stack = NSStackView()
                stack.orientation = .horizontal
                stack.spacing = 6

                let icon = NSImageView()
                let symbolName = node.isDirectory ? "folder.fill" : "doc.fill"
                icon.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)
                icon.contentTintColor = node.isDirectory ? .systemBlue : .secondaryLabelColor
                icon.setContentHuggingPriority(.required, for: .horizontal)
                icon.widthAnchor.constraint(equalToConstant: 18).isActive = true
                icon.heightAnchor.constraint(equalToConstant: 18).isActive = true

                let label = NSTextField(labelWithString: node.name)
                label.lineBreakMode = .byTruncatingMiddle

                stack.addArrangedSubview(icon)
                stack.addArrangedSubview(label)
                return stack

            case "size":
                cell.stringValue = ByteFormatter.format(node.totalDiskSize)
                cell.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
                cell.textColor = .secondaryLabelColor
                cell.alignment = .right
                return cell

            case "items":
                cell.stringValue = node.isDirectory ? "\(node.children.count)" : "—"
                cell.textColor = .secondaryLabelColor
                cell.alignment = .center
                return cell

            case "bar":
                let maxSize = nodes.first?.totalDiskSize ?? 1
                let fraction = CGFloat(node.totalDiskSize) / CGFloat(max(maxSize, 1))

                let bar = NSView()
                let fill = NSView()
                fill.wantsLayer = true
                fill.layer?.backgroundColor = node.isDirectory
                    ? NSColor.systemBlue.withAlphaComponent(0.3).cgColor
                    : NSColor.systemOrange.withAlphaComponent(0.3).cgColor
                fill.layer?.cornerRadius = 2

                bar.addSubview(fill)
                fill.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    fill.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
                    fill.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
                    fill.heightAnchor.constraint(equalToConstant: 12),
                    fill.widthAnchor.constraint(equalTo: bar.widthAnchor, multiplier: min(fraction, 1.0)),
                ])
                return bar

            default:
                return nil
            }
        }

        func tableViewSelectionDidChange(_ notification: Notification) {
            guard let tableView = tableView else { return }
            let selected = tableView.selectedRowIndexes
            var ids = Set<UUID>()
            for i in selected {
                if i < nodes.count {
                    ids.insert(nodes[i].id)
                }
            }
            DispatchQueue.main.async {
                self.parent.selectedIds = ids
            }
        }

        @objc func doubleClicked(_ sender: NSTableView) {
            let row = sender.clickedRow
            guard row >= 0, row < nodes.count else { return }
            parent.onDoubleClick(nodes[row])
        }

        // Right-click context menu
        func tableView(_ tableView: NSTableView, rowActionsForRow row: Int, edge: NSTableView.RowActionEdge) -> [NSTableViewRowAction] {
            guard edge == .trailing, row < nodes.count else { return [] }
            let node = nodes[row]

            let trash = NSTableViewRowAction(style: .destructive, title: "Trash") { [weak self] _, _ in
                self?.parent.onTrash([node])
                tableView.rowActionsVisible = false
            }
            return [trash]
        }
    }
}
