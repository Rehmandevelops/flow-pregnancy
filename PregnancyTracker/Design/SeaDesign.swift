import SwiftUI

// MARK: - Flow: the inner sea
//
// One idea for the whole app: a calm inner sea, and the baby is a pearl of
// light growing inside it. Today is the living sea, Journey is charting a
// course through three seas toward the shore, Log is the tide rising,
// Tools are shells and open water, names are pearls, and empty states are
// a quiet sea with a pearl waiting. Depth and light follow the trimester:
// shallow bright water first, then deeper teal, then deep water with dawn
// light gathering at the shore. Dark Mode is the deep night sea, lit by
// bioluminescence. All art is original and drawn in code (Canvas/Shapes):
// no emoji, no generated imagery, no flat gradient standing in for water —
// every surface is layered waves, caustics, bubbles, motes, and light rays.
// Motion pauses when the scene is inactive or Low Power Mode is on, and
// Reduce Motion gets a beautiful still sea.

// MARK: - Palette

enum SeaPalette {
    /// Deepest water. Scene depths, banner ground, primary button ground.
    static let deepTeal = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.03, green: 0.19, blue: 0.24, alpha: 1)
            : UIColor(red: 0.04, green: 0.25, blue: 0.30, alpha: 1)
    })
    /// Main sea colour; readable as a tint on light ground, lifted in dark.
    static let teal = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.25, green: 0.70, blue: 0.72, alpha: 1)
            : UIColor(red: 0.05, green: 0.45, blue: 0.50, alpha: 1)
    })
    /// Shallow bright water, first-sea light, caustic glow.
    static let lagoon = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.16, green: 0.52, blue: 0.54, alpha: 1)
            : UIColor(red: 0.36, green: 0.76, blue: 0.73, alpha: 1)
    })
    /// The pearl itself; text on deep water.
    static let pearl = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.96, green: 0.94, blue: 0.88, alpha: 1)
            : UIColor(red: 0.99, green: 0.97, blue: 0.91, alpha: 1)
    })
    /// Dawn at the shore; used rarely — current week, favourites, success.
    static let dawnGold = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.98, green: 0.77, blue: 0.40, alpha: 1)
            : UIColor(red: 0.85, green: 0.58, blue: 0.18, alpha: 1)
    })
    /// Text ink: near-black teal on light, pearl-white on dark.
    static let ink = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.93, green: 0.97, blue: 0.96, alpha: 1)
            : UIColor(red: 0.05, green: 0.15, blue: 0.18, alpha: 1)
    })
    /// Surface foam and quiet fills.
    static let foam = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.72, green: 0.89, blue: 0.89, alpha: 1)
            : UIColor(red: 0.93, green: 0.98, blue: 0.97, alpha: 1)
    })
    /// The shore and the sea floor.
    static let shoreSand = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.42, green: 0.36, blue: 0.25, alpha: 1)
            : UIColor(red: 0.93, green: 0.85, blue: 0.67, alpha: 1)
    })
    /// Night-sea ground.
    static let night = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.01, green: 0.05, blue: 0.10, alpha: 1)
            : UIColor(red: 0.03, green: 0.11, blue: 0.18, alpha: 1)
    })
    /// Bioluminescent light in dark water; pearl rim and motes.
    static let biolume = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.45, green: 1.00, blue: 0.90, alpha: 1)
            : UIColor(red: 0.20, green: 0.85, blue: 0.74, alpha: 1)
    })
}

// MARK: - Shared drawing helpers

/// One touch ripple: rings expand from the exact point the finger landed.
private struct SeaRipple: Identifiable {
    let id = UUID()
    let point: CGPoint
    let start: Date
}

private enum SeaArt {
    /// Deterministic 0...1 scatter so bubbles and motes hold still places.
    static func pseudo(_ i: Int, _ salt: Int) -> CGFloat {
        let value = sin(Double(i * 127 + salt * 311) * 12.9898) * 43758.5453
        return CGFloat(value - floor(value))
    }

    static func clamp01(_ value: Double) -> Double {
        min(1, max(0, value))
    }

