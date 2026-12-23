# 更新日誌

🌐 **Language / 語言**：[English](CHANGELOG.md) | **繁體中文**

## 0.8.0
#### 2026-12-23
- **正確性強化**（完整 code review，17 個 PR）：generational handle——remove+recreate 不再讓新 body/collider/joint/soft body 靜默失效；heightfield/convex 輸入在 Dart（`ArgumentError`）與 Rust（`checked_mul`）雙層驗證；soft-body FFI ABI 在 32-bit Android 修復；全部 100+ FFI entry point 加 null check 與 panic containment（`catch_unwind`）。
- **生命週期安全**：use-before-init/after-destroy、重複 `init()`、cross-world 與 stale-epoch 物件改 throw `StateError`，不再 crash 或靜默 no-op；controller/soft body 納入註冊並由 `destroy()` 清理；新增 `removeSoftBody()`；`groundBody` 受保護。
- **Identity**：`RigidBody`/`Collider`/`Joint`/`SoftBody` value equality（world+epoch+handle）；新增 `getJointByHandle`/`getSoftBodyByHandle`；O(1) handle registry；未追蹤 collider 的 query hit 不再被遮蔽成 `null`。
- **新 API**：`RigidBody.linearVelocity`/`angularVelocity`/`mass`/`isSleeping` getter；`setNextKinematicPosition`/`setNextKinematicRotation`；`RigidBody.canSleep` 真正生效；`createCollider` 回傳實際子類別且尺寸可讀回（含 `ConvexHullCollider`/`ConvexMeshCollider`）；tracking list 改 unmodifiable；`add*` helper transactional。
- **Web zero-setup**：`rapier.js` + `rapier_ffi.wasm` 以 package asset 出貨並自動載入——免手動複製與 script tag（手動 setup 仍可作 override，如嚴格 CSP）；並發 `init()` memoize 且錯誤訊息明確；`intersectionsWithPoint` 不再上限 128。
- **Breaking/行為變更**：以往靜默 fallback 的無效輸入（未知 shape/body type、不支援的 query shape、錯誤 vehicle axis、退化 heightfield/convex）改 throw；Android package id 改為 `io.github.macbearchen.rapier_physics`；macOS 最低版本升至 10.15（與 SwiftPM 一致）；privacy manifest 接入 CocoaPods + SwiftPM。
- **Packaging/CI**：移除 stale binary 與 template 殘留、`strip = "debuginfo"` + path remap、版本字串對齊；CI 驗證 cargo test、analyze、Dart test、binary version、publish dry-run、example web/Android build。
- **重建 Native 與 Web Binaries**：macOS、iOS、Android、Windows、Web prebuilt 重新建置。*（release 時填）*

## 0.7.0
#### 2026-12-12
- **軟體 (SoftBody) 與布料模擬**：基於 Rapier 的 XPBD / FEM 軟體求解器，在原生 Rust FFI（iOS、macOS、Android、Windows）與 WebAssembly（`dart:js_interop` 與 `rapier.js`）全面新增 `SoftBody` 支援：
  - 在 `RapierWorld` 新增 `createSoftBodyCuboid`、`createSoftBodySphere` 與 `createSoftBodyCloth` 建立方法。
  - 新增 `SoftBody` API，支援粒子位置／速度查詢與控制（`numParticles`、`getParticlePositions`、`setParticlePosition`、`setParticleVelocity`、`setParticleKinematicTarget`）、邊界表面三角形查詢（`numBoundaryTriangles`、`getBoundaryTriangles`）及 `remove()`。
