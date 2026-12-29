import SwiftUI

extension Color {
    init(mnHex: UInt) {
        self.init(red: Double((mnHex >> 16) & 0xFF) / 255, green: Double((mnHex >> 8) & 0xFF) / 255, blue: Double(mnHex & 0xFF) / 255)
    }
}

struct MNPaint {
    static let mnPowder = Color(mnHex: 0xDCE6F2)
    static let mnFrost = Color(mnHex: 0xF1F5FA)
    static let mnLilac = Color(mnHex: 0xD9D0F0)
    static let mnButter = Color(mnHex: 0xF8E7A8)
    static let mnPistachio = Color(mnHex: 0xCFE5C4)
    static let mnRose = Color(mnHex: 0xF5CEDA)
    static let mnInk = Color(mnHex: 0x2B2A4C)
    static let mnInkSoft = Color(mnHex: 0x5A5978)
    static let mnDusk = Color(mnHex: 0x23223F)
    static let mnDuskLine = Color(mnHex: 0xB9B6DC)
    static let mnPistachioDeep = Color(mnHex: 0x3F6B3A)
    static let mnRoseDeep = Color(mnHex: 0x9C2F54)
    static let mnClear = Color.clear
    static let mnInkPrint = UIColor(red: 0.17, green: 0.16, blue: 0.30, alpha: 1)
    static let mnInkSoftPrint = UIColor(red: 0.35, green: 0.35, blue: 0.47, alpha: 1)
}

struct MNType {
    static let mnRoomNumber = Font.system(size: MNMetric.mnFit(96), weight: .heavy, design: .rounded)
    static let mnHuge = Font.system(size: MNMetric.mnFit(44), weight: .heavy, design: .rounded)
    static let mnTitle = Font.system(size: MNMetric.mnFit(30), weight: .heavy, design: .rounded)
    static let mnFigure = Font.system(size: MNMetric.mnFit(22), weight: .bold, design: .rounded)
    static let mnBody = Font.system(size: MNMetric.mnFit(17), weight: .medium, design: .rounded)
    static let mnBodyBold = Font.system(size: MNMetric.mnFit(17), weight: .bold, design: .rounded)
    static let mnSmall = Font.system(size: MNMetric.mnFit(14), weight: .semibold, design: .rounded)
    static let mnTab = Font.system(size: MNMetric.mnFit(11), weight: .bold, design: .rounded)
    static let mnPrintTitle = UIFont.systemFont(ofSize: 22, weight: .bold)
    static let mnPrintBody = UIFont.systemFont(ofSize: 12, weight: .regular)
    static let mnPrintBold = UIFont.systemFont(ofSize: 13, weight: .semibold)

    static func mnEmoji(height: CGFloat) -> Font {
        return Font.system(size: height * 0.62)
    }
}

struct MNMetric {
    static let mnIsPad = (UIDevice.current.userInterfaceIdiom == .pad)
    static let mnTorchRadius: CGFloat = mnIsPad ? 105 : 46
    static let mnKeysPerRow = mnIsPad ? 5 : 3
    static let mnEdge: CGFloat = mnIsPad ? 64 : 18
    static let mnGap = mnFit(12)
    static let mnTileInset = mnFit(20)
    static let mnTileRadius = mnFit(40)
    static let mnPhotoRadius = mnFit(30)
    static let mnButtonHeight = mnFit(58)
    static let mnBarHeight = mnFit(68)
    static let mnBarClearance = mnFit(100)

    static func mnFit(_ mnPhoneSize: CGFloat) -> CGFloat {
        return mnIsPad ? mnPhoneSize * 1.45 : mnPhoneSize
    }
}

extension View {
    func mnTile(_ mnPaint: Color) -> some View {
        self
            .padding(MNMetric.mnTileInset)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(mnPaint)
            .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous))
    }

    func mnPillLabel(_ mnPaint: Color) -> some View {
        self
            .font(MNType.mnSmall)
            .foregroundColor(MNPaint.mnInk)
            .padding(.horizontal, MNMetric.mnFit(16))
            .frame(minHeight: MNMetric.mnFit(44))
            .background(mnPaint)
            .clipShape(Capsule())
    }
}
