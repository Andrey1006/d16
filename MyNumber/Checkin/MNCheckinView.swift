import SwiftUI

struct MNCheckinView: View {
    @EnvironmentObject private var mnStore: MNStore
    @State private var mnStay: MNStay
    @State private var mnStep = 0
    @State private var mnArrivalDay: Date
    @State private var mnDepartureDay: Date
    @State private var mnCheckoutMinute: Int
    @State private var mnServesBreakfast: Bool
    @State private var mnBreakfastFrom: Int
    @State private var mnBreakfastTo: Int
    private let mnIsFirstTime: Bool

    init(mnDraft: MNStay, mnIsFirstTime: Bool) {
        let mnHasBreakfast = (mnDraft.mnBreakfastFrom != MNStay.mnNoBreakfast)
        _mnStay = State(initialValue: mnDraft)
        _mnArrivalDay = State(initialValue: Calendar.current.startOfDay(for: mnDraft.mnArrival))
        _mnDepartureDay = State(initialValue: Calendar.current.startOfDay(for: mnDraft.mnDeparture))
        _mnCheckoutMinute = State(initialValue: MNClock.mnMinute(of: mnDraft.mnDeparture))
        _mnServesBreakfast = State(initialValue: mnHasBreakfast)
        _mnBreakfastFrom = State(initialValue: mnHasBreakfast ? mnDraft.mnBreakfastFrom : 420)
        _mnBreakfastTo = State(initialValue: mnHasBreakfast ? mnDraft.mnBreakfastTo : 600)
        self.mnIsFirstTime = mnIsFirstTime
    }

