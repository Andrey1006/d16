import Foundation

struct MNRoute: Hashable {
    static let mnSettings = 0
    static let mnStashes = 1
    static let mnSnag = 2
    static let mnVerdict = 3
    static let mnTrip = 4

    let mnPlace: Int
    var mnTarget = UUID()
}