- **布料模擬示範場景**：在 `example/lib/demos/cloth_scene.dart` 新增 `ClothScene`（示範 8），展示四個角落以運動學目標固定、並與動態落球互動的 50×50 可變形布料網格。
- **凸包 (Convex Hull) 與凸網格 (Convex Mesh) 碰撞體**：新增 `ColliderShapeType.convexHull` 與 `ColliderShapeType.convexMesh`（`ColliderDesc.convexHull`、`ColliderDesc.convexMesh`），以及 `RapierWorld` 輔助方法（`createConvexHull`、`createConvexHullCollider`、`addConvexHull`、`createConvexMesh`、`createConvexMeshCollider`、`addConvexMesh`），完整支援原生 FFI 與 WebAssembly。
- **升級 `rapier3d` 至 `0.36.1`**：將底層 Rust 物理引擎由 `0.35.3` 升級至 `0.36.1`，並更新 FFI 綁定（`RapierWorld`、`PhysicsPipeline::step`、`ColliderSet::remove`、`RigidBodySet::remove`）以適配 `SoftBodySet`。
- **重新建構原生與網頁二進位檔**：重新編譯 macOS、iOS、Android、Windows（`prebuilt/rapier_ffi.dll`）與 Web（`rapier_ffi.wasm` 與 `rapier.js`）預編譯函式庫。

## 0.6.1
#### 2026-11-13
- **修復：iOS/macOS profile 與 release 建構中車輛符號遭到剔除的問題**：在 `RapierPhysicsPlugin.swift`（iOS 與 macOS）補齊車輛控制器 `@_silgen_name` 存根，避免連結器剔除 `rapier_vehicle_*` FFI 符號。
- **文件更新**：新增 `doc/rapier_physics 0.6.0.pdf` 架構與 API 參考手冊。

