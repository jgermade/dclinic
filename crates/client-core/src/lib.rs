use api_types::HealthResponse;
use thiserror::Error;

/// Errors produced by `client-core` operations.
#[derive(Debug, Error)]
pub enum CoreError {
    #[error("network error: {0}")]
    Network(String),
    #[error("unexpected HTTP status: {0}")]
    HttpStatus(u16),
    #[error("serialization error: {0}")]
    Serialization(#[from] serde_json::Error),
    #[error("storage error: {0}")]
    Storage(String),
}

/// Platform-agnostic HTTP transport injected into `ClientCore`.
pub trait HttpClient: Send + Sync {
    fn get(&self, url: &str) -> Result<(u16, String), CoreError>;
}

/// Platform-agnostic clock injected into `ClientCore` (Unix epoch seconds).
pub trait Clock: Send + Sync {
    fn now_unix_secs(&self) -> i64;
}

/// Platform-agnostic key-value storage injected into `ClientCore`.
///
/// Must not be used to persist sensitive clinical data on shared workstations.
pub trait KeyValueStore: Send + Sync {
    fn get(&self, key: &str) -> Result<Option<String>, CoreError>;
    fn set(&self, key: &str, value: &str) -> Result<(), CoreError>;
    fn remove(&self, key: &str) -> Result<(), CoreError>;
}

/// Shared client logic with all platform I/O injected via traits.
pub struct ClientCore<H, C> {
    base_url: String,
    http: H,
    clock: C,
}

impl<H, C> ClientCore<H, C>
where
    H: HttpClient,
    C: Clock,
{
    pub fn new(base_url: impl Into<String>, http: H, clock: C) -> Self {
        let base_url = base_url.into().trim_end_matches('/').to_owned();
        Self {
            base_url,
            http,
            clock,
        }
    }

    pub fn now_unix_secs(&self) -> i64 {
        self.clock.now_unix_secs()
    }

    pub fn health_check(&self) -> Result<HealthResponse, CoreError> {
        let url = format!("{}/health", self.base_url);
        let (status, body) = self.http.get(&url)?;
        if !(200..300).contains(&status) {
            return Err(CoreError::HttpStatus(status));
        }
        Ok(serde_json::from_str(&body)?)
    }
}

/// Returns the crate version of `client-core`.
pub fn version() -> &'static str {
    env!("CARGO_PKG_VERSION")
}

#[cfg(test)]
mod tests {
    use super::*;

    struct FakeHttp {
        status: u16,
        body: String,
    }

    impl HttpClient for FakeHttp {
        fn get(&self, _url: &str) -> Result<(u16, String), CoreError> {
            Ok((self.status, self.body.clone()))
        }
    }

    struct FixedClock(i64);

    impl Clock for FixedClock {
        fn now_unix_secs(&self) -> i64 {
            self.0
        }
    }

    #[test]
    fn health_check_parses_ok_response() {
        let http = FakeHttp {
            status: 200,
            body: r#"{"status":"ok","version":"0.1.0"}"#.to_owned(),
        };
        let core = ClientCore::new("https://clinic.local/", http, FixedClock(1_700_000_000));

        let health = core.health_check().expect("health check succeeds");
        assert_eq!(health, HealthResponse::ok("0.1.0"));
        assert_eq!(core.now_unix_secs(), 1_700_000_000);
    }

    #[test]
    fn health_check_reports_non_2xx_status() {
        let http = FakeHttp {
            status: 503,
            body: String::new(),
        };
        let core = ClientCore::new("https://clinic.local", http, FixedClock(0));

        let err = core.health_check().expect_err("503 should fail");
        assert!(matches!(err, CoreError::HttpStatus(503)));
    }
}
