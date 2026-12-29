import SwiftUI

struct MNSheetTitle: View {
    let mnTitleKey: String
    let mnOnClose: () -> Void

    var body: some View {
        HStack {
            Text(LocalizedStringKey(mnTitleKey))
                .font(MNType.mnTitle)
                .foregroundColor(MNPaint.mnInk)
            Spacer()
            Button {
                mnOnClose()
            } label: {
                Image(systemName: "xmark")
                    .font(MNType.mnBodyBold)
                    .foregroundColor(MNPaint.mnInk)
                    .frame(width: MNMetric.mnFit(48), height: MNMetric.mnFit(48))
                    .background(MNPaint.mnFrost)
                    .clipShape(Circle())
            }
            .buttonStyle(MNTileButtonStyle())
            .accessibilityLabel(Text("common.close.label"))
        }
        .padding(.top, MNMetric.mnFit(24))
    }
}

struct MNScreenTitle: View {
    let mnTitleKey: String
    let mnTextKey: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(LocalizedStringKey(mnTitleKey))
                .font(MNType.mnTitle)
                .foregroundColor(MNPaint.mnInk)
            Text(LocalizedStringKey(mnTextKey))
                .font(MNType.mnBody)
                .foregroundColor(MNPaint.mnInkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, MNMetric.mnFit(12))
    }
}

struct MNShareSheet: UIViewControllerRepresentable {
    let mnFile: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        return UIActivityViewController(activityItems: [mnFile], applicationActivities: nil)
    }

    func updateUIViewController(_ mnController: UIActivityViewController, context: Context) {
    }
}
