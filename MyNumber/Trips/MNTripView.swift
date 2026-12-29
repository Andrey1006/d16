import SwiftUI

struct MNTripView: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.dismiss) private var mnDismiss
    @State private var mnIsDeleting = false
    @State private var mnNote = ""
    let mnTripId: UUID

    var body: some View {
        ScrollView(showsIndicators: false) {
            if let mnTrip = mnFoundTrip {
                VStack(alignment: .leading, spacing: 16) {
                    mnHeading(mnTrip)
                    MNDoorHanger(mnVerdict: mnVerdictBinding(mnTrip))
                        .frame(maxWidth: .infinity)
                    MNField(mnTitleKey: "field.verdict.title", mnPlaceholderKey: "field.verdict.placeholder", mnText: $mnNote)
                    if (mnNote != mnTrip.mnNote) {
                        Button {
                            mnKeepNote(mnTrip)
                        } label: {
                            Text("common.save.button")
                        }
                        .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnButter))
                    }
                    mnFacts(mnTrip)
                    if (mnTrip.mnSnags.isEmpty == false) {
                        mnSnags(mnTrip)
                    }
                    if (mnStore.mnCurrentStay == nil) {
                        Button {
                            mnStore.mnCheckinDraft = mnTrip.mnNextVisit()
                        } label: {
                            Text("trip.again.button")
                        }
                        .buttonStyle(MNInkButtonStyle())
                    }
                    Button {
                        mnIsDeleting = true
                    } label: {
                        Text("trip.delete.button")
                    }
                    .buttonStyle(MNSoftButtonStyle(mnPaint: MNPaint.mnRose))
                }
                .padding(.horizontal, MNMetric.mnEdge)
                .padding(.bottom, MNMetric.mnFit(24))
                .onAppear {
                    mnNote = mnTrip.mnNote
                }
                .alert("trip.delete.title", isPresented: $mnIsDeleting) {
                    Button("common.cancel.button", role: .cancel) {
                    }
                    Button("common.delete.button", role: .destructive) {
                        mnDismiss()
                        mnStore.mnForgetTrip(mnTrip)
                    }
                } message: {
                    Text("trip.delete.text")
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var mnFoundTrip: MNStay? {
        return mnStore.mnArchive.first { mnTrip in
            mnTrip.id == mnTripId
        }
    }

    private func mnHeading(_ mnTrip: MNStay) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: mnTrip.mnHotel)
                .font(MNType.mnTitle)
                .foregroundColor(MNPaint.mnInk)
            if (mnTrip.mnCity.isEmpty == false) {
                Text(verbatim: mnTrip.mnCity)
                    .font(MNType.mnBody)
                    .foregroundColor(MNPaint.mnInkSoft)
            }
        }
        .padding(.top, MNMetric.mnFit(12))
    }

    private func mnFacts(_ mnTrip: MNStay) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            mnFact(mnKey: "trip.room.caption", mnValue: mnTrip.mnRoom.isEmpty ? "–" : mnTrip.mnRoom)
            mnFact(mnKey: "trip.dates.caption", mnValue: MNClock.mnDayText(mnTrip.mnArrival) + " – " + MNClock.mnDayText(mnTrip.mnDeparture))
            mnFact(mnKey: "trip.nights.caption", mnValue: String(mnTrip.mnNights))
            mnFact(mnKey: "trip.bar.caption", mnValue: MNWords.mnMoney(mnTrip.mnBarTotal, currency: mnTrip.mnCurrency))
        }
        .mnTile(MNPaint.mnFrost)
    }

    private func mnFact(mnKey: String, mnValue: String) -> some View {
        HStack {
            Text(LocalizedStringKey(mnKey))
                .font(MNType.mnBody)
                .foregroundColor(MNPaint.mnInkSoft)
            Spacer()
            Text(verbatim: mnValue)
                .font(MNType.mnBodyBold)
                .foregroundColor(MNPaint.mnInk)
        }
        .accessibilityElement(children: .combine)
    }

    private func mnSnags(_ mnTrip: MNStay) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: MNMetric.mnGap), GridItem(.flexible(), spacing: MNMetric.mnGap)], spacing: MNMetric.mnGap) {
            ForEach(mnTrip.mnSnags) { mnSnag in
                MNSnagCard(mnSnag: mnSnag)
            }
        }
    }

    private func mnVerdictBinding(_ mnTrip: MNStay) -> Binding<Int> {
        return Binding {
            mnTrip.mnVerdict
        } set: { mnTurned in
            var mnRewritten = mnTrip
            mnRewritten.mnVerdict = mnTurned
            mnStore.mnRewriteTrip(mnRewritten)
        }
    }

    private func mnKeepNote(_ mnTrip: MNStay) {
        var mnRewritten = mnTrip
        mnRewritten.mnNote = MNWords.mnTrimmed(mnNote)
        mnNote = mnRewritten.mnNote
        mnStore.mnRewriteTrip(mnRewritten)
        MNTouch.mnLatch()
    }
}
