import Foundation

final class UserActivityStore: ObservableObject {
    @Published private(set) var savedActivityIDs: Set<String>
    @Published private(set) var triedActivityIDs: Set<String>
    @Published private(set) var lovedActivityIDs: Set<String>

    private let defaults: UserDefaults
    private let savedKey = "saved_activity_ids"
    private let triedKey = "tried_activity_ids"
    private let lovedKey = "loved_activity_ids"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.savedActivityIDs = Set(defaults.stringArray(forKey: savedKey) ?? [])
        self.triedActivityIDs = Set(defaults.stringArray(forKey: triedKey) ?? [])
        self.lovedActivityIDs = Set(defaults.stringArray(forKey: lovedKey) ?? [])
    }

    func toggleSaved(activityID: String) {
        if savedActivityIDs.contains(activityID) {
            savedActivityIDs.remove(activityID)
        } else {
            savedActivityIDs.insert(activityID)
        }
        persist(savedActivityIDs, key: savedKey)
    }

    func markTried(activityID: String, loved: Bool = false) {
        triedActivityIDs.insert(activityID)
        persist(triedActivityIDs, key: triedKey)

        if loved {
            lovedActivityIDs.insert(activityID)
            persist(lovedActivityIDs, key: lovedKey)
        }
    }

    private func persist(_ values: Set<String>, key: String) {
        defaults.set(Array(values).sorted(), forKey: key)
    }
}
