import SwiftUI

struct MNPillSwitch: View {
    let mnTitleKey: String
    let mnIsOn: Bool
    let mnOnFlip: () -> Void

    var body: some View {
        Button {
            mnOnFlip()
            MNTouch.mnTick()
        } label: {
            HStack {
                Text(LocalizedStringKey(mnTitleKey))
                    .font(MNType.mnBodyBold)
                    .foregroundColor(MNPaint.mnInk)
                    .multilineTextAlignment(.leading)
                Spacer()
                Text(LocalizedStringKey(mnIsOn ? "switch.on.label" : "switch.off.label"))
                    .font(MNType.mnSmall)
                    .foregroundColor(mnIsOn ? MNPaint.mnFrost : MNPaint.mnInk)
                    .frame(width: MNMetric.mnFit(58), height: MNMetric.mnFit(40))
                    .background(mnIsOn ? MNPaint.mnInk : MNPaint.mnPowder)
                    .clipShape(Capsule())
            }
            .padding(.leading, MNMetric.mnFit(22))
            .padding(.trailing, MNMetric.mnFit(9))
            .frame(minHeight: MNMetric.mnButtonHeight)
            .background(MNPaint.mnFrost)
            .clipShape(Capsule())
        }
        .buttonStyle(MNTileButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringKey(mnTitleKey)))
        .accessibilityValue(Text(LocalizedStringKey(mnIsOn ? "switch.on.label" : "switch.off.label")))
        .accessibilityAddTraits(.isButton)
    }
}
