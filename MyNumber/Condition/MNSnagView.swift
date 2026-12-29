import SwiftUI

struct MNSnagView: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.dismiss) private var mnDismiss
    @State private var mnIsEditing = false
    @State private var mnIsDeleting = false
    let mnSnagId: UUID

    var body: some View {
        ScrollView(showsIndicators: false) {
            if let mnSnag = mnFoundSnag {
                VStack(alignment: .leading, spacing: 16) {
                    if let mnPhoto = MNPhotoDrawer.mnPhoto(mnSnag.mnPhotoName) {
                        Image(uiImage: mnPhoto)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnPhotoRadius, style: .continuous))
                            .frame(maxWidth: .infinity)
                            .accessibilityLabel(Text(verbatim: mnSnag.mnNote))
                    } else {
                        MNSnagPhoto(mnSnag: mnSnag)
                            .frame(height: MNMetric.mnFit(220))
                            .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnTileRadius, style: .continuous))
                    }
                    Text(verbatim: mnSnag.mnNote)
                        .font(MNType.mnTitle)
                        .foregroundColor(MNPaint.mnInk)
                    Text(LocalizedStringKey(MNZone.mnTitleKey(mnSnag.mnZone)))
                        .mnPillLabel(MNPaint.mnLilac)
                    Text(verbatim: MNConditionReport.mnStamp(mnSnag))
                        .font(MNType.mnBody)
                        .foregroundColor(MNPaint.mnInkSoft)
                    Button {
                        mnIsEditing = true
                    } label: {
                        Text(LocalizedStringKey(mnSnag.mnPhotoName.isEmpty ? "snag.addphoto.button" : "common.edit.button"))
                    }
                    .buttonStyle(MNInkButtonStyle())
                    Button {
                        mnIsDeleting = true
                    } label: {
                        Text("common.delete.button")
                    }
                    .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnRose))
                }
                .padding(MNMetric.mnEdge)
                .sheet(isPresented: $mnIsEditing) {
                    MNSnagSheet(mnSnag: mnSnag)
                }
                .alert("snag.delete.title", isPresented: $mnIsDeleting) {
                    Button("common.cancel.button", role: .cancel) {
                    }
                    Button("common.delete.button", role: .destructive) {
                        mnDelete(mnSnag)
                    }
                } message: {
                    Text("snag.delete.text")
                }
            }
        }
    }

    private var mnFoundSnag: MNSnag? {
        return mnStore.mnCurrentStay?.mnSnags.first { mnSnag in
            mnSnag.id == mnSnagId
        }
    }

    private func mnDelete(_ mnSnag: MNSnag) {
        if var mnStay = mnStore.mnCurrentStay {
            MNPhotoDrawer.mnThrowAway(mnSnag.mnPhotoName)
            mnStay.mnSnags.removeAll { mnKnown in
                mnKnown.id == mnSnag.id
            }
            mnStore.mnKeepStay(mnStay)
        }
        mnDismiss()
    }
}
