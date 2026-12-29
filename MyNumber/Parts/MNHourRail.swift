import SwiftUI

struct MNHourRail: View {
    let mnTitleKey: String
    let mnPaint: Color
    @Binding var mnMinute: Int
    @State private var mnGrabbedMinute: Int?

    private let mnQuarter = 15
    private let mnPointsPerQuarter: CGFloat = 14
    private let mnLastQuarter = 1425

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(LocalizedStringKey(mnTitleKey))
                .font(MNType.mnSmall)
                .foregroundColor(MNPaint.mnInkSoft)
                .padding(.leading, MNMetric.mnFit(22))
            HStack(spacing: 0) {
                mnStepButton(mnSymbol: "minus", mnStep: -mnQuarter)
                VStack(spacing: 6) {
                    Text(verbatim: MNClock.mnTimeText(minute: mnMinute))
                        .font(MNType.mnTitle)
                        .foregroundColor(MNPaint.mnInk)
                    mnNotches
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .gesture(mnDrag)
                mnStepButton(mnSymbol: "plus", mnStep: mnQuarter)
            }
            .padding(MNMetric.mnFit(8))
            .background(mnPaint)
            .clipShape(Capsule())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringKey(mnTitleKey)))
        .accessibilityValue(Text(verbatim: MNClock.mnTimeText(minute: mnMinute)))
        .accessibilityAdjustableAction { mnDirection in
            mnMove(to: mnMinute + (mnDirection == .increment ? mnQuarter : -mnQuarter))
        }
    }

    private var mnNotches: some View {
        Canvas { mnContext, mnSize in
            let mnShift = CGFloat(mnMinute) / CGFloat(mnQuarter) * mnPointsPerQuarter
            for mnIndex in 0...(mnLastQuarter / mnQuarter) {
                let mnX = mnSize.width / 2 + CGFloat(mnIndex) * mnPointsPerQuarter - mnShift
                if (mnX > 0 && mnX < mnSize.width) {
                    let mnHeight = (mnIndex % 4 == 0) ? mnSize.height : mnSize.height * 0.5
                    let mnIsCurrent = (mnIndex * mnQuarter == mnMinute)
                    let mnNotch = CGRect(x: mnX - 1.5, y: (mnSize.height - mnHeight) / 2, width: 3, height: mnHeight)
                    mnContext.fill(Path(roundedRect: mnNotch, cornerRadius: 1.5), with: .color(MNPaint.mnInk.opacity(mnIsCurrent ? 1 : 0.25)))
                }
            }
        }
        .frame(height: MNMetric.mnFit(14))
    }

    private var mnDrag: some Gesture {
        DragGesture(minimumDistance: 15)
            .onChanged { mnPull in
                if (mnGrabbedMinute == nil) {
                    mnGrabbedMinute = mnMinute
                }
                if let mnStart = mnGrabbedMinute {
                    mnMove(to: mnStart - Int(mnPull.translation.width / mnPointsPerQuarter) * mnQuarter)
                }
            }
            .onEnded { mnPull in
                mnGrabbedMinute = nil
            }
    }

    private func mnStepButton(mnSymbol: String, mnStep: Int) -> some View {
        Button {
            mnMove(to: mnMinute + mnStep)
        } label: {
            Image(systemName: mnSymbol)
                .font(MNType.mnFigure)
                .foregroundColor(MNPaint.mnInk)
                .frame(width: MNMetric.mnFit(52), height: MNMetric.mnFit(52))
                .background(MNPaint.mnFrost)
                .clipShape(Circle())
        }
        .buttonStyle(MNTileButtonStyle())
    }

    private func mnMove(to mnTarget: Int) {
        let mnAllowed = min(max(mnTarget, 0), mnLastQuarter)
        if (mnAllowed != mnMinute) {
            mnMinute = mnAllowed
            MNTouch.mnTick()
        }
    }
}
