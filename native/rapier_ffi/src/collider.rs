use crate::types::{ColliderDesc, Quat, RapierWorld, Vec3};
use rapier3d::na::{Isometry3 as Isometry, Translation3 as Translation};
use rapier3d::prelude::*;

#[no_mangle]
pub extern "C" fn rapier_collider_create(world: *mut RapierWorld, body_handle: u32, desc: *const ColliderDesc) -> u32 {
    crate::ffi_guard!([world, desc], u32::MAX, {
    let world = unsafe { &mut *world };
    let Some(body_handle) = world.body_handles.resolve(body_handle) else {
        return u32::MAX;
    };
    let desc = unsafe { &*desc };

    let mut builder = match desc.shape_type {
        0 => ColliderBuilder::cuboid(desc.hx, desc.hy, desc.hz),
        1 => ColliderBuilder::ball(desc.radius),
        2 => ColliderBuilder::cylinder(desc.half_height, desc.radius),
        3 => ColliderBuilder::cone(desc.half_height, desc.radius),
        4 => ColliderBuilder::capsule_x(desc.half_height, desc.radius),
        5 => ColliderBuilder::capsule_y(desc.half_height, desc.radius),
        6 => ColliderBuilder::capsule_z(desc.half_height, desc.radius),
        // Unknown shape type (incl. heightfield/convex, which have their
        // own creation entry points): invalid-handle sentinel instead of
        // silently creating a cuboid. Dart validates before this.
        _ => return u32::MAX,
    };

    builder = builder
        .friction(desc.friction)
        .restitution(desc.restitution)
        .density(desc.density)
        .sensor(desc.is_sensor)
        .position(
            Isometry::from_parts(
                Translation::new(desc.local_position_x, desc.local_position_y, desc.local_position_z),
                rapier3d::prelude::Rotation::from_xyzw(
                    desc.local_rotation_x,
                    desc.local_rotation_y,
                    desc.local_rotation_z,
                    desc.local_rotation_w,
                )
                .into(),
            )
            .into(),
        );

    let collider = builder.build();

    let handle = world
        .colliders
        .insert_with_parent(collider, body_handle, &mut world.bodies);

    world.collider_handles.register(handle, handle.into_raw_parts())
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_create_heightfield(
    world: *mut RapierWorld,
    body_handle: u32,
    heights: *const f32,
    nrows: usize,
    ncols: usize,
    sx: f32,
    sy: f32,
    sz: f32,
) -> u32 {
    crate::ffi_guard!([world, heights], u32::MAX, {
    let world = unsafe { &mut *world };
    let Some(body_handle) = world.body_handles.resolve(body_handle) else {
        return u32::MAX;
    };

    // checked_mul: an overflowing nrows*ncols would wrap and build a
    // short slice over the caller's buffer (finding #2 remainder).
    let Some(num_heights) = nrows.checked_mul(ncols) else {
        return u32::MAX;
    };
    let heights_slice = unsafe { std::slice::from_raw_parts(heights, num_heights) };
    let heights_vec = heights_slice.to_vec();

    // Use the Array2 type re-exported by rapier3d/parry3d to ensure type compatibility
    let heights_array = rapier3d::parry::utils::Array2::new(nrows, ncols, heights_vec);

    let collider = ColliderBuilder::heightfield(heights_array, Vector::new(sx, sy, sz)).build();

    let handle = world
        .colliders
        .insert_with_parent(collider, body_handle, &mut world.bodies);

    world.collider_handles.register(handle, handle.into_raw_parts())
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_create_convex_hull(
    world: *mut RapierWorld,
    body_handle: u32,
    points: *const f32,
    num_points: usize,
    desc: *const ColliderDesc,
) -> u32 {
    crate::ffi_guard!([world, points], u32::MAX, {
    let world = unsafe { &mut *world };
    let Some(body_handle) = world.body_handles.resolve(body_handle) else {
        return u32::MAX;
    };

    let Some(num_coords) = num_points.checked_mul(3) else {
        return u32::MAX;
    };
    let pts_slice = unsafe { std::slice::from_raw_parts(points, num_coords) };
    let mut pts = Vec::with_capacity(num_points);
    for i in 0..num_points {
        let x = pts_slice[i * 3];
        let y = pts_slice[i * 3 + 1];
        let z = pts_slice[i * 3 + 2];
        pts.push(Vector::new(x, y, z));
    }

    if let Some(mut builder) = ColliderBuilder::convex_hull(&pts) {
        if !desc.is_null() {
            let d = unsafe { &*desc };
            builder = builder
                .friction(d.friction)
                .restitution(d.restitution)
                .density(d.density)
                .sensor(d.is_sensor)
                .position(
                    Isometry::from_parts(
                        Translation::new(d.local_position_x, d.local_position_y, d.local_position_z),
                        rapier3d::prelude::Rotation::from_xyzw(
                            d.local_rotation_x,
                            d.local_rotation_y,
                            d.local_rotation_z,
                            d.local_rotation_w,
                        )
                        .into(),
                    )
                    .into(),
                );
        }
        let collider = builder.build();
        let handle = world
            .colliders
            .insert_with_parent(collider, body_handle, &mut world.bodies);
        world.collider_handles.register(handle, handle.into_raw_parts())
    } else {
        u32::MAX
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_create_convex_mesh(
    world: *mut RapierWorld,
    body_handle: u32,
    points: *const f32,
    num_points: usize,
    indices: *const u32,
    num_indices: usize,
    desc: *const ColliderDesc,
) -> u32 {
    crate::ffi_guard!([world, points, indices], u32::MAX, {
    let world = unsafe { &mut *world };
    let Some(body_handle) = world.body_handles.resolve(body_handle) else {
        return u32::MAX;
    };

    let Some(num_coords) = num_points.checked_mul(3) else {
        return u32::MAX;
    };
    let pts_slice = unsafe { std::slice::from_raw_parts(points, num_coords) };
    let mut pts = Vec::with_capacity(num_points);
    for i in 0..num_points {
        let x = pts_slice[i * 3];
        let y = pts_slice[i * 3 + 1];
        let z = pts_slice[i * 3 + 2];
        pts.push(Vector::new(x, y, z));
    }

    let num_triangles = num_indices / 3;
    let idx_slice = unsafe { std::slice::from_raw_parts(indices, num_indices) };
    let mut idx_triangles = Vec::with_capacity(num_triangles);
    for i in 0..num_triangles {
        idx_triangles.push([
            idx_slice[i * 3],
            idx_slice[i * 3 + 1],
            idx_slice[i * 3 + 2],
        ]);
    }

    if let Some(mut builder) = ColliderBuilder::convex_mesh(pts, &idx_triangles) {
        if !desc.is_null() {
            let d = unsafe { &*desc };
            builder = builder
                .friction(d.friction)
                .restitution(d.restitution)
                .density(d.density)
                .sensor(d.is_sensor)
                .position(
                    Isometry::from_parts(
                        Translation::new(d.local_position_x, d.local_position_y, d.local_position_z),
                        rapier3d::prelude::Rotation::from_xyzw(
                            d.local_rotation_x,
                            d.local_rotation_y,
                            d.local_rotation_z,
                            d.local_rotation_w,
                        )
                        .into(),
                    )
                    .into(),
                );
        }
        let collider = builder.build();
        let handle = world
            .colliders
            .insert_with_parent(collider, body_handle, &mut world.bodies);
        world.collider_handles.register(handle, handle.into_raw_parts())
    } else {
        u32::MAX
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_remove(world: *mut RapierWorld, handle: u32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.unregister(handle) else {
        return;
    };
    world
        .colliders
        .remove(handle, &mut world.islands, &mut world.bodies, &mut world.soft_bodies, true);
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_set_friction(world: *mut RapierWorld, handle: u32, friction: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return;
    };
    if let Some(collider) = world.colliders.get_mut(handle) {
        collider.set_friction(friction);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_set_restitution(world: *mut RapierWorld, handle: u32, restitution: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return;
    };
    if let Some(collider) = world.colliders.get_mut(handle) {
        collider.set_restitution(restitution);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_set_density(world: *mut RapierWorld, handle: u32, density: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return;
    };
    if let Some(collider) = world.colliders.get_mut(handle) {
        collider.set_density(density);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_set_position(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return;
    };
    if let Some(collider) = world.colliders.get_mut(handle) {
        collider.set_translation(Vector::new(x, y, z));
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_set_rotation(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32, w: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return;
    };
    if let Some(collider) = world.colliders.get_mut(handle) {
        collider.set_rotation(rapier3d::prelude::Rotation::from_xyzw(x, y, z, w));
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_get_position(world: *mut RapierWorld, handle: u32) -> Vec3 {
    crate::ffi_guard!([world], Vec3 { x: 0.0, y: 0.0, z: 0.0 }, {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return Vec3 { x: 0.0, y: 0.0, z: 0.0 };
    };

    if let Some(collider) = world.colliders.get(handle) {
        let pos = collider.translation();
        Vec3 {
            x: pos.x,
            y: pos.y,
            z: pos.z,
        }
    } else {
        Vec3 { x: 0.0, y: 0.0, z: 0.0 }
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_get_rotation(world: *mut RapierWorld, handle: u32) -> Quat {
    crate::ffi_guard!([world], Quat { x: 0.0, y: 0.0, z: 0.0, w: 1.0 }, {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return Quat {
            x: 0.0,
            y: 0.0,
            z: 0.0,
            w: 1.0,
        };
    };

    if let Some(collider) = world.colliders.get(handle) {
        let rot = collider.rotation();
        Quat {
            x: rot.x,
            y: rot.y,
            z: rot.z,
            w: rot.w,
        }
    } else {
        Quat {
            x: 0.0,
            y: 0.0,
            z: 0.0,
            w: 1.0,
        }
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_get_friction(world: *mut RapierWorld, handle: u32) -> f32 {
    crate::ffi_guard!([world], 0.0, {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return 0.0;
    };
    world.colliders.get(handle).map(|c| c.friction()).unwrap_or(0.0)
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_get_restitution(world: *mut RapierWorld, handle: u32) -> f32 {
    crate::ffi_guard!([world], 0.0, {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return 0.0;
    };
    world.colliders.get(handle).map(|c| c.restitution()).unwrap_or(0.0)
    })
}

#[no_mangle]
pub extern "C" fn rapier_collider_get_density(world: *mut RapierWorld, handle: u32) -> f32 {
    crate::ffi_guard!([world], 0.0, {
    let world = unsafe { &mut *world };
    let Some(handle) = world.collider_handles.resolve(handle) else {
        return 0.0;
    };
    world.colliders.get(handle).map(|c| c.density()).unwrap_or(0.0)
    })
}
