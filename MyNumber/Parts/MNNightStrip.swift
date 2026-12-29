import SwiftUI

struct MNNightStrip: View {
    @Binding var mnArrivalDay: Date
    @Binding var mnDepartureDay: Date
    @State private var mnFirstDay = MNClock.mnDay(Date(), plus: -14)
    @State private var mnIsPickingDeparture = false

    private let mnDaysShown = 200

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizedStringKey(mnIsPickingDeparture ? "nights.pick.departure" : "nights.pick.arrival"))
                .font(MNType.mnSmall)
                .foregroundColor(MNPaint.mnInkSoft)
                .padding(.leading, MNMetric.mnFit(22))
            ScrollViewReader { mnReader in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 4) {
                        ForEach(0..<mnDaysShown, id: \.self) { mnOffset in
                            mnDayPill(MNClock.mnDay(mnFirstDay, plus: mnOffset))
                                .id(mnOffset)
                        }
                    }
                    .padding(.horizontal, MNMetric.mnEdge)
                }
                .frame(height: MNMetric.mnFit(104))
                .onAppear {
                    if (mnArrivalDay < mnFirstDay) {
                        mnFirstDay = MNClock.mnDay(mnArrivalDay, plus: -3)
                    }
                    DispatchQueue.main.async {
                        mnReader.scrollTo(max(MNClock.mnNights(from: mnFirstDay, to: mnArrivalDay) - 1, 0), anchor: .leading)
                    }
                }
            }
            .padding(.horizontal, -MNMetric.mnEdge)
        }
    }

    private func mnDayPill(_ mnDay: Date) -> some View {
        let mnIsEdge = (mnDay == mnArrivalDay || mnDay == mnDepartureDay)
        let mnIsInside = (mnDay > mnArrivalDay && mnDay < mnDepartureDay)
        let mnPaint = mnIsEdge ? MNPaint.mnInk : (mnIsInside ? MNPaint.mnLilac : MNPaint.mnFrost)
        return Button {
            mnPick(mnDay)
        } label: {
            VStack(spacing: 4) {
                Text(verbatim: mnDay.formatted(.dateTime.weekday(.abbreviated)))
                    .font(MNType.mnTab)
                Text(verbatim: mnDay.formatted(.dateTime.day()))
                    .font(MNType.mnFigure)
                Text(verbatim: mnDay.formatted(.dateTime.month(.abbreviated)))
                    .font(MNType.mnTab)
            }
            .foregroundColor(mnIsEdge ? MNPaint.mnFrost : MNPaint.mnInk)
            .frame(width: MNMetric.mnFit(54), height: MNMetric.mnFit(100))
            .background(mnPaint)
            .clipShape(Capsule())
        }
        .buttonStyle(MNTileButtonStyle())
        .accessibilityLabel(Text(verbatim: MNClock.mnDayText(mnDay)))
        .accessibilityAddTraits(mnIsEdge ? .isSelected : [])
    }

    private func mnPick(_ mnDay: Date) {
        if (mnIsPickingDeparture == true && mnDay > mnArrivalDay) {
            mnDepartureDay = mnDay
            mnIsPickingDeparture = false
            MNTouch.mnLatch()
        } else {
            mnArrivalDay = mnDay
            mnDepartureDay = MNClock.mnDay(mnDay, plus: 1)
            mnIsPickingDeparture = true
            MNTouch.mnTick()
        }
    }
}
