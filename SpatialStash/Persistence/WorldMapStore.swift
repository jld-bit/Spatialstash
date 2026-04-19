import Foundation
import ARKit

enum WorldMapStore {
    private static let fileName = "SpatialStash.worldmap"

    private static var fileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent(fileName)
    }

    static func save(_ map: ARWorldMap) throws {
        let data = try NSKeyedArchiver.archivedData(withRootObject: map, requiringSecureCoding: true)
        try data.write(to: fileURL, options: .atomic)
    }

    static func load() throws -> ARWorldMap {
        let data = try Data(contentsOf: fileURL)
        guard let map = try NSKeyedUnarchiver.unarchivedObject(ofClass: ARWorldMap.self, from: data) else {
            throw CocoaError(.coderInvalidValue)
        }
        return map
    }

    static var hasSavedMap: Bool {
        FileManager.default.fileExists(atPath: fileURL.path)
    }
}
