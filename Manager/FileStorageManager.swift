import Foundation

// MARK: - File Storage Manager
class FileStorageManager {
    static let shared = FileStorageManager()
    private init() {}
    
    private let fileName = "SavedLocations.json"
    
    // MARK: - File URL
    private var fileURL: URL {
        let currentPath = FileManager.default.currentDirectoryPath
        let url = URL(fileURLWithPath: currentPath).appendingPathComponent(fileName)
        return url
    }
    
    // MARK: - Save Data
    func save<T: Encodable>(_ data: T) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let encodedData = try encoder.encode(data)
        try encodedData.write(to: fileURL, options: [.atomic])
    }
    
    // MARK: - Load Data
    func load<T: Decodable>(_ type: T.Type) throws -> T {
        let url = fileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw NSError(domain: "FileStorageManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "File not found"])
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    // MARK: - Delete File
    func deleteFile() throws {
        let url = fileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw NSError(domain: "FileStorageManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "File not found"])
        }
        try FileManager.default.removeItem(at: url)
    }
}
