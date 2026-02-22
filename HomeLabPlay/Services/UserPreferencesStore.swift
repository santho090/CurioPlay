import Foundation

final class UserPreferencesStore: ObservableObject {
    @Published private(set) var preferences: UserPreferences

    private let defaults: UserDefaults
    private let key = "user_preferences_v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        guard
            let data = defaults.data(forKey: key),
            let decoded = try? JSONDecoder().decode(UserPreferences.self, from: data)
        else {
            self.preferences = .empty
            return
        }

        self.preferences = decoded
    }

    func save(_ preferences: UserPreferences) {
        self.preferences = preferences
        if let data = try? JSONEncoder().encode(preferences) {
            defaults.set(data, forKey: key)
        }
    }

    func clear() {
        preferences = .empty
        defaults.removeObject(forKey: key)
    }
}
