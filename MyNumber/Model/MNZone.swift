import CoreGraphics

struct MNZone {
    static let mnBed = 0
    static let mnDesk = 1
    static let mnWardrobe = 2
    static let mnSafe = 3
    static let mnBathroom = 4
    static let mnHallway = 5
    static let mnAll = [mnBed, mnDesk, mnWardrobe, mnSafe, mnBathroom, mnHallway]

    private static let mnTitleKeys = ["zone.bed.title", "zone.desk.title", "zone.wardrobe.title", "zone.safe.title", "zone.bathroom.title", "zone.hallway.title"]
    private static let mnHintKeys = ["zone.bed.hint", "zone.desk.hint", "zone.wardrobe.hint", "zone.safe.hint", "zone.bathroom.hint", "zone.hallway.hint"]
    private static let mnEmojis = ["🛏️", "🔌", "👔", "🔐", "🛁", "🧥"]

    static func mnTitleKey(_ mnZone: Int) -> String {
        return mnTitleKeys[mnSafeIndex(mnZone)]
    }

    static func mnHintKey(_ mnZone: Int) -> String {
        return mnHintKeys[mnSafeIndex(mnZone)]
    }

    static func mnEmoji(_ mnZone: Int) -> String {
        return mnEmojis[mnSafeIndex(mnZone)]
    }

    static func mnFrame(_ mnZone: Int, in mnSize: CGSize) -> CGRect {
        let mnShares = [
            CGRect(x: 0, y: 0, width: 0.56, height: 0.40),
            CGRect(x: 0, y: 0.40, width: 0.56, height: 0.28),
            CGRect(x: 0.56, y: 0, width: 0.44, height: 0.30),
            CGRect(x: 0.56, y: 0.30, width: 0.44, height: 0.24),
            CGRect(x: 0.56, y: 0.54, width: 0.44, height: 0.46),
            CGRect(x: 0, y: 0.68, width: 0.56, height: 0.32)
        ]
        let mnShare = mnShares[mnSafeIndex(mnZone)]
        let mnRoom = CGRect(x: mnShare.minX * mnSize.width, y: mnShare.minY * mnSize.height, width: mnShare.width * mnSize.width, height: mnShare.height * mnSize.height)
        return mnRoom.insetBy(dx: 4, dy: 4)
    }

    private static func mnSafeIndex(_ mnZone: Int) -> Int {
        return min(max(mnZone, 0), mnAll.count - 1)
    }
}
