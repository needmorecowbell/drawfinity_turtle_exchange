use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};

/// A turtle script stored in the exchange.
#[derive(Debug, Serialize, Deserialize, Clone)]
pub struct Script {
    pub id: String,
    pub title: String,
    pub description: String,
    pub author: Option<String>,
    pub code: String,
    pub tags: Vec<String>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

/// Row as stored in SQLite (tags serialized as JSON string).
#[derive(Debug, sqlx::FromRow)]
pub struct ScriptRow {
    pub id: String,
    pub title: String,
    pub description: String,
    pub author: Option<String>,
    pub code: String,
    pub tags: String,
    pub created_at: String,
    pub updated_at: String,
}

impl ScriptRow {
    pub fn into_script(self) -> Script {
        Script {
            id: self.id,
            title: self.title,
            description: self.description,
            author: self.author,
            code: self.code,
            tags: serde_json::from_str(&self.tags).unwrap_or_default(),
            created_at: self
                .created_at
                .parse()
                .unwrap_or_else(|_| Utc::now()),
            updated_at: self
                .updated_at
                .parse()
                .unwrap_or_else(|_| Utc::now()),
        }
    }
}

/// Request body for creating a script.
#[derive(Debug, Deserialize)]
pub struct CreateScriptRequest {
    pub title: String,
    pub description: Option<String>,
    pub author: Option<String>,
    pub code: String,
    pub tags: Option<Vec<String>>,
}

/// Request body for updating a script.
#[derive(Debug, Deserialize)]
pub struct UpdateScriptRequest {
    pub title: Option<String>,
    pub description: Option<String>,
    pub author: Option<String>,
    pub code: Option<String>,
    pub tags: Option<Vec<String>>,
}

/// Pagination query parameters for listing scripts.
#[derive(Debug, Deserialize)]
pub struct ListScriptsQuery {
    pub q: Option<String>,
    pub tags: Option<String>,
    pub page: Option<u32>,
    pub per_page: Option<u32>,
}

/// Paginated response wrapper.
#[derive(Debug, Serialize, Deserialize)]
pub struct PaginatedResponse<T> {
    pub data: Vec<T>,
    pub page: u32,
    pub per_page: u32,
    pub total: u32,
}
