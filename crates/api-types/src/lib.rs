use serde::{Deserialize, Serialize};

/// Health-check response returned by the server API.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct HealthResponse {
    pub status: String,
    pub version: String,
}

impl HealthResponse {
    pub fn ok(version: impl Into<String>) -> Self {
        Self {
            status: "ok".to_owned(),
            version: version.into(),
        }
    }
}

/// Core lifecycle states for a clinic appointment.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum AppointmentStatus {
    Scheduled,
    Confirmed,
    InProgress,
    Completed,
    Billed,
    Cancelled,
    NoShow,
}

impl AppointmentStatus {
    /// Returns whether transitioning from `self` to `next` is valid.
    pub fn can_transition_to(self, next: Self) -> bool {
        use AppointmentStatus::*;
        matches!(
            (self, next),
            (Scheduled, Confirmed | Cancelled | NoShow)
                | (Confirmed, InProgress | Cancelled | NoShow)
                | (InProgress, Completed | Cancelled)
                | (Completed, Billed)
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn health_response_round_trips_json() {
        let original = HealthResponse::ok("0.1.0");
        let json = serde_json::to_string(&original).expect("serialize health response");
        let parsed: HealthResponse =
            serde_json::from_str(&json).expect("deserialize health response");
        assert_eq!(parsed, original);
    }

    #[test]
    fn appointment_status_enforces_valid_transitions() {
        assert!(AppointmentStatus::Scheduled.can_transition_to(AppointmentStatus::Confirmed));
        assert!(AppointmentStatus::Confirmed.can_transition_to(AppointmentStatus::InProgress));
        assert!(AppointmentStatus::InProgress.can_transition_to(AppointmentStatus::Completed));
        assert!(AppointmentStatus::Completed.can_transition_to(AppointmentStatus::Billed));

        assert!(!AppointmentStatus::Scheduled.can_transition_to(AppointmentStatus::Billed));
        assert!(!AppointmentStatus::Cancelled.can_transition_to(AppointmentStatus::Confirmed));
        assert!(!AppointmentStatus::Billed.can_transition_to(AppointmentStatus::Cancelled));
    }
}
