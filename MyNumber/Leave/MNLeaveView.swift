import SwiftUI

struct MNLeaveView: View {
    @EnvironmentObject private var mnStore: MNStore
    @Binding var mnPath: NavigationPath

    var body: some View {
        if let mnStay = mnStore.mnCurrentStay {
            VStack(spacing: 12) {
                MNScreenTitle(mnTitleKey: "leave.screen.title", mnTextKey: "leave.screen.text")
                if (mnStay.mnIsSweepComplete == true) {
                    mnDone
                } else {
                    MNTorchPlan(mnStay: mnStay, mnOnSweep: mnMarkSwept, mnOnPack: mnPack)
                    mnFooter(mnStay)
                }
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnBarClearance - 14)
        } else {
            MNNoStay()
        }
    }

    private var mnDone: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 0)
            MNArt(mnName: "artsweepdone", mnEmoji: "🧳", mnHeight: MNMetric.mnFit(220))
            Text("leave.done.title")
                .font(MNType.mnTitle)
                .foregroundColor(MNPaint.mnInk)
            Text("leave.done.text")
                .font(MNType.mnBody)
                .foregroundColor(MNPaint.mnInkSoft)
            Spacer(minLength: 0)
            Button {
                mnGoToVerdict()
            } label: {
                Text("leave.key.button")
            }
            .buttonStyle(MNInkButtonStyle())
            Button {
                mnStartAgain()
            } label: {
                Text("leave.again.button")
            }
            .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnFrost))
        }
        .multilineTextAlignment(.center)
        .padding(.bottom, MNMetric.mnFit(8))
    }

    private func mnFooter(_ mnStay: MNStay) -> some View {
        let mnWaiting = mnStay.mnUnpackedStashes.filter { mnStash in
            mnStay.mnSweptZones.contains(mnStash.mnZone)
        }
        return VStack(spacing: 10) {
            Group {
                if let mnStash = mnWaiting.first {
                    Text(verbatim: String(format: MNWords.mnLine("leave.waiting.text"), mnStash.mnEmoji, mnStash.mnTitle))
                } else if let mnZone = mnStay.mnSweptZones.last {
                    Text(LocalizedStringKey(MNZone.mnHintKey(mnZone)))
                } else {
                    Text("leave.start.hint")
                }
            }
            .font(MNType.mnSmall)
            .foregroundColor(MNPaint.mnInk)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, minHeight: MNMetric.mnFit(52))
            .padding(.horizontal, MNMetric.mnFit(20))
            .background(MNPaint.mnButter)
            .clipShape(Capsule())
            Button {
                mnGoToVerdict()
            } label: {
                Text("leave.skip.button")
                    .font(MNType.mnSmall)
                    .foregroundColor(MNPaint.mnInkSoft)
                    .frame(maxWidth: .infinity, minHeight: MNMetric.mnFit(44))
                    .contentShape(Rectangle())
            }
            .buttonStyle(MNTileButtonStyle())
        }
    }

    private func mnGoToVerdict() {
        mnPath.append(MNRoute(mnPlace: MNRoute.mnVerdict))
    }

    private func mnMarkSwept(_ mnZone: Int) {
        if var mnStay = mnStore.mnCurrentStay {
            if (mnStay.mnSweptZones.contains(mnZone) == false) {
                mnStay.mnSweptZones.append(mnZone)
                mnStore.mnKeepStay(mnStay)
                mnCelebrate(mnStay)
            }
        }
    }

    private func mnPack(_ mnStash: MNStash) {
        if var mnStay = mnStore.mnCurrentStay {
            if let mnPlace = mnStay.mnStashes.firstIndex(where: { mnKnown in
                mnKnown.id == mnStash.id
            }) {
                mnStay.mnStashes[mnPlace].mnIsPacked = true
                mnStore.mnKeepStay(mnStay)
                mnCelebrate(mnStay)
            }
        }
    }

    private func mnCelebrate(_ mnStay: MNStay) {
        if (mnStay.mnIsSweepComplete == true) {
            MNTouch.mnSuccess()
        } else {
            MNTouch.mnThreshold()
        }
    }

    private func mnStartAgain() {
        if var mnStay = mnStore.mnCurrentStay {
            mnStay.mnSweptZones = []
            mnStay.mnStashes = mnStay.mnStashes.map { mnStash in
                var mnHidden = mnStash
                mnHidden.mnIsPacked = false
                return mnHidden
            }
            mnStore.mnKeepStay(mnStay)
        }
    }
}
