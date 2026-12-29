import SwiftUI

struct MNMinibarView: View {
    @EnvironmentObject private var mnStore: MNStore
    @State private var mnOpenedItem: MNBarItem?

    var body: some View {
        if let mnStay = mnStore.mnCurrentStay {
            ScrollView(showsIndicators: false) {
                VStack(spacing: MNMetric.mnGap) {
                    MNScreenTitle(mnTitleKey: "minibar.screen.title", mnTextKey: "minibar.screen.text")
                    MNFridge(mnStay: mnStay, mnOnTake: mnTake, mnOnOpen: mnOpen)
                        .zIndex(1)
                    mnReceipt(mnStay)
                }
                .padding(.horizontal, MNMetric.mnEdge)
                .padding(.bottom, MNMetric.mnBarClearance)
            }
            .sheet(item: $mnOpenedItem) { mnItem in
                MNBarItemSheet(mnItem: mnItem, mnCurrency: mnStay.mnCurrency)
            }
        } else {
            MNNoStay()
        }
    }

    private func mnReceipt(_ mnStay: MNStay) -> some View {
        let mnTakenItems = mnStay.mnBar.filter { mnItem in
            mnItem.mnTaken > 0
        }
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("minibar.receipt.title")
                    .font(MNType.mnSmall)
                    .foregroundColor(MNPaint.mnInkSoft)
                Spacer()
                Text(verbatim: MNWords.mnMoney(mnStay.mnBarTotal, currency: mnStay.mnCurrency))
                    .font(MNType.mnTitle)
                    .foregroundColor(MNPaint.mnInk)
            }
            if (mnTakenItems.isEmpty == true) {
                Text("minibar.receipt.empty")
                    .font(MNType.mnBody)
                    .foregroundColor(MNPaint.mnInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(mnTakenItems) { mnItem in
                HStack(spacing: 10) {
                    Text(verbatim: mnItem.mnEmoji + " " + mnItem.mnTitle)
                        .font(MNType.mnBodyBold)
                        .foregroundColor(MNPaint.mnInk)
                        .lineLimit(1)
                    Spacer()
                    Text(verbatim: "× " + String(mnItem.mnTaken))
                        .font(MNType.mnBodyBold)
                        .foregroundColor(MNPaint.mnInk)
                    Button {
                        mnPutBack(mnItem)
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                            .font(MNType.mnSmall)
                            .foregroundColor(MNPaint.mnInk)
                            .frame(width: MNMetric.mnFit(44), height: MNMetric.mnFit(44))
                            .background(MNPaint.mnButter)
                            .clipShape(Circle())
                    }
                    .buttonStyle(MNTileButtonStyle())
                    .accessibilityLabel(Text("minibar.putback.button"))
                }
            }
            if (mnStay.mnUnpricedCount > 0) {
                Text(verbatim: MNWords.mnCount(mnStay.mnUnpricedCount, one: "minibar.unpriced.one", many: "minibar.unpriced.many"))
                    .font(MNType.mnSmall)
                    .foregroundColor(MNPaint.mnRoseDeep)
            }
        }
        .mnTile(MNPaint.mnFrost)
    }

    private func mnOpen(_ mnItem: MNBarItem) {
        mnOpenedItem = mnItem
    }

    private func mnTake(_ mnItem: MNBarItem) {
        if (mnItem.mnWasMissing == true) {
            MNTouch.mnRefusal()
            return
        }
        mnChange(mnItem, by: 1)
        MNTouch.mnLatch()
    }

    private func mnPutBack(_ mnItem: MNBarItem) {
        mnChange(mnItem, by: -1)
        MNTouch.mnTick()
    }

    private func mnChange(_ mnItem: MNBarItem, by mnAmount: Int) {
        if var mnStay = mnStore.mnCurrentStay {
            if let mnPlace = mnStay.mnBar.firstIndex(where: { mnKnown in
                mnKnown.id == mnItem.id
            }) {
                mnStay.mnBar[mnPlace].mnTaken = max(mnStay.mnBar[mnPlace].mnTaken + mnAmount, 0)
                mnStore.mnKeepStay(mnStay)
            }
        }
    }
}
