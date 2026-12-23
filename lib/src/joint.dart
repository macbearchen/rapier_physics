import 'package:vector_math/vector_math.dart' show Vector3;
import 'rigid_body.dart';

// dart format off
enum JointAxis {
  x,
  y,
  z,
  angX,
  angY,
  angZ,
}
// dart format on

/// Base class for all physics joints.
class Joint {
  final int handle;
  final RigidBody body1;
  final RigidBody body2;

  /// World lifecycle epoch at creation; see [RapierWorld.epoch] in
  /// rapier_world.dart.
  final int epoch;

  /// Advanced: reconstructs a joint around an existing [handle]. Prefer
  /// `RapierWorld.getJointByHandle`, which returns the registered
  /// instance; a reconstructed copy compares equal to it.
  Joint(this.handle, this.body1, this.body2) : epoch = body1.epoch;

  @override
  bool operator ==(Object other) =>
      other is Joint &&
      identical(other.body1.world, body1.world) &&
      other.epoch == epoch &&
      other.handle == handle;

  @override
  int get hashCode => Object.hash(identityHashCode(body1.world), epoch, handle);
}

/// Locks two bodies together with no relative movement.
class FixedJoint extends Joint {
  FixedJoint(super.handle, super.body1, super.body2);
}

/// Allows free rotation in all directions (ball-and-socket).
class SphericalJoint extends Joint {
  SphericalJoint(super.handle, super.body1, super.body2);
}

/// Allows rotation around a single axis (hinge).
class RevoluteJoint extends Joint {
  /// The hinge axis, snapshotted at creation: later mutation of the
  /// vector passed to the constructor does not affect this joint.
  final Vector3 axis;
  RevoluteJoint(super.handle, super.body1, super.body2, Vector3 axis) : axis = Vector3.copy(axis);
}

/// Allows translation along a single axis (slider).
class PrismaticJoint extends Joint {
  /// The slide axis, snapshotted at creation: later mutation of the
  /// vector passed to the constructor does not affect this joint.
  final Vector3 axis;
  PrismaticJoint(super.handle, super.body1, super.body2, Vector3 axis) : axis = Vector3.copy(axis);
}

/// A fully-configurable joint where axes can be individually locked or freed.
class GenericJoint extends Joint {
  GenericJoint(super.handle, super.body1, super.body2);
}

/// Constrains two bodies within a maximum distance (rope/chain link).
class RopeJoint extends Joint {
  final double maxDistance;
  RopeJoint(super.handle, super.body1, super.body2, this.maxDistance);
}
