import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

void main() {
  group('handle maps and unregistered query hits', () {
    late RapierWorld world;

    setUp(() async {
      world = RapierWorld();
      await world.init();
    });

    tearDown(() {
      world.destroy();
    });

    test('lookups stay consistent through create/remove/recreate churn', () {
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final collider = world.getBodyColliders(body).single;
      final other = world.addSphere(radius: 0.5);
      final joint = world.addFixedJoint(
        body,
        other,
        Vector3.zero(),
        Quaternion.identity(),
        Vector3.zero(),
        Quaternion.identity(),
      );
      final soft = world.createSoftBodySphere(Vector3(0, 3, 0), 0.5);

      expect(identical(world.getRigidBodyByHandle(body.handle), body), isTrue);
      expect(identical(world.getColliderByHandle(collider.handle), collider), isTrue);
      expect(identical(world.getJointByHandle(joint.handle), joint), isTrue);
      expect(identical(world.getSoftBodyByHandle(soft.handle), soft), isTrue);
      expect(identical(world.getRigidBodyByHandle(world.groundBody.handle), world.groundBody), isTrue);

      // Cascade: removing the body unregisters its collider and joint,
      // but not the other body.
      world.removeRigidBody(body);
      expect(world.getRigidBodyByHandle(body.handle), isNull);
      expect(world.getColliderByHandle(collider.handle), isNull);
      expect(world.getJointByHandle(joint.handle), isNull);
      expect(identical(world.getRigidBodyByHandle(other.handle), other), isTrue);

      // Recreated objects resolve to the new instances.
      final body2 = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final collider2 = world.getBodyColliders(body2).single;
      expect(identical(world.getRigidBodyByHandle(body2.handle), body2), isTrue);
      expect(identical(world.getColliderByHandle(collider2.handle), collider2), isTrue);

      world.removeCollider(collider2);
      expect(world.getColliderByHandle(collider2.handle), isNull);
      world.removeSoftBody(soft);
      expect(world.getSoftBodyByHandle(soft.handle), isNull);
    });

    test('query hit on registered collider returns identical instances', () {
      final body = world.addBox(
        hx: 1,
        hy: 1,
        hz: 1,
        desc: RigidBodyDesc.fixed()..position = Vector3(0, 0, 5),
      );
      final collider = world.getBodyColliders(body).single;
      world.step();

      final hit = world.castRay(Vector3.zero(), Vector3(0, 0, 1), maxToi: 10);
      expect(hit, isNotNull);
      expect(identical(hit!.collider, collider), isTrue);
      expect(identical(hit.rigidBody, body), isTrue);
    });

    test('hit on collider created outside tracking is reconstructed, not masked', () {
      // Bypass RapierWorld tracking via the advanced bindings API: the
      // native collider exists but Dart tracking has never seen it.
      final bodyHandle = RapierWorld.bindings.createRigidBody(
        world.worldHandle,
        RigidBodyDesc.fixed()..position = Vector3(0, 0, 5),
      );
      final colliderHandle = RapierWorld.bindings.createCollider(
        world.worldHandle,
        bodyHandle,
        ColliderDesc.cuboid(1, 1, 1),
      );
      expect(world.getColliderByHandle(colliderHandle), isNull);
      expect(world.getRigidBodyByHandle(bodyHandle), isNull);
      world.step();

      final hit = world.castRay(Vector3.zero(), Vector3(0, 0, 1), maxToi: 10);
      expect(hit, isNotNull);
      expect(hit!.collider.handle, colliderHandle);
      expect(hit.rigidBody.handle, bodyHandle);
      expect(hit.collider.body.handle, bodyHandle);
      expect(hit.toi, closeTo(4.0, 1e-3));

      final projection = world.projectPoint(Vector3(0, 0, 3));
      expect(projection, isNotNull);
      expect(projection!.collider.handle, colliderHandle);

      final containing = world.intersectionsWithPoint(Vector3(0, 0, 5));
      expect(containing.map((c) => c.handle), contains(colliderHandle));

      final intersecting = world.intersectionWithShape(
        Vector3(0, 0, 5),
        Quaternion.identity(),
        ColliderDesc.ball(0.5),
      );
      expect(intersecting, isNotNull);
      expect(intersecting!.handle, colliderHandle);
    });
  });
}
