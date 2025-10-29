import Foundation

// MARK: - Model
struct Post: Codable {
    let userId: Int?
    let id: Int?
    let title: String?
    let body: String?
}