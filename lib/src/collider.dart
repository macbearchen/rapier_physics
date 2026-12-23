import 'rapier_world.dart';
import 'rigid_body.dart';

class Collider {
  final int handle;
  final RigidBody body;

  /// World lifecycle epoch at creation; see [RapierWorld.epoch].
  final int epoch;

  /// Advanced: reconstructs a collider around an existing [handle].
  /// Prefer [RapierWorld.getColliderByHandle], which returns the
  /// registered instance; a reconstructed copy compares equal to it.
  Collider(this.handle, this.body) : epoch = body.epoch;

  @override
  bool operator ==(Object other) =>
      other is Collider &&
      identical(other.body.world, body.world) &&
      other.epoch == epoch &&
      other.handle == handle;

  @override
  int get hashCode => Object.hash(identityHashCode(body.world), epoch, handle);

  void _checkAlive() => body.world.checkAliveEpoch(epoch);

  /// The local position of the collider relative to its parent rigid-body.
  Vector3 get position {
    _checkAlive();
    return RapierWorld.bindings.getColliderPosition(body.world.worldHandle, handle);
  }
  void setPosition(Vector3 value) {
    _checkAlive();
    RapierWorld.bindings.setColliderPosition(body.world.worldHandle, handle, value.x, value.y, value.z);
  }

  /// The local rotation of the collider relative to its parent rigid-body.
  Quaternion get rotation {
    _checkAlive();
    return RapierWorld.bindings.getColliderRotation(body.world.worldHandle, handle);
  }
  void setRotation(Quaternion value) {
    _checkAlive();
    RapierWorld.bindings.setColliderRotation(body.world.worldHandle, handle, value.x, value.y, value.z, value.w);
  }

  /// The density of the collider in kg/m³. Affects the body's mass if the body is dynamic.
  double get density {
    _checkAlive();
    return RapierWorld.bindings.getColliderDensity(body.world.worldHandle, handle);
  }
  set density(double value) {
    _checkAlive();
    RapierWorld.bindings.setColliderDensity(body.world.worldHandle, handle, value);
  }

  /// The friction coefficient of the collider. 0 = no friction, 1 = high friction.
  double get friction {
    _checkAlive();
    return RapierWorld.bindings.getColliderFriction(body.world.worldHandle, handle);
  }
  set friction(double value) {
    _checkAlive();
    RapierWorld.bindings.setColliderFriction(body.world.worldHandle, handle, value);
  }

  /// The restitution (bounciness) of the collider. 0 = no bounce, 1 = perfect bounce.
  double get restitution {
    _checkAlive();
    return RapierWorld.bindings.getColliderRestitution(body.world.worldHandle, handle);
  }
  set restitution(double value) {
    _checkAlive();
    RapierWorld.bindings.setColliderRestitution(body.world.worldHandle, handle, value);
  }
}

/// Cuboid collider; [hx]/[hy]/[hz] are the half-extents it was created with.
class BoxCollider extends Collider {
  final double hx, hy, hz;
  BoxCollider(super.handle, super.body, this.hx, this.hy, this.hz);

  /// The half-extents as a vector (a fresh copy on every read).
  Vector3 get halfExtents => Vector3(hx, hy, hz);
}

/// Ball collider; [radius] is the radius it was created with.
class SphereCollider extends Collider {
  final double radius;
  SphereCollider(super.handle, super.body, this.radius);
}

/// Cylinder collider (Y axis); [halfHeight]/[radius] are the dimensions it was created with.
class CylinderCollider extends Collider {
  final double halfHeight, radius;
  CylinderCollider(super.handle, super.body, this.halfHeight, this.radius);
}

/// Cone collider (Y axis); [halfHeight]/[radius] are the dimensions it was created with.
class ConeCollider extends Collider {
  final double halfHeight, radius;
  ConeCollider(super.handle, super.body, this.halfHeight, this.radius);
}

/// Capsule collider; [halfHeight] is half the cylindrical section, [radius] the cap radius.
class CapsuleCollider extends Collider {
  final double halfHeight, radius;
  CapsuleCollider(super.handle, super.body, this.halfHeight, this.radius);
}

/// Heightfield collider (see `RapierWorld.createHeightfieldCollider`).
class HeightfieldCollider extends Collider {
  HeightfieldCollider(super.handle, super.body);
}

/// Convex hull collider (see `RapierWorld.createConvexHullCollider`).
class ConvexHullCollider extends Collider {
  ConvexHullCollider(super.handle, super.body);
}

/// Convex mesh collider (see `RapierWorld.createConvexMeshCollider`).
class ConvexMeshCollider extends Collider {
  ConvexMeshCollider(super.handle, super.body);
}