    var body: some View {
        VStack(spacing: 0) {
            mnTopRow
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    if (mnStep == 0) {
                        mnHotelStep
                    } else if (mnStep == 1) {
                        mnDatesStep
                    } else if (mnStep == 2) {
                        mnDetailsStep
                    } else {
                        mnBellStep
                    }
                }
                .padding(.horizontal, MNMetric.mnEdge)
                .padding(.vertical, MNMetric.mnFit(16))
            }
            .scrollDismissesKeyboard(.interactively)
            mnBottomButtons
        }
        .background(MNPaint.mnPowder.ignoresSafeArea())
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

    private var mnLastStep: Int {
        return mnIsFirstTime ? 3 : 2
    }

    private var mnTopRow: some View {
        HStack(spacing: 8) {
            if (mnStep > 0 || mnIsFirstTime == false) {
                Button {
                    mnGoBack()
                } label: {
                    Image(systemName: mnStep > 0 ? "chevron.left" : "xmark")
                        .font(MNType.mnBodyBold)
                        .foregroundColor(MNPaint.mnInk)
                        .frame(width: MNMetric.mnFit(48), height: MNMetric.mnFit(48))
                        .background(MNPaint.mnFrost)
                        .clipShape(Circle())
                }
                .buttonStyle(MNTileButtonStyle())
                .accessibilityLabel(Text(LocalizedStringKey(mnStep > 0 ? "common.back.label" : "common.close.label")))
            }
            ForEach(0...mnLastStep, id: \.self) { mnIndex in
                Capsule()
                    .fill(mnIndex <= mnStep ? MNPaint.mnInk : MNPaint.mnFrost)
                    .frame(height: MNMetric.mnFit(10))
            }
        }
        .frame(height: MNMetric.mnFit(48))
        .padding(.horizontal, MNMetric.mnEdge)
        .padding(.top, MNMetric.mnFit(8))
    }

    private var mnHotelStep: some View {
        VStack(spacing: 18) {
            MNArt(mnName: "artcheckinhotel", mnEmoji: "🏨", mnHeight: MNMetric.mnFit(180))
            MNScreenTitle(mnTitleKey: "checkin.hotel.title", mnTextKey: "checkin.hotel.text")
            MNField(mnTitleKey: "field.hotel.title", mnPlaceholderKey: "field.hotel.placeholder", mnText: $mnStay.mnHotel)
            MNField(mnTitleKey: "field.city.title", mnPlaceholderKey: "field.city.placeholder", mnText: $mnStay.mnCity)
            MNField(mnTitleKey: "field.room.title", mnPlaceholderKey: "field.room.placeholder", mnText: $mnStay.mnRoom, mnKeyboard: .numbersAndPunctuation, mnIsLiteral: true)
        }
    }

    private var mnDatesStep: some View {
        VStack(spacing: 18) {
            MNArt(mnName: "artcheckindates", mnEmoji: "🧳", mnHeight: MNMetric.mnFit(150))
            MNScreenTitle(mnTitleKey: "checkin.dates.title", mnTextKey: "checkin.dates.text")
            MNNightStrip(mnArrivalDay: $mnArrivalDay, mnDepartureDay: $mnDepartureDay)
            Text(verbatim: MNWords.mnCount(MNClock.mnNights(from: mnArrivalDay, to: mnDepartureDay), one: "nights.count.one", many: "nights.count.many"))
                .font(MNType.mnFigure)
                .foregroundColor(MNPaint.mnInk)
            MNHourRail(mnTitleKey: "field.checkout.title", mnPaint: MNPaint.mnRose, mnMinute: $mnCheckoutMinute)
        }
    }

    private var mnDetailsStep: some View {
        VStack(spacing: 18) {
            MNArt(mnName: "artcheckindetails", mnEmoji: "🥐", mnHeight: MNMetric.mnFit(150))
            MNScreenTitle(mnTitleKey: "checkin.details.title", mnTextKey: "checkin.details.text")
            MNPillSwitch(mnTitleKey: "field.breakfast.switch", mnIsOn: mnServesBreakfast) {
                mnServesBreakfast.toggle()
            }
            if (mnServesBreakfast == true) {
                MNHourRail(mnTitleKey: "field.breakfast.from", mnPaint: MNPaint.mnButter, mnMinute: $mnBreakfastFrom)
                MNHourRail(mnTitleKey: "field.breakfast.to", mnPaint: MNPaint.mnButter, mnMinute: $mnBreakfastTo)
            }
            MNField(mnTitleKey: "field.network.title", mnPlaceholderKey: "field.network.placeholder", mnText: $mnStay.mnNetwork, mnIsLiteral: true)
            MNField(mnTitleKey: "field.password.title", mnPlaceholderKey: "field.password.placeholder", mnText: $mnStay.mnPassword, mnIsLiteral: true)
            MNField(mnTitleKey: "field.phone.title", mnPlaceholderKey: "field.phone.placeholder", mnText: $mnStay.mnPhone, mnKeyboard: .phonePad, mnIsLiteral: true)
        }
    }

    private var mnBellStep: some View {
        VStack(spacing: 18) {
            MNArt(mnName: "artcheckinbell", mnEmoji: "🛎️", mnHeight: MNMetric.mnFit(200))
            MNScreenTitle(mnTitleKey: "checkin.bell.title", mnTextKey: "checkin.bell.text")
            VStack(alignment: .leading, spacing: 10) {
                Text(verbatim: String(format: MNWords.mnLine("checkin.bell.evening"), MNClock.mnTimeText(minute: mnStore.mnEveningMinute)))
                Text(verbatim: String(format: MNWords.mnLine("checkin.bell.morning"), mnStore.mnLeadMinutes))
            }
            .font(MNType.mnBodyBold)
            .foregroundColor(MNPaint.mnInk)
            .mnTile(MNPaint.mnButter)
        }
    }

    private var mnBottomButtons: some View {
        VStack(spacing: 10) {
            if (mnStep == 3) {
                Button {
                    mnFinish()
                    mnStore.mnAskForReminders()
                } label: {
                    Text("checkin.bell.button")
                }
                .buttonStyle(MNInkButtonStyle())
                Button {
                    mnFinish()
                } label: {
                    Text("checkin.bell.skip")
                }
                .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnFrost))
            } else {
                Button {
                    mnGoForward()
                } label: {
                    Text(LocalizedStringKey(mnStep == mnLastStep ? "checkin.finish.button" : "common.next.button"))
                }
                .buttonStyle(MNInkButtonStyle())
                .disabled(MNWords.mnTrimmed(mnStay.mnHotel).isEmpty)
                if (mnStep == 0 && mnIsFirstTime == true) {
                    Button {
                        mnStore.mnLookAround()
                    } label: {
                        Text("checkin.sample.button")
                    }
                    .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnFrost))
                }
            }
        }
        .padding(.horizontal, MNMetric.mnEdge)
        .padding(.vertical, MNMetric.mnFit(10))
    }

    private func mnGoBack() {
        if (mnStep > 0) {
            mnStep -= 1
        } else {
            mnStore.mnCheckinDraft = nil
        }
    }

    private func mnGoForward() {
        MNTouch.mnTick()
        if (mnStep < mnLastStep) {
            mnStep += 1
        } else {
            mnFinish()
        }
    }

    private func mnFinish() {
        var mnReady = mnStay
        mnReady.mnHotel = MNWords.mnTrimmed(mnStay.mnHotel)
        mnReady.mnCity = MNWords.mnTrimmed(mnStay.mnCity)
        mnReady.mnRoom = MNWords.mnTrimmed(mnStay.mnRoom)
        mnReady.mnArrival = mnArrivalDay
        mnReady.mnDeparture = MNClock.mnMoment(day: mnDepartureDay, minute: mnCheckoutMinute)
        mnReady.mnBreakfastFrom = mnServesBreakfast ? mnBreakfastFrom : MNStay.mnNoBreakfast
        mnReady.mnBreakfastTo = mnServesBreakfast ? mnBreakfastTo : MNStay.mnNoBreakfast
        MNTouch.mnSuccess()
        mnStore.mnCheckIn(mnReady)
    }
}
