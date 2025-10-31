import Foundation

@main
struct LocationView {
    static func main() {
        let viewModel = LocationViewModel()
        let semaphore = DispatchSemaphore(value: 0)
        
        func showMenu() {
            print("""
            Location Tracker CLI
            --------------------------------------------------
            | get         → Simulate fetching current location |
            | show        → Show all saved locations           |
            | save        → Save locations to file             |
            | load        → Load locations from file           |
            | delete      → Delete saved file                  |
            | exit        → Quit program                       |
            --------------------------------------------------
            """)
        }
        
        func commandLoop() {
            showMenu()
            while true {
                print("\nEnter command: ", terminator: "")
                guard let input = readLine()?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                      !input.isEmpty else { continue }
                
                switch input {
                case "get":
                    viewModel.fetchCurrentLocation { location in
                        if let loc = location {
                            viewModel.locations.append(loc)
                            print("New Location:")
                            print("  Latitude: \(loc.latitude)")
                            print("  Longitude: \(loc.longitude)")
                            print("  Name: \(loc.name ?? "Unknown")")
                        } else {
                            print("Could not get location.")
                        }
                        semaphore.signal()
                    }
                    semaphore.wait()
                    
                case "show":
                    if viewModel.locations.isEmpty {
                        print("No locations saved in memory.")
                    } else {
                        print("Saved Locations in Memory:")
                        for (index, loc) in viewModel.locations.enumerated() {
                            print("\(index + 1). \(loc.name ?? "Unnamed") → (\(loc.latitude), \(loc.longitude))")
                        }
                    }
                    
                case "save":
                    viewModel.saveToFile()
                    
                case "load":
                    viewModel.loadFromFile()
                    
                case "delete":
                    viewModel.deleteSavedFile()
                    
                case "exit":
                    print("Exiting program. Goodbye!")
                    return
                    
                default:
                    print("Unknown command. Try again.")
                }
            }
        }
        
        commandLoop()
    }
}
