import Foundation
import FoundationNetworking

@main
struct App {
    static func main() {
        let viewModel = PostViewModel()
        let semaphore = DispatchSemaphore(value: 0)
        
        func showCommands() {
            print("""
            Available Commands:
        ---------------------------------------------------------------
        |    next              → Fetch next page of posts             |
        |    titles            → Show titles of all fetched posts     |
        |    filter <userId>   → Show posts by a specific user ID     |
        |    save all          → Save all fetched posts to file       |
        |    save page         → Save only the last page to file      |
        |    delete            → Delete saved JSON files              |
        |    reset             → Clear posts and restart pagination   |
        |    exit              → Quit the program                     |
        ---------------------------------------------------------------
        """)
        }
        
        func displayLastPagePosts() {
            guard let posts = viewModel.posts else {
                print(" No posts to display.")
                return
            }
            let startIndex = max(0, posts.count - viewModel.pageSize)
            let pagePosts = posts[startIndex..<posts.count]
            
            print("\n Page \(viewModel.currentPage - 1) Posts:")
            for post in pagePosts {
                print(" ID: \(post.id) | \(post.title ?? "No Title")")
            }
            print("-------------------------------------------")
        }
        
        func commandLoop() {
            showCommands()
            
            while true {
                print("\n Enter command: ", terminator: "")
                guard let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() else {
                    continue
                }
                
                let components = input.split(separator: " ")
                guard let command = components.first else { continue }
                
                switch command {
                case "next":
                    viewModel.fetchPosts { success in
                        if success { displayLastPagePosts() }
                        semaphore.signal()
                    }
                    semaphore.wait()
                    
                case "titles":
                    if let titles = viewModel.getPostTitles() {
                        print("\n All Titles Fetched So Far:")
                        for title in titles { print("- \(title)") }
                    } else {
                        print(" No titles available.")
                    }
                    
                case "filter":
                    if components.count > 1, let userId = Int(components[1]),
                       let filtered = viewModel.filterPosts(byUserID: userId) {
                        print("\n Posts by user \(userId):")
                        for post in filtered {
                            print(" ID: \(post.id) | \(post.title ?? "No Title")")
                        }
                    } else {
                        print(" Invalid or no user ID provided.")
                    }
                    
                case "save":
                    if components.count > 1 {
                        let option = components[1]
                        if option == "all" {
                            viewModel.saveToFile(pageOnly: false)
                        } else if option == "page" {
                            viewModel.saveToFile(pageOnly: true)
                        } else {
                            print(" Unknown save option. Use: save all OR save page")
                        }
                    } else {
                        print(" Missing save option.")
                    }
                    
                case "delete":
                    viewModel.deleteSavedFiles()
                    
                case "reset":
                    viewModel.resetPagination()
                    
                case "exit":
                    print(" Exiting CLI app. Goodbye!")
                    return
                    
                default:
                    print(" Unknown command. Type again.")
                }
            }
        }
        
        commandLoop()
    }
}
