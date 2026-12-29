import UIKit

struct MNPhotoDrawer {
    private static let mnLongSide: CGFloat = 1600
    private static let mnViewed = NSCache<NSString, UIImage>()

    static func mnKeep(_ mnPhoto: UIImage) -> String {
        let mnName = UUID().uuidString + ".jpg"
        let mnSide = max(mnPhoto.size.width, mnPhoto.size.height)
        let mnScale = min(mnLongSide / max(mnSide, 1), 1)
        let mnSize = CGSize(width: mnPhoto.size.width * mnScale, height: mnPhoto.size.height * mnScale)
        let mnFormat = UIGraphicsImageRendererFormat()
        mnFormat.scale = 1
        let mnSmaller = UIGraphicsImageRenderer(size: mnSize, format: mnFormat).image { mnContext in
            mnPhoto.draw(in: CGRect(origin: .zero, size: mnSize))
        }
        if let mnData = mnSmaller.jpegData(compressionQuality: 0.75) {
            if (FileManager.default.createFile(atPath: mnPath(mnName), contents: mnData) == true) {
                mnViewed.setObject(mnSmaller, forKey: mnName as NSString)
                return mnName
            }
        }
        return ""
    }

    static func mnPhoto(_ mnName: String) -> UIImage? {
        if (mnName.isEmpty == true) {
            return nil
        }
        if let mnReady = mnViewed.object(forKey: mnName as NSString) {
            return mnReady
        }
        if let mnStored = UIImage(contentsOfFile: mnPath(mnName)) {
            mnViewed.setObject(mnStored, forKey: mnName as NSString)
            return mnStored
        }
        return nil
    }

    static func mnThrowAway(_ mnName: String) {
        if (mnName.isEmpty == true) {
            return
        }
        mnViewed.removeObject(forKey: mnName as NSString)
        unlink(mnPath(mnName))
    }

    private static func mnPath(_ mnName: String) -> String {
        if let mnFolder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            return mnFolder.appendingPathComponent(mnName).path
        }
        return NSTemporaryDirectory() + mnName
    }
}
