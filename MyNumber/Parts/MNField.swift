import SwiftUI

struct MNField: View {
    let mnTitleKey: String
    let mnPlaceholderKey: String
    @Binding var mnText: String
    var mnKeyboard = UIKeyboardType.default
    var mnIsLiteral = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(LocalizedStringKey(mnTitleKey))
                .font(MNType.mnSmall)
                .foregroundColor(MNPaint.mnInkSoft)
                .padding(.leading, MNMetric.mnFit(22))
            TextField("", text: $mnText, prompt: Text(LocalizedStringKey(mnPlaceholderKey)).foregroundColor(MNPaint.mnInkSoft.opacity(0.7)))
                .font(MNType.mnBodyBold)
                .foregroundColor(MNPaint.mnInk)
                .tint(MNPaint.mnRoseDeep)
                .keyboardType(mnKeyboard)
                .autocorrectionDisabled(mnIsLiteral)
                .textInputAutocapitalization(mnIsLiteral ? .never : .sentences)
                .padding(.horizontal, MNMetric.mnFit(22))
                .frame(minHeight: MNMetric.mnButtonHeight)
                .background(MNPaint.mnFrost)
                .clipShape(Capsule())
                .accessibilityLabel(Text(LocalizedStringKey(mnTitleKey)))
        }
    }
}
