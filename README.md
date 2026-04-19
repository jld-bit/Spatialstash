# SpatialStash (ARKit + SwiftUI)

Educational sample iOS app for pinning virtual inventory notes to real-world containers.

## Features
- Place 3D inventory pins in `ARView` with a tap.
- Tap existing pins to open a SwiftUI popup and edit box contents.
- Persist AR anchors across app launches using `ARWorldMap` save/load.
- Render SwiftUI labels in 3D space using RealityKit `ViewAttachmentComponent`.
- Store item lists and transforms with SwiftData.

## Notes
- AR accuracy depends on lighting, feature points, and LiDAR availability.
- Do not use protected logos/branding in your labels.
