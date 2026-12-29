import SwiftUI

struct MNTileTicket: Identifiable {
    static let mnRoom = 0
    static let mnWifi = 1
    static let mnBreakfast = 2
    static let mnCheckout = 3
    static let mnReception = 4
    static let mnWifiCode = 5

    let id: Int
}

struct MNTileSheet: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.dismiss) private var mnDismiss
    @State private var mnStay: MNStay
    @State private var mnArrivalDay: Date
    @State private var mnDepartureDay: Date
    @State private var mnCheckoutMinute: Int
    @State private var mnServesBreakfast: Bool
    @State private var mnBreakfastFrom: Int
    @State private var mnBreakfastTo: Int
    private let mnTile: Int

    init(mnStay: MNStay, mnTile: Int) {
        let mnHasBreakfast = (mnStay.mnBreakfastFrom != MNStay.mnNoBreakfast)
        _mnStay = State(initialValue: mnStay)
        _mnArrivalDay = State(initialValue: Calendar.current.startOfDay(for: mnStay.mnArrival))
        _mnDepartureDay = State(initialValue: Calendar.current.startOfDay(for: mnStay.mnDeparture))
        _mnCheckoutMinute = State(initialValue: MNClock.mnMinute(of: mnStay.mnDeparture))
        _mnServesBreakfast = State(initialValue: true)
        _mnBreakfastFrom = State(initialValue: mnHasBreakfast ? mnStay.mnBreakfastFrom : 420)
        _mnBreakfastTo = State(initialValue: mnHasBreakfast ? mnStay.mnBreakfastTo : 600)
        self.mnTile = mnTile
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                MNSheetTitle(mnTitleKey: mnTitleKey) {
                    mnDismiss()
                }
                if (mnTile == MNTileTicket.mnRoom) {
                    MNField(mnTitleKey: "field.room.title", mnPlaceholderKey: "field.room.placeholder", mnText: $mnStay.mnRoom, mnKeyboard: .numbersAndPunctuation, mnIsLiteral: true)
                    MNField(mnTitleKey: "field.hotel.title", mnPlaceholderKey: "field.hotel.placeholder", mnText: $mnStay.mnHotel)
                    MNField(mnTitleKey: "field.city.title", mnPlaceholderKey: "field.city.placeholder", mnText: $mnStay.mnCity)
                } else if (mnTile == MNTileTicket.mnWifi) {
                    MNField(mnTitleKey: "field.network.title", mnPlaceholderKey: "field.network.placeholder", mnText: $mnStay.mnNetwork, mnIsLiteral: true)
                    MNField(mnTitleKey: "field.password.title", mnPlaceholderKey: "field.password.placeholder", mnText: $mnStay.mnPassword, mnIsLiteral: true)
                } else if (mnTile == MNTileTicket.mnBreakfast) {
                    MNPillSwitch(mnTitleKey: "field.breakfast.switch", mnIsOn: mnServesBreakfast) {
                        mnServesBreakfast.toggle()
                    }
                    if (mnServesBreakfast == true) {
                        MNHourRail(mnTitleKey: "field.breakfast.from", mnPaint: MNPaint.mnButter, mnMinute: $mnBreakfastFrom)
                        MNHourRail(mnTitleKey: "field.breakfast.to", mnPaint: MNPaint.mnButter, mnMinute: $mnBreakfastTo)
                    }
                } else if (mnTile == MNTileTicket.mnCheckout) {
                    MNNightStrip(mnArrivalDay: $mnArrivalDay, mnDepartureDay: $mnDepartureDay)
                    MNHourRail(mnTitleKey: "field.checkout.title", mnPaint: MNPaint.mnRose, mnMinute: $mnCheckoutMinute)
                } else {
                    MNField(mnTitleKey: "field.phone.title", mnPlaceholderKey: "field.phone.placeholder", mnText: $mnStay.mnPhone, mnKeyboard: .phonePad, mnIsLiteral: true)
                }
                Button {
                    mnKeep()
                } label: {
                    Text("common.save.button")
                }
                .buttonStyle(MNInkButtonStyle())
                .disabled(MNWords.mnTrimmed(mnStay.mnHotel).isEmpty)
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnFit(24))
        }
        .scrollDismissesKeyboard(.interactively)
        .background(MNPaint.mnPowder.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .onChange(of: mnBreakfastFrom) { mnStart in
            if (mnBreakfastTo < mnStart + 30) {
                mnBreakfastTo = min(mnStart + 30, 1425)
            }
        }
        .onChange(of: mnBreakfastTo) { mnEnd in
            if (mnBreakfastFrom > mnEnd - 30) {
                mnBreakfastFrom = max(mnEnd - 30, 0)
            }
        }
    }

    private var mnTitleKey: String {
        return ["tile.room.title", "tile.wifi.title", "tile.breakfast.title", "tile.checkout.title", "tile.reception.title"][mnTile]
    }

    private func mnKeep() {
        if var mnCurrent = mnStore.mnCurrentStay {
            if (mnTile == MNTileTicket.mnRoom) {
                mnCurrent.mnRoom = MNWords.mnTrimmed(mnStay.mnRoom)
                mnCurrent.mnHotel = MNWords.mnTrimmed(mnStay.mnHotel)
                mnCurrent.mnCity = MNWords.mnTrimmed(mnStay.mnCity)
            } else if (mnTile == MNTileTicket.mnWifi) {
                mnCurrent.mnNetwork = mnStay.mnNetwork
                mnCurrent.mnPassword = mnStay.mnPassword
            } else if (mnTile == MNTileTicket.mnBreakfast) {
                mnCurrent.mnBreakfastFrom = mnServesBreakfast ? mnBreakfastFrom : MNStay.mnNoBreakfast
                mnCurrent.mnBreakfastTo = mnServesBreakfast ? mnBreakfastTo : MNStay.mnNoBreakfast
            } else if (mnTile == MNTileTicket.mnCheckout) {
                mnCurrent.mnArrival = mnArrivalDay
                mnCurrent.mnDeparture = MNClock.mnMoment(day: mnDepartureDay, minute: mnCheckoutMinute)
            } else {
                mnCurrent.mnPhone = MNWords.mnTrimmed(mnStay.mnPhone)
            }
            mnStore.mnKeepStay(mnCurrent)
            MNTouch.mnLatch()
        }
        mnDismiss()
    }
}
