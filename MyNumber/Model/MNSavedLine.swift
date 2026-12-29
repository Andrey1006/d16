import Foundation

struct MNSavedLine {
    static func mnText(_ mnLine: [String : Any], _ mnKey: String) -> String {
        if let mnValue = mnLine[mnKey] as? String {
            return mnValue
        }
        return ""
    }

    static func mnInt(_ mnLine: [String : Any], _ mnKey: String, fallback: Int) -> Int {
        if let mnValue = mnLine[mnKey] as? NSNumber {
            return mnValue.intValue
        }
        return fallback
    }

    static func mnDouble(_ mnLine: [String : Any], _ mnKey: String) -> Double {
        if let mnValue = mnLine[mnKey] as? NSNumber {
            return mnValue.doubleValue
        }
        return 0
    }

    static func mnFlag(_ mnLine: [String : Any], _ mnKey: String, fallback: Bool) -> Bool {
        if let mnValue = mnLine[mnKey] as? NSNumber {
            return mnValue.boolValue
        }
        return fallback
    }

    static func mnDate(_ mnLine: [String : Any], _ mnKey: String) -> Date {
        if let mnValue = mnLine[mnKey] as? NSNumber {
            return Date(timeIntervalSince1970: mnValue.doubleValue)
        }
        return Date()
    }

    static func mnId(_ mnLine: [String : Any]) -> UUID? {
        return UUID(uuidString: mnText(mnLine, "id"))
    }

    static func mnLines(_ mnLine: [String : Any], _ mnKey: String) -> [[String : Any]] {
        if let mnValue = mnLine[mnKey] as? [[String : Any]] {
            return mnValue
        }
        return []
    }
}
