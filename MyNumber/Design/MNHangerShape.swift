import SwiftUI

struct MNHangerShape: Shape {
    let mnHoleRatio: CGFloat

    func path(in mnRect: CGRect) -> Path {
        let mnHole = mnRect.width * mnHoleRatio
        let mnRadius = min(mnRect.width, mnRect.height) * 0.42
        var mnPath = Path()
        mnPath.addRoundedRect(in: mnRect, cornerSize: CGSize(width: mnRadius, height: mnRadius), style: .continuous)
        mnPath.addEllipse(in: CGRect(x: mnRect.midX - mnHole / 2, y: mnRect.minY + mnHole * 0.45, width: mnHole, height: mnHole))
        return mnPath
    }
}
