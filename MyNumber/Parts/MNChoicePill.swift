import SwiftUI

struct MNChoicePill: View {
    let mnTitle: String
    let mnIsChosen: Bool
    let mnOnChoose: () -> Void

    var body: some View {
        Button {
            mnOnChoose()
            MNTouch.mnTick()
        } label: {
            Text(verbatim: mnTitle)
                .font(MNType.mnSmall)
                .foregroundColor(mnIsChosen ? MNPaint.mnFrost : MNPaint.mnInk)
                .padding(.horizontal, MNMetric.mnFit(16))
                .frame(minWidth: MNMetric.mnFit(48), minHeight: MNMetric.mnFit(44))
                .background(mnIsChosen ? MNPaint.mnInk : MNPaint.mnFrost)
                .clipShape(Capsule())
        }
        .buttonStyle(MNTileButtonStyle())
        .accessibilityAddTraits(mnIsChosen ? .isSelected : [])
    }
}

struct MNZonePicker: View {
    @Binding var mnZone: Int

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
            ForEach(MNZone.mnAll, id: \.self) { mnOption in
                Button {
                    mnZone = mnOption
                    MNTouch.mnTick()
                } label: {
                    HStack(spacing: 6) {
                        Text(verbatim: MNZone.mnEmoji(mnOption))
                        Text(LocalizedStringKey(MNZone.mnTitleKey(mnOption)))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .font(MNType.mnSmall)
                    .foregroundColor(mnZone == mnOption ? MNPaint.mnFrost : MNPaint.mnInk)
                    .padding(.horizontal, MNMetric.mnFit(12))
                    .frame(maxWidth: .infinity, minHeight: MNMetric.mnFit(48))
                    .background(mnZone == mnOption ? MNPaint.mnInk : MNPaint.mnFrost)
                    .clipShape(Capsule())
                }
                .buttonStyle(MNTileButtonStyle())
                .accessibilityAddTraits(mnZone == mnOption ? .isSelected : [])
            }
        }
    }
}
