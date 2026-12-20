use crate::{error::ApiError, state::AppState};
use actix_web::{HttpResponse, get, post, web};
use domain::{Card, CardRuleError};
use serde_json::json;
use uuid::Uuid;

pub fn configure(cfg: &mut web::ServiceConfig) {
    cfg.service(list_cards).service(freeze).service(unfreeze);
}

#[get("/cards")]
async fn list_cards(state: web::Data<AppState>) -> Result<HttpResponse, ApiError> {
    let cards = state
        .cards
        .read()
        .map_err(|_| anyhow::anyhow!("cards lock poisoned"))?;
    let mut list: Vec<&Card> = cards.values().collect();
    list.sort_by_key(|c| std::cmp::Reverse(c.id));
    Ok(HttpResponse::Ok().json(json!({ "data": list })))
}

#[post("/cards/{id}/freeze")]
async fn freeze(state: web::Data<AppState>, id: web::Path<Uuid>) -> Result<HttpResponse, ApiError> {
    change(&state, *id, Card::freeze)
}

#[post("/cards/{id}/unfreeze")]
async fn unfreeze(
    state: web::Data<AppState>,
    id: web::Path<Uuid>,
) -> Result<HttpResponse, ApiError> {
    change(&state, *id, Card::unfreeze)
}

fn change(
    state: &AppState,
    id: Uuid,
    rule: fn(&mut Card) -> Result<(), CardRuleError>,
) -> Result<HttpResponse, ApiError> {
    let mut cards = state
        .cards
        .write()
        .map_err(|_| anyhow::anyhow!("cards lock poisoned"))?;
    let card = cards.get_mut(&id).ok_or(ApiError::NotFound)?;
    rule(card).map_err(|err| match err {
        CardRuleError::Cancelled => ApiError::Conflict {
            code: "card_cancelled",
            message: "This card is cancelled.".into(),
        },
    })?;
    tracing::info!(card_id = %id, status = ?card.status, "card status changed");
    Ok(HttpResponse::Ok().json(&*card))
}
