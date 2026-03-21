mod db;
mod models;
mod routes;

use std::net::SocketAddr;

use axum::routing::get;
use axum::Router;
use clap::Parser;
use tower_http::cors::CorsLayer;

/// Drawfinity Turtle Exchange — community script sharing service.
#[derive(Parser, Debug)]
#[command(name = "drawfinity-turtle-exchange")]
struct Args {
    /// SQLite database URL.
    #[arg(long, env = "EXCHANGE_DATABASE_URL", default_value = "sqlite:exchange.db?mode=rwc")]
    database_url: String,

    /// Port to listen on.
    #[arg(long, env = "EXCHANGE_PORT", default_value_t = 8081)]
    port: u16,
}

async fn health() -> &'static str {
    "OK"
}

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt::init();

    let args = Args::parse();

    let pool = db::create_pool(&args.database_url)
        .await
        .expect("Failed to connect to database");

    db::run_migrations(&pool)
        .await
        .expect("Failed to run migrations");

    let state = routes::AppState { db: pool };

    let app = Router::new()
        .route("/health", get(health))
        .route(
            "/api/scripts",
            get(routes::scripts::list_scripts).post(routes::scripts::create_script),
        )
        .route(
            "/api/scripts/:id",
            get(routes::scripts::get_script)
                .put(routes::scripts::update_script)
                .delete(routes::scripts::delete_script),
        )
        .route("/api/tags", get(routes::scripts::list_tags))
        .layer(CorsLayer::permissive())
        .with_state(state);

    let addr = SocketAddr::from(([0, 0, 0, 0], args.port));
    println!("Turtle Exchange listening on {addr}");

    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}
