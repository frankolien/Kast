# Kast

A clone of [KAST](https://kast.xyz), the stablecoin money app, written by hand in Flutter and Rust. I'm building it live, season by season, in my **Building ARC** course.

It's a learning project and has no connection to KAST. Don't ship it to an app store.

## What works so far (Season 1: Foundations)

- **Welcome screen** in KAST's style, with a dev sign-in. Real phone and passkey sign-in comes in Season 3.
- **Home**: total balance with a hide toggle, per-account balance carousel, action tiles, and upgrade and rewards cards. Balances load from the cache first, then from the API.
- **Five-tab floating nav**: Home, Accounts, Payments, Cards, Wealth. Accounts, Payments and Wealth are placeholders for later seasons.
- **Cards**: list your cards, then freeze and unfreeze them.
- **Rust API** that serves accounts and cards from in-memory demo data.

## Stack

| | |
|---|---|
| App | Flutter, BLoC/Cubit, go_router, get_it, Dio, Hive, flutter_secure_storage |
| Structure | Pub workspace + melos. Clean Architecture per feature: domain, data, presentation |
| Backend | Rust, Actix-web, tracing, layered config. Postgres arrives in Season 2 |
| Money | Integer micro-units everywhere, never floats |

## Layout

```
arc/
  apps/consumer/          The Flutter app: bootstrap, DI, router, bottom nav
  packages/
    core/                 Result, Failure, Money, service locator
    ui_kit/               Kast design system: tokens, theme, icons, widgets
    api_client/           Dio with request-id, client-header, auth-refresh and idempotency interceptors
    local_store/          Hive boxes, hydrated_bloc storage, secure storage
    features/
      feature_auth/       AuthBloc, splash, welcome
      feature_home/       Accounts and the home screen
      feature_cards/      Cards, freeze and unfreeze
  backend/
    crates/domain/        Money and card rules, pure Rust with no I/O
    crates/platform/      Config and tracing
    bins/api/             Actix routes: /health, /wms/v1/accounts, /cms/v1/cards
```

## Run it

You need Flutter 3.47+, a Rust toolchain (nightly works), and an iOS simulator or Android emulator.

```sh
# 1. Start the API on http://localhost:8080
cd arc/backend
cargo run -p api

# 2. In another terminal, run the app
cd arc
flutter pub get
cd apps/consumer
flutter run --dart-define-from-file=env/dev.json           # iOS simulator
flutter run --dart-define-from-file=env/dev.android.json   # Android emulator
```

On the welcome screen, tap **Log in** to start a dev session.

## Test it

```sh
cd arc
flutter analyze
dart run melos run test                                   # unit tests in every package
cd backend && cargo test && cargo clippy --all-targets

# End to end, with the API running:
cd ../apps/consumer
flutter test integration_test --dart-define-from-file=env/dev.json -d <device-id>
```

## Roadmap

| Season | Builds |
|---|---|
| 1. Foundations | Monorepo, design system, home, cards, Rust API ✅ |
| 2. System design | Postgres, double-entry ledger, idempotency |
| 3. Onboarding and identity | Phone sign-up, passkeys, KYC |
| 4. Money | Accounts, deposits, transfers, payments |
| 5. Cards | Card orders, details, controls, transactions |
| 6. Earn and DeFi | Wealth tab, vaults and yield |
| Bonus | Assistant and business accounts |
| 7. Ship it | CI, releases, monitoring |
