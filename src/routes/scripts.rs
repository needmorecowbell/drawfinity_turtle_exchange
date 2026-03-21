use axum::{
    extract::{Path, Query, State},
    http::StatusCode,
    response::IntoResponse,
    Json,
};
use chrono::Utc;
use uuid::Uuid;

use crate::models::*;
use crate::routes::AppState;

/// `GET /api/scripts` — list/search scripts with pagination.
pub async fn list_scripts(
    State(state): State<AppState>,
    Query(params): Query<ListScriptsQuery>,
) -> impl IntoResponse {
    let page = params.page.unwrap_or(1).max(1);
    let per_page = params.per_page.unwrap_or(20).min(100);
    let offset = (page - 1) * per_page;

    // Build dynamic query based on search params
    let (rows, total): (Vec<ScriptRow>, u32) = match (&params.q, &params.tags) {
        (Some(q), Some(tags)) => {
            let search = format!("%{q}%");
            let tag_filters: Vec<&str> = tags.split(',').collect();
            // Filter by text search AND any matching tag
            let mut matching_rows: Vec<ScriptRow> = sqlx::query_as::<_, ScriptRow>(
                "SELECT * FROM scripts WHERE (title LIKE ?1 OR description LIKE ?1) ORDER BY created_at DESC",
            )
            .bind(&search)
            .fetch_all(&state.db)
            .await
            .unwrap_or_default();

            // Post-filter by tags (since tags are stored as JSON)
            matching_rows.retain(|row| {
                let row_tags: Vec<String> = serde_json::from_str(&row.tags).unwrap_or_default();
                tag_filters.iter().any(|t| row_tags.iter().any(|rt| rt == t))
            });

            let total = matching_rows.len() as u32;
            let paginated = matching_rows
                .into_iter()
                .skip(offset as usize)
                .take(per_page as usize)
                .collect();
            (paginated, total)
        }
        (Some(q), None) => {
            let search = format!("%{q}%");
            let total: (i64,) = sqlx::query_as(
                "SELECT COUNT(*) FROM scripts WHERE title LIKE ?1 OR description LIKE ?1",
            )
            .bind(&search)
            .fetch_one(&state.db)
            .await
            .unwrap_or((0,));

            let rows = sqlx::query_as::<_, ScriptRow>(
                "SELECT * FROM scripts WHERE title LIKE ?1 OR description LIKE ?1 ORDER BY created_at DESC LIMIT ?2 OFFSET ?3",
            )
            .bind(&search)
            .bind(per_page)
            .bind(offset)
            .fetch_all(&state.db)
            .await
            .unwrap_or_default();

            (rows, total.0 as u32)
        }
        (None, Some(tags)) => {
            let tag_filters: Vec<&str> = tags.split(',').collect();
            let mut all_rows: Vec<ScriptRow> = sqlx::query_as::<_, ScriptRow>(
                "SELECT * FROM scripts ORDER BY created_at DESC",
            )
            .fetch_all(&state.db)
            .await
            .unwrap_or_default();

            all_rows.retain(|row| {
                let row_tags: Vec<String> = serde_json::from_str(&row.tags).unwrap_or_default();
                tag_filters.iter().any(|t| row_tags.iter().any(|rt| rt == t))
            });

            let total = all_rows.len() as u32;
            let paginated = all_rows
                .into_iter()
                .skip(offset as usize)
                .take(per_page as usize)
                .collect();
            (paginated, total)
        }
        (None, None) => {
            let total: (i64,) = sqlx::query_as("SELECT COUNT(*) FROM scripts")
                .fetch_one(&state.db)
                .await
                .unwrap_or((0,));

            let rows = sqlx::query_as::<_, ScriptRow>(
                "SELECT * FROM scripts ORDER BY created_at DESC LIMIT ?1 OFFSET ?2",
            )
            .bind(per_page)
            .bind(offset)
            .fetch_all(&state.db)
            .await
            .unwrap_or_default();

            (rows, total.0 as u32)
        }
    };

    let scripts: Vec<Script> = rows.into_iter().map(|r| r.into_script()).collect();

    Json(PaginatedResponse {
        data: scripts,
        page,
        per_page,
        total,
    })
}

