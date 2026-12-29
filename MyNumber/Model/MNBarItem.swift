import Foundation

struct MNBarItem: Identifiable, Hashable {
    var id = UUID()
    var mnTitle = ""
    var mnEmoji = "🍬"
    var mnPrice: Double = 0
    var mnTaken = 0
    var mnWasMissing = false

    func mnDictionary() -> [String : Any] {
        return [
            "id" : id.uuidString,
            "title" : mnTitle,
            "emoji" : mnEmoji,
            "price" : mnPrice,
            "taken" : mnTaken,
            "missing" : mnWasMissing
        ]
    }

    static func mnUsualShelf() -> [MNBarItem] {
        return [
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.water"), mnEmoji: "💧"),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.sparkling"), mnEmoji: "🫧"),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.cola"), mnEmoji: "🥤"),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.juice"), mnEmoji: "🧃"),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.peanuts"), mnEmoji: "🥜"),
            MNBarItem(mnTitle: MNWords.mnLine("minibar.shelf.chocolate"), mnEmoji: "🍫")
        ]
    }
}

extension MNBarItem {
    init?(mnDictionary: [String : Any]) {
        if let mnSavedId = MNSavedLine.mnId(mnDictionary) {
            self.init()
            id = mnSavedId
            mnTitle = MNSavedLine.mnText(mnDictionary, "title")
            mnEmoji = MNSavedLine.mnText(mnDictionary, "emoji")
            mnPrice = MNSavedLine.mnDouble(mnDictionary, "price")
            mnTaken = MNSavedLine.mnInt(mnDictionary, "taken", fallback: 0)
            mnWasMissing = MNSavedLine.mnFlag(mnDictionary, "missing", fallback: false)
        } else {
            return nil
        }
    }
}
