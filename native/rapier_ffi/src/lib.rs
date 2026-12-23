pub mod character_controller;
pub mod collider;
pub mod joint;
pub mod memory;
pub mod query_pipeline;
pub mod rigid_body;
pub mod soft_body;
pub mod types;
pub mod vehicle_controller;
pub mod world;

pub use character_controller::*;
pub use collider::*;
pub use joint::*;
pub use memory::*;
pub use query_pipeline::*;
pub use rigid_body::*;
pub use soft_body::*;
pub use types::*;
pub use vehicle_controller::*;
pub use world::*;


#[cfg(test)]
mod handle_generation_tests {
    use super::*;

    fn cuboid_desc() -> ColliderDesc {
        ColliderDesc {
            shape_type: 0,
            hx: 1.0,
            hy: 1.0,
            hz: 1.0,
            radius: 0.0,
            half_height: 0.0,
            friction: 0.5,
            restitution: 0.0,
            density: 1.0,
            local_position_x: 0.0,
            local_position_y: 0.0,
            local_position_z: 0.0,
            local_rotation_x: 0.0,
            local_rotation_y: 0.0,
            local_rotation_z: 0.0,
            local_rotation_w: 1.0,
            is_sensor: false,
        }
    }

    /// The core regression: remove + recreate reuses the arena slot with a
    /// bumped generation. The new body/collider must be fully alive and the
    /// stale ids must be harmless.
    #[test]
    fn body_and_collider_churn() {
        let world = rapier_world_create();
        let desc = cuboid_desc();

        let body1 = rapier_rigid_body_create(world, 0.0, 0.0, 5.0, 1);
        let col1 = rapier_collider_create(world, body1, &desc);
        assert_ne!(body1, 0);
        assert_ne!(body1, u32::MAX);
        assert_ne!(col1, u32::MAX);

        rapier_rigid_body_remove(world, body1);

        // Recreate: rapier reuses the freed slots with generation > 0.
        let body2 = rapier_rigid_body_create(world, 1.0, 2.0, 3.0, 1);
        let col2 = rapier_collider_create(world, body2, &desc);
        assert_ne!(body2, body1, "external ids must not be reused");
        assert_ne!(col2, col1, "external ids must not be reused");

        // New body is alive: position round-trips.
        let pos = rapier_rigid_body_get_position(world, body2);
        assert_eq!((pos.x, pos.y, pos.z), (1.0, 2.0, 3.0));
        rapier_rigid_body_set_position(world, body2, 4.0, 5.0, 6.0);
        let pos = rapier_rigid_body_get_position(world, body2);
        assert_eq!((pos.x, pos.y, pos.z), (4.0, 5.0, 6.0));
        // New collider is alive (cascade-unregistered col1 must not shadow it).
        assert_eq!(rapier_collider_get_friction(world, col2), 0.5);

        // Stale ids: getters return defaults, setters/removes are no-ops.
        let pos = rapier_rigid_body_get_position(world, body1);
        assert_eq!((pos.x, pos.y, pos.z), (0.0, 0.0, 0.0));
        assert_eq!(rapier_collider_get_friction(world, col1), 0.0);
        rapier_rigid_body_set_position(world, body1, 9.0, 9.0, 9.0);
        rapier_collider_remove(world, col1);
        rapier_rigid_body_remove(world, body1);
        let pos = rapier_rigid_body_get_position(world, body2);
        assert_eq!(
            (pos.x, pos.y, pos.z),
            (4.0, 5.0, 6.0),
            "stale remove/set must not touch the new body"
        );
        assert_eq!(rapier_collider_get_friction(world, col2), 0.5);

        // Query results carry the new external ids.
        rapier_world_step(world);
        let hit = rapier_world_cast_ray(
            world, 4.0, 5.0, 0.0, 0.0, 0.0, 1.0, 10.0, true, u32::MAX, u32::MAX,
        );
        assert!(hit.hit);
        assert_eq!(hit.collider_handle, col2);
        assert_eq!(hit.rigid_body_handle, body2);

        rapier_world_destroy(world);
    }

