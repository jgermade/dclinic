//! Thin, coarse-grained API exported to Flutter via `flutter_rust_bridge`.
//!
//! Keep this API small and DTO-oriented to avoid chatty FFI calls.

use api_types::AppointmentStatus;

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

/// Validates an appointment status transition using the shared `api-types` domain rules.
#[flutter_rust_bridge::frb(sync)]
pub fn can_transition_appointment_status(from: String, to: String) -> bool {
    let Some(from_status) = parse_status(&from) else {
        return false;
    };
    let Some(to_status) = parse_status(&to) else {
        return false;
    };
    from_status.can_transition_to(to_status)
}

/// Prototype-only card + PIN check executed in Rust to validate the quick-switch FFI flow.
///
/// Production will use cryptographic RFID authentication (DESFire EV2/EV3 or NTAG 424 DNA)
/// and server-side Argon2 verification.
#[flutter_rust_bridge::frb(sync)]
pub fn verify_demo_card_pin(card_id: String, pin: String) -> Option<String> {
    match (card_id.as_str(), pin.as_str()) {
        ("DESFIRE-001", "1234") => Some("Dr. Elena Vidal (Dentist)".to_owned()),
        ("DESFIRE-002", "5678") => Some("Carlos Ruiz (Hygienist)".to_owned()),
        ("NTAG424-003", "0000") => Some("Marta Soler (Reception)".to_owned()),
        _ => None,
    }
}

fn parse_status(value: &str) -> Option<AppointmentStatus> {
    match value {
        "scheduled" => Some(AppointmentStatus::Scheduled),
        "confirmed" => Some(AppointmentStatus::Confirmed),
        "in_progress" => Some(AppointmentStatus::InProgress),
        "completed" => Some(AppointmentStatus::Completed),
        "billed" => Some(AppointmentStatus::Billed),
        "cancelled" => Some(AppointmentStatus::Cancelled),
        "no_show" => Some(AppointmentStatus::NoShow),
        _ => None,
    }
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

    #[test]
    fn appointment_transition_delegates_to_api_types() {
        assert!(can_transition_appointment_status(
            "scheduled".to_owned(),
            "confirmed".to_owned()
        ));
        assert!(!can_transition_appointment_status(
            "scheduled".to_owned(),
            "billed".to_owned()
        ));
        assert!(!can_transition_appointment_status(
            "unknown".to_owned(),
            "confirmed".to_owned()
        ));
    }

    #[test]
    fn demo_card_pin_matches_known_staff() {
        assert_eq!(
            verify_demo_card_pin("DESFIRE-001".to_owned(), "1234".to_owned()),
            Some("Dr. Elena Vidal (Dentist)".to_owned())
        );
        assert_eq!(
            verify_demo_card_pin("DESFIRE-001".to_owned(), "9999".to_owned()),
            None
        );
    }
}
