import Foundation

struct MNStash: Identifiable, Hashable {
    var id = UUID()
    var mnTitle = ""
    var mnEmoji = "🎒"
    var mnZone = MNZone.mnSafe
    var mnIsPacked = false

    func mnDictionary() -> [String : Any] {
        return [
            "id" : id.uuidString,
            "title" : mnTitle,
            "emoji" : mnEmoji,
            "zone" : mnZone,
            "packed" : mnIsPacked
        ]
    }
}

extension MNStash {
    init?(mnDictionary: [String : Any]) {
        if let mnSavedId = MNSavedLine.mnId(mnDictionary) {
            self.init()
            id = mnSavedId
            mnTitle = MNSavedLine.mnText(mnDictionary, "title")
            mnEmoji = MNSavedLine.mnText(mnDictionary, "emoji")
            mnZone = MNSavedLine.mnInt(mnDictionary, "zone", fallback: MNZone.mnSafe)
            mnIsPacked = MNSavedLine.mnFlag(mnDictionary, "packed", fallback: false)
        } else {
            return nil
        }
    }
}
