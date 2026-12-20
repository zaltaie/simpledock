// Draws the DMG window's background: <folder>/background.png (1x) and background@2x.png.
//   swiftc Tools/dmg/background.swift -o build/dmgtools/background && build/dmgtools/background <folder>
// make-dmg.sh does this on every build, so the art is never stale and no picture is checked in.
// The window is 660 x 400 pt. Finder puts the icons' centres at the points in settings.py
// (`app` and `applications` below must match them) and their names just under them, in black in
// light mode and white in dark mode. So the band under the icons is one violet, #6E62EE,
// that both read on: 4.6:1 against black and 4.5:1 against white.
import AppKit
import CoreText

let size = CGSize(width: 660, height: 400)
let app = CGPoint(x: 180, y: 205)            // settings.py: icon_locations["SimpleDock.app"]
let applications = CGPoint(x: 480, y: 205)   // settings.py: icon_locations["Applications"]
let labelBand = 262.0...306.0                // where the names sit: flat #6E62EE
let card = CGRect(x: 70, y: 100, width: 520, height: 236)   // holds both icons and names; above the path bar's 28 pt

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

func render(scale: CGFloat, to url: URL) {
    let w = Int(size.width * scale), h = Int(size.height * scale)
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: space,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    // Draw in points with the origin at the top left, as Finder's icon positions are.
    ctx.translateBy(x: 0, y: CGFloat(h)); ctx.scaleBy(x: scale, y: -scale)

    // 1. The page: the icon's violet, deepening downward.
    let page = CGGradient(colorsSpace: space, colors: [rgb(0x6F62F4), rgb(0x5546DD)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(page, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])

    // 2. One frosted card that holds both icons and their names, lifted by a soft shadow.
    //    Its fill is the label band's violet, flat from the band down, so Finder's black or
    //    white names read on it (4.6:1 and 4.5:1); above the band it lightens a touch.
    let cardPath = CGPath(roundedRect: card, cornerWidth: 36, cornerHeight: 36, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 12), blur: 32, color: rgb(0x1E1470, 0.35))
    ctx.addPath(cardPath); ctx.setFillColor(rgb(0x6E62EE)); ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(cardPath); ctx.clip()
    let cardTop = card.minY / size.height, bandTop = labelBand.lowerBound / size.height
    let fill = CGGradient(colorsSpace: space, colors: [rgb(0x7D72F3), rgb(0x6E62EE), rgb(0x6E62EE)] as CFArray,
                          locations: [cardTop, bandTop, 1])!
    ctx.drawLinearGradient(fill, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
    ctx.restoreGState()

    // 3. Fine grain: the same monochrome noise on every pixel, ±2 levels, so the violet isn't flat plastic.
    if let data = ctx.data?.assumingMemoryBound(to: UInt8.self) {
        var seed: UInt64 = 0x00D0_CB0D_D1E5   // fixed, so the art is the same on every run
        for i in 0..<(w * h) {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let a = Int(seed >> 59), b = Int(seed >> 54 & 0x1F)   // two 0...31 draws: a soft bell
            let d = (a + b - 31) / 14                              // -2...2
            for c in 0..<3 {
                let p = i * 4 + c
                data[p] = UInt8(clamping: Int(data[p]) + d)
            }
        }
    }

    // 4. The card's edge: a thin light line, brightest at the top, as glass catches light.
    ctx.saveGState()
    ctx.addPath(CGPath(roundedRect: card.insetBy(dx: 0.5, dy: 0.5), cornerWidth: 35.5, cornerHeight: 35.5, transform: nil))
    ctx.setLineWidth(1); ctx.replacePathWithStrokedPath(); ctx.clip()
    let edge = CGGradient(colorsSpace: space, colors: [rgb(0xFFFFFF, 0.5), rgb(0xFFFFFF, 0.12)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(edge, start: CGPoint(x: 0, y: card.minY), end: CGPoint(x: 0, y: card.maxY), options: [])
    ctx.restoreGState()

    // 5. The arrow: a dashed path from the app to Applications, then a solid head. White at 3:1 or more.
    let y = app.y, from = app.x + 88, tip = applications.x - 86
    ctx.setStrokeColor(rgb(0xFFFFFF)); ctx.setLineCap(.round); ctx.setLineJoin(.round)
    ctx.setLineWidth(3.5)
    ctx.setLineDash(phase: 0, lengths: [0.01, 11])
    ctx.move(to: CGPoint(x: from, y: y)); ctx.addLine(to: CGPoint(x: tip - 20, y: y)); ctx.strokePath()
    ctx.setLineDash(phase: 0, lengths: [])
    ctx.setLineWidth(4)
    ctx.move(to: CGPoint(x: tip - 26, y: y)); ctx.addLine(to: CGPoint(x: tip - 1, y: y))
    ctx.move(to: CGPoint(x: tip - 11, y: y - 11)); ctx.addLine(to: CGPoint(x: tip, y: y)); ctx.addLine(to: CGPoint(x: tip - 11, y: y + 11))
    ctx.strokePath()

    // 6. One title, nothing else.
    func text(_ string: String, points: CGFloat, weight: NSFont.Weight, centreY: CGFloat) {
        let font = NSFont.systemFont(ofSize: points, weight: weight)
        let attributed = NSAttributedString(string: string, attributes: [
            .font: font, .foregroundColor: NSColor.white, .kern: -0.3,
        ])
        let line = CTLineCreateWithAttributedString(attributed)
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        let baseline = centreY + (font.capHeight / 2)
        ctx.saveGState()
        ctx.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        ctx.textPosition = CGPoint(x: (size.width - width) / 2, y: baseline)
        CTLineDraw(line, ctx)
        ctx.restoreGState()
    }
    text("Drag SimpleDock to Applications", points: 22, weight: .bold, centreY: 58)

    let image = ctx.makeImage()!
    let dest = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
    let dpi = 72 * scale
    CGImageDestinationAddImage(dest, image, [kCGImagePropertyDPIWidth: dpi, kCGImagePropertyDPIHeight: dpi] as CFDictionary)
    guard CGImageDestinationFinalize(dest) else { fatalError("couldn't write \(url.path)") }
    print("Wrote \(url.path) (\(w) x \(h))")
}

guard let path = CommandLine.arguments.dropFirst().first else { print("background <folder>"); exit(1) }
let folder = URL(fileURLWithPath: path)
render(scale: 1, to: folder.appendingPathComponent("background.png"))
render(scale: 2, to: folder.appendingPathComponent("background@2x.png"))