    /// A filled wave band from `baseY` down to the bottom of `size`.
    static func waveBand(size: CGSize, baseY: CGFloat, amplitude: CGFloat,
                         phase: Double, wavelength: CGFloat = 140) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: size.height))
        let steps = 36
        for i in 0...steps {
            let x = size.width * CGFloat(i) / CGFloat(steps)
            let y = baseY + CGFloat(sin(Double(x / wavelength) * .pi * 2 + phase)) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.closeSubpath()
        return path
    }

    /// An open sine stroke — surface lines and caustic arcs.
    static func waveLine(width: CGFloat, baseY: CGFloat, amplitude: CGFloat,
                         phase: Double, wavelength: CGFloat = 120) -> Path {
        var path = Path()
        let steps = 36
        for i in 0...steps {
            let x = width * CGFloat(i) / CGFloat(steps)
            let y = baseY + CGFloat(sin(Double(x / wavelength) * .pi * 2 + phase)) * amplitude
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        return path
    }

    /// Layered water: depth gradient under wave bands, never one flat fill.
    /// `depth` 0...1 darkens and deepens; `isDark` is the night sea.
    static func drawWater(context: GraphicsContext, size: CGSize, t: Double,
                          depth: Double, isDark: Bool) {
        let top: Color
        let middle: Color
        let bottom: Color
        if isDark {
            top = SeaPalette.deepTeal
            middle = SeaPalette.night
            bottom = SeaPalette.night
        } else if depth < 0.4 {
            top = SeaPalette.foam
            middle = SeaPalette.lagoon
            bottom = SeaPalette.teal
        } else if depth < 0.75 {
            top = SeaPalette.lagoon
            middle = SeaPalette.teal
            bottom = SeaPalette.deepTeal
        } else {
            top = SeaPalette.teal
            middle = SeaPalette.deepTeal
            bottom = SeaPalette.night
        }
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .linearGradient(
                Gradient(colors: [top, middle, bottom]),
                startPoint: .zero,
                endPoint: CGPoint(x: 0, y: size.height)
            )
        )
        // Two slow translucent wave bands give the water body and parallax.
        context.fill(
            waveBand(size: size, baseY: size.height * 0.34, amplitude: 10,
                     phase: t * 0.35, wavelength: 190),
            with: .color(SeaPalette.lagoon.opacity(isDark ? 0.10 : 0.20))
        )
        context.fill(
            waveBand(size: size, baseY: size.height * 0.62, amplitude: 12,
                     phase: -t * 0.25 + 2.1, wavelength: 230),
            with: .color(SeaPalette.deepTeal.opacity(isDark ? 0.35 : 0.22))
        )
    }

    /// Bright surface: foam wave strokes and foam flecks at the top.
    static func drawSurface(context: GraphicsContext, size: CGSize, t: Double,
                            isDark: Bool) {
        for row in 0..<3 {
            let y = 10 + CGFloat(row) * 13
            context.stroke(
                waveLine(width: size.width, baseY: y,
                         amplitude: 3.5 - CGFloat(row) * 0.7,
                         phase: t * (0.7 - Double(row) * 0.15) + Double(row) * 1.7,
                         wavelength: 110 + CGFloat(row) * 30),
                with: .color(SeaPalette.foam.opacity(isDark ? 0.35 : 0.75 - Double(row) * 0.18)),
                style: StrokeStyle(lineWidth: 2 - CGFloat(row) * 0.4, lineCap: .round)
            )
        }
        for i in 0..<14 {
            let x = pseudo(i, 7) * size.width
            let drift = CGFloat(sin(t * 0.5 + Double(i))) * 4
            let y = 6 + pseudo(i, 8) * 26
            let r = 1.2 + pseudo(i, 9) * 2.2
            context.fill(
                Path(ellipseIn: CGRect(x: x + drift - r, y: y - r, width: r * 2, height: r * 2)),
                with: .color(SeaPalette.foam.opacity(isDark ? 0.30 : 0.55))
            )
        }
    }

    /// Slanted light rays from the surface, swaying slowly. `strength`
    /// follows the trimester: strongest in shallow water, a dawn shaft
    /// near the shore.
    static func drawRays(context: GraphicsContext, size: CGSize, t: Double,
                         strength: Double, isDark: Bool) {
        guard strength > 0.02 else { return }
        let colour = isDark ? SeaPalette.biolume : SeaPalette.dawnGold
        for i in 0..<5 {
            let topX = size.width * (0.12 + 0.19 * CGFloat(i))
                + CGFloat(sin(t * 0.22 + Double(i) * 1.3)) * 8
            let lean = size.width * 0.16
            let width = 16 + pseudo(i, 21) * 26
            var ray = Path()
            ray.move(to: CGPoint(x: topX, y: 0))
            ray.addLine(to: CGPoint(x: topX + width, y: 0))
            ray.addLine(to: CGPoint(x: topX + width + lean, y: size.height * 0.92))
            ray.addLine(to: CGPoint(x: topX + lean, y: size.height * 0.92))
            ray.closeSubpath()
            context.fill(ray, with: .linearGradient(
                Gradient(colors: [colour.opacity(0.20 * strength),
                                  colour.opacity(0)]),
                startPoint: CGPoint(x: topX, y: 0),
                endPoint: CGPoint(x: topX + lean, y: size.height * 0.92)
            ))
        }
    }

    /// Caustic light patterns: overlapping broken arcs drifting in phase.
    static func drawCaustics(context: GraphicsContext, size: CGSize, t: Double,
                             isDark: Bool, rows: Int = 4) {
        let colour = isDark ? SeaPalette.biolume : SeaPalette.foam
        for row in 0..<rows {
            let y = size.height * (0.30 + 0.17 * CGFloat(row))
            for segment in 0..<4 {
                let startX = size.width * (CGFloat(segment) * 0.27
                    + pseudo(row * 4 + segment, 31) * 0.08)
                let length = size.width * (0.13 + pseudo(segment, 32 + row) * 0.08)
                let phase = t * 0.45 + Double(row) * 1.9 + Double(segment) * 2.6
                var arc = Path()
                let steps = 12
                for i in 0...steps {
                    let x = startX + length * CGFloat(i) / CGFloat(steps)
                    let yy = y + CGFloat(sin(Double(i) / Double(steps) * .pi * 2 + phase)) * 4
                    if i == 0 { arc.move(to: CGPoint(x: x, y: yy)) }
                    else { arc.addLine(to: CGPoint(x: x, y: yy)) }
                }
                context.stroke(
                    arc,
                    with: .color(colour.opacity(isDark ? 0.16 : 0.30)),
                    style: StrokeStyle(lineWidth: 1.6, lineCap: .round)
                )
            }
        }
    }

    /// Bubbles rising and wobbling, each on its own slow cycle.
    static func drawBubbles(context: GraphicsContext, size: CGSize, t: Double,
                            count: Int = 16, isDark: Bool) {
        for i in 0..<count {
            let cycle = 9.0 + Double(pseudo(i, 41)) * 8.0
            let progress = (t / cycle + Double(pseudo(i, 42))).truncatingRemainder(dividingBy: 1)
            let x = pseudo(i, 43) * size.width
                + CGFloat(sin(t * 1.1 + Double(i) * 2.0)) * 5
            let y = size.height * CGFloat(1.02 - progress * 1.04)
            let r = 2 + pseudo(i, 44) * 5
            let fade = sin(progress * .pi)
            let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            context.stroke(
                Path(ellipseIn: rect),
                with: .color(SeaPalette.foam.opacity((isDark ? 0.45 : 0.65) * fade)),
                style: StrokeStyle(lineWidth: 1)
            )
            let glint = CGRect(x: x - r * 0.45, y: y - r * 0.55,
                               width: r * 0.5, height: r * 0.5)
            context.fill(
                Path(ellipseIn: glint),
                with: .color(SeaPalette.pearl.opacity(0.7 * fade))
            )
        }
    }

    /// Drifting motes; in dark water they glow as bioluminescence.
    static func drawMotes(context: GraphicsContext, size: CGSize, t: Double,
                          count: Int = 26, isDark: Bool) {
        for i in 0..<count {
            let baseX = pseudo(i, 51) * size.width
            let baseY = pseudo(i, 52) * size.height
            let x = baseX + CGFloat(sin(t * 0.30 + Double(i) * 1.7)) * 9
            let y = baseY + CGFloat(cos(t * 0.24 + Double(i) * 2.3)) * 7
            let twinkle = 0.55 + 0.45 * sin(t * 1.4 + Double(i) * 3.1)
            let r = (isDark ? 1.6 : 1.2) + pseudo(i, 53) * 1.8
            if isDark {
                let glow = CGRect(x: x - r * 3, y: y - r * 3, width: r * 6, height: r * 6)
                context.fill(Path(ellipseIn: glow), with: .radialGradient(
                    Gradient(colors: [SeaPalette.biolume.opacity(0.35 * twinkle),
                                      SeaPalette.biolume.opacity(0)]),
                    center: CGPoint(x: x, y: y), startRadius: 0, endRadius: r * 3
                ))
            }
            context.fill(
                Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                with: .color((isDark ? SeaPalette.biolume : SeaPalette.pearl)
                    .opacity((isDark ? 0.85 : 0.45) * twinkle))
            )
        }
    }

    /// Sandy floor with pebbles and swaying weed silhouettes at the edges.
    static func drawFloor(context: GraphicsContext, size: CGSize, t: Double,
                          isDark: Bool) {
        let floorY = size.height * 0.90
        context.fill(
            waveBand(size: size, baseY: floorY, amplitude: 6,
                     phase: 1.2, wavelength: 260),
            with: .color(SeaPalette.shoreSand.opacity(isDark ? 0.55 : 0.85))
        )
        for i in 0..<12 {
            let x = pseudo(i, 61) * size.width
            let y = floorY + 8 + pseudo(i, 62) * (size.height - floorY - 14)
            let w = 6 + pseudo(i, 63) * 14
            context.fill(
                Path(ellipseIn: CGRect(x: x - w / 2, y: y - w / 5, width: w, height: w / 2.5)),
                with: .color(SeaPalette.deepTeal.opacity(isDark ? 0.35 : 0.20))
            )
        }
        for side in 0..<2 {
            for blade in 0..<4 {
                let baseX = side == 0
                    ? 14 + CGFloat(blade) * 13
                    : size.width - 14 - CGFloat(blade) * 13
                let height = size.height * (0.20 + pseudo(blade, 64 + side) * 0.14)
                let sway = CGFloat(sin(t * 0.8 + Double(blade) * 1.4 + Double(side) * 2.0)) * 10
                var weed = Path()
                weed.move(to: CGPoint(x: baseX - 3.5, y: size.height))
                weed.addQuadCurve(
                    to: CGPoint(x: baseX + sway, y: size.height - height),
                    control: CGPoint(x: baseX - 6, y: size.height - height * 0.55)
                )
                weed.addQuadCurve(
                    to: CGPoint(x: baseX + 3.5, y: size.height),
                    control: CGPoint(x: baseX + 6 + sway * 0.4, y: size.height - height * 0.55)
                )
                weed.closeSubpath()
                context.fill(weed, with: .color(
                    (isDark ? SeaPalette.night : SeaPalette.deepTeal)
                        .opacity(isDark ? 0.75 : 0.45)
                ))
            }
        }
    }

    /// The pearl of light resting in an open shell: glow, shell fans with
    /// ridges, iridescent rim, offset highlight. `pulse` 0...1 swells it.
    static func drawPearl(context: GraphicsContext, centre: CGPoint,
                          diameter: CGFloat, t: Double, pulse: Double,
                          isDark: Bool, inShell: Bool = true) {
        let r = diameter / 2 * CGFloat(1 + pulse * 0.10)
        let bob = CGFloat(sin(t * 0.9)) * diameter * 0.02
        let c = CGPoint(x: centre.x, y: centre.y + bob)

        // Light the pearl throws into the water around it.
        let glowR = r * 2.6
        context.fill(
            Path(ellipseIn: CGRect(x: c.x - glowR, y: c.y - glowR,
                                   width: glowR * 2, height: glowR * 2)),
            with: .radialGradient(
                Gradient(colors: [
                    (isDark ? SeaPalette.biolume : SeaPalette.dawnGold)
                        .opacity(isDark ? 0.38 : 0.30),
                    SeaPalette.pearl.opacity(0.10),
                    SeaPalette.pearl.opacity(0)
                ]),
                center: c, startRadius: 0, endRadius: glowR
            )
        )

        if inShell {
            drawShellFan(context: context, hinge: CGPoint(x: c.x, y: c.y + r * 0.95),
                         radius: r * 1.55, openingUp: false, isDark: isDark)
            drawShellFan(context: context, hinge: CGPoint(x: c.x, y: c.y + r * 0.95),
                         radius: r * 1.45, openingUp: true, isDark: isDark)
        }

        // Pearl body with light falling from the upper left.
        let body = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
        context.fill(Path(ellipseIn: body), with: .radialGradient(
            Gradient(colors: [
                Color.white,
                SeaPalette.pearl,
                SeaPalette.foam,
                SeaPalette.lagoon.opacity(0.85)
            ]),
            center: CGPoint(x: c.x - r * 0.35, y: c.y - r * 0.40),
            startRadius: 0, endRadius: r * 1.55
        ))
        // Iridescent rim.
        context.stroke(
            Path(ellipseIn: body.insetBy(dx: 0.75, dy: 0.75)),
            with: .linearGradient(
                Gradient(colors: [SeaPalette.dawnGold.opacity(0.85),
                                  SeaPalette.biolume.opacity(0.75),
                                  SeaPalette.lagoon.opacity(0.85)]),
                startPoint: CGPoint(x: body.minX, y: body.minY),
                endPoint: CGPoint(x: body.maxX, y: body.maxY)
            ),
            style: StrokeStyle(lineWidth: 1.5)
        )
        // Highlight and a soft reflected glint low on the pearl.
        let highlight = CGRect(x: c.x - r * 0.52, y: c.y - r * 0.62,
                               width: r * 0.42, height: r * 0.30)
        context.fill(Path(ellipseIn: highlight),
                     with: .color(Color.white.opacity(0.95)))
        let glint = CGRect(x: c.x + r * 0.18, y: c.y + r * 0.38,
                           width: r * 0.34, height: r * 0.20)
        context.fill(Path(ellipseIn: glint),
                     with: .color(SeaPalette.dawnGold.opacity(0.35)))
    }

    /// One ridged shell fan. The lower fan cradles the pearl; the upper fan
    /// stands open behind it.
    private static func drawShellFan(context: GraphicsContext, hinge: CGPoint,
                                     radius: CGFloat, openingUp: Bool,
                                     isDark: Bool) {
        let spread = 62.0
        let centreAngle = openingUp ? -90.0 : 90.0
        var fan = Path()
        fan.move(to: hinge)
        fan.addArc(center: hinge, radius: radius,
                   startAngle: .degrees(centreAngle - spread),
                   endAngle: .degrees(centreAngle + spread),
                   clockwise: false)
        fan.closeSubpath()
        let base = isDark ? SeaPalette.deepTeal : SeaPalette.shoreSand
        context.fill(fan, with: .radialGradient(
            Gradient(colors: [SeaPalette.pearl.opacity(openingUp ? 0.75 : 0.95),
                              base]),
            center: hinge, startRadius: 0, endRadius: radius
        ))
        // Ridges radiating from the hinge.
        for i in 0...6 {
            let angle = (centreAngle - spread + Double(i) * (spread * 2 / 6))
                * .pi / 180
            var ridge = Path()
            ridge.move(to: hinge)
            ridge.addLine(to: CGPoint(
                x: hinge.x + CGFloat(cos(angle)) * radius,
                y: hinge.y + CGFloat(sin(angle)) * radius
            ))
            context.stroke(
                ridge,
                with: .color(SeaPalette.deepTeal.opacity(0.28)),
                style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
            )
        }
        // Scalloped rim.
        var rim = Path()
        rim.addArc(center: hinge, radius: radius,
                   startAngle: .degrees(centreAngle - spread),
                   endAngle: .degrees(centreAngle + spread),
                   clockwise: false)
        context.stroke(
            rim,
            with: .color(SeaPalette.dawnGold.opacity(0.65)),
            style: StrokeStyle(lineWidth: 2, lineCap: .round)
        )
    }

    /// Expanding rings from each touch point; still single ring when
    /// Reduce Motion is on.
    static func drawRipples(context: GraphicsContext, ripples: [SeaRipple],
                            date: Date, reduceMotion: Bool, isDark: Bool) {
        for ripple in ripples {
            let age = date.timeIntervalSince(ripple.start)
            if reduceMotion {
                guard age < 1.6 else { continue }
                for ring in 0..<2 {
                    let r = 16 + CGFloat(ring) * 14
                    context.stroke(
                        Path(ellipseIn: CGRect(x: ripple.point.x - r,
                                               y: ripple.point.y - r * 0.55,
                                               width: r * 2, height: r * 1.1)),
                        with: .color(SeaPalette.foam.opacity(0.55 - Double(ring) * 0.2)),
                        style: StrokeStyle(lineWidth: 1.8)
                    )
                }
                continue
            }
            guard age >= 0, age < 1.4 else { continue }
            for ring in 0..<3 {
                let localAge = age - Double(ring) * 0.16
                guard localAge > 0 else { continue }
                let progress = localAge / 1.1
                guard progress < 1 else { continue }
                let r = 8 + CGFloat(progress) * 74
                context.stroke(
                    Path(ellipseIn: CGRect(x: ripple.point.x - r,
                                           y: ripple.point.y - r * 0.55,
                                           width: r * 2, height: r * 1.1)),
                    with: .color((isDark ? SeaPalette.biolume : SeaPalette.foam)
                        .opacity(0.75 * (1 - progress))),
                    style: StrokeStyle(lineWidth: 2 - CGFloat(progress) * 0.8)
                )
            }
        }
    }

    /// Pulse amount 0...1 from a start date; zero under Reduce Motion.
    static func pulseAmount(start: Date?, date: Date, reduceMotion: Bool) -> Double {
        guard let start, !reduceMotion else { return 0 }
        let age = date.timeIntervalSince(start)
        guard age >= 0, age < 0.9 else { return 0 }
        return sin(age / 0.9 * .pi)
    }
}

