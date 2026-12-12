import 'base_scene.dart';

class ClothScene extends BaseScene {
  ClothScene({required super.physics});

  static const int _nu = 50;
  static const int _nv = 50;

  late final SoftBody _cloth;
  final List<M3Entity> _particleEntities = [];
  final List<int> _pinnedIndices = [];
  final List<Vector3> _pinnedTargets = [];

  @override
  Future<void> load() async {
    if (isLoaded) return;
    await super.load();

    camera.setEuler(pi / 6, -pi / 5, 0, distance: 12);

    const width = 10.0;
    const height = 10.0;
    final origin = Vector3(-width / 2, -height / 2, 5.5);
    final du = Vector3(width / _nu, 0.0, 0.0);
    final dv = Vector3(0.0, height / _nv, 0.0);

    _cloth = world.createSoftBodyCloth(origin, du, dv, nu: _nu, nv: _nv);

    // Pin all 4 corners of the cloth by finding the extreme (x, z) particles.
    final positions = _cloth.getParticlePositions();
    final numParticles = _cloth.numParticles;
    int topLeft = 0;
    int topRight = 0;
    int bottomLeft = 0;
    int bottomRight = 0;
    for (int i = 1; i < numParticles; i++) {
      final x = positions[i * 3];
      final z = positions[i * 3 + 2];
      if (x - z < positions[topLeft * 3] - positions[topLeft * 3 + 2]) topLeft = i;
      if (x + z > positions[topRight * 3] + positions[topRight * 3 + 2]) topRight = i;
      if (x + z < positions[bottomLeft * 3] + positions[bottomLeft * 3 + 2]) bottomLeft = i;
      if (x - z > positions[bottomRight * 3] - positions[bottomRight * 3 + 2]) bottomRight = i;
    }
    _pinnedIndices.addAll([topLeft, topRight, bottomLeft, bottomRight]);

    for (final idx in _pinnedIndices) {
      final target = Vector3(positions[idx * 3], positions[idx * 3 + 1], positions[idx * 3 + 2]);
      _pinnedTargets.add(target);
      _cloth.setParticleKinematicTarget(idx, target);
    }

    // Create visual spheres for each cloth particle.
    final mtrParticle = M3Material();
    for (int i = 0; i < numParticles; i++) {
      final pos = Vector3(positions[i * 3], positions[i * 3 + 1], positions[i * 3 + 2]);
      final isPinned = _pinnedIndices.contains(i);
      final entity = addMesh(M3Mesh(M3Resources.unitSphere, material: mtrParticle), pos)
        ..scale = Vector3.all(isPinned ? 0.16 : 0.1)
        ..color = isPinned ? Colors.red : Colors.lightBlue;
      _particleEntities.add(entity);
    }

    // Drop a dynamic sphere to interact with the cloth.
    const ballRadius = 0.5;
    final ballPos = Vector3(0.0, 0, 2.5);
    final rbBall = physicsSystem.addSphere(ballRadius, desc: M3RigidBodyDesc.dynamic()..position = ballPos);
    final ballEntity = addMesh(M3Mesh(M3Resources.unitSphere, material: mtr), ballPos)
      ..scale = Vector3.all(ballRadius * 2)
      ..color = Colors.orange;
    physicsSystem.attachEntity(ballEntity, rbBall);

    final boxPos = Vector3(0, 2, 1);

    final box = addMesh(M3Mesh(M3BoxGeom(1, 1, 1)), boxPos)..color = Colors.lightGreen;
    final rbBox = physicsSystem.addBox(0.5, 0.5, 0.5, desc: M3RigidBodyDesc.dynamic()..position = boxPos);
    physicsSystem.attachEntity(box, rbBox);
  }

  @override
  void update(double delta) {
    // Keep pinned corners fixed at their kinematic targets.
    for (int i = 0; i < _pinnedIndices.length; i++) {
      _cloth.setParticleKinematicTarget(_pinnedIndices[i], _pinnedTargets[i]);
    }

    super.update(delta);

    // Sync visual particle positions with simulation.
    final positions = _cloth.getParticlePositions();
    final count = _particleEntities.length;
    for (int i = 0; i < count; i++) {
      _particleEntities[i].position = Vector3(positions[i * 3], positions[i * 3 + 1], positions[i * 3 + 2]);
    }
  }
}
