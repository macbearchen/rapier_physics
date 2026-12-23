import 'dart:typed_data';
import 'package:vector_math/vector_math.dart';
import '../rigid_body_desc.dart';
import '../collider_desc.dart';
import 'rapier_bindings.dart';

class RapierBindingsImpl extends RapierBindings {
  // ==========================================
  // Initialization & Version
  // ==========================================

  @override
  Future<void> init() async {}

  @override
  String getVersion() => throw UnsupportedError('Stub');

  // ==========================================
  // World
  // ==========================================

  @override
  int createWorld() => throw UnsupportedError('Stub');

  @override
  void setGravity(int world, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void destroyWorld(int world) => throw UnsupportedError('Stub');

  @override
  void stepWorld(int world) => throw UnsupportedError('Stub');

  @override
  double getTimestep(int world) => throw UnsupportedError('Stub');

  @override
  void setTimestep(int world, double dt) => throw UnsupportedError('Stub');

  // ==========================================
  // Rigid Body
  // ==========================================

  @override
  int createRigidBody(int world, RigidBodyDesc desc) => throw UnsupportedError('Stub');

  @override
  void removeRigidBody(int world, int handle) => throw UnsupportedError('Stub');

  @override
  Vector3 getBodyPosition(int world, int body) => throw UnsupportedError('Stub');

  @override
  Quaternion getBodyRotation(int world, int body) => throw UnsupportedError('Stub');

  @override
  void setBodyPosition(int world, int body, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void setBodyRotation(int world, int body, double x, double y, double z, double w) => throw UnsupportedError('Stub');

  @override
  void setBodyLinearDamping(int world, int handle, double damping) => throw UnsupportedError('Stub');

  @override
  void setBodyAngularDamping(int world, int handle, double damping) => throw UnsupportedError('Stub');

  @override
  void setBodyCCD(int world, int body, bool enabled) => throw UnsupportedError('Stub');

  @override
  void setBodyCanSleep(int world, int body, bool canSleep) => throw UnsupportedError('Stub');

  @override
  void wakeBody(int world, int body) => throw UnsupportedError('Stub');

  @override
  void addForce(int world, int handle, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void addTorque(int world, int handle, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void applyImpulse(int world, int handle, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void applyTorqueImpulse(int world, int handle, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void addForceAtPoint(int world, int handle, double fx, double fy, double fz, double px, double py, double pz) =>
      throw UnsupportedError('Stub');

  @override
  void applyImpulseAtPoint(int world, int handle, double ix, double iy, double iz, double px, double py, double pz) =>
      throw UnsupportedError('Stub');

  @override
  void setBodyLinearVelocity(int world, int handle, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void setBodyAngularVelocity(int world, int handle, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  Vector3 getBodyLinearVelocity(int world, int handle) => throw UnsupportedError('Stub');

  @override
  Vector3 getBodyAngularVelocity(int world, int handle) => throw UnsupportedError('Stub');

  @override
  double getBodyMass(int world, int handle) => throw UnsupportedError('Stub');

  @override
  bool isBodySleeping(int world, int handle) => throw UnsupportedError('Stub');

  @override
  void setBodyNextKinematicTranslation(int world, int handle, double x, double y, double z) =>
      throw UnsupportedError('Stub');

  @override
  void setBodyNextKinematicRotation(int world, int handle, double x, double y, double z, double w) =>
      throw UnsupportedError('Stub');

  // ==========================================
  // Collider
  // ==========================================

  @override
  int createCollider(int world, int body, ColliderDesc desc) => throw UnsupportedError('Stub');

  @override
  int createHeightfieldCollider(
    int world,
    int body,
    Float32List heights,
    int nrows,
    int ncols,
    double sx,
    double sy,
    double sz,
  ) => throw UnsupportedError('Stub');

  @override
  int createConvexHullCollider(
    int world,
    int body,
    Float32List points, {
    ColliderDesc? desc,
  }) => throw UnsupportedError('Stub');

  @override
  int createConvexMeshCollider(
    int world,
    int body,
    Float32List points,
    Uint32List indices, {
    ColliderDesc? desc,
  }) => throw UnsupportedError('Stub');

  @override
  void removeCollider(int world, int handle) => throw UnsupportedError('Stub');

  @override
  Vector3 getColliderPosition(int world, int handle) => throw UnsupportedError('Stub');

  @override
  Quaternion getColliderRotation(int world, int handle) => throw UnsupportedError('Stub');

  @override
  double getColliderFriction(int world, int handle) => throw UnsupportedError('Stub');

  @override
  double getColliderRestitution(int world, int handle) => throw UnsupportedError('Stub');

  @override
  double getColliderDensity(int world, int handle) => throw UnsupportedError('Stub');

  @override
  void setColliderFriction(int world, int handle, double friction) => throw UnsupportedError('Stub');

  @override
  void setColliderRestitution(int world, int handle, double restitution) => throw UnsupportedError('Stub');

  @override
  void setColliderDensity(int world, int handle, double density) => throw UnsupportedError('Stub');

  @override
  void setColliderPosition(int world, int handle, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void setColliderRotation(int world, int handle, double x, double y, double z, double w) =>
      throw UnsupportedError('Stub');

  // ==========================================
  // Joint
  // ==========================================

  @override
  int createFixedJoint(
    int world,
    int body1,
    int body2,
    double a1x,
    double a1y,
    double a1z,
    double r1x,
    double r1y,
    double r1z,
    double r1w,
    double a2x,
    double a2y,
    double a2z,
    double r2x,
    double r2y,
    double r2z,
    double r2w,
  ) => throw UnsupportedError('Stub');

  @override
  int createSphericalJoint(
    int world,
    int body1,
    int body2,
    double a1x,
    double a1y,
    double a1z,
    double a2x,
    double a2y,
    double a2z,
  ) => throw UnsupportedError('Stub');

  @override
  int createRevoluteJoint(
    int world,
    int body1,
    int body2,
    double vx,
    double vy,
    double vz,
    double a1x,
    double a1y,
    double a1z,
    double a2x,
    double a2y,
    double a2z,
  ) => throw UnsupportedError('Stub');

  @override
  int createPrismaticJoint(
    int world,
    int body1,
    int body2,
    double vx,
    double vy,
    double vz,
    double a1x,
    double a1y,
    double a1z,
    double a2x,
    double a2y,
    double a2z,
  ) => throw UnsupportedError('Stub');

  @override
  int createGenericJoint(
    int world,
    int body1,
    int body2,
    double a1x,
    double a1y,
    double a1z,
    double a2x,
    double a2y,
    double a2z,
  ) => throw UnsupportedError('Stub');

  @override
  int createRopeJoint(
    int world,
    int body1,
    int body2,
    double a1x,
    double a1y,
    double a1z,
    double a2x,
    double a2y,
    double a2z,
    double maxDist,
  ) => throw UnsupportedError('Stub');

  @override
  void removeJoint(int world, int handle) => throw UnsupportedError('Stub');

  @override
  void lockJointAxis(int world, int joint, int axis, bool locked) => throw UnsupportedError('Stub');

  @override
  void setJointLimits(int world, int joint, int axis, double min, double max) => throw UnsupportedError('Stub');

  @override
  void configureJointMotor(
    int world,
    int joint,
    int axis,
    double targetPos,
    double targetVel,
    double stiffness,
    double damping,
  ) => throw UnsupportedError('Stub');

  @override
  void configureRevoluteJointMotor(
    int world,
    int joint,
    double targetPos,
    double targetVel,
    double stiffness,
    double damping,
  ) => throw UnsupportedError('Stub');

  @override
  void configurePrismaticJointMotor(
    int world,
    int joint,
    double targetPos,
    double targetVel,
    double stiffness,
    double damping,
  ) => throw UnsupportedError('Stub');

  // ==========================================
  // Kinematic Character Controller
  // ==========================================

  @override
  int createCharacterController(double offset) => throw UnsupportedError('Stub');

  @override
  void destroyCharacterController(int ctrl) => throw UnsupportedError('Stub');

  @override
  void setCharacterControllerUp(int ctrl, double x, double y, double z) => throw UnsupportedError('Stub');

  @override
  void setCharacterControllerMaxSlope(int ctrl, double angleRadians) => throw UnsupportedError('Stub');

  @override
  void setCharacterControllerMinSlope(int ctrl, double angleRadians) => throw UnsupportedError('Stub');

  @override
  void setCharacterControllerSnapToGround(int ctrl, double distance, bool enabled) => throw UnsupportedError('Stub');

  @override
  void setCharacterControllerAutoStep(int ctrl, double maxHeight, double minWidth, bool includeDynamicBodies) =>
      throw UnsupportedError('Stub');

  @override
  Vector3 moveCharacter(int world, int ctrl, int colliderHandle, double dx, double dy, double dz, double dt) =>
      throw UnsupportedError('Stub');

  @override
  bool isCharacterGrounded(int ctrl) => throw UnsupportedError('Stub');

  @override
  bool isCharacterOnWall(int ctrl) => throw UnsupportedError('Stub');

  @override
  bool isCharacterOnCeiling(int ctrl) => throw UnsupportedError('Stub');

  // ==========================================
  // Dynamic Ray-Cast Vehicle Controller
  // ==========================================

  @override
  int createVehicle(int chassisHandle, int upAxis, int forwardAxis) => throw UnsupportedError('Stub');

  @override
  void destroyVehicle(int vehicle) => throw UnsupportedError('Stub');

  @override
  int addVehicleWheel(
    int vehicle, {
    required double connectionX,
    required double connectionY,
    required double connectionZ,
    required double directionX,
    required double directionY,
    required double directionZ,
    required double axleX,
    required double axleY,
    required double axleZ,
    required double suspensionRestLength,
    required double radius,
    double suspensionStiffness = 0,
    double suspensionCompression = 0,
    double suspensionDamping = 0,
    double maxSuspensionTravel = 0,
    double frictionSlip = 0,
    double maxSuspensionForce = 0,
  }) =>
      throw UnsupportedError('Stub');

  @override
  int vehicleWheelCount(int vehicle) => throw UnsupportedError('Stub');

  @override
  void setVehicleSteering(int vehicle, int wheelIndex, double steering) => throw UnsupportedError('Stub');

  @override
  void setVehicleEngineForce(int vehicle, int wheelIndex, double force) => throw UnsupportedError('Stub');

  @override
  void setVehicleBrake(int vehicle, int wheelIndex, double brake) => throw UnsupportedError('Stub');

  @override
  void updateVehicle(int world, int vehicle, double dt) => throw UnsupportedError('Stub');

  @override
  double vehicleWheelRotation(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  @override
  double vehicleWheelSteering(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  @override
  double vehicleWheelSuspensionLength(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  @override
  bool vehicleWheelIsInContact(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  @override
  Vector3 vehicleWheelCenter(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  @override
  Vector3 vehicleWheelContactPoint(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  @override
  Vector3 vehicleWheelContactNormal(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  @override
  double vehicleCurrentSpeed(int vehicle) => throw UnsupportedError('Stub');

  @override
  int vehicleWheelGroundObject(int vehicle, int wheelIndex) => throw UnsupportedError('Stub');

  // ==========================================
  // Scene Queries (QueryPipeline)
  // ==========================================

  @override
  RayHitData? castRay(
    int world,
    double ox,
    double oy,
    double oz,
    double dx,
    double dy,
    double dz,
    double maxToi,
    bool solid,
    int excludeCollider,
    int excludeRigidBody,
  ) => throw UnsupportedError('Stub');

  @override
  RayHitData? castRayAndGetNormal(
    int world,
    double ox,
    double oy,
    double oz,
    double dx,
    double dy,
    double dz,
    double maxToi,
    bool solid,
    int excludeCollider,
    int excludeRigidBody,
  ) => throw UnsupportedError('Stub');

  @override
  ShapeHitData? castShape(
    int world,
    double px,
    double py,
    double pz,
    double rx,
    double ry,
    double rz,
    double rw,
    double vx,
    double vy,
    double vz,
    ColliderDesc desc,
    double maxToi,
    bool stopAtPenetration,
    int excludeCollider,
    int excludeRigidBody,
  ) => throw UnsupportedError('Stub');

  @override
  PointProjectionData? projectPoint(
    int world,
    double px,
    double py,
    double pz,
    bool solid,
    int excludeCollider,
    int excludeRigidBody,
  ) => throw UnsupportedError('Stub');

  @override
  List<int> intersectionsWithPoint(
    int world,
    double px,
    double py,
    double pz,
    int excludeCollider,
    int excludeRigidBody,
  ) => throw UnsupportedError('Stub');

  @override
  int intersectionWithShape(
    int world,
    double px,
    double py,
    double pz,
    double rx,
    double ry,
    double rz,
    double rw,
    ColliderDesc desc,
    int excludeCollider,
    int excludeRigidBody,
  ) => throw UnsupportedError('Stub');

  // SoftBody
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
  ) => throw UnsupportedError('Stub');

  @override
  int softBodyCreateSphere(
    int world,
    double cx,
    double cy,
    double cz,
    double radius,
    int subdivisions,
  ) => throw UnsupportedError('Stub');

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
  ) => throw UnsupportedError('Stub');

  @override
  void softBodyRemove(int world, int handle) => throw UnsupportedError('Stub');

  @override
  int softBodyNumParticles(int world, int handle) => throw UnsupportedError('Stub');

  @override
  Float32List softBodyGetParticlePositions(int world, int handle) => throw UnsupportedError('Stub');

  @override
  void softBodySetParticlePosition(int world, int handle, int index, double x, double y, double z) =>
      throw UnsupportedError('Stub');

  @override
  void softBodySetParticleVelocity(int world, int handle, int index, double vx, double vy, double vz) =>
      throw UnsupportedError('Stub');

  @override
  void softBodySetParticleKinematicTarget(
    int world,
    int handle,
    int index,
    double x,
    double y,
    double z,
  ) => throw UnsupportedError('Stub');

  @override
  int softBodyNumBoundaryTriangles(int world, int handle) => throw UnsupportedError('Stub');

  @override
  Uint32List softBodyGetBoundaryTriangles(int world, int handle) => throw UnsupportedError('Stub');
}

