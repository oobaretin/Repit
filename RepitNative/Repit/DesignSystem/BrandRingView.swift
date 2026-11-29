import SwiftUI

/// Open ring mark — parity with `components/BrandRing.tsx` / `brand/icon-primary.svg`.
struct BrandRingView: View {
    var size: CGFloat = 112

    private var lineWidth: CGFloat { size * (112 / 1024) }

    var body: some View {
        Canvas { context, canvasSize in
            let sx = canvasSize.width / 1024
            let sy = canvasSize.height / 1024
            let center = CGPoint(x: 512 * sx, y: 512 * sy)
            let radius = 384 * min(sx, sy)

            var arc = Path()
            arc.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(-90),
                endAngle: .degrees(262),
                clockwise: false
            )

            context.stroke(
                arc,
                with: .linearGradient(
                    Gradient(colors: [
                        Color(red: 103 / 255, green: 232 / 255, blue: 249 / 255),
                        Color(red: 34 / 255, green: 211 / 255, blue: 238 / 255),
                        Color(red: 8 / 255, green: 145 / 255, blue: 178 / 255),
                    ]),
                    startPoint: .zero,
                    endPoint: CGPoint(x: canvasSize.width, y: canvasSize.height)
                ),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
            )

            let capCenter = CGPoint(x: 460 * sx, y: 129.5 * sy)
            let capRadius = 56 * min(sx, sy)
            let capRect = CGRect(
                x: capCenter.x - capRadius,
                y: capCenter.y - capRadius,
                width: capRadius * 2,
                height: capRadius * 2
            )
            context.fill(
                Path(ellipseIn: capRect),
                with: .color(Color(red: 103 / 255, green: 232 / 255, blue: 249 / 255))
            )
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}