// MARK: - Living sea scene (Today hero, onboarding, compact headers)

struct SeaSceneView: View {
    let week: Int
    let lengthCm: Double
    /// Fraction of pregnancy elapsed, 0...1 — lights the course of small
    /// pearls along the floor toward the dawn shore.
    let progress: Double
    /// Change this value when a log is saved: the tide rises as a reward.
    let tideTrigger: Int
    let compact: Bool
    /// Show the growing baby figure floating over the pearl.
    let showBaby: Bool
    let accessibilityLabelText: String

    init(week: Int, lengthCm: Double, progress: Double = 0,
         tideTrigger: Int = 0, compact: Bool = false,
         showBaby: Bool = false,
         accessibilityLabelText: String) {
        self.week = week
        self.lengthCm = lengthCm
        self.progress = progress
        self.tideTrigger = tideTrigger
        self.compact = compact
        self.showBaby = showBaby
        self.accessibilityLabelText = accessibilityLabelText
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @State private var ripples: [SeaRipple] = []
    @State private var pulseStart: Date?
    @State private var tideStart: Date?

    private var paused: Bool {
        reduceMotion || scenePhase != .active
            || ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: paused)) { timeline in
                Canvas { context, size in
                    draw(context: context, size: size, date: timeline.date)
                }
            }
            if showBaby {
                // Reserved square zone, centred with clear padding on
                // every side: layout, not an overlay, so the figure
                // can never reach text above or below the scene.
                GrowingBabyView(
                    week: week,
                    lengthCm: lengthCm,
                    accessibilityLabelText: "Your baby at week \(PregnancyLogic.clampedWeek(week)), \(PregnancyLogic.babyStage(week: week).label), drawn growing in the inner sea. Illustration only, not to scale."
                )
                .frame(width: compact ? 168 : 248, height: compact ? 168 : 248)
                .padding(.vertical, compact ? 16 : 36)
            }
        }
        .frame(height: compact ? 200 : 320)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.sceneRadius,
                                    style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: DesignSystem.sceneRadius,
                                       style: .continuous))
        .gesture(SpatialTapGesture().onEnded { value in
            touchWater(at: value.location)
        })
        .onChange(of: tideTrigger) { _, _ in
            tideStart = Date()
            pulseStart = Date()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabelText)
        .accessibilityHint("Double tap to ripple the water.")
        .accessibilityAction {
            touchWater(at: CGPoint(x: 160, y: compact ? 100 : 180))
        }
    }

    private func touchWater(at point: CGPoint) {
        let now = Date()
        ripples = Array(ripples.filter { now.timeIntervalSince($0.start) < 1.6 }
            .suffix(10)) + [SeaRipple(point: point, start: now)]
        pulseStart = now
    }

    private func draw(context: GraphicsContext, size: CGSize, date: Date) {
        let isDark = colorScheme == .dark
        let t = reduceMotion ? 14.0 : date.timeIntervalSinceReferenceDate
        let depth = PregnancyLogic.seaDepthFraction(week: week)
        let sea = PregnancyLogic.seaIndex(week: week)

        SeaArt.drawWater(context: context, size: size, t: t,
                         depth: depth, isDark: isDark)
        // Light: bright shafts in the shallow first sea, softer in the
        // second, one dawn shaft in the third as the shore nears.
        // When the baby is shown it is the only focal point: no pearl,
        // no course of pearls, no caustics or motes competing with it.
        let rayStrength: Double = showBaby ? 0.35
            : isDark ? 0.25
            : (sea == 1 ? 1.0 : sea == 2 ? 0.65 : 0.8)
        SeaArt.drawRays(context: context, size: size, t: t,
                        strength: rayStrength, isDark: isDark)
        if !showBaby {
            SeaArt.drawCaustics(context: context, size: size, t: t, isDark: isDark)
        }
        SeaArt.drawFloor(context: context, size: size, t: t, isDark: isDark)
        if !showBaby {
            drawCourse(context: context, size: size, isDark: isDark)

            // The pearl: diameter follows the baby's length.
            let fraction = PregnancyLogic.pearlDiameterFraction(lengthCm: lengthCm)
            let base = min(size.width, size.height * 1.35)
            let diameter = base * CGFloat(0.10 + 0.34 * fraction)
            let centre = CGPoint(x: size.width / 2, y: size.height * 0.52)
            SeaArt.drawPearl(
                context: context, centre: centre, diameter: diameter, t: t,
                pulse: SeaArt.pulseAmount(start: pulseStart, date: date,
                                          reduceMotion: reduceMotion),
                isDark: isDark
            )
            SeaArt.drawMotes(context: context, size: size, t: t, isDark: isDark)
        }

        SeaArt.drawBubbles(context: context, size: size, t: t, isDark: isDark)
        drawTide(context: context, size: size, date: date, isDark: isDark)
        SeaArt.drawSurface(context: context, size: size, t: t, isDark: isDark)
        SeaArt.drawRipples(context: context, ripples: ripples, date: date,
                           reduceMotion: reduceMotion, isDark: isDark)
    }

    /// Small pearls along the floor lighting up with progress, ending in
    /// dawn light at the right-hand shore.
    private func drawCourse(context: GraphicsContext, size: CGSize, isDark: Bool) {
        let y = size.height * 0.865
        let startX = size.width * 0.10
        let endX = size.width * 0.90
        let clamped = SeaArt.clamp01(progress)
        // Dawn glow at the shore, brighter as the course fills.
        let shore = CGPoint(x: endX + 14, y: y - 16)
        let glowR: CGFloat = 34 + CGFloat(clamped) * 30
        context.fill(
            Path(ellipseIn: CGRect(x: shore.x - glowR, y: shore.y - glowR,
                                   width: glowR * 2, height: glowR * 2)),
            with: .radialGradient(
                Gradient(colors: [SeaPalette.dawnGold.opacity(0.25 + clamped * 0.45),
                                  SeaPalette.dawnGold.opacity(0)]),
                center: shore, startRadius: 0, endRadius: glowR
            )
        )
        for i in 0..<12 {
            let step = Double(i) / 11
            let x = startX + (endX - startX) * CGFloat(step)
            let yy = y + CGFloat(sin(step * .pi * 2.2)) * 5
            let lit = step <= clamped
            let r: CGFloat = lit ? 3.6 : 2.4
            context.fill(
                Path(ellipseIn: CGRect(x: x - r, y: yy - r, width: r * 2, height: r * 2)),
                with: .color(lit
                    ? SeaPalette.dawnGold
                    : SeaPalette.pearl.opacity(isDark ? 0.35 : 0.55))
            )
        }
    }

    /// The tide rising after a log is saved: a translucent wave band lifts
    /// from the floor and settles, with a foam crest.
    private func drawTide(context: GraphicsContext, size: CGSize, date: Date,
                          isDark: Bool) {
        guard let tideStart else { return }
        let age = date.timeIntervalSince(tideStart)
        let lift: Double
        if reduceMotion {
            guard age < 1.6 else { return }
            lift = 0.55
        } else {
            guard age >= 0, age < 2.6 else { return }
            lift = sin(age / 2.6 * .pi)
        }
        let crestY = size.height * CGFloat(1 - 0.30 * lift)
        let t = reduceMotion ? 14.0 : date.timeIntervalSinceReferenceDate
        context.fill(
            SeaArt.waveBand(size: size, baseY: crestY, amplitude: 9,
                            phase: t * 1.6, wavelength: 150),
            with: .color(SeaPalette.lagoon.opacity((isDark ? 0.30 : 0.38) * lift))
        )
        context.stroke(
            SeaArt.waveLine(width: size.width, baseY: crestY, amplitude: 9,
                            phase: t * 1.6, wavelength: 150),
            with: .color(SeaPalette.foam.opacity(0.8 * lift)),
            style: StrokeStyle(lineWidth: 2.4, lineCap: .round)
        )
    }
}

