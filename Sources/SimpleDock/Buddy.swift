import SwiftUI

/// The app's character, drawn from its icon: a classic tabbed folder in lavender with a face in
/// square pixels, after the earliest desktop icons. Its eyes follow the pointer and blink now and then; click it and it hops.
/// It's happy when your Dock updates. It only blinks in the window you're using.
struct Buddy: View {
    enum Mood { case calm, happy }
    var size: CGFloat
    var mood: Mood = .calm
    /// Where the eyes look, from -1 to 1 on each axis.
    var gaze: CGSize = .zero
    /// Hops once as it appears.
    var greets = false
    /// Hops each time this changes: the welcome passes its page, so Buddy hops on each one.
    var nudge = 0
    @State private var blinking = false
    @State private var hops = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.controlActiveState) private var activeState
    /// Not under Reduce Motion, and not in a window you aren't using: with SimpleDock in the
    /// background the loop isn't running at all, so it never wakes the Mac to blink unseen.
    private var blinks: Bool { activeState != .inactive && !reduceMotion }

    var body: some View {
        let u = size / 1024   // the icon's 1024-point grid
        ZStack(alignment: .topLeading) {
            FolderBack()
                .fill(LinearGradient(colors: [.folderBackTop, .folderBackBottom], startPoint: .top, endPoint: .bottom))
                .frame(width: size, height: size)
            RoundedRectangle(cornerRadius: 64 * u, style: .continuous)
                .fill(LinearGradient(colors: [.folderFrontTop, .folderFrontBottom], startPoint: .top, endPoint: .bottom))
                .frame(width: 720 * u, height: 452 * u)
                .shadow(color: .buddyShadow, radius: 24 * u, y: 10 * u)
                .offset(x: 152 * u, y: 368 * u)
            face(u: u)
        }
        .frame(width: size, height: size, alignment: .topLeading)
        .hops(on: hops, height: 70 * u)
        .contentShape(Rectangle())
        .onTapGesture { hop() } // design-lint: ignore tap-gesture - a toy; the hop is the feedback and nothing depends on it
        .onChanged(of: mood) { if mood == .happy { hop() } }
        .onChanged(of: nudge) { hop() }
        .task {
            guard greets else { return }
            try? await Task.sleep(for: .milliseconds(320))
            hop()
        }
        .task(id: blinks) { await blinkNowAndThen() }
        .accessibilityHidden(true)
    }

    /// The face, in square pixels of 34 points as in the icon: two eyes and a smile. The eyes
    /// move a whole half pixel at a time, so it stays a pixel face as it looks around.
    private func face(u: CGFloat) -> some View {
        let p = 34 * u
        let step = 17 * u
        let look = reduceMotion ? .zero : CGSize(width: (gaze.width * 2).rounded() * step,
                                                 height: (gaze.height * 2).rounded() * step)
        let eyeHeight = mood == .happy ? p : (blinking ? p / 4 : 3 * p)
        return ZStack(alignment: .topLeading) {
            ForEach([0, 6], id: \.self) { column in
                Rectangle().fill(Color.buddyEye)
                    .frame(width: 2 * p, height: eyeHeight)
                    .offset(x: CGFloat(column) * p + look.width,
                            y: 3 * p - eyeHeight + look.height)
            }
            Rectangle().fill(Color.buddyEye).frame(width: p, height: p).offset(y: 4 * p)
            Rectangle().fill(Color.buddyEye).frame(width: p, height: p).offset(x: 7 * p, y: 4 * p)
            Rectangle().fill(Color.buddyEye).frame(width: 6 * p, height: p).offset(x: p, y: 5 * p)
        }
        .offset(x: 376 * u, y: 494 * u)
        .animation(.brisk(duration: 0.18), value: gaze)
    }

    private func hop() {
        guard !reduceMotion else { return }
        hops += 1
    }

    private func blinkNowAndThen() async {
        guard blinks else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(.random(in: 2.5...6)))
            guard !Task.isCancelled else { return }   // stopped mid-wait: no last blink on the way out
            withAnimation(.easeOut(duration: 0.06)) { blinking = true }
            try? await Task.sleep(for: .milliseconds(110))
            withAnimation(.easeOut(duration: 0.1)) { blinking = false }
        }
    }
}

