import SwiftUI

struct ColorPalette {
    private static let baseColors: [Color] = [
        Color(hue: 0.58, saturation: 0.65, brightness: 0.85),  // blue
        Color(hue: 0.85, saturation: 0.55, brightness: 0.80),  // purple
        Color(hue: 0.12, saturation: 0.70, brightness: 0.90),  // orange
        Color(hue: 0.35, saturation: 0.60, brightness: 0.75),  // green
        Color(hue: 0.00, saturation: 0.60, brightness: 0.85),  // red
        Color(hue: 0.48, saturation: 0.55, brightness: 0.80),  // teal
        Color(hue: 0.75, saturation: 0.50, brightness: 0.80),  // indigo
        Color(hue: 0.08, saturation: 0.65, brightness: 0.90),  // amber
        Color(hue: 0.55, saturation: 0.45, brightness: 0.75),  // cyan
        Color(hue: 0.95, saturation: 0.50, brightness: 0.85),  // pink
    ]

    static func color(forIndex index: Int, depth: Int) -> Color {
        let base = baseColors[index % baseColors.count]
        let brightnessAdjust = Double(depth) * 0.08
        return base.opacity(1.0 - brightnessAdjust)
    }

    static func highlightColor(forIndex index: Int, depth: Int) -> Color {
        color(forIndex: index, depth: depth).opacity(0.7)
    }
}
