import SwiftUI

struct ArcSegment {
    let node: FileNode
    let depth: Int
    let colorIndex: Int
    let startAngle: Double // radians
    let endAngle: Double   // radians
    let innerRadius: CGFloat
    let outerRadius: CGFloat
}

struct SunburstView: View {
    @ObservedObject var viewModel: DiskViewModel

    let maxDepth: Int = 5
    let innerRadius: CGFloat = 60
    let ringWidth: CGFloat = 50

    @State private var segments: [ArcSegment] = []
    @State private var hoveredSegment: ArcSegment?
    @State private var canvasSize: CGSize = .zero

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)

                Canvas { context, size in
                    guard let root = viewModel.currentNode else { return }

                    var newSegments: [ArcSegment] = []
                    drawNode(context: &context, center: center,
                             node: root, depth: 0, colorIndex: 0,
                             startAngle: 0, endAngle: .pi * 2,
                             segments: &newSegments)

                    // Draw center circle
                    let centerPath = Path(ellipseIn: CGRect(
                        x: center.x - innerRadius,
                        y: center.y - innerRadius,
                        width: innerRadius * 2,
                        height: innerRadius * 2
                    ))
                    context.fill(centerPath, with: .color(.gray.opacity(0.15)))

                    // Center label
                    if let root = viewModel.currentNode {
                        let sizeText = ByteFormatter.format(root.totalDiskSize)
                        let text = Text(sizeText).font(.system(size: 13, weight: .semibold))
                        context.draw(text, at: center)
                    }

                    DispatchQueue.main.async {
                        self.segments = newSegments
                        self.canvasSize = size
                    }
                }
                .onContinuousHover { phase in
                    switch phase {
                    case .active(let location):
                        let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                        hoveredSegment = hitTest(at: location, center: center)
                        viewModel.hoveredNode = hoveredSegment?.node
                    case .ended:
                        hoveredSegment = nil
                        viewModel.hoveredNode = nil
                    }
                }
                .onTapGesture { location in
                    let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                    let dx = location.x - center.x
                    let dy = location.y - center.y
                    let dist = sqrt(dx * dx + dy * dy)

                    // Click center circle to go up
                    if dist < innerRadius {
                        viewModel.navigateUp()
                        return
                    }

                    if let seg = hitTest(at: location, center: center) {
                        if seg.node.isDirectory {
                            viewModel.drillDown(to: seg.node)
                        }
                    }
                }
            }

            // Hover info
            if let hovered = viewModel.hoveredNode {
                HStack(spacing: 12) {
                    Image(systemName: hovered.isDirectory ? "folder.fill" : "doc.fill")
                        .foregroundColor(.secondary)
                    Text(hovered.name)
                        .lineLimit(1)
                    Spacer()
                    Text(ByteFormatter.format(hovered.totalDiskSize))
                        .foregroundColor(.secondary)
                        .monospacedDigit()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Drawing

    private func drawNode(context: inout GraphicsContext, center: CGPoint,
                          node: FileNode, depth: Int, colorIndex: Int,
                          startAngle: Double, endAngle: Double,
                          segments: inout [ArcSegment]) {
        guard depth < maxDepth else { return }
        let sweep = endAngle - startAngle
        guard sweep > 0.015 else { return } // skip tiny arcs (~1 degree)

        let innerR = innerRadius + CGFloat(depth) * ringWidth
        let outerR = innerR + ringWidth

        let seg = ArcSegment(node: node, depth: depth, colorIndex: colorIndex,
                             startAngle: startAngle, endAngle: endAngle,
                             innerRadius: innerR, outerRadius: outerR)
        segments.append(seg)

        let path = arcPath(center: center, innerR: innerR, outerR: outerR,
                           start: startAngle, end: endAngle)

        let isHovered = hoveredSegment?.node.id == node.id
        let color = ColorPalette.color(forIndex: colorIndex, depth: depth)
        context.fill(path, with: .color(isHovered ? color.opacity(0.6) : color))
        context.stroke(path, with: .color(.white.opacity(0.5)), lineWidth: 0.8)

        // Recurse into children
        guard node.isDirectory, !node.children.isEmpty else { return }
        let totalSize = max(node.totalDiskSize, 1)
        var currentAngle = startAngle

        for (i, child) in node.sortedChildren.enumerated() {
            let fraction = Double(child.totalDiskSize) / Double(totalSize)
            let childSweep = sweep * fraction
            let childEnd = currentAngle + childSweep

            let childColorIndex = depth == 0 ? i : colorIndex

            drawNode(context: &context, center: center,
                     node: child, depth: depth + 1, colorIndex: childColorIndex,
                     startAngle: currentAngle, endAngle: childEnd,
                     segments: &segments)

            currentAngle = childEnd
        }
    }

    private func arcPath(center: CGPoint, innerR: CGFloat, outerR: CGFloat,
                         start: Double, end: Double) -> Path {
        let startA = Angle(radians: start - .pi / 2)
        let endA = Angle(radians: end - .pi / 2)

        var path = Path()
        path.addArc(center: center, radius: outerR,
                    startAngle: startA, endAngle: endA, clockwise: false)
        path.addArc(center: center, radius: innerR,
                    startAngle: endA, endAngle: startA, clockwise: true)
        path.closeSubpath()
        return path
    }

    // MARK: - Hit Testing

    private func hitTest(at point: CGPoint, center: CGPoint) -> ArcSegment? {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let dist = sqrt(dx * dx + dy * dy)

        // Convert to angle (0 at top, clockwise)
        var angle = atan2(dy, dx) + .pi / 2
        if angle < 0 { angle += .pi * 2 }

        // Find matching segment (last match = topmost drawn)
        return segments.last { seg in
            dist >= seg.innerRadius && dist <= seg.outerRadius &&
            angle >= seg.startAngle && angle <= seg.endAngle
        }
    }
}
