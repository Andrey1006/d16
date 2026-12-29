import SwiftUI

struct MNEmptyRoom: View {
    let mnArtName: String
    let mnEmoji: String
    let mnTitleKey: String
    let mnTextKey: String
    let mnButtonKey: String
    let mnOnTap: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            MNArt(mnName: mnArtName, mnEmoji: mnEmoji, mnHeight: MNMetric.mnFit(190))
            Text(LocalizedStringKey(mnTitleKey))
                .font(MNType.mnTitle)
                .foregroundColor(MNPaint.mnInk)
            Text(LocalizedStringKey(mnTextKey))
                .font(MNType.mnBody)
                .foregroundColor(MNPaint.mnInkSoft)
                .padding(.bottom, MNMetric.mnFit(8))
            Button {
                mnOnTap()
            } label: {
                Text(LocalizedStringKey(mnButtonKey))
            }
            .buttonStyle(MNInkButtonStyle())
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, MNMetric.mnEdge)
    }
}

struct MNNoStay: View {
    @EnvironmentObject private var mnStore: MNStore

    var body: some View {
        MNEmptyRoom(mnArtName: "artemptyroom", mnEmoji: "🗝️", mnTitleKey: "nostay.title.text", mnTextKey: "nostay.body.text", mnButtonKey: "nostay.checkin.button") {
            mnStore.mnCheckinDraft = mnStore.mnFreshDraft()
        }
        .frame(maxHeight: .infinity)
        .padding(.bottom, MNMetric.mnBarClearance)
    }
}
