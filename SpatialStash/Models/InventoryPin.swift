import Foundation
import SwiftData
import simd

@Model
final class InventoryPin {
    @Attribute(.unique) var id: UUID
    var title: String
    var items: [String]
    var transformValues: [Float]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        items: [String],
        transform: simd_float4x4,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.items = items
        self.transformValues = transform.toArray
        self.createdAt = createdAt
    }

    var transformMatrix: simd_float4x4 {
        .fromArray(transformValues) ?? matrix_identity_float4x4
    }
}

private extension simd_float4x4 {
    var toArray: [Float] {
        [
            columns.0.x, columns.0.y, columns.0.z, columns.0.w,
            columns.1.x, columns.1.y, columns.1.z, columns.1.w,
            columns.2.x, columns.2.y, columns.2.z, columns.2.w,
            columns.3.x, columns.3.y, columns.3.z, columns.3.w
        ]
    }

    static func fromArray(_ values: [Float]) -> simd_float4x4? {
        guard values.count == 16 else { return nil }
        return simd_float4x4(
            SIMD4<Float>(values[0], values[1], values[2], values[3]),
            SIMD4<Float>(values[4], values[5], values[6], values[7]),
            SIMD4<Float>(values[8], values[9], values[10], values[11]),
            SIMD4<Float>(values[12], values[13], values[14], values[15])
        )
    }
}
