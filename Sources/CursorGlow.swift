import AppKit
import SwiftUI

/// Click-through glow that follows the cursor while a file is being dragged.
@MainActor
final class CursorGlow {
    private static let size: CGFloat = 180
    private let panel = NotchPanel()
    private let hostingView = NSHostingView(rootView: CursorGlowView(intensity: 0))

    init() {
        panel.ignoresMouseEvents = true
        hostingView.sizingOptions = []
        panel.contentView = hostingView
        panel.setContentSize(NSSize(width: Self.size, height: Self.size))
    }

    func show(at point: NSPoint, intensity: Double) {
        hostingView.rootView = CursorGlowView(intensity: intensity)
        panel.setFrameOrigin(NSPoint(x: point.x - Self.size / 2, y: point.y - Self.size / 2))
        if !panel.isVisible { panel.orderFrontRegardless() }
    }

    func hide() {
        panel.orderOut(nil)
    }
}

struct CursorGlowView: View {
    var intensity: Double

    var body: some View {
        if SantaMode.shared.isActive {
            TimelineView(.animation) { context in
                let phase = context.date.timeIntervalSinceReferenceDate / 1.6
                ZStack {
                    ForEach(LightString.colors.indices, id: \.self) { index in
                        glow(LightString.colors[index], LightString.colors[index])
                            .opacity(weight(of: index, at: phase))
                    }
                }
            }
        } else {
            glow(Palette.flare, Palette.ember)
        }
    }

    private func glow(_ inner: Color, _ outer: Color) -> some View {
        Circle()
            .fill(RadialGradient(colors: [inner.opacity(0.35 + 0.45 * intensity),
                                          outer.opacity(0.2 + 0.3 * intensity), .clear],
                                 center: .center, startRadius: 4, endRadius: 45 + 40 * intensity))
            .blur(radius: 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Crossfades through the light string colors: each one peaks in turn and the weights always sum to 1.
    private func weight(of index: Int, at phase: Double) -> Double {
        let count = Double(LightString.colors.count)
        let distance = abs(phase.truncatingRemainder(dividingBy: count) - Double(index))
        return max(0, 1 - min(distance, count - distance))
    }
}
