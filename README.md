# Building ARC: course bundle

Everything for the Building ARC course in one place: all 8 season decks, the course plan, the system design notes, the Kast research, and the reading list.

The same set is in Google Drive: https://drive.google.com/drive/folders/1kEGsjIj_XF0Osdv06fhq3DMsA6-_FTDI

## What's inside

| Folder | Contents |
|---|---|
| `01-slides/` | PDF exports of all 8 Google Slides decks, numbered in course order |
| `02-plan/` | `seasons-2-7-plan.md`: the course plan for Seasons 2 to 7 |
| `03-system-design/` | `system-design.md`, `api-spec.md`, `rust-backend.md`, plus `flutter-architecture.md` and `teaching-script.md` |
| `04-kast-research/` | Kast research and teardown notes (`kast-research.md`, `kast-apk-teardown.md`, `kast-dart-teardown.md`) and the Kast screens in `screens/` |
| `05-reading/` | `books.md`: the finance-backend reading list with links |

## Season order

1. `01-slides/01-season-1-foundations.pdf`: Season 1, Foundations
2. `01-slides/02-season-2-system-design.pdf`: Season 2, System Design: The Money Engine
3. `01-slides/03-season-3-onboarding-identity.pdf`: Season 3, Onboarding & Identity
4. `01-slides/04-season-4-money.pdf`: Season 4, Money
5. `01-slides/05-season-5-cards.pdf`: Season 5, Cards
6. `01-slides/06-season-6-earn-defi.pdf`: Season 6, Earn & DeFi
7. `01-slides/07-bonus-arc-assistant-business.pdf`: Bonus season, ARC Assistant & Business
8. `01-slides/08-season-7-ship-it.pdf`: Season 7, Ship It

Go through Seasons 1 to 6 in order, then the bonus season, then Season 7.

## Start coding

- Start with **Season 1, Foundations**: `01-slides/01-season-1-foundations.pdf`. It sets up the project and the stack you'll build on.
- Keep the system design notes open next to the code:
  - `03-system-design/system-design.md`: overall architecture
  - `03-system-design/api-spec.md`: API endpoints and request/response shapes
  - `03-system-design/rust-backend.md`: the Rust/Actix backend
  - `03-system-design/flutter-architecture.md`: the app structure
- Use `02-plan/seasons-2-7-plan.md` as the checklist of what each later season builds.
- Look at `04-kast-research/` when you want to see how Kast does a feature.
- For backend depth (ledgers, idempotency, reliability), see `05-reading/books.md`.
