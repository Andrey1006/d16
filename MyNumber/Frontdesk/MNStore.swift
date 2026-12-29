import Combine
import Foundation
import UserNotifications

class MNStore: ObservableObject {
    @Published var mnCurrentStay: MNStay?
    @Published var mnArchive: [MNStay] = []
    @Published var mnCheckinDraft: MNStay?
    @Published var mnHasCheckedInOnce = false
    @Published var mnSelectedTab = MNTab.mnRoom
    @Published var mnRemindersOn = false
    @Published var mnRemindersBlocked = false
    @Published var mnEveningMinute = 1200
    @Published var mnLeadMinutes = 60
    @Published var mnCurrency = "EUR"
    @Published var mnHapticsOn = true

    private let mnStayKey = "mn.stay.current"
    private let mnArchiveKey = "mn.stay.archive"
    private let mnHouseRulesKey = "mn.house.rules"
    private let mnFormatKey = "mn.format.version"
    private let mnBellboy = MNBellboy()

    init() {
        if let mnLine = UserDefaults.standard.dictionary(forKey: mnStayKey) {
            mnCurrentStay = MNStay(mnDictionary: mnLine)
        }
        if let mnLines = UserDefaults.standard.array(forKey: mnArchiveKey) as? [[String : Any]] {
            mnArchive = mnLines.compactMap { mnLine in
                MNStay(mnDictionary: mnLine)
            }
        }
        if let mnRules = UserDefaults.standard.dictionary(forKey: mnHouseRulesKey) {
            mnHasCheckedInOnce = MNSavedLine.mnFlag(mnRules, "opened", fallback: false)
            mnRemindersOn = MNSavedLine.mnFlag(mnRules, "reminders", fallback: false)
            mnEveningMinute = MNSavedLine.mnInt(mnRules, "evening", fallback: 1200)
            mnLeadMinutes = MNSavedLine.mnInt(mnRules, "lead", fallback: 60)
            mnHapticsOn = MNSavedLine.mnFlag(mnRules, "haptics", fallback: true)
            let mnSavedCurrency = MNSavedLine.mnText(mnRules, "currency")
            mnCurrency = mnSavedCurrency.isEmpty ? "EUR" : mnSavedCurrency
        }
        MNTouch.mnIsOn = mnHapticsOn
        mnBellboy.mnOnTap = { [weak self] in
            self?.mnSelectedTab = MNTab.mnLeave
        }
        UNUserNotificationCenter.current().delegate = mnBellboy
    }

    func mnSave() {
        if let mnStay = mnCurrentStay {
            UserDefaults.standard.set(mnStay.mnDictionary(), forKey: mnStayKey)
        } else {
            UserDefaults.standard.removeObject(forKey: mnStayKey)
        }
        let mnLines = mnArchive.map { mnStay in
            mnStay.mnDictionary()
        }
        UserDefaults.standard.set(mnLines, forKey: mnArchiveKey)
        let mnRules: [String : Any] = [
            "opened" : mnHasCheckedInOnce,
            "reminders" : mnRemindersOn,
            "evening" : mnEveningMinute,
            "lead" : mnLeadMinutes,
            "haptics" : mnHapticsOn,
            "currency" : mnCurrency
        ]
        UserDefaults.standard.set(mnRules, forKey: mnHouseRulesKey)
        UserDefaults.standard.set(1, forKey: mnFormatKey)
        MNTouch.mnIsOn = mnHapticsOn
    }

    func mnKeepStay(_ mnStay: MNStay) {
        let mnOldDeparture = mnCurrentStay?.mnDeparture
        mnCurrentStay = mnStay
        mnSave()
        if (mnOldDeparture != mnStay.mnDeparture) {
            mnBookReminders()
        }
    }

