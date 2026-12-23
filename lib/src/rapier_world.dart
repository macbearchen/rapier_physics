import 'dart:typed_data';
import 'package:rapier_physics/src/collider_desc.dart';

import 'bindings/rapier_bindings.dart';
import 'bindings/rapier_bindings_stub.dart'
    if (dart.library.ffi) 'bindings/ffi/rapier_bindings_impl.dart'
    if (dart.library.js_interop) 'bindings/rapier_bindings_web.dart'
    as rapier_bindings;

import 'package:vector_math/vector_math.dart' show Vector3, Quaternion;
export 'package:vector_math/vector_math.dart' show Vector3, Quaternion;

import 'collider.dart';
import 'character_controller.dart';
import 'joint.dart';
import 'rigid_body.dart';
import 'rigid_body_desc.dart';
import 'scene_query.dart';
import 'soft_body.dart';
import 'vehicle_controller.dart';
export 'scene_query.dart';

class RapierWorld {
  /// Advanced/internal use: the platform bindings behind this package.
  /// Exposed for adapters that need native calls the high-level API does
  /// not wrap; prefer the [RapierWorld] methods, which validate handles,
  /// track created objects, and throw on lifecycle misuse. Direct calls
  /// bypass all of that.
  static final RapierBindings bindings = rapier_bindings.RapierBindingsImpl();
  int _worldHandle = 0;
  RigidBody? _groundBody;

  /// Incremented on every [init] and [destroy]. Objects created by this
  /// world capture the epoch at creation; after a destroy + re-init their
  /// epoch no longer matches, so stale objects throw instead of silently
  /// operating on the new native world by handle.
  int _epoch = 0;
  bool _initializing = false;

  /// Current lifecycle epoch. Internal: captured by world objects at
  /// creation to detect use after destroy/re-init.
  int get epoch => _epoch;

  /// Throws [StateError] if this world is not initialized or has been
  /// destroyed. Every method that touches the native world calls this
  /// first, so misuse fails fast instead of passing a null handle into
  /// native code or silently no-oping.
  void checkAlive() {
    if (_worldHandle == 0) {
      throw StateError('RapierWorld is not initialized or has been destroyed.');
    }
  }

  /// [checkAlive] plus an epoch match for objects created by this world.
  void checkAliveEpoch(int objectEpoch) {
    checkAlive();
    if (objectEpoch != _epoch) {
      throw StateError(
        'This object belongs to a previous incarnation of the RapierWorld '
        '(the world was destroyed and re-initialized).',
      );
    }
  }

  void _checkBody(RigidBody body) {
    if (!identical(body.world, this)) {
      throw StateError('RigidBody belongs to a different RapierWorld.');
    }
    checkAliveEpoch(body.epoch);
  }

  void _checkCollider(Collider collider) {
    if (!identical(collider.body.world, this)) {
      throw StateError('Collider belongs to a different RapierWorld.');
    }
    checkAliveEpoch(collider.epoch);
  }

  void _checkJoint(Joint joint) {
    _checkBody(joint.body1);
    checkAliveEpoch(joint.epoch);
  }

  /// Advanced/internal use: the native world handle (0 before [init] and
  /// after [destroy]). Exposed for adapters calling [bindings] directly;
  /// the value is only valid for the current lifecycle epoch and must not
  /// be cached across destroy/re-init.
  int get worldHandle => _worldHandle;

  RigidBody get groundBody {
    final body = _groundBody;
    if (body == null) {
      throw StateError('RapierWorld is not initialized or has been destroyed.');
    }
    return body;
  }

  final Map<RigidBody, List<Collider>> _bodyColliders = {};
  final Map<RigidBody, List<Joint>> _bodyJoints = {};

  // Handle -> registered instance, backing the get*ByHandle lookups and
  // scene-query hit resolution in O(1) instead of a linear scan per
  // query. Maintained alongside _bodyColliders/_bodyJoints on every
  // create/remove (including cascades) and cleared on destroy.
  final Map<int, RigidBody> _bodiesByHandle = {};
  final Map<int, Collider> _collidersByHandle = {};
  final Map<int, Joint> _jointsByHandle = {};
  final Map<int, SoftBody> _softBodiesByHandle = {};
  final List<KinematicCharacterController> _characterControllers = [];
  final List<VehicleController> _vehicleControllers = [];

  /// Internal: called by controller factories so [destroy] can dispose
  /// controllers the user forgot.
  void registerCharacterController(KinematicCharacterController controller) =>
      _characterControllers.add(controller);

  /// Internal: see [registerCharacterController].
  void registerVehicleController(VehicleController controller) => _vehicleControllers.add(controller);

  /// Internal: called by controller dispose so [destroy] does not
  /// dispose them twice.
  void unregisterCharacterController(KinematicCharacterController controller) =>
      _characterControllers.remove(controller);

  /// Internal: see [unregisterCharacterController].
  void unregisterVehicleController(VehicleController controller) => _vehicleControllers.remove(controller);

  RapierWorld();

  Future<void> init({Vector3? gravity}) async {
    if (_worldHandle != 0 || _initializing) {
      throw StateError('RapierWorld is already initialized. Call destroy() before init() again.');
    }
    _initializing = true;
    try {
      await RapierWorld.bindings.init();
    } finally {
      _initializing = false;
    }
    _epoch++;
    _worldHandle = RapierWorld.bindings.createWorld();
    if (gravity != null) {
      setGravity(gravity.x, gravity.y, gravity.z);
    }
    final groundHandle = RapierWorld.bindings.createRigidBody(_worldHandle, RigidBodyDesc.fixed());
    _groundBody = RigidBody(groundHandle, this);
    _bodiesByHandle[groundHandle] = _groundBody!;
  }

