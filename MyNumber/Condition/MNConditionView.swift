import SwiftUI

struct MNReportTicket: Identifiable {
    let id: URL
}

struct MNConditionView: View {
    @EnvironmentObject private var mnStore: MNStore
    @Binding var mnPath: NavigationPath
    @State private var mnIsAdding = false
    @State private var mnReport: MNReportTicket?

    var body: some View {
        Group {
            if let mnStay = mnStore.mnCurrentStay {
                if (mnStay.mnSnags.isEmpty == true) {
                    MNEmptyRoom(mnArtName: "artemptycondition", mnEmoji: "📸", mnTitleKey: "condition.empty.title", mnTextKey: "condition.empty.text", mnButtonKey: "condition.add.button") {
                        mnIsAdding = true
                    }
                    .frame(maxHeight: .infinity)
                    .padding(.bottom, MNMetric.mnBarClearance)
                } else {
                    mnSnagBoard(mnStay)
                }
            } else {
                MNNoStay()
            }
        }
        .sheet(isPresented: $mnIsAdding) {
            MNSnagSheet(mnSnag: MNSnag())
        }
        .sheet(item: $mnReport) { mnReady in
            MNShareSheet(mnFile: mnReady.id)
        }
    }

    private func mnSnagBoard(_ mnStay: MNStay) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: MNMetric.mnGap) {
                MNScreenTitle(mnTitleKey: "condition.screen.title", mnTextKey: "condition.screen.text")
                HStack(spacing: MNMetric.mnGap) {
                    Button {
                        mnIsAdding = true
                    } label: {
                        Text("condition.add.button")
                    }
                    .buttonStyle(MNInkButtonStyle())
                    Button {
                        if let mnFile = MNConditionReport.mnPrint(mnStay) {
                            mnReport = MNReportTicket(id: mnFile)
                        } else {
                            MNTouch.mnRefusal()
                        }
                    } label: {
                        Text("condition.report.button")
                    }
                    .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnButter))
                }
                .padding(.vertical, 6)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: MNMetric.mnGap), GridItem(.flexible(), spacing: MNMetric.mnGap)], spacing: MNMetric.mnGap) {
                    ForEach(mnStay.mnSnags) { mnSnag in
                        Button {
                            mnPath.append(MNRoute(mnPlace: MNRoute.mnSnag, mnTarget: mnSnag.id))
                        } label: {
                            MNSnagCard(mnSnag: mnSnag)
                        }
                        .buttonStyle(MNTileButtonStyle())
                    }
                }
            }
            .padding(.horizontal, MNMetric.mnEdge)
            .padding(.bottom, MNMetric.mnBarClearance)
        }
    }
}

struct MNSnagCard: View {
    let mnSnag: MNSnag

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MNSnagPhoto(mnSnag: mnSnag)
                .frame(height: MNMetric.mnFit(120))
                .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnPhotoRadius, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: mnSnag.mnNote)
                    .font(MNType.mnBodyBold)
                    .foregroundColor(MNPaint.mnInk)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(LocalizedStringKey(MNZone.mnTitleKey(mnSnag.mnZone)))
                    .font(MNType.mnSmall)
                    .foregroundColor(MNPaint.mnInkSoft)
            }
            .padding(.horizontal, MNMetric.mnFit(10))
            .padding(.bottom, MNMetric.mnFit(12))
            Spacer(minLength: 0)
        }
        .padding(MNMetric.mnFit(8))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(MNPaint.mnFrost)
        .clipShape(RoundedRectangle(cornerRadius: MNMetric.mnPhotoRadius + 8, style: .continuous))
    }
}

struct MNSnagPhoto: View {
    let mnSnag: MNSnag

    var body: some View {
        MNPaint.mnRose
            .overlay {
                if let mnPhoto = MNPhotoDrawer.mnPhoto(mnSnag.mnPhotoName) {
                    Image(uiImage: mnPhoto)
                        .resizable()
                        .scaledToFill()
                } else {
                    Text(verbatim: MNZone.mnEmoji(mnSnag.mnZone))
                        .font(MNType.mnHuge)
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}
