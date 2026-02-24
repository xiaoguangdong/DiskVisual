#!/usr/bin/env swift

import AppKit
import CoreGraphics

// Generate app icon at multiple sizes for macOS
let sizes: [(Int, String)] = [
    (16, "icon_16x16.png"),
    (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"),
    (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"),
    (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"),
    (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"),
    (1024, "icon_512x512@2x.png"),
]

func drawIcon(size: Int) -> NSImage {
    let s = CGFloat(size)
    let image = NSImage(size: NSSize(width: s, height: s))
    image.lockFocus()

    guard let ctx = NSGraphicsContext.current?.cgContext else {
        image.unlockFocus()
        return image
    }

    // Flip coordinate system so y=0 is at top (matches visual expectation)
    ctx.translateBy(x: 0, y: s)
    ctx.scaleBy(x: 1, y: -1)

    let scale = s / 512.0

    // Background: rounded rectangle with gradient
    let bgRect = CGRect(x: s * 0.05, y: s * 0.05, width: s * 0.9, height: s * 0.9)
    let bgPath = CGPath(roundedRect: bgRect, cornerWidth: s * 0.18, cornerHeight: s * 0.18, transform: nil)
    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.clip()

    let bgColors = [
        CGColor(red: 0.15, green: 0.55, blue: 0.35, alpha: 1.0),
        CGColor(red: 0.08, green: 0.35, blue: 0.22, alpha: 1.0),
    ]
    let bgGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                 colors: bgColors as CFArray,
                                 locations: [0.0, 1.0])!
    ctx.drawLinearGradient(bgGradient,
                           start: CGPoint(x: s * 0.5, y: s * 0.95),
                           end: CGPoint(x: s * 0.5, y: s * 0.05),
                           options: [])
    ctx.restoreGState()

    // Subtle inner shadow / border
    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.15))
    ctx.setLineWidth(2 * scale)
    ctx.strokePath()
    ctx.restoreGState()

    // Draw disk cylinder (3D effect)
    let diskCenterX = s * 0.5
    let diskBaseY = s * 0.62
    let diskWidth = s * 0.52
    let diskHeight = s * 0.12
    let cylinderHeight = s * 0.22

    // Cylinder body (side)
    ctx.saveGState()
    let bodyRect = CGRect(x: diskCenterX - diskWidth / 2, y: diskBaseY - cylinderHeight,
                          width: diskWidth, height: cylinderHeight)
    let bodyColors = [
        CGColor(red: 0.75, green: 0.88, blue: 0.78, alpha: 1.0),
        CGColor(red: 0.55, green: 0.78, blue: 0.60, alpha: 1.0),
        CGColor(red: 0.40, green: 0.65, blue: 0.45, alpha: 1.0),
    ]
    let bodyGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                   colors: bodyColors as CFArray,
                                   locations: [0.0, 0.5, 1.0])!

    // Clip to cylinder body shape (rectangle + bottom ellipse)
    var bodyPath = CGMutablePath()
    bodyPath.move(to: CGPoint(x: diskCenterX - diskWidth / 2, y: diskBaseY - cylinderHeight))
    bodyPath.addLine(to: CGPoint(x: diskCenterX + diskWidth / 2, y: diskBaseY - cylinderHeight))
    bodyPath.addLine(to: CGPoint(x: diskCenterX + diskWidth / 2, y: diskBaseY))
    // Bottom ellipse arc
    bodyPath.addQuadCurve(to: CGPoint(x: diskCenterX - diskWidth / 2, y: diskBaseY),
                          control: CGPoint(x: diskCenterX, y: diskBaseY + diskHeight))
    bodyPath.closeSubpath()

    ctx.addPath(bodyPath)
    ctx.clip()
    ctx.drawLinearGradient(bodyGradient,
                           start: CGPoint(x: diskCenterX - diskWidth / 2, y: diskBaseY),
                           end: CGPoint(x: diskCenterX + diskWidth / 2, y: diskBaseY),
                           options: [])
    ctx.restoreGState()

    // Bottom ellipse (disk base)
    ctx.saveGState()
    let bottomEllipse = CGRect(x: diskCenterX - diskWidth / 2, y: diskBaseY - diskHeight / 2,
                                width: diskWidth, height: diskHeight)
    ctx.setFillColor(CGColor(red: 0.35, green: 0.58, blue: 0.40, alpha: 1.0))
    ctx.fillEllipse(in: bottomEllipse)
    ctx.restoreGState()

    // Top ellipse (disk top surface)
    ctx.saveGState()
    let topEllipseY = diskBaseY - cylinderHeight
    let topEllipse = CGRect(x: diskCenterX - diskWidth / 2, y: topEllipseY - diskHeight / 2,
                             width: diskWidth, height: diskHeight)
    let topColors = [
        CGColor(red: 0.70, green: 0.92, blue: 0.75, alpha: 1.0),
        CGColor(red: 0.50, green: 0.80, blue: 0.55, alpha: 1.0),
    ]
    let topGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                  colors: topColors as CFArray,
                                  locations: [0.0, 1.0])!
    ctx.addEllipse(in: topEllipse)
    ctx.clip()
    ctx.drawLinearGradient(topGradient,
                           start: CGPoint(x: diskCenterX, y: topEllipseY + diskHeight / 2),
                           end: CGPoint(x: diskCenterX, y: topEllipseY - diskHeight / 2),
                           options: [])
    ctx.restoreGState()

    // Top ellipse border
    ctx.saveGState()
    ctx.setStrokeColor(CGColor(red: 0.3, green: 0.55, blue: 0.35, alpha: 0.6))
    ctx.setLineWidth(1.5 * scale)
    ctx.strokeEllipse(in: topEllipse)
    ctx.restoreGState()

    // Draw bar chart on top of disk
    let barData: [CGFloat] = [0.45, 0.75, 1.0, 0.60, 0.35]
    let barCount = barData.count
    let chartLeft = diskCenterX - diskWidth * 0.32
    let chartWidth = diskWidth * 0.64
    let barSpacing = chartWidth / CGFloat(barCount)
    let barWidth = barSpacing * 0.6
    let chartBottom = topEllipseY - diskHeight * 0.15
    let maxBarHeight = s * 0.22

    let barColors: [(CGFloat, CGFloat, CGFloat)] = [
        (0.30, 0.85, 0.45),
        (0.25, 0.75, 0.40),
        (0.20, 0.90, 0.50),
        (0.35, 0.80, 0.45),
        (0.28, 0.70, 0.38),
    ]

    for i in 0..<barCount {
        let barH = maxBarHeight * barData[i]
        let barX = chartLeft + CGFloat(i) * barSpacing + (barSpacing - barWidth) / 2
        let barY = chartBottom - barH
        let barRect = CGRect(x: barX, y: barY, width: barWidth, height: barH)
        let cornerRadius = barWidth * 0.2

        let barPath = CGPath(roundedRect: barRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

        // Bar gradient
        ctx.saveGState()
        ctx.addPath(barPath)
        ctx.clip()

        let (r, g, b) = barColors[i]
        let bColors = [
            CGColor(red: r + 0.15, green: g + 0.08, blue: b + 0.15, alpha: 1.0),
            CGColor(red: r, green: g, blue: b, alpha: 1.0),
        ]
        let bGradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                    colors: bColors as CFArray,
                                    locations: [0.0, 1.0])!
        ctx.drawLinearGradient(bGradient,
                               start: CGPoint(x: barX, y: barY),
                               end: CGPoint(x: barX, y: barY + barH),
                               options: [])
        ctx.restoreGState()

        // Bar highlight (left edge)
        ctx.saveGState()
        ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.2))
        let highlightRect = CGRect(x: barX, y: barY, width: barWidth * 0.3, height: barH)
        let highlightPath = CGPath(roundedRect: highlightRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
        ctx.addPath(highlightPath)
        ctx.fillPath()
        ctx.restoreGState()
    }

    image.unlockFocus()
    return image
}

