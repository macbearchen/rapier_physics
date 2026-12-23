# rapier_physics example

Interactive 3D demos for the `rapier_physics` plugin (rendered with
Macbear 3D): rigid-body stacks, joints, character and vehicle
controllers, scene queries, heightfield/convex colliders, and
soft-body/cloth.

## Run

```sh
flutter pub get
flutter run            # Android / iOS / macOS / Windows
flutter run -d chrome  # Web (rapier.js + rapier_ffi.wasm are in web/)
```

The Macbear 3D + Rapier adapter used by the demos lives in
`lib/demos/rapier_physics_engine.dart`. See the package README for
the required Web setup in your own app.
