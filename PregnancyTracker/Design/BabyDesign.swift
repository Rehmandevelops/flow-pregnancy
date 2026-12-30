import SwiftUI

// MARK: - The growing baby
//
// Original, code-drawn baby as a clean silhouette with depth: one
// smooth curled form, soft skin gradient lit from one side, a quiet
// closed eye and cheek, small hand and foot hints, and a thin cord.
// Deliberately stylised rather than detailed — code-drawn detail reads
// stiff, so the quality here is in the silhouette, light and calm.
// Not copied from any app's 3D model, no generated imagery, no emoji,
// no medical claim. Grows with approximate length; proportions ease
// by stage. Drag to turn, tap for a gentle pulse. Reduce Motion gets
// a still figure; pauses when inactive or in Low Power Mode.
// All drawing stays inside a reserved square zone (see SeaSceneView),
// so the figure can never reach surrounding text.

struct GrowingBabyView: View {
    let week: Int
    let lengthCm: Double
    let accessibilityLabelText: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @State private var turnDegrees: Double = 0
    @State private var dragStartDegrees: Double = 0
    @State private var pulseStart: Date?

    private var paused: Bool {
        reduceMotion || scenePhase != .active
            || ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: paused)) { timeline in
            Canvas { context, size in
                draw(context: context, size: size, date: timeline.date)
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 6)
                .onChanged { value in
                    let turned = dragStartDegrees + Double(value.translation.width) * 0.3
                    turnDegrees = min(32, max(-32, turned))
                }
                .onEnded { _ in
                    dragStartDegrees = turnDegrees
                    pulseStart = Date()
                }
        )
        .onTapGesture { pulseStart = Date() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabelText)
        .accessibilityHint("Drag sideways to turn the baby. Double tap for a gentle movement.")
        .accessibilityAction { pulseStart = Date() }
    }

    // MARK: Drawing — coordinates live in a 200x200 box, figure
    // inside -82...82, so nothing can spill outside the reserved zone.

    private func draw(context: GraphicsContext, size: CGSize, date: Date) {
        let isDark = colorScheme == .dark
        let t = reduceMotion ? 14.0 : date.timeIntervalSinceReferenceDate
        let stageT = Double(PregnancyLogic.clampedWeek(week) - 4) / 36
        let scale = PregnancyLogic.babyScaleFraction(lengthCm: lengthCm)

        let breathe = reduceMotion ? 0 : sin(t * 1.2) * 2.5
        var pulse = 0.0
        if let pulseStart, !reduceMotion {
            let age = date.timeIntervalSince(pulseStart)
            if age >= 0, age < 1.1 { pulse = sin(age / 1.1 * .pi) }
        }

        let unit = min(size.width, size.height) / 200
        var ctx = context
        ctx.translateBy(x: size.width / 2, y: size.height / 2 + CGFloat(breathe))
        let s = unit * CGFloat(scale) * CGFloat(1 + pulse * 0.025)
        ctx.scaleBy(x: s, y: s)

        // Gentle turn: slight squash and light shift, never a flip.
        let turn = turnDegrees * .pi / 180
        let lightX = CGFloat(sin(turn)) * 20
        ctx.scaleBy(x: CGFloat(0.72 + 0.28 * cos(turn)), y: 1)

        drawGlow(ctx: ctx, isDark: isDark, pulse: pulse)
        drawCord(ctx: ctx, stageT: stageT)
        drawFigure(ctx: ctx, stageT: stageT, lightX: lightX,
                   isDark: isDark, pulse: pulse)
    }

    /// One soft pool of light. Nothing else competes with the figure.
    private func drawGlow(ctx: GraphicsContext, isDark: Bool, pulse: Double) {
        let r: CGFloat = 84 + CGFloat(pulse) * 6
        ctx.fill(
            Path(ellipseIn: CGRect(x: -r, y: -r, width: r * 2, height: r * 2)),
            with: .radialGradient(
                Gradient(colors: [
                    (isDark ? SeaPalette.biolume : SeaPalette.dawnGold)
                        .opacity(isDark ? 0.22 : 0.26),
                    SeaPalette.pearl.opacity(0),
                ]),
                center: .zero, startRadius: 0, endRadius: r
            )
        )
        ctx.fill(
            Path(ellipseIn: CGRect(x: -46, y: 62, width: 92, height: 16)),
            with: .radialGradient(
                Gradient(colors: [SeaPalette.night.opacity(0.26),
                                  SeaPalette.night.opacity(0)]),
                center: CGPoint(x: 0, y: 70), startRadius: 0, endRadius: 46
            )
        )
    }

    private func drawCord(ctx: GraphicsContext, stageT: Double) {
        var cord = Path()
        cord.move(to: CGPoint(x: 2, y: 30))
        cord.addCurve(to: CGPoint(x: -54, y: 66),
                      control1: CGPoint(x: -14, y: 54),
                      control2: CGPoint(x: -36, y: 44))
        ctx.stroke(cord,
                   with: .color(SeaPalette.foam.opacity(0.42 - stageT * 0.16)),
                   style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
    }

    /// The figure: head and curled body as merged smooth forms sharing
    /// one gradient, so it reads as a single sleeping silhouette with
    /// depth — no blanket, folds, ear or mouth clutter.
    private func drawFigure(ctx: GraphicsContext, stageT: Double,
                            lightX: CGFloat, isDark: Bool, pulse: Double) {
        let headR = CGFloat(37 - stageT * 8)          // proportion eases
        let head = CGPoint(x: -30 + lightX * 0.15, y: -38)
        let kick = CGFloat(pulse) * 5

        // Body: one curled bean form.
        var body = Path()
        body.move(to: CGPoint(x: -38, y: -18))
        body.addCurve(to: CGPoint(x: 44, y: 6),
                      control1: CGPoint(x: -6, y: -34),
                      control2: CGPoint(x: 34, y: -26))
        body.addCurve(to: CGPoint(x: 30, y: 56),
                      control1: CGPoint(x: 56, y: 26),
                      control2: CGPoint(x: 48, y: 48))
        body.addCurve(to: CGPoint(x: -34, y: 52),
                      control1: CGPoint(x: 4, y: 68),
                      control2: CGPoint(x: -24, y: 64))
        body.addCurve(to: CGPoint(x: -38, y: -18),
                      control1: CGPoint(x: -52, y: 30),
                      control2: CGPoint(x: -52, y: 2))
        fillForm(ctx: ctx, path: body, lightX: lightX, isDark: isDark)

        // Head, same light, overlapping the body so forms merge.
        fillForm(ctx: ctx,
                 path: Path(ellipseIn: CGRect(x: head.x - headR, y: head.y - headR,
                                              width: headR * 2, height: headR * 2)),
                 lightX: lightX, isDark: isDark)

        // Tucked leg and foot: soft darker forms, hinted not detailed.
        limb(ctx: ctx, from: CGPoint(x: 8, y: 40),
             to: CGPoint(x: 46 + kick, y: 48), width: 17, isDark: isDark)
        fillForm(ctx: ctx,
                 path: Path(ellipseIn: CGRect(x: 42 + kick, y: 40, width: 22, height: 14)),
                 lightX: lightX, isDark: isDark)

        // Arm resting toward the cheek, small hand.
        limb(ctx: ctx, from: CGPoint(x: -2, y: 14),
             to: CGPoint(x: -30, y: -12), width: 14, isDark: isDark)
        fillForm(ctx: ctx,
                 path: Path(ellipseIn: CGRect(x: -40, y: -22, width: 17, height: 15)),
                 lightX: lightX, isDark: isDark)

        // Face: only a closed eye and a dawn cheek. Quiet.
        let faceShift = lightX * 0.4
        var eye = Path()
        eye.addArc(center: CGPoint(x: head.x - headR * 0.28 + faceShift,
                                   y: head.y + 3),
                   radius: 7.5, startAngle: .degrees(20),
                   endAngle: .degrees(160), clockwise: false)
        ctx.stroke(eye,
                   with: .color(SeaPalette.deepTeal.opacity(0.65)),
                   style: StrokeStyle(lineWidth: 2.4, lineCap: .round))

        let cheek = CGPoint(x: head.x - headR * 0.40 + faceShift,
                            y: head.y + headR * 0.36)
        ctx.fill(
            Path(ellipseIn: CGRect(x: cheek.x - 10, y: cheek.y - 6,
                                   width: 20, height: 12)),
            with: .radialGradient(
                Gradient(colors: [SeaPalette.dawnGold.opacity(0.38),
                                  SeaPalette.dawnGold.opacity(0)]),
                center: cheek, startRadius: 0, endRadius: 10
            )
        )
    }

    /// A limb as one thick rounded curve in slightly deeper skin tone.
    private func limb(ctx: GraphicsContext, from: CGPoint, to: CGPoint,
                      width: CGFloat, isDark: Bool) {
        var path = Path()
        path.move(to: from)
        path.addQuadCurve(to: to,
                          control: CGPoint(x: (from.x + to.x) / 2,
                                           y: min(from.y, to.y) - 10))
        ctx.stroke(path,
                   with: .color(skinMid(isDark: isDark)),
                   style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    private func skinMid(isDark: Bool) -> Color {
        isDark ? Color(red: 0.84, green: 0.60, blue: 0.48)
               : Color(red: 0.95, green: 0.74, blue: 0.59)
    }

    /// Shared skin shading: light from upper-left (shifting with the
    /// turn), soft falloff to a sea-tinted shadow, one rim-light edge,
    /// one specular hint. Same gradient on every form = one figure.
    private func fillForm(ctx: GraphicsContext, path: Path,
                          lightX: CGFloat, isDark: Bool) {
        let bounds = path.boundingRect
        let light = CGPoint(x: bounds.midX - bounds.width * 0.24 + lightX * 0.5,
                            y: bounds.midY - bounds.height * 0.32)
        ctx.fill(
            path,
            with: .radialGradient(
                Gradient(colors: [
                    Color(red: 1.00, green: 0.94, blue: 0.86),
                    Color(red: 0.98, green: 0.83, blue: 0.69),
                    skinMid(isDark: isDark),
                    SeaPalette.deepTeal.opacity(isDark ? 0.50 : 0.34),
                ]),
                center: light, startRadius: 0,
                endRadius: max(bounds.width, bounds.height) * 0.9
            )
        )
        ctx.stroke(
            path,
            with: .linearGradient(
                Gradient(colors: [
                    (isDark ? SeaPalette.biolume : SeaPalette.foam).opacity(0.55),
                    SeaPalette.foam.opacity(0),
                ]),
                startPoint: CGPoint(x: bounds.minX + lightX, y: bounds.minY),
                endPoint: CGPoint(x: bounds.maxX, y: bounds.maxY)
            ),
            style: StrokeStyle(lineWidth: 1.4)
        )
    }
}