// MARK: - Sea banner (illustrated header for sub-screens)

struct SeaBannerView: View {
    let title: String
    let subtitle: String
    let systemImage: String

    init(title: String, subtitle: String, systemImage: String) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    private var paused: Bool {
        reduceMotion || scenePhase != .active
            || ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    var body: some View {
        ZStack(alignment: .leading) {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: paused)) { timeline in
                Canvas { context, size in
                    draw(context: context, size: size, date: timeline.date)
                }
            }
            .accessibilityHidden(true)

            HStack(spacing: DesignSystem.spaceM) {
                Image(systemName: systemImage)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(SeaPalette.dawnGold)
                    .frame(width: 52, height: 52)
                    .background(SeaPalette.pearl.opacity(0.14), in: Circle())
                    .overlay(Circle().strokeBorder(
                        SeaPalette.foam.opacity(0.45), lineWidth: 1))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(SeaPalette.pearl)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(SeaPalette.foam.opacity(0.92))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .layoutPriority(1)
                Spacer(minLength: 0)
            }
            .padding(DesignSystem.spaceM)
        }
        .frame(minHeight: 118)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.sceneRadius,
                                    style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func draw(context: GraphicsContext, size: CGSize, date: Date) {
        let isDark = colorScheme == .dark
        let t = reduceMotion ? 14.0 : date.timeIntervalSinceReferenceDate
        // Deep water ground keeps pearl text calm and high-contrast; a
        // darker scrim behind the words guards the busiest bubbles.
        SeaArt.drawWater(context: context, size: size, t: t,
                         depth: 0.85, isDark: isDark)
        context.fill(
            Path(CGRect(x: 0, y: 0, width: size.width * 0.78, height: size.height)),
            with: .linearGradient(
                Gradient(colors: [SeaPalette.night.opacity(0.55),
                                  SeaPalette.night.opacity(0)]),
                startPoint: .zero,
                endPoint: CGPoint(x: size.width * 0.78, y: 0)
            )
        )
        SeaArt.drawRays(context: context, size: size, t: t,
                        strength: 0.5, isDark: isDark)
        SeaArt.drawCaustics(context: context, size: size, t: t,
                            isDark: isDark, rows: 2)
        SeaArt.drawPearl(
            context: context,
            centre: CGPoint(x: size.width - 58, y: size.height * 0.56),
            diameter: 44, t: t, pulse: 0, isDark: isDark
        )
        SeaArt.drawBubbles(context: context, size: size, t: t,
                           count: 9, isDark: isDark)
        SeaArt.drawSurface(context: context, size: size, t: t, isDark: isDark)
    }
}

