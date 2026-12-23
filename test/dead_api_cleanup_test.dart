import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

// Finding #15 (non-breaking variant): shape subclasses with recoverable
// dimensions, unmodifiable tracking lists, transactional add* helpers,
// vehicle wheel-index validation, and joint axis snapshot semantics.
void main() {
  late RapierWorld world;

  setUp(() async {
    world = RapierWorld();
    await world.init();
  });

  tearDown(() => world.destroy());

  group('createCollider returns the shape subclass with its dimensions', () {
    test('cuboid, ball, cylinder, cone, capsule', () {
      final body = world.createRigidBody(RigidBodyDesc.dynamic());

      final box = world.createCollider(body, ColliderDesc.cuboid(0.5, 0.25, 1.5));
      expect(box, isA<BoxCollider>());
      final boxCollider = box as BoxCollider;
      expect(boxCollider.hx, 0.5);
      expect(boxCollider.hy, 0.25);
      expect(boxCollider.hz, 1.5);
      expect(boxCollider.halfExtents, Vector3(0.5, 0.25, 1.5));
      // halfExtents is a fresh copy, not shared state.
      boxCollider.halfExtents.setValues(9, 9, 9);
      expect(boxCollider.halfExtents, Vector3(0.5, 0.25, 1.5));

      final ball = world.createCollider(body, ColliderDesc.ball(0.75));
      expect(ball, isA<SphereCollider>());
      expect((ball as SphereCollider).radius, 0.75);

      final cylinder = world.createCollider(body, ColliderDesc.cylinder(radius: 0.3, halfHeight: 0.8));
      expect(cylinder, isA<CylinderCollider>());
      expect((cylinder as CylinderCollider).radius, 0.3);
      expect(cylinder.halfHeight, 0.8);

      final cone = world.createCollider(body, ColliderDesc.cone(radius: 0.4, halfHeight: 0.6));
      expect(cone, isA<ConeCollider>());
      expect((cone as ConeCollider).radius, 0.4);
      expect(cone.halfHeight, 0.6);

      for (final desc in [
        ColliderDesc.capsuleX(radius: 0.2, halfHeight: 0.5),
        ColliderDesc.capsuleY(radius: 0.2, halfHeight: 0.5),
        ColliderDesc.capsuleZ(radius: 0.2, halfHeight: 0.5),
      ]) {
        final capsule = world.createCollider(body, desc);
        expect(capsule, isA<CapsuleCollider>());
        expect((capsule as CapsuleCollider).radius, 0.2);
        expect(capsule.halfHeight, 0.5);
      }
    });

    test('convex hull/mesh and heightfield creators return subclasses', () {
      final body = world.createRigidBody(RigidBodyDesc.dynamic());
      final points = Float32List.fromList([
        0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, //
      ]);
      expect(world.createConvexHullCollider(body, points), isA<ConvexHullCollider>());
      expect(world.createCollider(body, ColliderDesc.convexHull(points)), isA<ConvexHullCollider>());
      expect(
        world.createConvexMeshCollider(body, points, Uint32List.fromList([0, 1, 2, 0, 1, 3, 0, 2, 3, 1, 2, 3])),
        isA<ConvexMeshCollider>(),
      );
      expect(
        world.createHeightfieldCollider(body, Float32List.fromList([0, 0, 0, 0]), 2, 2, Vector3.all(1)),
        isA<HeightfieldCollider>(),
      );
    });

    test('add* helpers register the subclass too', () {
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      expect(world.getBodyColliders(body).single, isA<BoxCollider>());
      final sphere = world.addSphere(radius: 0.5);
      expect(world.getBodyColliders(sphere).single, isA<SphereCollider>());
    });
  });

  group('tracking lists are unmodifiable snapshots', () {
    test('getBodyColliders / body.colliders cannot be mutated', () {
      final body = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final colliders = world.getBodyColliders(body);
      expect(colliders, hasLength(1));
      expect(() => colliders.add(colliders.single), throwsUnsupportedError);
      expect(() => colliders.clear(), throwsUnsupportedError);
      expect(() => body.colliders.removeAt(0), throwsUnsupportedError);
      // The world's own tracking is untouched.
      expect(world.getBodyColliders(body), hasLength(1));
    });

    test('snapshot does not observe later changes; empty is unmodifiable', () {
      final body = world.createRigidBody(RigidBodyDesc.dynamic());
      final before = world.getBodyColliders(body);
      expect(before, isEmpty);
      expect(() => before.add(BoxCollider(0, body, 1, 1, 1)), throwsUnsupportedError);

      world.createCollider(body, ColliderDesc.ball(0.5));
      expect(before, isEmpty);
      expect(world.getBodyColliders(body), hasLength(1));
    });

    test('getBodyJoints / body.joints cannot be mutated', () {
      final a = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final b = world.addSphere(radius: 0.5);
      world.addFixedJoint(a, b, Vector3.zero(), Quaternion.identity(), Vector3.zero(), Quaternion.identity());
      final joints = world.getBodyJoints(a);
      expect(joints, hasLength(1));
      expect(() => joints.clear(), throwsUnsupportedError);
      expect(() => a.joints.add(joints.single), throwsUnsupportedError);
      expect(world.getBodyJoints(a), hasLength(1));
      expect(world.getBodyJoints(b), hasLength(1));
    });
  });

  group('add* helpers are transactional', () {
    test('failed collider creation removes the just-created body', () {
      final sentinel = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      // Four identical points pass Dart validation (>= 4 points) but the
      // native convex hull computation fails, after the body was created.
      // Native body ids are handed out sequentially, so the orphaned body
      // would be sentinel.handle + 1 if it were left registered.
      expect(() => world.addConvexHull(points: Float32List(12)), throwsStateError);
      expect(world.getRigidBodyByHandle(sentinel.handle + 1), isNull);
      // World is still usable afterwards.
      final after = world.addSphere(radius: 0.5);
      expect(world.getBodyColliders(after), hasLength(1));
      world.step();
    });
  });

  group('vehicle wheel-index validation', () {
    test('out-of-range indices throw ArgumentError on every wheel API', () {
      final chassis = world.addBox(hx: 1, hy: 0.25, hz: 2);
      final vehicle = VehicleController.create(world, chassis);
      addTearDown(vehicle.dispose);
      expect(vehicle.addWheel(Vector3(0.9, -0.25, 1.4)), 0);
      expect(vehicle.addWheel(Vector3(-0.9, -0.25, 1.4)), 1);
      expect(vehicle.wheelCount, 2);

      for (final bad in [-1, 2, 100]) {
        expect(() => vehicle.setSteering(bad, 0.1), throwsArgumentError);
        expect(() => vehicle.setEngineForce(bad, 10), throwsArgumentError);
        expect(() => vehicle.setBrake(bad, 10), throwsArgumentError);
        expect(() => vehicle.wheelState(bad), throwsArgumentError);
        expect(() => vehicle.wheelCenter(bad), throwsArgumentError);
        expect(() => vehicle.wheelIsInContact(bad), throwsArgumentError);
      }

      // Valid indices still work.
      vehicle.setSteering(0, 0.1);
      vehicle.setEngineForce(1, 10);
      vehicle.setBrake(1, 10);
      expect(vehicle.wheelState(0).steering, closeTo(0.1, 1e-6));
      expect(vehicle.wheelCenter(1), isA<Vector3>());
      expect(vehicle.wheelIsInContact(0), isA<bool>());
    });
  });

  group('joint axis is snapshotted', () {
    test('mutating the caller vector after creation does not move the axis', () {
      final a = world.addBox(hx: 0.5, hy: 0.5, hz: 0.5);
      final b = world.addSphere(radius: 0.5);

      final revoluteAxis = Vector3(0, 1, 0);
      final revolute = world.addRevoluteJoint(a, b, revoluteAxis, Vector3.zero(), Vector3.zero());
      revoluteAxis.setValues(1, 0, 0);
      expect(revolute.axis, Vector3(0, 1, 0));
      expect(identical(revolute.axis, revoluteAxis), isFalse);

      final prismaticAxis = Vector3(1, 0, 0);
      final prismatic = world.addPrismaticJoint(a, b, prismaticAxis, Vector3.zero(), Vector3.zero());
      prismaticAxis.setValues(0, 0, 1);
      expect(prismatic.axis, Vector3(1, 0, 0));

      final worldAxis = Vector3(0, 0, 1);
      final toWorld = world.addRevoluteJointToWorld(a, worldAxis, Vector3.zero(), Vector3.zero());
      worldAxis.setValues(1, 1, 1);
      expect(toWorld.axis, Vector3(0, 0, 1));
    });
  });
}
