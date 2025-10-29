import Foundation
import FoundationNetworking

@main
struct App {
    static func main() {
        let viewModel = PostViewModel()

        viewModel.fetchPosts { success in
            if success, let posts = viewModel.posts {
                print("\n Total posts fetched: \(posts.count)")

                print("\n Displaying first 3 posts safely:")
                for (index, post) in posts.prefix(3).enumerated() {
                    if let id = post.id,
                       let userId = post.userId,
                       let title = post.title,
                       let body = post.body {
                        print("""
                        \nPost #\(index + 1)
                        ID: \(id)
                        UserID: \(userId)
                        Title: \(title)
                        Body: \(body)
                        """)
                    } else {
                        print(" Skipped a post because of missing data.")
                    }
                }

                if let titles = viewModel.getPostTitles() {
                    print("\n Got \(titles.count) valid titles. Example:", titles.prefix(2))
                } else {
                    print("\n No valid titles found.")
                }

                if let user1Posts = viewModel.filterPosts(byUserID: 1) {
                    print("\n Found \(user1Posts.count) posts by User ID 1.")
                } else {
                    print("\n No posts found for User ID 1.")
                }
            } else {
                print(" Data is nil. No posts fetched.")
            }
        }

        // Keep program alive long enough for async task
        RunLoop.main.run(until: Date().addingTimeInterval(30))
    }
}
