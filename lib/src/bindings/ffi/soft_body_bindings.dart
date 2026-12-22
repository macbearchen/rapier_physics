part of 'rapier_bindings_impl.dart';

typedef _SoftBodyCreateCuboidC =
    Uint32 Function(
      Pointer<Void>,
      Float,
      Float,
      Float,
      Float,
      Float,
      Float,
      Uint32,
      Uint32,
      Uint32,
    );
typedef _SoftBodyCreateCuboidDart =
    int Function(
      Pointer<Void>,
      double,
      double,
      double,
      double,
      double,
      double,
      int,
      int,
      int,
    );

typedef _SoftBodyCreateSphereC =
    Uint32 Function(Pointer<Void>, Float, Float, Float, Float, Uint32);
typedef _SoftBodyCreateSphereDart =
    int Function(Pointer<Void>, double, double, double, double, int);

typedef _SoftBodyCreateClothC =
    Uint32 Function(
      Pointer<Void>,
      Float,
      Float,
      Float,
      Float,
      Float,
      Float,
      Float,
      Float,
      Float,
      Uint32,
      Uint32,
    );
typedef _SoftBodyCreateClothDart =
    int Function(
      Pointer<Void>,
      double,
      double,
      double,
      double,
      double,
      double,
      double,
      double,
      double,
      int,
      int,
    );

typedef _SoftBodyRemoveC = Void Function(Pointer<Void>, Uint32);
typedef _SoftBodyRemoveDart = void Function(Pointer<Void>, int);

typedef _SoftBodyNumC = Uint32 Function(Pointer<Void>, Uint32);
typedef _SoftBodyNumDart = int Function(Pointer<Void>, int);

typedef _SoftBodyGetPositionsC =
    Uint32 Function(Pointer<Void>, Uint32, Pointer<Float>, Uint32);
typedef _SoftBodyGetPositionsDart =
    int Function(Pointer<Void>, int, Pointer<Float>, int);

typedef _SoftBodySetParticleVecC =
    Void Function(Pointer<Void>, Uint32, Uint32, Float, Float, Float);
typedef _SoftBodySetParticleVecDart =
    void Function(Pointer<Void>, int, int, double, double, double);

typedef _SoftBodyGetTrianglesC =
    Uint32 Function(Pointer<Void>, Uint32, Pointer<Uint32>, Uint32);
typedef _SoftBodyGetTrianglesDart =
    int Function(Pointer<Void>, int, Pointer<Uint32>, int);