## 0.6.0
#### 2026-10-31
- **動態射線車輛控制器**：引入 `VehicleController`，封裝 Rapier 的 `DynamicRayCastVehicleController` 以支援擬真的射線車輛物理模擬。
- **車輪懸吊調校 (`WheelTuning`)**：新增 `WheelTuning` 類別，支援懸吊剛度、壓縮／回彈阻尼、最大懸吊行程、輪胎摩擦力與最大懸吊力等細緻參數，並提供 `WheelTuning.car()` 預設配置。
- **車輛操控與狀態查詢**：支援各輪獨立轉向 (`setSteering`)、引擎推力 (`setEngineForce`)、煞車 (`setBrake`)，並提供前進速度 (`currentSpeed`) 與各輪詳細物理狀態查詢 (`WheelState`，包含接地狀態、接觸點與法線、車輪中心位置、轉向角與旋轉量）。
- **高度場地形車輛示範**：在範例專案的 `HeightfieldScene`（示範 7）中新增四輪驅動射線車輛模擬：
  - 相機鎖定跟隨車輛底盤後方視角。
  - 整合螢幕觸控控制盤：含可定速鎖定的油門/推力滑桿、左右轉向滑桿與按壓煞車按鈕（煞車時油門自動歸零）。
  - 支援 WASD / 方向鍵鍵盤駕駛、空白鍵煞車、'R' 鍵重設車輛位置。
  - 波浪 (wave)、漣漪 (ripple) 與半圓拱形環道 (semi-circle loop) 複合高度場地形。

## 0.5.3
#### 2026-08-26
- **引擎升級**：將底層原生引擎依賴升級至 `rapier3d v0.35.2`（與 `parry3d v0.30.2`）。
- **Web/WASM 重複初始化防護**：修正切換場景時重複載入 WASM 導致舊控制代碼引發 `unreachable` 運行時錯誤之問題。
- **建置腳本與 Web 產物路徑**：更新建置腳本直接輸出至 `web/` 與 `example/web/`，移除多餘的 `prebuilt/web`。
- **清理**：移除 `RapierWorld` 中多餘的 debug 調試輸出。

## 0.5.2
#### 2026-08-25
- **物理世界與控制器生命週期清理**：為 `RapierWorld` 新增 `dispose()` 別名方法，優化 `destroy()` 流程以完整清除內部剛體、碰撞體與關節映射，並重設 `_groundBody`。
- **角色控制器釋放安全性**：優化 `KinematicCharacterController.dispose()`，安全重設原生控制器控制代碼以防止重複釋放。

## 0.5.1
#### 2026-08-21
- **角色控制器跳躍**：在 `CharacterControllerScene` 示範中新增 **跳躍** 按鈕，支援基於脈衝的垂直跳躍，並配有螢幕 UI 控制項。
- **搖桿輸入改進**：優化 `CharacterControllerScene` 中的搖桿互動，提供可設定的輸入區域並改善觸控響應性。
- **Windows DLL 更新**：重新建置並更新 `prebuilt/rapier_ffi.dll`。
- **CompoundScene 桌子新增**：新增 `addTable` — 一個由平坦桌面和四個方形桌腳組成的複合剛體，搭配個別的 `ColliderDesc.cuboid` 偏移量以及更深的木頭色子網格著色。

## 0.5.0
#### 2026-08-19
- **運動學角色控制器**：引入 `KinematicCharacterController`，支援 3D 角色物理導航，涵蓋自動台階攀爬、坡面滑動、地面吸附，以及對動態物體施加衝力（`applyImpulsesToDynamicBodies`）。
- **場景查詢**：新增完整的 `SceneQuery` API，包含射線投射（`castRay`、`castRayAndGetNormal`、`intersectionWithRay`、`intersectionsWithRay`）與形狀投射（`castShape`、`intersectionsWithShape`），並支援可自訂的查詢過濾旗標（`QueryFilterFlags`）。
- **明確膠囊軸對齊**：重構 `ColliderShapeType` 與 `ColliderDesc`，在 Dart API 和 Rust FFI 中明確支援軸對齊膠囊體變體（`capsuleX`、`capsuleY`、`capsuleZ`）。
- **FFI 模組化**：將原生 Rust FFI 程式碼模組化為結構化檔案（`world`、`rigid_body`、`collider`、`joint`、`character_controller`、`scene_query`），並將 Dart FFI 綁定拆分為獨立的實作模組（`lib/src/bindings/ffi/`）。
- **新互動示範**：在範例專案（`example/lib/main_3d.dart`）中新增 3D 角色控制器示範及場景查詢射線投射／形狀投射示範。
- **引擎升級**：將底層原生引擎依賴升級至 `rapier3d v0.34.0`。

## 0.4.1
#### 2026-07-19
- **CompoundScene 啞鈴生成器**：在 `CompoundScene` 中新增基於時間的啞鈴生成功能，從 `(0, 0, 20)` 位置以每秒 10 個的速度持續生成複合剛體，並設有可設定的數量上限。
- **BaseScene 相機與地面**：將預設相機距離增加至 30，並將地面半尺寸擴展為 10，搭配更大的棋盤格紋理。

## 0.4.0
#### 2026-06-27
- **Windows 平台支援**：新增 Windows 平台支援，包含 C++ 插件實作、CMake 設定，以及預建原生 `rapier_ffi.dll` 函式庫的打包。
- **Swift Package Manager (SPM) 支援**：重組 iOS 與 macOS 原生目錄（`ios/rapier_physics` 和 `macos/rapier_physics`），並新增 `Package.swift` 以支援透過 Swift Package Manager 整合。
- **建置腳本自動化**：重構 `native/rapier_ffi/build.sh`，使其直接將 `.xcframework` 輸出至 iOS 和 macOS 的 `rapier_physics` 子資料夾，以符合 SPM 結構。

## 0.3.1
#### 2026-05-07
- **時間步長 API**：為 `RapierWorld` 新增 `timestep` getter 和 setter，允許使用者控制模擬的積分步長（`dt`）。
- **FFI 命名重構**：將所有 FFI 函式名稱標準化為 `rapier_[元件]_[動作]` 命名慣例（例如 `rapier_rigid_body_create`、`rapier_collider_get_position_x`），提升跨原生與 Web 平台的一致性。
- **API 精煉**：更新 `ColliderDesc` 中 `cylinder`、`cone` 和 `capsule` 的建構子，採用更直觀的參數順序：`(radius, halfHeight)` 取代原先的 `(halfHeight, radius)`。
- **平台同步**：更新 iOS／macOS Swift 插件及 Web／WASM 橋接層，以支援新的時間步長 FFI 符號並改善符號可見性。

## 0.3.0
#### 2026-05-03
- **統一碰撞體 API**：引入 `ColliderDesc` 架構，提供更健全且可擴充的碰撞體建立方式。
- **原生本地變換支援**：
    - 在原生 FFI 層直接新增 `localPosition` 與 `localRotation` 支援。
    - 碰撞體現在可在建立時相對於其父剛體進行定位與旋轉，提升物理穩定性。
- **API 清理**：
    - 移除冗餘的專用碰撞體建立方法（`createBoxCollider`、`createSphereCollider` 等），改用統一的 `createCollider` API。
    - 更新 `addBox`、`addSphere` 及其他便利方法，使用統一的 `RigidBodyDesc` 系統以提升可擴充性。
- **FFI 記憶體優化**：跨 Rust、Dart 和 Swift 標準化 `ColliderDesc` 記憶體佈局（64 位元組），實現高效的零拷貝跨邊界通訊。
- **平台同步**：更新 iOS／macOS Swift 插件及 Web／WASM 互操作，以支援擴展的原生碰撞體變換資料。

## 0.2.0
#### 2026-04-23
- **力與衝力 API**：為 `RigidBody` 新增 `addForce`、`addTorque`、`applyImpulse`、`applyTorqueImpulse` 及其 `AtPoint` 變體。
- **速度控制**：新增 `setLinearVelocity` 和 `setAngularVelocity`，用於精細控制剛體運動。
- **實體移除 API**：
    - 為 `RapierWorld` 新增 `removeRigidBody`、`removeCollider` 和 `removeJoint`。
    - 實作內部追蹤的自動清理（例如移除剛體時，也會同步清除 Dart 狀態中關聯的碰撞體和關節）。
- **關係追蹤**：
    - 為 `RigidBody` 新增 `colliders` 和 `joints` getter，支援實體間的雙向導覽。
    - 改善內部 `_bodyColliders` 與 `_bodyJoints` 映射，實現更健全的狀態管理。
- **CCD 支援**：為 `RigidBody` 新增 `setCCD(bool enabled)`，防止高速物體穿透。
- **高度場碰撞體**：新增使用高度圖的地形碰撞支援（`addHeightfield`）。
- **Apple 平台優化**：
    - 透過 Swift 插件橋接改善 iOS／macOS 的符號導出與連結。
    - 為所有 FFI 符號新增明確的 `@_silgen_name` 宣告，確保 Release 版本的穩定性。
- **關節支援**：新增完整的關節系統，包含：
    - `FixedJoint`、`SphericalJoint`、`RevoluteJoint`、`PrismaticJoint`、`GenericJoint` 和 `RopeJoint`。
    - 支援直接將剛體附加至世界的輔助方法（`*ToWorld`）。
- **馬達與約束**：
    - 新增旋轉關節和平移關節的馬達支援。
    - 透過 `GenericJoint` 新增 `lockJointAxis` 和 `setJointLimits`，用於精細的約束控制。
- **新碰撞體**：新增 `Cone`（圓錐體）碰撞體支援。
- **世界生命週期**：
    - 為 `RapierWorld` 新增 `destroy()`，用於正確釋放資源。
    - 支援原生 `groundBody`，更方便地將關節錨定至靜態世界。
- **引擎升級**：將底層原生引擎依賴升級至 `rapier3d v0.32.0`。
- **範例應用程式增強**：新增牛頓擺示範、偵錯切換（輔助工具、線框模式）、陰影控制，以及物理重置功能。

## 0.1.0
#### 2026-04-09
- **跨平台重構**：重大架構更新，透過抽象綁定和條件式匯入，無縫支援原生與 Web 平台。
- **Web 支援**：透過 `dart:js_interop` 實現完整的 WebAssembly（WASM）支援。
- **Android 修復**：採用標準 `jniLibs` 目錄結構並依名稱載入，解決原生函式庫載入問題。
- **API 改進**：
    - 新增非同步 `init()`，實現健全的跨平台初始化。
    - 新增元件式狀態 getter，提升 WASM 相容性。
    - 支援多種 `RigidBodyType`（Fixed、Dynamic、Kinematic）。
- **自動化工具**：更新 `build.sh`，自動分發 Android、iOS、macOS 和 Web 二進位檔案。

## 0.0.1
#### 2026-04-03
- 初始版本發布，提供基礎的 Rapier 物理引擎 FFI 橋接。
