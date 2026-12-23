use crate::types::{Quat, RapierWorld, Vec3};
use rapier3d::prelude::*;

#[no_mangle]
pub extern "C" fn rapier_rigid_body_create(world: *mut RapierWorld, x: f32, y: f32, z: f32, body_type: u8) -> u32 {
    crate::ffi_guard!([world], u32::MAX, {
    let world = unsafe { &mut *world };

    let builder = match body_type {
        0 => RigidBodyBuilder::dynamic(),
        1 => RigidBodyBuilder::fixed(),
        2 => RigidBodyBuilder::kinematic_position_based(),
        3 => RigidBodyBuilder::kinematic_velocity_based(),
        // Unknown body type: invalid-handle sentinel instead of silently
        // creating a dynamic body. Dart validates before this, so this is
        // defense-in-depth for direct FFI callers.
        _ => return u32::MAX,
    };

    let body = builder.translation(Vector::new(x, y, z)).build();

    let handle = world.bodies.insert(body);

    world.body_handles.register(handle, handle.into_raw_parts())
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_remove(world: *mut RapierWorld, handle: u32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.unregister(handle) else {
        return;
    };
    // Removing a body also removes its colliders and impulse joints inside
    // rapier; unregister their external ids so they go stale instead of
    // aliasing whatever reuses those slots.
    if let Some(body) = world.bodies.get(handle) {
        let attached: Vec<ColliderHandle> = body.colliders().to_vec();
        for collider in attached {
            world.collider_handles.unregister_raw(collider.into_raw_parts());
        }
    }
    let attached_joints: Vec<ImpulseJointHandle> = world
        .impulse_joints
        .iter()
        .filter(|(_, joint)| joint.body1() == handle || joint.body2() == handle)
        .map(|(joint_handle, _)| joint_handle)
        .collect();
    for joint in attached_joints {
        world.joint_handles.unregister_raw(joint.into_raw_parts());
    }
    world.bodies.remove(
        handle,
        &mut world.islands,
        &mut world.colliders,
        &mut world.impulse_joints,
        &mut world.multibody_joints,
        &mut world.soft_bodies,
        true,
    );
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_get_position(world: *mut RapierWorld, body_handle: u32) -> Vec3 {
    crate::ffi_guard!([world], Vec3 { x: 0.0, y: 0.0, z: 0.0 }, {
    let world = unsafe { &mut *world };
    let Some(body_handle) = world.body_handles.resolve(body_handle) else {
        return Vec3 { x: 0.0, y: 0.0, z: 0.0 };
    };

    if let Some(body) = world.bodies.get(body_handle) {
        let pos = body.translation();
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
pub extern "C" fn rapier_rigid_body_get_rotation(world: *mut RapierWorld, body_handle: u32) -> Quat {
    crate::ffi_guard!([world], Quat { x: 0.0, y: 0.0, z: 0.0, w: 1.0 }, {
    let world = unsafe { &mut *world };
    let Some(body_handle) = world.body_handles.resolve(body_handle) else {
        return Quat {
            x: 0.0,
            y: 0.0,
            z: 0.0,
            w: 1.0,
        };
    };

    if let Some(body) = world.bodies.get(body_handle) {
        let rot = body.rotation();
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
pub extern "C" fn rapier_rigid_body_set_position(world: *mut RapierWorld, body_handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(body_handle) else {
        return;
    };

    if let Some(body) = world.bodies.get_mut(handle) {
        body.set_translation(Vector::new(x, y, z), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_set_rotation(
    world: *mut RapierWorld,
    body_handle: u32,
    x: f32,
    y: f32,
    z: f32,
    w: f32,
) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(body_handle) else {
        return;
    };

    if let Some(body) = world.bodies.get_mut(handle) {
        body.set_rotation(rapier3d::prelude::Rotation::from_xyzw(x, y, z, w), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_set_ccd(world: *mut RapierWorld, body_handle: u32, enabled: bool) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(body_handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.enable_ccd(enabled);
    }
    })
}

/// Enable/disable sleeping for a body. Mirrors
/// `RigidBodyBuilder::can_sleep`: disabling sets the activation
/// thresholds negative (rapier's never-sleep marker) and wakes the body;
/// enabling restores the default thresholds.
#[no_mangle]
pub extern "C" fn rapier_rigid_body_set_can_sleep(world: *mut RapierWorld, body_handle: u32, can_sleep: bool) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(body_handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        let activation = body.activation_mut();
        if can_sleep {
            activation.normalized_linear_threshold =
                RigidBodyActivation::default_normalized_linear_threshold();
            activation.angular_threshold = RigidBodyActivation::default_angular_threshold();
        } else {
            activation.normalized_linear_threshold = -1.0;
            activation.angular_threshold = -1.0;
            body.wake_up(true);
        }
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_wake(world: *mut RapierWorld, body_handle: u32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(body_handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.wake_up(true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_set_linear_damping(world: *mut RapierWorld, handle: u32, damping: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.set_linear_damping(damping);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_set_angular_damping(world: *mut RapierWorld, handle: u32, damping: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.set_angular_damping(damping);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_add_force(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.add_force(vector![x, y, z].into(), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_add_torque(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.add_torque(vector![x, y, z].into(), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_apply_impulse(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.apply_impulse(vector![x, y, z].into(), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_apply_torque_impulse(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.apply_torque_impulse(vector![x, y, z].into(), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_add_force_at_point(
    world: *mut RapierWorld,
    handle: u32,
    fx: f32,
    fy: f32,
    fz: f32,
    px: f32,
    py: f32,
    pz: f32,
) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.add_force_at_point(vector![fx, fy, fz].into(), point![px, py, pz].into(), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_apply_impulse_at_point(
    world: *mut RapierWorld,
    handle: u32,
    ix: f32,
    iy: f32,
    iz: f32,
    px: f32,
    py: f32,
    pz: f32,
) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.apply_impulse_at_point(vector![ix, iy, iz].into(), point![px, py, pz].into(), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_set_linear_velocity(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.set_linvel(vector![x, y, z].into(), true);
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_rigid_body_set_angular_velocity(world: *mut RapierWorld, handle: u32, x: f32, y: f32, z: f32) {
    crate::ffi_guard!([world], (), {
    let world = unsafe { &mut *world };
    let Some(handle) = world.body_handles.resolve(handle) else {
        return;
    };
    if let Some(body) = world.bodies.get_mut(handle) {
        body.set_angvel(vector![x, y, z].into(), true);
    }
    })
}
