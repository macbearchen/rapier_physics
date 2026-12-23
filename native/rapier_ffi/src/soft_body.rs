use crate::types::RapierWorld;
use rapier3d::prelude::*;

fn insert_soft_body(world: &mut RapierWorld, builder: SoftBodyBuilder) -> u32 {
    let handle = world.soft_bodies.insert(
        builder,
        &mut world.bodies,
        &mut world.colliders,
    );
    world.soft_body_handles.register(handle, handle.into_raw_parts())
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_create_cuboid(
    world: *mut RapierWorld,
    cx: f32,
    cy: f32,
    cz: f32,
    hx: f32,
    hy: f32,
    hz: f32,
    nx: u32,
    ny: u32,
    nz: u32,
) -> u32 {
    crate::ffi_guard!([world], u32::MAX, {
    let world = unsafe { &mut *world };
    let builder = SoftBodyBuilder::cuboid(
        Vector::new(cx, cy, cz),
        Vector::new(hx, hy, hz),
        nx as usize,
        ny as usize,
        nz as usize,
    );
    insert_soft_body(world, builder)
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_create_sphere(
    world: *mut RapierWorld,
    cx: f32,
    cy: f32,
    cz: f32,
    radius: f32,
    subdivisions: u32,
) -> u32 {
    crate::ffi_guard!([world], u32::MAX, {
    let world = unsafe { &mut *world };
    let builder = SoftBodyBuilder::sphere(
        Vector::new(cx, cy, cz),
        radius,
        subdivisions as usize,
    );
    insert_soft_body(world, builder)
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_create_cloth(
    world: *mut RapierWorld,
    ox: f32,
    oy: f32,
    oz: f32,
    dux: f32,
    duy: f32,
    duz: f32,
    dvx: f32,
    dvy: f32,
    dvz: f32,
    nu: u32,
    nv: u32,
) -> u32 {
    crate::ffi_guard!([world], u32::MAX, {
    let world = unsafe { &mut *world };
    let builder = SoftBodyBuilder::cloth(
        Vector::new(ox, oy, oz),
        Vector::new(dux, duy, duz),
        Vector::new(dvx, dvy, dvz),
        nu as usize,
        nv as usize,
    );
    insert_soft_body(world, builder)
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_remove(world: *mut RapierWorld, handle: u32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.soft_body_handles.unregister(handle) else {
        return;
    };
    // The soft body's colliders hang off its hidden root body and are
    // removed with it; unregister any external ids they might hold.
    if let Some(root) = world.soft_bodies.get(handle).map(|sb| sb.root_body()) {
        if let Some(root_body) = world.bodies.get(root) {
            let attached: Vec<ColliderHandle> = root_body.colliders().to_vec();
            for collider in attached {
                world.collider_handles.unregister_raw(collider.into_raw_parts());
            }
        }
    }
    world.soft_bodies.remove(
        handle,
        &mut world.islands,
        &mut world.bodies,
        &mut world.colliders,
        &mut world.impulse_joints,
        &mut world.multibody_joints,
    );
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_num_particles(world: *mut RapierWorld, handle: u32) -> u32 {
    crate::ffi_guard!([world], 0, {
    let world = unsafe { &*world };
    let Some(handle) = world.soft_body_handles.resolve(handle) else {
        return 0;
    };
    world
        .soft_bodies
        .get(handle)
        .map(|sb| sb.num_particles() as u32)
        .unwrap_or(0)
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_get_particle_positions(
    world: *mut RapierWorld,
    handle: u32,
    out_xyz: *mut f32,
    max_particles: u32,
) -> u32 {
    crate::ffi_guard!([world, out_xyz], 0, {
    let world = unsafe { &*world };
    let Some(handle) = world.soft_body_handles.resolve(handle) else {
        return 0;
    };
    let Some(sb) = world.soft_bodies.get(handle) else {
        return 0;
    };
    let count = sb.num_particles().min(max_particles as usize);
    let out = unsafe { std::slice::from_raw_parts_mut(out_xyz, count * 3) };
    for (i, pos) in sb.particle_positions().take(count).enumerate() {
        out[i * 3] = pos.x;
        out[i * 3 + 1] = pos.y;
        out[i * 3 + 2] = pos.z;
    }
    count as u32
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_set_particle_position(
    world: *mut RapierWorld,
    handle: u32,
    index: u32,
    x: f32,
    y: f32,
    z: f32,
) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.soft_body_handles.resolve(handle) else {
        return;
    };
    if let Some(sb) = world.soft_bodies.get_mut(handle) {
        if (index as usize) < sb.num_particles() {
            sb.set_particle_position(index as usize, Vector::new(x, y, z));
        }
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_set_particle_velocity(
    world: *mut RapierWorld,
    handle: u32,
    index: u32,
    vx: f32,
    vy: f32,
    vz: f32,
) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.soft_body_handles.resolve(handle) else {
        return;
    };
    if let Some(sb) = world.soft_bodies.get_mut(handle) {
        if (index as usize) < sb.num_particles() {
            sb.set_particle_velocity(index as usize, Vector::new(vx, vy, vz));
        }
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_set_particle_kinematic_target(
    world: *mut RapierWorld,
    handle: u32,
    index: u32,
    x: f32,
    y: f32,
    z: f32,
) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.soft_body_handles.resolve(handle) else {
        return;
    };
    if let Some(sb) = world.soft_bodies.get_mut(handle) {
        if (index as usize) < sb.num_particles() {
            sb.set_particle_kinematic_target(index as usize, Vector::new(x, y, z));
        }
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_num_boundary_triangles(
    world: *mut RapierWorld,
    handle: u32,
) -> u32 {
    crate::ffi_guard!([world], 0, {
    let world = unsafe { &*world };
    let Some(handle) = world.soft_body_handles.resolve(handle) else {
        return 0;
    };
    world
        .soft_bodies
        .get(handle)
        .map(|sb| sb.boundary().len() as u32)
        .unwrap_or(0)
    })
}

#[no_mangle]
pub extern "C" fn rapier_soft_body_get_boundary_triangles(
    world: *mut RapierWorld,
    handle: u32,
    out_indices: *mut u32,
    max_triangles: u32,
) -> u32 {
    crate::ffi_guard!([world, out_indices], 0, {
    let world = unsafe { &*world };
    let Some(handle) = world.soft_body_handles.resolve(handle) else {
        return 0;
    };
    let Some(sb) = world.soft_bodies.get(handle) else {
        return 0;
    };
    let boundary = sb.boundary();
    let count = boundary.len().min(max_triangles as usize);
    let out = unsafe { std::slice::from_raw_parts_mut(out_indices, count * 3) };
    for (i, tri) in boundary.iter().take(count).enumerate() {
        out[i * 3] = tri[0];
        out[i * 3 + 1] = tri[1];
        out[i * 3 + 2] = tri[2];
    }
    count as u32
    })
}
