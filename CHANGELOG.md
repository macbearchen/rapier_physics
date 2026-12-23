# Changelog

🌐 **Language / 語言**：**English** | [繁體中文](CHANGELOG_zh.md)

## 0.8.0
#### 2026-12-23
- **Correctness hardening** (full code review, 17 PRs): generational handles — remove+recreate churn no longer silently kills new bodies/colliders/joints/soft bodies; heightfield/convex inputs validated in Dart (`ArgumentError`) and Rust (`checked_mul`); soft-body FFI ABI fixed on 32-bit Android; all 100+ FFI entry points null-checked and panic-contained (`catch_unwind`, sentinel defaults).
- **Lifecycle safety**: use-before-init/after-destroy, double `init()`, cross-world and stale-epoch objects now throw `StateError` instead of crashing or silently no-opping; controllers/soft bodies registered and cleaned up by `destroy()`; `removeSoftBody()` added; `groundBody` protected.
- **Identity**: value equality (`==`/`hashCode` on world+epoch+handle) for `RigidBody`/`Collider`/`Joint`/`SoftBody`; `getJointByHandle`/`getSoftBodyByHandle` lookup APIs; O(1) handle registries; query hits on untracked colliders returned instead of masked to `null`.
- **New API**: `RigidBody.linearVelocity`/`angularVelocity`/`mass`/`isSleeping` getters; `setNextKinematicPosition`/`setNextKinematicRotation`; `RigidBody.canSleep` now actually applied; `createCollider` returns the actual subclass with recoverable dimensions (incl. `ConvexHullCollider`/`ConvexMeshCollider`); tracking lists unmodifiable; `add*` helpers transactional.
- **Web zero-setup**: `rapier.js` + `rapier_ffi.wasm` ship as package assets and auto-load — no manual copy or script tag (manual setup still supported as override, e.g. strict CSP); concurrent `init()` memoized with descriptive load errors; `intersectionsWithPoint` no longer capped at 128.
- **Breaking/behavior changes**: invalid inputs that silently fell back (unknown shape/body types, unsupported query shapes, bad vehicle axes, degenerate heightfield/convex) now throw; Android package id renamed to `io.github.macbearchen.rapier_physics`; macOS minimum raised to 10.15 (matching SwiftPM); privacy manifests wired into CocoaPods + SwiftPM.
- **Packaging/CI**: stale binaries and template leftovers removed, `strip = "debuginfo"` + path remapping, version strings aligned; CI verifies cargo tests, analyze, Dart tests, binary versions, publish dry-run, and example web/Android builds.
- **Rebuilt Native & Web Binaries**: rebuilt prebuilt libraries for macOS, iOS, Android, Windows, and Web. *(fill in at release)*

## 0.7.0
#### 2026-12-12
- **SoftBody & Cloth Simulation**: Added `SoftBody` support powered by Rapier's XPBD / FEM soft-body solver across Rust FFI (iOS, macOS, Android, Windows) and WebAssembly (`dart:js_interop` & `rapier.js`):
  - Added `RapierWorld.createSoftBodyCuboid`, `createSoftBodySphere`, and `createSoftBodyCloth`.
  - Added `SoftBody` API for particle queries & control (`numParticles`, `getParticlePositions`, `setParticlePosition`, `setParticleVelocity`, `setParticleKinematicTarget`), surface mesh queries (`numBoundaryTriangles`, `getBoundaryTriangles`), and `remove()`.
- **Cloth Demo Scene**: Added `ClothScene` (Demo 8) in `example/lib/demos/cloth_scene.dart`, demonstrating a 50×50 deformable cloth mesh with pinned kinematic corners interacting with a dynamic falling sphere.
- **Convex Hull & Convex Mesh Colliders**: Added `ColliderShapeType.convexHull` and `ColliderShapeType.convexMesh` (`ColliderDesc.convexHull`, `ColliderDesc.convexMesh`) along with `RapierWorld` helpers (`createConvexHull`, `createConvexHullCollider`, `addConvexHull`, `createConvexMesh`, `createConvexMeshCollider`, `addConvexMesh`) across native FFI and WebAssembly.
- **Upgrade `rapier3d` to `0.36.1`**: Updated the underlying Rust physics engine from `0.35.3` to `0.36.1` and adapted FFI bindings (`RapierWorld`, `PhysicsPipeline::step`, `ColliderSet::remove`, `RigidBodySet::remove`) for `SoftBodySet`.
- **Rebuilt Native & Web Binaries**: Rebuilt prebuilt libraries for macOS, iOS, Android, Windows (`prebuilt/rapier_ffi.dll`), and Web (`rapier_ffi.wasm` & `rapier.js`).

## 0.6.1
#### 2026-11-13
- **Fix: Vehicle symbols stripped on iOS/macOS profile & release builds**: Added missing `@_silgen_name` stubs in `RapierPhysicsPlugin.swift` for iOS and macOS to prevent the linker from dead-stripping `rapier_vehicle_*` FFI symbols.
- **Documentation**: Added `doc/rapier_physics 0.6.0.pdf` architecture and API reference guide.

