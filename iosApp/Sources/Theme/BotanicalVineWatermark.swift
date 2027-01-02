import SwiftUI

/// Option 1: Classic Tapered Pot & Tall Vine single-shade botanical watermark.
/// Translates the locked 176x540 vector illustration cleanly into native SwiftUI Canvas.
struct BotanicalVineWatermark: View {
    @Environment(\.comfortStyle) private var comfort

    var body: some View {
        GeometryReader { proxy in
            let height = max(proxy.size.height, 420)
            let width = min(proxy.size.width * 0.52, height * (176.0 / 540.0))

            HStack {
                Spacer()
                Canvas { context, size in
                    let sx = size.width / 176.0
                    let sy = size.height / 540.0
                    let strokeScale = min(sx, sy)
                    let tint = QuietConservatory.primary

                    func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                        CGPoint(x: x * sx, y: y * sy)
                    }

                    func stroke(
                        _ path: Path,
                        width lineWidth: CGFloat,
                        lineCap: CGLineCap = .butt,
                        lineJoin: CGLineJoin = .miter
                    ) {
                        context.stroke(
                            path,
                            with: .color(tint),
                            style: StrokeStyle(
                                lineWidth: lineWidth * strokeScale,
                                lineCap: lineCap,
                                lineJoin: lineJoin
                            )
                        )
                    }

                    // Delicate climbing vine emerging from pot soil
                    var mainVine = Path()
                    mainVine.move(to: pt(126, 392))
                    mainVine.addCurve(to: pt(118, 248), control1: pt(118, 352), control2: pt(144, 306))
                    mainVine.addCurve(to: pt(114, 82), control1: pt(96, 198), control2: pt(138, 144))
                    mainVine.addCurve(to: pt(108, 4), control1: pt(104, 56), control2: pt(118, 26))
                    stroke(mainVine, width: 1.45, lineCap: .round)

                    // Small sprouting offshoot at base
                    var baseShoot = Path()
                    baseShoot.move(to: pt(124, 388))
                    baseShoot.addCurve(to: pt(86, 344), control1: pt(108, 370), control2: pt(94, 358))
                    stroke(baseShoot, width: 1.2, lineCap: .round)

                    var baseLeafLeft = Path()
                    baseLeafLeft.move(to: pt(86, 344))
                    baseLeafLeft.addCurve(to: pt(52, 324), control1: pt(70, 344), control2: pt(58, 336))
                    baseLeafLeft.addCurve(to: pt(86, 344), control1: pt(68, 322), control2: pt(82, 330))
                    baseLeafLeft.closeSubpath()
                    stroke(baseLeafLeft, width: 1.15)

                    var baseLeafRight = Path()
                    baseLeafRight.move(to: pt(104, 366))
                    baseLeafRight.addCurve(to: pt(114, 328), control1: pt(100, 350), control2: pt(104, 336))
                    baseLeafRight.addCurve(to: pt(104, 366), control1: pt(118, 342), control2: pt(114, 358))
                    baseLeafRight.closeSubpath()
                    stroke(baseLeafRight, width: 1.15)

                    // Alternating delicate leaves along main vine
                    var leaf1 = Path()
                    leaf1.move(to: pt(128, 326))
                    leaf1.addCurve(to: pt(168, 292), control1: pt(146, 318), control2: pt(160, 306))
                    leaf1.addCurve(to: pt(128, 326), control1: pt(148, 294), control2: pt(134, 308))
                    leaf1.closeSubpath()
                    stroke(leaf1, width: 1.25)

                    var leaf2 = Path()
                    leaf2.move(to: pt(122, 262))
                    leaf2.addCurve(to: pt(66, 226), control1: pt(98, 256), control2: pt(78, 242))
                    leaf2.addCurve(to: pt(122, 262), control1: pt(90, 226), control2: pt(112, 240))
                    leaf2.closeSubpath()
                    stroke(leaf2, width: 1.25)

                    var leaf2Vein = Path()
                    leaf2Vein.move(to: pt(122, 262))
                    leaf2Vein.addCurve(to: pt(70, 229), control1: pt(102, 248), control2: pt(84, 238))
                    stroke(leaf2Vein, width: 0.8)

                    // Curled botanical tendril
                    var tendril = Path()
                    tendril.move(to: pt(114, 218))
                    tendril.addCurve(to: pt(84, 242), control1: pt(90, 218), control2: pt(78, 230))
                    tendril.addCurve(to: pt(98, 236), control1: pt(90, 252), control2: pt(102, 246))
                    tendril.addCurve(to: pt(90, 238), control1: pt(95, 230), control2: pt(88, 232))
                    stroke(tendril, width: 1.1, lineCap: .round)

                    var leaf3 = Path()
                    leaf3.move(to: pt(122, 172))
                    leaf3.addCurve(to: pt(168, 132), control1: pt(142, 162), control2: pt(158, 148))
                    leaf3.addCurve(to: pt(122, 172), control1: pt(146, 136), control2: pt(130, 152))
                    leaf3.closeSubpath()
                    stroke(leaf3, width: 1.25)

                    var leaf4 = Path()
                    leaf4.move(to: pt(122, 114))
                    leaf4.addCurve(to: pt(68, 78), control1: pt(98, 108), control2: pt(78, 94))
                    leaf4.addCurve(to: pt(122, 114), control1: pt(92, 78), control2: pt(112, 92))
                    leaf4.closeSubpath()
                    stroke(leaf4, width: 1.25)

                    var leaf5 = Path()
                    leaf5.move(to: pt(114, 54))
                    leaf5.addCurve(to: pt(154, 16), control1: pt(132, 44), control2: pt(146, 30))
                    leaf5.addCurve(to: pt(114, 54), control1: pt(134, 20), control2: pt(120, 34))
                    leaf5.closeSubpath()
                    stroke(leaf5, width: 1.2)

                    // Classic tapered terracotta pot (positioned cleanly above bottom bar)
                    let soilRect = CGRect(
                        x: (124.0 - 30.0) * sx,
                        y: (396.0 - 5.5) * sy,
                        width: 60.0 * sx,
                        height: 11.0 * sy
                    )
                    stroke(Path(ellipseIn: soilRect), width: 1.2)

                    var potRim = Path()
                    potRim.move(to: pt(90, 396))
                    potRim.addLine(to: pt(158, 396))
                    potRim.addLine(to: pt(156, 409))
                    potRim.addCurve(to: pt(152, 412), control1: pt(155.5, 411), control2: pt(154, 412))
                    potRim.addLine(to: pt(96, 412))
                    potRim.addCurve(to: pt(92, 409), control1: pt(94, 412), control2: pt(92.5, 411))
                    potRim.closeSubpath()
                    stroke(potRim, width: 1.5, lineJoin: .round)

                    var potBody = Path()
                    potBody.move(to: pt(97, 412))
                    potBody.addLine(to: pt(104, 456))
                    potBody.addCurve(to: pt(110, 461), control1: pt(104.5, 459), control2: pt(107, 461))
                    potBody.addLine(to: pt(138, 461))
                    potBody.addCurve(to: pt(144, 456), control1: pt(141, 461), control2: pt(143.5, 459))
                    potBody.addLine(to: pt(151, 412))
                    stroke(potBody, width: 1.5, lineJoin: .round)

                    var saucer = Path()
                    saucer.move(to: pt(101, 465))
                    saucer.addCurve(to: pt(147, 465), control1: pt(115, 468), control2: pt(133, 468))
                    stroke(saucer, width: 1.2, lineCap: .round)
                }
                .frame(width: width, height: height)
                .padding(.trailing, 4)
            }
            .opacity(comfort.watermarkOpacity)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Full-bleed Quiet Conservatory paper canvas with the Pot & Tall Vine watermark behind content.
struct ConservatoryCanvas<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            QuietConservatory.paper
                .ignoresSafeArea()

            BotanicalVineWatermark()
                .ignoresSafeArea(edges: .top)

            content()
        }
    }
}
