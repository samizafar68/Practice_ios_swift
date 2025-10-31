import Foundation

// MARK: - ViewModel
class LocationViewModel {
    private(set) var locations: [Location] = [] // Always initialized as empty array
    
    // MARK: - Simulated Location Fetch
    func fetchCurrentLocation(completion: @escaping (Location?) -> Void) {
        let lat = Double.random(in: -90...90)
        let lon = Double.random(in: -180...180)
        let simulated = Location(latitude: lat, longitude: lon, name: "Simulated Location")
        completion(simulated)
    }
    
    // MARK: - Save Locations
    func saveToFile() {
        guard !locations.isEmpty else {
            print("⚠️ No locations to save.")
            return
        }
        do {
            try FileStorageManager.shared.save(locations)
            print("✅ Locations saved successfully.")
        } catch {
            print("❌ Failed to save: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Load Locations
    func loadFromFile() {
        do {
            let loaded: [Location] = try FileStorageManager.shared.load([Location].self)
            locations = loaded
            print("✅ Loaded \(loaded.count) saved locations.")
        } catch {
            if (error as NSError).code == 404 {
                print("ℹ️ No saved file found.")
            } else {
                print("❌ Failed to load file: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Delete File
    func deleteSavedFile() {
        do {
            try FileStorageManager.shared.deleteFile()
            print("🗑️ Deleted SavedLocations.json")
        } catch {
            if (error as NSError).code == 404 {
                print("ℹ️ No file to delete.")
            } else {
                print("❌ Error deleting file: \(error.localizedDescription)")
            }
        }
    }
}