// MARK: - Empty state: a quiet sea, a pearl waiting

struct SeaEmptyStateView: View {
    let title: String
    let message: String

    init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: DesignSystem.spaceS) {
            Canvas { context, size in
                let isDark = colorScheme == .dark
                SeaArt.drawWater(context: context, size: size, t: 14,
                                 depth: 0.45, isDark: isDark)
                SeaArt.drawRays(context: context, size: size, t: 14,
                                strength: 0.6, isDark: isDark)
                SeaArt.drawCaustics(context: context, size: size, t: 14,
                                    isDark: isDark, rows: 2)
                SeaArt.drawFloor(context: context, size: size, t: 14, isDark: isDark)
                SeaArt.drawPearl(
                    context: context,
                    centre: CGPoint(x: size.width / 2, y: size.height * 0.54),
                    diameter: 46, t: 14, pulse: 0, isDark: isDark
                )
                SeaArt.drawBubbles(context: context, size: size, t: 14,
                                   count: 7, isDark: isDark)
                SeaArt.drawSurface(context: context, size: size, t: 14, isDark: isDark)
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.sceneRadius,
                                        style: .continuous))
            .accessibilityHidden(true)

            Text(title)
                .font(.headline)
                .foregroundStyle(SeaPalette.ink)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, DesignSystem.spaceS)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Open water (kick counting)

