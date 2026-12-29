import UIKit

struct MNConditionReport {
    private static let mnPage = CGRect(x: 0, y: 0, width: 595, height: 842)
    private static let mnMargin: CGFloat = 40
    private static let mnPhotoHeight: CGFloat = 230

    static func mnPrint(_ mnStay: MNStay) -> URL? {
        let mnData = UIGraphicsPDFRenderer(bounds: mnPage).pdfData { mnContext in
            mnContext.beginPage()
            var mnLine = mnMargin
            mnLine += mnWrite(MNWords.mnLine("report.title.text"), font: MNType.mnPrintTitle, paint: MNPaint.mnInkPrint, top: mnLine) + 6
            mnLine += mnWrite(mnHeading(mnStay), font: MNType.mnPrintBody, paint: MNPaint.mnInkSoftPrint, top: mnLine) + 24
            for mnSnag in mnStay.mnSnags {
                let mnPhoto = MNPhotoDrawer.mnPhoto(mnSnag.mnPhotoName)
                let mnTextHeight = mnMeasure(mnSnag.mnNote, font: MNType.mnPrintBody) + 50
                let mnNeeded = mnTextHeight + (mnPhoto == nil ? 0 : mnPhotoHeight + 10)
                if (mnLine + mnNeeded > mnPage.height - mnMargin && mnLine > mnMargin) {
                    mnContext.beginPage()
                    mnLine = mnMargin
                }
                mnLine += mnWrite(MNWords.mnLine(MNZone.mnTitleKey(mnSnag.mnZone)), font: MNType.mnPrintBold, paint: MNPaint.mnInkPrint, top: mnLine) + 3
                mnLine += mnWrite(mnSnag.mnNote, font: MNType.mnPrintBody, paint: MNPaint.mnInkPrint, top: mnLine) + 3
                mnLine += mnWrite(mnStamp(mnSnag), font: MNType.mnPrintBody, paint: MNPaint.mnInkSoftPrint, top: mnLine) + 10
                if let mnPicture = mnPhoto {
                    let mnScale = min((mnPage.width - mnMargin * 2) / mnPicture.size.width, mnPhotoHeight / mnPicture.size.height)
                    mnPicture.draw(in: CGRect(x: mnMargin, y: mnLine, width: mnPicture.size.width * mnScale, height: mnPicture.size.height * mnScale))
                    mnLine += mnPhotoHeight
                }
                mnLine += 22
            }
        }
        let mnFile = FileManager.default.temporaryDirectory.appendingPathComponent("room-condition.pdf")
        if (FileManager.default.createFile(atPath: mnFile.path, contents: mnData) == true) {
            return mnFile
        }
        return nil
    }

    static func mnStamp(_ mnSnag: MNSnag) -> String {
        let mnMoment = MNClock.mnStampText(mnSnag.mnSpottedOn)
        if (mnSnag.mnPhotoName.isEmpty == true) {
            return String(format: MNWords.mnLine("report.stamp.nophoto"), mnMoment)
        }
        if (mnSnag.mnIsFromGallery == true) {
            return String(format: MNWords.mnLine("report.stamp.gallery"), mnMoment)
        }
        return String(format: MNWords.mnLine("report.stamp.camera"), mnMoment)
    }

    private static func mnHeading(_ mnStay: MNStay) -> String {
        let mnRoom = mnStay.mnRoom.isEmpty ? "–" : mnStay.mnRoom
        return String(format: MNWords.mnLine("report.heading.text"), mnStay.mnHotel, mnRoom, MNClock.mnDayText(mnStay.mnArrival), MNClock.mnDayText(mnStay.mnDeparture))
    }

    private static func mnAttributes(font: UIFont, paint: UIColor) -> [NSAttributedString.Key : Any] {
        return [
            .font : font,
            .foregroundColor : paint
        ]
    }

    private static func mnMeasure(_ mnText: String, font: UIFont) -> CGFloat {
        let mnRoom = CGSize(width: mnPage.width - mnMargin * 2, height: 600)
        return ceil((mnText as NSString).boundingRect(with: mnRoom, options: .usesLineFragmentOrigin, attributes: mnAttributes(font: font, paint: MNPaint.mnInkPrint), context: nil).height)
    }

    private static func mnWrite(_ mnText: String, font: UIFont, paint: UIColor, top: CGFloat) -> CGFloat {
        let mnHeight = mnMeasure(mnText, font: font)
        let mnBox = CGRect(x: mnMargin, y: top, width: mnPage.width - mnMargin * 2, height: mnHeight)
        (mnText as NSString).draw(with: mnBox, options: .usesLineFragmentOrigin, attributes: mnAttributes(font: font, paint: paint), context: nil)
        return mnHeight
    }
}
