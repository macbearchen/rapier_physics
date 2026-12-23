use std::alloc::{alloc, dealloc, Layout};

#[no_mangle]
pub extern "C" fn rapier_malloc(size: usize) -> *mut u8 {
    crate::ffi_guard!(std::ptr::null_mut(), {
    // Invalid layout (size too large for align 8): null, not a panic.
    // A zero size is also rejected: alloc() requires a non-zero layout.
    match Layout::from_size_align(size, 8) {
        Ok(layout) if size > 0 => unsafe { alloc(layout) },
        _ => std::ptr::null_mut(),
    }
    })
}

#[no_mangle]
pub extern "C" fn rapier_free(ptr: *mut u8, size: usize) {
    crate::ffi_guard!([ptr], (), {
    // Size must match the rapier_malloc call; an invalid layout means the
    // size was never allocatable, so there is nothing sound to free.
    if let Ok(layout) = Layout::from_size_align(size, 8) {
        if size > 0 {
            unsafe { dealloc(ptr, layout) }
        }
    }
    })
}
