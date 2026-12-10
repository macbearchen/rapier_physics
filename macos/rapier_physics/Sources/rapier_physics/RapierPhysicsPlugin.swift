import Cocoa
import FlutterMacOS

// Native function declarations using @_silgen_name to ensure they are visible to the linker
@_silgen_name("rapier_version") @discardableResult func rapier_version() -> UnsafePointer<Int8>?

// --- World ---
@_silgen_name("rapier_world_create") @discardableResult func rapier_world_create() -> UnsafeMutableRawPointer?
@_silgen_name("rapier_world_set_gravity") func rapier_world_set_gravity(_ world: UnsafeMutableRawPointer?, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_world_destroy") func rapier_world_destroy(_ world: UnsafeMutableRawPointer?) -> Void
@_silgen_name("rapier_world_step") func rapier_world_step(_ world: UnsafeMutableRawPointer?) -> Void
@_silgen_name("rapier_world_get_timestep") @discardableResult func rapier_world_get_timestep(_ world: UnsafeMutableRawPointer?) -> Float
@_silgen_name("rapier_world_set_timestep") func rapier_world_set_timestep(_ world: UnsafeMutableRawPointer?, _ dt: Float) -> Void

// --- RigidBody ---
@_silgen_name("rapier_rigid_body_create") @discardableResult func rapier_rigid_body_create(_ world: UnsafeMutableRawPointer?, _ x: Float, _ y: Float, _ z: Float, _ type: UInt8) -> UInt32
@_silgen_name("rapier_rigid_body_remove") func rapier_rigid_body_remove(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Void

@_silgen_name("rapier_rigid_body_set_position") func rapier_rigid_body_set_position(_ world: UnsafeMutableRawPointer?, _ body: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_rigid_body_set_rotation") func rapier_rigid_body_set_rotation(_ world: UnsafeMutableRawPointer?, _ body: UInt32, _ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Void
@_silgen_name("rapier_rigid_body_wake") func rapier_rigid_body_wake(_ world: UnsafeMutableRawPointer?, _ body: UInt32) -> Void
@_silgen_name("rapier_rigid_body_set_ccd") func rapier_rigid_body_set_ccd(_ world: UnsafeMutableRawPointer?, _ body: UInt32, _ enabled: Bool) -> Void
@_silgen_name("rapier_rigid_body_set_linear_damping") func rapier_rigid_body_set_linear_damping(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ damping: Float) -> Void
@_silgen_name("rapier_rigid_body_set_angular_damping") func rapier_rigid_body_set_angular_damping(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ damping: Float) -> Void

@_silgen_name("rapier_rigid_body_add_force") func rapier_rigid_body_add_force(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_rigid_body_add_torque") func rapier_rigid_body_add_torque(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_rigid_body_apply_impulse") func rapier_rigid_body_apply_impulse(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_rigid_body_apply_torque_impulse") func rapier_rigid_body_apply_torque_impulse(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_rigid_body_add_force_at_point") func rapier_rigid_body_add_force_at_point(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ fx: Float, _ fy: Float, _ fz: Float, _ px: Float, _ py: Float, _ pz: Float) -> Void
@_silgen_name("rapier_rigid_body_apply_impulse_at_point") func rapier_rigid_body_apply_impulse_at_point(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ ix: Float, _ iy: Float, _ iz: Float, _ px: Float, _ py: Float, _ pz: Float) -> Void
@_silgen_name("rapier_rigid_body_set_linear_velocity") func rapier_rigid_body_set_linear_velocity(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_rigid_body_set_angular_velocity") func rapier_rigid_body_set_angular_velocity(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void

// --- Collider ---
struct ColliderDesc {
    var shape_type: UInt32
    var hx: Float
    var hy: Float
    var hz: Float
    var radius: Float
    var half_height: Float
    var friction: Float
    var restitution: Float
    var density: Float
    var local_position_x: Float
    var local_position_y: Float
    var local_position_z: Float
    var local_rotation_x: Float
    var local_rotation_y: Float
    var local_rotation_z: Float
    var local_rotation_w: Float
    var is_sensor: Bool
}

@_silgen_name("rapier_collider_create") @discardableResult func rapier_collider_create(_ world: UnsafeMutableRawPointer?, _ body: UInt32, _ desc: UnsafePointer<ColliderDesc>?) -> UInt32
@_silgen_name("rapier_collider_create_heightfield") @discardableResult func rapier_collider_create_heightfield(_ world: UnsafeMutableRawPointer?, _ body: UInt32, _ heights: UnsafePointer<Float>?, _ nrows: Int, _ ncols: Int, _ sx: Float, _ sy: Float, _ sz: Float) -> UInt32
@_silgen_name("rapier_collider_create_convex_hull") @discardableResult func rapier_collider_create_convex_hull(_ world: UnsafeMutableRawPointer?, _ body: UInt32, _ points: UnsafePointer<Float>?, _ numPoints: Int, _ desc: UnsafePointer<ColliderDesc>?) -> UInt32
@_silgen_name("rapier_collider_create_convex_mesh") @discardableResult func rapier_collider_create_convex_mesh(_ world: UnsafeMutableRawPointer?, _ body: UInt32, _ points: UnsafePointer<Float>?, _ numPoints: Int, _ indices: UnsafePointer<UInt32>?, _ numIndices: Int, _ desc: UnsafePointer<ColliderDesc>?) -> UInt32
@_silgen_name("rapier_collider_remove") func rapier_collider_remove(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Void

@_silgen_name("rapier_collider_get_friction") @discardableResult func rapier_collider_get_friction(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Float
@_silgen_name("rapier_collider_get_restitution") @discardableResult func rapier_collider_get_restitution(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Float
@_silgen_name("rapier_collider_get_density") @discardableResult func rapier_collider_get_density(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Float

@_silgen_name("rapier_collider_set_friction") func rapier_collider_set_friction(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ friction: Float) -> Void
@_silgen_name("rapier_collider_set_restitution") func rapier_collider_set_restitution(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ restitution: Float) -> Void
@_silgen_name("rapier_collider_set_density") func rapier_collider_set_density(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ density: Float) -> Void
@_silgen_name("rapier_collider_set_position") func rapier_collider_set_position(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_collider_set_rotation") func rapier_collider_set_rotation(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ x: Float, _ y: Float, _ z: Float, _ w: Float) -> Void

// --- Joint ---
@_silgen_name("rapier_joint_create_fixed") @discardableResult func rapier_joint_create_fixed(_ world: UnsafeMutableRawPointer?, _ b1: UInt32, _ b2: UInt32, _ a1x: Float, _ a1y: Float, _ a1z: Float, _ r1x: Float, _ r1y: Float, _ r1z: Float, _ r1w: Float, _ a2x: Float, _ a2y: Float, _ a2z: Float, _ r2x: Float, _ r2y: Float, _ r2z: Float, _ r2w: Float) -> UInt32
@_silgen_name("rapier_joint_create_spherical") @discardableResult func rapier_joint_create_spherical(_ world: UnsafeMutableRawPointer?, _ b1: UInt32, _ b2: UInt32, _ a1x: Float, _ a1y: Float, _ a1z: Float, _ a2x: Float, _ a2y: Float, _ a2z: Float) -> UInt32
@_silgen_name("rapier_joint_create_revolute") @discardableResult func rapier_joint_create_revolute(_ world: UnsafeMutableRawPointer?, _ b1: UInt32, _ b2: UInt32, _ vx: Float, _ vy: Float, _ vz: Float, _ a1x: Float, _ a1y: Float, _ a1z: Float, _ a2x: Float, _ a2y: Float, _ a2z: Float) -> UInt32
@_silgen_name("rapier_joint_create_prismatic") @discardableResult func rapier_joint_create_prismatic(_ world: UnsafeMutableRawPointer?, _ b1: UInt32, _ b2: UInt32, _ vx: Float, _ vy: Float, _ vz: Float, _ a1x: Float, _ a1y: Float, _ a1z: Float, _ a2x: Float, _ a2y: Float, _ a2z: Float) -> UInt32
@_silgen_name("rapier_joint_create_generic") @discardableResult func rapier_joint_create_generic(_ world: UnsafeMutableRawPointer?, _ b1: UInt32, _ b2: UInt32, _ a1x: Float, _ a1y: Float, _ a1z: Float, _ a2x: Float, _ a2y: Float, _ a2z: Float) -> UInt32
@_silgen_name("rapier_joint_create_rope") @discardableResult func rapier_joint_create_rope(_ world: UnsafeMutableRawPointer?, _ b1: UInt32, _ b2: UInt32, _ a1x: Float, _ a1y: Float, _ a1z: Float, _ a2x: Float, _ a2y: Float, _ a2z: Float, _ max_dist: Float) -> UInt32
@_silgen_name("rapier_joint_remove") func rapier_joint_remove(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Void

@_silgen_name("rapier_joint_lock_axis") func rapier_joint_lock_axis(_ world: UnsafeMutableRawPointer?, _ joint: UInt32, _ axis: UInt8, _ locked: Bool) -> Void
@_silgen_name("rapier_joint_set_limits") func rapier_joint_set_limits(_ world: UnsafeMutableRawPointer?, _ joint: UInt32, _ axis: UInt8, _ min: Float, _ max: Float) -> Void
@_silgen_name("rapier_joint_configure_motor") func rapier_joint_configure_motor(_ world: UnsafeMutableRawPointer?, _ joint: UInt32, _ axis: UInt8, _ targetPos: Float, _ targetVel: Float, _ stiffness: Float, _ damping: Float) -> Void
@_silgen_name("rapier_joint_configure_revolute_motor") func rapier_joint_configure_revolute_motor(_ world: UnsafeMutableRawPointer?, _ joint: UInt32, _ targetPos: Float, _ targetVel: Float, _ stiffness: Float, _ damping: Float) -> Void
@_silgen_name("rapier_joint_configure_prismatic_motor") func rapier_joint_configure_prismatic_motor(_ world: UnsafeMutableRawPointer?, _ joint: UInt32, _ targetPos: Float, _ targetVel: Float, _ stiffness: Float, _ damping: Float) -> Void
// --- Character Controller ---
struct Vec3 {
    var x: Float
    var y: Float
    var z: Float
}

struct Quat {
    var x: Float
    var y: Float
    var z: Float
    var w: Float
}

@_silgen_name("rapier_rigid_body_get_position") @discardableResult func rapier_rigid_body_get_position(_ world: UnsafeMutableRawPointer?, _ body: UInt32) -> Vec3
@_silgen_name("rapier_rigid_body_get_rotation") @discardableResult func rapier_rigid_body_get_rotation(_ world: UnsafeMutableRawPointer?, _ body: UInt32) -> Quat
@_silgen_name("rapier_collider_get_position") @discardableResult func rapier_collider_get_position(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Vec3
@_silgen_name("rapier_collider_get_rotation") @discardableResult func rapier_collider_get_rotation(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Quat

@_silgen_name("rapier_character_controller_create") @discardableResult func rapier_character_controller_create(_ offset: Float) -> UnsafeMutableRawPointer?
@_silgen_name("rapier_character_controller_destroy") func rapier_character_controller_destroy(_ ctrl: UnsafeMutableRawPointer?) -> Void
@_silgen_name("rapier_character_controller_set_up") func rapier_character_controller_set_up(_ ctrl: UnsafeMutableRawPointer?, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_character_controller_set_max_slope") func rapier_character_controller_set_max_slope(_ ctrl: UnsafeMutableRawPointer?, _ angle_radians: Float) -> Void
@_silgen_name("rapier_character_controller_set_min_slope") func rapier_character_controller_set_min_slope(_ ctrl: UnsafeMutableRawPointer?, _ angle_radians: Float) -> Void
@_silgen_name("rapier_character_controller_set_snap_to_ground") func rapier_character_controller_set_snap_to_ground(_ ctrl: UnsafeMutableRawPointer?, _ distance: Float, _ enabled: Bool) -> Void
@_silgen_name("rapier_character_controller_set_autostep") func rapier_character_controller_set_autostep(_ ctrl: UnsafeMutableRawPointer?, _ max_height: Float, _ min_width: Float, _ include_dynamic_bodies: Bool) -> Void
@_silgen_name("rapier_character_controller_move") @discardableResult func rapier_character_controller_move(_ world: UnsafeMutableRawPointer?, _ ctrl: UnsafeMutableRawPointer?, _ collider_handle: UInt32, _ dx: Float, _ dy: Float, _ dz: Float, _ dt: Float) -> Vec3
@_silgen_name("rapier_character_controller_is_grounded") @discardableResult func rapier_character_controller_is_grounded(_ ctrl: UnsafeMutableRawPointer?) -> Bool
@_silgen_name("rapier_character_controller_is_on_wall") @discardableResult func rapier_character_controller_is_on_wall(_ ctrl: UnsafeMutableRawPointer?) -> Bool
@_silgen_name("rapier_character_controller_is_on_ceiling") @discardableResult func rapier_character_controller_is_on_ceiling(_ ctrl: UnsafeMutableRawPointer?) -> Bool

// --- Vehicle Controller ---
@_silgen_name("rapier_soft_body_create_cuboid") @discardableResult func rapier_soft_body_create_cuboid(_ world: UnsafeMutableRawPointer?, _ cx: Float, _ cy: Float, _ cz: Float, _ hx: Float, _ hy: Float, _ hz: Float, _ nx: UInt32, _ ny: UInt32, _ nz: UInt32) -> UInt32
@_silgen_name("rapier_soft_body_create_sphere") @discardableResult func rapier_soft_body_create_sphere(_ world: UnsafeMutableRawPointer?, _ cx: Float, _ cy: Float, _ cz: Float, _ radius: Float, _ subdivisions: UInt32) -> UInt32
@_silgen_name("rapier_soft_body_create_cloth") @discardableResult func rapier_soft_body_create_cloth(_ world: UnsafeMutableRawPointer?, _ ox: Float, _ oy: Float, _ oz: Float, _ dux: Float, _ duy: Float, _ duz: Float, _ dvx: Float, _ dvy: Float, _ dvz: Float, _ nu: UInt32, _ nv: UInt32) -> UInt32
@_silgen_name("rapier_soft_body_remove") func rapier_soft_body_remove(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> Void
@_silgen_name("rapier_soft_body_num_particles") @discardableResult func rapier_soft_body_num_particles(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> UInt32
@_silgen_name("rapier_soft_body_get_particle_positions") @discardableResult func rapier_soft_body_get_particle_positions(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ outXyz: UnsafeMutablePointer<Float>?, _ maxParticles: UInt32) -> UInt32
@_silgen_name("rapier_soft_body_set_particle_position") func rapier_soft_body_set_particle_position(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ index: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_soft_body_set_particle_velocity") func rapier_soft_body_set_particle_velocity(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ index: UInt32, _ vx: Float, _ vy: Float, _ vz: Float) -> Void
@_silgen_name("rapier_soft_body_set_particle_kinematic_target") func rapier_soft_body_set_particle_kinematic_target(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ index: UInt32, _ x: Float, _ y: Float, _ z: Float) -> Void
@_silgen_name("rapier_soft_body_num_boundary_triangles") @discardableResult func rapier_soft_body_num_boundary_triangles(_ world: UnsafeMutableRawPointer?, _ handle: UInt32) -> UInt32
@_silgen_name("rapier_soft_body_get_boundary_triangles") @discardableResult func rapier_soft_body_get_boundary_triangles(_ world: UnsafeMutableRawPointer?, _ handle: UInt32, _ outIndices: UnsafeMutablePointer<UInt32>?, _ maxTriangles: UInt32) -> UInt32
@_silgen_name("rapier_vehicle_create") @discardableResult func rapier_vehicle_create(_ chassis: UInt32, _ upAxis: UInt32, _ fwdAxis: UInt32) -> UnsafeMutableRawPointer?
@_silgen_name("rapier_vehicle_destroy") func rapier_vehicle_destroy(_ vehicle: UnsafeMutableRawPointer?) -> Void
@_silgen_name("rapier_vehicle_add_wheel") @discardableResult func rapier_vehicle_add_wheel(_ vehicle: UnsafeMutableRawPointer?, _ cx: Float, _ cy: Float, _ cz: Float, _ dx: Float, _ dy: Float, _ dz: Float, _ ax: Float, _ ay: Float, _ az: Float, _ restLen: Float, _ radius: Float, _ stiff: Float, _ comp: Float, _ damp: Float, _ maxTravel: Float, _ friction: Float, _ maxForce: Float) -> UInt32
@_silgen_name("rapier_vehicle_wheel_count") @discardableResult func rapier_vehicle_wheel_count(_ vehicle: UnsafeMutableRawPointer?) -> UInt32
@_silgen_name("rapier_vehicle_set_steering") func rapier_vehicle_set_steering(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32, _ v: Float) -> Void
@_silgen_name("rapier_vehicle_set_engine_force") func rapier_vehicle_set_engine_force(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32, _ v: Float) -> Void
@_silgen_name("rapier_vehicle_set_brake") func rapier_vehicle_set_brake(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32, _ v: Float) -> Void
@_silgen_name("rapier_vehicle_update") func rapier_vehicle_update(_ world: UnsafeMutableRawPointer?, _ vehicle: UnsafeMutableRawPointer?, _ dt: Float) -> Void
@_silgen_name("rapier_vehicle_wheel_rotation") @discardableResult func rapier_vehicle_wheel_rotation(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32) -> Float
@_silgen_name("rapier_vehicle_wheel_steering") @discardableResult func rapier_vehicle_wheel_steering(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32) -> Float
@_silgen_name("rapier_vehicle_wheel_suspension_length") @discardableResult func rapier_vehicle_wheel_suspension_length(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32) -> Float
@_silgen_name("rapier_vehicle_wheel_is_in_contact") @discardableResult func rapier_vehicle_wheel_is_in_contact(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32) -> Bool
@_silgen_name("rapier_vehicle_wheel_center") func rapier_vehicle_wheel_center(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32, _ ox: UnsafeMutablePointer<Float>?, _ oy: UnsafeMutablePointer<Float>?, _ oz: UnsafeMutablePointer<Float>?) -> Void
@_silgen_name("rapier_vehicle_wheel_contact_point") func rapier_vehicle_wheel_contact_point(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32, _ ox: UnsafeMutablePointer<Float>?, _ oy: UnsafeMutablePointer<Float>?, _ oz: UnsafeMutablePointer<Float>?) -> Void
@_silgen_name("rapier_vehicle_wheel_contact_normal") func rapier_vehicle_wheel_contact_normal(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32, _ ox: UnsafeMutablePointer<Float>?, _ oy: UnsafeMutablePointer<Float>?, _ oz: UnsafeMutablePointer<Float>?) -> Void
@_silgen_name("rapier_vehicle_current_speed") @discardableResult func rapier_vehicle_current_speed(_ vehicle: UnsafeMutableRawPointer?) -> Float
@_silgen_name("rapier_vehicle_wheel_ground_object") @discardableResult func rapier_vehicle_wheel_ground_object(_ vehicle: UnsafeMutableRawPointer?, _ wheel: UInt32) -> UInt32

// --- Scene Queries ---
struct RayIntersectionC {
    var collider_handle: UInt32
    var rigid_body_handle: UInt32
    var toi: Float
    var point_x: Float
    var point_y: Float
    var point_z: Float
    var normal_x: Float
    var normal_y: Float
    var normal_z: Float
    var hit: Bool
}

struct ShapeCastHitC {
    var collider_handle: UInt32
    var rigid_body_handle: UInt32
    var toi: Float
    var point_x: Float
    var point_y: Float
    var point_z: Float
    var normal_x: Float
    var normal_y: Float
    var normal_z: Float
    var hit: Bool
}

struct PointProjectionC {
    var collider_handle: UInt32
    var rigid_body_handle: UInt32
    var point_x: Float
    var point_y: Float
    var point_z: Float
    var is_inside: Bool
    var hit: Bool
}

@_silgen_name("rapier_world_cast_ray") @discardableResult func rapier_world_cast_ray(_ world: UnsafeMutableRawPointer?, _ ox: Float, _ oy: Float, _ oz: Float, _ dx: Float, _ dy: Float, _ dz: Float, _ max_toi: Float, _ solid: Bool, _ exclude_collider: UInt32, _ exclude_rigid_body: UInt32) -> RayIntersectionC
@_silgen_name("rapier_world_cast_ray_and_get_normal") @discardableResult func rapier_world_cast_ray_and_get_normal(_ world: UnsafeMutableRawPointer?, _ ox: Float, _ oy: Float, _ oz: Float, _ dx: Float, _ dy: Float, _ dz: Float, _ max_toi: Float, _ solid: Bool, _ exclude_collider: UInt32, _ exclude_rigid_body: UInt32) -> RayIntersectionC
@_silgen_name("rapier_world_cast_shape") @discardableResult func rapier_world_cast_shape(_ world: UnsafeMutableRawPointer?, _ px: Float, _ py: Float, _ pz: Float, _ rx: Float, _ ry: Float, _ rz: Float, _ rw: Float, _ vx: Float, _ vy: Float, _ vz: Float, _ shape_desc: UnsafePointer<ColliderDesc>?, _ max_toi: Float, _ stop_at_penetration: Bool, _ exclude_collider: UInt32, _ exclude_rigid_body: UInt32) -> ShapeCastHitC
@_silgen_name("rapier_world_project_point") @discardableResult func rapier_world_project_point(_ world: UnsafeMutableRawPointer?, _ px: Float, _ py: Float, _ pz: Float, _ solid: Bool, _ exclude_collider: UInt32, _ exclude_rigid_body: UInt32) -> PointProjectionC
@_silgen_name("rapier_world_intersections_with_point") @discardableResult func rapier_world_intersections_with_point(_ world: UnsafeMutableRawPointer?, _ px: Float, _ py: Float, _ pz: Float, _ exclude_collider: UInt32, _ exclude_rigid_body: UInt32, _ out_colliders: UnsafeMutablePointer<UInt32>?, _ max_out_colliders: Int) -> Int
@_silgen_name("rapier_world_intersection_with_shape") @discardableResult func rapier_world_intersection_with_shape(_ world: UnsafeMutableRawPointer?, _ px: Float, _ py: Float, _ pz: Float, _ rx: Float, _ ry: Float, _ rz: Float, _ rw: Float, _ shape_desc: UnsafePointer<ColliderDesc>?, _ exclude_collider: UInt32, _ exclude_rigid_body: UInt32) -> UInt32

public class RapierPhysicsPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "rapier_physics", binaryMessenger: registrar.messenger)
    let instance = RapierPhysicsPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
    
    // Force ALL symbols to be linked and not stripped by the linker in profile/release mode.
    // We use a condition that is false at runtime but opaque to the compiler during optimization
    // to ensure the linker keeps the references without actually executing crashing code.
    if (ProcessInfo.processInfo.environment["FORCE_RAPIER_KEEP_SYMBOLS"] != nil) {
        let dummyWorld: UnsafeMutableRawPointer? = nil
        rapier_version()

        // --- World ---
        rapier_world_create()
        rapier_world_set_gravity(dummyWorld, 0, 0, 0)
        rapier_world_destroy(dummyWorld)
        rapier_world_step(dummyWorld)
        rapier_world_get_timestep(dummyWorld)
        rapier_world_set_timestep(dummyWorld, 0)

        // --- RigidBody ---
        rapier_rigid_body_create(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_get_position(dummyWorld, 0)
        rapier_rigid_body_get_rotation(dummyWorld, 0)
        rapier_rigid_body_set_position(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_set_rotation(dummyWorld, 0, 0, 0, 0, 0)
        rapier_rigid_body_wake(dummyWorld, 0)
        rapier_rigid_body_set_ccd(dummyWorld, 0, false)
        rapier_rigid_body_set_linear_damping(dummyWorld, 0, 0)
        rapier_rigid_body_set_angular_damping(dummyWorld, 0, 0)
        rapier_rigid_body_add_force(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_add_torque(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_apply_impulse(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_apply_torque_impulse(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_add_force_at_point(dummyWorld, 0, 0, 0, 0, 0, 0, 0)
        rapier_rigid_body_apply_impulse_at_point(dummyWorld, 0, 0, 0, 0, 0, 0, 0)
        rapier_rigid_body_set_linear_velocity(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_set_angular_velocity(dummyWorld, 0, 0, 0, 0)
        rapier_rigid_body_remove(dummyWorld, 0)

        // --- Collider ---
        rapier_collider_create(dummyWorld, 0, nil)
        rapier_collider_create_heightfield(dummyWorld, 0, nil, 0, 0, 0, 0, 0)
        rapier_collider_create_convex_hull(dummyWorld, 0, nil, 0, nil)
        rapier_collider_create_convex_mesh(dummyWorld, 0, nil, 0, nil, 0, nil)
        rapier_collider_get_position(dummyWorld, 0)
        rapier_collider_get_rotation(dummyWorld, 0)
        rapier_collider_get_friction(dummyWorld, 0)
        rapier_collider_get_restitution(dummyWorld, 0)
        rapier_collider_get_density(dummyWorld, 0)
        rapier_collider_set_friction(dummyWorld, 0, 0)
        rapier_collider_set_restitution(dummyWorld, 0, 0)
        rapier_collider_set_density(dummyWorld, 0, 0)
        rapier_collider_set_position(dummyWorld, 0, 0, 0, 0)
        rapier_collider_set_rotation(dummyWorld, 0, 0, 0, 0, 0)
        rapier_collider_remove(dummyWorld, 0)

        // --- Joint ---
        rapier_joint_create_fixed(dummyWorld, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        rapier_joint_create_spherical(dummyWorld, 0, 0, 0, 0, 0, 0, 0, 0)
        rapier_joint_create_revolute(dummyWorld, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        rapier_joint_create_prismatic(dummyWorld, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        rapier_joint_create_generic(dummyWorld, 0, 0, 0, 0, 0, 0, 0, 0)
        rapier_joint_create_rope(dummyWorld, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        rapier_joint_lock_axis(dummyWorld, 0, 0, false)
        rapier_joint_set_limits(dummyWorld, 0, 0, 0, 0)
        rapier_joint_configure_motor(dummyWorld, 0, 0, 0, 0, 0, 0)
        rapier_joint_configure_revolute_motor(dummyWorld, 0, 0, 0, 0, 0)
        rapier_joint_configure_prismatic_motor(dummyWorld, 0, 0, 0, 0, 0)
        rapier_joint_remove(dummyWorld, 0)

        // --- Character Controller ---
        let dummyCtrl = rapier_character_controller_create(0)
        rapier_character_controller_set_up(dummyCtrl, 0, 0, 0)
        rapier_character_controller_set_max_slope(dummyCtrl, 0)
        rapier_character_controller_set_min_slope(dummyCtrl, 0)
        rapier_character_controller_set_snap_to_ground(dummyCtrl, 0, false)
        rapier_character_controller_set_autostep(dummyCtrl, 0, 0, false)
        rapier_character_controller_move(dummyWorld, dummyCtrl, 0, 0, 0, 0, 0)
        rapier_character_controller_is_grounded(dummyCtrl)
        rapier_character_controller_is_on_wall(dummyCtrl)
        rapier_character_controller_is_on_ceiling(dummyCtrl)
        rapier_character_controller_destroy(dummyCtrl)
        // --- Scene Queries ---
        rapier_world_cast_ray(dummyWorld, 0, 0, 0, 0, 0, 0, 0, false, 0, 0)
        rapier_world_cast_ray_and_get_normal(dummyWorld, 0, 0, 0, 0, 0, 0, 0, false, 0, 0)
        rapier_world_cast_shape(dummyWorld, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, nil, 0, false, 0, 0)
        rapier_world_project_point(dummyWorld, 0, 0, 0, false, 0, 0)
        rapier_world_intersections_with_point(dummyWorld, 0, 0, 0, 0, 0, nil, 0)
        rapier_world_intersection_with_shape(dummyWorld, 0, 0, 0, 0, 0, 0, 0, nil, 0, 0)

        // --- Vehicle Controller ---
        let dummyVehicle = rapier_vehicle_create(0, 1, 2)
        rapier_vehicle_add_wheel(dummyVehicle, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        rapier_vehicle_wheel_count(dummyVehicle)
        rapier_vehicle_set_steering(dummyVehicle, 0, 0)
        rapier_vehicle_set_engine_force(dummyVehicle, 0, 0)
        rapier_vehicle_set_brake(dummyVehicle, 0, 0)
        rapier_vehicle_update(dummyWorld, dummyVehicle, 0)
        rapier_vehicle_wheel_rotation(dummyVehicle, 0)
        rapier_vehicle_wheel_steering(dummyVehicle, 0)
        rapier_vehicle_wheel_suspension_length(dummyVehicle, 0)
        rapier_vehicle_wheel_is_in_contact(dummyVehicle, 0)
        rapier_vehicle_wheel_center(dummyVehicle, 0, nil, nil, nil)
        rapier_vehicle_wheel_contact_point(dummyVehicle, 0, nil, nil, nil)
        rapier_vehicle_wheel_contact_normal(dummyVehicle, 0, nil, nil, nil)
        rapier_vehicle_current_speed(dummyVehicle)
        rapier_vehicle_wheel_ground_object(dummyVehicle, 0)
        rapier_vehicle_destroy(dummyVehicle)
        rapier_soft_body_create_cuboid(dummyWorld, 0, 0, 0, 1, 1, 1, 2, 2, 2)
        rapier_soft_body_create_sphere(dummyWorld, 0, 0, 0, 1, 1)
        rapier_soft_body_create_cloth(dummyWorld, 0, 0, 0, 1, 0, 0, 0, 0, 1, 2, 2)
        rapier_soft_body_remove(dummyWorld, 0)
        rapier_soft_body_num_particles(dummyWorld, 0)
        rapier_soft_body_get_particle_positions(dummyWorld, 0, nil, 0)
        rapier_soft_body_set_particle_position(dummyWorld, 0, 0, 0, 0, 0)
        rapier_soft_body_set_particle_velocity(dummyWorld, 0, 0, 0, 0, 0)
        rapier_soft_body_set_particle_kinematic_target(dummyWorld, 0, 0, 0, 0, 0)
        rapier_soft_body_num_boundary_triangles(dummyWorld, 0)
        rapier_soft_body_get_boundary_triangles(dummyWorld, 0, nil, 0)
    }
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if (call.method == "getPlatformVersion") {
      result("macOS " + ProcessInfo.processInfo.operatingSystemVersionString)
    } else {
      result(FlutterMethodNotImplemented)
    }
  }
}