struct OpenWaterView: View {
    let accessibilityLabelText: String
    let onTap: (CGPoint) -> Void

    init(accessibilityLabelText: String, onTap: @escaping (CGPoint) -> Void) {
        self.accessibilityLabelText = accessibilityLabelText
        self.onTap = onTap
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

    @State private var ripples: [SeaRipple] = []
    @State private var pulseStart: Date?

    private var paused: Bool {
        reduceMotion || scenePhase != .active
            || ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    var body: some View {
        GeometryReader { geometry in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: paused)) { timeline in
                Canvas { context, size in
                    draw(context: context, size: size, date: timeline.date)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: DesignSystem.sceneRadius,
                                           style: .continuous))
            .gesture(SpatialTapGesture().onEnded { value in
                registerTap(at: value.location)
            })
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabelText)
            .accessibilityHint("Double tap to count a kick. Rings spread from where you touch.")
            .accessibilityAction {
                registerTap(at: CGPoint(x: geometry.size.width / 2,
                                        y: geometry.size.height / 2))
            }
        }
        .frame(height: 320)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.sceneRadius,
                                    style: .continuous))
    }

    private func registerTap(at point: CGPoint) {
        let now = Date()
        ripples = Array(ripples.filter { now.timeIntervalSince($0.start) < 1.6 }
            .suffix(14)) + [SeaRipple(point: point, start: now)]
        pulseStart = now
        onTap(point)
    }

    private func draw(context: GraphicsContext, size: CGSize, date: Date) {
        let isDark = colorScheme == .dark
        let t = reduceMotion ? 14.0 : date.timeIntervalSinceReferenceDate
        SeaArt.drawWater(context: context, size: size, t: t,
                         depth: 0.55, isDark: isDark)
        SeaArt.drawRays(context: context, size: size, t: t,
                        strength: 0.7, isDark: isDark)
        SeaArt.drawCaustics(context: context, size: size, t: t, isDark: isDark)
        SeaArt.drawFloor(context: context, size: size, t: t, isDark: isDark)
        SeaArt.drawPearl(
            context: context,
            centre: CGPoint(x: size.width / 2, y: size.height * 0.54),
            diameter: min(size.width, size.height) * 0.34, t: t,
            pulse: SeaArt.pulseAmount(start: pulseStart, date: date,
                                      reduceMotion: reduceMotion),
            isDark: isDark
        )
        SeaArt.drawBubbles(context: context, size: size, t: t,
                           count: 12, isDark: isDark)
        SeaArt.drawMotes(context: context, size: size, t: t,
                         count: 18, isDark: isDark)
        SeaArt.drawSurface(context: context, size: size, t: t, isDark: isDark)
        SeaArt.drawRipples(context: context, ripples: ripples, date: date,
                           reduceMotion: reduceMotion, isDark: isDark)
    }
}

// MARK: - Shell label (tool rows)

struct ShellLabelView: View {
    let title: String
    let detail: String
    let systemImage: String

