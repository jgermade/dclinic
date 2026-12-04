//! Thin, coarse-grained API exported to Flutter via `flutter_rust_bridge`.
//!
//! Keep this API small and DTO-oriented to avoid chatty FFI calls.

/// Initializes the Rust–Flutter bridge runtime.
#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

/// Smoke-test entry point used to verify the Rust–Flutter bridge end to end.
#[flutter_rust_bridge::frb(sync)]
pub fn ping(message: String) -> String {
    format!("pong: {message} (client-core {})", client_core::version())
}

/// Returns the version of the underlying `client-core` crate.
#[flutter_rust_bridge::frb(sync)]
pub fn client_core_version() -> String {
    client_core::version().to_owned()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ping_includes_message_and_version() {
        let reply = ping("hello".to_owned());
        assert!(reply.starts_with("pong: hello"));
        assert!(reply.contains(client_core::version()));
    }
}
