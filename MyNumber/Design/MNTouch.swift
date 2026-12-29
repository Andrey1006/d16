import UIKit

struct MNTouch {
    static var mnIsOn = true

    static func mnTick() {
        if (mnIsOn == true) {
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }

    static func mnThreshold() {
        if (mnIsOn == true) {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }

    static func mnLatch() {
        if (mnIsOn == true) {
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        }
    }

    static func mnSuccess() {
        if (mnIsOn == true) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    static func mnRefusal() {
        if (mnIsOn == true) {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
    }
}
