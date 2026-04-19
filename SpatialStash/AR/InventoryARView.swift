import SwiftUI
import RealityKit
import ARKit
import SwiftData

struct InventoryARView: UIViewRepresentable {
    @Binding var selectedPin: InventoryPin?
    let modelContext: ModelContext
    let pins: [InventoryPin]

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero)
        context.coordinator.configureSession(for: view)
        context.coordinator.installGestures(on: view)
        context.coordinator.renderPersistedPins(in: view)
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.parent = self
    }

    final class Coordinator: NSObject {
        var parent: InventoryARView
        private weak var arView: ARView?
        private var anchorsByPinID: [UUID: AnchorEntity] = [:]

        init(parent: InventoryARView) {
            self.parent = parent
        }

        func configureSession(for arView: ARView) {
            self.arView = arView
            let config = ARWorldTrackingConfiguration()
            config.planeDetection = [.horizontal, .vertical]
            config.environmentTexturing = .automatic

            if WorldMapStore.hasSavedMap, let map = try? WorldMapStore.load() {
                config.initialWorldMap = map
            }

            arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
        }

        func installGestures(on arView: ARView) {
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            arView.addGestureRecognizer(tap)
        }

        func renderPersistedPins(in arView: ARView) {
            parent.pins.forEach { pin in
                guard anchorsByPinID[pin.id] == nil else { return }
                let anchor = makePinAnchor(for: pin)
                anchorsByPinID[pin.id] = anchor
                arView.scene.addAnchor(anchor)
            }
        }

        @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView, gesture.state == .ended else { return }
            let tapLocation = gesture.location(in: arView)

            if let tappedEntity = arView.entity(at: tapLocation),
               let pinID = tappedEntity.findPinID(),
               let pin = parent.pins.first(where: { $0.id == pinID }) {
                parent.selectedPin = pin
                return
            }

            guard let transform = raycastTransform(in: arView, at: tapLocation) else { return }

            let newPin = InventoryPin(
                title: "Box \(parent.pins.count + 1)",
                items: ["Add items from popup"],
                transform: transform
            )
            parent.modelContext.insert(newPin)
            try? parent.modelContext.save()

            let anchor = makePinAnchor(for: newPin)
            anchorsByPinID[newPin.id] = anchor
            arView.scene.addAnchor(anchor)
            saveCurrentMap(from: arView)
        }

        private func raycastTransform(in arView: ARView, at point: CGPoint) -> simd_float4x4? {
            guard let query = arView.makeRaycastQuery(from: point, allowing: .estimatedPlane, alignment: .any),
                  let result = arView.session.raycast(query).first else {
                return nil
            }
            return result.worldTransform
        }

        private func makePinAnchor(for pin: InventoryPin) -> AnchorEntity {
            let anchor = AnchorEntity(world: pin.transformMatrix)
            let pinEntity = ModelEntity(
                mesh: .generateSphere(radius: 0.02),
                materials: [SimpleMaterial(color: UIColor(Color.cyanAccent), isMetallic: true)]
            )
            pinEntity.name = "pin-\(pin.id.uuidString)"
            pinEntity.generateCollisionShapes(recursive: false)
            pinEntity.components.set(InputTargetComponent())

            var attachment = ViewAttachmentComponent(rootView: PinAttachmentView(title: pin.title))
            attachment.billboard = .enabled

            let noteEntity = Entity()
            noteEntity.position = [0, 0.06, 0]
            noteEntity.components.set(attachment)

            anchor.addChild(pinEntity)
            anchor.addChild(noteEntity)
            return anchor
        }

        private func saveCurrentMap(from arView: ARView) {
            arView.session.getCurrentWorldMap { map, _ in
                guard let map else { return }
                try? WorldMapStore.save(map)
            }
        }
    }
}

private extension Entity {
    func findPinID() -> UUID? {
        if name.starts(with: "pin-"), let value = UUID(uuidString: String(name.dropFirst(4))) {
            return value
        }
        return parent?.findPinID()
    }
}
