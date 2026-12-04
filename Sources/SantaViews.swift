import SwiftUI

/// Santa mode replacement for the black hole: a glass of milk with a candy cane straw and a cookie on the rim.
struct MilkGlassView: View {
    var diameter: CGFloat
    var intensity: Double

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Palette.ember.opacity(0.45 * intensity), .clear],
                                         center: .center, startRadius: diameter * 0.15, endRadius: diameter * 0.7))
                    .frame(width: diameter * 1.5, height: diameter * 1.5)
                Canvas { ctx, size in
                    let scale = size.height / 92
                    ctx.translateBy(x: (size.width - 64 * scale) / 2, y: 0)
                    ctx.scaleBy(x: scale, y: scale)
                    ctx.translateBy(x: 0, y: 14)
                    Art.glass(ctx)
                }
                .frame(width: diameter, height: diameter)
                .rotationEffect(.degrees(3 * intensity * sin(t * 4.5)), anchor: .bottom)
            }
            .frame(width: diameter, height: diameter)
        }
        .allowsHitTesting(false)
    }
}

struct CookieView: View {
    var size: CGFloat
    var bitten = false

    var body: some View {
        Canvas { ctx, size in
            Art.cookie(ctx, center: CGPoint(x: size.width / 2, y: size.height / 2), radius: size.width * 0.45, bitten: bitten)
        }
        .frame(width: size, height: size)
        .allowsHitTesting(false)
    }
}

struct SantaView: View {
    enum Pose { case head, wave, eager, nibble }

    var pose: Pose
    var height: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let scale = size.height / viewBox.height
                ctx.scaleBy(x: scale, y: scale)
                ctx.translateBy(x: -viewBox.minX, y: -viewBox.minY)
                Art.santa(ctx, pose: pose, time: t)
            }
        }
        .frame(width: height * viewBox.width / viewBox.height, height: height)
        .allowsHitTesting(false)
    }

    private var viewBox: CGRect {
        pose == .head ? CGRect(x: -2, y: 2, width: 106, height: 100) : CGRect(x: -6, y: 0, width: 118, height: 151)
    }
}

/// Christmas lights hanging along the notch's sides and bottom edge, in place of the energy rim.
struct LightString: View {
    var radius: CGFloat
    var intensity: Double

