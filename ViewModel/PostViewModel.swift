import Foundation
import FoundationNetworking

// MARK: - ViewModel
class PostViewModel {
    private(set) var posts: [Post]? = nil
    
    func fetchPosts(completion: @escaping (Bool) -> Void) {
        let urlString = "https://jsonplaceholder.typicode.com/posts"
        guard let url = URL(string: urlString) else {
            print(" Invalid URL")
            completion(false)
            return
        }
        
        print(" Fetching posts...")
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print(" Failed to fetch posts:", error.localizedDescription)
                self.posts = nil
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
                self.posts = decoded
                print(" Posts fetched successfully!")
                completion(true)
            } catch {
                print(" Decoding error:", error.localizedDescription)
                self.posts = nil
                completion(false)
            }
        }
        task.resume()
    }
    
    func getPostTitles() -> [String]? {
        guard let posts = posts else {
            print(" No posts available to get titles from.")
            return nil
        }
        
        let titles = posts.compactMap { post -> String? in
            if let title = post.title {
                return title
            } else {
                print(" Missing title for post ID:", post.id ?? -1)
                return nil
            }
        }
        
        return titles.isEmpty ? nil : titles
    }
    
    func filterPosts(byUserID id: Int) -> [Post]? {
        guard let posts = posts else {
            print(" Posts are nil, cannot filter.")
            return nil
        }
        
        let filtered = posts.filter { $0.userId == id }
        return filtered.isEmpty ? nil : filtered
    }
}