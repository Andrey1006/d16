import SwiftUI

struct MNLobby: View {
    @EnvironmentObject private var mnStore: MNStore
    @State private var mnRoomPath = NavigationPath()
    @State private var mnConditionPath = NavigationPath()
    @State private var mnLeavePath = NavigationPath()
    @State private var mnTripsPath = NavigationPath()

    var body: some View {
        TabView(selection: $mnStore.mnSelectedTab) {
            NavigationStack(path: $mnRoomPath) {
                MNRoomView(mnPath: $mnRoomPath)
                    .modifier(MNTabRoot())
            }
            .tag(MNTab.mnRoom)
            NavigationStack(path: $mnConditionPath) {
                MNConditionView(mnPath: $mnConditionPath)
                    .modifier(MNTabRoot())
            }
            .tag(MNTab.mnCondition)
            NavigationStack(path: $mnLeavePath) {
                MNLeaveView(mnPath: $mnLeavePath)
                    .modifier(MNTabRoot())
            }
            .tag(MNTab.mnLeave)
            NavigationStack {
                MNMinibarView()
                    .modifier(MNTabRoot())
            }
            .tag(MNTab.mnMinibar)
            NavigationStack(path: $mnTripsPath) {
                MNTripsView(mnPath: $mnTripsPath)
                    .modifier(MNTabRoot())
            }
            .tag(MNTab.mnTrips)
        }
        .tint(MNPaint.mnInk)
        .overlay(alignment: .bottom) {
            if (mnOpenPath.isEmpty == true) {
                MNTabBar()
            }
        }
        .onChange(of: mnStore.mnCurrentStay == nil) { mnIsEmpty in
            if (mnIsEmpty == true) {
                mnRoomPath = NavigationPath()
                mnConditionPath = NavigationPath()
                mnLeavePath = NavigationPath()
            }
        }
    }

    private var mnOpenPath: NavigationPath {
        if (mnStore.mnSelectedTab == MNTab.mnRoom) {
            return mnRoomPath
        } else if (mnStore.mnSelectedTab == MNTab.mnCondition) {
            return mnConditionPath
        } else if (mnStore.mnSelectedTab == MNTab.mnLeave) {
            return mnLeavePath
        } else if (mnStore.mnSelectedTab == MNTab.mnTrips) {
            return mnTripsPath
        }
        return NavigationPath()
    }
}

struct MNTabRoot: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(MNPaint.mnPowder.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
            .navigationDestination(for: MNRoute.self) { mnRoute in
                MNRouteView(mnRoute: mnRoute)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(MNPaint.mnPowder.ignoresSafeArea())
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbarBackground(MNPaint.mnPowder, for: .navigationBar)
                    .toolbar(.hidden, for: .tabBar)
            }
    }
}

struct MNRouteView: View {
    let mnRoute: MNRoute

    var body: some View {
        if (mnRoute.mnPlace == MNRoute.mnSettings) {
            MNSettingsView()
        } else if (mnRoute.mnPlace == MNRoute.mnStashes) {
            MNStashView()
        } else if (mnRoute.mnPlace == MNRoute.mnSnag) {
            MNSnagView(mnSnagId: mnRoute.mnTarget)
        } else if (mnRoute.mnPlace == MNRoute.mnVerdict) {
            MNVerdictView()
        } else {
            MNTripView(mnTripId: mnRoute.mnTarget)
        }
    }
}
