import Foundation

enum ScheduleStore {
    // Must match the App Groups capability of both the app and widget targets.
    static let groupID = "group.com.zolotarevpasa.lessonboard"
    private static let filename = "schedule-v1.json"
    private static let fallbackKey = "lessonboard-local-v1"

    private static var sharedURL: URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: groupID)?
            .appendingPathComponent(filename)
    }

    static var sharingAvailable: Bool { sharedURL != nil }

    static func load() throws -> ScheduleData {
        let bytes: Data
        if let url = sharedURL {
            if FileManager.default.fileExists(atPath: url.path) {
                bytes = try Data(contentsOf: url)
            } else if let local = UserDefaults.standard.data(forKey: fallbackKey) {
                // Preserve lessons if the app initially ran without the group.
                return try JSONDecoder().decode(ScheduleData.self, from: local)
            } else {
                return ScheduleData()
            }
        } else if let local = UserDefaults.standard.data(forKey: fallbackKey) {
            bytes = local
        } else {
            return ScheduleData()
        }
        return try JSONDecoder().decode(ScheduleData.self, from: bytes)
    }

    static func save(_ schedule: ScheduleData) throws {
        let bytes = try JSONEncoder().encode(schedule)
        if let url = sharedURL {
            try bytes.write(to: url, options: .atomic)
            UserDefaults.standard.removeObject(forKey: fallbackKey)
        } else {
            UserDefaults.standard.set(bytes, forKey: fallbackKey)
        }
    }
}
