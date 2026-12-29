import SwiftUI

struct MNSettingsView: View {
    @EnvironmentObject private var mnStore: MNStore
    @State private var mnIsClearingBoard = false
    @State private var mnIsClearingAll = false

    private let mnLeadChoices = [30, 60, 90, 120]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                MNScreenTitle(mnTitleKey: "settings.screen.title", mnTextKey: "settings.screen.text")
                mnReminders
                mnCurrencies
                MNPillSwitch(mnTitleKey: "settings.haptics.switch", mnIsOn: mnStore.mnHapticsOn) {
                    mnStore.mnHapticsOn.toggle()
                    mnStore.mnSave()
                }
                mnClearing
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnFit(24))
        }
        .alert("settings.clearboard.title", isPresented: $mnIsClearingBoard) {
            Button("common.cancel.button", role: .cancel) {
            }
            Button("settings.clearboard.confirm", role: .destructive) {
                mnStore.mnClearKeyBoard()
                MNTouch.mnLatch()
            }
        } message: {
            Text("settings.clearboard.text")
        }
        .alert("settings.clearall.title", isPresented: $mnIsClearingAll) {
            Button("common.cancel.button", role: .cancel) {
            }
            Button("settings.clearall.confirm", role: .destructive) {
                mnStore.mnHandInEveryKey()
            }
        } message: {
            Text("settings.clearall.text")
        }
    }

    private var mnReminders: some View {
        VStack(alignment: .leading, spacing: 12) {
            MNPillSwitch(mnTitleKey: "settings.reminders.switch", mnIsOn: mnStore.mnRemindersOn) {
                if (mnStore.mnRemindersOn == true) {
                    mnStore.mnRemindersOn = false
                    mnStore.mnSave()
                    mnStore.mnBookReminders()
                } else {
                    mnStore.mnAskForReminders()
                }
            }
            if (mnStore.mnRemindersOn == true) {
                if (mnStore.mnRemindersBlocked == true) {
                    Text("room.blocked.text")
                        .font(MNType.mnSmall)
                        .foregroundColor(MNPaint.mnRoseDeep)
                        .padding(.horizontal, MNMetric.mnFit(22))
                }
                MNHourRail(mnTitleKey: "settings.evening.title", mnPaint: MNPaint.mnButter, mnMinute: $mnStore.mnEveningMinute)
                    .onChange(of: mnStore.mnEveningMinute) { mnMinute in
                        mnStore.mnSave()
                        mnStore.mnBookReminders()
                    }
                mnCaption("settings.lead.title")
                HStack(spacing: 8) {
                    ForEach(mnLeadChoices, id: \.self) { mnMinutes in
                        MNChoicePill(mnTitle: String(format: MNWords.mnLine("settings.lead.minutes"), mnMinutes), mnIsChosen: mnStore.mnLeadMinutes == mnMinutes) {
                            mnStore.mnLeadMinutes = mnMinutes
                            mnStore.mnSave()
                            mnStore.mnBookReminders()
                        }
                    }
                }
            }
        }
    }

    private var mnCurrencies: some View {
        VStack(alignment: .leading, spacing: 10) {
            mnCaption("settings.currency.title")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MNWords.mnCurrencies, id: \.self) { mnCode in
                        MNChoicePill(mnTitle: mnCode, mnIsChosen: mnStore.mnCurrency == mnCode) {
                            mnSetCurrency(mnCode)
                        }
                    }
                }
                .padding(.horizontal, MNMetric.mnEdge)
            }
            .padding(.horizontal, -MNMetric.mnEdge)
        }
    }

    private var mnClearing: some View {
        VStack(spacing: 10) {
            Button {
                mnIsClearingBoard = true
            } label: {
                Text("settings.clearboard.button")
            }
            .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnFrost))
            .disabled(mnStore.mnArchive.isEmpty)
            .opacity(mnStore.mnArchive.isEmpty ? 0.4 : 1)
            Button {
                mnIsClearingAll = true
            } label: {
                Text("settings.clearall.button")
            }
            .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnRose))
        }
        .padding(.top, MNMetric.mnFit(12))
    }

    private func mnCaption(_ mnKey: String) -> some View {
        Text(LocalizedStringKey(mnKey))
            .font(MNType.mnSmall)
            .foregroundColor(MNPaint.mnInkSoft)
            .padding(.leading, MNMetric.mnFit(22))
    }

    private func mnSetCurrency(_ mnCode: String) {
        mnStore.mnCurrency = mnCode
        if var mnStay = mnStore.mnCurrentStay {
            mnStay.mnCurrency = mnCode
            mnStore.mnCurrentStay = mnStay
        }
        mnStore.mnSave()
    }
}