  void setGravity(double x, double y, double z) {
    checkAlive();
    bindings.setGravity(_worldHandle, x, y, z);
  }

  void dispose() => destroy();

  void destroy() {
    final handle = _worldHandle;
    if (handle != 0) {
      // Dispose controllers and remove soft bodies while the native
      // world is still alive; afterwards every object from this epoch
      // throws on use via the epoch bump.
      for (final controller in List.of(_characterControllers)) {
        controller.dispose();
      }
      for (final controller in List.of(_vehicleControllers)) {
        controller.dispose();
      }
      for (final softBody in _softBodiesByHandle.values) {
        bindings.softBodyRemove(handle, softBody.handle);
      }
      _worldHandle = 0;
      _epoch++;
      _groundBody = null;
      _bodiesByHandle.clear();
      _collidersByHandle.clear();
      _jointsByHandle.clear();
      _softBodiesByHandle.clear();
      _characterControllers.clear();
      _vehicleControllers.clear();
      _bodyColliders.clear();
      _bodyJoints.clear();
      bindings.destroyWorld(handle);
    }
  }

  String get version => bindings.getVersion();

  /// Gets the current simulation timestep (dt).
  double get timestep {
    checkAlive();
    return bindings.getTimestep(_worldHandle);
  }

  /// Sets the simulation timestep (dt).
  set timestep(double value) {
    checkAlive();
    bindings.setTimestep(_worldHandle, value);
  }

  void step() {
    checkAlive();
    bindings.stepWorld(_worldHandle);
  }

