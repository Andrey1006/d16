import Foundation

struct MNSampleStays {
    static func mnStayInNice() -> MNStay {
        var mnStay = MNStay()
        mnStay.mnIsSample = true
        mnStay.mnHotel = MNWords.mnLine("sample.nice.hotel")
        mnStay.mnCity = MNWords.mnLine("sample.nice.city")
        mnStay.mnRoom = "417"
        mnStay.mnArrival = MNClock.mnDay(Date(), plus: -1)
        mnStay.mnDeparture = MNClock.mnMoment(day: MNClock.mnDay(Date(), plus: 1), minute: 660)
        mnStay.mnBreakfastFrom = 420
        mnStay.mnBreakfastTo = 630
        mnStay.mnNetwork = MNWords.mnLine("sample.nice.network")
        mnStay.mnPassword = MNWords.mnLine("sample.nice.password")
        mnStay.mnPhone = "+33 4 65 71 04 17"
        let mnArrivalEvening = MNClock.mnMoment(day: mnStay.mnArrival, minute: 1105)
        mnStay.mnSnags = [
            MNSnag(mnZone: MNZone.mnBed, mnNote: MNWords.mnLine("sample.nice.stain"), mnSpottedOn: mnArrivalEvening),
            MNSnag(mnZone: MNZone.mnDesk, mnNote: MNWords.mnLine("sample.nice.lamp"), mnSpottedOn: mnArrivalEvening.addingTimeInterval(140))
        ]
        mnStay.mnStashes = [
            MNStash(mnTitle: MNWords.mnLine("stash.idea.passport"), mnEmoji: "🛂", mnZone: MNZone.mnSafe),
            MNStash(mnTitle: MNWords.mnLine("stash.idea.charger"), mnEmoji: "🔌", mnZone: MNZone.mnBed)
        ]
        mnStay.mnBar = [
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.water"), mnEmoji: "💧", mnPrice: 3, mnTaken: 2),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.sparkling"), mnEmoji: "🫧", mnPrice: 3.2),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.cola"), mnEmoji: "🥤", mnPrice: 3.5, mnTaken: 1),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.juice"), mnEmoji: "🧃", mnPrice: 4),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.peanuts"), mnEmoji: "🥜", mnPrice: 4.5, mnTaken: 1),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.chocolate"), mnEmoji: "🍫", mnPrice: 5, mnWasMissing: true)
        ]
        return mnStay
    }

    static func mnPastTrips() -> [MNStay] {
        return [
            mnTrip("lisbon", room: "208", daysAgo: 74, nights: 4, verdict: MNVerdict.mnReturn),
            mnTrip("vienna", room: "31", daysAgo: 190, nights: 2, verdict: MNVerdict.mnNever),
            mnTrip("copenhagen", room: "512", daysAgo: 402, nights: 3, verdict: MNVerdict.mnReturn)
        ]
    }

    private static func mnTrip(_ mnPlace: String, room: String, daysAgo: Int, nights: Int, verdict: Int) -> MNStay {
        var mnStay = MNStay()
        mnStay.mnIsSample = true
        mnStay.mnHotel = MNWords.mnLine("sample." + mnPlace + ".hotel")
        mnStay.mnCity = MNWords.mnLine("sample." + mnPlace + ".city")
        mnStay.mnNote = MNWords.mnLine("sample." + mnPlace + ".note")
        mnStay.mnRoom = room
        mnStay.mnArrival = MNClock.mnDay(Date(), plus: -daysAgo)
        mnStay.mnDeparture = MNClock.mnMoment(day: MNClock.mnDay(Date(), plus: nights - daysAgo), minute: 660)
        mnStay.mnVerdict = verdict
        mnStay.mnSweptZones = MNZone.mnAll
        return mnStay
    }
}