func savePNG(_ image: NSImage, to path: String) {
    guard let tiffData = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData),
          let pngData = bitmap.representation(using: .png, properties: [:]) else {
        print("Failed to create PNG for \(path)")
        return
    }
    do {
        try pngData.write(to: URL(fileURLWithPath: path))
        print("Created: \(path)")
    } catch {
        print("Error writing \(path): \(error)")
    }
}

// Generate all icon sizes
let outputDir = "/Users/dongxg/SourceCode/DiskVisual/DiskVisual/Assets.xcassets/AppIcon.appiconset"

for (size, filename) in sizes {
    let image = drawIcon(size: size)
    savePNG(image, to: "\(outputDir)/\(filename)")
}

// Update Contents.json with filenames
let contentsJSON = """
{
  "images" : [
    { "filename" : "icon_16x16.png", "idiom" : "mac", "scale" : "1x", "size" : "16x16" },
    { "filename" : "icon_16x16@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "16x16" },
    { "filename" : "icon_32x32.png", "idiom" : "mac", "scale" : "1x", "size" : "32x32" },
    { "filename" : "icon_32x32@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "32x32" },
    { "filename" : "icon_128x128.png", "idiom" : "mac", "scale" : "1x", "size" : "128x128" },
    { "filename" : "icon_128x128@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "128x128" },
    { "filename" : "icon_256x256.png", "idiom" : "mac", "scale" : "1x", "size" : "256x256" },
    { "filename" : "icon_256x256@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "256x256" },
    { "filename" : "icon_512x512.png", "idiom" : "mac", "scale" : "1x", "size" : "512x512" },
    { "filename" : "icon_512x512@2x.png", "idiom" : "mac", "scale" : "2x", "size" : "512x512" }
  ],
  "info" : { "author" : "xcode", "version" : 1 }
}
"""

try! contentsJSON.write(toFile: "\(outputDir)/Contents.json", atomically: true, encoding: .utf8)
print("Updated Contents.json")
print("Done! All icon sizes generated.")
