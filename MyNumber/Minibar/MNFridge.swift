import SwiftUI

struct MNFridge: View {
    let mnStay: MNStay
    let mnOnTake: (MNBarItem) -> Void
    let mnOnOpen: (MNBarItem) -> Void
    @State private var mnIsOpen = false
    @State private var mnDoorPull: CGFloat = 0

    private let mnHandleStrip = MNMetric.mnFit(46)

    var body: some View {
        mnShelves
            .padding(.leading, mnHandleStrip)
            .padding(MNMetric.mnFit(14))
            .background(MNPaint.mnLilac.clipShape(RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous)))
            .overlay {
                GeometryReader { mnSpace in
                    mnDoor(mnWidth: mnSpace.size.width)
                }
            }
    }

    private var mnShelves: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 12) {
            ForEach(mnStay.mnBar) { mnItem in
                MNShelfItem(mnItem: mnItem, mnCurrency: mnStay.mnCurrency, mnOnTake: mnOnTake, mnOnOpen: mnOnOpen)
            }
            Button {
                mnOnOpen(MNBarItem())
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "plus")
                        .font(MNType.mnFigure)
                        .frame(height: MNMetric.mnFit(52))
                    Text("minibar.add.button")
                        .font(MNType.mnTab)
                }
                .foregroundColor(MNPaint.mnInk)
                .frame(maxWidth: .infinity, minHeight: MNMetric.mnFit(100))
                .background(MNPaint.mnFrost)
                .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnPhotoRadius, style: .continuous))
            }
            .buttonStyle(MNTileButtonStyle())
        }
        .accessibilityHidden(mnIsOpen == false)
    }

    private func mnDoor(mnWidth: CGFloat) -> some View {
        let mnTravel = mnWidth - mnHandleStrip
        let mnRest: CGFloat = mnIsOpen ? -mnTravel : 0
        let mnOffset = min(max(mnRest + mnDoorPull, -mnTravel), 0)
        return ZStack(alignment: .trailing) {
            MNPaint.mnPistachio
            VStack(spacing: 12) {
                MNArt(mnName: "artfridgedoor", mnEmoji: "🧊", mnHeight: MNMetric.mnFit(150))
                Text("minibar.door.text")
                    .font(MNType.mnBodyBold)
                    .foregroundColor(MNPaint.mnInk)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, mnHandleStrip)
            Capsule()
                .fill(MNPaint.mnInk)
                .frame(width: MNMetric.mnFit(10), height: MNMetric.mnFit(96))
                .padding(.trailing, MNMetric.mnFit(16))
        }
        .contentShape(Rectangle())
        .offset(x: mnOffset)
        .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous))
        .contentShape(Rectangle().offset(x: mnOffset))
        .onTapGesture {
            mnSetDoor(open: mnIsOpen == false)
        }
        .gesture(mnDoorDrag(mnTravel: mnTravel))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringKey(mnIsOpen ? "minibar.door.close" : "minibar.door.open")))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            mnSetDoor(open: mnIsOpen == false)
        }
    }

    private func mnDoorDrag(mnTravel: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 15, coordinateSpace: .global)
            .onChanged { mnPull in
                mnDoorPull = mnPull.translation.width
            }
            .onEnded { mnPull in
                let mnMoved = mnPull.translation.width
                mnDoorPull = 0
                if (mnIsOpen == false && mnMoved < -mnTravel * 0.4) {
                    mnSetDoor(open: true)
                } else if (mnIsOpen == true && mnMoved > mnTravel * 0.4) {
                    mnSetDoor(open: false)
                }
            }
    }

    private func mnSetDoor(open: Bool) {
        mnIsOpen = open
        MNTouch.mnThreshold()
    }
}

struct MNShelfItem: View {
    let mnItem: MNBarItem
    let mnCurrency: String
    let mnOnTake: (MNBarItem) -> Void
    let mnOnOpen: (MNBarItem) -> Void
    @State private var mnPull = CGSize.zero
    @State private var mnIsOutOfFridge = false

    private let mnTakeDistance: CGFloat = 70

    var body: some View {
        VStack(spacing: 4) {
            Text(verbatim: mnItem.mnEmoji)
                .font(MNType.mnHuge)
                .frame(height: MNMetric.mnFit(52))
                .padding(MNMetric.mnFit(8))
                .background(mnIsOutOfFridge ? MNPaint.mnButter : MNPaint.mnClear)
                .clipShape(Circle())
                .offset(mnPull)
            Text(verbatim: mnItem.mnTitle)
                .font(MNType.mnTab)
                .foregroundColor(MNPaint.mnInk)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: mnPriceText)
                .font(MNType.mnTab)
                .foregroundColor(mnItem.mnWasMissing ? MNPaint.mnRoseDeep : MNPaint.mnInkSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, minHeight: MNMetric.mnFit(100))
        .opacity(mnItem.mnWasMissing ? 0.5 : 1)
        .contentShape(Rectangle())
        .onTapGesture {
            mnOnOpen(mnItem)
        }
        .highPriorityGesture(mnTakeDrag)
        .zIndex(mnPull == .zero ? 0 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: Text("minibar.take.button")) {
            mnOnTake(mnItem)
        }
    }

    private var mnPriceText: String {
        if (mnItem.mnWasMissing == true) {
            return MNWords.mnLine("minibar.missing.label")
        } else if (mnItem.mnPrice == 0) {
            return MNWords.mnLine("minibar.setprice.label")
        }
        return MNWords.mnMoney(mnItem.mnPrice, currency: mnCurrency)
    }

    private var mnTakeDrag: some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .global)
            .onChanged { mnMove in
                mnPull = mnMove.translation
                let mnIsFar = (hypot(mnMove.translation.width, mnMove.translation.height) > mnTakeDistance)
                if (mnIsFar != mnIsOutOfFridge) {
                    mnIsOutOfFridge = mnIsFar
                    MNTouch.mnThreshold()
                }
            }
            .onEnded { mnMove in
                if (mnIsOutOfFridge == true) {
                    mnOnTake(mnItem)
                }
                mnPull = .zero
                mnIsOutOfFridge = false
            }
    }
}
