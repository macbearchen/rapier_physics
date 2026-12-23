import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

void main() {
  group('value equality and handle lookup', () {
    test('reconstructed copies equal the registered instances', () async {
      final world = RapierWorld();
      await world.init();
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final other = world.addSphere(radius: 0.5);
      final collider = world.getBodyColliders(body).single;
      final joint = world.addFixedJoint(
        body,
        other,
        Vector3.zero(),
        Quaternion.identity(),
        Vector3.zero(),
        Quaternion.identity(),
      );
      final soft = world.createSoftBodySphere(Vector3(0, 3, 0), 0.5);

      final bodyCopy = RigidBody(body.handle, world);
      final colliderCopy = Collider(collider.handle, bodyCopy);
      final jointCopy = Joint(joint.handle, bodyCopy, RigidBody(other.handle, world));
      final softCopy = SoftBody(soft.handle, world);

      expect(bodyCopy, equals(body));
      expect(bodyCopy.hashCode, body.hashCode);
      expect(colliderCopy, equals(collider));
      expect(colliderCopy.hashCode, collider.hashCode);
      expect(jointCopy, equals(joint));
      expect(jointCopy.hashCode, joint.hashCode);
      expect(softCopy, equals(soft));
      expect(softCopy.hashCode, soft.hashCode);

      // Usable as map/set keys interchangeably with the registered instance.
      expect({body: 'x'}[bodyCopy], 'x');
      expect({collider}.contains(colliderCopy), isTrue);

      // Tracking lookups work through a reconstructed copy.
      expect(world.getBodyColliders(bodyCopy), [collider]);
      expect(bodyCopy.colliders, [collider]);
      expect(world.getBodyJoints(bodyCopy), [joint]);

      world.destroy();
    });

    test('lookup APIs return the registered instance, null for unknown', () async {
      final world = RapierWorld();
      await world.init();
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final collider = world.getBodyColliders(body).single;
      final joint = world.addFixedJoint(
        body,
        world.groundBody,
        Vector3.zero(),
        Quaternion.identity(),
        Vector3.zero(),
        Quaternion.identity(),
      );
      final soft = world.createSoftBodySphere(Vector3(0, 3, 0), 0.5);

      expect(identical(world.getRigidBodyByHandle(body.handle), body), isTrue);
      expect(identical(world.getRigidBodyByHandle(world.groundBody.handle), world.groundBody), isTrue);
      expect(identical(world.getColliderByHandle(collider.handle), collider), isTrue);
      expect(identical(world.getJointByHandle(joint.handle), joint), isTrue);
      expect(identical(world.getSoftBodyByHandle(soft.handle), soft), isTrue);

      expect(world.getRigidBodyByHandle(0xFFFFFFFE), isNull);
      expect(world.getColliderByHandle(0xFFFFFFFE), isNull);
      expect(world.getJointByHandle(0xFFFFFFFE), isNull);
      expect(world.getSoftBodyByHandle(0xFFFFFFFE), isNull);

      world.destroy();
      // Registries are cleared on destroy; lookups return null, no throw.
      expect(world.getRigidBodyByHandle(body.handle), isNull);
      expect(world.getColliderByHandle(collider.handle), isNull);
      expect(world.getJointByHandle(joint.handle), isNull);
      expect(world.getSoftBodyByHandle(soft.handle), isNull);
    });

    test('inequality across worlds and epochs', () async {
      final worldA = RapierWorld();
      final worldB = RapierWorld();
      await worldA.init();
      await worldB.init();
      final bodyA = worldA.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      // Same handle value, different world: not equal.
      expect(RigidBody(bodyA.handle, worldB), isNot(equals(bodyA)));
      worldB.destroy();

      final epochBefore = bodyA.epoch;
      worldA.destroy();
      await worldA.init();
      final fresh = worldA.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      expect(fresh.epoch, isNot(epochBefore));
      // Stale instance never equals a current-epoch one, even if the
      // native handle value happens to be reused.
      expect(bodyA, isNot(equals(fresh)));
      expect(RigidBody(bodyA.handle, worldA), isNot(equals(bodyA)));
      worldA.destroy();
    });

    test('removal via reconstructed copies untracks registered instances', () async {
      final world = RapierWorld();
      await world.init();
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final other = world.addSphere(radius: 0.5);
      final collider = world.getBodyColliders(body).single;
      final joint = world.addFixedJoint(
        body,
        other,
        Vector3.zero(),
        Quaternion.identity(),
        Vector3.zero(),
        Quaternion.identity(),
      );
      final soft = world.createSoftBodySphere(Vector3(0, 3, 0), 0.5);

      world.removeSoftBody(SoftBody(soft.handle, world));
      expect(world.getSoftBodyByHandle(soft.handle), isNull);

      world.removeRigidBody(RigidBody(body.handle, world));
      expect(world.getRigidBodyByHandle(body.handle), isNull);
      expect(world.getColliderByHandle(collider.handle), isNull);
      expect(world.getJointByHandle(joint.handle), isNull);
      expect(world.getBodyColliders(body), isEmpty);
      expect(world.getBodyJoints(other), isEmpty);
      // The other body is untouched.
      expect(identical(world.getRigidBodyByHandle(other.handle), other), isTrue);

      // removeCollider / removeJoint via copies.
      final body2 = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final collider2 = world.getBodyColliders(body2).single;
      final joint2 = world.addFixedJoint(
        body2,
        other,
        Vector3.zero(),
        Quaternion.identity(),
        Vector3.zero(),
        Quaternion.identity(),
      );
      world.removeJoint(Joint(joint2.handle, body2, other));
      expect(world.getJointByHandle(joint2.handle), isNull);
      expect(world.getBodyJoints(body2), isEmpty);
      world.removeCollider(Collider(collider2.handle, RigidBody(body2.handle, world)));
      expect(world.getColliderByHandle(collider2.handle), isNull);
      expect(world.getBodyColliders(body2), isEmpty);

      world.destroy();
    });
  });
}