    init(title: String, detail: String, systemImage: String) {
        self.title = title
        self.detail = detail
        self.systemImage = systemImage
    }

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: DesignSystem.spaceM) {
            ZStack {
                Canvas { context, size in
                    drawShell(context: context, size: size)
                }
                .accessibilityHidden(true)
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(SeaPalette.deepTeal)
                    .accessibilityHidden(true)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(SeaPalette.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 56)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(detail)")
    }

    private func drawShell(context: GraphicsContext, size: CGSize) {
        let hinge = CGPoint(x: size.width / 2, y: size.height * 0.86)
        let radius = size.width * 0.46
        var fan = Path()
        fan.move(to: hinge)
        fan.addArc(center: hinge, radius: radius,
                   startAngle: .degrees(-158), endAngle: .degrees(-22),
                   clockwise: false)
        fan.closeSubpath()
        context.fill(fan, with: .radialGradient(
            Gradient(colors: [SeaPalette.pearl, SeaPalette.shoreSand,
                              SeaPalette.lagoon.opacity(0.8)]),
            center: hinge, startRadius: 0, endRadius: radius
        ))
        for i in 0...6 {
            let angle = (-158.0 + Double(i) * (136.0 / 6)) * .pi / 180
            var ridge = Path()
            ridge.move(to: hinge)
            ridge.addLine(to: CGPoint(
                x: hinge.x + CGFloat(cos(angle)) * radius,
                y: hinge.y + CGFloat(sin(angle)) * radius
            ))
            context.stroke(
                ridge,
                with: .color(SeaPalette.deepTeal.opacity(0.30)),
                style: StrokeStyle(lineWidth: 1.1, lineCap: .round)
            )
        }
        var rim = Path()
        rim.addArc(center: hinge, radius: radius,
                   startAngle: .degrees(-158), endAngle: .degrees(-22),
                   clockwise: false)
        context.stroke(
            rim,
            with: .color(colorScheme == .dark
                ? SeaPalette.biolume.opacity(0.7)
                : SeaPalette.dawnGold.opacity(0.8)),
            style: StrokeStyle(lineWidth: 1.8, lineCap: .round)
        )
    }
}

// MARK: - Pearl name (baby-name rows)

struct PearlNameView: View {
    let name: String
    let detail: String
    let isFavourite: Bool

    init(name: String, detail: String, isFavourite: Bool) {
        self.name = name
        self.detail = detail
        self.isFavourite = isFavourite
    }

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: DesignSystem.spaceM) {
            Canvas { context, size in
                SeaArt.drawPearl(
                    context: context,
                    centre: CGPoint(x: size.width / 2, y: size.height / 2),
                    diameter: 30, t: 14, pulse: 0,
                    isDark: colorScheme == .dark, inShell: false
                )
            }
            .frame(width: 44, height: 44)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.headline)
                    .foregroundStyle(SeaPalette.ink)
                if !detail.isEmpty {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: isFavourite ? "star.fill" : "star")
                .foregroundStyle(isFavourite ? SeaPalette.dawnGold : Color.secondary)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(detail.isEmpty
            ? "\(name)\(isFavourite ? ", favourite" : "")"
            : "\(name). \(detail)\(isFavourite ? ". Favourite" : "")")
    }
}

// MARK: - Course header (Journey: charting a course to shore)

struct CourseHeaderView: View {
    /// Fraction of the course travelled, 0...1.
    let fullness: Double

    init(fullness: Double) {
        self.fullness = fullness
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase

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
        .frame(height: 170)
        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.sceneRadius,
                                    style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "Course to shore. \(Int((SeaArt.clamp01(fullness) * 100).rounded())) percent of the way there."
        )
    }

    private func draw(context: GraphicsContext, size: CGSize, date: Date) {
        let isDark = colorScheme == .dark
        let t = reduceMotion ? 14.0 : date.timeIntervalSinceReferenceDate
        let clamped = SeaArt.clamp01(fullness)

        SeaArt.drawWater(context: context, size: size, t: t,
                         depth: 0.35 + clamped * 0.45, isDark: isDark)
        SeaArt.drawRays(context: context, size: size, t: t,
                        strength: 0.55, isDark: isDark)

        // The shore: sand rising at the right under a dawn sun.
        let shoreX = size.width * 0.82
        var shore = Path()
        shore.move(to: CGPoint(x: shoreX, y: size.height))
        shore.addQuadCurve(
            to: CGPoint(x: size.width, y: size.height * 0.52),
            control: CGPoint(x: size.width * 0.94, y: size.height * 0.86)
        )
        shore.addLine(to: CGPoint(x: size.width, y: size.height))
        shore.closeSubpath()
        context.fill(shore, with: .color(
            SeaPalette.shoreSand.opacity(isDark ? 0.75 : 0.95)))
        let sun = CGPoint(x: size.width * 0.90, y: size.height * 0.30)
        let sunGlow: CGFloat = 30 + CGFloat(clamped) * 34
        context.fill(
            Path(ellipseIn: CGRect(x: sun.x - sunGlow, y: sun.y - sunGlow,
                                   width: sunGlow * 2, height: sunGlow * 2)),
            with: .radialGradient(
                Gradient(colors: [SeaPalette.dawnGold.opacity(0.55),
                                  SeaPalette.dawnGold.opacity(0)]),
                center: sun, startRadius: 0, endRadius: sunGlow
            )
        )
        context.fill(
            Path(ellipseIn: CGRect(x: sun.x - 13, y: sun.y - 13, width: 26, height: 26)),
            with: .radialGradient(
                Gradient(colors: [SeaPalette.pearl, SeaPalette.dawnGold]),
                center: CGPoint(x: sun.x - 4, y: sun.y - 4),
                startRadius: 0, endRadius: 20
            )
        )

        // Dotted route curving from the starting pearl to the shore; the
        // travelled part is dawn gold, the rest foam.
        let start = CGPoint(x: size.width * 0.10, y: size.height * 0.72)
        let control = CGPoint(x: size.width * 0.45, y: size.height * 0.30)
        let end = CGPoint(x: size.width * 0.86, y: size.height * 0.62)
        func routePoint(_ u: Double) -> CGPoint {
            let v = 1 - u
            return CGPoint(
                x: CGFloat(v * v) * start.x + CGFloat(2 * v * u) * control.x
                    + CGFloat(u * u) * end.x,
                y: CGFloat(v * v) * start.y + CGFloat(2 * v * u) * control.y
                    + CGFloat(u * u) * end.y
            )
        }
        for i in 0...28 {
            let u = Double(i) / 28
            let point = routePoint(u)
            let travelled = u <= clamped
            let r: CGFloat = travelled ? 3.4 : 2.3
            context.fill(
                Path(ellipseIn: CGRect(x: point.x - r, y: point.y - r,
                                       width: r * 2, height: r * 2)),
                with: .color(travelled
                    ? SeaPalette.dawnGold
                    : SeaPalette.foam.opacity(isDark ? 0.45 : 0.75))
            )
        }
        // Starting pearl and the travelling pearl marker.
        SeaArt.drawPearl(context: context, centre: start, diameter: 26,
                         t: t, pulse: 0, isDark: isDark, inShell: false)
        let marker = routePoint(clamped)
        SeaArt.drawPearl(context: context, centre: marker, diameter: 34,
                         t: t, pulse: 0, isDark: isDark, inShell: false)

        SeaArt.drawBubbles(context: context, size: size, t: t,
                           count: 8, isDark: isDark)
        SeaArt.drawSurface(context: context, size: size, t: t, isDark: isDark)
    }
}

