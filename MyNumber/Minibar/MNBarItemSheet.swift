import SwiftUI

struct MNBarItemSheet: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.dismiss) private var mnDismiss
    @State private var mnItem: MNBarItem
    @State private var mnPriceText: String
    private let mnCurrency: String

    private let mnEmojis = ["🍬", "💧", "🥤", "🧃", "🥛", "🥜", "🍫", "🍪", "🥨", "🧀", "🍓", "🪥"]

    init(mnItem: MNBarItem, mnCurrency: String) {
        _mnItem = State(initialValue: mnItem)
        _mnPriceText = State(initialValue: mnItem.mnPrice == 0 ? "" : String(format: "%.2f", mnItem.mnPrice))
        self.mnCurrency = mnCurrency
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                MNSheetTitle(mnTitleKey: mnIsKnown ? "baritem.edit.title" : "baritem.new.title") {
                    mnDismiss()
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(mnEmojis, id: \.self) { mnEmoji in
                            MNChoicePill(mnTitle: mnEmoji, mnIsChosen: mnItem.mnEmoji == mnEmoji) {
                                mnItem.mnEmoji = mnEmoji
                            }
                        }
                    }
                }
                MNField(mnTitleKey: "field.baritem.title", mnPlaceholderKey: "field.baritem.placeholder", mnText: $mnItem.mnTitle)
                MNField(mnTitleKey: "field.price.title", mnPlaceholderKey: "field.price.placeholder", mnText: $mnPriceText, mnKeyboard: .decimalPad)
                Text(verbatim: String(format: MNWords.mnLine("baritem.currency.text"), mnCurrency))
                    .font(MNType.mnSmall)
                    .foregroundColor(MNPaint.mnInkSoft)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, MNMetric.mnFit(22))
                    .padding(.top, -10)
                MNPillSwitch(mnTitleKey: "baritem.missing.switch", mnIsOn: mnItem.mnWasMissing) {
                    mnItem.mnWasMissing.toggle()
                }
                Button {
                    mnKeep()
                } label: {
                    Text("common.save.button")
                }
                .buttonStyle(MNInkButtonStyle())
                .disabled(MNWords.mnTrimmed(mnItem.mnTitle).isEmpty)
                if (mnIsKnown == true) {
                    Button {
                        mnRemove()
                    } label: {
                        Text("baritem.remove.button")
                    }
                    .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnRose))
                }
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnFit(24))
        }
        .scrollDismissesKeyboard(.interactively)
        .background(MNPaint.mnPowder.ignoresSafeArea())
    }

    private var mnIsKnown: Bool {
        return mnPlace(in: mnStore.mnCurrentStay) != nil
    }

    private func mnPlace(in mnStay: MNStay?) -> Int? {
        return mnStay?.mnBar.firstIndex { mnKnown in
            mnKnown.id == mnItem.id
        }
    }

    private func mnKeep() {
        if var mnStay = mnStore.mnCurrentStay {
            mnItem.mnTitle = MNWords.mnTrimmed(mnItem.mnTitle)
            mnItem.mnPrice = MNWords.mnPrice(from: mnPriceText)
            if (mnItem.mnWasMissing == true) {
                mnItem.mnTaken = 0
            }
            if let mnIndex = mnPlace(in: mnStay) {
                mnStay.mnBar[mnIndex] = mnItem
            } else {
                mnStay.mnBar.append(mnItem)
            }
            mnStore.mnKeepStay(mnStay)
            MNTouch.mnLatch()
        }
        mnDismiss()
    }

    private func mnRemove() {
        if var mnStay = mnStore.mnCurrentStay {
            if let mnIndex = mnPlace(in: mnStay) {
                mnStay.mnBar.remove(at: mnIndex)
                mnStore.mnKeepStay(mnStay)
            }
        }
        mnDismiss()
    }
}
