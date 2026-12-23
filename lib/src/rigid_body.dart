import 'collider.dart';
import 'joint.dart';
import 'rapier_world.dart';

class RigidBody {
  final int handle;
  final RapierWorld world;

  /// World lifecycle epoch at creation; see [RapierWorld.epoch]. Captured
  /// from the world, so a body reconstructed around an existing handle
  /// (adapter pattern) works while that world incarnation is alive and
  /// throws after destroy/re-init like the original.
  final int epoch;

  /// Advanced: reconstructs a body around an existing [handle]. Prefer
  /// [RapierWorld.getRigidBodyByHandle], which returns the registered
  /// instance; a reconstructed copy compares equal to it, but cached
  /// fields (damping, canSleep) start from the defaults below until
  /// first set, since there is no native getter to read them back.
  ///
  /// [linearDamping]/[angularDamping]/[canSleep] seed the cached getters
  /// from the creation desc.
  RigidBody(
    this.handle,
    this.world, {
    double linearDamping = 0.0,
    double angularDamping = 0.0,
    bool canSleep = true,
  })  : epoch = world.epoch,
        _linearDamping = linearDamping,
        _angularDamping = angularDamping,
        _canSleep = canSleep;

  void _checkAlive() => world.checkAliveEpoch(epoch);

  @override
  bool operator ==(Object other) =>
      other is RigidBody && identical(other.world, world) && other.epoch == epoch && other.handle == handle;

  @override
  int get hashCode => Object.hash(identityHashCode(world), epoch, handle);

  /// All colliders attached to this rigid body (unmodifiable snapshot).
  List<Collider> get colliders => world.getBodyColliders(this);

  /// All joints attached to this rigid body (unmodifiable snapshot).
  List<Joint> get joints => world.getBodyJoints(this);

  double _linearDamping;
  double _angularDamping;
  bool _canSleep;

  /// Whether this body may sleep when at rest. Setting false keeps it
  /// always active (and wakes it); setting true restores rapier's
  /// default sleep thresholds.
  bool get canSleep => _canSleep;
  set canSleep(bool value) {
    _checkAlive();
    _canSleep = value;
    RapierWorld.bindings.setBodyCanSleep(world.worldHandle, handle, value);
  }

  /// Linear damping coefficient. 0 = no damping.
  double get linearDamping => _linearDamping;
  set linearDamping(double value) {
    _checkAlive();
    _linearDamping = value;
    RapierWorld.bindings.setBodyLinearDamping(world.worldHandle, handle, value);
  }

  /// Angular damping coefficient. 0 = no damping.
  double get angularDamping => _angularDamping;
  set angularDamping(double value) {
    _checkAlive();
    _angularDamping = value;
    RapierWorld.bindings.setBodyAngularDamping(world.worldHandle, handle, value);
  }

  Vector3 get position {
    _checkAlive();
    return RapierWorld.bindings.getBodyPosition(world.worldHandle, handle);
  }
  void setPosition(Vector3 position) {
    _checkAlive();
    RapierWorld.bindings.setBodyPosition(world.worldHandle, handle, position.x, position.y, position.z);
  }

  Quaternion get rotation {
    _checkAlive();
    return RapierWorld.bindings.getBodyRotation(world.worldHandle, handle);
  }
  void setRotation(Quaternion rotation) {
    _checkAlive();
    RapierWorld.bindings.setBodyRotation(world.worldHandle, handle, rotation.x, rotation.y, rotation.z, rotation.w);
  }

  /// Force this body out of sleep so physics forces and motors take immediate effect.
  void wakeUp() {
    _checkAlive();
    RapierWorld.bindings.wakeBody(world.worldHandle, handle);
  }

  /// Enable/disable Continuous Collision Detection (CCD) for this body.
  /// CCD prevents fast-moving objects from tunneling through other objects.
  void setCCD(bool enabled) {
    _checkAlive();
    RapierWorld.bindings.setBodyCCD(world.worldHandle, handle, enabled);
  }

  void addForce(Vector3 force) {
    _checkAlive();
    RapierWorld.bindings.addForce(world.worldHandle, handle, force.x, force.y, force.z);
  }

  void addTorque(Vector3 torque) {
    _checkAlive();
    RapierWorld.bindings.addTorque(world.worldHandle, handle, torque.x, torque.y, torque.z);
  }

  void applyImpulse(Vector3 impulse) {
    _checkAlive();
    RapierWorld.bindings.applyImpulse(world.worldHandle, handle, impulse.x, impulse.y, impulse.z);
  }

  void applyTorqueImpulse(Vector3 impulse) {
    _checkAlive();
    RapierWorld.bindings.applyTorqueImpulse(world.worldHandle, handle, impulse.x, impulse.y, impulse.z);
  }

  void addForceAtPoint(Vector3 force, Vector3 point) {
    _checkAlive();
    RapierWorld.bindings.addForceAtPoint(
      world.worldHandle,
      handle,
      force.x,
      force.y,
      force.z,
      point.x,
      point.y,
      point.z,
    );

  }

  void applyImpulseAtPoint(Vector3 impulse, Vector3 point) {
    _checkAlive();
    RapierWorld.bindings.applyImpulseAtPoint(
      world.worldHandle,
      handle,
      impulse.x,
      impulse.y,
      impulse.z,
      point.x,
      point.y,
      point.z,
    );

  }

  void setLinearVelocity(Vector3 velocity) {
    _checkAlive();
    RapierWorld.bindings.setBodyLinearVelocity(world.worldHandle, handle, velocity.x, velocity.y, velocity.z);
  }

  void setAngularVelocity(Vector3 velocity) {
    _checkAlive();
    RapierWorld.bindings.setBodyAngularVelocity(world.worldHandle, handle, velocity.x, velocity.y, velocity.z);
  }

  /// Current linear velocity.
  Vector3 get linearVelocity {
    _checkAlive();
    return RapierWorld.bindings.getBodyLinearVelocity(world.worldHandle, handle);
  }

  /// Current angular velocity (radians/second, axis-angle vector).
  Vector3 get angularVelocity {
    _checkAlive();
    return RapierWorld.bindings.getBodyAngularVelocity(world.worldHandle, handle);
  }

  /// Total mass from attached colliders. 0 for fixed/kinematic bodies
  /// and dynamic bodies without colliders.
  double get mass {
    _checkAlive();
    return RapierWorld.bindings.getBodyMass(world.worldHandle, handle);
  }

  /// Whether the body is currently sleeping (inactive at rest).
  bool get isSleeping {
    _checkAlive();
    return RapierWorld.bindings.isBodySleeping(world.worldHandle, handle);
  }

  /// Position-based kinematic bodies only (no-op otherwise): sets where
  /// the body moves to on the next step. Rapier estimates the velocity
  /// from the movement, so the body pushes dynamic bodies correctly —
  /// prefer this over [setPosition] for per-frame kinematic motion.
  /// [position] still reports the pre-step position until stepped.
  void setNextKinematicPosition(Vector3 position) {
    _checkAlive();
    RapierWorld.bindings
        .setBodyNextKinematicTranslation(world.worldHandle, handle, position.x, position.y, position.z);
  }

  /// Rotation counterpart of [setNextKinematicPosition].
  void setNextKinematicRotation(Quaternion rotation) {
    _checkAlive();
    RapierWorld.bindings
        .setBodyNextKinematicRotation(world.worldHandle, handle, rotation.x, rotation.y, rotation.z, rotation.w);
  }
}
