import SwiftUI

/// Static warm ambient field for ordinary app screens: a mesh-gradient base under broad, overlapping Gaussian-blurred
/// color clouds, a soft fog without edges or isolated highlights. Nothing in it changes, so it is drawn once and costs
/// nothing while content scrolls over it. Work detail and playback keep their own backgrounds.
struct AmbientBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let dark = colorScheme == .dark, increased = contrast == .increased
        ZStack {
            MeshGradient(width: 4, height: 4, points: Self.points, colors: Self.palette(colorScheme, increasedContrast: increased).map(Self.color))
            Canvas { context, size in Self.drawClouds(in: &context, size: size, dark: dark, increased: increased) }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    // Irregular inner points give soft, organically shaped color regions instead of straight bands.
    // Light: dusty rose and muted red on the leading side, sand and warm apricot at the top trailing corner, wine-rose on
    // the trailing side, warm brown and sand along the bottom, warm blush through the middle.
    // Dark: burgundy down the leading side and in the trailing middle, warm brown at the top trailing corner, wine toward
    // the bottom.
    private static let points: [SIMD2<Float>] = [
        [0, 0], [0.36, 0], [0.7, 0], [1, 0],
        [0, 0.3], [0.31, 0.24], [0.72, 0.34], [1, 0.27],
        [0, 0.66], [0.38, 0.7], [0.66, 0.6], [1, 0.71],
        [0, 1], [0.32, 1], [0.68, 1], [1, 1]
    ]

    static func palette(_ scheme: ColorScheme, increasedContrast: Bool) -> [(red: Double, green: Double, blue: Double)] {
        let field: [(Double, Double, Double)] = scheme == .dark ? [
            // CIE L* 12–22: a visible burgundy field; white text keeps 12:1 or more.
            (0.383, 0.104, 0.171), (0.325, 0.105, 0.144), (0.253, 0.132, 0.102), (0.256, 0.144, 0.099),
            (0.353, 0.094, 0.163), (0.242, 0.107, 0.120), (0.211, 0.114, 0.098), (0.324, 0.104, 0.163),
            (0.269, 0.102, 0.130), (0.186, 0.100, 0.098), (0.251, 0.100, 0.128), (0.287, 0.102, 0.149),
            (0.214, 0.110, 0.115), (0.196, 0.108, 0.109), (0.223, 0.104, 0.124), (0.213, 0.112, 0.106)
        ] : [
            // CIE L* 67–84: black text keeps 8:1 or more; secondary text on the field uses `ambientSecondary`.
            (0.878, 0.658, 0.668), (0.891, 0.730, 0.715), (0.914, 0.789, 0.674), (0.878, 0.712, 0.613),
            (0.838, 0.567, 0.589), (0.891, 0.762, 0.718), (0.893, 0.806, 0.742), (0.858, 0.642, 0.585),
            (0.859, 0.607, 0.600), (0.880, 0.780, 0.729), (0.873, 0.691, 0.689), (0.830, 0.569, 0.610),
            (0.772, 0.618, 0.537), (0.857, 0.735, 0.630), (0.830, 0.651, 0.617), (0.772, 0.617, 0.550)
        ]
        // Increase Contrast keeps the warmth but moves the field toward the plain system background.
        let neutral = scheme == .dark ? 0.0 : 1.0, mix = increasedContrast ? 0.6 : 0
        return field.map { r, g, b in (r + (neutral - r) * mix, g + (neutral - g) * mix, b + (neutral - b) * mix) }
    }

    private static func color(_ c: (red: Double, green: Double, blue: Double)) -> Color { Color(red: c.red, green: c.green, blue: c.blue) }

    /// A cloud: center and radii relative to the canvas, color and opacity.
    private struct Cloud { let x, y, rx, ry: Double; let color: (red: Double, green: Double, blue: Double); let opacity: Double }

    private static let lightClouds = [
        Cloud(x: 0.02, y: 0.44, rx: 0.66, ry: 0.22, color: (0.7, 0.28, 0.35), opacity: 0.45),
        Cloud(x: 0.24, y: 0.06, rx: 0.66, ry: 0.15, color: (0.86, 0.52, 0.56), opacity: 0.5),
        Cloud(x: 0.98, y: 0.12, rx: 0.62, ry: 0.18, color: (0.95, 0.74, 0.52), opacity: 0.55),
        Cloud(x: 0.96, y: 0.63, rx: 0.56, ry: 0.21, color: (0.6, 0.2, 0.3), opacity: 0.4),
        Cloud(x: 0.12, y: 0.96, rx: 0.66, ry: 0.17, color: (0.6, 0.4, 0.3), opacity: 0.42),
        Cloud(x: 0.62, y: 0.86, rx: 0.46, ry: 0.14, color: (0.82, 0.48, 0.5), opacity: 0.38),
        // Pale fog through the middle for depth.
        Cloud(x: 0.5, y: 0.47, rx: 0.52, ry: 0.22, color: (1, 0.93, 0.88), opacity: 0.34),
        Cloud(x: 0.42, y: 0.2, rx: 0.4, ry: 0.11, color: (1, 0.95, 0.9), opacity: 0.26)
    ]
    private static let darkClouds = [
        Cloud(x: 0.02, y: 0.42, rx: 0.68, ry: 0.24, color: (0.58, 0.1, 0.2), opacity: 0.58),
        Cloud(x: 0.22, y: 0.05, rx: 0.64, ry: 0.15, color: (0.7, 0.22, 0.32), opacity: 0.4),
        Cloud(x: 0.98, y: 0.1, rx: 0.6, ry: 0.17, color: (0.52, 0.27, 0.13), opacity: 0.4),
        Cloud(x: 0.97, y: 0.62, rx: 0.58, ry: 0.22, color: (0.56, 0.09, 0.2), opacity: 0.52),
        Cloud(x: 0.4, y: 0.92, rx: 0.74, ry: 0.18, color: (0.5, 0.12, 0.2), opacity: 0.48),
        // Wine glow through the middle for depth.
        Cloud(x: 0.55, y: 0.5, rx: 0.48, ry: 0.2, color: (0.78, 0.26, 0.36), opacity: 0.26),
        Cloud(x: 0.36, y: 0.24, rx: 0.4, ry: 0.11, color: (0.8, 0.32, 0.4), opacity: 0.2)
    ]

    /// Draws the clouds with a wide Gaussian blur, so they melt into one another and into the mesh base.
    private static func drawClouds(in context: inout GraphicsContext, size: CGSize, dark: Bool, increased: Bool) {
        let fade = increased ? 0.4 : 1.0, w = size.width, h = size.height
        context.addFilter(.blur(radius: w * 0.2))
        for cloud in dark ? darkClouds : lightClouds {
            let rect = CGRect(x: (cloud.x - cloud.rx) * w, y: (cloud.y - cloud.ry) * h, width: cloud.rx * 2 * w, height: cloud.ry * 2 * h)
            context.fill(Path(ellipseIn: rect), with: .color(color(cloud.color).opacity(cloud.opacity * fade)))
        }
    }

    /// Secondary text drawn directly on the field. The translucent system secondary label falls below 4.5:1 on both fields
    /// (about 2.3:1 in Light), so it is an opaque warm grey instead: dark in Light, light in Dark.
    static func secondaryText(_ scheme: ColorScheme, increasedContrast: Bool) -> (red: Double, green: Double, blue: Double) {
        switch (scheme, increasedContrast) {
        case (.dark, false): (0.84, 0.79, 0.8)
        case (.dark, true): (0.92, 0.89, 0.9)
        case (_, false): (0.22, 0.16, 0.16)
        case (_, true): (0.16, 0.11, 0.11)
        }
    }
}

/// Secondary style for text that sits directly on the ambient background (not inside rows or cards).
struct AmbientSecondaryStyle: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> Color {
        let color = AmbientBackground.secondaryText(environment.colorScheme, increasedContrast: environment.colorSchemeContrast == .increased)
        return Color(red: color.red, green: color.green, blue: color.blue)
    }
}

extension ShapeStyle where Self == AmbientSecondaryStyle {
    static var ambientSecondary: AmbientSecondaryStyle { AmbientSecondaryStyle() }
}

extension View {
    /// Ambient background for an ordinary navigation root; lets List and Form content show it while rows stay native.
    func ambientScreenBackground() -> some View {
        scrollContentBackground(.hidden)
            .containerBackground(for: .navigation) { AmbientBackground() }
    }
}