/// `GET /api/scripts/:id` — fetch a single script.
pub async fn get_script(
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> impl IntoResponse {
    let row = sqlx::query_as::<_, ScriptRow>("SELECT * FROM scripts WHERE id = ?1")
        .bind(&id)
        .fetch_optional(&state.db)
        .await;

    match row {
        Ok(Some(row)) => Ok(Json(row.into_script())),
        Ok(None) => Err(StatusCode::NOT_FOUND),
        Err(_) => Err(StatusCode::INTERNAL_SERVER_ERROR),
    }
}

/// `POST /api/scripts` — publish a new script.
pub async fn create_script(
    State(state): State<AppState>,
    Json(body): Json<CreateScriptRequest>,
) -> impl IntoResponse {
    let id = Uuid::new_v4().to_string();
    let now = Utc::now();
    let now_str = now.to_rfc3339();
    let tags_json = serde_json::to_string(&body.tags.unwrap_or_default()).unwrap();
    let description = body.description.unwrap_or_default();

    let result = sqlx::query(
        "INSERT INTO scripts (id, title, description, author, code, tags, created_at, updated_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8)",
    )
    .bind(&id)
    .bind(&body.title)
    .bind(&description)
    .bind(&body.author)
    .bind(&body.code)
    .bind(&tags_json)
    .bind(&now_str)
    .bind(&now_str)
    .execute(&state.db)
    .await;

    match result {
        Ok(_) => {
            let script = Script {
                id,
                title: body.title,
                description,
                author: body.author,
                code: body.code,
                tags: serde_json::from_str(&tags_json).unwrap_or_default(),
                created_at: now,
                updated_at: now,
            };
            (StatusCode::CREATED, Json(script)).into_response()
        }
        Err(_) => StatusCode::INTERNAL_SERVER_ERROR.into_response(),
    }
}

/// `PUT /api/scripts/:id` — update an existing script.
pub async fn update_script(
    State(state): State<AppState>,
    Path(id): Path<String>,
    Json(body): Json<UpdateScriptRequest>,
) -> impl IntoResponse {
    // Fetch existing script first
    let existing = sqlx::query_as::<_, ScriptRow>("SELECT * FROM scripts WHERE id = ?1")
        .bind(&id)
        .fetch_optional(&state.db)
        .await;

    let existing = match existing {
        Ok(Some(row)) => row.into_script(),
        Ok(None) => return Err(StatusCode::NOT_FOUND),
        Err(_) => return Err(StatusCode::INTERNAL_SERVER_ERROR),
    };

    let now = Utc::now();
    let now_str = now.to_rfc3339();
    let title = body.title.unwrap_or(existing.title);
    let description = body.description.unwrap_or(existing.description);
    let author = body.author.or(existing.author);
    let code = body.code.unwrap_or(existing.code);
    let tags = body.tags.unwrap_or(existing.tags);
    let tags_json = serde_json::to_string(&tags).unwrap();

    let result = sqlx::query(
        "UPDATE scripts SET title = ?1, description = ?2, author = ?3, code = ?4, tags = ?5, updated_at = ?6 WHERE id = ?7",
    )
    .bind(&title)
    .bind(&description)
    .bind(&author)
    .bind(&code)
    .bind(&tags_json)
    .bind(&now_str)
    .bind(&id)
    .execute(&state.db)
    .await;

    match result {
        Ok(_) => {
            let script = Script {
                id,
                title,
                description,
                author,
                code,
                tags,
                created_at: existing.created_at,
                updated_at: now,
            };
            Ok(Json(script))
        }
        Err(_) => Err(StatusCode::INTERNAL_SERVER_ERROR),
    }
}

/// `DELETE /api/scripts/:id` — delete a script.
pub async fn delete_script(
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> impl IntoResponse {
    let result = sqlx::query("DELETE FROM scripts WHERE id = ?1")
        .bind(&id)
        .execute(&state.db)
        .await;

    match result {
        Ok(r) if r.rows_affected() > 0 => StatusCode::NO_CONTENT,
        Ok(_) => StatusCode::NOT_FOUND,
        Err(_) => StatusCode::INTERNAL_SERVER_ERROR,
    }
}

/// `GET /api/tags` — list all unique tags across scripts.
pub async fn list_tags(State(state): State<AppState>) -> impl IntoResponse {
    let rows = sqlx::query_scalar::<_, String>("SELECT tags FROM scripts")
        .fetch_all(&state.db)
        .await
        .unwrap_or_default();

    let mut all_tags = std::collections::BTreeSet::new();
    for tags_json in &rows {
        if let Ok(tags) = serde_json::from_str::<Vec<String>>(tags_json) {
            for tag in tags {
                all_tags.insert(tag);
            }
        }
    }

    Json(all_tags.into_iter().collect::<Vec<_>>())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::db;
    use axum::{body::Body, http::Request, routing::get, Router};
    use tower::ServiceExt;

    async fn test_app() -> Router {
        use sqlx::sqlite::{SqliteConnectOptions, SqlitePoolOptions};
        use std::str::FromStr;
        let db_name = uuid::Uuid::new_v4();
        let opts = SqliteConnectOptions::from_str(&format!(
            "sqlite:file:test_{db_name}?mode=memory&cache=shared"
        ))
        .unwrap()
        .create_if_missing(true);
        let pool = SqlitePoolOptions::new()
            .connect_with(opts)
            .await
            .unwrap();
        db::run_migrations(&pool).await.unwrap();
        let state = AppState { db: pool };

        Router::new()
            .route(
                "/api/scripts",
                get(list_scripts).post(create_script),
            )
            .route(
                "/api/scripts/:id",
                get(get_script).put(update_script).delete(delete_script),
            )
            .route("/api/tags", get(list_tags))
            .with_state(state)
    }

    #[tokio::test]
    async fn test_list_scripts_empty() {
        let app = test_app().await;

        let response = app
            .oneshot(
                Request::builder()
                    .uri("/api/scripts")
                    .body(Body::empty())
                    .unwrap(),
            )
            .await
            .unwrap();

        assert_eq!(response.status(), StatusCode::OK);
        let body = axum::body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        let result: PaginatedResponse<Script> = serde_json::from_slice(&body).unwrap();
        assert!(result.data.is_empty());
        assert_eq!(result.total, 0);
    }

    #[tokio::test]
    async fn test_create_and_get_script() {
        let app = test_app().await;

        // Create a script
        let response = app
            .clone()
            .oneshot(
                Request::builder()
                    .method("POST")
                    .uri("/api/scripts")
                    .header("content-type", "application/json")
                    .body(Body::from(
                        r#"{"title":"Spiral","code":"forward(10)\nright(90)","tags":["basic"]}"#,
                    ))
                    .unwrap(),
            )
            .await
            .unwrap();

        assert_eq!(response.status(), StatusCode::CREATED);
        let body = axum::body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        let created: Script = serde_json::from_slice(&body).unwrap();
        assert_eq!(created.title, "Spiral");
        assert_eq!(created.tags, vec!["basic"]);

        // Fetch it back
        let response = app
            .oneshot(
                Request::builder()
                    .uri(&format!("/api/scripts/{}", created.id))
                    .body(Body::empty())
                    .unwrap(),
            )
            .await
            .unwrap();

        assert_eq!(response.status(), StatusCode::OK);
        let body = axum::body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        let fetched: Script = serde_json::from_slice(&body).unwrap();
        assert_eq!(fetched.id, created.id);
        assert_eq!(fetched.title, "Spiral");
    }

    #[tokio::test]
    async fn test_get_script_not_found() {
        let app = test_app().await;

        let response = app
            .oneshot(
                Request::builder()
                    .uri("/api/scripts/nonexistent")
                    .body(Body::empty())
                    .unwrap(),
            )
            .await
            .unwrap();

        assert_eq!(response.status(), StatusCode::NOT_FOUND);
    }

    #[tokio::test]
    async fn test_update_script() {
        let app = test_app().await;

        // Create
        let response = app
            .clone()
            .oneshot(
                Request::builder()
                    .method("POST")
                    .uri("/api/scripts")
                    .header("content-type", "application/json")
                    .body(Body::from(
                        r#"{"title":"Old Title","code":"forward(10)","author":"alice"}"#,
                    ))
                    .unwrap(),
            )
            .await
            .unwrap();

        let body = axum::body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        let created: Script = serde_json::from_slice(&body).unwrap();

        // Update
        let response = app
            .oneshot(
                Request::builder()
                    .method("PUT")
                    .uri(&format!("/api/scripts/{}", created.id))
                    .header("content-type", "application/json")
                    .body(Body::from(r#"{"title":"New Title"}"#))
                    .unwrap(),
            )
            .await
            .unwrap();

        assert_eq!(response.status(), StatusCode::OK);
        let body = axum::body::to_bytes(response.into_body(), usize::MAX)
            .await
            .unwrap();
        let updated: Script = serde_json::from_slice(&body).unwrap();
        assert_eq!(updated.title, "New Title");
        assert_eq!(updated.code, "forward(10)"); // unchanged
        assert_eq!(updated.author, Some("alice".to_string())); // unchanged
    }
}