## 0.6.0
#### 2026-10-31
- **Dynamic Raycast Vehicle Controller**: Introduced `VehicleController` wrapping Rapier's `DynamicRayCastVehicleController` for realistic raycast vehicle physics simulation.
- **Wheel Suspension & Tuning (`WheelTuning`)**: Added `WheelTuning` configuration supporting suspension stiffness, compression/rebound damping, suspension travel, friction slip, and max suspension force, including a `WheelTuning.car()` preset.
- **Vehicle Controls & State Queries**: Added per-wheel steering (`setSteering`), motor drive force (`setEngineForce`), braking (`setBrake`), forward speed query (`currentSpeed`), and per-wheel physics state queries via `WheelState` (ground contact status, contact point/normal, wheel center position, steering angle, and spin rotation).
- **3D Vehicle Demo on Heightfield**: Added 4WD raycast vehicle simulation on heightfield terrain in `HeightfieldScene` (Demo 7) with:
  - Third-person camera tracking that locks behind the vehicle chassis.
  - On-screen touch control pad with power (throttle lockable) slider, steering slider, and brake button (pressing brake zeroes throttle).
  - Keyboard driving controls (WASD / Arrow keys, Space for brake, 'R' to reset vehicle).
  - Wave, ripple, and semi-circular loop terrain heightfield profiles.

## 0.5.3
#### 2026-08-26
- **Engine Upgrade**: Upgraded underlying native engine dependency to `rapier3d v0.35.2` (and `parry3d v0.30.2`).
- **Web/WASM Re-initialization Guard**: Fixed issue where switching scenes re-initialized WASM and caused runtime unreachable exceptions with stale handles.
- **Build Scripts & Web Assets**: Updated build script output paths directly to `web/` and `example/web/`, removing redundant `prebuilt/web`.
- **Cleanup**: Cleaned up extraneous debug prints in `RapierWorld`.

## 0.5.2
#### 2026-08-25
- **World & Controller Lifecycle Cleanup**: Added `dispose()` alias to `RapierWorld`, improved `destroy()` to clear internal body, collider, and joint maps and nullify `_groundBody`.
- **Character Controller Safety**: Enhanced `KinematicCharacterController.dispose()` to reset controller handles safely and prevent double-free.

## 0.5.1
#### 2026-08-21
- **Character Controller Jump**: Added a **Jump** button to the `CharacterControllerScene` demo, enabling vertical impulse-based jumping with on-screen UI controls.
- **Joystick Input Improvements**: Refined joystick interaction in `CharacterControllerScene` with a configurable input area and improved touch responsiveness.
- **Windows DLL Updated**: Rebuilt and updated `prebuilt/rapier_ffi.dll`.
- **CompoundScene Table**: Added `addTable` — a compound rigid body consisting of a flat tabletop box and four box legs with individual `ColliderDesc.cuboid` offsets and darker-wood sub-mesh colouring.

## 0.5.0
#### 2026-08-19
- **Kinematic Character Controller**: Introduced `KinematicCharacterController` for 3D character physics navigation, supporting auto-stepping, slope sliding, ground snapping, and dynamic body impulse pushing (`applyImpulsesToDynamicBodies`).
- **Scene Queries**: Added comprehensive `SceneQuery` API featuring raycasting (`castRay`, `castRayAndGetNormal`, `intersectionWithRay`, `intersectionsWithRay`) and shape casting (`castShape`, `intersectionsWithShape`) with customizable query filter flags (`QueryFilterFlags`).
- **Explicit Capsule Axis Alignment**: Refactored `ColliderShapeType` and `ColliderDesc` to explicitly support axis-aligned capsule variants (`capsuleX`, `capsuleY`, `capsuleZ`) across Dart API and Rust FFI.
- **FFI Modularization**: Modularized native Rust FFI code into structured files (`world`, `rigid_body`, `collider`, `joint`, `character_controller`, `scene_query`) and split Dart FFI bindings into dedicated implementation modules (`lib/src/bindings/ffi/`).
- **New Interactive Demos**: Added 3D Character Controller demo and Scene Query raycasting/shape-casting demo in the example project (`example/lib/main_3d.dart`).
- **Engine Upgrade**: Upgraded the underlying native engine dependency to `rapier3d v0.34.0`.

## 0.4.1
#### 2026-07-19
- **CompoundScene Dumbbell Spawner**: Added time-based dumbbell spawning in `CompoundScene`, continuously spawning compound rigid bodies from `(0, 0, 20)` at 10/sec up to a configurable cap.
- **BaseScene Camera & Ground**: Increased default camera distance to 30 and expanded ground plane half-size to 10 with a larger checkerboard texture.

## 0.4.0
#### 2026-06-27
- **Windows Platform Support**: Added support for the Windows platform, including a C++ plugin implementation, CMake configuration, and bundling of the prebuilt native `rapier_ffi.dll` library.
- **Swift Package Manager (SPM) Support**: Restructured iOS and macOS native directories (`ios/rapier_physics` and `macos/rapier_physics`) and added `Package.swift` to support integration via Swift Package Manager.
- **Build Script Automation**: Refactored `native/rapier_ffi/build.sh` to output `.xcframework` directly to the iOS and macOS `rapier_physics` subfolders to match the SPM structure.