    private static let margin: CGFloat = 14
    static let colors = [Color(hex: 0xFF4D4D), Color(hex: 0x3DDC84), Color(hex: 0xFFC93C), Color(hex: 0x4DA3FF)]

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let m = Self.margin
                let notch = CGRect(x: m, y: 0, width: size.width - 2 * m, height: size.height - m)
                let (wire, bulbs) = layout(in: notch)
                ctx.stroke(wire, with: .color(Color(hex: 0x1F3B2A)), lineWidth: 1.5)
                for (index, bulb) in bulbs.enumerated() {
                    let glow = 0.8 + 0.2 * sin(t * 1.4 + Double(index) * 1.7)
                    draw(ctx, at: bulb.point, angle: bulb.angle, color: Self.colors[index % Self.colors.count], glow: glow)
                }
            }
            .padding(.horizontal, -Self.margin)
            .padding(.bottom, -Self.margin)
        }
        .opacity(0.6 + 0.4 * intensity)
        .allowsHitTesting(false)
    }

    private func layout(in rect: CGRect) -> (Path, [(point: CGPoint, angle: Angle)]) {
        let ear = NotchState.ear
        let left = rect.minX + ear, right = rect.maxX - ear
        let r = min(radius, rect.height - ear)
        let count = max(2, Int((right - left - 2 * r) / 24) + 1)
        let step = (right - left - 2 * r) / CGFloat(count - 1)
        let bottom = (0..<count).map { CGPoint(x: left + r + CGFloat($0) * step, y: rect.maxY) }
        let sides = rect.height > 60 ? [0.35, 0.7].map { rect.minY + rect.height * $0 } : []

        var wire = Path()
        wire.move(to: CGPoint(x: left, y: rect.minY + ear))
        wire.addLine(to: CGPoint(x: left, y: rect.maxY - r))
        wire.addQuadCurve(to: bottom[0], control: CGPoint(x: left, y: rect.maxY))
        for (a, b) in zip(bottom, bottom.dropFirst()) {
            wire.addQuadCurve(to: b, control: CGPoint(x: (a.x + b.x) / 2, y: rect.maxY + 6))
        }
        wire.addQuadCurve(to: CGPoint(x: right, y: rect.maxY - r), control: CGPoint(x: right, y: rect.maxY))
        wire.addLine(to: CGPoint(x: right, y: rect.minY + ear))

        var bulbs = sides.map { (point: CGPoint(x: left, y: $0), angle: Angle.degrees(90)) }
        bulbs += bottom.enumerated().map { (point: $1, angle: Angle.degrees($0.isMultiple(of: 2) ? -10 : 10)) }
        bulbs += sides.reversed().map { (point: CGPoint(x: right, y: $0), angle: Angle.degrees(-90)) }
        return (wire, bulbs)
    }

    private func draw(_ context: GraphicsContext, at point: CGPoint, angle: Angle, color: Color, glow: Double) {
        var ctx = context
        ctx.translateBy(x: point.x, y: point.y)
        ctx.rotate(by: angle)
        var halo = ctx
        halo.addFilter(.blur(radius: 5))
        halo.fill(Path(ellipseIn: CGRect(x: -7, y: -1, width: 14, height: 16)), with: .color(color.opacity(0.7 * glow)))
        ctx.fill(Path(roundedRect: CGRect(x: -2, y: -1, width: 4, height: 4), cornerRadius: 1), with: .color(Color(hex: 0x1F3B2A)))
        ctx.opacity = 0.5 + 0.5 * glow
        ctx.fill(Path(ellipseIn: CGRect(x: -3.5, y: 2, width: 7, height: 10)), with: .color(color))
        ctx.fill(Path(ellipseIn: CGRect(x: -1.8, y: 5.5, width: 2.2, height: 2.6)), with: .color(.white.opacity(0.75)))
    }
}

/// Hand-drawn vector art. Coordinates match the SVG drafts in the design proposal.
private enum Art {
    static let red = Color(hex: 0xD93A3A)
    static let redDark = Color(hex: 0xB02D35)
    static let redLight = Color(hex: 0xF2716A)
    static let fur = Color(hex: 0xFFFDF8)
    static let furShade = Color(hex: 0xE6DDD2)
    static let skin = Color(hex: 0xFFD7C0)
    static let cheek = Color(hex: 0xFF8B8B)
    static let nose = Color(hex: 0xF29C88)
    static let ink = Color(hex: 0x2B1E1E)
    static let pine = Color(hex: 0x2F7D5B)
    static let pineDark = Color(hex: 0x225C43)
    static let gold = Color(hex: 0xF5B942)
    static let boot = Color(hex: 0x2B2324)
    static let crumb = Color(hex: 0xC27B3C)
    static let glassLine = Color(hex: 0xE1EEFF, opacity: 0.75)

