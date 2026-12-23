use rapier3d::prelude::*;
use std::collections::HashMap;

/// Indirection between the u32 handles exposed over FFI and rapier's
/// generation-tagged handles.
///
/// Rapier handles are (arena index, generation); only the index used to cross
/// the FFI boundary, so after a remove+recreate reused a slot with
/// generation > 0, the reconstructed generation-0 handle silently missed.
/// External ids are issued monotonically from 1 and never reused within a
/// world's lifetime, so a stale id resolves to `None` instead of aliasing a
/// new object. `0` and `u32::MAX` are never issued: `u32::MAX` is the
/// existing invalid/no-exclusion sentinel.
pub struct HandleMap<H: Copy> {
    forward: HashMap<u32, H>,
    reverse: HashMap<(u32, u32), u32>,
    next_id: u32,
}

impl<H: Copy> HandleMap<H> {
    pub fn new() -> Self {
        Self {
            forward: HashMap::new(),
            reverse: HashMap::new(),
            next_id: 1,
        }
    }

    /// Register a rapier handle (identified by its raw parts) and return its
    /// external id. Registering the same handle twice returns the same id.
    pub fn register(&mut self, handle: H, raw_parts: (u32, u32)) -> u32 {
        if let Some(&id) = self.reverse.get(&raw_parts) {
            return id;
        }
        let mut id = self.next_id;
        while id == 0 || id == u32::MAX || self.forward.contains_key(&id) {
            id = id.wrapping_add(1);
        }
        self.next_id = id.wrapping_add(1);
        self.forward.insert(id, handle);
        self.reverse.insert(raw_parts, id);
        id
    }

    /// Resolve an external id to its rapier handle; `None` for stale/unknown.
    pub fn resolve(&self, id: u32) -> Option<H> {
        self.forward.get(&id).copied()
    }

    /// Drop an external id, returning the handle it pointed to.
    pub fn unregister(&mut self, id: u32) -> Option<H> {
        let handle = self.forward.remove(&id)?;
        self.reverse.retain(|_, &mut v| v != id);
        Some(handle)
    }

    /// Drop the registration for a rapier handle given by raw parts (cascade
    /// cleanup when rapier removes attached objects). Returns the external
    /// id that was dropped, if any.
    pub fn unregister_raw(&mut self, raw_parts: (u32, u32)) -> Option<u32> {
        let id = self.reverse.remove(&raw_parts)?;
        self.forward.remove(&id);
        Some(id)
    }

    /// External id for a rapier handle given by raw parts (query results);
    /// `None` if it was never registered (e.g. soft-body internals).
    pub fn external_id(&self, raw_parts: (u32, u32)) -> Option<u32> {
        self.reverse.get(&raw_parts).copied()
    }
}

#[repr(C)]
pub struct Vec3 {
    pub x: f32,
    pub y: f32,
    pub z: f32,
}

#[repr(C)]
pub struct Quat {
    pub x: f32,
    pub y: f32,
    pub z: f32,
    pub w: f32,
}

pub struct RapierWorld {
    pub gravity: Vector,
    pub pipeline: PhysicsPipeline,
    pub integration_parameters: IntegrationParameters,

    pub islands: IslandManager,
    pub broad_phase: BroadPhaseBvh,
    pub narrow_phase: NarrowPhase,

    pub bodies: RigidBodySet,
    pub colliders: ColliderSet,

    pub query_broad_phase: BroadPhaseBvh,

    pub impulse_joints: ImpulseJointSet,
    pub multibody_joints: MultibodyJointSet,
    pub soft_bodies: SoftBodySet,

    pub ccd_solver: CCDSolver,

    // External u32 id <-> generation-tagged rapier handle indirection.
    pub body_handles: HandleMap<RigidBodyHandle>,
    pub collider_handles: HandleMap<ColliderHandle>,
    pub joint_handles: HandleMap<ImpulseJointHandle>,
    pub soft_body_handles: HandleMap<SoftBodyHandle>,
}

#[repr(C)]
pub struct ColliderDesc {
    pub shape_type: u32,
    pub hx: f32,
    pub hy: f32,
    pub hz: f32,
    pub radius: f32,
    pub half_height: f32,
    pub friction: f32,
    pub restitution: f32,
    pub density: f32,
    pub local_position_x: f32,
    pub local_position_y: f32,
    pub local_position_z: f32,
    pub local_rotation_x: f32,
    pub local_rotation_y: f32,
    pub local_rotation_z: f32,
    pub local_rotation_w: f32,
    pub is_sensor: bool,
}

#[repr(C)]
#[derive(Copy, Clone, Debug)]
pub struct RayIntersectionC {
    pub collider_handle: u32,
    pub rigid_body_handle: u32,
    pub toi: f32,
    pub point_x: f32,
    pub point_y: f32,
    pub point_z: f32,
    pub normal_x: f32,
    pub normal_y: f32,
    pub normal_z: f32,
    pub hit: bool,
}

#[repr(C)]
#[derive(Copy, Clone, Debug)]
pub struct ShapeCastHitC {
    pub collider_handle: u32,
    pub rigid_body_handle: u32,
    pub toi: f32,
    pub point_x: f32,
    pub point_y: f32,
    pub point_z: f32,
    pub normal_x: f32,
    pub normal_y: f32,
    pub normal_z: f32,
    pub hit: bool,
}

#[repr(C)]
#[derive(Copy, Clone, Debug)]
pub struct PointProjectionC {
    pub collider_handle: u32,
    pub rigid_body_handle: u32,
    pub point_x: f32,
    pub point_y: f32,
    pub point_z: f32,
    pub is_inside: bool,
    pub hit: bool,
}




/// Guard for every `extern "C"` entry point: null-checks the listed
/// pointer arguments and wraps the body in `catch_unwind`, returning the
/// given default (invalid-handle sentinel / zero / false / null / no-hit)
/// instead of letting a panic unwind across the FFI boundary and abort
/// the host app.
///
/// On wasm32 there is no unwinding without exception-handling support
/// (the shipped WASM is built for plain `wasm32-unknown-unknown`), so the
/// body runs directly there; the null checks still apply. A panic on
/// wasm therefore still traps, as before.
///
/// Note: this cannot detect a dangling non-null pointer. Destroying the
/// same world/controller twice, or using one after destroy, remains
/// caller error (the Dart lifecycle guards prevent it via the public
/// API); there is deliberately no global registry of live pointers.
#[macro_export]
macro_rules! ffi_guard {
    ([$($ptr:expr),+ $(,)?], $default:expr, $body:block) => {{
        if $($ptr.is_null())||+ {
            $default
        } else {
            $crate::ffi_guard!($default, $body)
        }
    }};
    ($default:expr, $body:block) => {{
        #[cfg(not(target_arch = "wasm32"))]
        {
            std::panic::catch_unwind(std::panic::AssertUnwindSafe(move || $body))
                .unwrap_or($default)
        }
        #[cfg(target_arch = "wasm32")]
        {
            $body
        }
    }};
}