mixin SoftBodyBindings on FfiBindingsBase implements RapierBindings {
  late _SoftBodyCreateCuboidDart _softBodyCreateCuboid;
  late _SoftBodyCreateSphereDart _softBodyCreateSphere;
  late _SoftBodyCreateClothDart _softBodyCreateCloth;
  late _SoftBodyRemoveDart _softBodyRemove;
  late _SoftBodyNumDart _softBodyNumParticles;
  late _SoftBodyGetPositionsDart _softBodyGetParticlePositions;
  late _SoftBodySetParticleVecDart _softBodySetParticlePosition;
  late _SoftBodySetParticleVecDart _softBodySetParticleVelocity;
  late _SoftBodySetParticleVecDart _softBodySetParticleKinematicTarget;
  late _SoftBodyNumDart _softBodyNumBoundaryTriangles;
  late _SoftBodyGetTrianglesDart _softBodyGetBoundaryTriangles;

  void initSoftBodyBindings() {
    _softBodyCreateCuboid = dylib
        .lookupFunction<_SoftBodyCreateCuboidC, _SoftBodyCreateCuboidDart>(
          'rapier_soft_body_create_cuboid',
        );
    _softBodyCreateSphere = dylib
        .lookupFunction<_SoftBodyCreateSphereC, _SoftBodyCreateSphereDart>(
          'rapier_soft_body_create_sphere',
        );
    _softBodyCreateCloth = dylib
        .lookupFunction<_SoftBodyCreateClothC, _SoftBodyCreateClothDart>(
          'rapier_soft_body_create_cloth',
        );
    _softBodyRemove = dylib.lookupFunction<_SoftBodyRemoveC, _SoftBodyRemoveDart>(
      'rapier_soft_body_remove',
    );
    _softBodyNumParticles = dylib.lookupFunction<_SoftBodyNumC, _SoftBodyNumDart>(
      'rapier_soft_body_num_particles',
    );
    _softBodyGetParticlePositions = dylib
        .lookupFunction<_SoftBodyGetPositionsC, _SoftBodyGetPositionsDart>(
          'rapier_soft_body_get_particle_positions',
        );
    _softBodySetParticlePosition = dylib
        .lookupFunction<_SoftBodySetParticleVecC, _SoftBodySetParticleVecDart>(
          'rapier_soft_body_set_particle_position',
        );
    _softBodySetParticleVelocity = dylib
        .lookupFunction<_SoftBodySetParticleVecC, _SoftBodySetParticleVecDart>(
          'rapier_soft_body_set_particle_velocity',
        );
    _softBodySetParticleKinematicTarget = dylib
        .lookupFunction<_SoftBodySetParticleVecC, _SoftBodySetParticleVecDart>(
          'rapier_soft_body_set_particle_kinematic_target',
        );
    _softBodyNumBoundaryTriangles = dylib
        .lookupFunction<_SoftBodyNumC, _SoftBodyNumDart>(
          'rapier_soft_body_num_boundary_triangles',
        );
    _softBodyGetBoundaryTriangles = dylib
        .lookupFunction<_SoftBodyGetTrianglesC, _SoftBodyGetTrianglesDart>(
          'rapier_soft_body_get_boundary_triangles',
        );
  }

  @override
  int softBodyCreateCuboid(
    int world,
    double cx,
    double cy,
    double cz,
    double hx,
    double hy,
    double hz,
    int nx,
    int ny,
    int nz,
  ) => _softBodyCreateCuboid(Pointer<Void>.fromAddress(world), cx, cy, cz, hx, hy, hz, nx, ny, nz);

  @override
  int softBodyCreateSphere(
    int world,
    double cx,
    double cy,
    double cz,
    double radius,
    int subdivisions,
  ) => _softBodyCreateSphere(Pointer<Void>.fromAddress(world), cx, cy, cz, radius, subdivisions);

  @override
  int softBodyCreateCloth(
    int world,
    double ox,
    double oy,
    double oz,
    double dux,
    double duy,
    double duz,
    double dvx,
    double dvy,
    double dvz,
    int nu,
    int nv,
  ) => _softBodyCreateCloth(Pointer<Void>.fromAddress(world), ox, oy, oz, dux, duy, duz, dvx, dvy, dvz, nu, nv);

  @override
  void softBodyRemove(int world, int handle) => _softBodyRemove(Pointer<Void>.fromAddress(world), handle);

  @override
  int softBodyNumParticles(int world, int handle) =>
      _softBodyNumParticles(Pointer<Void>.fromAddress(world), handle);

  @override
  Float32List softBodyGetParticlePositions(int world, int handle) {
    final count = _softBodyNumParticles(Pointer<Void>.fromAddress(world), handle);
    if (count == 0) return Float32List(0);
    final ptr = calloc<Float>(count * 3);
    try {
      final written = _softBodyGetParticlePositions(Pointer<Void>.fromAddress(world), handle, ptr, count);
      return Float32List.fromList(ptr.asTypedList(written * 3));
    } finally {
      calloc.free(ptr);
    }
  }

  @override
  void softBodySetParticlePosition(
    int world,
    int handle,
    int index,
    double x,
    double y,
    double z,
  ) => _softBodySetParticlePosition(Pointer<Void>.fromAddress(world), handle, index, x, y, z);

  @override
  void softBodySetParticleVelocity(
    int world,
    int handle,
    int index,
    double vx,
    double vy,
    double vz,
  ) => _softBodySetParticleVelocity(Pointer<Void>.fromAddress(world), handle, index, vx, vy, vz);

  @override
  void softBodySetParticleKinematicTarget(
    int world,
    int handle,
    int index,
    double x,
    double y,
    double z,
  ) => _softBodySetParticleKinematicTarget(Pointer<Void>.fromAddress(world), handle, index, x, y, z);

  @override
  int softBodyNumBoundaryTriangles(int world, int handle) =>
      _softBodyNumBoundaryTriangles(Pointer<Void>.fromAddress(world), handle);

  @override
  Uint32List softBodyGetBoundaryTriangles(int world, int handle) {
    final count = _softBodyNumBoundaryTriangles(Pointer<Void>.fromAddress(world), handle);
    if (count == 0) return Uint32List(0);
    final ptr = calloc<Uint32>(count * 3);
    try {
      final written = _softBodyGetBoundaryTriangles(Pointer<Void>.fromAddress(world), handle, ptr, count);
      return Uint32List.fromList(ptr.asTypedList(written * 3));
    } finally {
      calloc.free(ptr);
    }
  }
}
