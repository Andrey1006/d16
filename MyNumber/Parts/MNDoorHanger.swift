import SwiftUI

struct MNDoorHanger: View {
    @Binding var mnVerdict: Int
    @State private var mnTwist: Double = 0

    private let mnDegreesPerPoint = 0.75

    var body: some View {
        let mnAngle = (mnVerdict == MNVerdict.mnNever ? 180 : 0) + mnTwist
        let mnShowsBack = cos(mnAngle * .pi / 180) < 0
        VStack(spacing: 10) {
            mnSide(mnShowsBack: mnShowsBack)
                .rotation3DEffect(.degrees(mnShowsBack ? 180 : 0), axis: (x: 0, y: 1, z: 0))
                .rotation3DEffect(.degrees(mnAngle), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
                .contentShape(Rectangle())
                .onTapGesture {
                    mnTurn()
                }
                .gesture(mnTwistDrag)
            Text("hanger.flip.hint")
                .font(MNType.mnSmall)
                .foregroundColor(MNPaint.mnInkSoft)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("hanger.flip.hint"))
        .accessibilityValue(Text(LocalizedStringKey(mnShowsBack ? "hanger.never.title" : "hanger.return.title")))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            mnTurn()
        }
    }

    private func mnSide(mnShowsBack: Bool) -> some View {
        VStack(spacing: 10) {
            MNArt(mnName: mnShowsBack ? "arthangernever" : "arthangerreturn", mnEmoji: mnShowsBack ? "🙅" : "💚", mnHeight: MNMetric.mnFit(110))
            Text(LocalizedStringKey(mnShowsBack ? "hanger.never.title" : "hanger.return.title"))
                .font(MNType.mnTitle)
                .foregroundColor(MNPaint.mnInk)
                .multilineTextAlignment(.center)
        }
        .padding(.top, MNMetric.mnFit(84))
        .frame(width: MNMetric.mnFit(190), height: MNMetric.mnFit(330))
        .background {
            MNHangerShape(mnHoleRatio: 0.38)
                .fill(mnShowsBack ? MNPaint.mnRose : MNPaint.mnPistachio, style: FillStyle(eoFill: true))
        }
    }

    private var mnTwistDrag: some Gesture {
        DragGesture(minimumDistance: 15)
            .onChanged { mnPull in
                mnTwist = min(max(mnPull.translation.width * mnDegreesPerPoint, -180), 180)
            }
            .onEnded { mnPull in
                let mnIsTurned = (abs(mnTwist) > 90)
                mnTwist = 0
                if (mnIsTurned == true) {
                    mnTurn()
                }
            }
    }

    private func mnTurn() {
        mnVerdict = (mnVerdict == MNVerdict.mnNever) ? MNVerdict.mnReturn : MNVerdict.mnNever
        MNTouch.mnLatch()
    }
}
