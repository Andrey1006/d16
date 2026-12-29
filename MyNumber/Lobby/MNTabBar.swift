import SwiftUI

struct MNTabBar: View {
    @EnvironmentObject private var mnStore: MNStore

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MNTab.mnAll, id: \.self) { mnTab in
                mnTabButton(mnTab)
            }
        }
        .padding(MNMetric.mnFit(6))
        .frame(height: MNMetric.mnBarHeight)
        .background(MNPaint.mnInk)
        .clipShape(Capsule())
        .padding(MNMetric.mnFit(5))
        .background(MNPaint.mnPowder)
        .clipShape(Capsule())
        .padding(.horizontal, MNMetric.mnFit(7))
    }

    private func mnTabButton(_ mnTab: Int) -> some View {
        let mnIsOpen = (mnStore.mnSelectedTab == mnTab)
        return Button {
            if (mnIsOpen == false) {
                mnStore.mnSelectedTab = mnTab
                MNTouch.mnTick()
            }
        } label: {
            VStack(spacing: 3) {
                mnIcon(mnTab)
                    .frame(width: MNMetric.mnFit(24), height: MNMetric.mnFit(24))
                Text(LocalizedStringKey(MNTab.mnTitleKeys[mnTab]))
                    .font(MNType.mnTab)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(mnIsOpen ? MNPaint.mnInk : MNPaint.mnDuskLine)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(mnIsOpen ? MNPaint.mnButter : MNPaint.mnClear)
            .clipShape(Capsule())
            .contentShape(Rectangle())
        }
        .buttonStyle(MNTileButtonStyle())
        .accessibilityAddTraits(mnIsOpen ? .isSelected : [])
    }

    @ViewBuilder
    private func mnIcon(_ mnTab: Int) -> some View {
        if let mnPicture = UIImage(named: MNTab.mnArtNames[mnTab]) {
            Image(uiImage: mnPicture)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: MNTab.mnSymbols[mnTab])
                .font(MNType.mnBodyBold)
        }
    }
}
