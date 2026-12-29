import SwiftUI

struct MNRoomView: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.openURL) private var mnOpenURL
    @Binding var mnPath: NavigationPath
    @State private var mnTicket: MNTileTicket?

    var body: some View {
        VStack(spacing: 0) {
            mnHeader
            if let mnStay = mnStore.mnCurrentStay {
                TimelineView(.periodic(from: .now, by: 30)) { mnTimeline in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: MNMetric.mnGap) {
                            mnNotices(mnStay)
                            mnRoomTile(mnStay)
                            HStack(spacing: MNMetric.mnGap) {
                                mnWifiTile(mnStay)
                                mnBreakfastTile(mnStay, mnNow: mnTimeline.date)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                            mnCheckoutTile(mnStay, mnNow: mnTimeline.date)
                            HStack(spacing: MNMetric.mnGap) {
                                mnReceptionTile(mnStay)
                                mnStashTile(mnStay)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.horizontal, MNMetric.mnEdge)
                        .padding(.top, MNMetric.mnFit(8))
                        .padding(.bottom, MNMetric.mnBarClearance)
                    }
                }
            } else {
                MNNoStay()
            }
        }
        .sheet(item: $mnTicket) { mnOpened in
            if let mnStay = mnStore.mnCurrentStay {
                if (mnOpened.id == MNTileTicket.mnWifiCode) {
                    MNWifiSheet(mnStay: mnStay) {
                        mnTicket = MNTileTicket(id: MNTileTicket.mnWifi)
                    }
                } else {
                    MNTileSheet(mnStay: mnStay, mnTile: mnOpened.id)
                }
            }
        }
    }

    private var mnHeader: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                if let mnStay = mnStore.mnCurrentStay {
                    Text(verbatim: mnStay.mnHotel)
                        .font(MNType.mnFigure)
                        .foregroundColor(MNPaint.mnInk)
                        .lineLimit(1)
                    Text(verbatim: mnSubtitle(mnStay))
                        .font(MNType.mnSmall)
                        .foregroundColor(MNPaint.mnInkSoft)
                        .lineLimit(1)
                } else {
                    Text("app.title.name")
                        .font(MNType.mnFigure)
                        .foregroundColor(MNPaint.mnInk)
                }
            }
            Spacer()
            Button {
                mnPath.append(MNRoute(mnPlace: MNRoute.mnSettings))
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(MNType.mnBodyBold)
                    .foregroundColor(MNPaint.mnInk)
                    .frame(width: MNMetric.mnFit(48), height: MNMetric.mnFit(48))
                    .background(MNPaint.mnFrost)
                    .clipShape(Circle())
            }
            .buttonStyle(MNTileButtonStyle())
            .accessibilityLabel(Text("settings.screen.title"))
        }
        .padding(.horizontal, MNMetric.mnEdge)
        .padding(.vertical, MNMetric.mnFit(8))
    }

    private func mnSubtitle(_ mnStay: MNStay) -> String {
        let mnDates = MNClock.mnDayText(mnStay.mnArrival) + " – " + MNClock.mnDayText(mnStay.mnDeparture)
        if (mnStay.mnCity.isEmpty == true) {
            return mnDates
        }
        return mnStay.mnCity + ", " + mnDates
    }

    @ViewBuilder
    private func mnNotices(_ mnStay: MNStay) -> some View {
        if (mnStay.mnIsSample == true) {
            mnNotice(mnTextKey: "room.sample.text", mnButtonKey: "room.sample.button", mnPaint: MNPaint.mnFrost) {
                mnStore.mnCheckinDraft = mnStore.mnFreshDraft()
            }
        }
        if (mnStore.mnRemindersOn == true && mnStore.mnRemindersBlocked == true && mnStay.mnIsSample == false) {
            mnNotice(mnTextKey: "room.blocked.text", mnButtonKey: "room.blocked.button", mnPaint: MNPaint.mnRose) {
                if let mnLink = URL(string: UIApplication.openSettingsURLString) {
                    mnOpenURL(mnLink)
                }
            }
        }
    }

    private func mnNotice(mnTextKey: String, mnButtonKey: String, mnPaint: Color, mnAction: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(LocalizedStringKey(mnTextKey))
                .font(MNType.mnBody)
                .foregroundColor(MNPaint.mnInk)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                mnAction()
            } label: {
                Text(LocalizedStringKey(mnButtonKey))
                    .mnPillLabel(MNPaint.mnButter)
            }
            .buttonStyle(MNTileButtonStyle())
        }
        .mnTile(mnPaint)
    }

    private func mnRoomTile(_ mnStay: MNStay) -> some View {
        Button {
            mnTicket = MNTileTicket(id: MNTileTicket.mnRoom)
        } label: {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 0) {
                    mnCaption("room.number.caption")
                    if (mnStay.mnRoom.isEmpty == true) {
                        Text("room.number.empty")
                            .font(MNType.mnTitle)
                            .foregroundColor(MNPaint.mnInk)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: MNMetric.mnFit(100))
                    } else {
                        Text(verbatim: mnStay.mnRoom)
                            .font(MNType.mnRoomNumber)
                            .foregroundColor(MNPaint.mnInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)
                    }
                }
                Spacer(minLength: 0)
                MNArt(mnName: "artkeytag", mnEmoji: "🔑", mnHeight: MNMetric.mnFit(96))
            }
            .mnTile(MNPaint.mnLilac)
        }
        .buttonStyle(MNTileButtonStyle())
    }

    private func mnWifiTile(_ mnStay: MNStay) -> some View {
        let mnIsEmpty = mnStay.mnNetwork.isEmpty && mnStay.mnPassword.isEmpty
        return Button {
            mnTicket = MNTileTicket(id: mnIsEmpty ? MNTileTicket.mnWifi : MNTileTicket.mnWifiCode)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                mnCaption("room.wifi.caption")
                if (mnIsEmpty == true) {
                    mnAddLine("room.wifi.empty")
                } else {
                    Text(verbatim: mnStay.mnPassword.isEmpty ? MNWords.mnLine("wifi.open.network") : mnStay.mnPassword)
                        .font(MNType.mnFigure)
                        .foregroundColor(MNPaint.mnInk)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                        .multilineTextAlignment(.leading)
                    Text(verbatim: mnStay.mnNetwork)
                        .font(MNType.mnSmall)
                        .foregroundColor(MNPaint.mnPistachioDeep)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "qrcode")
                    .font(MNType.mnFigure)
                    .foregroundColor(MNPaint.mnInk)
            }
            .mnTile(MNPaint.mnPistachio)
        }
        .buttonStyle(MNTileButtonStyle())
    }

    private func mnBreakfastTile(_ mnStay: MNStay, mnNow: Date) -> some View {
        Button {
            mnTicket = MNTileTicket(id: MNTileTicket.mnBreakfast)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                mnCaption("room.breakfast.caption")
                if (mnStay.mnBreakfastFrom == MNStay.mnNoBreakfast) {
                    mnAddLine("room.breakfast.empty")
                } else {
                    Text(verbatim: MNClock.mnTimeText(minute: mnStay.mnBreakfastFrom) + " – " + MNClock.mnTimeText(minute: mnStay.mnBreakfastTo))
                        .font(MNType.mnFigure)
                        .foregroundColor(MNPaint.mnInk)
                        .multilineTextAlignment(.leading)
                    Text(verbatim: mnBreakfastStatus(mnStay, mnNow: mnNow))
                        .font(MNType.mnSmall)
                        .foregroundColor(MNPaint.mnInkSoft)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                MNArt(mnName: "artbreakfast", mnEmoji: "☕️", mnHeight: MNMetric.mnFit(56))
            }
            .mnTile(MNPaint.mnButter)
        }
        .buttonStyle(MNTileButtonStyle())
    }

    private func mnBreakfastStatus(_ mnStay: MNStay, mnNow: Date) -> String {
        let mnMinute = MNClock.mnMinute(of: mnNow)
        if (mnMinute < mnStay.mnBreakfastFrom) {
            return MNWords.mnLine("breakfast.status.soon")
        } else if (mnMinute < mnStay.mnBreakfastTo) {
            return String(format: MNWords.mnLine("breakfast.status.open"), mnStay.mnBreakfastTo - mnMinute)
        }
        return MNWords.mnLine("breakfast.status.over")
    }

    private func mnCheckoutTile(_ mnStay: MNStay, mnNow: Date) -> some View {
        let mnIsOver = (mnNow >= mnStay.mnDeparture)
        return VStack(alignment: .leading, spacing: 6) {
            Button {
                mnTicket = MNTileTicket(id: MNTileTicket.mnCheckout)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    mnCaption("room.checkout.caption")
                    Text(verbatim: MNClock.mnDayText(mnStay.mnDeparture) + ", " + mnStay.mnDeparture.formatted(date: .omitted, time: .shortened))
                        .font(MNType.mnTitle)
                        .foregroundColor(MNPaint.mnInk)
                    Text(verbatim: mnCheckoutStatus(mnStay, mnNow: mnNow))
                        .font(MNType.mnSmall)
                        .foregroundColor(MNPaint.mnRoseDeep)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(MNTileButtonStyle())
            if (mnIsOver == true) {
                Button {
                    mnStore.mnSelectedTab = MNTab.mnLeave
                } label: {
                    Text("room.checkout.button")
                }
                .buttonStyle(MNInkButtonStyle())
                .padding(.top, 6)
            }
        }
        .mnTile(MNPaint.mnRose)
    }

    private func mnCheckoutStatus(_ mnStay: MNStay, mnNow: Date) -> String {
        if (mnNow < mnStay.mnArrival) {
            return String(format: MNWords.mnLine("checkout.status.before"), MNClock.mnGapText(from: mnNow, to: mnStay.mnArrival))
        } else if (mnNow < mnStay.mnDeparture) {
            return String(format: MNWords.mnLine("checkout.status.left"), MNClock.mnGapText(from: mnNow, to: mnStay.mnDeparture))
        }
        return MNWords.mnLine("checkout.status.over")
    }

    private func mnReceptionTile(_ mnStay: MNStay) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                mnTicket = MNTileTicket(id: MNTileTicket.mnReception)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    mnCaption("room.reception.caption")
                    if (mnStay.mnPhone.isEmpty == true) {
                        mnAddLine("room.reception.empty")
                    } else {
                        Text(verbatim: mnStay.mnPhone)
                            .font(MNType.mnBodyBold)
                            .foregroundColor(MNPaint.mnInk)
                            .multilineTextAlignment(.leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(MNTileButtonStyle())
            Spacer(minLength: 0)
            if (mnStay.mnPhone.isEmpty == true) {
                MNArt(mnName: "artreception", mnEmoji: "🛎️", mnHeight: MNMetric.mnFit(56))
            } else {
                Button {
                    mnCallReception(mnStay.mnPhone)
                } label: {
                    Label("room.reception.button", systemImage: "phone.fill")
                        .mnPillLabel(MNPaint.mnPistachio)
                }
                .buttonStyle(MNTileButtonStyle())
            }
        }
        .mnTile(MNPaint.mnFrost)
    }

    private func mnStashTile(_ mnStay: MNStay) -> some View {
        Button {
            mnPath.append(MNRoute(mnPlace: MNRoute.mnStashes))
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                mnCaption("room.stash.caption")
                if (mnStay.mnStashes.isEmpty == true) {
                    mnAddLine("room.stash.empty")
                } else {
                    Text(verbatim: MNWords.mnCount(mnStay.mnStashes.count, one: "room.stash.one", many: "room.stash.many"))
                        .font(MNType.mnFigure)
                        .foregroundColor(MNPaint.mnInk)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Text(verbatim: mnStashEmojis(mnStay))
                    .font(MNType.mnTitle)
                    .lineLimit(1)
            }
            .mnTile(MNPaint.mnFrost)
        }
        .buttonStyle(MNTileButtonStyle())
    }

    private func mnStashEmojis(_ mnStay: MNStay) -> String {
        if (mnStay.mnStashes.isEmpty == true) {
            return "🧦"
        }
        return mnStay.mnStashes.prefix(3).map { mnStash in
            mnStash.mnEmoji
        }.joined()
    }

    private func mnCaption(_ mnKey: String) -> some View {
        Text(LocalizedStringKey(mnKey))
            .font(MNType.mnSmall)
            .foregroundColor(MNPaint.mnInkSoft)
    }

    private func mnAddLine(_ mnKey: String) -> some View {
        Text(LocalizedStringKey(mnKey))
            .font(MNType.mnBodyBold)
            .foregroundColor(MNPaint.mnInk)
            .multilineTextAlignment(.leading)
    }

    private func mnCallReception(_ mnPhone: String) {
        let mnDigits = mnPhone.filter { mnSign in
            "+0123456789".contains(mnSign)
        }
        if let mnLink = URL(string: "tel:" + mnDigits) {
            mnOpenURL(mnLink) { mnIsAccepted in
                if (mnIsAccepted == false) {
                    MNTouch.mnRefusal()
                }
            }
        }
    }
}
