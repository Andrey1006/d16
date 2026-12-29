import Foundation

struct MNStay: Identifiable, Hashable {
    static let mnNoBreakfast = -1

    var id = UUID()
    var mnHotel = ""
    var mnCity = ""
    var mnRoom = ""
    var mnArrival = Calendar.current.startOfDay(for: Date())
    var mnDeparture = MNClock.mnMoment(day: MNClock.mnDay(Date(), plus: 1), minute: 660)
    var mnBreakfastFrom = MNStay.mnNoBreakfast
    var mnBreakfastTo = MNStay.mnNoBreakfast
    var mnNetwork = ""
    var mnPassword = ""
    var mnPhone = ""
    var mnCurrency = "EUR"
    var mnSnags: [MNSnag] = []
    var mnStashes: [MNStash] = []
    var mnBar: [MNBarItem] = []
    var mnSweptZones: [Int] = []
    var mnVerdict = MNVerdict.mnUndecided
    var mnNote = ""
    var mnIsSample = false

    var mnNights: Int {
        return max(MNClock.mnNights(from: mnArrival, to: mnDeparture), 1)
    }

    var mnBarTotal: Double {
        return mnBar.reduce(0) { mnSum, mnItem in
            mnSum + mnItem.mnPrice * Double(mnItem.mnTaken)
        }
    }

    var mnUnpricedCount: Int {
        return mnBar.reduce(0) { mnSum, mnItem in
            mnSum + (mnItem.mnPrice == 0 ? mnItem.mnTaken : 0)
        }
    }

    var mnUnpackedStashes: [MNStash] {
        return mnStashes.filter { mnStash in
            mnStash.mnIsPacked == false
        }
    }

    var mnIsSweepComplete: Bool {
        return mnSweptZones.count == MNZone.mnAll.count && mnUnpackedStashes.isEmpty == true
    }

    func mnDictionary() -> [String : Any] {
        return [
            "id" : id.uuidString,
            "hotel" : mnHotel,
            "city" : mnCity,
            "room" : mnRoom,
            "arrival" : mnArrival.timeIntervalSince1970,
            "departure" : mnDeparture.timeIntervalSince1970,
            "breakfastfrom" : mnBreakfastFrom,
            "breakfastto" : mnBreakfastTo,
            "network" : mnNetwork,
            "password" : mnPassword,
            "phone" : mnPhone,
            "currency" : mnCurrency,
            "snags" : mnSnags.map { mnSnag in
                mnSnag.mnDictionary()
            },
            "stashes" : mnStashes.map { mnStash in
                mnStash.mnDictionary()
            },
            "bar" : mnBar.map { mnItem in
                mnItem.mnDictionary()
            },
            "swept" : mnSweptZones,
            "verdict" : mnVerdict,
            "note" : mnNote,
            "sample" : mnIsSample
        ]
    }

    func mnNextVisit() -> MNStay {
        var mnVisit = MNStay()
        mnVisit.mnHotel = mnHotel
        mnVisit.mnCity = mnCity
        mnVisit.mnBreakfastFrom = mnBreakfastFrom
        mnVisit.mnBreakfastTo = mnBreakfastTo
        mnVisit.mnNetwork = mnNetwork
        mnVisit.mnPassword = mnPassword
        mnVisit.mnPhone = mnPhone
        mnVisit.mnCurrency = mnCurrency
        mnVisit.mnBar = mnBar.map { mnItem in
            MNBarItem(mnTitle: mnItem.mnTitle, mnEmoji: mnItem.mnEmoji, mnPrice: mnItem.mnPrice)
        }
        return mnVisit
    }
}

extension MNStay {
    init?(mnDictionary: [String : Any]) {
        if let mnSavedId = MNSavedLine.mnId(mnDictionary) {
            self.init()
            id = mnSavedId
            mnHotel = MNSavedLine.mnText(mnDictionary, "hotel")
            mnCity = MNSavedLine.mnText(mnDictionary, "city")
            mnRoom = MNSavedLine.mnText(mnDictionary, "room")
            mnArrival = MNSavedLine.mnDate(mnDictionary, "arrival")
            mnDeparture = MNSavedLine.mnDate(mnDictionary, "departure")
            mnBreakfastFrom = MNSavedLine.mnInt(mnDictionary, "breakfastfrom", fallback: MNStay.mnNoBreakfast)
            mnBreakfastTo = MNSavedLine.mnInt(mnDictionary, "breakfastto", fallback: MNStay.mnNoBreakfast)
            mnNetwork = MNSavedLine.mnText(mnDictionary, "network")
            mnPassword = MNSavedLine.mnText(mnDictionary, "password")
            mnPhone = MNSavedLine.mnText(mnDictionary, "phone")
            let mnSavedCurrency = MNSavedLine.mnText(mnDictionary, "currency")
            mnCurrency = mnSavedCurrency.isEmpty ? "EUR" : mnSavedCurrency
            mnSnags = MNSavedLine.mnLines(mnDictionary, "snags").compactMap { mnLine in
                MNSnag(mnDictionary: mnLine)
            }
            mnStashes = MNSavedLine.mnLines(mnDictionary, "stashes").compactMap { mnLine in
                MNStash(mnDictionary: mnLine)
            }
            mnBar = MNSavedLine.mnLines(mnDictionary, "bar").compactMap { mnLine in
                MNBarItem(mnDictionary: mnLine)
            }
            if let mnSavedZones = mnDictionary["swept"] as? [Int] {
                mnSweptZones = mnSavedZones
            }
            mnVerdict = MNSavedLine.mnInt(mnDictionary, "verdict", fallback: MNVerdict.mnUndecided)
            mnNote = MNSavedLine.mnText(mnDictionary, "note")
            mnIsSample = MNSavedLine.mnFlag(mnDictionary, "sample", fallback: false)
        } else {
            return nil
        }
    }
}
