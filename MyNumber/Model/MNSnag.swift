import Foundation

struct MNSnag: Identifiable, Hashable {
    var id = UUID()
    var mnZone = MNZone.mnBed
    var mnNote = ""
    var mnPhotoName = ""
    var mnSpottedOn = Date()
    var mnIsFromGallery = false

    func mnDictionary() -> [String : Any] {
        return [
            "id" : id.uuidString,
            "zone" : mnZone,
            "note" : mnNote,
            "photo" : mnPhotoName,
            "spotted" : mnSpottedOn.timeIntervalSince1970,
            "gallery" : mnIsFromGallery
        ]
    }
}

extension MNSnag {
    init?(mnDictionary: [String : Any]) {
        if let mnSavedId = MNSavedLine.mnId(mnDictionary) {
            self.init()
            id = mnSavedId
            mnZone = MNSavedLine.mnInt(mnDictionary, "zone", fallback: MNZone.mnBed)
            mnNote = MNSavedLine.mnText(mnDictionary, "note")
            mnPhotoName = MNSavedLine.mnText(mnDictionary, "photo")
            mnSpottedOn = MNSavedLine.mnDate(mnDictionary, "spotted")
            mnIsFromGallery = MNSavedLine.mnFlag(mnDictionary, "gallery", fallback: false)
        } else {
            return nil
        }
    }
}
