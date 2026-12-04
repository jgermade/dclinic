use std::net::SocketAddr;
use tokio::net::TcpListener;
use tracing_subscriber::EnvFilter;

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt()
        .with_env_filter(
            EnvFilter::try_from_default_env().unwrap_or_else(|_| EnvFilter::new("info")),
        )
        .init();

    let addr: SocketAddr = std::env::var("DCLINIC_BIND_ADDR")
        .unwrap_or_else(|_| "127.0.0.1:8080".to_owned())
        .parse()
        .expect("valid DCLINIC_BIND_ADDR socket address");

    let listener = TcpListener::bind(addr)
        .await
        .expect("bind TCP listener");

    tracing::info!(%addr, "dclinic server listening");

    axum::serve(listener, server::app_router())
        .await
        .expect("serve HTTP");
}
