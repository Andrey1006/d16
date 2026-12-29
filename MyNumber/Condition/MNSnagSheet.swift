import AVFoundation
import SwiftUI

struct MNLensTicket: Identifiable {
    let id: Int
}

struct MNSnagSheet: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.dismiss) private var mnDismiss
    @Environment(\.openURL) private var mnOpenURL
    @State private var mnPhoto: UIImage?
    @State private var mnLens: MNLensTicket?
    @State private var mnIsCameraDenied = false
    @State private var mnSnag: MNSnag

    private let mnCameraId = UIImagePickerController.SourceType.camera.rawValue
    private let mnGalleryId = UIImagePickerController.SourceType.photoLibrary.rawValue

    init(mnSnag: MNSnag) {
        _mnSnag = State(initialValue: mnSnag)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                MNSheetTitle(mnTitleKey: "snag.sheet.title") {
                    mnDismiss()
                }
                mnPhotoFrame
                HStack(spacing: MNMetric.mnGap) {
                    if (UIImagePickerController.isSourceTypeAvailable(.camera) == true) {
                        Button {
                            mnOpenCamera()
                        } label: {
                            Label("snag.camera.button", systemImage: "camera.fill")
                        }
                        .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnButter))
                    }
                    Button {
                        mnLens = MNLensTicket(id: mnGalleryId)
                    } label: {
                        Label("snag.gallery.button", systemImage: "photo.fill")
                    }
                    .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnFrost))
                }
                MNField(mnTitleKey: "field.snag.title", mnPlaceholderKey: "field.snag.placeholder", mnText: $mnSnag.mnNote)
                MNZonePicker(mnZone: $mnSnag.mnZone)
                Button {
                    mnKeep()
                } label: {
                    Text("common.save.button")
                }
                .buttonStyle(MNInkButtonStyle())
                .disabled(MNWords.mnTrimmed(mnSnag.mnNote).isEmpty)
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnFit(24))
        }
        .scrollDismissesKeyboard(.interactively)
        .background(MNPaint.mnPowder.ignoresSafeArea())
        .fullScreenCover(item: $mnLens) { mnChosen in
            MNLens(mnSource: mnChosen.id == mnCameraId ? .camera : .photoLibrary) { mnTaken in
                if let mnPicture = mnTaken {
                    mnPhoto = mnPicture
                    mnSnag.mnIsFromGallery = (mnChosen.id == mnGalleryId)
                    mnSnag.mnSpottedOn = Date()
                }
                mnLens = nil
            }
            .ignoresSafeArea()
        }
        .alert("snag.denied.title", isPresented: $mnIsCameraDenied) {
            Button("common.cancel.button", role: .cancel) {
            }
            Button("room.blocked.button") {
                if let mnLink = URL(string: UIApplication.openSettingsURLString) {
                    mnOpenURL(mnLink)
                }
            }
        } message: {
            Text("snag.denied.text")
        }
    }

    private var mnPhotoFrame: some View {
        Group {
            if let mnPicture = mnPhoto {
                MNPaint.mnFrost
                    .overlay {
                        Image(uiImage: mnPicture)
                            .resizable()
                            .scaledToFill()
                    }
            } else {
                MNSnagPhoto(mnSnag: mnSnag)
            }
        }
        .frame(height: MNMetric.mnFit(210))
        .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous))
    }

    private func mnOpenCamera() {
        let mnStatus = AVCaptureDevice.authorizationStatus(for: .video)
        if (mnStatus == .denied || mnStatus == .restricted) {
            MNTouch.mnRefusal()
            mnIsCameraDenied = true
        } else {
            mnLens = MNLensTicket(id: mnCameraId)
        }
    }

    private func mnKeep() {
        if var mnStay = mnStore.mnCurrentStay {
            mnSnag.mnNote = MNWords.mnTrimmed(mnSnag.mnNote)
            if let mnPicture = mnPhoto {
                MNPhotoDrawer.mnThrowAway(mnSnag.mnPhotoName)
                mnSnag.mnPhotoName = MNPhotoDrawer.mnKeep(mnPicture)
            }
            if let mnPlace = mnStay.mnSnags.firstIndex(where: { mnKnown in
                mnKnown.id == mnSnag.id
            }) {
                mnStay.mnSnags[mnPlace] = mnSnag
            } else {
                mnStay.mnSnags.append(mnSnag)
            }
            mnStore.mnKeepStay(mnStay)
            MNTouch.mnLatch()
        }
        mnDismiss()
    }
}

struct MNLens: UIViewControllerRepresentable {
    let mnSource: UIImagePickerController.SourceType
    let mnOnFinish: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let mnPicker = UIImagePickerController()
        mnPicker.sourceType = mnSource
        mnPicker.delegate = context.coordinator
        return mnPicker
    }

    func updateUIViewController(_ mnPicker: UIImagePickerController, context: Context) {
    }

    func makeCoordinator() -> MNLensDelegate {
        return MNLensDelegate(mnOnFinish: mnOnFinish)
    }
}

class MNLensDelegate: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    let mnOnFinish: (UIImage?) -> Void

    init(mnOnFinish: @escaping (UIImage?) -> Void) {
        self.mnOnFinish = mnOnFinish
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        mnOnFinish(info[.originalImage] as? UIImage)
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        mnOnFinish(nil)
    }
}