    static let mirror = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 100, ty: 0)

    // MARK: Cookie

    static func cookie(_ context: GraphicsContext, center: CGPoint, radius: CGFloat, rotation: Angle = .zero, bitten: Bool) {
        var ctx = context
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: rotation)
        ctx.scaleBy(x: radius / 17, y: radius / 17)
        ctx.translateBy(x: -20, y: -20)
        ctx.drawLayer { layer in
            layer.fill(circle(20, 21, 17), with: .color(Color(hex: 0xB36A2E)))
            layer.fill(circle(20, 19.6, 16.3), with: .color(Color(hex: 0xDE9C53)))
            let shine = ellipse(14, 13, 7.5, 4.2).applying(turn(-28, around: CGPoint(x: 14, y: 13)))
            layer.fill(shine, with: .color(Color(hex: 0xEEBB78, opacity: 0.8)))
            for (x, y, rx, ry) in [(13.0, 18.3, 2.3, 2.0), (24.3, 12.0, 1.9, 1.7), (27.2, 24.8, 2.3, 2.0),
                                   (15.9, 28.3, 1.7, 1.5), (20.4, 19.9, 1.25, 1.1)] {
                layer.fill(ellipse(x, y, rx, ry), with: .color(Color(hex: 0x5A3220)))
            }
            for (x, y) in [(30.0, 16.0), (9.0, 24.0), (22.0, 31.0)] {
                layer.fill(circle(x, y, 0.85), with: .color(crumb))
            }
            if bitten {
                layer.blendMode = .destinationOut
                layer.fill(circle(35.5, 6.5, 6.4), with: .color(.black))
                layer.fill(circle(39.5, 15, 5.2), with: .color(.black))
                layer.fill(circle(28.5, 1.8, 5.2), with: .color(.black))
            }
        }
    }

    // MARK: Glass (viewBox 0 -14 64 92)

    static func glass(_ ctx: GraphicsContext) {
        let glass = Path { p in
            p.move(to: CGPoint(x: 9.5, y: 8))
            p.addLine(to: CGPoint(x: 54.5, y: 8))
            p.addLine(to: CGPoint(x: 49.8, y: 69))
            p.addQuadCurve(to: CGPoint(x: 45, y: 73), control: CGPoint(x: 49.3, y: 73))
            p.addLine(to: CGPoint(x: 19, y: 73))
            p.addQuadCurve(to: CGPoint(x: 14.2, y: 69), control: CGPoint(x: 14.7, y: 73))
            p.closeSubpath()
        }
        ctx.fill(glass, with: .color(Color(hex: 0xBED7F5, opacity: 0.1)))

        let straw = Path { p in
            p.move(to: CGPoint(x: 27, y: 64))
            p.addLine(to: CGPoint(x: 19, y: -6))
            p.addQuadCurve(to: CGPoint(x: 14.5, y: -10.5), control: CGPoint(x: 18.4, y: -10))
        }
        ctx.stroke(straw, with: .color(.white), style: StrokeStyle(lineWidth: 4.4, lineCap: .round))
        ctx.stroke(straw, with: .color(red), style: StrokeStyle(lineWidth: 4.4, dash: [3.4, 3.4]))

        var milk = ctx
        milk.clip(to: glass)
        let surface: CGFloat = 32.3
        let shade = Gradient(stops: [.init(color: Color(hex: 0xE6E1D8), location: 0),
                                     .init(color: .white, location: 0.35),
                                     .init(color: Color(hex: 0xE9E4DB), location: 1)])
        milk.fill(Path(CGRect(x: 0, y: surface, width: 64, height: 80)),
                  with: .linearGradient(shade, startPoint: .zero, endPoint: CGPoint(x: 64, y: 0)))
        milk.fill(ellipse(32, surface, 23, 2.6), with: .color(.white))

        ctx.stroke(glass, with: .color(glassLine), style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))
        ctx.stroke(ellipse(32, 8, 22.5, 2.4), with: .color(glassLine), lineWidth: 1.6)
        ctx.stroke(line(15.6, 15, 18.6, 64), with: .color(.white.opacity(0.35)), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        ctx.stroke(line(47, 15, 46.2, 26), with: .color(.white.opacity(0.25)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        cookie(ctx, center: CGPoint(x: 53, y: 2), radius: 9.5, rotation: .degrees(18), bitten: true)
    }

    // MARK: Santa (viewBox -6 0 118 151, head only -2 2 106 100)

    static func santa(_ ctx: GraphicsContext, pose: SantaView.Pose, time t: Double) {
        let blink = blinkScale(t)
        switch pose {
        case .head:
            head(ctx, blink: blink, eager: false, joy: false)
        case .wave:
            body(ctx)
            arm(ctx, left: true)
            var waving = ctx
            let angle = -16 * (0.5 - 0.5 * cos(t * 2 * .pi / 1.6))
            waving.concatenate(turn(angle, around: CGPoint(x: 71, y: 94)))
            waving.stroke(curve(70, 95, 82, 89, 88, 77), with: .color(red), style: StrokeStyle(lineWidth: 12, lineCap: .round))
            mitten(waving, 89.5, 72, thumb: -5.5)
            head(ctx, blink: blink, eager: false, joy: true)
        case .eager:
            body(ctx)
            arm(ctx, left: true)
            arm(ctx, left: false)
            head(ctx, blink: blink, eager: true, joy: false)
        case .nibble:
            body(ctx)
            arm(ctx, left: false)
            head(ctx, blink: blink, eager: false, joy: false)
            cookieArm(ctx, time: t)
        }
    }

    private static func body(_ ctx: GraphicsContext) {
        let coat = Path { p in
            p.move(to: CGPoint(x: 27, y: 86))
            p.addCurve(to: CGPoint(x: 23, y: 138), control1: CGPoint(x: 20, y: 102), control2: CGPoint(x: 19, y: 122))
            p.addQuadCurve(to: CGPoint(x: 77, y: 138), control: CGPoint(x: 50, y: 146))
            p.addCurve(to: CGPoint(x: 73, y: 86), control1: CGPoint(x: 81, y: 122), control2: CGPoint(x: 80, y: 102))
            p.closeSubpath()
        }
        ctx.fill(coat, with: .color(red))
        let coatShade = Path { p in
            p.move(to: CGPoint(x: 62, y: 88))
            p.addCurve(to: CGPoint(x: 71, y: 140), control1: CGPoint(x: 71, y: 101), control2: CGPoint(x: 74, y: 120))
            p.addQuadCurve(to: CGPoint(x: 77, y: 138), control: CGPoint(x: 74.5, y: 139.5))
            p.addCurve(to: CGPoint(x: 73, y: 86), control1: CGPoint(x: 81, y: 122), control2: CGPoint(x: 80, y: 102))
            p.closeSubpath()
        }
        ctx.fill(coatShade, with: .color(redDark.opacity(0.65)))
        furFill(ctx, CGRect(x: 45.5, y: 92, width: 9, height: 44), radius: 0)
        ctx.fill(Path(roundedRect: CGRect(x: 21, y: 114, width: 58, height: 9.5), cornerRadius: 2), with: .color(boot))
        ctx.stroke(Path(roundedRect: CGRect(x: 42.5, y: 111.8, width: 15, height: 13.9), cornerRadius: 2.6),
                   with: .color(gold), lineWidth: 3)
        furFill(ctx, CGRect(x: 20, y: 132, width: 60, height: 10.5), radius: 5.25)
        ctx.fill(ellipse(37, 145, 10, 5), with: .color(boot))
        ctx.fill(ellipse(63, 145, 10, 5), with: .color(boot))
    }

    private static func arm(_ ctx: GraphicsContext, left: Bool) {
        let sleeve = left ? curve(30, 95, 22, 104, 20, 113) : curve(70, 95, 78, 104, 80, 113)
        ctx.stroke(sleeve, with: .color(red), style: StrokeStyle(lineWidth: 12, lineCap: .round))
        mitten(ctx, left ? 19.5 : 80.5, 117, thumb: left ? 5 : -5)
    }

    private static func cookieArm(_ ctx: GraphicsContext, time t: Double) {
        let phase = (t.truncatingRemainder(dividingBy: 2.6)) / 2.6
        let reach = smooth(phase < 0.5 ? 0 : phase < 0.62 ? (phase - 0.5) / 0.12 : phase < 0.78 ? 1 : 1 - (phase - 0.78) / 0.22)
        var arm = ctx
        arm.translateBy(x: 3 * reach, y: -2 * reach)
        arm.concatenate(turn(9 * reach, around: CGPoint(x: 30, y: 95)))
        arm.stroke(curve(30, 96, 19, 94, 24, 84), with: .color(red), style: StrokeStyle(lineWidth: 12, lineCap: .round))
        cookie(arm, center: CGPoint(x: 34, y: 75), radius: 9.5, rotation: .degrees(-10), bitten: true)
        mitten(arm, 25.5, 81, thumb: 5.5)

        guard phase > 0.68 else { return }
        let fall = (phase - 0.68) / 0.32
        var crumbs = ctx
        crumbs.opacity = fall < 0.125 ? fall / 0.125 : 1 - (fall - 0.125) / 0.875
        for (x, y, r, drift) in [(40.0, 84.0, 1.3, -4.0), (43.0, 86.0, 1.0, 3.0), (38.0, 87.0, 1.1, -1.0)] {
            crumbs.fill(circle(x + drift * fall, y + 26 * fall, r), with: .color(crumb))
        }
    }

    private static func mitten(_ ctx: GraphicsContext, _ x: CGFloat, _ y: CGFloat, thumb: CGFloat) {
        ctx.fill(circle(x, y, 7.4), with: .color(pine))
        ctx.fill(circle(x + thumb, y - 2.5, 3.2), with: .color(pineDark))
    }

    private static func head(_ ctx: GraphicsContext, blink: CGFloat, eager: Bool, joy: Bool) {
        let hat = Path { p in
            p.move(to: CGPoint(x: 20, y: 42))
            p.addCurve(to: CGPoint(x: 62, y: 8), control1: CGPoint(x: 19, y: 18), control2: CGPoint(x: 40, y: 5))
            p.addCurve(to: CGPoint(x: 95, y: 39), control1: CGPoint(x: 80, y: 11), control2: CGPoint(x: 92, y: 23))
            p.addCurve(to: CGPoint(x: 81, y: 41), control1: CGPoint(x: 90, y: 35.5), control2: CGPoint(x: 84.5, y: 36))
            p.closeSubpath()
        }
        ctx.fill(hat, with: .color(red))
        let hatShade = Path { p in
            p.move(to: CGPoint(x: 62, y: 8))
            p.addCurve(to: CGPoint(x: 95, y: 39), control1: CGPoint(x: 80, y: 11), control2: CGPoint(x: 92, y: 23))
            p.addCurve(to: CGPoint(x: 81, y: 41), control1: CGPoint(x: 90, y: 35.5), control2: CGPoint(x: 84.5, y: 36))
            p.addCurve(to: CGPoint(x: 62, y: 8), control1: CGPoint(x: 79, y: 28), control2: CGPoint(x: 72, y: 16))
            p.closeSubpath()
        }
        ctx.fill(hatShade, with: .color(redDark))
        let hatShine = Path { p in
            p.move(to: CGPoint(x: 31, y: 30))
            p.addCurve(to: CGPoint(x: 52, y: 13), control1: CGPoint(x: 34, y: 21), control2: CGPoint(x: 42, y: 15))
        }
        ctx.stroke(hatShine, with: .color(redLight.opacity(0.85)), style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
        ctx.fill(circle(93.5, 41, 8.6), with: .radialGradient(Gradient(colors: [.white, Color(hex: 0xE4DACF)]),
                                                              center: CGPoint(x: 90.5, y: 38), startRadius: 0, endRadius: 11))

        ctx.fill(ellipse(50, 62, 25, 21), with: .color(skin))
        ctx.fill(ellipse(34.8, 66.6, 5.2, 3.3), with: .color(cheek.opacity(0.6)))
        ctx.fill(ellipse(65.2, 66.6, 5.2, 3.3), with: .color(cheek.opacity(0.6)))

        if joy {
            let eye = Path { p in
                p.move(to: CGPoint(x: 37.6, y: 62))
                p.addQuadCurve(to: CGPoint(x: 44.4, y: 62), control: CGPoint(x: 41, y: 57.4))
            }
            for path in [eye, eye.applying(mirror)] {
                ctx.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }
        } else {
            for x in [41.0, 59.0] {
                ctx.fill(ellipse(x, 60.5, 2.9, 3.7 * blink), with: .color(ink))
                if blink > 0.6 { ctx.fill(circle(x + 1.1, 59.1, 1.15), with: .color(.white)) }
            }
        }

        let brow = Path { p in
            p.move(to: CGPoint(x: 36.6, y: 54.8))
            p.addQuadCurve(to: CGPoint(x: 45.4, y: 54.8), control: CGPoint(x: 41, y: 51.8))
        }
        for path in [brow, brow.applying(mirror)] {
            ctx.stroke(path, with: .color(fur), style: StrokeStyle(lineWidth: 2.9, lineCap: .round))
        }

        var beard = Path()
        for (x, y, r) in [(26.0, 57.5, 6.5), (25.5, 67.0, 8.0), (29.0, 77.0, 9.0), (36.5, 85.0, 9.5), (50.0, 89.0, 10.5),
                          (63.5, 85.0, 9.5), (71.0, 77.0, 9.0), (74.5, 67.0, 8.0), (74.0, 57.5, 6.5)] {
            beard.addPath(circle(x, y, r))
        }
        beard.addPath(ellipse(50, 79, 18, 10))
        ctx.fill(beard, with: .color(fur))
        ctx.stroke(curve(37, 92.5, 50, 99.5, 63, 92.5), with: .color(furShade), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))

        if eager {
            ctx.fill(ellipse(50, 81.6, 3.7, 4.4), with: .color(Color(hex: 0x8E2F3A)))
            ctx.fill(ellipse(50, 84, 2.4, 1.6), with: .color(Color(hex: 0xE46F7A)))
        } else {
            let smile = Path { p in
                p.move(to: CGPoint(x: 45.3, y: 79.4))
                p.addQuadCurve(to: CGPoint(x: 54.7, y: 79.4), control: CGPoint(x: 50, y: 85.4))
                p.addQuadCurve(to: CGPoint(x: 45.3, y: 79.4), control: CGPoint(x: 50, y: 81.6))
            }
            ctx.fill(smile, with: .color(Color(hex: 0xB8414A)))
        }

        let mustache = Path { p in
            p.move(to: CGPoint(x: 50, y: 72.5))
            p.addCurve(to: CGPoint(x: 33.5, y: 73.6), control1: CGPoint(x: 46.5, y: 68.5), control2: CGPoint(x: 38.5, y: 68))
            p.addCurve(to: CGPoint(x: 50, y: 75.5), control1: CGPoint(x: 36, y: 77.6), control2: CGPoint(x: 45, y: 78.6))
            p.closeSubpath()
        }
        for path in [mustache, mustache.applying(mirror)] {
            ctx.fill(path, with: .color(fur))
            ctx.stroke(path, with: .color(furShade), style: StrokeStyle(lineWidth: 0.8, lineJoin: .round))
        }
        ctx.fill(circle(50, 69.6, 4.7), with: .color(nose))
        ctx.fill(circle(48.4, 68, 1.4), with: .color(.white.opacity(0.75)))
        furFill(ctx, CGRect(x: 14, y: 36, width: 72, height: 15.5), radius: 7.75)
    }

    // MARK: Helpers

    private static func blinkScale(_ t: Double) -> CGFloat {
        let phase = t.truncatingRemainder(dividingBy: 4.5) / 4.5
        if phase < 0.93 { return 1 }
        if phase < 0.955 { return 1 - 0.9 * (phase - 0.93) / 0.025 }
        return 0.1 + 0.9 * (phase - 0.955) / 0.045
    }

    private static func smooth(_ x: Double) -> Double { x * x * (3 - 2 * x) }

    private static func furFill(_ ctx: GraphicsContext, _ rect: CGRect, radius: CGFloat) {
        ctx.fill(Path(roundedRect: rect, cornerRadius: radius),
                 with: .linearGradient(Gradient(colors: [.white, furShade]),
                                       startPoint: CGPoint(x: 0, y: rect.minY), endPoint: CGPoint(x: 0, y: rect.maxY)))
    }

    private static func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
    }

    private static func ellipse(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2))
    }

    private static func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) -> Path {
        Path { p in
            p.move(to: CGPoint(x: x1, y: y1))
            p.addLine(to: CGPoint(x: x2, y: y2))
        }
    }

    private static func curve(_ x1: CGFloat, _ y1: CGFloat, _ cx: CGFloat, _ cy: CGFloat, _ x2: CGFloat, _ y2: CGFloat) -> Path {
        Path { p in
            p.move(to: CGPoint(x: x1, y: y1))
            p.addQuadCurve(to: CGPoint(x: x2, y: y2), control: CGPoint(x: cx, y: cy))
        }
    }

    private static func turn(_ degrees: Double, around point: CGPoint) -> CGAffineTransform {
        CGAffineTransform(translationX: point.x, y: point.y)
            .rotated(by: degrees * .pi / 180)
            .translatedBy(x: -point.x, y: -point.y)
    }
}

private extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: opacity)
    }
}
