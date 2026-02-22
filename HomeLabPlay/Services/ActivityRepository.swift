import Foundation

protocol ActivityRepository {
    func fetchAllActivities() throws -> [Activity]
}

enum ActivityRepositoryError: LocalizedError {
    case missingFile(String)
    case decodeFailed

    var errorDescription: String? {
        switch self {
        case .missingFile(let fileName):
            return "Could not find file \(fileName) in app bundle."
        case .decodeFailed:
            return "Could not decode activities JSON."
        }
    }
}
