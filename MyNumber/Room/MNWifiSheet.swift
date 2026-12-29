import CoreImage.CIFilterBuiltins
import SwiftUI

struct MNWifiSheet: View {
    @Environment(\.dismiss) private var mnDismiss
    @State private var mnIsCopied = false
    let mnStay: MNStay
    let mnOnEdit: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                MNSheetTitle(mnTitleKey: "wifi.sheet.title") {
                    mnDismiss()
                }
                if (mnStay.mnNetwork.isEmpty == true) {
                    Text("wifi.sheet.nonetwork")
                        .font(MNType.mnBody)
                        .foregroundColor(MNPaint.mnInkSoft)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else if let mnCode = mnJoinCode() {
                    Image(uiImage: mnCode)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: MNMetric.mnFit(210), height: MNMetric.mnFit(210))
                        .padding(MNMetric.mnFit(26))
                        .background(MNPaint.mnFrost)
                        .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous))
                        .accessibilityLabel(Text("wifi.sheet.code"))
                    Text("wifi.sheet.text")
                        .font(MNType.mnBody)
                        .foregroundColor(MNPaint.mnInkSoft)
                        .multilineTextAlignment(.center)
                }
                if (mnStay.mnPassword.isEmpty == false) {
                    Text(verbatim: mnStay.mnPassword)
                        .font(MNType.mnTitle)
                        .foregroundColor(MNPaint.mnInk)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Button {
                        UIPasteboard.general.string = mnStay.mnPassword
                        mnIsCopied = true
                        MNTouch.mnSuccess()
                    } label: {
                        Text(LocalizedStringKey(mnIsCopied ? "wifi.copied.button" : "wifi.copy.button"))
                    }
                    .buttonStyle(MNInkButtonStyle())
                }
                Button {
                    mnOnEdit()
                } label: {
                    Text("common.edit.button")
                }
                .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnPistachio))
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnFit(24))
        }
        .background(MNPaint.mnPowder.ignoresSafeArea())
    }

    private func mnJoinCode() -> UIImage? {
        let mnSecurity = mnStay.mnPassword.isEmpty ? "nopass" : "WPA"
        let mnText = "WIFI:T:" + mnSecurity + ";S:" + mnEscaped(mnStay.mnNetwork) + ";P:" + mnEscaped(mnStay.mnPassword) + ";;"
        let mnFilter = CIFilter.qrCodeGenerator()
        mnFilter.message = Data(mnText.utf8)
        mnFilter.correctionLevel = "M"
        if let mnOutput = mnFilter.outputImage {
            if let mnPicture = CIContext().createCGImage(mnOutput, from: mnOutput.extent) {
                return UIImage(cgImage: mnPicture)
            }
        }
        return nil
    }

    private func mnEscaped(_ mnText: String) -> String {
        return mnText.map { mnSign in
            "\\;,:\"".contains(mnSign) ? "\\" + String(mnSign) : String(mnSign)
        }.joined()
    }
}