## 0.3.1
#### 2026-05-07
- **Timestep API**: Added `timestep` getter and setter to `RapierWorld`, allowing users to control the simulation's integration step size (`dt`).
- **FFI Naming Refactor**: Standardized all FFI function names to the `rapier_[component]_[action]` convention (e.g., `rapier_rigid_body_create`, `rapier_collider_get_position_x`) for better consistency across Native and Web platforms.
- **API Refinement**: Updated `ColliderDesc` constructors for `cylinder`, `cone`, and `capsule` to follow a more intuitive parameter order: `(radius, halfHeight)` instead of `(halfHeight, radius)`.
- **Platform Sync**: Updated iOS/macOS Swift plugins and Web/WASM bridge to support the new timestep FFI symbols and improve symbol visibility.


## 0.3.0
#### 2026-05-03
- **Unified Collider API**: Introduced `ColliderDesc` architecture for more robust and extensible collider creation.
- **Native Local Transform Support**: 
    - Added `localPosition` and `localRotation` support directly in the native FFI layer.
    - Colliders can now be positioned and rotated relative to their parent rigid body at creation time, improving physical stability.
- **API Cleanup**: 
    - Removed redundant specialized collider creation methods (`createBoxCollider`, `createSphereCollider`, etc.) in favor of the unified `createCollider` API.
    - Updated `addBox`, `addSphere`, and other convenience methods to use the unified `RigidBodyDesc` system for better extensibility.
- **FFI Memory Optimization**: Standardized the `ColliderDesc` memory layout (64 bytes) across Rust, Dart, and Swift for efficient zero-copy cross-boundary communication.
- **Platform Sync**: Updated iOS/macOS Swift plugins and Web/WASM interop to support the expanded native collider transformation data.

## 0.2.0
#### 2026-04-23
- **Force & Impulse API**: Added `addForce`, `addTorque`, `applyImpulse`, `applyTorqueImpulse`, and their `AtPoint` variants to `RigidBody`.
- **Velocity Controls**: Added `setLinearVelocity` and `setAngularVelocity` for fine-grained rigid body motion control.
- **Entity Removal API**: 
    - Added `removeRigidBody`, `removeCollider`, and `removeJoint` to `RapierWorld`.
    - Implemented automatic cleanup of internal tracking (e.g., removing a body also cleans up its associated colliders and joints from Dart state).
- **Relationship Tracking**: 
    - Added `colliders` and `joints` getters to `RigidBody` for bidirectional navigation between entities.
    - Improved internal `_bodyColliders` and `_bodyJoints` mapping for robust state management.
- **CCD Support**: Added `setCCD(bool enabled)` to `RigidBody` to prevent tunneling for high-speed objects.
- **Heightfield Colliders**: Added support for terrain-based collisions using height maps (`addHeightfield`).
- **Apple Platforms Refinement**: 
    - Improved symbol export and linking for iOS/macOS via Swift plugin bridge.
    - Added explicit `@_silgen_name` declarations for all FFI symbols to ensure stability in Release builds.
- **Joints Support**: Added comprehensive joint system including:
    - `FixedJoint`, `SphericalJoint`, `RevoluteJoint`, `PrismaticJoint`, `GenericJoint`, and `RopeJoint`.
    - Helper methods to attach bodies directly to the world (`*ToWorld`).
- **Motors & Constraints**: 
    - Added joint motor support for Revolute and Prismatic joints.
    - Added `lockJointAxis` and `setJointLimits` for fine-grained constraint control via `GenericJoint`.
- **New Colliders**: Added `Cone` collider support.
- **World Lifecycle**:
    - Added `destroy()` to `RapierWorld` for proper resource cleanup.
    - Native `groundBody` support for easier joint anchoring to the static world.
- **Engine Upgrade**: Upgraded the underlying native engine dependency to `rapier3d v0.32.0`.
- **Example App enhancements**: Added Newton's Cradle demo, debug toggles (helpers, wireframe), shadow controls, and physics restart.

## 0.1.0
#### 2026-04-09
- **Cross-Platform Refactoring**: Major architectural update to support Native and Web platforms seamlessly using abstract bindings and conditional imports.
- **Web Support**: Full WebAssembly (WASM) implementation via `dart:js_interop`.
- **Android Fix**: Resolved native library loading issues by adopting standard `jniLibs` directory structure and loading from name.
- **Improved API**:
    - Added asynchronous `init()` for robust cross-platform initialization.
    - Component-wise state getters for better WASM compatibility.
    - Support for multiple `RigidBodyType` (Fixed, Dynamic, Kinematic).
- **Automated Tooling**: Updated `build.sh` to automate the distribution of Android, iOS, macOS, and Web binaries.

## 0.0.1
#### 2026-04-03
- Initial release with basic Rapier physics FFI bridge.
