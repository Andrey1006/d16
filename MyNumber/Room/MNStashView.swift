import SwiftUI

struct MNStashView: View {
    @EnvironmentObject private var mnStore: MNStore
    @State private var mnIsAdding = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: MNMetric.mnGap) {
                if let mnStay = mnStore.mnCurrentStay {
                    if (mnStay.mnStashes.isEmpty == true) {
                        MNEmptyRoom(mnArtName: "artemptystash", mnEmoji: "🧦", mnTitleKey: "stash.empty.title", mnTextKey: "stash.empty.text", mnButtonKey: "stash.add.button") {
                            mnIsAdding = true
                        }
                        .padding(.top, MNMetric.mnFit(40))
                        .padding(.horizontal, -MNMetric.mnEdge)
                    } else {
                        MNScreenTitle(mnTitleKey: "stash.screen.title", mnTextKey: "stash.screen.text")
                        ForEach(mnStay.mnStashes) { mnStash in
                            mnStashRow(mnStash)
                        }
                        Button {
                            mnIsAdding = true
                        } label: {
                            Text("stash.add.button")
                        }
                        .buttonStyle(MNInkButtonStyle())
                        .padding(.top, MNMetric.mnFit(8))
                    }
                }
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnFit(24))
        }
        .sheet(isPresented: $mnIsAdding) {
            MNStashSheet()
        }
    }

    private func mnStashRow(_ mnStash: MNStash) -> some View {
        HStack(spacing: 12) {
            Text(verbatim: mnStash.mnEmoji)
                .font(MNType.mnTitle)
                .frame(width: MNMetric.mnFit(56), height: MNMetric.mnFit(56))
                .background(MNPaint.mnButter)
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: mnStash.mnTitle)
                    .font(MNType.mnBodyBold)
                    .foregroundColor(MNPaint.mnInk)
                Text(LocalizedStringKey(mnStash.mnIsPacked ? "stash.packed.label" : MNZone.mnTitleKey(mnStash.mnZone)))
                    .font(MNType.mnSmall)
                    .foregroundColor(mnStash.mnIsPacked ? MNPaint.mnPistachioDeep : MNPaint.mnInkSoft)
            }
            Spacer()
            Button {
                mnRemove(mnStash)
            } label: {
                Image(systemName: "trash.fill")
                    .font(MNType.mnBody)
                    .foregroundColor(MNPaint.mnRoseDeep)
                    .frame(width: MNMetric.mnFit(48), height: MNMetric.mnFit(48))
            }
            .buttonStyle(MNTileButtonStyle())
            .accessibilityLabel(Text("common.delete.button"))
        }
        .padding(MNMetric.mnFit(10))
        .background(MNPaint.mnFrost)
        .clipShape(Capsule())
    }

    private func mnRemove(_ mnStash: MNStash) {
        if var mnStay = mnStore.mnCurrentStay {
            mnStay.mnStashes.removeAll { mnKnown in
                mnKnown.id == mnStash.id
            }
            mnStore.mnKeepStay(mnStay)
        }
    }
}

struct MNStashSheet: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.dismiss) private var mnDismiss
    @State private var mnStash = MNStash()

    private let mnIdeaKeys = ["stash.idea.passport", "stash.idea.charger", "stash.idea.jewellery", "stash.idea.laptop", "stash.idea.cash", "stash.idea.toiletries", "stash.idea.clothes", "stash.idea.glasses"]
    private let mnIdeaEmojis = ["🛂", "🔌", "💍", "💻", "💶", "🧴", "👕", "👓"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                MNSheetTitle(mnTitleKey: "stash.sheet.title") {
                    mnDismiss()
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(0..<mnIdeaKeys.count, id: \.self) { mnIndex in
                        mnIdeaButton(mnIndex)
                    }
                }
                MNField(mnTitleKey: "field.stash.title", mnPlaceholderKey: "field.stash.placeholder", mnText: $mnStash.mnTitle)
                MNZonePicker(mnZone: $mnStash.mnZone)
                Button {
                    mnKeep()
                } label: {
                    Text("common.save.button")
                }
                .buttonStyle(MNInkButtonStyle())
                .disabled(MNWords.mnTrimmed(mnStash.mnTitle).isEmpty)
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnFit(24))
        }
        .scrollDismissesKeyboard(.interactively)
        .background(MNPaint.mnPowder.ignoresSafeArea())
    }

    private func mnIdeaButton(_ mnIndex: Int) -> some View {
        Button {
            mnStash.mnEmoji = mnIdeaEmojis[mnIndex]
            mnStash.mnTitle = MNWords.mnLine(mnIdeaKeys[mnIndex])
            MNTouch.mnTick()
        } label: {
            Text(verbatim: mnIdeaEmojis[mnIndex])
                .font(MNType.mnTitle)
                .frame(maxWidth: .infinity, minHeight: MNMetric.mnFit(64))
                .background(mnStash.mnEmoji == mnIdeaEmojis[mnIndex] ? MNPaint.mnButter : MNPaint.mnFrost)
                .clipShape(Capsule())
        }
        .buttonStyle(MNTileButtonStyle())
        .accessibilityLabel(Text(LocalizedStringKey(mnIdeaKeys[mnIndex])))
    }

    private func mnKeep() {
        if var mnStay = mnStore.mnCurrentStay {
            mnStash.mnTitle = MNWords.mnTrimmed(mnStash.mnTitle)
            mnStay.mnStashes.append(mnStash)
            mnStay.mnSweptZones.removeAll { mnZone in
                mnZone == mnStash.mnZone
            }
            mnStore.mnKeepStay(mnStay)
            MNTouch.mnLatch()
        }
        mnDismiss()
    }
}