  RigidBody createRigidBody(RigidBodyDesc desc) {
    checkAlive();
    final handle = bindings.createRigidBody(_worldHandle, desc);
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create rigid body: invalid body type ${desc.type}.');
    }
    final body = RigidBody(
      handle,
      this,
      linearDamping: desc.linearDamping,
      angularDamping: desc.angularDamping,
      canSleep: desc.canSleep,
    );
    _bodiesByHandle[body.handle] = body;
    return body;
  }

  //--------------------------
  // add rigid body with collider related
  //--------------------------

  /// Creates a body from [desc] and attaches a collider via [attach].
  /// Transactional: if collider creation throws, the just-created body is
  /// removed again instead of being left registered (and simulated) with
  /// no collider and no reference for the caller to clean up.
  RigidBody _addBodyWithCollider(RigidBodyDesc desc, void Function(RigidBody body) attach) {
    final body = createRigidBody(desc);
    try {
      attach(body);
    } catch (_) {
      try {
        removeRigidBody(body);
      } catch (_) {
        // Rollback is best-effort; never mask the original failure.
      }
      rethrow;
    }
    return body;
  }

  RigidBody addBox({required double hx, required double hy, required double hz, RigidBodyDesc? desc}) {
    return _addBodyWithCollider(
      desc ?? RigidBodyDesc.dynamic(),
      (body) => createCollider(body, ColliderDesc.cuboid(hx, hy, hz)),
    );
  }

  RigidBody addSphere({required double radius, RigidBodyDesc? desc}) {
    return _addBodyWithCollider(
      desc ?? RigidBodyDesc.dynamic(),
      (body) => createCollider(body, ColliderDesc.ball(radius)),
    );
  }

  RigidBody addCylinder({required double halfHeight, required double radius, RigidBodyDesc? desc}) {
    return _addBodyWithCollider(
      desc ?? RigidBodyDesc.dynamic(),
      (body) => createCollider(body, ColliderDesc.cylinder(halfHeight: halfHeight, radius: radius)),
    );
  }

  RigidBody addCone({required double halfHeight, required double radius, RigidBodyDesc? desc}) {
    return _addBodyWithCollider(
      desc ?? RigidBodyDesc.dynamic(),
      (body) => createCollider(body, ColliderDesc.cone(halfHeight: halfHeight, radius: radius)),
    );
  }

  RigidBody addCapsule({
    required double halfHeight,
    required double radius,
    RigidBodyDesc? desc,
    ColliderShapeType shapeType = .capsuleY,
  }) {
    ColliderDesc colliderDesc;
    if (shapeType == .capsuleX) {
      colliderDesc = ColliderDesc.capsuleX(radius: radius, halfHeight: halfHeight);
    } else if (shapeType == .capsuleZ) {
      colliderDesc = ColliderDesc.capsuleZ(radius: radius, halfHeight: halfHeight);
    } else {
      colliderDesc = ColliderDesc.capsuleY(radius: radius, halfHeight: halfHeight);
    }
    return _addBodyWithCollider(desc ?? RigidBodyDesc.dynamic(), (body) => createCollider(body, colliderDesc));
  }

  RigidBody addHeightfield({
    required Float32List heights,
    required int nrows,
    required int ncols,
    required Vector3 scale,
    RigidBodyDesc? desc,
  }) {
    _validateHeightfield(heights, nrows, ncols);
    return _addBodyWithCollider(
      desc ?? RigidBodyDesc.fixed(),
      (body) => createHeightfieldCollider(body, heights, nrows, ncols, scale),
    );
  }

  /// Adds a rigid body with a convex hull collider formed by [points].
  RigidBody addConvexHull({required Float32List points, RigidBodyDesc? desc, ColliderDesc? colliderDesc}) {
    _validateConvexPoints(points);
    return _addBodyWithCollider(
      desc ?? RigidBodyDesc.dynamic(),
      (body) => createConvexHullCollider(body, points, desc: colliderDesc),
    );
  }

  /// Adds a rigid body with a convex mesh collider formed by [points] and [indices].
  RigidBody addConvexMesh({
    required Float32List points,
    required Uint32List indices,
    RigidBodyDesc? desc,
    ColliderDesc? colliderDesc,
  }) {
    _validateConvexMesh(points, indices);
    return _addBodyWithCollider(
      desc ?? RigidBodyDesc.dynamic(),
      (body) => createConvexMeshCollider(body, points, indices, desc: colliderDesc),
    );
  }

  //--------------------------
  // create collider by shape type
  //--------------------------

  /// Creates a collider on [body] from [desc]. The returned instance is
  /// the shape's subclass ([BoxCollider], [SphereCollider],
  /// [CylinderCollider], [ConeCollider], [CapsuleCollider],
  /// [ConvexHullCollider] or [ConvexMeshCollider]), so the dimensions it
  /// was created with stay recoverable from the collider itself.
  Collider createCollider(RigidBody body, ColliderDesc desc) {
    if (desc.shapeType == ColliderShapeType.convexHull) {
      final points = desc.points;
      if (points == null) {
        throw ArgumentError('Convex hull desc has no points; use ColliderDesc.convexHull(points).');
      }
      return createConvexHullCollider(body, points, desc: desc);
    }
    if (desc.shapeType == ColliderShapeType.convexMesh) {
      final points = desc.points;
      final indices = desc.indices;
      if (points == null || indices == null) {
        throw ArgumentError('Convex mesh desc needs both points and indices; use ColliderDesc.convexMesh(...).');
      }
      return createConvexMeshCollider(body, points, indices, desc: desc);
    }
    if (desc.shapeType == ColliderShapeType.heightfield) {
      throw ArgumentError(
        'Heightfield colliders cannot be created from a ColliderDesc; '
        'use createHeightfieldCollider(body, heights, nrows, ncols, scale).',
      );
    }
    _checkBody(body);
    final handle = bindings.createCollider(_worldHandle, body.handle, desc);
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create collider: rigid body handle is invalid or stale.');
    }
    final Collider collider = switch (desc.shapeType) {
      ColliderShapeType.cuboid => BoxCollider(handle, body, desc.hx, desc.hy, desc.hz),
      ColliderShapeType.ball => SphereCollider(handle, body, desc.radius),
      ColliderShapeType.cylinder => CylinderCollider(handle, body, desc.halfHeight, desc.radius),
      ColliderShapeType.cone => ConeCollider(handle, body, desc.halfHeight, desc.radius),
      ColliderShapeType.capsuleX ||
      ColliderShapeType.capsuleY ||
      ColliderShapeType.capsuleZ => CapsuleCollider(handle, body, desc.halfHeight, desc.radius),
      // Heightfield/convex descs are rejected or delegated above.
      ColliderShapeType.heightfield ||
      ColliderShapeType.convexHull ||
      ColliderShapeType.convexMesh => Collider(handle, body),
    };
    _registerCollider(collider);
    return collider;
  }

  Collider createHeightfieldCollider(RigidBody body, Float32List heights, int nrows, int ncols, Vector3 scale) {
    _validateHeightfield(heights, nrows, ncols);
    _checkBody(body);
    final handle = bindings.createHeightfieldCollider(
      _worldHandle,
      body.handle,
      heights,
      nrows,
      ncols,
      scale.x,
      scale.y,
      scale.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create heightfield collider: rigid body handle is invalid or stale.');
    }
    final collider = HeightfieldCollider(handle, body);
    _registerCollider(collider);
    return collider;
  }

  /// Creates a convex hull collider attached to [body] from flat [points] (`[x0, y0, z0, x1, y1, z1, ...]`).
  Collider createConvexHullCollider(RigidBody body, Float32List points, {ColliderDesc? desc}) {
    _validateConvexPoints(points);
    _checkBody(body);
    final handle = bindings.createConvexHullCollider(_worldHandle, body.handle, points, desc: desc);
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to compute convex hull from points.');
    }
    final collider = ConvexHullCollider(handle, body);
    _registerCollider(collider);
    return collider;
  }

  /// Convenience method to create a convex hull collider from a list of [Vector3] points.
  Collider createConvexHull(RigidBody body, List<Vector3> points, {ColliderDesc? desc}) {
    final flat = Float32List(points.length * 3);
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      flat[i * 3] = p.x;
      flat[i * 3 + 1] = p.y;
      flat[i * 3 + 2] = p.z;
    }
    return createConvexHullCollider(body, flat, desc: desc);
  }

  /// Creates a convex mesh collider attached to [body] from flat [points] and triangle [indices].
  Collider createConvexMeshCollider(
    RigidBody body,
    Float32List points,
    Uint32List indices, {
    ColliderDesc? desc,
  }) {
    _validateConvexMesh(points, indices);
    _checkBody(body);
    final handle = bindings.createConvexMeshCollider(_worldHandle, body.handle, points, indices, desc: desc);
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create convex mesh collider from points and indices.');
    }
    final collider = ConvexMeshCollider(handle, body);
    _registerCollider(collider);
    return collider;
  }

  /// Convenience method to create a convex mesh collider from a list of [Vector3] points and triangle indices.
  Collider createConvexMesh(
    RigidBody body,
    List<Vector3> points,
    List<int> indices, {
    ColliderDesc? desc,
  }) {
    final flatPts = Float32List(points.length * 3);
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      flatPts[i * 3] = p.x;
      flatPts[i * 3 + 1] = p.y;
      flatPts[i * 3 + 2] = p.z;
    }
    final flatIdx = Uint32List.fromList(indices);
    return createConvexMeshCollider(body, flatPts, flatIdx, desc: desc);
  }


  // The native side trusts these lengths (it reads nrows * ncols heights,
  // numPoints * 3 coordinates), so reject mismatches here, before any
  // native call. The add* helpers validate before creating their body so
  // a rejected collider does not orphan a registered rigid body.
  static void _validateHeightfield(Float32List heights, int nrows, int ncols) {
    if (nrows < 2 || ncols < 2) {
      throw ArgumentError('Heightfield needs at least 2 rows and 2 columns, got ${nrows}x$ncols.');
    }
    // Division form avoids overflow for absurd dimensions.
    if (heights.length % ncols != 0 || heights.length ~/ ncols != nrows) {
      throw ArgumentError('Heightfield heights length ${heights.length} does not match nrows * ncols ($nrows * $ncols).');
    }
  }

  static int _validateConvexPoints(Float32List points) {
    if (points.length % 3 != 0) {
      throw ArgumentError('Convex points length ${points.length} is not a multiple of 3 (flat [x, y, z, ...]).');
    }
    final numPoints = points.length ~/ 3;
    if (numPoints < 4) {
      throw ArgumentError('Convex shape needs at least 4 points, got $numPoints.');
    }
    return numPoints;
  }

  static void _validateConvexMesh(Float32List points, Uint32List indices) {
    final numPoints = _validateConvexPoints(points);
    if (indices.isEmpty || indices.length % 3 != 0) {
      throw ArgumentError('Convex mesh indices length ${indices.length} is not a non-zero multiple of 3 (flat triangles).');
    }
    for (final index in indices) {
      if (index >= numPoints) {
        throw ArgumentError('Convex mesh index $index is out of range for $numPoints points.');
      }
    }
  }

  //--------------------------
  // register collider, joint mapping related
  //--------------------------

  void _registerCollider(Collider collider) {
    _collidersByHandle[collider.handle] = collider;
    _bodyColliders.putIfAbsent(collider.body, () => []).add(collider);
  }

  /// Returns all colliders attached to a given rigid body, as an
  /// unmodifiable snapshot: mutating the result throws instead of
  /// corrupting the world's tracking, and later changes are not
  /// reflected in a previously returned list.
  List<Collider> getBodyColliders(RigidBody body) => List.unmodifiable(_bodyColliders[body] ?? const <Collider>[]);

  void _registerJoint(Joint joint) {
    _jointsByHandle[joint.handle] = joint;
    _bodyJoints.putIfAbsent(joint.body1, () => []).add(joint);
    _bodyJoints.putIfAbsent(joint.body2, () => []).add(joint);
  }

  /// Returns all joints attached to a given rigid body, as an
  /// unmodifiable snapshot (see [getBodyColliders]).
  List<Joint> getBodyJoints(RigidBody body) => List.unmodifiable(_bodyJoints[body] ?? const <Joint>[]);

  //--------------------------
  // add joint related
  //--------------------------

  /// Fixed joint — locks two bodies with no relative movement.
  FixedJoint addFixedJoint(
    RigidBody body1,
    RigidBody body2,
    Vector3 anchor1,
    Quaternion rot1,
    Vector3 anchor2,
    Quaternion rot2,
  ) {
    _checkBody(body1);
    _checkBody(body2);
    final handle = bindings.createFixedJoint(
      _worldHandle,
      body1.handle,
      body2.handle,
      anchor1.x,
      anchor1.y,
      anchor1.z,
      rot1.x,
      rot1.y,
      rot1.z,
      rot1.w,
      anchor2.x,
      anchor2.y,
      anchor2.z,
      rot2.x,
      rot2.y,
      rot2.z,
      rot2.w,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = FixedJoint(handle, body1, body2);
    _registerJoint(joint);
    return joint;
  }

  /// Spherical joint — allows free rotation in all directions (ball-and-socket).
  SphericalJoint addSphericalJoint(RigidBody body1, RigidBody body2, Vector3 anchor1, Vector3 anchor2) {
    _checkBody(body1);
    _checkBody(body2);
    final handle = bindings.createSphericalJoint(
      _worldHandle,
      body1.handle,
      body2.handle,
      anchor1.x,
      anchor1.y,
      anchor1.z,
      anchor2.x,
      anchor2.y,
      anchor2.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = SphericalJoint(handle, body1, body2);
    _registerJoint(joint);
    return joint;
  }

  /// Revolute joint — allows rotation around a single axis (hinge).
  RevoluteJoint addRevoluteJoint(RigidBody body1, RigidBody body2, Vector3 axis, Vector3 anchor1, Vector3 anchor2) {
    _checkBody(body1);
    _checkBody(body2);
    final handle = bindings.createRevoluteJoint(
      _worldHandle,
      body1.handle,
      body2.handle,
      axis.x,
      axis.y,
      axis.z,
      anchor1.x,
      anchor1.y,
      anchor1.z,
      anchor2.x,
      anchor2.y,
      anchor2.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = RevoluteJoint(handle, body1, body2, axis);
    _registerJoint(joint);
    return joint;
  }

  /// Prismatic joint — allows translation along a single axis (slider).
  PrismaticJoint addPrismaticJoint(RigidBody body1, RigidBody body2, Vector3 axis, Vector3 anchor1, Vector3 anchor2) {
    _checkBody(body1);
    _checkBody(body2);
    final handle = bindings.createPrismaticJoint(
      _worldHandle,
      body1.handle,
      body2.handle,
      axis.x,
      axis.y,
      axis.z,
      anchor1.x,
      anchor1.y,
      anchor1.z,
      anchor2.x,
      anchor2.y,
      anchor2.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = PrismaticJoint(handle, body1, body2, axis);
    _registerJoint(joint);
    return joint;
  }

  /// Generic joint — all axes configurable via [lockJointAxis] and [setJointLimits].
  GenericJoint addGenericJoint(RigidBody body1, RigidBody body2, Vector3 anchor1, Vector3 anchor2) {
    _checkBody(body1);
    _checkBody(body2);
    final handle = bindings.createGenericJoint(
      _worldHandle,
      body1.handle,
      body2.handle,
      anchor1.x,
      anchor1.y,
      anchor1.z,
      anchor2.x,
      anchor2.y,
      anchor2.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = GenericJoint(handle, body1, body2);
    _registerJoint(joint);
    return joint;
  }

  /// Rope joint — constrains two bodies within a maximum distance.
  RopeJoint addRopeJoint(RigidBody body1, RigidBody body2, Vector3 anchor1, Vector3 anchor2, double maxDistance) {
    _checkBody(body1);
    _checkBody(body2);
    final handle = bindings.createRopeJoint(
      _worldHandle,
      body1.handle,
      body2.handle,
      anchor1.x,
      anchor1.y,
      anchor1.z,
      anchor2.x,
      anchor2.y,
      anchor2.z,
      maxDistance,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = RopeJoint(handle, body1, body2, maxDistance);
    _registerJoint(joint);
    return joint;
  }

  //--------------------------
  // add joint to world related
  //--------------------------

  /// Pins [body] to a fixed frame using a [FixedJoint] anchored to the world ground.
  FixedJoint addFixedJointToWorld(
    RigidBody body,
    Vector3 localAnchor,
    Quaternion localRot,
    Vector3 worldAnchor,
    Quaternion worldRot,
  ) {
    _checkBody(body);
    final ground = groundBody;
    final handle = bindings.createFixedJoint(
      _worldHandle,
      body.handle,
      ground.handle,
      localAnchor.x,
      localAnchor.y,
      localAnchor.z,
      localRot.x,
      localRot.y,
      localRot.z,
      localRot.w,
      worldAnchor.x,
      worldAnchor.y,
      worldAnchor.z,
      worldRot.x,
      worldRot.y,
      worldRot.z,
      worldRot.w,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = FixedJoint(handle, body, ground);
    _registerJoint(joint);
    return joint;
  }

  /// Pins [body] to a fixed point in world space using a [SphericalJoint].
  SphericalJoint addSphericalJointToWorld(RigidBody body, Vector3 localAnchor, Vector3 worldAnchor) {
    _checkBody(body);
    final ground = groundBody;
    final handle = bindings.createSphericalJoint(
      _worldHandle,
      body.handle,
      ground.handle,
      localAnchor.x,
      localAnchor.y,
      localAnchor.z,
      worldAnchor.x,
      worldAnchor.y,
      worldAnchor.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = SphericalJoint(handle, body, ground);
    _registerJoint(joint);
    return joint;
  }

  /// Anchors [body] to the world with a [RevoluteJoint] spinning around [worldAxis].
  RevoluteJoint addRevoluteJointToWorld(RigidBody body, Vector3 worldAxis, Vector3 localAnchor, Vector3 worldAnchor) {
    _checkBody(body);
    final ground = groundBody;
    final handle = bindings.createRevoluteJoint(
      _worldHandle,
      body.handle,
      ground.handle,
      worldAxis.x,
      worldAxis.y,
      worldAxis.z,
      localAnchor.x,
      localAnchor.y,
      localAnchor.z,
      worldAnchor.x,
      worldAnchor.y,
      worldAnchor.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = RevoluteJoint(handle, body, ground, worldAxis);
    _registerJoint(joint);
    return joint;
  }

  /// Anchors [body] to the world with a [PrismaticJoint] sliding along [worldAxis].
  PrismaticJoint addPrismaticJointToWorld(RigidBody body, Vector3 worldAxis, Vector3 localAnchor, Vector3 worldAnchor) {
    _checkBody(body);
    final ground = groundBody;
    final handle = bindings.createPrismaticJoint(
      _worldHandle,
      body.handle,
      ground.handle,
      worldAxis.x,
      worldAxis.y,
      worldAxis.z,
      localAnchor.x,
      localAnchor.y,
      localAnchor.z,
      worldAnchor.x,
      worldAnchor.y,
      worldAnchor.z,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create joint: a rigid body handle is invalid or stale.');
    }
    final joint = PrismaticJoint(handle, body, ground, worldAxis);
    _registerJoint(joint);
    return joint;
  }

  //--------------------------
  // joint limits related
  //--------------------------

  void lockJointAxis(Joint joint, JointAxis axis, bool locked) {
    _checkJoint(joint);
    bindings.lockJointAxis(_worldHandle, joint.handle, axis.index, locked);
  }

  void setJointLimits(Joint joint, JointAxis axis, double min, double max) {
    _checkJoint(joint);
    bindings.setJointLimits(_worldHandle, joint.handle, axis.index, min, max);
  }

  //--------------------------
  // configure motor related
  //--------------------------

  void configureRevoluteMotor(
    RevoluteJoint joint, {
    double targetPos = 0,
    double targetVel = 0,
    double stiffness = 0,
    double damping = 0,
  }) {
    _checkJoint(joint);
    bindings.configureRevoluteJointMotor(_worldHandle, joint.handle, targetPos, targetVel, stiffness, damping);
  }

  void configurePrismaticMotor(
    PrismaticJoint joint, {
    double targetPos = 0,
    double targetVel = 0,
    double stiffness = 0,
    double damping = 0,
  }) {
    _checkJoint(joint);
    bindings.configurePrismaticJointMotor(_worldHandle, joint.handle, targetPos, targetVel, stiffness, damping);
  }

  void configureJointMotor(
    Joint joint,
    JointAxis axis, {
    double targetPos = 0,
    double targetVel = 0,
    double stiffness = 0,
    double damping = 0,
  }) {
    _checkJoint(joint);
    bindings.configureJointMotor(_worldHandle, joint.handle, axis.index, targetPos, targetVel, stiffness, damping);
  }

  //--------------------------
  // remove rigid body, collider, joint related
  //--------------------------

  void removeRigidBody(RigidBody rb) {
    _checkBody(rb);
    if (identical(rb, _groundBody) || rb.handle == _groundBody?.handle) {
      throw StateError('The ground body cannot be removed; it anchors joints to the world.');
    }
    // 1. Remove attached colliders from our tracking
    final attachedColliders = getBodyColliders(rb);
    for (final c in attachedColliders) {
      _collidersByHandle.remove(c.handle);
    }
    _bodyColliders.remove(rb);

    // 2. Remove attached joints from our tracking
    final attachedJoints = getBodyJoints(rb);
    for (final j in attachedJoints) {
      _jointsByHandle.remove(j.handle);
      // Also remove from the OTHER body's joint list
      final other = (j.body1 == rb) ? j.body2 : j.body1;
      _bodyJoints[other]?.remove(j);
    }
    _bodyJoints.remove(rb);

    // 3. Remove from native world
    bindings.removeRigidBody(_worldHandle, rb.handle);

    // 4. Remove from tracking
    _bodiesByHandle.remove(rb.handle);
  }

  void removeCollider(Collider c) {
    _checkCollider(c);
    bindings.removeCollider(_worldHandle, c.handle);
    _collidersByHandle.remove(c.handle);
    _bodyColliders[c.body]?.remove(c);
  }

  void removeJoint(Joint j) {
    _checkJoint(j);
    bindings.removeJoint(_worldHandle, j.handle);
    _jointsByHandle.remove(j.handle);
    _bodyJoints[j.body1]?.remove(j);
    _bodyJoints[j.body2]?.remove(j);
  }

  void removeSoftBody(SoftBody softBody) {
    if (!identical(softBody.world, this)) {
      throw StateError('SoftBody belongs to a different RapierWorld.');
    }
    checkAliveEpoch(softBody.epoch);
    bindings.softBodyRemove(_worldHandle, softBody.handle);
    _softBodiesByHandle.remove(softBody.handle);
  }

  //--------------------------
  // kinematic character controller
  //--------------------------

  /// Creates a [KinematicCharacterController] for [body] using [collider] as
  /// the swept shape.
  ///
  /// [offset] is the skin distance (gap kept between the character and
  /// surfaces). Typical value: 0.01.
  ///
  /// The returned controller must be [KinematicCharacterController.dispose]d
  /// when no longer needed.
  KinematicCharacterController createCharacterController(RigidBody body, Collider collider, {double offset = 0.01}) {
    _checkBody(body);
    _checkCollider(collider);
    return KinematicCharacterController.create(this, body, collider, offset: offset);
  }

  //--------------------------
  // Scene Queries (QueryPipeline)
  //--------------------------

  /// Look up a [Collider] registered in this world by its handle.
  /// Returns the registered instance, or null for an unknown handle.
  /// Does not touch native code.
  Collider? getColliderByHandle(int handle) => _collidersByHandle[handle];

  /// Look up a [RigidBody] registered in this world by its handle.
  /// Returns the registered instance (including [groundBody]), or null
  /// for an unknown handle. Does not touch native code.
  RigidBody? getRigidBodyByHandle(int handle) => _bodiesByHandle[handle];

  /// Look up a [Joint] registered in this world by its handle.
  /// Returns the registered instance, or null for an unknown handle.
  /// Does not touch native code.
  Joint? getJointByHandle(int handle) => _jointsByHandle[handle];

  /// Look up a [SoftBody] registered in this world by its handle.
  /// Returns the registered instance, or null for an unknown handle.
  /// Does not touch native code.
  SoftBody? getSoftBodyByHandle(int handle) => _softBodiesByHandle[handle];

  /// Resolves a native query hit's body handle to an object: the
  /// registered instance when tracked, otherwise a reconstructed
  /// [RigidBody] for the handle (equal to the registered instance if
  /// one exists under a different epoch view). The no-parent sentinel
  /// (0xFFFFFFFF, e.g. soft-body internal colliders) resolves to
  /// [groundBody] rather than a body wrapping the sentinel handle.
  RigidBody _resolveBodyHandle(int handle) =>
      _bodiesByHandle[handle] ?? (handle == 0xFFFFFFFF ? groundBody : RigidBody(handle, this));

  /// Resolves a native query hit's collider handle: the registered
  /// instance when tracked, otherwise a reconstructed [Collider] whose
  /// parent is [_resolveBodyHandle] of [bodyHandle] — so a real hit on
  /// a collider created outside Dart tracking is reported instead of
  /// being masked as no-hit. The reconstructed collider compares equal
  /// to the registered instance for the same handle (value equality).
  /// Callers handle the 0xFFFFFFFF no-hit sentinel before calling.
  Collider _resolveColliderHandle(int handle, int bodyHandle) =>
      _collidersByHandle[handle] ?? Collider(handle, _resolveBodyHandle(bodyHandle));

  void _checkFilter(QueryFilter filter) {
    final collider = filter.excludeCollider;
    if (collider != null) _checkCollider(collider);
    final body = filter.excludeRigidBody;
    if (body != null) _checkBody(body);
  }

  /// Casts a ray defined by [origin] and [dir] up to [maxToi].
  ///
  /// A hit on a collider not created through this world's tracking is
  /// still reported, with reconstructed [Collider]/[RigidBody] objects
  /// for the native handles. Soft-body internal colliders report the
  /// no-hit sentinel from native code and remain no-hit.
  RayIntersection? castRay(
    Vector3 origin,
    Vector3 dir, {
    double maxToi = double.infinity,
    bool solid = true,
    QueryFilter filter = QueryFilter.none,
  }) {
    checkAlive();
    _checkFilter(filter);
    final raw = bindings.castRay(
      _worldHandle,
      origin.x,
      origin.y,
      origin.z,
      dir.x,
      dir.y,
      dir.z,
      maxToi,
      solid,
      filter.excludeCollider?.handle ?? 0xFFFFFFFF,
      filter.excludeRigidBody?.handle ?? 0xFFFFFFFF,
    );
    if (raw == null || raw.colliderHandle == 0xFFFFFFFF) return null;
    final rigidBody = _resolveBodyHandle(raw.rigidBodyHandle);
    final collider = _resolveColliderHandle(raw.colliderHandle, raw.rigidBodyHandle);
    return RayIntersection(
      collider: collider,
      rigidBody: rigidBody,
      toi: raw.toi,
      point: raw.point,
      normal: raw.normal,
    );
  }

  /// Casts a ray defined by [origin] and [dir] up to [maxToi] and returns impact normal.
  RayIntersection? castRayAndGetNormal(
    Vector3 origin,
    Vector3 dir, {
    double maxToi = double.infinity,
    bool solid = true,
    QueryFilter filter = QueryFilter.none,
  }) {
    checkAlive();
    _checkFilter(filter);
    final raw = bindings.castRayAndGetNormal(
      _worldHandle,
      origin.x,
      origin.y,
      origin.z,
      dir.x,
      dir.y,
      dir.z,
      maxToi,
      solid,
      filter.excludeCollider?.handle ?? 0xFFFFFFFF,
      filter.excludeRigidBody?.handle ?? 0xFFFFFFFF,
    );
    if (raw == null || raw.colliderHandle == 0xFFFFFFFF) return null;
    final rigidBody = _resolveBodyHandle(raw.rigidBodyHandle);
    final collider = _resolveColliderHandle(raw.colliderHandle, raw.rigidBodyHandle);
    return RayIntersection(
      collider: collider,
      rigidBody: rigidBody,
      toi: raw.toi,
      point: raw.point,
      normal: raw.normal,
    );
  }

  // Queries can only sweep/test primitive shapes; heightfield and convex
  // descs have no query representation and used to silently query with a
  // cuboid built from the desc's (zero) half-extents.
  static void _validateQueryShape(ColliderDesc shapeDesc, String method) {
    switch (shapeDesc.shapeType) {
      case ColliderShapeType.heightfield:
      case ColliderShapeType.convexHull:
      case ColliderShapeType.convexMesh:
        throw ArgumentError(
          '$method does not support ${shapeDesc.shapeType.name} shapes; '
          'use a cuboid, ball, cylinder, cone, or capsule desc.',
        );
      case ColliderShapeType.cuboid:
      case ColliderShapeType.ball:
      case ColliderShapeType.cylinder:
      case ColliderShapeType.cone:
      case ColliderShapeType.capsuleX:
      case ColliderShapeType.capsuleY:
      case ColliderShapeType.capsuleZ:
        break;
    }
  }

  /// Sweeps a shape defined by [shapeDesc] from [pos] with [rot] along velocity vector [vel] up to [maxToi].
  ///
  /// [shapeDesc] must be a primitive shape (cuboid, ball, cylinder, cone,
  /// capsule); heightfield/convex descs throw [ArgumentError].
  ShapeIntersection? castShape(
    Vector3 pos,
    Quaternion rot,
    Vector3 vel,
    ColliderDesc shapeDesc, {
    double maxToi = double.infinity,
    bool stopAtPenetration = true,
    QueryFilter filter = QueryFilter.none,
  }) {
    _validateQueryShape(shapeDesc, 'castShape');
    checkAlive();
    _checkFilter(filter);
    final raw = bindings.castShape(
      _worldHandle,
      pos.x,
      pos.y,
      pos.z,
      rot.x,
      rot.y,
      rot.z,
      rot.w,
      vel.x,
      vel.y,
      vel.z,
      shapeDesc,
      maxToi,
      stopAtPenetration,
      filter.excludeCollider?.handle ?? 0xFFFFFFFF,
      filter.excludeRigidBody?.handle ?? 0xFFFFFFFF,
    );
    if (raw == null || raw.colliderHandle == 0xFFFFFFFF) return null;
    final rigidBody = _resolveBodyHandle(raw.rigidBodyHandle);
    final collider = _resolveColliderHandle(raw.colliderHandle, raw.rigidBodyHandle);
    return ShapeIntersection(
      collider: collider,
      rigidBody: rigidBody,
      toi: raw.toi,
      point: raw.point,
      normal: raw.normal,
    );
  }

  /// Projects a point [pt] onto the nearest collider.
  /// Unregistered hits are reconstructed as in [castRay].
  PointProjection? projectPoint(Vector3 pt, {bool solid = true, QueryFilter filter = QueryFilter.none}) {
    checkAlive();
    _checkFilter(filter);
    final raw = bindings.projectPoint(
      _worldHandle,
      pt.x,
      pt.y,
      pt.z,
      solid,
      filter.excludeCollider?.handle ?? 0xFFFFFFFF,
      filter.excludeRigidBody?.handle ?? 0xFFFFFFFF,
    );
    if (raw == null || raw.colliderHandle == 0xFFFFFFFF) return null;
    final rigidBody = _resolveBodyHandle(raw.rigidBodyHandle);
    final collider = _resolveColliderHandle(raw.colliderHandle, raw.rigidBodyHandle);
    return PointProjection(collider: collider, rigidBody: rigidBody, point: raw.point, isInside: raw.isInside);
  }

  /// Finds all colliders containing point [pt]. Colliders not created
  /// through this world's tracking are included as reconstructed
  /// [Collider]s (nominal parent [groundBody]; identify them by handle).
  ///
  /// At most 128 colliders are returned (fixed native/JS result buffer);
  /// if more colliders contain the point, the rest are omitted.
  List<Collider> intersectionsWithPoint(Vector3 pt, {QueryFilter filter = QueryFilter.none}) {
    checkAlive();
    _checkFilter(filter);
    final handles = bindings.intersectionsWithPoint(
      _worldHandle,
      pt.x,
      pt.y,
      pt.z,
      filter.excludeCollider?.handle ?? 0xFFFFFFFF,
      filter.excludeRigidBody?.handle ?? 0xFFFFFFFF,
    );
    // No parent-body info in this result: unregistered hits are
    // reconstructed with groundBody as nominal parent (handle equality
    // still identifies the collider).
    return [
      for (final h in handles)
        if (h != 0xFFFFFFFF) _resolveColliderHandle(h, 0xFFFFFFFF),
    ];
  }

  /// Tests if a shape at [pos] and [rot] intersects any collider in the world.
  /// An unregistered hit is returned as a reconstructed [Collider]
  /// (see [intersectionsWithPoint]).
  ///
  /// [shapeDesc] must be a primitive shape (cuboid, ball, cylinder, cone,
  /// capsule); heightfield/convex descs throw [ArgumentError].
  Collider? intersectionWithShape(
    Vector3 pos,
    Quaternion rot,
    ColliderDesc shapeDesc, {
    QueryFilter filter = QueryFilter.none,
  }) {
    _validateQueryShape(shapeDesc, 'intersectionWithShape');
    checkAlive();
    _checkFilter(filter);
    final handle = bindings.intersectionWithShape(
      _worldHandle,
      pos.x,
      pos.y,
      pos.z,
      rot.x,
      rot.y,
      rot.z,
      rot.w,
      shapeDesc,
      filter.excludeCollider?.handle ?? 0xFFFFFFFF,
      filter.excludeRigidBody?.handle ?? 0xFFFFFFFF,
    );
    if (handle == 0xFFFFFFFF) return null;
    // No parent-body info in this result; see intersectionsWithPoint.
    return _resolveColliderHandle(handle, 0xFFFFFFFF);
  }

  /// Creates a cuboid soft body centered at [center] with [halfExtents] and grid subdivisions ([nx], [ny], [nz]).
  SoftBody createSoftBodyCuboid(
    Vector3 center,
    Vector3 halfExtents, {
    int nx = 4,
    int ny = 4,
    int nz = 4,
  }) {
    checkAlive();
    final handle = bindings.softBodyCreateCuboid(
      worldHandle,
      center.x,
      center.y,
      center.z,
      halfExtents.x,
      halfExtents.y,
      halfExtents.z,
      nx,
      ny,
      nz,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create soft body.');
    }
    final softBody = SoftBody(handle, this);
    _softBodiesByHandle[softBody.handle] = softBody;
    return softBody;
  }

  /// Creates a spherical soft body centered at [center] with [radius] and [subdivisions].
  SoftBody createSoftBodySphere(
    Vector3 center,
    double radius, {
    int subdivisions = 2,
  }) {
    checkAlive();
    final handle = bindings.softBodyCreateSphere(
      worldHandle,
      center.x,
      center.y,
      center.z,
      radius,
      subdivisions,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create soft body.');
    }
    final softBody = SoftBody(handle, this);
    _softBodiesByHandle[softBody.handle] = softBody;
    return softBody;
  }

  /// Creates a cloth soft body starting at [origin] with edge vectors [du], [dv] and grid counts ([nu], [nv]).
  SoftBody createSoftBodyCloth(
    Vector3 origin,
    Vector3 du,
    Vector3 dv, {
    int nu = 10,
    int nv = 10,
  }) {
    checkAlive();
    final handle = bindings.softBodyCreateCloth(
      worldHandle,
      origin.x,
      origin.y,
      origin.z,
      du.x,
      du.y,
      du.z,
      dv.x,
      dv.y,
      dv.z,
      nu,
      nv,
    );
    if (handle == 0xFFFFFFFF) {
      throw StateError('Failed to create soft body.');
    }
    final softBody = SoftBody(handle, this);
    _softBodiesByHandle[softBody.handle] = softBody;
    return softBody;
  }
}
