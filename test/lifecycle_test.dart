import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

void main() {
  group('RapierWorld lifecycle guards', () {
    test('use before init throws StateError instead of crashing or no-oping', () {
      final world = RapierWorld();
      expect(() => world.step(), throwsStateError);
      expect(() => world.setGravity(0, -9.81, 0), throwsStateError);
      expect(() => world.timestep, throwsStateError);
      expect(() => world.timestep = 1 / 60, throwsStateError);
      expect(() => world.createRigidBody(RigidBodyDesc.dynamic()), throwsStateError);
      expect(() => world.addSphere(radius: 0.5), throwsStateError);
      expect(() => world.castRay(Vector3.zero(), Vector3(0, -1, 0)), throwsStateError);
      expect(() => world.groundBody, throwsStateError);
      expect(() => world.createSoftBodySphere(Vector3.zero(), 1), throwsStateError);
    });

    test('double init throws; destroy is idempotent; use after destroy throws', () async {
      final world = RapierWorld();
      await world.init();
      await expectLater(world.init(), throwsStateError);

      final body = world.addSphere(radius: 0.5, desc: RigidBodyDesc.dynamic()..position = Vector3(0, 5, 0));
      world.destroy();
      world.destroy(); // idempotent
      world.dispose(); // idempotent

      expect(() => world.step(), throwsStateError);
      expect(() => world.createRigidBody(RigidBodyDesc.dynamic()), throwsStateError);
      expect(() => body.position, throwsStateError);
      expect(() => body.setPosition(Vector3.zero()), throwsStateError);
      expect(() => body.addForce(Vector3(0, 1, 0)), throwsStateError);
      expect(() => world.removeRigidBody(body), throwsStateError);
    });

    test('re-init after destroy works; stale objects from previous epoch throw', () async {
      final world = RapierWorld();
      await world.init();
      final stale = world.addSphere(radius: 0.5, desc: RigidBodyDesc.dynamic()..position = Vector3(0, 5, 0));
      final staleCollider = world.getBodyColliders(stale).single;
      world.destroy();

      await world.init();
      final fresh = world.addSphere(radius: 0.5, desc: RigidBodyDesc.dynamic()..position = Vector3(0, 5, 0));
      world.step();
      expect(fresh.position.y, lessThan(5.0));

      // Stale objects must not alias into the new native world.
      expect(() => stale.position, throwsStateError);
      expect(() => stale.setPosition(Vector3.zero()), throwsStateError);
      expect(() => staleCollider.friction, throwsStateError);
      expect(() => world.removeRigidBody(stale), throwsStateError);
      expect(() => world.createCollider(stale, ColliderDesc.ball(0.5)), throwsStateError);
      world.destroy();
    });

    test('ground body cannot be removed', () async {
      final world = RapierWorld();
      await world.init();
      expect(() => world.removeRigidBody(world.groundBody), throwsStateError);
      world.destroy();
    });

    test('cross-world objects are rejected', () async {
      final a = RapierWorld();
      final b = RapierWorld();
      await a.init();
      await b.init();
      final bodyA = a.addSphere(radius: 0.5);
      expect(() => b.createCollider(bodyA, ColliderDesc.ball(0.5)), throwsStateError);
      expect(() => b.removeRigidBody(bodyA), throwsStateError);
      a.destroy();
      b.destroy();
    });

    test('controllers and soft bodies are invalidated by world destroy', () async {
      final world = RapierWorld();
      await world.init();
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5, desc: RigidBodyDesc.kinematicPositionBased());
      final collider = world.getBodyColliders(body).single;
      final character = world.createCharacterController(body, collider);
      final vehicle = VehicleController.create(world, body);
      final soft = world.createSoftBodySphere(Vector3(0, 3, 0), 0.5);
      expect(soft.numParticles, greaterThan(0));

      world.destroy();

      expect(() => character.move(Vector3(0, -0.1, 0), 1 / 60), throwsStateError);
      expect(() => character.maxSlopeAngle = 1, throwsStateError);
      expect(() => vehicle.update(), throwsStateError);
      expect(() => vehicle.wheelCount, throwsStateError);
      expect(() => soft.numParticles, throwsStateError);
      // Disposal after world destroy stays safe/idempotent.
      character.dispose();
      vehicle.dispose();
    });

    test('use after controller dispose throws; dispose is idempotent', () async {
      final world = RapierWorld();
      await world.init();
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5, desc: RigidBodyDesc.kinematicPositionBased());
      final character = world.createCharacterController(body, world.getBodyColliders(body).single);
      character.dispose();
      character.dispose();
      expect(() => character.move(Vector3.zero(), 1 / 60), throwsStateError);

      final vehicle = VehicleController.create(world, body);
      vehicle.dispose();
      vehicle.dispose();
      expect(() => vehicle.update(), throwsStateError);
      world.destroy();
    });

    test('removeSoftBody unregisters and removes', () async {
      final world = RapierWorld();
      await world.init();
      final soft = world.createSoftBodyCuboid(Vector3(0, 3, 0), Vector3(0.5, 0.5, 0.5));
      world.removeSoftBody(soft);
      world.step(); // world still usable
      final soft2 = world.createSoftBodySphere(Vector3(0, 3, 0), 0.5);
      soft2.remove(); // delegates to world.removeSoftBody
      world.step();
      world.destroy();
    });
  });
}
