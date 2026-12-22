import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

// Validation runs before any native call, so these tests need no native
// library and no initialized world: a dummy body handle is enough, and
// the add* helpers must reject before creating (and orphaning) a body.
void main() {
  late RapierWorld world;
  late RigidBody body;

  setUp(() {
    world = RapierWorld();
    body = RigidBody(0, world);
  });

  group('heightfield validation', () {
    test('rejects heights shorter than nrows * ncols', () {
      expect(
        () => world.createHeightfieldCollider(
          body,
          Float32List(3),
          2,
          2,
          Vector3.all(1),
        ),
        throwsArgumentError,
      );
    });

    test('rejects heights longer than nrows * ncols', () {
      expect(
        () => world.createHeightfieldCollider(
          body,
          Float32List(5),
          2,
          2,
          Vector3.all(1),
        ),
        throwsArgumentError,
      );
    });

    test('rejects dimensions below 2', () {
      expect(
        () => world.createHeightfieldCollider(
          body,
          Float32List(2),
          1,
          2,
          Vector3.all(1),
        ),
        throwsArgumentError,
      );
      expect(
        () => world.createHeightfieldCollider(
          body,
          Float32List(0),
          -2,
          -2,
          Vector3.all(1),
        ),
        throwsArgumentError,
      );
    });

    test('addHeightfield rejects before creating a body', () {
      expect(
        () => world.addHeightfield(
          heights: Float32List(3),
          nrows: 2,
          ncols: 2,
          scale: Vector3.all(1),
        ),
        throwsArgumentError,
      );
    });
  });

  group('convex hull validation', () {
    test('rejects points length not a multiple of 3', () {
      expect(
        () => world.createConvexHullCollider(body, Float32List(13)),
        throwsArgumentError,
      );
    });

    test('rejects fewer than 4 points', () {
      expect(
        () => world.createConvexHullCollider(body, Float32List(9)),
        throwsArgumentError,
      );
      expect(
        () => world.createConvexHullCollider(body, Float32List(0)),
        throwsArgumentError,
      );
    });

    test('addConvexHull rejects before creating a body', () {
      expect(
        () => world.addConvexHull(points: Float32List(9)),
        throwsArgumentError,
      );
    });

    test('createCollider rejects an invalid convex desc', () {
      expect(
        () =>
            world.createCollider(body, ColliderDesc.convexHull(Float32List(9))),
        throwsArgumentError,
      );
    });
  });

  group('convex mesh validation', () {
    final tetraPoints = Float32List.fromList([
      0, 0, 0, //
      1, 0, 0,
      0, 1, 0,
      0, 0, 1,
    ]);

    test('rejects indices length not a multiple of 3', () {
      expect(
        () => world.createConvexMeshCollider(
          body,
          tetraPoints,
          Uint32List.fromList([0, 1]),
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty indices', () {
      expect(
        () => world.createConvexMeshCollider(body, tetraPoints, Uint32List(0)),
        throwsArgumentError,
      );
    });

    test('rejects out-of-range indices', () {
      expect(
        () => world.createConvexMeshCollider(
          body,
          tetraPoints,
          Uint32List.fromList([0, 1, 4]),
        ),
        throwsArgumentError,
      );
    });

    test('addConvexMesh rejects before creating a body', () {
      expect(
        () => world.addConvexMesh(
          points: tetraPoints,
          indices: Uint32List.fromList([0, 1, 4]),
        ),
        throwsArgumentError,
      );
    });
  });
}
