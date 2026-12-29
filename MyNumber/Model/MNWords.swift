import Foundation

struct MNWords {
    static let mnCurrencies = ["EUR", "GBP", "CHF", "PLN", "CZK", "SEK", "NOK", "DKK", "HUF", "RON"]

    static func mnLine(_ mnKey: String) -> String {
        return NSLocalizedString(mnKey, comment: "")
    }

    static func mnCount(_ mnNumber: Int, one: String, many: String) -> String {
        if (mnNumber == 1) {
            return mnLine(one)
        }
        return String(format: mnLine(many), mnNumber)
    }

    static func mnMoney(_ mnAmount: Double, currency: String) -> String {
        return mnAmount.formatted(.currency(code: currency))
    }

    static func mnPrice(from mnText: String) -> Double {
        let mnPlain = mnText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        if let mnAmount = Double(mnPlain) {
            if (mnAmount.isFinite == true) {
                return min(max(mnAmount, 0), 99999)
            }
        }
        return 0
    }

    static func mnTrimmed(_ mnText: String) -> String {
        return mnText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
