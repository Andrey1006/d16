import SwiftUI

struct MNInkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var mnIsEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(MNType.mnBodyBold)
            .foregroundColor(configuration.isPressed ? MNPaint.mnInk : MNPaint.mnFrost)
            .frame(maxWidth: .infinity, minHeight: MNMetric.mnButtonHeight)
            .background(configuration.isPressed ? MNPaint.mnButter : MNPaint.mnInk)
            .clipShape(Capsule())
            .opacity(mnIsEnabled ? 1 : 0.35)
    }
}

struct MNSoftButtonStyle: ButtonStyle {
    let mnPaint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(MNType.mnBodyBold)
            .foregroundColor(configuration.isPressed ? MNPaint.mnFrost : MNPaint.mnInk)
            .frame(maxWidth: .infinity, minHeight: MNMetric.mnButtonHeight)
            .background(configuration.isPressed ? MNPaint.mnInk : mnPaint)
            .clipShape(Capsule())
    }
}

struct MNTileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}