    func mnCheckIn(_ mnStay: MNStay) {
        var mnArriving = mnStay
        if (mnArriving.mnBar.isEmpty == true) {
            mnArriving.mnBar = MNBarItem.mnUsualShelf()
        }
        if let mnReplacedStay = mnCurrentStay {
            mnThrowAwayPhotos(of: [mnReplacedStay])
        }
        if (mnHasCheckedInOnce == false) {
            mnArchive = MNSampleStays.mnPastTrips()
        }
        mnHasCheckedInOnce = true
        mnCheckinDraft = nil
        mnSelectedTab = MNTab.mnRoom
        mnCurrentStay = mnArriving
        mnSave()
        mnBookReminders()
    }

    func mnLookAround() {
        mnCheckIn(MNSampleStays.mnStayInNice())
    }

    func mnFreshDraft() -> MNStay {
        var mnDraft = MNStay()
        mnDraft.mnCurrency = mnCurrency
        return mnDraft
    }

    func mnHandInKey(verdict: Int, note: String) {
        if var mnStay = mnCurrentStay {
            mnStay.mnVerdict = verdict
            mnStay.mnNote = note
            if (mnStay.mnDeparture > Date()) {
                mnStay.mnDeparture = max(Date(), mnStay.mnArrival)
            }
            mnArchive.insert(mnStay, at: 0)
            mnCurrentStay = nil
            mnSave()
            MNWakeUpCall.mnCancel()
        }
    }

    func mnRewriteTrip(_ mnTrip: MNStay) {
        if let mnPlace = mnArchive.firstIndex(where: { mnStay in
            mnStay.id == mnTrip.id
        }) {
            mnArchive[mnPlace] = mnTrip
            mnSave()
        }
    }

    func mnForgetTrip(_ mnTrip: MNStay) {
        mnThrowAwayPhotos(of: [mnTrip])
        mnArchive.removeAll { mnStay in
            mnStay.id == mnTrip.id
        }
        mnSave()
    }

    func mnForgetSampleTrips() {
        mnArchive.removeAll { mnStay in
            mnStay.mnIsSample == true
        }
        mnSave()
    }

    func mnClearKeyBoard() {
        mnThrowAwayPhotos(of: mnArchive)
        mnArchive = []
        mnSave()
    }

    func mnHandInEveryKey() {
        mnThrowAwayPhotos(of: mnArchive)
        if let mnStay = mnCurrentStay {
            mnThrowAwayPhotos(of: [mnStay])
        }
        MNWakeUpCall.mnCancel()
        for mnKey in [mnStayKey, mnArchiveKey, mnHouseRulesKey, mnFormatKey] {
            UserDefaults.standard.removeObject(forKey: mnKey)
        }
        mnCurrentStay = nil
        mnArchive = []
        mnCheckinDraft = nil
        mnSelectedTab = MNTab.mnRoom
        mnRemindersOn = false
        mnEveningMinute = 1200
        mnLeadMinutes = 60
        mnCurrency = "EUR"
        mnHapticsOn = true
        MNTouch.mnIsOn = true
        mnHasCheckedInOnce = false
    }

    func mnBookReminders() {
        MNWakeUpCall.mnCancel()
        if let mnStay = mnCurrentStay {
            if (mnRemindersOn == true && mnStay.mnIsSample == false) {
                MNWakeUpCall.mnBook(departure: mnStay.mnDeparture, eveningMinute: mnEveningMinute, leadMinutes: mnLeadMinutes)
            }
        }
    }

    func mnAskForReminders() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { mnIsGranted, mnProblem in
            DispatchQueue.main.async {
                self.mnRemindersOn = true
                self.mnRemindersBlocked = (mnIsGranted == false)
                self.mnSave()
                self.mnBookReminders()
            }
        }
    }

    func mnCheckReminderPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { mnSettings in
            let mnIsDenied = (mnSettings.authorizationStatus == .denied)
            DispatchQueue.main.async {
                self.mnRemindersBlocked = mnIsDenied
            }
        }
    }

    private func mnThrowAwayPhotos(of mnStays: [MNStay]) {
        for mnStay in mnStays {
            for mnSnag in mnStay.mnSnags {
                MNPhotoDrawer.mnThrowAway(mnSnag.mnPhotoName)
            }
        }
    }
}
