import 'dart:typed_data';
import 'rapier_world.dart';

/// A deformable soft body simulated by Rapier's XPBD / FEM soft-body solver.
class SoftBody {
  final int handle;
  final RapierWorld world;

  /// World lifecycle epoch at creation; see [RapierWorld.epoch].
  final int epoch;

  /// Advanced: reconstructs a soft body around an existing [handle].
  /// Prefer [RapierWorld.getSoftBodyByHandle], which returns the
  /// registered instance; a reconstructed copy compares equal to it.
  SoftBody(this.handle, this.world) : epoch = world.epoch;

  @override
  bool operator ==(Object other) =>
      other is SoftBody && identical(other.world, world) && other.epoch == epoch && other.handle == handle;

  @override
  int get hashCode => Object.hash(identityHashCode(world), epoch, handle);

  void _checkAlive() => world.checkAliveEpoch(epoch);

  /// Total number of particles in this soft body.
  int get numParticles {
    _checkAlive();
    return RapierWorld.bindings.softBodyNumParticles(world.worldHandle, handle);
  }

  /// Flat `Float32List` of `[x0, y0, z0, x1, y1, z1, ...]` particle positions.
  Float32List getParticlePositions() {
    _checkAlive();
    return RapierWorld.bindings.softBodyGetParticlePositions(world.worldHandle, handle);
  }

  /// Sets the position of particle [index].
  void setParticlePosition(int index, Vector3 position) {
    _checkAlive();
    RapierWorld.bindings.softBodySetParticlePosition(
      world.worldHandle,
      handle,
      index,
      position.x,
      position.y,
      position.z,
    );
  }

  /// Sets the velocity of particle [index].
  void setParticleVelocity(int index, Vector3 velocity) {
    _checkAlive();
    RapierWorld.bindings.softBodySetParticleVelocity(
      world.worldHandle,
      handle,
      index,
      velocity.x,
      velocity.y,
      velocity.z,
    );
  }

  /// Sets a kinematic target position for particle [index] (e.g. pinning a cloth corner).
  void setParticleKinematicTarget(int index, Vector3 target) {
    _checkAlive();
    RapierWorld.bindings.softBodySetParticleKinematicTarget(
      world.worldHandle,
      handle,
      index,
      target.x,
      target.y,
      target.z,
    );
  }

  /// Number of boundary surface triangles.
  int get numBoundaryTriangles {
    _checkAlive();
    return RapierWorld.bindings.softBodyNumBoundaryTriangles(world.worldHandle, handle);
  }

  /// Flat `Uint32List` of triangle vertex indices `[i0, i1, i2, ...]`.
  Uint32List getBoundaryTriangles() {
    _checkAlive();
    return RapierWorld.bindings.softBodyGetBoundaryTriangles(world.worldHandle, handle);
  }

  /// Removes this soft body from the physics world.
  void remove() {
    world.removeSoftBody(this);
  }
}
