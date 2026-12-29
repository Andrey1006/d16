import SwiftUI

struct MNFrontDoor: View {
    @EnvironmentObject private var mnStore: MNStore
    @Environment(\.scenePhase) private var mnScenePhase

    var body: some View {
        Group {
            if (mnStore.mnHasCheckedInOnce == true) {
                MNLobby()
                    .fullScreenCover(item: $mnStore.mnCheckinDraft) { mnDraft in
                        MNCheckinView(mnDraft: mnDraft, mnIsFirstTime: false)
                    }
            } else {
                MNCheckinView(mnDraft: mnStore.mnFreshDraft(), mnIsFirstTime: true)
            }
        }
        .onChange(of: mnScenePhase) { mnPhase in
            if (mnPhase == .active) {
                mnStore.mnCheckReminderPermission()
            }
        }
    }
}
