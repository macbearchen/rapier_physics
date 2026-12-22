import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

// Finding #10: silent fallbacks / dead fields. Query-shape and desc
// validation throws ArgumentError before any native call, so those tests
// need no initialized world; damping/canSleep seeding needs creation.
void main() {
  group('unsupported query shapes throw instead of casting a cuboid', () {
    final world = RapierWorld();
    final convexHull = ColliderDesc.convexHull(Float32List.fromList([0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]));
    final convexMesh = ColliderDesc.convexMesh(
      points: Float32List.fromList([0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]),
      indices: Uint32List.fromList([0, 1, 2]),
    );

    test('castShape rejects convex descs', () {
      for (final desc in [convexHull, convexMesh]) {
        expect(
          () => world.castShape(Vector3.zero(), Quaternion.identity(), Vector3(0, -1, 0), desc),
          throwsArgumentError,
        );
      }
    });

    test('intersectionWithShape rejects convex descs', () {
      for (final desc in [convexHull, convexMesh]) {
        expect(
          () => world.intersectionWithShape(Vector3.zero(), Quaternion.identity(), desc),
          throwsArgumentError,
        );
      }
    });
  });

  group('unroutable collider descs throw instead of becoming a cuboid', () {
    final world = RapierWorld();
    final body = RigidBody(0, world);

    test('convex hull desc with nulled points', () {
      final desc = ColliderDesc.convexHull(Float32List(12))..points = null;
      expect(() => world.createCollider(body, desc), throwsArgumentError);
    });

    test('convex mesh desc with nulled points or indices', () {
      final noPoints = ColliderDesc.convexMesh(points: Float32List(12), indices: Uint32List(3))..points = null;
      final noIndices = ColliderDesc.convexMesh(points: Float32List(12), indices: Uint32List(3))..indices = null;
      expect(() => world.createCollider(body, noPoints), throwsArgumentError);
      expect(() => world.createCollider(body, noIndices), throwsArgumentError);
    });
  });

  group('damping and canSleep are seeded from desc and settable', () {
    late RapierWorld world;

    setUp(() async {
      world = RapierWorld();
      await world.init();
    });

    tearDown(() => world.destroy());

    test('getters reflect desc values right after creation', () {
      final desc = RigidBodyDesc.dynamic()
        ..linearDamping = 0.25
        ..angularDamping = 0.5
        ..canSleep = false;
      final body = world.createRigidBody(desc);
      expect(body.linearDamping, 0.25);
      expect(body.angularDamping, 0.5);
      expect(body.canSleep, isFalse);
    });

    test('defaults are 0 damping and canSleep true', () {
      final body = world.createRigidBody(RigidBodyDesc.dynamic());
      expect(body.linearDamping, 0.0);
      expect(body.angularDamping, 0.0);
      expect(body.canSleep, isTrue);
    });

    test('canSleep setter round-trips through native', () {
      final body = world.addSphere(radius: 0.5, desc: RigidBodyDesc.dynamic()..position = Vector3(0, 5, 0));
      body.canSleep = false;
      expect(body.canSleep, isFalse);
      body.canSleep = true;
      expect(body.canSleep, isTrue);
      // Still simulates after toggling.
      world.step();
      expect(body.position.y, lessThan(5.0));
    });
  });
}