/// Points Buddy's eyes at the pointer anywhere in `space`. A class the page writes as the
/// pointer moves (`tracksPointer`): only the view that reads it (`WatchingBuddy`) redraws,
/// not the whole page under it, many times a second.
@MainActor
final class Gaze: ObservableObject {
    @Published var pointer: CGPoint?
    @Published var center: CGPoint = .zero

    var direction: CGSize {
        guard let pointer else { return .zero }
        let dx = pointer.x - center.x, dy = pointer.y - center.y
        let distance = max(1, hypot(dx, dy))
        let reach = min(1, distance / 260)   // looks straight at things close by, fully aside further out
        return CGSize(width: dx / distance * reach, height: dy / distance * reach)
    }
}

/// Buddy, its eyes on the pointer anywhere in the coordinate space named `space`. The pointer
/// is read here, so this is all that redraws as it moves.
struct WatchingBuddy: View {
    @ObservedObject var gaze: Gaze
    let space: String
    var size: CGFloat
    var mood: Buddy.Mood = .calm
    /// Where the eyes look instead of at the pointer, when set: a glance down at the Dock, say.
    var fixed: CGSize? = nil
    /// Where the eyes rest while the pointer is away.
    var resting: CGSize = .zero
    var greets = false
    var nudge = 0

    var body: some View {
        Buddy(size: size, mood: mood, gaze: fixed ?? (gaze.pointer == nil ? resting : gaze.direction),
              greets: greets, nudge: nudge)
            .onGeometryChange(for: CGPoint.self) { proxy in
                let frame = proxy.frame(in: CoordinateSpace.named(space))
                return CGPoint(x: frame.midX, y: frame.midY)
            } action: { if gaze.center != $0 { gaze.center = $0 } }
    }
}

extension View {
    /// Tells `gaze` where the pointer is over this view, in a coordinate space named `space`.
    /// Writing it doesn't redraw this view; only a `WatchingBuddy` inside reads it.
    func tracksPointer(_ gaze: Gaze, in space: String) -> some View {
        coordinateSpace(name: space)
            .onContinuousHover(coordinateSpace: CoordinateSpace.named(space)) { phase in
                let point: CGPoint? = if case .active(let p) = phase { p } else { nil }
                if gaze.pointer != point { gaze.pointer = point }
            }
    }
}

/// The folder's back and its tab, on the icon's 1024-point grid: the tab on the left with a
/// slanted edge, the back panel behind the front one.
private struct FolderBack: Shape {
    func path(in rect: CGRect) -> Path {
        let u = rect.width / 1024
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * u, y: rect.minY + y * u) }
        var path = Path()
        path.move(to: pt(152, 700))
        path.addLine(to: pt(152, 300))
        path.addQuadCurve(to: pt(208, 244), control: pt(152, 244))
        path.addLine(to: pt(400, 244))
        path.addQuadCurve(to: pt(436, 260), control: pt(424, 244))
        path.addLine(to: pt(488, 318))
        path.addLine(to: pt(816, 318))
        path.addQuadCurve(to: pt(872, 374), control: pt(872, 318))
        path.addLine(to: pt(872, 700))
        path.closeSubpath()
        return path
    }
}

// The character's own colours (Documentation/BRAND.md): the icon's lavenders, a step deeper,
// because the folder sits on a white window here, not on the icon's violet.
extension Color {
    static let folderBackTop = Color(red: 0.663, green: 0.639, blue: 1)       // #A9A3FF
    static let folderBackBottom = Color(red: 0.553, green: 0.525, blue: 0.98) // #8D86FA
    static let folderFrontTop = Color(red: 0.894, green: 0.882, blue: 1)      // #E4E1FF
    static let folderFrontBottom = Color(red: 0.765, green: 0.745, blue: 1)   // #C3BEFF
    static let buddyEye = Color(red: 0.067, green: 0.067, blue: 0.067)
    static let buddyShadow = Color.black.opacity(0.18)
    static let tuckedBlue = Color(red: 0.239, green: 0.545, blue: 1)
    static let tuckedPink = Color(red: 1, green: 0.31, blue: 0.545)
    static let tuckedYellow = Color(red: 1, green: 0.788, blue: 0.2)
    // The same three as solid icon tiles, deepened so a white symbol on them reaches 3:1
    // (blue 3.9:1, pink 3.7:1); the yellow carries Buddy's black eye colour instead (12:1).
    static let iconBlue = Color(red: 0.184, green: 0.486, blue: 0.965)
    static let iconPink = Color(red: 0.941, green: 0.247, blue: 0.494)
    static let iconYellow = tuckedYellow
}
