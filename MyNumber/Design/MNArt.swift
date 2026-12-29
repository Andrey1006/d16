import SwiftUI

struct MNArt: View {
    let mnName: String
    let mnEmoji: String
    let mnHeight: CGFloat

    var body: some View {
        Group {
            if let mnPicture = UIImage(named: mnName) {
                Image(uiImage: mnPicture)
                    .resizable()
                    .scaledToFit()
            } else {
                Text(verbatim: mnEmoji)
                    .font(MNType.mnEmoji(height: mnHeight))
            }
        }
        .frame(height: mnHeight)
        .accessibilityHidden(true)
    }
}