    #[test]
    fn joint_churn_and_body_cascade() {
        let world = rapier_world_create();
        let a = rapier_rigid_body_create(world, 0.0, 0.0, 0.0, 0);
        let b = rapier_rigid_body_create(world, 1.0, 0.0, 0.0, 0);
        let c = rapier_rigid_body_create(world, 2.0, 0.0, 0.0, 0);

        let joint1 =
            rapier_joint_create_spherical(world, a, b, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
        assert_ne!(joint1, u32::MAX);
        rapier_joint_remove(world, joint1);

        let joint2 =
            rapier_joint_create_spherical(world, a, c, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
        assert_ne!(joint2, joint1);

        // Stale joint ops are no-ops and must not kill the new joint:
        // removing body `a` afterwards cascades to joint2, after which its
        // id is stale too. All of this must simply not panic or alias.
        rapier_joint_lock_axis(world, joint1, 0, true);
        rapier_joint_remove(world, joint1);
        rapier_rigid_body_remove(world, a);
        rapier_joint_remove(world, joint2);
        rapier_joint_set_limits(world, joint2, 0, -1.0, 1.0);

        // A fresh joint between the survivors still works.
        let joint3 =
            rapier_joint_create_spherical(world, b, c, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
        assert_ne!(joint3, u32::MAX);
        assert_ne!(joint3, joint2);
        rapier_world_step(world);

        rapier_world_destroy(world);
    }

    #[test]
    fn soft_body_churn() {
        let world = rapier_world_create();

        let sb1 = rapier_soft_body_create_cuboid(world, 0.0, 5.0, 0.0, 1.0, 1.0, 1.0, 2, 2, 2);
        assert_ne!(sb1, u32::MAX);
        assert!(rapier_soft_body_num_particles(world, sb1) > 0);
        rapier_soft_body_remove(world, sb1);
        assert_eq!(rapier_soft_body_num_particles(world, sb1), 0);

        let sb2 = rapier_soft_body_create_cuboid(world, 0.0, 5.0, 0.0, 1.0, 1.0, 1.0, 2, 2, 2);
        assert_ne!(sb2, sb1);
        let particles = rapier_soft_body_num_particles(world, sb2);
        assert!(particles > 0, "recreated soft body must be alive");

        // Stale remove/set must not touch the new soft body.
        rapier_soft_body_remove(world, sb1);
        rapier_soft_body_set_particle_position(world, sb1, 0, 9.0, 9.0, 9.0);
        assert_eq!(rapier_soft_body_num_particles(world, sb2), particles);

        rapier_world_destroy(world);
    }

    #[test]
    fn invalid_parent_handles_return_max() {
        let world = rapier_world_create();
        let desc = cuboid_desc();
        let body = rapier_rigid_body_create(world, 0.0, 0.0, 0.0, 0);

        // Unknown body id: collider/joint creation fails cleanly.
        assert_eq!(rapier_collider_create(world, 9999, &desc), u32::MAX);
        assert_eq!(
            rapier_joint_create_spherical(world, body, 9999, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0),
            u32::MAX
        );

        // Removed body id is equally invalid.
        rapier_rigid_body_remove(world, body);
        assert_eq!(rapier_collider_create(world, body, &desc), u32::MAX);

        rapier_world_destroy(world);
    }
}

#[cfg(test)]
mod ffi_guard_tests {
    use super::*;
    use std::ptr;

    #[test]
    fn null_pointers_return_defaults() {
        let null_world: *mut RapierWorld = ptr::null_mut();
        // Creators -> invalid-handle sentinel.
        assert_eq!(rapier_rigid_body_create(null_world, 0.0, 0.0, 0.0, 1), u32::MAX);
        assert_eq!(rapier_soft_body_create_cuboid(null_world, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 2, 2, 2), u32::MAX);
        // Getters -> existing invalid-handle defaults.
        assert_eq!(rapier_collider_get_friction(null_world, 1), 0.0);
        let pos = rapier_rigid_body_get_position(null_world, 1);
        assert_eq!((pos.x, pos.y, pos.z), (0.0, 0.0, 0.0));
        let hit = rapier_world_cast_ray(null_world, 0.0, 0.0, 0.0, 0.0, -1.0, 0.0, 10.0, true, u32::MAX, u32::MAX);
        assert!(!hit.hit);
        assert_eq!(rapier_world_intersection_with_shape(
            null_world, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, ptr::null(), u32::MAX, u32::MAX,
        ), u32::MAX);
        // Void entry points are no-ops, destroys included.
        rapier_world_step(null_world);
        rapier_world_destroy(null_world);
        rapier_vehicle_destroy(ptr::null_mut());
        rapier_character_controller_destroy(ptr::null_mut());
        assert!(!rapier_character_controller_is_grounded(ptr::null_mut()));
        assert_eq!(rapier_vehicle_wheel_count(ptr::null()), 0);
        assert_eq!(rapier_vehicle_wheel_ground_object(ptr::null(), 0), u32::MAX);
        // Memory: invalid/zero sizes -> null, free of null is a no-op.
        assert!(rapier_malloc(0).is_null());
        assert!(rapier_malloc(usize::MAX).is_null());
        rapier_free(ptr::null_mut(), 16);
        let p = rapier_malloc(64);
        assert!(!p.is_null());
        rapier_free(p, 64);
    }

    #[test]
    fn vehicle_axes_validated() {
        assert!(rapier_vehicle_create(1, 3, 2).is_null());
        assert!(rapier_vehicle_create(1, 1, 99).is_null());
        assert!(rapier_vehicle_create(1, 1, 1).is_null());
        let vehicle = rapier_vehicle_create(1, 1, 2);
        assert!(!vehicle.is_null());
        rapier_vehicle_destroy(vehicle);
    }

    #[test]
    fn heightfield_and_convex_checked_mul() {
        let world = rapier_world_create();
        let body = rapier_rigid_body_create(world, 0.0, 0.0, 0.0, 0);
        let heights = [0.0f32; 4];
        // nrows*ncols overflows usize: rejected before any slice is built.
        assert_eq!(
            rapier_collider_create_heightfield(
                world, body, heights.as_ptr(), usize::MAX / 2 + 1, 4, 1.0, 1.0, 1.0,
            ),
            u32::MAX
        );
        // Null heights pointer.
        assert_eq!(
            rapier_collider_create_heightfield(
                world, body, ptr::null(), 2, 2, 1.0, 1.0, 1.0,
            ),
            u32::MAX
        );
        // num_points*3 overflows.
        let pts = [0.0f32; 12];
        assert_eq!(
            rapier_collider_create_convex_hull(
                world, body, pts.as_ptr(), usize::MAX / 2, ptr::null(),
            ),
            u32::MAX
        );
        // Zero joint axis rejected.
        let body2 = rapier_rigid_body_create(world, 1.0, 0.0, 0.0, 0);
        assert_eq!(
            rapier_joint_create_revolute(
                world, body, body2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
            ),
            u32::MAX
        );
        rapier_world_destroy(world);
    }
}
