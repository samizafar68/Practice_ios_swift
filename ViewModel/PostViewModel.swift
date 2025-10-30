import Foundation
import FoundationNetworking

// MARK: - ViewModel
class PostViewModel {
    private(set) var posts: [Post]? = nil
    
    // Properties 
    var currentPage = 1
    let limit = 10
    var lastPageReached = false
    var pageSize: Int { return limit }
    var currentPageNumber: Int { return currentPage }
    var hasMorePages: Bool { return !lastPageReached }
    
    // MARK: - Fetch Posts
    func fetchPosts(completion: @escaping (Bool) -> Void) {
        guard !lastPageReached else {
            print(" No more pages to fetch.")
            completion(false)
            return
        }
        
        let urlString = "https://jsonplaceholder.typicode.com/posts?_page=\(currentPage)&_limit=\(limit)"
        guard let url = URL(string: urlString) else {
            print(" Invalid URL")
            completion(false)
            return
        }
    
        print(" Fetching page \(currentPage)...")
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let self = self else { return }
            
            if let error = error {
                print(" Failed to fetch posts:", error.localizedDescription)
                completion(false)
                return
            }
            
            guard let data = data else {
                print(" No data received.")
                completion(false)
                return
            }
            
            do {
                let decoded = try JSONDecoder().decode([Post].self, from: data)
                if self.posts == nil {
                    self.posts = decoded
                } else {
                    self.posts?.append(contentsOf: decoded)
                }
                
                print(" Page \(self.currentPage) fetched successfully! (\(decoded.count) posts)")
                
                if decoded.count < self.limit  {
                    self.lastPageReached = true
                    print(" Last page reached.")
                } else {
                    self.currentPage += 1
                }
                completion(true)
            } catch {
                print(" Decoding error:", error.localizedDescription)
                completion(false)
            }
        }
        task.resume()
    }
    
    // MARK: - Utility Methods
    func getPostTitles() -> [String]? {
        guard let posts = posts else { return nil }
        let titles = posts.compactMap { $0.title }
        return titles.isEmpty ? nil : titles
    }
    
    func filterPosts(byUserID id: Int) -> [Post]? {
        guard let posts = posts else { return nil }
        let filtered = posts.filter { $0.userId == id }
        return filtered.isEmpty ? nil : filtered
    }
    
    func resetPagination() {
        currentPage = 1
        posts = nil
        lastPageReached = false
        print(" Pagination reset successfully.")
    }
    
    // MARK: - File Handling
    func saveToFile(pageOnly: Bool = false) {
        guard let posts = posts else {
            print(" No posts to save.")
            return
        }
        
        let fileManager = FileManager.default
        let documentsURL = fileManager.currentDirectoryPath
        let fileName = pageOnly ? "Page_\(currentPage - 1)_Posts.json" : "All_Posts.json"
        let filePath = "\(documentsURL)/\(fileName)"
        let fileURL = URL(fileURLWithPath: filePath)
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            
            let dataToSave: [Post]
            if pageOnly {
                let startIndex = max(0, posts.count - limit)
                dataToSave = Array(posts[startIndex..<posts.count])
            } else {
                dataToSave = posts
            }
            
            let data = try encoder.encode(dataToSave)
            try data.write(to: fileURL)
            print(" Saved \(pageOnly ? "current page" : "all posts") to \(fileName)")
        } catch {
            print(" Error saving file:", error.localizedDescription)
        }
    }
    
    func deleteSavedFiles() {
        let fileManager = FileManager.default
        let directory = URL(fileURLWithPath: fileManager.currentDirectoryPath)
        
        do {
            let files = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            let jsonFiles = files.filter { $0.pathExtension == "json" }
            for file in jsonFiles {
                try fileManager.removeItem(at: file)
            }
            print(" All saved JSON files deleted successfully.")
        } catch {
            print(" Error deleting files:", error.localizedDescription)
        }
    }
}
