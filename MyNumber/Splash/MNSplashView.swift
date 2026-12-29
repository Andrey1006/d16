import SwiftUI

struct MNSplashView: View {
    @Environment(\.accessibilityReduceMotion) private var mnPrefersStillness
    @State private var mnStart = Date()

    private let mnLength = 3.0
    private let mnLightsOn = 1.45
    private let mnKeyDrop = 1.75
    private let mnRoomPaints = [MNPaint.mnLilac, MNPaint.mnButter, MNPaint.mnRose, MNPaint.mnPistachio, MNPaint.mnFrost, MNPaint.mnRose]

    var body: some View {
        GeometryReader { mnSpace in
            TimelineView(.animation) { mnTimeline in
                mnScene(mnTime: mnPrefersStillness ? mnLength : min(max(mnTimeline.date.timeIntervalSince(mnStart), 0), mnLength), mnSize: mnSpace.size)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            mnStart = Date()
        }
    }

    func mnScene(mnTime: Double, mnSize: CGSize) -> some View {
        ZStack {
            MNPaint.mnPowder
            mnRoom(mnTime: mnTime, mnSize: mnSize)
            mnDarkness(mnTime: mnTime, mnSize: mnSize)
            mnKey(mnTime: mnTime, mnSize: mnSize)
            mnGreeting(mnTime: mnTime, mnSize: mnSize)
        }
        .frame(width: mnSize.width, height: mnSize.height)
        .clipped()
    }

    private func mnRoom(mnTime: Double, mnSize: CGSize) -> some View {
        ForEach(MNZone.mnAll, id: \.self) { mnZone in
            let mnFrame = MNZone.mnFrame(mnZone, in: mnSize)
            let mnLeaving = mnProgress(mnTime, from: mnKeyDrop - 0.05 + Double(mnZone) * 0.04, lasting: 0.4)
            RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous)
                .fill(mnRoomPaints[mnZone])
                .overlay {
                    Text(verbatim: MNZone.mnEmoji(mnZone))
                        .font(MNType.mnRoomNumber)
                }
                .frame(width: mnFrame.width, height: mnFrame.height)
                .scaleEffect(1 - mnLeaving)
                .position(x: mnFrame.midX, y: mnFrame.midY)
        }
        .accessibilityHidden(true)
    }

    private func mnDarkness(mnTime: Double, mnSize: CGSize) -> some View {
        let mnIgnition = mnProgress(mnTime, from: 0.1, lasting: 0.3)
        let mnFlood = pow(mnProgress(mnTime, from: mnLightsOn, lasting: 0.45), 2)
        let mnRadius = MNMetric.mnTorchRadius * 1.9 * mnIgnition + hypot(mnSize.width, mnSize.height) * 1.4 * mnFlood
        return ZStack {
            MNPaint.mnDusk
            Circle()
                .fill(RadialGradient(stops: [Gradient.Stop(color: MNPaint.mnInk, location: 0.75), Gradient.Stop(color: MNPaint.mnClear, location: 1)], center: .center, startRadius: 0, endRadius: max(mnRadius, 1)))
                .frame(width: mnRadius * 2, height: mnRadius * 2)
                .position(mnBeamPoint(mnTime: min(mnTime, mnLightsOn), mnSize: mnSize))
                .blendMode(.destinationOut)
        }
        .compositingGroup()
        .opacity(mnFlood == 1 ? 0 : 1)
    }

    private func mnKey(mnTime: Double, mnSize: CGSize) -> some View {
        let mnFalling = mnProgress(mnTime, from: mnKeyDrop, lasting: 0.4)
        let mnSwingTime = max(mnTime - mnKeyDrop, 0)
        let mnSwing = 24 * exp(-2.4 * mnSwingTime) * cos(8.5 * mnSwingTime)
        let mnCord = mnSize.height * 0.28
        let mnTagWidth = MNMetric.mnFit(190)
        return VStack(spacing: 0) {
            Capsule()
                .fill(MNPaint.mnInk)
                .frame(width: MNMetric.mnFit(6), height: mnCord + mnTagWidth * 0.2)
                .padding(.bottom, -mnTagWidth * 0.2)
                .zIndex(1)
            MNHangerShape(mnHoleRatio: 0.3)
                .fill(MNPaint.mnLilac, style: FillStyle(eoFill: true))
                .frame(width: mnTagWidth, height: mnTagWidth * 1.6)
                .overlay {
                    MNArt(mnName: "artkeytag", mnEmoji: "🗝️", mnHeight: mnTagWidth * 0.75)
                        .padding(.top, mnTagWidth * 0.4)
                }
        }
        .rotationEffect(.degrees(mnSwing), anchor: .top)
        .frame(maxHeight: .infinity, alignment: .top)
        .offset(y: -mnSize.height * (1 - mnFalling))
        .accessibilityHidden(true)
    }

    private func mnGreeting(mnTime: Double, mnSize: CGSize) -> some View {
        let mnArrival = mnProgress(mnTime, from: 2.15, lasting: 0.4)
        return Text("splash.ready.text")
            .font(MNType.mnTitle)
            .foregroundColor(MNPaint.mnInk)
            .opacity(mnArrival)
            .position(x: mnSize.width / 2, y: mnSize.height * 0.8 + MNMetric.mnFit(30) * (1 - mnArrival))
    }

    private func mnBeamPoint(mnTime: Double, mnSize: CGSize) -> CGPoint {
        let mnShare = mnTime / mnLightsOn
        return CGPoint(x: mnSize.width * (0.5 + 0.3 * sin(mnShare * .pi * 2.5)), y: mnSize.height * (0.85 - 0.65 * mnShare))
    }

    private func mnProgress(_ mnTime: Double, from: Double, lasting: Double) -> Double {
        let mnShare = min(max((mnTime - from) / lasting, 0), 1)
        return 1 - pow(1 - mnShare, 3)
    }
}
