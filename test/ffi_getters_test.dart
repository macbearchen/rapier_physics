import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

void main() {
  group('FFI getters batch', () {
    late RapierWorld world;

    setUp(() async {
      world = RapierWorld();
      await world.init();
    });

    tearDown(() {
      world.destroy();
    });

    test('velocity, mass, isSleeping getters', () {
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      body.setLinearVelocity(Vector3(1, 2, 3));
      body.setAngularVelocity(Vector3(0, 1, 0));
      expect(body.linearVelocity.x, closeTo(1, 1e-6));
      expect(body.linearVelocity.y, closeTo(2, 1e-6));
      expect(body.linearVelocity.z, closeTo(3, 1e-6));
      expect(body.angularVelocity.y, closeTo(1, 1e-6));
      // Unit cube, density 1.
      expect(body.mass, closeTo(1, 1e-6));
      expect(body.isSleeping, isFalse);
      expect(world.groundBody.mass, 0);
    });

    test('setNextKinematicPosition moves on step, not before', () {
      final desc = RigidBodyDesc.kinematicPositionBased()..position = Vector3(0, 5, 0);
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5, desc: desc);
      body.setNextKinematicPosition(Vector3(2, 5, 0));
      expect(body.position.x, closeTo(0, 1e-6));
      world.step();
      expect(body.position.x, closeTo(2, 1e-6));
    });

    test('intersectionsWithPoint returns more than 128 hits', () {
      for (var i = 0; i < 150; i++) {
        world.addBox(hx: 1, hy: 1, hz: 1);
      }
      world.step();
      final hits = world.intersectionsWithPoint(Vector3.zero());
      expect(hits.length, 150);
    });
  });
}
