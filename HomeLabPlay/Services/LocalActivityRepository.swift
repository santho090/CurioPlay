import Foundation

struct LocalActivityRepository: ActivityRepository {
    private let bundle: Bundle
    private let fileName: String

    init(bundle: Bundle = .main, fileName: String = "activities.seed") {
        self.bundle = bundle
        self.fileName = fileName
    }

    func fetchAllActivities() throws -> [Activity] {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw ActivityRepositoryError.missingFile("\(fileName).json")
        }

        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        guard let activities = try? decoder.decode([Activity].self, from: data) else {
            throw ActivityRepositoryError.decodeFailed
        }

        return activities
    }
}
