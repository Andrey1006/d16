import SwiftUI

struct MNVerdictView: View {
    @EnvironmentObject private var mnStore: MNStore
    @State private var mnVerdict = MNVerdict.mnReturn
    @State private var mnNote = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            if let mnStay = mnStore.mnCurrentStay {
                VStack(spacing: 18) {
                    MNScreenTitle(mnTitleKey: "verdict.screen.title", mnTextKey: "verdict.screen.text")
                    MNDoorHanger(mnVerdict: $mnVerdict)
                    MNField(mnTitleKey: "field.verdict.title", mnPlaceholderKey: "field.verdict.placeholder", mnText: $mnNote)
                    mnSummary(mnStay)
                    Button {
                        mnHandIn()
                    } label: {
                        Text("verdict.finish.button")
                    }
                    .buttonStyle(MNInkButtonStyle())
                }
                .padding(.horizontal, MNMetric.mnEdge)
                .padding(.bottom, MNMetric.mnFit(24))
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func mnSummary(_ mnStay: MNStay) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: String(format: MNWords.mnLine("verdict.bar.text"), MNWords.mnMoney(mnStay.mnBarTotal, currency: mnStay.mnCurrency)))
                .font(MNType.mnBodyBold)
                .foregroundColor(MNPaint.mnInk)
            if (mnStay.mnUnpackedStashes.isEmpty == false) {
                Text(verbatim: MNWords.mnCount(mnStay.mnUnpackedStashes.count, one: "verdict.stash.one", many: "verdict.stash.many"))
                    .font(MNType.mnBodyBold)
                    .foregroundColor(MNPaint.mnRoseDeep)
            }
        }
        .mnTile(MNPaint.mnFrost)
    }

    private func mnHandIn() {
        MNTouch.mnSuccess()
        mnStore.mnHandInKey(verdict: mnVerdict, note: MNWords.mnTrimmed(mnNote))
        mnStore.mnSelectedTab = MNTab.mnTrips
    }
}
