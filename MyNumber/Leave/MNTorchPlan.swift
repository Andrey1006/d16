import SwiftUI

struct MNTorchPlan: View {
    let mnStay: MNStay
    let mnOnSweep: (Int) -> Void
    let mnOnPack: (MNStash) -> Void
    @State private var mnBeam: CGPoint?
    @State private var mnLitCells: [Int : Set<Int>] = [:]

    private let mnBeamRadius = MNMetric.mnTorchRadius
    private let mnColumns = 6
    private let mnRows = 5
    private let mnEnoughLight = 0.7
    private let mnZonePaints = [MNPaint.mnLilac, MNPaint.mnButter, MNPaint.mnRose, MNPaint.mnPistachio, MNPaint.mnFrost, MNPaint.mnButter]

    var body: some View {
        GeometryReader { mnSpace in
            ZStack {
                mnFurniture(mnSize: mnSpace.size)
                mnDarkness(mnSize: mnSpace.size)
                    .contentShape(Rectangle())
                    .gesture(mnTorchDrag(mnSize: mnSpace.size))
                mnLabels(mnSize: mnSpace.size)
            }
        }
        .background(MNPaint.mnDusk)
        .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous))
    }

    private func mnFurniture(mnSize: CGSize) -> some View {
        ForEach(MNZone.mnAll, id: \.self) { mnZone in
            let mnFrame = MNZone.mnFrame(mnZone, in: mnSize)
            RoundedRectangle(cornerRadius: MNMetric.mnPhotoRadius, style: .continuous)
                .fill(mnZonePaints[mnZone])
                .overlay {
                    Text(verbatim: MNZone.mnEmoji(mnZone))
                        .font(MNType.mnHuge)
                        .opacity(mnHiddenThings(mnZone).isEmpty ? 1 : 0)
                        .padding(.bottom, MNMetric.mnFit(14))
                }
                .frame(width: mnFrame.width, height: mnFrame.height)
                .position(x: mnFrame.midX, y: mnFrame.midY)
        }
        .accessibilityHidden(true)
    }

    private func mnDarkness(mnSize: CGSize) -> some View {
        ZStack {
            MNPaint.mnDusk
            ForEach(mnStay.mnSweptZones, id: \.self) { mnZone in
                let mnFrame = MNZone.mnFrame(mnZone, in: mnSize)
                RoundedRectangle(cornerRadius: MNMetric.mnPhotoRadius, style: .continuous)
                    .fill(MNPaint.mnInk)
                    .frame(width: mnFrame.width, height: mnFrame.height)
                    .position(x: mnFrame.midX, y: mnFrame.midY)
                    .blendMode(.destinationOut)
            }
            if let mnPoint = mnBeam {
                Circle()
                    .fill(RadialGradient(stops: [Gradient.Stop(color: MNPaint.mnInk, location: 0.72), Gradient.Stop(color: MNPaint.mnClear, location: 1)], center: .center, startRadius: 0, endRadius: mnBeamRadius * 1.25))
                    .frame(width: mnBeamRadius * 2.5, height: mnBeamRadius * 2.5)
                    .position(mnPoint)
                    .blendMode(.destinationOut)
            }
        }
        .compositingGroup()
    }

    private func mnLabels(mnSize: CGSize) -> some View {
        ForEach(MNZone.mnAll, id: \.self) { mnZone in
            let mnFrame = MNZone.mnFrame(mnZone, in: mnSize)
            let mnIsSwept = mnStay.mnSweptZones.contains(mnZone)
            VStack(spacing: 2) {
                HStack(spacing: 6) {
                    ForEach(mnHiddenThings(mnZone).prefix(3)) { mnStash in
                        Button {
                            mnOnPack(mnStash)
                        } label: {
                            Text(verbatim: mnStash.mnEmoji)
                                .font(MNType.mnFigure)
                                .frame(width: MNMetric.mnFit(44), height: MNMetric.mnFit(44))
                                .background(MNPaint.mnRoseDeep)
                                .clipShape(Circle())
                        }
                        .buttonStyle(MNTileButtonStyle())
                        .accessibilityLabel(Text(verbatim: String(format: MNWords.mnLine("leave.pack.label"), mnStash.mnTitle)))
                    }
                }
                Spacer(minLength: 0)
                Text(verbatim: mnCaption(mnZone, mnIsSwept: mnIsSwept))
                    .font(MNType.mnSmall)
                    .foregroundColor(mnIsSwept ? MNPaint.mnInk : MNPaint.mnDuskLine)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .allowsHitTesting(false)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction {
                        mnOnSweep(mnZone)
                    }
            }
            .padding(MNMetric.mnFit(8))
            .frame(width: mnFrame.width, height: mnFrame.height)
            .position(x: mnFrame.midX, y: mnFrame.midY)
        }
    }

    private func mnHiddenThings(_ mnZone: Int) -> [MNStash] {
        if (mnStay.mnSweptZones.contains(mnZone) == false) {
            return []
        }
        return mnStay.mnUnpackedStashes.filter { mnStash in
            mnStash.mnZone == mnZone
        }
    }

    private func mnCaption(_ mnZone: Int, mnIsSwept: Bool) -> String {
        let mnTitle = MNWords.mnLine(MNZone.mnTitleKey(mnZone))
        if (mnIsSwept == true) {
            return "✓ " + mnTitle
        }
        let mnShare = min(mnLitShare(mnZone) / mnEnoughLight, 1)
        if (mnShare == 0) {
            return mnTitle
        }
        return mnTitle + " " + mnShare.formatted(.percent.precision(.fractionLength(0)))
    }

    private func mnLitShare(_ mnZone: Int) -> Double {
        if let mnCells = mnLitCells[mnZone] {
            return Double(mnCells.count) / Double(mnColumns * mnRows)
        }
        return 0
    }

    private func mnTorchDrag(mnSize: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { mnMove in
                mnBeam = mnMove.location
                mnShine(at: mnMove.location, mnSize: mnSize)
            }
            .onEnded { mnMove in
                mnBeam = nil
            }
    }

    private func mnShine(at mnPoint: CGPoint, mnSize: CGSize) {
        for mnZone in MNZone.mnAll {
            let mnFrame = MNZone.mnFrame(mnZone, in: mnSize)
            let mnIsNear = mnFrame.insetBy(dx: -mnBeamRadius, dy: -mnBeamRadius).contains(mnPoint)
            if (mnIsNear == true && mnStay.mnSweptZones.contains(mnZone) == false) {
                var mnCells = mnLitCells[mnZone] ?? []
                for mnCell in 0..<(mnColumns * mnRows) {
                    let mnX = mnFrame.minX + (CGFloat(mnCell % mnColumns) + 0.5) * mnFrame.width / CGFloat(mnColumns)
                    let mnY = mnFrame.minY + (CGFloat(mnCell / mnColumns) + 0.5) * mnFrame.height / CGFloat(mnRows)
                    if (hypot(mnX - mnPoint.x, mnY - mnPoint.y) <= mnBeamRadius) {
                        mnCells.insert(mnCell)
                    }
                }
                mnLitCells[mnZone] = mnCells
                if (mnLitShare(mnZone) >= mnEnoughLight) {
                    mnLitCells[mnZone] = []
                    mnOnSweep(mnZone)
                }
            }
        }
    }
}
