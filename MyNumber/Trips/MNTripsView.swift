import SwiftUI

struct MNTripsView: View {
    @EnvironmentObject private var mnStore: MNStore
    @Binding var mnPath: NavigationPath

    var body: some View {
        if (mnStore.mnArchive.isEmpty == true) {
            MNEmptyRoom(mnArtName: "artemptytrips", mnEmoji: "🪝", mnTitleKey: "trips.empty.title", mnTextKey: "trips.empty.text", mnButtonKey: mnStore.mnCurrentStay == nil ? "nostay.checkin.button" : "trips.empty.button") {
                if (mnStore.mnCurrentStay == nil) {
                    mnStore.mnCheckinDraft = mnStore.mnFreshDraft()
                } else {
                    mnStore.mnSelectedTab = MNTab.mnRoom
                }
            }
            .frame(maxHeight: .infinity)
            .padding(.bottom, MNMetric.mnBarClearance)
        } else {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    MNScreenTitle(mnTitleKey: "trips.screen.title", mnTextKey: "trips.screen.text")
                    mnTotals
                    if (mnHasSamples == true) {
                        Button {
                            mnStore.mnForgetSampleTrips()
                        } label: {
                            Text("trips.samples.button")
                                .mnPillLabel(MNPaint.mnButter)
                        }
                        .buttonStyle(MNTileButtonStyle())
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    ForEach(mnYears, id: \.self) { mnYear in
                        mnYearBoard(mnYear)
                    }
                }
                .padding(.horizontal, MNMetric.mnEdge)
                .padding(.bottom, MNMetric.mnBarClearance)
            }
        }
    }

    private var mnHasSamples: Bool {
        return mnStore.mnArchive.contains { mnTrip in
            mnTrip.mnIsSample == true
        }
    }

    private var mnYears: [Int] {
        let mnAllYears = mnStore.mnArchive.map { mnTrip in
            mnYear(of: mnTrip)
        }
        return Array(Set(mnAllYears)).sorted(by: >)
    }

    private func mnYear(of mnTrip: MNStay) -> Int {
        return Calendar.current.component(.year, from: mnTrip.mnArrival)
    }

    private var mnTotals: some View {
        let mnNights = mnStore.mnArchive.reduce(0) { mnSum, mnTrip in
            mnSum + mnTrip.mnNights
        }
        let mnReturns = mnStore.mnArchive.filter { mnTrip in
            mnTrip.mnVerdict == MNVerdict.mnReturn
        }
        return HStack(spacing: MNMetric.mnGap) {
            mnTotal(mnNumber: mnNights, mnKey: "trips.nights.caption", mnPaint: MNPaint.mnLilac)
            mnTotal(mnNumber: mnReturns.count, mnKey: "trips.returns.caption", mnPaint: MNPaint.mnPistachio)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func mnTotal(mnNumber: Int, mnKey: String, mnPaint: Color) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: String(mnNumber))
                .font(MNType.mnHuge)
            Text(LocalizedStringKey(mnKey))
                .font(MNType.mnSmall)
        }
        .foregroundColor(MNPaint.mnInk)
        .mnTile(mnPaint)
        .accessibilityElement(children: .combine)
    }

    private func mnYearBoard(_ mnShownYear: Int) -> some View {
        let mnTrips = mnStore.mnArchive.filter { mnTrip in
            mnYear(of: mnTrip) == mnShownYear
        }.sorted { mnLeft, mnRight in
            mnLeft.mnArrival > mnRight.mnArrival
        }
        return VStack(alignment: .leading, spacing: 14) {
            Text(verbatim: String(mnShownYear))
                .font(MNType.mnFigure)
                .foregroundColor(MNPaint.mnFrost)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: MNMetric.mnKeysPerRow), spacing: 16) {
                ForEach(mnTrips) { mnTrip in
                    Button {
                        mnPath.append(MNRoute(mnPlace: MNRoute.mnTrip, mnTarget: mnTrip.id))
                    } label: {
                        MNKeyOnHook(mnTrip: mnTrip)
                    }
                    .buttonStyle(MNTileButtonStyle())
                }
            }
        }
        .mnTile(MNPaint.mnInk)
    }
}

struct MNKeyOnHook: View {
    let mnTrip: MNStay

    var body: some View {
        VStack(spacing: 6) {
            VStack(spacing: 2) {
                Text(verbatim: mnTrip.mnRoom.isEmpty ? "–" : mnTrip.mnRoom)
                    .font(MNType.mnFigure)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(verbatim: MNClock.mnDayText(mnTrip.mnArrival))
                    .font(MNType.mnTab)
                    .lineLimit(1)
            }
            .foregroundColor(MNPaint.mnInk)
            .padding(.horizontal, MNMetric.mnFit(8))
            .padding(.top, MNMetric.mnFit(44))
            .frame(maxWidth: .infinity, minHeight: MNMetric.mnFit(128))
            .background {
                MNHangerShape(mnHoleRatio: 0.26)
                    .fill(mnTrip.mnVerdict == MNVerdict.mnNever ? MNPaint.mnRose : MNPaint.mnPistachio, style: FillStyle(eoFill: true))
            }
            Text(verbatim: mnTrip.mnCity.isEmpty ? mnTrip.mnHotel : mnTrip.mnCity)
                .font(MNType.mnSmall)
                .foregroundColor(MNPaint.mnFrost)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(Text(LocalizedStringKey(mnTrip.mnVerdict == MNVerdict.mnNever ? "hanger.never.title" : "hanger.return.title")))
    }
}