// MARK: - Current marker (one week on the Journey currents)

struct CurrentMarkerView: View {
    let week: Int
    let isCurrent: Bool
    let isSelected: Bool
    /// Which sea (trimester) the week belongs to: 1, 2, or 3.
    let sea: Int

    init(week: Int, isCurrent: Bool, isSelected: Bool, sea: Int) {
        self.week = week
        self.isCurrent = isCurrent
        self.isSelected = isSelected
        self.sea = sea
    }

    @Environment(\.colorScheme) private var colorScheme

    private var seaColour: Color {
        switch sea {
        case 1: return SeaPalette.lagoon
        case 2: return SeaPalette.teal
        default: return SeaPalette.dawnGold
        }
    }

    var body: some View {
        VStack(spacing: 3) {
            Canvas { context, size in
                draw(context: context, size: size)
            }
            .frame(width: 40, height: 40)
            Text("\(week)")
                .font(.caption)
                .monospacedDigit()
                .fontWeight(isCurrent || isSelected ? .semibold : .regular)
                .foregroundStyle(isCurrent ? SeaPalette.dawnGold : Color.secondary)
        }
        .frame(width: 44, height: 60)
        // Decorative: the surrounding button carries the week's label.
        .accessibilityHidden(true)
    }

    private func draw(context: GraphicsContext, size: CGSize) {
        let centre = CGPoint(x: size.width / 2, y: size.height / 2)
        // Current swirl: two broken arcs turning around the pearl.
        for arcIndex in 0..<2 {
            let radius: CGFloat = arcIndex == 0 ? 16 : 11.5
            let start = arcIndex == 0 ? -150.0 : 30.0
            var arc = Path()
            arc.addArc(center: centre, radius: radius,
                       startAngle: .degrees(start),
                       endAngle: .degrees(start + 210),
                       clockwise: false)
            context.stroke(
                arc,
                with: .color(seaColour.opacity(isCurrent || isSelected ? 0.95 : 0.55)),
                style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
            )
        }
        if isSelected {
            context.stroke(
                Path(ellipseIn: CGRect(x: centre.x - 19, y: centre.y - 19,
                                       width: 38, height: 38)),
                with: .color(SeaPalette.teal),
                style: StrokeStyle(lineWidth: 2)
            )
        }
        // Pearl grows with the week.
        let fraction = Double(min(40, max(4, week)) - 4) / 36
        let diameter = CGFloat(7 + fraction * 9) * (isCurrent ? 1.2 : 1)
        SeaArt.drawPearl(context: context, centre: centre, diameter: diameter,
                         t: 14, pulse: 0, isDark: colorScheme == .dark,
                         inShell: false)
        if isCurrent {
            context.stroke(
                Path(ellipseIn: CGRect(x: centre.x - diameter / 2 - 2.5,
                                       y: centre.y - diameter / 2 - 2.5,
                                       width: diameter + 5, height: diameter + 5)),
                with: .color(SeaPalette.dawnGold),
                style: StrokeStyle(lineWidth: 2)
            )
        }
    }
}

// MARK: - Sea background (subtle layered backdrop for every screen)

struct SeaBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Canvas { context, size in
            let isDark = colorScheme == .dark
            // Calm ground first — text and lists sit on this, so it stays
            // quiet; the sea lives at the edges and along the floor.
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .linearGradient(
                    Gradient(colors: isDark
                        ? [SeaPalette.night, SeaPalette.deepTeal.opacity(0.85)]
                        : [SeaPalette.foam, SeaPalette.lagoon.opacity(0.28)]),
                    startPoint: .zero,
                    endPoint: CGPoint(x: 0, y: size.height)
                )
            )
            // Layered wave bands low on the screen.
            context.fill(
                SeaArt.waveBand(size: size, baseY: size.height * 0.78,
                                amplitude: 16, phase: 0.8, wavelength: 320),
                with: .color(SeaPalette.lagoon.opacity(isDark ? 0.16 : 0.20))
            )
            context.fill(
                SeaArt.waveBand(size: size, baseY: size.height * 0.88,
                                amplitude: 13, phase: 2.6, wavelength: 260),
                with: .color(SeaPalette.teal.opacity(isDark ? 0.22 : 0.18))
            )
            context.fill(
                SeaArt.waveBand(size: size, baseY: size.height * 0.96,
                                amplitude: 9, phase: 4.4, wavelength: 210),
                with: .color(SeaPalette.deepTeal.opacity(isDark ? 0.35 : 0.16))
            )
            // Faint caustics near the top, sparse bubbles and motes.
            SeaArt.drawCaustics(context: context, size: size, t: 14,
                                isDark: isDark, rows: 2)
            SeaArt.drawBubbles(context: context, size: size, t: 14,
                               count: 8, isDark: isDark)
            SeaArt.drawMotes(context: context, size: size, t: 14,
                             count: 16, isDark: isDark)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

extension View {
    /// Puts the layered sea backdrop behind a screen, edge to edge.
    func seaScreenBackground() -> some View {
        background {
            SeaBackgroundView()
                .ignoresSafeArea()
        }
    }
}
