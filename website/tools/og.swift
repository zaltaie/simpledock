// Draws the link preview, website/public/assets/og.png (1200 x 630): the icon, the name and
// one line on the left, the app's light screenshot on the right. Run it after the icon or the
// screenshot changes:  swift website/tools/og.swift   (from the repo root)
import AppKit

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assets = root.appendingPathComponent("website/public/assets")
let size = CGSize(width: 1200, height: 630)

guard let icon = NSImage(contentsOf: assets.appendingPathComponent("icon.png")),
      let shot = NSImage(contentsOf: assets.appendingPathComponent("screenshot-light.png")) else {
    fatalError("run from the repo root, with website/public/assets/icon.png and screenshot-light.png")
}

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current?.imageInterpolation = .high

// AppKit draws from the bottom left; `top` turns a distance from the top into a y.
func top(_ y: CGFloat, _ height: CGFloat) -> CGFloat { size.height - y - height }

NSColor(srgbRed: 0.96, green: 0.96, blue: 0.97, alpha: 1).setFill()
NSRect(origin: .zero, size: size).fill()

// The screenshot, its window running off the right edge, as in the site's hero.
let shotWidth: CGFloat = 700
let shotHeight = shotWidth * shot.size.height / shot.size.width
shot.draw(in: NSRect(x: 590, y: top(84, shotHeight), width: shotWidth, height: shotHeight))

icon.draw(in: NSRect(x: 60, y: top(112, 140), width: 140, height: 140))

let ink = NSColor(srgbRed: 0.08, green: 0.08, blue: 0.08, alpha: 1)
func text(_ string: String, size points: CGFloat, weight: NSFont.Weight, colour: NSColor,
          x: CGFloat, y: CGFloat, width: CGFloat, kern: CGFloat = 0) {
    let style = NSMutableParagraphStyle()
    style.lineHeightMultiple = 1.05
    let attributed = NSAttributedString(string: string, attributes: [
        .font: NSFont.systemFont(ofSize: points, weight: weight), .foregroundColor: colour,
        .kern: kern, .paragraphStyle: style,
    ])
    let box = attributed.boundingRect(with: NSSize(width: width, height: 400), options: [.usesLineFragmentOrigin])
    attributed.draw(with: NSRect(x: x, y: top(y, box.height), width: width, height: box.height),
                    options: [.usesLineFragmentOrigin])
}
text("SimpleDock", size: 74, weight: .heavy, colour: ink, x: 64, y: 284, width: 500, kern: -2.5)
text("Tuck your apps into folders and give your Dock room to breathe.", size: 32, weight: .regular,
     colour: NSColor(srgbRed: 0.42, green: 0.42, blue: 0.45, alpha: 1), x: 66, y: 384, width: 440)
// The text accent: 6.7:1 on this background (Documentation/BRAND.md).
text("Free for Mac", size: 24, weight: .semibold, colour: NSColor(srgbRed: 0.31, green: 0.263, blue: 0.851, alpha: 1),
     x: 66, y: 500, width: 440)

NSGraphicsContext.restoreGraphicsState()
let out = assets.appendingPathComponent("og.png")
try! rep.representation(using: .png, properties: [:])!.write(to: out)
print("Wrote \(out.path)")
